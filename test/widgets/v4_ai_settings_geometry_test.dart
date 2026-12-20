import 'dart:convert';
import 'dart:io';
import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final f = jsonDecode(
          File('test/fixtures/v4-ai-settings-geometry.json').readAsStringSync())
      as Map;
  test('AI设置使用的线性图标均实际随包提供', () {
    for (final name in [
      'MessageSquare',
      'Images',
      'Mic',
      'Cloud',
      'Sparkles',
      'Circle',
      'CircleCheck',
      'Pencil'
    ]) {
      final file = File('packages/beecount_ui/assets/icons/$name.svg');
      expect(file.existsSync(), isTrue, reason: name);
      expect(file.readAsStringSync(), contains('viewBox="0 0 24 24"'));
    }
  });
  for (final size in [const Size(398, 844), const Size(320, 568)]) {
    testWidgets('能力行与授权正文对齐冻结HTML $size', (t) async {
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      await t.pumpWidget(MaterialApp(
          theme: beeTheme(),
          home: Scaffold(
              body: Column(children: [
            BeeSurface(
                padding: EdgeInsets.symmetric(
                    horizontal: (f['cardPadding'] as num).toDouble()),
                child: BeeAICapabilityRow(
                    title: '文本对话',
                    description: '选择文本能力',
                    providerName: '默认服务商',
                    icon: const BeeLineIcon('MessageSquare'),
                    onSelect: () {})),
            BeeAIConsentContent(
                description: '完整原授权内容', policyLabel: '隐私政策', onPolicy: () {}),
          ]))));
      expect(t.widget<Text>(find.text('文本对话')).style!.fontSize, f['titleFont']);
      expect(t.widget<Text>(find.text('选择文本能力')).style!.fontSize,
          f['descriptionFont']);
      final provider = find.text('默认服务商');
      expect(t.widget<Text>(provider).style!.fontSize, f['providerFont']);
      expect(
          t
              .getSize(
                  find.ancestor(of: provider, matching: find.byType(Row)).first)
              .width,
          f['providerControlWidth']);
      expect(t.widget<Text>(find.text('完整原授权内容')).style!.fontSize,
          f['consentFont']);
      expect(t.widget<Text>(find.text('完整原授权内容')).style!.height,
          f['consentLineHeight']);
      expect(t.takeException(), isNull);
    });
  }

  for (final (width, scale) in [(398.0, 1.0), (320.0, 1.4)]) {
    testWidgets('本机模型名称可完整显示 $width × $scale', (t) async {
      t.view.physicalSize = Size(width, 568);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      const providers = ['本机 · Qwen3.5 2B', '本机 · SenseVoice Small'];
      await t.pumpWidget(MaterialApp(
        theme: beeTheme(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scale),
          ),
          child: child!,
        ),
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 17),
            child: BeeSurface(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final provider in providers)
                    BeeAICapabilityRow(
                      title: '语音转文字',
                      description: '用于语音记账',
                      providerName: provider,
                      icon: const BeeLineIcon('Mic'),
                      onSelect: () {},
                    ),
                ],
              ),
            ),
          ),
        ),
      ));

      for (final provider in providers) {
        final rendered = t.renderObject<RenderParagraph>(find.text(provider));
        expect(rendered.didExceedMaxLines, isFalse);
        expect(
          rendered.getBoxesForSelection(TextSelection(
              baseOffset: provider.length - 1, extentOffset: provider.length)),
          isNotEmpty,
          reason: '模型名最后一个字符应实际参与绘制',
        );
      }
      expect(t.takeException(), isNull);
    });
  }
}
