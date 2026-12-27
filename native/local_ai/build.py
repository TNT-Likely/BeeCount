#!/usr/bin/env python3
"""Build the optional, CPU-only llama.cpp bridge for BeeCount."""

import argparse
import os
from pathlib import Path
import shutil
import subprocess

from framework_plist import write_framework_plist


SOURCE = Path(__file__).resolve().parent
ARTIFACTS = SOURCE / 'artifacts'


def run(*args):
    subprocess.run([str(arg) for arg in args], check=True, env=os.environ)


def build(args, name, *options):
    destination = args.build_dir / name
    source_override = (
        [f'-DFETCHCONTENT_SOURCE_DIR_LLAMA={args.llama_source.resolve()}']
        if args.llama_source else []
    )
    run(args.cmake, '-S', SOURCE, '-B', destination,
        '-DCMAKE_BUILD_TYPE=Release', *source_override, *options)
    run(args.cmake, '--build', destination, '--config', 'Release',
        '--parallel', args.jobs, '--target', 'BeeCountLlama')
    upstream = args.llama_source or destination / '_deps/llama-src'
    ARTIFACTS.mkdir(parents=True, exist_ok=True)
    shutil.copy2(upstream / 'LICENSE', ARTIFACTS / 'llama.cpp-LICENSE.txt')
    return destination


def android(args):
    if args.ndk is None:
        raise SystemExit('Specify --ndk or ANDROID_NDK_HOME.')
    toolchain = args.ndk.resolve() / 'build/cmake/android.toolchain.cmake'
    if not toolchain.is_file():
        raise SystemExit(f'Android NDK toolchain unavailable: {toolchain}')
    destination = build(args, 'android-arm64',
                        f'-DCMAKE_TOOLCHAIN_FILE={toolchain}',
                        '-DANDROID_ABI=arm64-v8a', '-DANDROID_PLATFORM=android-24',
                        '-DANDROID_STL=c++_static',
                        '-DGGML_CPU_ARM_ARCH=armv8.2-a+fp16+dotprod')
    output = ARTIFACTS / 'android/arm64-v8a'
    output.mkdir(parents=True, exist_ok=True)
    library = output / 'libbeecount_llama.so'
    strip = next(args.ndk.glob('toolchains/llvm/prebuilt/*/bin/llvm-strip'))
    run(strip, '--strip-unneeded', '-o', library,
        destination / 'libbeecount_llama.so')
    assets = ARTIFACTS / 'android/assets'
    assets.mkdir(parents=True, exist_ok=True)
    shutil.copy2(ARTIFACTS / 'llama.cpp-LICENSE.txt', assets)


def ios(args):
    def framework(sdk, architecture):
        destination = build(args, f'{sdk}-{architecture}', '-G', 'Unix Makefiles',
                            '-DCMAKE_SYSTEM_NAME=iOS',
                            f'-DCMAKE_OSX_SYSROOT={sdk}',
                            f'-DCMAKE_OSX_ARCHITECTURES={architecture}',
                            '-DCMAKE_OSX_DEPLOYMENT_TARGET=15.5')
        return destination / 'BeeCountLlama.framework'

    device = framework('iphoneos', 'arm64')
    simulator_arm = framework('iphonesimulator', 'arm64')
    simulator_x86 = framework('iphonesimulator', 'x86_64')
    simulator = args.build_dir / 'ios-simulator-universal/BeeCountLlama.framework'
    shutil.copytree(simulator_arm, simulator, dirs_exist_ok=True)
    run('xcrun', 'lipo', '-create', simulator_arm / 'BeeCountLlama',
        simulator_x86 / 'BeeCountLlama', '-output', simulator / 'BeeCountLlama')
    output = ARTIFACTS / 'ios/BeeCountLlama.xcframework'
    output.parent.mkdir(parents=True, exist_ok=True)
    # Let xcodebuild finish before replacing a usable artifact.
    temporary = args.build_dir / 'BeeCountLlama.xcframework'
    if temporary.exists():
        shutil.rmtree(temporary)
    run('xcodebuild', '-create-xcframework', '-framework', device,
        '-framework', simulator, '-output', temporary)
    if output.exists():
        shutil.rmtree(output)
    shutil.move(temporary, output)
    for framework in output.rglob('*.framework'):
        write_framework_plist(framework, 'com.tntlikely.beecount.llama')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('target', choices=('host', 'android', 'ios'))
    parser.add_argument('--cmake', default='cmake')
    parser.add_argument('--ndk', type=Path, default=os.environ.get('ANDROID_NDK_HOME'))
    parser.add_argument('--llama-source', type=Path)
    parser.add_argument('--build-dir', type=Path, default=SOURCE.parent.parent / '.tmp/local-ai')
    parser.add_argument('--jobs', type=int, default=4)
    args = parser.parse_args()
    args.build_dir = args.build_dir.resolve()
    if args.target == 'android':
        android(args)
    elif args.target == 'ios':
        ios(args)
    else:
        build(args, 'host')


if __name__ == '__main__':
    main()
