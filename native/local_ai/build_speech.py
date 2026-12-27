#!/usr/bin/env python3
"""Prepare the optional SenseVoice bridge from pinned Sherpa-ONNX releases."""

import argparse
import hashlib
import os
from pathlib import Path
import shutil
import subprocess
import tarfile
import urllib.request

from framework_plist import write_framework_plist


HERE = Path(__file__).resolve().parent
ARTIFACTS = HERE / 'artifacts' / 'speech'
VERSION = '2.0.4'
ORT_VERSION = '1.28.2'
PACKAGES = {
    'ios': ('sherpa_onnx_ios', '80e6a595155acdcf12fa5027668b697979e97ae2b9cda05de640fa5b4e386a07'),
    'android': ('sherpa_onnx_android_arm64', '8aab5f9db91711210e61eb059ac9f15d674101f595136a96aa07fc9feab84e92'),
    'macos': ('sherpa_onnx_macos', '2ac069adc9a24f51c09d81b3fbb9dd0def250ee4d756f735b07cd8b31a97f5c7'),
}
ORT_NOTICES = {
    'LICENSE': ('onnxruntime-LICENSE.txt', '2f07c72751aed99790b8a4869cf2311df85a860b22ded05fa22803587a48922c'),
    'ThirdPartyNotices.txt': ('onnxruntime-ThirdPartyNotices.txt', '0e07b95f3a8d6230037707c5c4a2b554d12c4cb67369669ac255635528ffcee2'),
}


def sha(path):
    with path.open('rb') as file:
        return hashlib.file_digest(file, 'sha256').hexdigest()


def fetch(url, path, expected):
    if path.is_file() and sha(path) == expected:
        return path
    partial = path.with_suffix(path.suffix + '.download')
    with urllib.request.urlopen(url, timeout=30) as response, partial.open('wb') as file:
        shutil.copyfileobj(response, file)
    if sha(partial) != expected:
        partial.unlink()
        raise ValueError(f'Unexpected SHA-256 for {path.name}')
    partial.replace(path)
    return path


def prepare(target, cache):
    package, expected = PACKAGES[target]
    archive = fetch(f'https://pub.dev/api/archives/{package}-{VERSION}.tar.gz',
                    cache / f'{target}-{VERSION}.tar.gz', expected)
    unpacked = cache / f'vendor-{target}'
    with tarfile.open(archive, 'r:gz') as tar:
        tar.extractall(unpacked, filter='data')
    return unpacked


def compile_bridge(*args):
    subprocess.run([str(arg) for arg in args], check=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('target', choices=('host', 'ios', 'android'))
    parser.add_argument('--ndk', type=Path, default=os.environ.get('ANDROID_NDK_HOME'))
    parser.add_argument('--build-dir', type=Path, default=HERE.parent.parent / '.tmp/local-speech')
    args = parser.parse_args()
    cache = args.build_dir.resolve()
    cache.mkdir(parents=True, exist_ok=True)
    include = ARTIFACTS / 'include'
    header = include / 'sherpa-onnx/c-api/c-api.h'
    header.parent.mkdir(parents=True, exist_ok=True)
    fetch(f'https://raw.githubusercontent.com/k2-fsa/sherpa-onnx/v{VERSION}/sherpa-onnx/c-api/c-api.h',
          header, '584fab7e0a2e5efc2655fcf181f5949bf2fb506fbec0994c042cdf57b3ed277b')
    source = HERE / 'local_speech.cpp'
    common = ('-O2', '-std=c++17', '-fvisibility=hidden', '-I', include, source)
    upstream = prepare('macos' if args.target == 'host' else args.target, cache)
    license_file = ARTIFACTS / 'sherpa-onnx-LICENSE.txt'
    shutil.copy2(upstream / 'LICENSE', license_file)
    licenses = [license_file]
    for source_name, (file_name, expected) in ORT_NOTICES.items():
        path = fetch(f'https://raw.githubusercontent.com/microsoft/onnxruntime/v{ORT_VERSION}/{source_name}',
                     ARTIFACTS / file_name, expected)
        licenses.append(path)

    if args.target == 'ios':
        framework = 'SherpaOnnxC.xcframework'
        shutil.copytree(upstream / 'ios/sherpa_onnx_ios' / framework,
                        ARTIFACTS / 'ios' / framework, dirs_exist_ok=True)
        for slice_framework in (ARTIFACTS / 'ios' / framework).rglob('*.framework'):
            write_framework_plist(slice_framework, 'com.tntlikely.beecount.speech')
    elif args.target == 'host':
        native = upstream / 'macos/sherpa_onnx_macos/sherpa-onnx.xcframework/macos-arm64_x86_64'
        runtime = cache / 'libsherpa-onnx-c-api.dylib'
        shutil.copy2(native / runtime.name, runtime)
        sdk = subprocess.check_output(['xcrun', '--sdk', 'macosx', '--show-sdk-path'],
                                      text=True).strip()
        compile_bridge('xcrun', '--sdk', 'macosx', 'clang++', '-isysroot', sdk,
                       '-dynamiclib', *common, runtime,
                       '-Wl,-rpath,@loader_path', '-o', cache / 'libBeeCountSpeech.dylib')
    else:
        if args.ndk is None:
            parser.error('Specify --ndk or ANDROID_NDK_HOME for Android')
        toolchain = next(args.ndk.glob('toolchains/llvm/prebuilt/*/bin/aarch64-linux-android24-clang++'))
        vendor_libs = upstream / 'android/src/main/jniLibs/arm64-v8a'
        output = ARTIFACTS / 'android/arm64-v8a'
        output.mkdir(parents=True, exist_ok=True)
        for library in ('libsherpa-onnx-c-api.so', 'libonnxruntime.so'):
            shutil.copy2(vendor_libs / library, output / library)
        compile_bridge(toolchain, '-shared', '-fPIC', '-static-libstdc++', *common,
                       output / 'libsherpa-onnx-c-api.so',
                       '-Wl,-z,max-page-size=16384', '-Wl,-z,common-page-size=16384',
                       '-o', output / 'libbeecount_speech.so')
        assets = ARTIFACTS / 'android/assets'
        assets.mkdir(parents=True, exist_ok=True)
        for path in licenses:
            shutil.copy2(path, assets)


if __name__ == '__main__':
    main()
