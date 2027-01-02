import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import 'rules.dart';

String _git(List<String> args) {
  final result = Process.runSync('git', args);
  if (result.exitCode != 0) throw StateError(result.stderr.toString().trim());
  return result.stdout as String;
}

String _commit(String ref) =>
    _git(['rev-parse', '--verify', '--end-of-options', '$ref^{commit}']).trim();

// 直接按 Git 树读取原始 blob。避免归档过滤、工作区生成物或 PR 修改
// .gitattributes 导致两次扫描看到的文件不完整。只运行检查器，不执行 App。
Future<Map<String, String>> _snapshot(String sha) async {
  final files = <String, String>{};
  final tree = _git(['ls-tree', '-rz', sha, '--', 'lib']);
  for (final row in tree.split('\x00').where((row) => row.isNotEmpty)) {
    final split = row.indexOf('\t');
    final fields = row.substring(0, split).split(' ');
    final path = row.substring(split + 1);
    if (!fields.first.startsWith('100') || fields[1] != 'blob') {
      throw StateError('源码包含非普通文件 $path');
    }
    if (path.endsWith('.dart')) files[path] = fields.last;
  }
  if (files.isEmpty) throw StateError('提交 $sha 缺少 Dart 源码');
  final process = await Process.start('git', ['cat-file', '--batch']);
  final output = process.stdout
      .fold(BytesBuilder(copy: false), (bytes, chunk) => bytes..add(chunk));
  final errors = process.stderr.transform(utf8.decoder).join();
  process.stdin.writeln(files.values.join('\n'));
  await process.stdin.close();
  final bytes = (await output).takeBytes();
  if (await process.exitCode != 0) throw StateError(await errors);
  var offset = 0;
  final sources = <String, String>{};
  for (final entry in files.entries) {
    final end = bytes.indexOf(10, offset);
    final header = ascii.decode(bytes.sublist(offset, end)).split(' ');
    if (header.length != 3 || header[0] != entry.value || header[1] != 'blob') {
      throw StateError('无法读取 ${entry.key}');
    }
    final start = end + 1;
    offset = start + int.parse(header[2]);
    sources[entry.key] =
        utf8.decode(Uint8List.sublistView(bytes, start, offset));
    if (bytes[offset++] != 10) throw StateError('Git 数据不完整');
  }
  if (offset != bytes.length) throw StateError('Git 数据与文件清单不符');
  return sources;
}

Map<String, String> _workingTree() {
  if (FileSystemEntity.typeSync('lib', followLinks: false) !=
      FileSystemEntityType.directory) {
    throw StateError('请在 BeeCount 根目录执行，lib 必须是本地目录');
  }
  final files = <String, String>{};
  for (final entity
      in Directory('lib').listSync(recursive: true, followLinks: false)) {
    if (entity is Link) throw StateError('源码包含软链 ${entity.path}');
    if (entity is File && entity.path.endsWith('.dart')) {
      files[p.split(entity.path).join('/')] = entity.readAsStringSync();
    }
  }
  return files;
}

// 独立枚举应扫描的路径，不从已加载的源码推算。工作区不套用 ignore，
// 并从索引中排除已在本地删除的文件。比较提交时完全不依赖工作区。
void _verifyCoverage(String? sha, Set<String> scanned) {
  final paths = sha == null
      ? _git(['ls-files', '--cached', '--others', '-z', '--', 'lib'])
      : _git(['ls-tree', '-r', '--name-only', '-z', sha, '--', 'lib']);
  final expected = paths
      .split('\x00')
      .where((file) =>
          file.endsWith('.dart') && (sha != null || File(file).existsSync()))
      .toSet();
  final missing = expected.difference(scanned);
  final unexpected = scanned.difference(expected);
  if (missing.isEmpty && unexpected.isEmpty) return;
  final label = sha ?? '当前工作区';
  _report('App 架构 · $label 扫描清单不符', [
    for (final path in missing) '漏扫 $path',
    for (final path in unexpected) '清单外 $path',
  ]);
  throw StateError('$label 漏扫 ${missing.length} 个，清单外 ${unexpected.length} 个');
}

List<Finding> _scan(Map<String, String> sources, String? sha) {
  if (!sources.containsKey('lib/main.dart')) {
    throw StateError('缺少 lib/main.dart');
  }
  final scan = Scan();
  for (final file in sources.keys.toList()..sort()) {
    scan.read(file, sources[file]!);
  }
  scan.check();
  _verifyCoverage(sha, scan.scannedFiles);
  return scan.findings;
}

String _describe(Finding item) =>
    '${item.rule}  ${item.file}:${item.line}  ${item.symbol} → ${item.target}';

String _clean(String text) => text.replaceAll(RegExp(r'[\x00-\x1f\x7f]'), ' ');

void _report(String title, List<String> lines) {
  stdout.writeln(title);
  for (final line in lines) {
    stdout.writeln('  ${_clean(line)}');
  }
  final summary = Platform.environment['GITHUB_STEP_SUMMARY'];
  if (summary == null || summary.isEmpty) return;
  const escape = HtmlEscape(HtmlEscapeMode.element);
  final preview =
      lines.take(30).map((s) => escape.convert(_clean(s))).join('\n');
  File(summary).writeAsStringSync(
      '### ${escape.convert(title)}\n\n<pre>$preview</pre>\n\n'
      '${lines.length > 30 ? '其余结果见任务日志。\n' : ''}',
      mode: FileMode.append);
}

Future<void> main(List<String> args) async {
  if (args.isEmpty || args.length > 2) {
    stderr.writeln(
        '用法 dart tool/architecture/check.dart <基准提交> [候选提交]，省略候选时读取工作区');
    exitCode = 64;
    return;
  }
  try {
    if (_git(['rev-parse', '--show-prefix']).trim().isNotEmpty) {
      throw StateError('请在 BeeCount 根目录执行');
    }
    final base = _commit(args.first);
    final head = args.length == 2 ? _commit(args.last) : null;
    final previous = await _snapshot(base);
    final candidate = head == null ? _workingTree() : await _snapshot(head);
    final before = _scan(previous, base);
    final after = _scan(candidate, head);
    final added = extra(before, after);
    final removed = extra(after, before);
    final stopped = added.where(blocks).length;
    _report(
        'App 架构 · 拦截 $stopped · 提示 ${added.length - stopped} · 移除 ${removed.length}',
        [
          '基准 $base  ${previous.length} 个 Dart 文件',
          '候选 ${head ?? "当前工作区"}  ${candidate.length} 个 Dart 文件',
          for (final f in added)
            '${blocks(f) ? "拦截" : "提示"} ${_describe(f)}  ${guidance[f.rule]}',
          for (final f in removed) '移除 ${_describe(f)}',
        ]);
    if (stopped > 0) exitCode = 1;
  } on Object catch (error) {
    stderr.writeln('架构检查未完成  ${_clean(error.toString())}');
    exitCode = 2;
  }
}
