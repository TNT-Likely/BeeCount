import 'package:agentcore/agentcore.dart' as core;

/// Business-owned metadata sent to the model for the local Agent tools.
///
/// The generic agentcore package only knows how to transport this metadata;
/// BeeCount owns the names, descriptions, and argument schemas because they
/// describe BeeCount's local accounting capabilities.
final class LocalAgentToolCatalog {
  const LocalAgentToolCatalog._();

  static const answerMetrics = [
    'expense',
    'income',
    'balance',
    'overview',
    'unspecified'
  ];
  static const _names = {
    'type': 'array',
    'items': {'type': 'string', 'minLength': 1},
    'maxItems': 30
  };
  static const _ids = {
    'type': 'array',
    'items': {'type': 'integer'},
    'maxItems': 30
  };
  static const _filters = <String, Object?>{
    'baseQuery': {
      'type': 'string',
      'description': '可选。沿用当前账本上一组查询的 queryRef，只覆盖用户改动的条件。'
    },
    'excludeQuery': {
      'type': 'string',
      'description': '仅从本次计算排除该 queryRef 完整匹配的记录，不更改账单。'
    },
    'categoryNames': _names,
    'accountNames': _names,
    'tagNames': _names,
    'categoryIds': _ids,
    'accountIds': _ids,
    'tagIds': _ids,
    'minAmount': {'type': 'number', 'minimum': 0},
    'maxAmount': {'type': 'number', 'minimum': 0},
    'amountBasis': {
      'type': 'string',
      'enum': ['ledger', 'original'],
      'description': '金额筛选默认为账本本位币。原币筛选应同时提供 currency。'
    },
    'currency': {'type': 'string', 'description': '筛选交易原币，ISO 4217。'},
    'includeExcludedFromStats': {
      'type': 'boolean',
      'description': '统计默认排除不计收支项，原始明细默认包含。'
    },
  };

  static const _rangeParameters = <String, Object?>{
    'type': 'object',
    'properties': {
      ..._periodProperties,
      ..._flowTypeProperties,
      ..._filters,
      'cursor': {
        'type': 'string',
        'description': '使用上一页的 nextCursor 与相同查询条件继续。'
      },
      'limit': {'type': 'integer', 'minimum': 1, 'maximum': 20}
    },
    'additionalProperties': false,
  };
  static const _periodProperties = <String, Object?>{
    'rangeMode': {
      'type': 'string',
      'enum': ['to_date', 'full_period'],
      'description': 'to_date 将正在进行的账期截到本地今天（含今天）。'
          '“这个月花了多少”、本月复盘及各项配套统计用 to_date。'
          '用户指定完整账期或要包含未来日期的记录时用 full_period。',
    },
    'period': {
      'type': 'string',
      'description': '常用时间范围。custom 使用 start/end；其他值由应用按当前时间和账本月起始日计算。',
      'enum': [
        'current_month',
        'previous_month',
        'current_year',
        'previous_year',
        'last_30_days',
        'last_90_days',
        'last_3_months',
        'last_6_months',
        'last_12_months',
        'custom',
      ],
    },
    'start': {
      'type': 'string',
      'description': '自定义查询开始时间，ISO 8601 格式（包含）。',
    },
    'end': {
      'type': 'string',
      'description': '自定义查询结束时间，ISO 8601 格式（不包含）。',
    },
  };

  static const _periodOverviewParameters = <String, Object?>{
    'type': 'object',
    'properties': {
      ..._periodProperties,
      ..._filters,
      ..._flowTypeProperties,
      'answerMetric': {
        'type': 'string',
        'enum': answerMetrics,
        'description': '本次问题的主指标。花了多少选 expense，收入多少选 income，'
            '只问结余选 balance，复盘收支选 overview。'
            '仅作辅助、历史对照或没有单一主范围的查询选 unspecified。',
      },
    },
    'required': ['answerMetric'],
    'additionalProperties': false,
  };

  static const _flowTypeProperties = <String, Object?>{
    'flowType': {
      'type': 'string',
      'description': '资金方向：expense 为支出（默认），income 为收入。用户询问收入分类'
          '（如捐赠、募资、薪资、副业等分类下都是收入）的金额、趋势、占比或构成时，'
          '必须传 income，否则查不到数据。',
      'enum': ['expense', 'income'],
    },
  };

  static const _spendingTrendParameters = <String, Object?>{
    'type': 'object',
    'properties': {
      ..._periodProperties,
      ..._flowTypeProperties,
      ..._filters,
      'interval': {
        'type': 'string',
        'description': '趋势粒度，默认 month。',
        'enum': ['day', 'week', 'month', 'year'],
      },
      'comparison': {
        'type': 'string',
        'description':
            '比较方式；previous_point 为相邻周期环比，previous_year 为同比。默认 previous_point。',
        'enum': ['none', 'previous_point', 'previous_year'],
      },
    },
    'additionalProperties': false,
  };

