import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';

import '../../agent/runtime/agent_execution_settings.dart';
import '../../agent/runtime/shared_preferences_agent_execution_settings_store.dart';
import '../providers/ai_provider_config.dart';
import '../providers/ai_provider_factory.dart';
import '../../services/system/logger_service.dart';
import 'ai_extraction_context.dart';
import 'bill_info.dart';
import 'json_response_parser.dart';
import 'prompt_builder.dart';
import 'spoken_amounts.dart';

/// AI 多模态记账底座 · 提取引擎。
///
/// 把 text / image / audio 输入 + [AiExtractionContext] 转换成
/// `List<BillInfo>`。这一层是 Layer 1 底座的对外契约,不依赖 Repository /
/// Riverpod / UI,可以独立单测。
abstract class AiExtractionEngine {
  /// 从文本提取账单信息。空 list 表示失败或无有效账单。
  ///
  /// [billGuard] 前置过滤段，截图/自动路径传入 [PromptBuilder.billGuardForImage]，
  /// 聊天等主动输入传空字符串。
  Future<List<BillInfo>> extractFromText(
    String text,
    AiExtractionContext context, {
    String billGuard = '',
  });

  /// 从图片提取账单信息。空 list 表示失败或无有效账单。
  ///
  /// [billGuard] 前置过滤段，截图/自动路径传入 [PromptBuilder.billGuardForImage]，
  /// 手动选图等主动输入传空字符串。
  Future<List<BillInfo>> extractFromImage(
    File image,
    AiExtractionContext context, {
    String billGuard = '',
  });

  /// 从音频提取账单信息(语音转文字 → 文本提取)。
  /// [onTranscribed] 仅在整段录音转写成功后、提取账单之前触发。
  Future<AudioExtractionResult> extractFromAudio(
    File audio,
    AiExtractionContext context, {
    Future<void> Function(String text)? onTranscribed,
  });

  /// 仅语音转文字,不提取账单。
  Future<String?> speechToText(File audio);
}

/// 音频提取结果(同时返回识别出的原始文本,便于 UI 展示)
class AudioExtractionResult {
  final List<BillInfo> bills;
  final String? recognizedText;

  const AudioExtractionResult({
    this.bills = const [],
    this.recognizedText,
  });
}

/// 语音账单提取失败异常：携带已完成转写的 [recognizedText]，
/// 让调用方在展示真实失败原因的同时不丢失用户语音原文。
class AudioExtractionException implements Exception {
  final Object cause;
  final String? recognizedText;

  const AudioExtractionException(this.cause, {this.recognizedText});

  @override
  String toString() => cause.toString();
}

/// 默认实现:`PromptBuilder` + `AIProviderFactory` + `JsonResponseParser`。
class DefaultAiExtractionEngine implements AiExtractionEngine {
  static const String _tag = 'AiExtraction';

  final PromptBuilder _promptBuilder;
  final JsonResponseParser _parser;

  const DefaultAiExtractionEngine({
    PromptBuilder promptBuilder = const PromptBuilder(),
    JsonResponseParser parser = const JsonResponseParser(),
  })  : _promptBuilder = promptBuilder,
        _parser = parser;

  @override
  Future<List<BillInfo>> extractFromText(
    String text,
    AiExtractionContext context, {
    String billGuard = '',
  }) async {
    if (text.trim().isEmpty) {
      logger.warning(_tag, '输入文本为空');
      return const [];
    }
    try {
      final prompt = _promptBuilder.build(
        context: context,
        inputSource: '从以下支付账单文本中',
        billGuard: billGuard,
        ocrText: text,
      );
      logger.debug(_tag, '文本 prompt 长度: ${prompt.length}');

      final hasCustomPrompt = context.customPromptTemplate != null &&
          context.customPromptTemplate!.trim().isNotEmpty;
      final onDevicePrompt = hasCustomPrompt
          ? null
          : _promptBuilder.buildCompactForOnDeviceText(
              context: context,
              ocrText: text,
              billGuard: billGuard,
            );

      AgentThinkingMode bookkeepingThinkingMode = AgentThinkingMode.off;
      try {
        final settings = await SharedPreferencesAgentExecutionSettingsStore(
          getPreferences: SharedPreferences.getInstance,
        ).read();
        bookkeepingThinkingMode = settings.bookkeepingThinkingMode;
      } catch (_) {
        // Fallback to off in headless tests without SharedPreferences binding.
      }

      final response = await AIProviderFactory.chat(
        prompt,
        scene: AICapabilityType.text,
        thinkingMode: bookkeepingThinkingMode,
        onDevicePrompt: onDevicePrompt,
        onDeviceMaxTokens: 320,
        onDeviceTimeout: const Duration(seconds: 90),
        temperature: 0.3,
        logTag: _tag,
      );
      return _parser.parse(response);
    } on AIException catch (e) {
      logger.warning(_tag, '文本账单提取失败: ${e.message}');
      rethrow;
    } catch (e, st) {
      logger.error(_tag, '文本账单提取异常', e, st);
      rethrow;
    }
  }

