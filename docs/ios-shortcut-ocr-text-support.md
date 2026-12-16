# iOS 快捷指令 - 文本 OCR 支持

## 📝 功能概述

在原有的**图片识别**路径基础上，新增**文本识别**路径。当 iOS 快捷指令使用"从图像中提取文本"功能完成 OCR 后，可以直接传递文本给 BeeCount，跳过应用内的图片识别步骤，直接调用 AI Provider 进行账单信息提取。

## 🔄 两种模式对比

### 模式 1：图片识别（原有路径）

```
快捷指令截图
    ↓
AutoBillingAppIntent (screenshot 参数)
    ↓
保存图片（原图 + 1920px 识别副本）
    ↓
发送图片路径到 Flutter
    ↓
Flutter: processScreenshot()
    ↓
AI Provider 视觉识别
    ↓
提取账单信息 + 保存交易 + 保存附件
```

**优点**：保留原图作为附件，完整记录  
**缺点**：需要传输图片文件，AI 视觉识别成本较高

---

### 模式 2：文本识别（新增路径）✨

```
快捷指令截图
    ↓
快捷指令: "从图像中提取文本"
    ↓
AutoBillingAppIntent (text 参数)
    ↓
发送文本到 Flutter
    ↓
Flutter: processText()
    ↓
AI Provider 文本提取（无需视觉识别）
    ↓
提取账单信息 + 保存交易
```

**优点**：
- 🚀 **更快**：跳过图片保存和视觉识别，直接文本分析
- 💰 **更省**：AI 文本模型比视觉模型便宜
- 📉 **更轻**：只传输文本，无需传输图片文件

**缺点**：
- 不保存原图附件
- 依赖 iOS 系统 OCR 质量

## 🛠️ 代码修改说明

### iOS 端修改

**文件**：`ios/Runner/AutoBillingAppIntent.swift`

#### 1. 添加文本参数

```swift
// 接收文本参数（快捷指令 OCR 提取的文本）
@Parameter(title: "文本")
var text: String?
```

#### 2. 优先处理文本

```swift
@MainActor
func perform() async throws -> some IntentResult {
    // 优先处理文本参数（快捷指令已经完成 OCR）
    if let text = text, !text.isEmpty {
        print("[AppIntent] 收到文本参数，长度: \(text.count)")
        
        // 发送文本事件到 Flutter
        let eventData = try JSONSerialization.data(withJSONObject: [
            "action": "auto-billing",
            "text": text,
        ])
        AppIntentsBridge.sendEvent(String(decoding: eventData, as: UTF8.self))
        await AppIntentsBridge.waitForBillingComplete()
        return .result()
    }
    
    // 如果没有文本，处理图片参数（原有逻辑）
    if let screenshot = screenshot {
        // ... 图片处理逻辑
    }
}
```

#### 3. 更新参数摘要

```swift
static var parameterSummary: some ParameterSummary {
    Summary("识别\(\.$text)或\(\.$screenshot)中的支付信息")
}
```

---

### Flutter 端修改

**文件**：`lib/services/platform/app_link_service.dart`

#### 1. 扩展事件处理逻辑

```dart
Future<void> _handleAppIntent(String event) async {
  try {
    final data = jsonDecode(event) as Map<String, dynamic>;
    final action = data['action'] as String?;

    if (action == 'auto-billing') {
      // 优先处理文本参数（快捷指令已完成 OCR）
      final text = data['text'] as String?;
      if (text != null && text.isNotEmpty) {
        logger.info('AppLink', '处理快捷指令文本: 长度=${text.length}');
        await _handleTextBilling(text);
        return;
      }
      
      // 处理图片参数（原有逻辑）
      final imagePath = data['imagePath'] as String?;
      if (imagePath != null && imagePath.isNotEmpty) {
        logger.info('AppLink', '处理快捷指令图片: $imagePath');
        await _handleScreenshotBilling(imagePath,
            recognitionImagePath: data['recognitionImagePath'] as String?);
        return;
      }
      
      logger.warning('AppLink', 'auto-billing 未提供文本或图片路径');
    }
  } catch (e, st) {
    logger.error('AppLink', '解析 AppIntent 事件失败', e, st);
  }
}
```

#### 2. 添加文本处理方法

```dart
/// 处理快捷指令文本记账（快捷指令已完成 OCR）
Future<void> _handleTextBilling(String text) async {
  try {
    await _autoBillingService.processText(
      text,
      showNotification: true,
    );
    logger.info('AppLink', '快捷指令文本记账完成');
  } catch (e, st) {
    logger.error('AppLink', '快捷指令文本记账失败', e, st);
  } finally {
    // iOS: 通知 Swift AppIntent 处理完成
    if (Platform.isIOS) {
      try {
        await _methodChannel.invokeMethod('notifyBillingComplete');
      } catch (e) {
        logger.warning('AppLink', '通知 Swift 完成信号失败: $e');
      }
    }
  }
}
```