  static const _categoryBreakdownParameters = <String, Object?>{
    'type': 'object',
    'properties': {
      ..._periodProperties,
      ..._flowTypeProperties,
      ..._filters,
      'categoryLevel': {
        'type': 'string',
        'description':
            '必须明确选择：leaf 为明细/子分类，top 为一级分类。用户要求某分类内部、下属分类或明细分类时使用 leaf。',
        'enum': ['leaf', 'top'],
      },
      'limit': {
        'type': 'integer',
        'description': '最多返回的分类数量，默认 20，范围 1-50。',
        'minimum': 1,
        'maximum': 50,
      },
    },
    'required': ['categoryLevel'],
    'additionalProperties': false,
  };

  static const _emptyParameters = <String, Object?>{
    'type': 'object',
    'properties': <String, Object?>{},
    'additionalProperties': false,
  };

  static const definitions = <core.AgentNativeToolDefinition>[
    core.AgentNativeToolDefinition(
      name: 'query_transactions',
      description:
          '查询当前账本在时间范围内的交易明细，只读，不会修改数据。start 包含、end 不包含；缺少时间范围时使用最近 30 天。每页最多返回 20 条，totalCount 是完整命中数，nextCursor 用于续页，queryRef 可供追问与临时排除。适合用户明确要求查看明细或最近几笔交易，不适合计算总额或趋势。每条结果含交易原币金额、账本本位币金额、分类、转出/转入账户、标签、时间、备注及统计/预算排除状态。',
      parameters: _rangeParameters,
    ),
    core.AgentNativeToolDefinition(
      name: 'get_period_overview',
      description:
          '读取当前账本一个周期的收支概览，只读。应用负责解析本月、上月、今年等周期并遵守账本月起始日。返回本位币、准确区间、收入、支出、结余、储蓄率和交易笔数。询问“花了多少、收入多少、结余多少”时使用。',
      parameters: _periodOverviewParameters,
    ),
    core.AgentNativeToolDefinition(
      name: 'get_spending_trend',
      description:
          '读取当前账本支出或收入的趋势，只读。默认统计支出；查询收入分类（如捐赠、募资、薪资）时传 flowType="income"。可按日、周、月、年分组并筛选一个或多个分类；一级分类自动包含子分类。返回金额、笔数以及环比或同比；按月时无交易月份补零。模型不要自行汇总明细或重新计算涨跌幅。询问“各月/趋势/环比/同比/某分类对比支出或收入”时使用。',
      parameters: _spendingTrendParameters,
    ),
    core.AgentNativeToolDefinition(
      name: 'get_category_breakdown',
      description:
          '读取当前账本指定周期的支出或收入分类构成，只读。默认统计支出；查询收入分类（分类下都是收入）时传 flowType="income"。可按一级分类或明细分类返回金额、笔数和占比；一级分类范围会自动包含子分类。询问“哪些分类花得最多、分类占比、支出/收入构成”时使用。',
      parameters: _categoryBreakdownParameters,
    ),
    core.AgentNativeToolDefinition(
      name: 'get_budget_status',
      description:
          '读取当前账本的预算快照，只读，不会修改数据，可选 at 指定预算日期。结果含 currency、daysRemaining、dailyAvailable、total 预算使用情况及 categoryBudgets 分类预算使用情况；每项包含已用、预算、剩余、使用率和状态。',
      parameters: {
        'type': 'object',
        'properties': {
          'at': {'type': 'string', 'description': '预算所在账期内的 ISO 日期，默认今天。'}
        },
        'additionalProperties': false
      },
    ),
    core.AgentNativeToolDefinition(
      name: 'get_recurring_transactions',
      description:
          '读取当前账本启用中的周期记账，只读，不会修改数据，不需要参数。结果是 items 列表，包含金额、币种、收入/支出类型、分类、账户、重复频率和间隔、起止日期、最近生成日期及备注。',
      parameters: _emptyParameters,
    ),
    core.AgentNativeToolDefinition(
      name: 'record_transaction_from_text',
      description:
          '将当前用户明确提供的原始交易文本记录到当前账本，会创建本地交易数据，属于写操作，需要通过权限策略。sourceText 必须逐字等于当前用户消息；同一条消息只允许成功记账一次。成功结果返回最终落库的交易 ID、完整交易明细、关联分类、账户、标签和未转换币种；不要把保存前的推测当成结果。',
      parameters: {
        'type': 'object',
        'properties': {
          'receiptOnly': {
            'type': 'boolean',
            'description': '仅要求记录时设为 true；用户还提问、试算或分析时为 false。'
          },
          'entry': {
            'type': 'object',
            'description':
                '可选。原文清晰表达的一笔实际收支。多笔、转账、金额或对象不明确时只传 sourceText。不要把天数、预算或试算金额作为账单。',
            'properties': {
              'amount': {'type': 'number', 'exclusiveMinimum': 0},
              'type': {
                'type': 'string',
                'enum': ['expense', 'income']
              },
              'category': {'type': 'string'},
              'account': {'type': 'string'},
              'note': {'type': 'string'},
              'currency': {'type': 'string'},
              'time': {'type': 'string', 'description': '用户明确指定时传 ISO 时间'}
            },
            'required': ['amount', 'type'],
            'additionalProperties': false
          },
          'sourceText': {
            'type': 'string',
            'description': '原始交易文本，必须逐字等于用户当前消息。',
            'minLength': 1,
          },
        },
        'required': ['sourceText'],
        'additionalProperties': false,
      },
    ),
    core.AgentNativeToolDefinition(
      name: 'save_explicit_memory',
      description:
          '保存用户明确要求长期记住的信息，仅写入本地记忆，属于写操作，需要通过权限策略。只有用户明确说“记住/保存/以后记得”等意图时才可调用。成功结果返回 saved 和 memoryId，供后续精确遗忘。',
      parameters: {
        'type': 'object',
        'properties': {
          'content': {
            'type': 'string',
            'description': '用户明确要求长期记住的内容。',
            'minLength': 1,
          },
        },
        'required': ['content'],
        'additionalProperties': false,
      },
    ),
    core.AgentNativeToolDefinition(
      name: 'update_transaction',
      description:
          '修改当前账本中用户明确指出的一笔已有交易，属于写操作，需要通过权限策略。transactionId 必须来自本轮 query_transactions 的真实查询结果；不知道 ID 时先查询，禁止猜测、批量更新或跨账本修改。只能修改当前交易类型允许的字段，不能修改交易类型。只传需要改变的字段，未传字段保持不变。金额必须大于零；note 传空字符串可清空备注。成功后返回实际落库的完整交易，失败时不得声称已修改。',
      parameters: {
        'type': 'object',
        'properties': {
          'transactionId': {
            'type': 'integer',
            'description': '本次查询返回的交易 ID。',
            'minimum': 1,
          },
          'amount': {'type': 'number', 'exclusiveMinimum': 0},
          'categoryId': {
            'type': 'integer',
            'description': '本次查询返回的分类 ID。与 categoryName 二选一。'
          },
          'categoryName': {
            'type': 'string',
            'description': '已有分类的完整名称；重名或不匹配会失败，不会自动创建。'
          },
          'accountId': {'type': 'integer', 'description': '已有账户 ID。'},
          'accountName': {'type': 'string', 'description': '已有账户完整名称。'},
          'toAccountId': {'type': 'integer', 'description': '转账的已有目标账户 ID。'},
          'toAccountName': {'type': 'string', 'description': '转账目标账户完整名称。'},
          'happenedAt': {
            'type': 'string',
            'description': '新的交易时间，ISO 8601 格式；仅用户明确要求修改时传入。'
          },
          'note': {'type': 'string', 'maxLength': 160},
          'excludeFromStats': {
            'type': 'boolean',
            'description': '是否从收支统计排除；仅用户明确要求时修改。'
          },
          'excludeFromBudget': {
            'type': 'boolean',
            'description': '是否从预算用量排除；仅用户明确要求时修改。'
          },
        },
        'required': ['transactionId'],
        'additionalProperties': false,
      },
    ),
    core.AgentNativeToolDefinition(
      name: 'create_category',
      description:
          '在当前账本中新建一个支出或收入分类，属于写操作，需要通过权限策略。只有用户当前消息明确要求新建分类时调用；修改交易分类不会自动创建。name 为 1-10 个字符，同类型重名会失败。默认创建一级分类；只有用户明确指定已有父分类时才传 parentId 或 parentName。icon 可省略，由应用选择默认图标。成功结果返回实际分类 ID，不要复用失败或推测的 ID。',
      parameters: {
        'type': 'object',
        'properties': {
          'name': {'type': 'string', 'minLength': 1, 'maxLength': 10},
          'kind': {
            'type': 'string',
            'enum': ['expense', 'income'],
            'description': 'expense 为支出，income 为收入。'
          },
          'icon': {
            'type': 'string',
            'description': '可选，应用支持的 Material 分类图标 key。'
          },
          'parentId': {'type': 'integer', 'description': '可选，已有同类型一级分类 ID。'},
          'parentName': {'type': 'string', 'description': '可选，已有同类型一级分类完整名称。'},
        },
        'required': ['name', 'kind'],
        'additionalProperties': false,
      },
    ),
    core.AgentNativeToolDefinition(
      name: 'forget_memory',
      description:
          '删除用户明确指定的本地记忆，只影响当前应用中的本地记录，属于写操作，需要通过权限策略。只有用户明确要求忘记且提供目标记忆 ID 时才可调用。结果返回 forgotten，不泄露其他账本信息。',
      parameters: {
        'type': 'object',
        'properties': {
          'memoryId': {
            'type': 'integer',
            'description': '要删除的记忆 ID。',
            'minimum': 1,
          },
        },
        'required': ['memoryId'],
        'additionalProperties': false,
      },
    ),
  ];

  static core.AgentNativeToolDefinition definition(String name) =>
      definitions.firstWhere((definition) => definition.name == name);
}
