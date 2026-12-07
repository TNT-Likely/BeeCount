import 'package:agentcore/agentcore.dart';
import 'package:beecount/agent/policy/p0_agent_policy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const policy = P0AgentPolicy();

  AgentRequest request({
    String text = '午饭 35',
    bool isForeground = true,
    bool allowsExplicitMemory = false,
    List<Map<String, Object?>> toolData = const [],
  }) =>
      AgentRequest(
        text: text,
        toolData: toolData,
        scope: AgentScope(
          id: 'user-1',
          ledgerId: 1,
          isForeground: isForeground,
          allowsExplicitMemory: allowsExplicitMemory,
        ),
      );

  test(
      'host read-only scope blocks all mutations, including current-text bookkeeping',
      () {
    final readOnly = AgentRequest(
        text: '午饭 35',
        scope: const AgentScope(
            id: 'read-only',
            ledgerId: 1,
            allowsMutations: false,
            allowsExplicitMemory: true));
    for (final name in [
      'record_transaction_from_text',
      'update_transaction',
      'create_category',
      'save_explicit_memory',
      'forget_memory'
    ]) {
      expect(
          policy
              .decide(
                  readOnly,
                  AgentToolCall(
                      name: name, arguments: const {'sourceText': '午饭 35'}))
              .isAllowed,
          isFalse);
    }
    expect(
        policy
            .decide(readOnly, AgentToolCall(name: 'get_period_overview'))
            .isAllowed,
        isTrue);
  });

  test('ledger write tools require explicit current-message intent', () {
    final update = AgentToolCall(
      name: 'update_transaction',
      arguments: const {'transactionId': 42, 'amount': 48},
    );
    final create = AgentToolCall(
      name: 'create_category',
      arguments: const {'name': '宠物', 'kind': 'expense'},
    );

    expect(
      policy
          .decide(
            request(text: '把第 42 笔改成 48 元', toolData: [
              {
                'name': 'query_transactions',
                'data': {
                  'items': [
                    {'id': 42, 'ledgerId': 1}
                  ]
                }
              }
            ]),
            update,
          )
          .isAllowed,
      isTrue,
    );
    expect(policy.decide(request(text: '把第 42 笔改成 48 元'), update).isAllowed,
        isFalse);
    expect(
      policy.decide(request(text: '新增一个宠物支出分类'), create).isAllowed,
      isTrue,
    );
    expect(policy.decide(request(text: '最近花了多少'), update).isAllowed, isFalse);
    expect(
        policy.decide(request(text: '不要修改第 42 笔'), update).isAllowed, isFalse);
    expect(
      policy
          .decide(request(text: '新增一个宠物支出分类', isForeground: false), create)
          .isAllowed,
      isFalse,
    );
    expect(
      policy
          .decide(
            request(text: '把第 42 笔改成 48 元'),
            AgentToolCall(
              name: 'update_transaction',
              arguments: const {'transactionId': 42, 'ledgerId': 2},
            ),
          )
          .isAllowed,
      isFalse,
    );
  });

  test('P0 policy permits record only for the current foreground user text',
      () {
    final allowed = policy.decide(
      request(),
      AgentToolCall(
        name: 'record_transaction_from_text',
        arguments: const {'sourceText': '午饭 35'},
      ),
    );
    final denied = policy.decide(
      request(),
      AgentToolCall(
        name: 'record_transaction_from_text',
        arguments: const {'sourceText': '午饭 36'},
      ),
    );

    expect(allowed.isAllowed, isTrue);
    expect(denied.isAllowed, isFalse);
  });

  test('P0 policy denies background writes and cross-ledger reads', () {
    final backgroundWrite = policy.decide(
      request(isForeground: false),
      AgentToolCall(
        name: 'record_transaction_from_text',
        arguments: const {'sourceText': '午饭 35'},
      ),
    );
    final crossLedgerRead = policy.decide(
      request(),
      AgentToolCall(
        name: 'query_transactions',
        arguments: const {'ledgerId': 2},
      ),
    );

    expect(backgroundWrite.isAllowed, isFalse);
    expect(crossLedgerRead.isAllowed, isFalse);
  });

  test('P0 policy only permits the P0 scoped read tools', () async {
    for (final toolName in <String>[
      'get_recurring_transactions',
      'get_period_overview',
      'get_spending_trend',
      'get_category_breakdown',
    ]) {
      final decision = policy.decide(
        request(),
        AgentToolCall(name: toolName),
      );
      expect(decision.isAllowed, isTrue, reason: toolName);
    }
    for (final toolName in <String>[
      'get_income_expense_summary',
      'get_category_spending',
    ]) {
      final decision = policy.decide(
        request(),
        AgentToolCall(name: toolName),
      );
      expect(decision.isAllowed, isFalse, reason: toolName);
    }
  });

  test('P0 policy only permits explicit memory changes when user opted in', () {
    final denied = policy.decide(
      request(),
      AgentToolCall(
        name: 'save_explicit_memory',
        arguments: const {'content': '咖啡用微信'},
      ),
    );
    final allowed = policy.decide(
      request(allowsExplicitMemory: true),
      AgentToolCall(
        name: 'save_explicit_memory',
        arguments: const {'content': '咖啡用微信'},
      ),
    );

    expect(denied.isAllowed, isFalse);
    expect(allowed.isAllowed, isTrue);
  });

  test(
      'recognizes explicit memory intent without treating ordinary chat as consent',
      () {
    expect(P0AgentPolicy.hasExplicitMemoryIntent('请记住我喜欢喝茶'), isTrue);
    expect(P0AgentPolicy.hasExplicitMemoryIntent('remember that I prefer tea'),
        isTrue);
    expect(P0AgentPolicy.hasExplicitMemoryIntent('请忘记我之前的住址'), isTrue);
    expect(P0AgentPolicy.hasExplicitMemoryIntent('delete this memory'), isTrue);
    expect(P0AgentPolicy.hasExplicitMemoryIntent('不要记住我的住址'), isFalse);
    expect(P0AgentPolicy.hasExplicitMemoryIntent("don't remember my address"),
        isFalse);
    expect(P0AgentPolicy.hasExplicitMemoryIntent('本月花了多少钱'), isFalse);
    expect(P0AgentPolicy.hasExplicitMemoryIntent('你好'), isFalse);
    expect(P0AgentPolicy.hasExplicitMemoryIntent('我忘记带伞了'), isFalse);
  });
}
