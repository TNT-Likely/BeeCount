# BeeCount 本机模型验收构建

本机功能需要原生桥接产物和 Dart 构建开关。正式 App Release 默认包含原生桥接和本机模型下载入口，普通源码构建仍沿用现有服务商目录。权重由 App 在用户点击下载时获取，校验通过后才可选择本机服务商。

打开「AI小助手 → 服务商管理 → 本机」下载基础模型。聊天、文字记账和图片记账可在「按场景选择模型」中分别绑定。旧版本的本机绑定默认沿用 Qwen3.5 2B，模型选择仅保存在当前设备。

| 模型 | 基础权重 | 图片记账另需 | 合计 |
| --- | --- | --- | --- |
| Qwen3.5 2B | [Q4_K_M，1.28 GB](https://huggingface.co/unsloth/Qwen3.5-2B-GGUF/blob/f6d5376be1edb4d416d56da11e5397a961aca8ae/Qwen3.5-2B-Q4_K_M.gguf) | [F16，668 MB](https://huggingface.co/unsloth/Qwen3.5-2B-GGUF/blob/f6d5376be1edb4d416d56da11e5397a961aca8ae/mmproj-F16.gguf) | 1.95 GB |
| MiniCPM-V 4.7 1B | [Q4_K_M，672 MB](https://huggingface.co/openbmb/MiniCPM-V-4.7-1B-gguf/blob/e81247fa2eac0d99e43aeac55da199221959af15/MiniCPM-V-4_7-1B-Q4_K_M.gguf) | [F16 4x，901 MB](https://huggingface.co/openbmb/MiniCPM-V-4.7-1B-gguf/blob/e81247fa2eac0d99e43aeac55da199221959af15/mmproj-model-f16-4x.gguf) | 1.57 GB |

图片记账通过 `libmtmd` 编码图片，每个模型只加载配套的视觉扩展。基础权重与扩展均可独立清理。MiniCPM-V 4.7 1B 使用 OpenBMB 发布的 [GGUF 文件](https://modelscope.cn/models/OpenBMB/MiniCPM-V-4.7-1B-gguf)，按原宽高比将解码面积限制在 448 × 448 像素以内，避免 4x 投影器额外切片。

对照构建可追加 `--dart-define=BEECOUNT_LOCAL_AI_MODEL=0.8b`，只启用约 533 MB 的 [Qwen3.5 0.8B Q4_K_M 文本模型](https://huggingface.co/unsloth/Qwen3.5-0.8B-GGUF/blob/5aea8824cba95d22990acc6ea66c2c1909530650/Qwen3.5-0.8B-Q4_K_M.gguf)。

构建语音桥接后，「本机」页提供约 240 MB 的 SenseVoice Small INT8，可独立于文本权重安装、试转写和移除。安装后在「能力绑定 → 语音转文字」选择本机。将文本对话也选为本机时，原有语音记账流程在设备上完成转写、提取与保存。本机录音使用单声道 16 kHz PCM WAV。

SenseVoice Small 由 FunAudioLLM 开发，权重适用 FunASR Model License。App 从固定发布版本下载 ONNX 权重、词表和自检音频，安装前分别校验 SHA-256。转写使用 sherpa-onnx 2.0.4 C API，原生桥接产物附带运行库许可。 [原始模型](https://huggingface.co/FunAudioLLM/SenseVoiceSmall) · [模型许可](https://github.com/modelscope/FunASR/blob/main/MODEL_LICENSE) · [量化权重与示例](https://huggingface.co/csukuangfj/sherpa-onnx-sense-voice-zh-en-ja-ko-yue-2024-07-17/tree/2365baeacb507f821a0c8120fcee3d484dba7a07)

权重先从 Hugging Face 下载，连不上时改用魔搭上的同一份文件，国内网络可以直连。每个文件的站点和提交号固定在 `lib/ai/local/on_device_model.dart`，两处内容逐字节相同，下载后按同一个 SHA-256 校验；某个位置连不上、返回错误或文件对不上时换下一个，全部失败才提示下载中断。「本机」页底部的「下载源」可以改为优先使用魔搭或 Hugging Face。 [2B 魔搭副本](https://modelscope.cn/models/unsloth/Qwen3.5-2B-GGUF) · [0.8B 魔搭副本](https://modelscope.cn/models/unsloth/Qwen3.5-0.8B-GGUF) · [语音魔搭副本](https://modelscope.cn/models/WEAAEW/sherpa-onnx-sense-voice-zh-en-ja-ko-yue-2024-07-17)

## iOS

从 App 仓库根目录运行，使用现有 Flutter SDK 和 Xcode。需要 CMake 3.20 或更新版本。

```sh
flutter pub get
python3 native/local_ai/build.py ios
python3 native/local_ai/build_speech.py ios
BEECOUNT_LOCAL_AI=1 pod install --project-directory=ios
BEECOUNT_LOCAL_AI=1 flutter build ios --simulator --debug --dart-define=BEECOUNT_LOCAL_AI=true
```

XCFramework 包含 iOS arm64 及模拟器 arm64、x86_64，最低部署版本为 iOS 15.5。切回普通构建时，重新运行不带环境开关的 `pod install`，然后使用常规 Flutter 构建命令。

## Android

使用本机已安装的 NDK 编译 arm64-v8a 桥接。显式传入 NDK 路径即可复用默认 App 构建配置。

```sh
python3 native/local_ai/build.py android --ndk /path/to/android-ndk
python3 native/local_ai/build_speech.py android --ndk /path/to/android-ndk
BEECOUNT_LOCAL_AI=1 flutter build apk --debug --flavor dev --target-platform android-arm64 --dart-define=BEECOUNT_LOCAL_AI=true
```

桥接库的 ELF 加载段对齐到 16 KB。构建脚本将产物写入 Git 忽略的 `native/local_ai/artifacts/`，首次编译从固定的源码归档编译并核对 SHA-256。桥接随包保留 llama.cpp 的 MIT 许可证。

本机验收使用隔离 App 标识与合成账本。真机测试需要覆盖模型下载和恢复、断网时运行、连续请求、内存压力及账本工具准确率。