## 📱 iOS 快捷指令配置示例

### 方式 1：纯图片模式（原有）

```
1. 获取"最新截图"
2. 运行"截图自动记账" AppIntent
   - 截图: [最新截图]
```

---

### 方式 2：文本模式（新增）✨

```
1. 获取"最新截图"
2. 从 [最新截图] 中提取文本
3. 运行"截图自动记账" AppIntent
   - 文本: [提取的文本]
```

**说明**：
- 步骤 2 使用 iOS 系统的 OCR 功能
- 文本会直接传递给 BeeCount，无需传图片
- AI 只需做文本分析，不需要视觉识别

---

### 方式 3：混合模式（推荐）⭐

```
1. 获取"最新截图"
2. 从 [最新截图] 中提取文本
3. 如果 [提取的文本] 有任何值
   - 运行"截图自动记账" AppIntent
     - 文本: [提取的文本]
4. 否则
   - 运行"截图自动记账" AppIntent
     - 截图: [最新截图]
```

**优势**：
- OCR 成功时使用文本模式（快速 + 省钱）
- OCR 失败时回退到图片模式（保证可用性）
- 自动适应不同场景

## 🔍 技术细节

### 参数优先级

在 `AutoBillingAppIntent.swift` 中：

1. **优先检查 `text` 参数**
   - 如果存在且非空，发送文本事件，完成
   
2. **其次检查 `screenshot` 参数**
   - 如果 text 为空，处理图片

3. **都不存在时**
   - 发送空事件（兼容旧版本）

### 事件格式

**文本事件**：
```json
{
  "action": "auto-billing",
  "text": "支付宝收款 ¥123.45\n商家：XX餐厅\n时间：2026-12-16 14:30"
}
```

**图片事件**：
```json
{
  "action": "auto-billing",
  "imagePath": "/tmp/shortcut_screenshot_xxx.jpg",
  "recognitionImagePath": "/tmp/shortcut_recognition_xxx.jpg"
}
```

### 后台执行保证

两种模式都使用相同的后台执行机制：

1. `openAppWhenRun = false` - 不唤醒 App
2. `waitForBillingComplete()` - 等待 Flutter 处理完成
3. `notifyBillingComplete` - Flutter 完成后通知 iOS
4. 25 秒超时保护（iOS 30 秒硬限制）

## ⚠️ 注意事项

1. **文本模式不保存附件**
   - 只有图片模式会保存原图作为附件
   - 如需附件，使用图片模式或混合模式

2. **OCR 质量**
   - 文本模式依赖 iOS 系统 OCR
   - 对于复杂布局或低质量截图，图片模式可能更准确

3. **AI 配置要求**
   - 文本模式需要配置 `AICapabilityType.text`
   - 图片模式需要配置 `AICapabilityType.vision`
   - 两者可以配置不同的 AI Provider

4. **向后兼容**
   - 现有的图片快捷指令无需修改，继续正常工作
   - 新参数 `text` 是可选的，不影响旧版本

## 🎯 使用建议

**推荐使用混合模式**：
- 大部分情况用文本模式（快 + 省）
- OCR 失败时自动回退到图片模式
- 在快捷指令中加入条件判断即可实现

**图片模式适用场景**：
- 需要保存原图附件
- 截图包含重要的视觉信息
- OCR 质量不佳的场景

**文本模式适用场景**：
- 纯文字账单（支付宝、微信支付通知）
- 追求速度和成本优化
- 不需要保存原图

## 📊 性能对比（预估）

| 指标 | 图片模式 | 文本模式 |
|------|---------|---------|
| 总耗时 | 4-9 秒 | 2-4 秒 |
| AI 成本 | 视觉识别 | 文本分析 |
| 传输大小 | 几百 KB - 几 MB | 几 KB |
| 附件保存 | ✅ 是 | ❌ 否 |
| OCR 质量 | AI 模型 | iOS 系统 |

## 🔗 相关文件

- `ios/Runner/AutoBillingAppIntent.swift` - iOS AppIntent 实现
- `ios/Runner/AppIntentsBridge.swift` - iOS ↔ Flutter 桥接
- `lib/services/platform/app_link_service.dart` - Flutter 事件处理
- `lib/services/automation/auto_billing_service.dart` - 自动记账核心逻辑
