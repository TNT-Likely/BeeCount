#!/usr/bin/env python3
"""Read Google Play build numbers or upload the official AAB to production."""
from __future__ import annotations

import argparse
import json
import os
from pathlib import Path
import sys

from release_floor import number, record_delivery


PACKAGE_NAME = "com.tntlikely.beecount"
SCOPE = "https://www.googleapis.com/auth/androidpublisher"


def play_client():
    from google.oauth2 import service_account
    from googleapiclient.discovery import build

    credentials = service_account.Credentials.from_service_account_info(
        json.loads(os.environ["GOOGLE_PLAY_SERVICE_ACCOUNT_JSON"]), scopes=[SCOPE],
    )
    return build("androidpublisher", "v3", credentials=credentials, cache_discovery=False)


def open_edit(service):
    edits = service.edits()
    edit_id = edits.insert(packageName=PACKAGE_NAME, body={}).execute()["id"]
    return edits, {"packageName": PACKAGE_NAME, "editId": edit_id}


def published_floor(service) -> int:
    edits, target = open_edit(service)
    try:
        bundles = edits.bundles().list(**target).execute().get("bundles", [])
        apks = edits.apks().list(**target).execute().get("apks", [])
        tracks = edits.tracks().list(**target).execute().get("tracks", [])
        codes = [number(item["versionCode"]) for item in [*bundles, *apks]]
        codes.extend(
            number(code)
            for track in tracks
            for release in track.get("releases", [])
            for code in release.get("versionCodes", [])
        )
        return max(codes, default=0)
    finally:
        edits.delete(**target).execute()


def upload_bundle(service, media, expected_code: int) -> None:
    edits, target = open_edit(service)
    bundle = edits.bundles().upload(**target, media_body=media).execute()
    code = number(bundle["versionCode"])
    if code != expected_code:
        raise ValueError(f"Google Play 接收的 versionCode {code} 与构建号 {expected_code} 不符")
    # The uploaded number may be consumed even if a later track operation fails.
    record_delivery("android", code)
    edits.tracks().update(
        **target, track="production",
        body={"releases": [{"versionCodes": [str(code)], "status": "completed"}]},
    ).execute()
    edits.commit(**target).execute()
    print(f"Google Play 已接收 versionCode {code} 并提交 production 编辑")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    commands.add_parser("floor")
    upload = commands.add_parser("upload")
    upload.add_argument("bundle", type=Path)
    upload.add_argument("code", type=number)
    args = parser.parse_args()
    try:
        service = play_client()
        os.environ.pop("GOOGLE_PLAY_SERVICE_ACCOUNT_JSON", None)
        if args.command == "floor":
            print(published_floor(service))
        else:
            from googleapiclient.http import MediaFileUpload

            if not args.bundle.is_file():
                raise ValueError("缺少待上传的 AAB")
            media = MediaFileUpload(str(args.bundle), mimetype="application/octet-stream", resumable=True)
            upload_bundle(service, media, args.code)
    except ValueError as error:
        print(f"Google Play 操作失败：{error}", file=sys.stderr)
        return 1
    except Exception as error:
        status = getattr(getattr(error, "resp", None), "status", None)
        detail = f"HTTP {status} {getattr(error, 'reason', '')}" if status else type(error).__name__
        print(f"Google Play 操作失败：{detail}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