  @override
  Future<List<BillInfo>> extractFromImage(
    File image,
    AiExtractionContext context, {
    String billGuard = '',
  }) async {
    if (!await image.exists()) {
      logger.warning(_tag, '图片文件不存在');
      return const [];
    }
    try {
      final prompt = _promptBuilder.build(
        context: context,
        inputSource: '分析支付账单截图，从中',
        billGuard: billGuard,
      );
      logger.debug(_tag, '图片 prompt 长度: ${prompt.length}');
      logger.debug(_tag, '完整 prompt:\n$prompt');

      final hasCustomPrompt = context.customPromptTemplate != null &&
          context.customPromptTemplate!.trim().isNotEmpty;
      final onDevicePrompt = hasCustomPrompt
          ? null
          : _promptBuilder.buildCompactForOnDeviceVision(context: context);

      final response = await AIProviderFactory.vision(
        image,
        prompt,
        onDevicePrompt: onDevicePrompt,
        logTag: _tag,
      );
      return _parser.parse(response);
    } on AIException catch (e) {
      logger.warning(_tag, '图片账单提取失败: ${e.message}');
      rethrow;
    } catch (e, st) {
      logger.error(_tag, '图片账单提取异常', e, st);
      rethrow;
    }
  }

  @override
  Future<AudioExtractionResult> extractFromAudio(
    File audio,
    AiExtractionContext context, {
    Future<void> Function(String text)? onTranscribed,
  }) async {
    if (!await audio.exists()) {
      logger.warning(_tag, '音频文件不存在');
      return const AudioExtractionResult();
    }
    String? recognizedText;
    try {
      logger.info(_tag, '步骤1: 语音转文字');
      final recognition = await AIProviderFactory.recognizeSpeech(
        audio,
        logTag: _tag,
      );
      recognizedText = recognition.text;
      if (recognizedText.trim().isEmpty) {
        logger.warning(_tag, '语音识别结果为空');
        return const AudioExtractionResult();
      }

      await onTranscribed?.call(recognizedText);
      final amounts = recognition.onDevice
          ? SpokenAmounts.fromTranscript(recognizedText)
          : null;
      if (amounts?.isEmpty == true) {
        logger.warning(_tag, '本机转写没有明确金额，跳过记账');
        return AudioExtractionResult(recognizedText: recognizedText);
      }
      logger.info(_tag, '步骤2: 提取账单信息');
      final bills = await extractFromText(
        recognizedText,
        context,
        billGuard:
            recognition.onDevice ? PromptBuilder.billGuardForLocalSpeech : '',
      );
      final matched = amounts?.matchingBills(bills) ?? bills;
      if (matched.length != bills.length) {
        logger.warning(_tag, '提取金额与本机转写不符，跳过无依据的账单', {
          'rejected': bills.length - matched.length,
        });
      }
      return AudioExtractionResult(
        bills: matched,
        recognizedText: recognizedText,
      );
    } on AIException catch (e) {
      logger.warning(_tag, '语音账单提取失败: ${e.message}');
      if (recognizedText != null && recognizedText.trim().isNotEmpty) {
        throw AudioExtractionException(e, recognizedText: recognizedText);
      }
      rethrow;
    } catch (e, st) {
      logger.error(_tag, '语音账单提取异常', e, st);
      if (e is AudioExtractionException) rethrow;
      if (recognizedText != null && recognizedText.trim().isNotEmpty) {
        throw AudioExtractionException(e, recognizedText: recognizedText);
      }
      rethrow;
    }
  }

  @override
  Future<String?> speechToText(File audio) async {
    if (!await audio.exists()) {
      logger.warning(_tag, '音频文件不存在');
      return null;
    }
    try {
      final text = await AIProviderFactory.speechToText(audio, logTag: _tag);
      return text.trim().isEmpty ? null : text;
    } on AIException catch (e) {
      logger.warning(_tag, '语音转文字失败: ${e.message}');
      return null;
    } catch (e, st) {
      logger.error(_tag, '语音转文字异常', e, st);
      return null;
    }
  }
}
