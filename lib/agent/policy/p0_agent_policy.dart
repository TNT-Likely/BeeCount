import 'package:agentcore/agentcore.dart';

/// The policy only permits narrowly scoped, user-authorized local writes.
/// It has no delete/budget-write permission.
final class P0AgentPolicy implements AgentPolicy {
  const P0AgentPolicy();

  /// Returns whether the current user message explicitly asks the agent to
  /// remember something. This signal is intentionally narrow: a model's
  /// unsolicited memory tool call must not become implicit consent.
  static bool hasExplicitMemoryIntent(String text) {
    final normalized = text.trim().toLowerCase();
    if (normalized.isEmpty) return false;
    if (RegExp(
      r'不要记住|别记住|不许记住|不用记住|不要保存|无需保存|'
      r"do not remember|don't remember|do not save|don't save",
    ).hasMatch(normalized)) {
      return false;
    }
    return RegExp(
      r'记住|记一下|记下来|不要忘记|别忘了|保存.*记忆|'
      r'(?:请|帮我|把)?(?:忘记|忘掉|删除|清除).*(?:记忆|信息|这条|它|名字|住址)|'
      r'remember|memorize|save.*memory|'
      r'(?:please\s+)?(?:forget|delete|clear).*(?:memory|this|that|it|name|address)|'
      r'기억',
    ).hasMatch(normalized);
  }

  static const readTools = {
    'query_transactions',
    'get_period_overview',
    'get_spending_trend',
    'get_category_breakdown',
    'get_budget_status',
    'get_recurring_transactions',
  };

  static const ledgerWriteTools = {
    'record_transaction_from_text',
    'update_transaction',
    'create_category',
  };

  @override
  AgentPolicyDecision decide(AgentRequest request, AgentToolCall call) {
    if (_isCrossLedger(request, call)) {
      return const AgentPolicyDecision.deny('工具不能跨账本访问数据。');
    }
    if (readTools.contains(call.name)) {
      return const AgentPolicyDecision.allow();
    }
    if (!request.scope.allowsMutations) {
      return const AgentPolicyDecision.deny('推荐分析与追问仅允许只读查询。');
    }

    if (call.name == 'record_transaction_from_text') {
      if (!request.scope.isForeground) {
        return const AgentPolicyDecision.deny('后台任务不能直接记账。');
      }
      return _hasCurrentUserSourceText(request, call)
          ? const AgentPolicyDecision.allow()
          : const AgentPolicyDecision.deny('记账来源必须是当前用户消息。');
    }

    if (call.name == 'update_transaction' || call.name == 'create_category') {
      if (!request.scope.isForeground || request.scope.ledgerId == null) {
        return const AgentPolicyDecision.deny('后台任务不能修改账本。');
      }
      if (!_hasExplicitLedgerWriteIntent(request.text)) {
        return const AgentPolicyDecision.deny('当前用户消息未明确要求修改账本。');
      }
      if (call.name == 'update_transaction' &&
          !_isObservedTransaction(request, call.arguments['transactionId'])) {
        return const AgentPolicyDecision.deny('交易 ID 必须来自本轮真实查询结果。');
      }
      return const AgentPolicyDecision.allow();
    }

    if (call.name == 'save_explicit_memory' || call.name == 'forget_memory') {
      if (!request.scope.isForeground || !request.scope.allowsExplicitMemory) {
        return const AgentPolicyDecision.deny('仅能响应用户明确的记忆操作。');
      }
      return const AgentPolicyDecision.allow();
    }

    return const AgentPolicyDecision.deny('P0 不允许此操作。');
  }

  bool _isCrossLedger(AgentRequest request, AgentToolCall call) {
    final requestedLedgerId = call.arguments['ledgerId'];
    return requestedLedgerId != null &&
        requestedLedgerId != request.scope.ledgerId;
  }

  bool _hasCurrentUserSourceText(
    AgentRequest request,
    AgentToolCall call,
  ) =>
      call.arguments['sourceText'] == request.text;

  static bool _hasExplicitLedgerWriteIntent(String text) {
    final normalized = text.trim().toLowerCase();
    if (normalized.isEmpty ||
        RegExp("不要|别|取消|无需|不用|do not|don't|cancel").hasMatch(normalized)) {
      return false;
    }
    if (hasExplicitCategoryCreateIntent(normalized)) return true;
    return RegExp(
      r'修改|更改|改成|改为|更正|纠正|改一下|记错|'
      r'\b(?:update|edit|correct|change|modify)\b',
    ).hasMatch(normalized);
  }

  static bool hasExplicitCategoryCreateIntent(String text) => RegExp(
        r'(?:新增|添加|创建|新建|加一|建一).*(?:分类|类别)|'
        r'(?:分类|类别).*(?:新增|添加|创建|新建)|'
        r'\b(?:create|add|new)\b.*\bcategor',
      ).hasMatch(text);

  bool _isObservedTransaction(AgentRequest request, Object? id) {
    if (id is! int || id < 1) return false;
    for (final data in request.toolData) {
      if (data['name'] != 'query_transactions') continue;
      final result = data['data'];
      if (result is! Map) continue;
      final items = result['items'];
      if (items is! List) continue;
      for (final item in items) {
        if (item is Map &&
            item['id'] == id &&
            item['ledgerId'] == request.scope.ledgerId) {
          return true;
        }
      }
    }
    return false;
  }
}
