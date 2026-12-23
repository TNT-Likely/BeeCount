"""Read-only checks for the evidence and live environment handed to a reviewer."""
from html.parser import HTMLParser
import json
from pathlib import Path
import shlex
import subprocess
from urllib.parse import urlsplit
from urllib.request import HTTPRedirectHandler, build_opener, urlopen
from zipfile import ZipFile

from pr_lifecycle import PR_URL, check_design, digest, pr_key
from qa_cleanup import command, load_identity, verify_reports

APP_REPO = 'tnt-likely/beecount'
CLOUD_REPO = 'tnt-likely/beecount-cloud'
IMAGE_SUFFIXES = {'.png', '.jpg', '.jpeg', '.webp', '.gif'}
PR_QUERY = '''
query($owner: String!, $repo: String!, $number: Int!) {
    repository(owner: $owner, name: $repo) {
        isPrivate
        pullRequest(number: $number) { state headRefOid bodyHTML }
    }
}
'''


class PRBody(HTMLParser):
    def __init__(self, html):
        super().__init__()
        self.links = set()
        self.images = {}
        self.feed(html)

    def handle_starttag(self, tag, attributes):
        attrs = dict(attributes)
        if tag == 'a' and attrs.get('href'):
            self.links.add(attrs['href'])
        if tag == 'img' and attrs.get('src'):
            source = attrs['src']
            self.images[attrs.get('data-canonical-src') or source] = source


def read_pr(url):
    repo, number = PR_URL.fullmatch(pr_key(url)).groups()
    owner, name = repo.split('/')
    response = json.loads(subprocess.check_output(
        ['gh', 'api', 'graphql', '--hostname', 'github.com', '-f', f'query={PR_QUERY}',
         '-f', f'owner={owner}', '-f', f'repo={name}', '-F', f'number={number}'],
        text=True, timeout=20))
    repository = (response.get('data') or {}).get('repository') or {}
    if not repository.get('pullRequest'):
        raise ValueError(f'{url}: cannot read the current GitHub pull request')
    return repository['pullRequest'], repository['isPrivate']


def github_image(url):
    parsed = urlsplit(url)
    host = parsed.hostname or ''
    if (parsed.scheme != 'https' or parsed.username is not None or parsed.port not in (None, 443)
            or (host not in {'github.com', 'gist.github.com'}
                and not host.endswith('.githubusercontent.com'))):
        raise ValueError('Use an HTTPS image served by GitHub for PR comparisons')


class GitHubImageRedirect(HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        github_image(newurl)
        return super().redirect_request(req, fp, code, msg, headers, newurl)


def probe_image(url):
    github_image(url)
    opener = build_opener(GitHubImageRedirect())
    with opener.open(url, timeout=8) as response:
        if not response.headers.get_content_type().startswith('image/') or not response.read(1):
            raise ValueError('The published URL did not return an image')


def tested_sources(record):
    report = record.get('report')
    if not report:
        raise ValueError('Register the current QA report before checking delivery')
    return {repo.lower(): sha for repo, sha in report['source_shas'].items()}


def evidence_attachments(key, body, receipts, archive_hash, bound_prs):
    own = receipts.get(key, {}).get(archive_hash, {})
    primary = own
    if own.get('reference_pr'):
        reference = pr_key(own['reference_pr'])
        linked_prs = {link.partition('#')[0].rstrip('/').lower() for link in body.links}
        if reference == key or reference not in bound_prs or reference not in linked_prs:
            raise ValueError(f'{key}: the current PR body must link to its registered report PR')
        primary = receipts.get(reference, {}).get(archive_hash, {})
    if not primary.get('verified') or primary.get('reference_pr'):
        raise ValueError(f'{key}: the current report ZIP has no verified publication receipt')
    attachments = primary.get('attachments', {})
    if primary is own and not any(name.lower().endswith('.zip') and url in body.links
                                  for name, url in attachments.items()):
        raise ValueError(f'{key}: the registered report ZIP is missing from the current PR body')
    return {**attachments, **own.get('attachments', {})}


def check_comparison(pr, body, attachments, before, after):
    images = {name: body.images.get(attachments.get(name)) for name in (before, after)}
    if before == after or (all(images.values()) and images[before] == images[after]):
        raise ValueError(f'{pr}: use two different before and after attachments')
    for name, image in images.items():
        if not image:
            raise ValueError(f'{pr}: {name} is missing as an embedded image in the PR body')
        try:
            probe_image(image)
        except (OSError, ValueError) as error:
            raise ValueError(f'{pr}: cannot load {name} from the PR body ({error})') from error


def check_private_comparisons(pr, archive_path, comparisons):
    with ZipFile(archive_path) as archive:
        files = {item.filename for item in archive.infolist()
                 if item.file_size and Path(item.filename).suffix.lower() in IMAGE_SUFFIXES}
    for before, after in comparisons:
        if before == after or not {before, after} <= files:
            raise ValueError(f'{pr}: supply separate before and after images from the private report ZIP')


def check_prs(record, comparisons):
    if record.get('requires_design_review'):
        check_design(record)
    bound = {pr_key(url): url for url in record['pr_urls']}
    if not bound or record.get('pending_pr_repos'):
        raise ValueError('Bind every expected PR before checking delivery')
    tested = tested_sources(record)
    report = record['report']
    verify_reports({'report': report, 'runs': record.get('runs', [])})

    pairs = {}
    for url, before, after in comparisons:
        key = pr_key(url)
        if key not in bound:
            raise ValueError(f'{url}: comparison PR is not bound to this round')
        pairs.setdefault(key, []).append((before, after))
    comparison_repos = {PR_URL.fullmatch(key)[1] for key in pairs}
    missing = set(record.get('comparison_repos', [])) - comparison_repos
    if missing:
        raise ValueError('Supply --compare for: ' + ', '.join(sorted(missing)))

    for key, url in bound.items():
        repo = PR_URL.fullmatch(key)[1]
        pr, private = read_pr(url)
        if pr['state'] == 'CLOSED':
            raise ValueError(f'{url}: the pull request was closed without merging')
        head = pr['headRefOid']
        if tested.get(repo) != head:
            raise ValueError(f'{url}: current PR head {head} differs from the tested commit')
        if private:
            if head[:7] not in pr['bodyHTML']:
                raise ValueError(f'{url}: add the tested SHA and acceptance results to the private PR body')
            if key in pairs:
                check_private_comparisons(url, report['zip'], pairs[key])
            continue
        body = PRBody(pr['bodyHTML'])
        attachments = evidence_attachments(key, body, record.get('delivery', {}),
                                           report['zip_sha256'], bound)
        for before, after in pairs.get(key, []):
            check_comparison(url, body, attachments, before, after)


def _resolve_expected_ios_payload(manifest, record=None):
    """Return (payload_relpath, expected_sha256) from live build and/or protected build record.

    First delivery with build present verifies against the physical build output and
    cross-checks any recorded build digest. After prune-build, verifies against the
    protected normal_build_record persisted before pruning.
    """
    built = Path(manifest['root']) / 'app-source/build/ios/iphonesimulator/Runner.app'
    framework = Path('Frameworks/App.framework')
    kernel = framework / 'flutter_assets/kernel_blob.bin'

    recorded_rel = manifest.get('normal_flutter_payload_relpath')
    recorded_hash = manifest.get('normal_flutter_payload_hash')
    build_rec = manifest.get('normal_build_record')
    if isinstance(build_rec, dict):
        if build_rec.get('runner_sha256') and build_rec['runner_sha256'] != manifest.get('normal_artifact_hash'):
            raise ValueError('Normal build record Runner hash differs from manifest normal_artifact_hash')
        recorded_rel = recorded_rel or build_rec.get('payload_relpath')
        recorded_hash = recorded_hash or build_rec.get('payload_sha256')

    # Cross-check against the external round registry's protected normal_build_record if available.
    if record is not None:
        run_id = manifest.get('run_id')
        reg_run = next(
            (item for item in record.get('runs', []) if item.get('id', item.get('run_id')) == run_id),
            None,
        )
        reg_rec = (reg_run or {}).get('normal_build_record')
        if isinstance(reg_rec, dict):
            if reg_rec.get('runner_sha256') and reg_rec['runner_sha256'] != manifest.get('normal_artifact_hash'):
                raise ValueError('External normal build record Runner hash differs from manifest')
            if recorded_hash and reg_rec.get('payload_sha256') and recorded_hash != reg_rec['payload_sha256']:
                raise ValueError('Manifest Flutter payload hash differs from the protected round build record')
            recorded_rel = recorded_rel or reg_rec.get('payload_relpath')
            recorded_hash = recorded_hash or reg_rec.get('payload_sha256')

    if built.is_dir():
        payload = kernel if (built / kernel).is_file() else framework / 'App'
        if not (built / payload).is_file():
            raise ValueError('Built iOS QA App is missing its Flutter payload')
        live_hash = digest(built / payload)
        if recorded_hash and live_hash != recorded_hash:
            raise ValueError('Built Flutter payload differs from the recorded normal-entry build record')
        return payload, live_hash

    if recorded_rel and recorded_hash:
        return Path(recorded_rel), recorded_hash

    raise ValueError(
        'Cannot verify iOS Flutter payload: built Runner.app is absent and no protected '
        'normal_flutter_payload_hash was recorded'
    )


def check_app(manifest, record=None):
    if manifest.get('android_app_id'):
        from android_notification_badge import ADB, APP_ID, device
        device(manifest)
        target = (ADB, '-s', manifest['serial'], 'shell')
        installed = command(*target, 'pm', 'path', APP_ID)
        if not installed.startswith('package:') or '\n' in installed:
            raise ValueError('Expected an installed standalone Android QA APK')
        checksum = command(*target, 'sha256sum', shlex.quote(installed.removeprefix('package:')))
        if (not checksum or checksum.split()[0] != manifest.get('apk_sha256')
                or not command(*target, 'pidof', APP_ID)):
            raise ValueError('The verified Android QA App is not running')
        return

    from isolated_app_cloud import device
    if not manifest.get('normal_artifact_hash') or device(manifest)['state'] != 'Booted':
        raise ValueError('Boot the registered QA simulator and open the verified normal-entry App')
    bundle = Path(command('xcrun', 'simctl', 'get_app_container', manifest['udid'],
                          manifest['app_id'], 'app'))
    runner = bundle / 'Runner'
    if digest(runner) != manifest['normal_artifact_hash']:
        raise ValueError('The installed iOS QA App differs from the verified normal-entry artifact')
    payload, expected_payload_hash = _resolve_expected_ios_payload(manifest, record=record)
    installed_payload = bundle / payload
    if not installed_payload.is_file() or digest(installed_payload) != expected_payload_hash:
        raise ValueError('The installed iOS QA App differs from the built Flutter payload')
    processes = {path.strip() for path in command('ps', '-axo', 'comm=').splitlines()}
    if str(runner) not in processes:
        raise ValueError('The verified iOS QA App is not running')


def check_cloud(manifest):
    from isolated_app_cloud import cloud_identity
    origin = urlsplit(manifest['cloud_origin'])
    if (origin.scheme != 'http' or origin.hostname != '127.0.0.1' or not origin.port
            or manifest['cloud_origin'] != f'http://127.0.0.1:{origin.port}'):
        raise ValueError('Use the registered isolated loopback Cloud service')
    cloud_identity(manifest)
    if manifest.get('web_build_cloud_sha') != manifest['cloud_sha']:
        raise ValueError('Build the Cloud Web UI from the tested commit before handoff')
    with urlopen(manifest['cloud_origin'] + '/api/v1/version', timeout=5) as response:
        if not json.load(response).get('version'):
            raise ValueError('The isolated Cloud API is not responding with its version')
    with urlopen(manifest['cloud_origin'] + '/', timeout=5) as response:
        if response.headers.get_content_type() != 'text/html':
            raise ValueError('The isolated Cloud Web UI is not serving HTML')


def check_run(record, run_id):
    if record.get('cleanup_receipt'):
        raise ValueError('This round has already been cleaned up')
    run = next((item for item in record.get('runs', [])
                if item.get('id', item.get('run_id')) == run_id), None)
    if not run:
        raise ValueError('Select a registered QA run belonging to this round')
    _, manifest = load_identity(run)
    tested = tested_sources(record)
    if APP_REPO in tested:
        if manifest.get('app_sha') != tested[APP_REPO]:
            raise ValueError('QA App source differs from the tested commit')
        reg_rec = run.get('normal_build_record')
        if isinstance(reg_rec, dict) and not manifest.get('android_app_id'):
            if reg_rec.get('runner_sha256') and reg_rec['runner_sha256'] != manifest.get('normal_artifact_hash'):
                raise ValueError('External normal build record Runner hash differs from manifest')
            if (manifest.get('normal_flutter_payload_hash') and reg_rec.get('payload_sha256')
                    and manifest['normal_flutter_payload_hash'] != reg_rec['payload_sha256']):
                raise ValueError('Manifest Flutter payload hash differs from the protected round build record')
        check_app(manifest)
    if CLOUD_REPO in tested:
        if manifest.get('cloud_sha') != tested[CLOUD_REPO]:
            raise ValueError('QA Cloud source differs from the tested commit')
        check_cloud(manifest)
    if not {APP_REPO, CLOUD_REPO}.intersection(tested):
        raise ValueError('The live handoff check requires a BeeCount App or Cloud QA report')
