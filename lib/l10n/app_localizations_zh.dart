import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get galleryBatchTitle => '相册多选记账';

  @override
  String gallerySelected(int total) {
    return '已选 $total 张图片';
  }

  @override
  String get galleryComplete => '记账完成';

  @override
  String get galleryResult => '记账结果';

  @override
  String galleryRetryOne(int index) {
    return '重试第 $index 张';
  }

  @override
  String get galleryRetrying => '正在重新识别';

  @override
  String galleryRetryDetail(int index) {
    return '第 $index 张图片 · 已保存的账单不会重复记账';
  }

  @override
  String galleryProgress(int done, int total) {
    return '已处理 $done/$total 张图片';
  }

  @override
  String gallerySummary(int success, int total, int bills) {
    return '$total 张图片中有 $success 张已记账，共保存 $bills 笔。';
  }

  @override
  String galleryImageIssue(int index, String issue) {
    return '第 $index 张：$issue';
  }

  @override
  String get galleryRecognitionFailed => '识别失败。';

  @override
  String get galleryAttachmentFailed => '账单已保存，但附件保存失败。';

  @override
  String get galleryRetry => '重试识别失败的图片';

  @override
  String agentQueryFlowCount(int count, String flow) {
    return '$count 笔$flow';
  }

  @override
  String agentQueryOpenBills(String countLabel) {
    return '查看 $countLabel';
  }

  @override
  String get agentQueryIncomeAndExpense => '收支';

  @override
  String agentQueryTotalByDate(String date, String flow) {
    return '截至$date，本月$flow';
  }

  @override
  String get agentQueryBasis => '查账依据';

  @override
  String agentQueryReading(String scope) {
    return '正在查$scope';
  }

  @override
  String agentQueryThisMonthFlow(String flow) {
    return '本月$flow';
  }

  @override
  String agentQueryReady(String countLabel) {
    return '已查 $countLabel，整理中';
  }

  @override
  String get agentQueryReadyPrivate => '已查到结果，整理中';

  @override
  String agentQueryBasisRange(String start, String end) {
    return '$start 至 $end';
  }

  @override
  String get agentQueryStatsExcluded => '排除内部转账及不计收支的账单';

  @override
  String get agentQueryStatsIncluded => '含标为不计收支的账单，排除内部转账';

  @override
  String get agentQueryRetained => '文字解读已中断，查账结果已保留';

  @override
  String get agentQueryResume => '继续解读';

  @override
  String get agentQueryRetry => '重新查账';

  @override
  String get agentQueryReadFailed => '账本查询未完成';

  @override
  String get agentEvidenceScope => '查询范围';

  @override
  String get agentEvidenceNextPage => '下一页';

  @override
  String get agentEvidenceLedgerChanged => '当前账本已切换';

  @override
  String get agentEvidenceBills => '查看相关账单';

  @override
  String agentEvidenceCount(int count) {
    return '共 $count 笔';
  }

  @override
  String get agentEvidenceFirstPage => '回到第一页';

  @override
  String get agentEvidenceExcluded => '已按本次试算排除';

  @override
  String get agentDepthAuto => '自动';

  @override
  String get agentDepthAutoDescription => '随问题调整，综合复盘最多 8 轮';

  @override
  String get agentReceiptUnavailable => '原回执中有账单已撤销或已移出这个账本。';

  @override
  String get agentReceiptInterrupted => '账单已保存，后续答复中断了。';

  @override
  String get agentReceiptPartlySaved => '部分账单未能保存，下面是已记入的账单。';

  @override
  String get agentQueryPartial => '还有查询未完成，可以接着核对。';

  @override
  String get agentMonthlyReview => '复盘这个账期';

  @override
  String get agentMonthlyReviewPrompt => '复盘洞察页选中的账期，对比上一个可比期间的收支和分类，解释最大的变化。';

  @override
  String get agentActivityPreparing => '正在处理你的问题…';

  @override
  String get agentActivityAwaitingModel => '正在等待模型响应…';

  @override
  String get agentActivityThinking => '模型正在思考…';

  @override
  String get agentActivityGenerating => '正在整理回答…';

  @override
  String agentExecutionCompletedSummary(int count) {
    return '已完成 $count 项操作';
  }

  @override
  String get agentExecutionFailedSummary => '部分操作未完成';

  @override
  String get agentActivityUnknownTool => '本地操作';

  @override
  String get agentActivityOverview => '收支概览';

  @override
  String get agentActivityTrend => '支出趋势';

  @override
  String get agentActivityCategories => '支出分类';

  @override
  String get agentActivityLeafCategories => '明细分类';

  @override
  String agentActivityCategoryScope(String categories) {
    return '分类：$categories';
  }

  @override
  String agentActivityReturnedRows(int count) {
    return '已返回 $count 笔交易';
  }

  @override
  String agentActivityReturnedGroups(int count) {
    return '已返回 $count 个分组';
  }

  @override
  String get agentActivityTruncated => '仅返回部分结果';

  @override
  String get agentFollowUpRotate => '换一组';

  @override
  String get agentScrollToLatest => '回到最新消息';

  @override
  String get agentSuggestionHealthTitle => '财务健康分析';

  @override
  String get agentSuggestionHealthPrompt => '分析本月收支平衡和储蓄率，并按月列出最近六个月的支出趋势。基于查询结果给出财务健康分析和建议，数据不足时说明限制。';

  @override
  String get agentSuggestionSummaryTitle => '本月支出总结';

  @override
  String get agentSuggestionSummaryPrompt => '总结本月支出，分析主要一级分类及占比，并给出节约开支的建议。请依据实际查询结果，数据不足时说明限制。';

  @override
  String get agentSuggestionAnalysisTitle => '分类占比分析';

  @override
  String get agentSuggestionAnalysisPrompt => '分析本月一级分类支出占比和主要支出类别，给出优化建议。不要仅凭占比断言某项消费不合理，数据不足时说明限制。';

  @override
  String get agentSuggestionBudgetTitle => '预算规划建议';

  @override
  String get agentSuggestionBudgetPrompt => '根据本月收支、一级分类支出占比和最近六个月的月度支出趋势，提供下月分类预算规划建议。仅提供建议，不创建或修改预算；数据不足时说明限制。';

  @override
  String get agentSuggestionAnomalyTitle => '异常支出检查';

  @override
  String get agentSuggestionAnomalyPrompt => '查看最近三十天的交易明细及收支概览，指出其中值得关注的大额或重复交易，并说明判断依据。这只是返回明细范围内的初步检查，不代表全部交易的异常扫描，不把正常消费直接定性为异常。';

  @override
  String get agentSuggestionSavingTitle => '省钱小贴士';

  @override
  String get agentSuggestionSavingPrompt => '分析本月一级分类支出占比和最近六个月的月度支出趋势，给出三到五条实用的省钱建议。依据实际查询结果，不推断未提供的个人情况；数据不足时说明限制。';

  @override
  String get agentFollowUpTitle => '继续了解';

  @override
  String agentFollowUpRange(String start, String end) {
    return '$start 至 $end（不含结束时间）';
  }

  @override
  String get agentFollowUpAllCategories => '全部支出分类';

  @override
  String get agentFollowUpCategoryTitle => '查看分类占比';

  @override
  String agentFollowUpCategoryPrompt(String range) {
    return '查询 $range 的一级分类支出占比。';
  }

  @override
  String get agentFollowUpTrendTitle => '查看支出趋势';

  @override
  String agentFollowUpTrendPrompt(String category, String range) {
    return '按月列出 $range 中$category的支出，不做同比或环比比较。';
  }

  @override
  String get agentFollowUpCompareTitle => '查看环比变化';

  @override
  String agentFollowUpComparePrompt(String category, String range) {
    return '按月列出 $range 中$category的支出及相邻月份环比变化。';
  }

  @override
  String agentFollowUpLeafTitle(String category) {
    return '细看$category';
  }

  @override
  String agentFollowUpLeafPrompt(String category, String range) {
    return '查询 $range 中「$category」的明细分类支出占比。';
  }

  @override
  String get agentFollowUpOverviewTitle => '查看收支概览';

  @override
  String agentFollowUpOverviewPrompt(String range) {
    return '查询 $range 的总收入、总支出和结余。';
  }

  @override
  String get aiConsentTitle => '使用云端 AI 服务前';

  @override
  String get aiConsentBody => '云端 AI 功能会将相关数据发送给你所配置的第三方 AI 服务商进行处理:\n\n• 发送给谁:默认「智谱 GLM」(open.bigmodel.cn,由智谱华章运营);若你自行配置了其它第三方 AI 服务商,则发送给你填写的服务商。\n• 发送什么:你主动用于识别/对话的内容 —— 账单图片、语音录音、你输入的文字,以及为完成识别/分析所需的分类名称、账户名称和相关交易记录。\n• 用途:仅用于账单识别、记账与你发起的对话分析;蜜蜂记账自身不收集、不存储这些数据。\n\n数据由该第三方服务商按其隐私政策处理。同意后可使用云端 AI 服务。';

  @override
  String get aiConsentAgree => '同意';

  @override
  String get aboutPrivacyPolicy => '隐私政策';

  @override
  String get aboutChangelog => '更新日志';

  @override
  String get appTitle => '蜜蜂记账';

  @override
  String get tabHome => '明细';

  @override
  String get tabInsights => '洞察';

  @override
  String get tabAssets => '资产';

  @override
  String get tabRecord => '记账';

  @override
  String get tabMine => '我的';

  @override
  String get commonCancel => '取消';

  @override
  String get commonConfirm => '确定';

  @override
  String get commonSave => '保存';

  @override
  String get commonDelete => '删除';

  @override
  String get commonAdd => '添加';

  @override
  String get commonEdit => '编辑';

  @override
  String get commonMore => '更多';

  @override
  String get commonOk => '确定';

  @override
  String get commonKnow => '知道了';

  @override
  String get commonNo => '否';

  @override
  String get commonEmpty => '暂无数据';

  @override
  String get commonError => '错误';

  @override
  String get commonSuccess => '成功';

  @override
  String get commonFailed => '失败';

  @override
  String get commonBack => '返回';

  @override
  String get commonNext => '下一步';

  @override
  String get fabActionCamera => '拍照';

  @override
  String get fabActionGallery => '相册';

  @override
  String get fabActionVoice => '语音';

  @override
  String get fabActionVoiceDisabled => '需要启用AI并配置API Key';

  @override
  String get voiceRecordingTitle => '语音记账';

  @override
  String get voiceRecordingPreparing => '准备录音...';

  @override
  String get voiceRecordingInProgress => '正在录音...';

  @override
  String get voiceRecordingPreview => '云端转写预览';

  @override
  String get voiceRecordingReleaseButton => '松手结束';

  @override
  String get voiceRecordingHoldWaiting => '按住下方按钮开始录音';

  @override
  String get voiceRecordingHoldHint => '松手后自动识别';

  @override
  String get voiceRecordingProcessing => '正在识别...';

  @override
  String voiceRecordingDuration(int duration) {
    return '录音时长: $duration秒';
  }

  @override
  String get voiceRecordingSuccess => '语音记账成功';

  @override
  String get voiceMicPermissionRestricted => '设备管理策略限制了麦克风权限';

  @override
  String get voiceRecordingNoLedger => '未找到当前账本';

  @override
  String get voiceRecordingNoInfo => '未识别到记账信息';

  @override
  String get voiceRecordingPermissionDenied => '需要麦克风权限才能录音';

  @override
  String get voiceRecordingPermissionDeniedTitle => '需要麦克风权限';

  @override
  String get voiceRecordingPermissionDeniedMessage => '语音记账功能需要使用麦克风权限。请在系统设置中允许蜜蜂记账访问麦克风。';

  @override
  String voiceRecordingStartFailed(String error) {
    return '启动录音失败: $error';
  }

  @override
  String voiceRecordingFailed(String error) {
    return '录音失败: $error';
  }

  @override
  String voiceRecordingRecognizeFailed(String error) {
    return '识别失败: $error';
  }

  @override
  String voiceRecordingNoInfoDetected(String text) {
    return '未能识别账单信息: $text';
  }

  @override
  String get voiceRecordingNoSpeech => '未检测到语音输入';

  @override
  String get voiceRecordingHoldToTalk => '按住说话';

  @override
  String get voiceRecordingReleaseToFinish => '松手结束录音';

  @override
  String get voiceRecordingTooShort => '录音时间过短';

  @override
  String get voiceRecordingResultLabel => '识别结果：';

  @override
  String get voiceRecordingAutoHintSpoken => '说完后停顿即可自动识别';

  @override
  String get voiceRecordingAutoHintWaiting => '请开始说话...';

  @override
  String get smartBillingVoiceTrigger => '语音触发方式';

  @override
  String get voiceTriggerModeAuto => '自动检测停顿';

  @override
  String get voiceTriggerModeAutoDesc => '录音后自动判断说完，适合短句快速记账';

  @override
  String get voiceTriggerModeHold => '按住说话';

  @override
  String get voiceTriggerModeHoldDesc => '长按录音、松开结束，适合一次说较多内容';

  @override
  String get smartBillingVoiceSilenceTimeout => '停顿结束时长';

  @override
  String smartBillingVoiceSilenceTimeoutValue(String seconds) {
    return '停顿 $seconds 秒后自动结束识别';
  }

  @override
  String get commonPrevious => '上一步';

  @override
  String get commonFinish => '完成';

  @override
  String get commonClose => '关闭';

  @override
  String get commonOther => '其他';

  @override
  String get commonYesterday => '昨天';

  @override
  String get commonSearch => '搜索';

  @override
  String get commonNoteHint => '备注…';

  @override
  String get commonSettings => '设置';

  @override
  String get commonGoSettings => '前往设置';

  @override
  String get commonLanguage => '语言';

  @override
  String get commonCurrent => '当前';

  @override
  String get commonTutorial => '教程';

  @override
  String get commonConfigure => '配置';

  @override
  String get commonPressAgainToExit => '再按一次退出应用';

  @override
  String get commonWeekdayMonday => '星期一';

  @override
  String get commonWeekdayTuesday => '星期二';

  @override
  String get commonWeekdayWednesday => '星期三';

  @override
  String get commonWeekdayThursday => '星期四';

  @override
  String get commonWeekdayFriday => '星期五';

  @override
  String get commonWeekdaySaturday => '星期六';

  @override
  String get commonWeekdaySunday => '星期日';

  @override
  String get homeIncome => '收入';

  @override
  String get homeExpense => '支出';

  @override
  String get homeBalance => '结余';

  @override
  String get homeNoRecords => '还没有记账';

  @override
  String get homeSelectDate => '选择日期';

  @override
  String get homeAppTitle => '蜜蜂记账';

  @override
  String get homeSearch => '搜索';

  @override
  String homeYear(int year) {
    return '$year年';
  }

  @override
  String homeMonth(String month) {
    return '$month月';
  }

  @override
  String get homeNoRecordsSubtext => '点击底部加号，马上记一笔';

  @override
  String get homeLastMonthReportSubtitle => '查看上月消费报告并分享';

  @override
  String get homeLastMonthReportView => '查看';

  @override
  String homeAnnualReportReminder(int year) {
    return '$year年度账单已生成，回顾你的财务足迹';
  }

  @override
  String get homeAnnualReportView => '查看';

  @override
  String get widgetTodayExpense => '今日支出';

  @override
  String get widgetConsumptionRhythmTitle => '消费节奏';

  @override
  String get widgetConsumptionRhythmRange => '近 30 天';

  @override
  String get widgetConsumptionRhythmStable => '消费很均匀';

  @override
  String get widgetConsumptionRhythmIncrease => '比上周更快';

  @override
  String get widgetConsumptionRhythmDecrease => '比上周更稳';

  @override
  String get widgetConsumptionRhythmEmpty => '近 30 天还没有支出';

  @override
  String get widgetBeeTrailTitle => '记账连续蜂迹';

  @override
  String get widgetBeeTrailStreakSuffix => '天';

  @override
  String get widgetBeeTrailCompletion => '近 28 天完成率';

  @override
  String get widgetBeeTrailEmpty => '今天记一笔，点亮第一格';

  @override
  String get widgetTodayIncome => '今日收入';

  @override
  String get widgetMonthExpense => '本月支出';

  @override
  String get widgetMonthIncome => '本月收入';

  @override
  String get widgetMonthSuffix => '月';

  @override
  String get widgetToday => '今日';

  @override
  String get widgetFrequentCategories => '常用分类';

  @override
  String get widgetNoFrequentCategories => '暂无常用分类';

  @override
  String get widgetAccountBalances => '账户余额';

  @override
  String get widgetSpendingShare => '支出占比';

  @override
  String get widgetAddExpense => '记一笔';

  @override
  String get widgetQuickAddLabel => '记一笔';

  @override
  String get widgetBudgetTotal => '总额';

  @override
  String get widgetBudgetRemaining => '剩';

  @override
  String get widgetNoBudget => '未设预算';

  @override
  String get widgetNoTransactions => '暂无交易';

  @override
  String get widgetRecentTransactions => '最近交易';

  @override
  String get widgetNoAccounts => '暂无账户';

  @override
  String get searchTitle => '搜索';

  @override
  String get searchHint => '搜索备注、分类或金额...';

  @override
  String get searchCategoryHint => '搜索分类名称...';

  @override
  String get searchCategoryFilter => '分类筛选';

  @override
  String get searchMinAmount => '最小金额';

  @override
  String get searchMaxAmount => '最大金额';

  @override
  String get searchNoInput => '输入关键词开始搜索';

  @override
  String get searchNoResults => '未找到匹配的结果';

  @override
  String get searchBatchMode => '批量操作';

  @override
  String searchBatchModeWithCount(Object selected, Object total) {
    return '批量操作 ($selected/$total)';
  }

  @override
  String get searchExitBatchMode => '退出批量操作';

  @override
  String get searchSelectAll => '全选';

  @override
  String get searchDeselectAll => '取消全选';

  @override
  String searchSelectedCount(Object count) {
    return '已选择 $count 项';
  }

  @override
  String get searchBatchSetNote => '设置备注';

  @override
  String get searchBatchChangeCategory => '调整分类';

  @override
  String get searchBatchDeleteConfirmTitle => '确认删除';

  @override
  String searchBatchDeleteConfirmMessage(int count) {
    return '确定要删除选中的 $count 笔记账吗?\n此操作无法撤销。';
  }

  @override
  String get searchBatchSetNoteTitle => '批量设置备注';

  @override
  String searchBatchSetNoteMessage(Object count) {
    return '将为选中的 $count 笔记账设置相同的备注';
  }

  @override
  String get searchBatchSetNoteHint => '输入备注内容 (留空则清空备注)';

  @override
  String searchBatchDeleteSuccess(int count) {
    return '成功删除 $count 笔记账';
  }

  @override
  String searchBatchDeleteFailed(Object error) {
    return '删除失败: $error';
  }

  @override
  String searchBatchSetNoteSuccess(Object count) {
    return '成功为 $count 笔记账设置备注';
  }

  @override
  String searchBatchSetNoteFailed(Object error) {
    return '设置备注失败: $error';
  }

  @override
  String searchBatchChangeCategorySuccess(Object count) {
    return '成功为 $count 笔记账调整分类';
  }

  @override
  String searchBatchChangeCategoryFailed(Object error) {
    return '调整分类失败: $error';
  }

  @override
  String searchResultsCount(int count) {
    return '共 $count 条结果';
  }

  @override
  String get searchSummaryIncome => '收入合计';

  @override
  String get searchSummaryExpense => '支出合计';

  @override
  String get searchFilterTitle => '筛选';

  @override
  String get searchAmountFilter => '金额筛选';

  @override
  String get searchDateFilter => '时间筛选';

  @override
  String get searchStartDate => '开始日期';

  @override
  String get searchEndDate => '结束日期';

  @override
  String get searchNotSet => '未设置';

  @override
  String get searchClearFilter => '清空筛选';

  @override
  String get searchBatchCategoryTransferError => '选中的交易包含转账，无法修改分类';

  @override
  String get searchBatchCategoryTypeError => '选中的交易类型不一致，请选择全部为收入或全部为支出的交易';

  @override
  String get searchDateStart => '开始';

  @override
  String get searchDateEnd => '结束';

  @override
  String get analyticsMonth => '月';

  @override
  String get analyticsYear => '年';

  @override
  String get analyticsAll => '全部';

  @override
  String get analyticsCategoryRanking => '分类排行';

  @override
  String get analyticsTotalAmount => '总计';

  @override
  String get analyticsNoDataSubtext => '可左右滑动切换周期，或点击按钮切换收入/支出';

  @override
  String get analyticsSwipeHint => '左右滑动切换周期';

  @override
  String analyticsSwitchTo(String type) {
    return '切换到$type';
  }

  @override
  String get analyticsTipHeader => '提示：顶部胶囊可切换 月/年/全部';

  @override
  String get analyticsSwipeToSwitch => '横滑切换';

  @override
  String get analyticsAllYears => '全部年份';

  @override
  String get analyticsToday => '今天';

  @override
  String get splashAppName => '蜜蜂记账';

  @override
  String get splashSlogan => '一笔一蜜';

  @override
  String get splashSecurityTitle => '开源数据安全';

  @override
  String get splashSecurityFeature1 => '• 数据本地存储，隐私完全自控';

  @override
  String get splashSecurityFeature2 => '• 开源代码透明，安全值得信赖';

  @override
  String get splashSecurityFeature3 => '• 可选云端同步，多设备数据一致';

  @override
  String get splashPreparingRecords => '正在准备你的记录';

  @override
  String get splashSecuritySummary => '本地存储 · 开源透明';

  @override
  String get splashSecurityCaption => '云同步由你选择，数据始终由你掌握';

  @override
  String get splashSecurityLocalTitle => '数据本地存储';

  @override
  String get splashSecurityOpenTitle => '开源代码透明';

  @override
  String get splashSecuritySyncTitle => '可选云端同步';

  @override
  String get splashSecurityFootnote => '无需账号也能开始记录，云端同步由你选择。';

  @override
  String get splashInitializing => '正在初始化数据...';

  @override
  String get ledgersTitle => '账本管理';

  @override
  String get ledgersNew => '新建账本';

  @override
  String get ledgersClear => '清空账本';

  @override
  String ledgersClearMessage(Object name) {
    return '确定要清空账本\"$name\"的所有账单吗？此操作不可恢复。\\n账本本身会保留，仅删除账单数据。';
  }

  @override
  String get ledgerDefaultName => '默认账本';

  @override
  String get ledgersEdit => '编辑账本';

  @override
  String get ledgersDelete => '删除账本';

  @override
  String get ledgersDeleteConfirm => '删除账本';

  @override
  String get ledgersDeleteMessage => '确定要删除该账本及其全部记录吗？此操作不可恢复。\\n若云端存在备份，也会一并删除。';

  @override
  String get ledgersDeleted => '已删除';

  @override
  String get ledgersDeleteFailed => '删除失败';

  @override
  String get ledgersClearTitle => '清空账本';

  @override
  String get ledgersClearSuccess => '账本已清空';

  @override
  String get ledgersDeleteLocal => '仅删除本地账本';

  @override
  String get ledgersDeleteLocalTitle => '删除本地账本';

  @override
  String ledgersDeleteLocalMessage(Object name) {
    return '确定要删除本地账本\"$name\"吗？\\n云端备份会保留，您可以随时恢复。';
  }

  @override
  String get ledgersDeleteLocalSuccess => '本地账本已删除';

  @override
  String get ledgersName => '名称';

  @override
  String get ledgersDefaultLedgerName => '默认账本';

  @override
  String get ledgersCurrency => '币种';

  @override
  String get ledgersMonthStartDay => '每月起始日';

  @override
  String get ledgersMonthStartDayHint => '统计与预算按该日作为每月周期起点（1-28）';

  @override
  String get ledgersMonthStartDayNatural => '1日（自然月）';

  @override
  String ledgersMonthStartDayValue(int day) {
    return '每月$day日';
  }

  @override
  String get ledgersSelectCurrency => '选择币种';

  @override
  String get ledgersSearchCurrency => '搜索：中文或代码';

  @override
  String get ledgersCreate => '创建';

  @override
  String get ledgersActions => '操作';

  @override
  String ledgersRecords(String count) {
    return '笔数：$count';
  }

  @override
  String ledgersBalance(String balance) {
    return '余额：$balance';
  }

  @override
  String get ledgerCardDownloadCloud => '下载云账本';

  @override
  String get ledgersLocal => '本地账本';

  @override
  String get ledgersRemote => '云端账本';

  @override
  String get ledgersEmpty => '暂无账本';

  @override
  String get ledgersRestoreAll => '全部恢复';

  @override
  String ledgersSwitched(String name) {
    return '已切换到账本\"$name\"';
  }

  @override
  String get ledgersDownloadTitle => '下载账本';

  @override
  String ledgersDownloadMessage(String name) {
    return '确认下载账本\"$name\"到本地？';
  }

  @override
  String get ledgersDownloading => '下载中...';

  @override
  String ledgersDownloadSuccess(String name) {
    return '账本\"$name\"下载成功';
  }

  @override
  String get ledgersDownload => '下载';

  @override
  String get ledgersDeleteRemote => '删除云端账本';

  @override
  String get ledgersDeleteRemoteConfirm => '删除云端账本';

  @override
  String ledgersDeleteRemoteMessage(String name) {
    return '确认删除云端账本\"$name\"？此操作不可恢复。';
  }

  @override
  String get ledgersDeleting => '删除中...';

  @override
  String get ledgersDeleteRemoteSuccess => '已删除云端账本';

  @override
  String get ledgersCannotDeleteLastOne => '无法删除最后一个账本';

  @override
  String get ledgersRestoreAllTitle => '批量恢复';

  @override
  String ledgersRestoreAllMessage(int count) {
    return '确认恢复所有云端账本？共 $count 个。';
  }

  @override
  String get ledgersRestoring => '恢复中...';

  @override
  String get ledgersRestoreComplete => '恢复完成';

  @override
  String ledgersRestoreResult(int success, int failed) {
    return '成功: $success，失败: $failed';
  }

  @override
  String get categoryTitle => '分类管理';

  @override
  String get categoryIconGroupBasic => '基础';

  @override
  String get categoryIconGroupFoodDining => '餐饮美食';

  @override
  String get categoryIconGroupTransportation => '交通出行';

  @override
  String get categoryIconGroupShopping => '购物消费';

  @override
  String get categoryIconGroupHomeLiving => '居住生活';

  @override
  String get categoryIconGroupCommunicationDevices => '通讯设备';

  @override
  String get categoryIconGroupEntertainmentLeisure => '娱乐休闲';

  @override
  String get categoryIconGroupHealthMedical => '健康医疗';

  @override
  String get categoryIconGroupEducationLearning => '教育学习';

  @override
  String get categoryIconGroupPetsAnimals => '宠物动物';

  @override
  String get categoryIconGroupClothingBeauty => '服装美容';

  @override
  String get categoryIconGroupOtherMiscellaneous => '其他杂项';

  @override
  String get categoryIconGroupWorkCareer => '工作职业';

  @override
  String get categoryIconGroupFinance => '金融理财';

  @override
  String get categoryIconGroupRewardsGifts => '奖励礼品';

  @override
  String get categoryIconGroupInvestmentReturns => '投资收益';

  @override
  String get categoryIconGroupOtherIncome => '其他收入';

  @override
  String get categoryGenerateDefault => '补充默认分类';

  @override
  String get categoryGenerateDefaultFlat => '一级分类';

  @override
  String get categoryGenerateDefaultHierarchical => '二级分类';

  @override
  String get categoryGenerateDefaultHint => '已有分类会保留，同名的默认分类会跳过。';

  @override
  String categoryGenerateDefaultSuccess(int count) {
    return '已生成 $count 个默认分类';
  }

  @override
  String get categoryGenerateDefaultNoChanges => '默认分类已存在，无需生成';

  @override
  String get categoryGenerateDefaultFailed => '生成默认分类失败，请重试';

  @override
  String get categoryNew => '新建分类';

  @override
  String get categoryExpense => '支出';

  @override
  String get categoryIncome => '收入';

  @override
  String get categoryEmpty => '暂无分类';

  @override
  String get categoryDefault => '默认分类';

  @override
  String get categoryReorderTip => '拖动分类右侧的把手可调整顺序';

  @override
  String categoryLoadFailed(String error) {
    return '加载失败: $error';
  }

  @override
  String get iconPickerTitle => '选择图标';

  @override
  String get iconCategoryTransport => '交通';

  @override
  String get iconCategoryShopping => '购物';

  @override
  String get iconCategoryEntertainment => '娱乐';

  @override
  String get iconCategoryLife => '生活';

  @override
  String get iconCategoryHealth => '健康';

  @override
  String get iconCategoryEducation => '学习';

  @override
  String get iconCategoryWork => '工作';

  @override
  String get iconCategoryFinance => '理财';

  @override
  String get iconCategoryReward => '奖励';

  @override
  String get iconCategoryOther => '其他';

  @override
  String get iconCategoryDining => '餐饮';

  @override
  String get importTitle => '导入账单';

  @override
  String get importBillType => '账单类型';

  @override
  String get importBillTypeGeneric => '通用CSV';

  @override
  String get importBillTypeAlipay => '支付宝';

  @override
  String get importBillTypeWechat => '微信';

  @override
  String get importChooseFile => '选择文件';

  @override
  String get importNoFileSelected => '未选择文件';

  @override
  String get importHint => '提示：请选择一个文件开始导入（支持 CSV/TSV/XLSX）';

  @override
  String get importReading => '读取文件中…';

  @override
  String get importPreparing => '准备中…';

  @override
  String importColumnNumber(Object number) {
    return '第 $number 列';
  }

  @override
  String get importConfirmMapping => '确认映射';

  @override
  String get importCategoryMapping => '分类映射';

  @override
  String get importNoDataParsed => '未解析到任何数据，请返回上一页检查 CSV 内容或分隔符。';

  @override
  String get importFieldDate => '日期';

  @override
  String get importFieldType => '类型';

  @override
  String get importFieldAmount => '金额';

  @override
  String get importFieldCategory => '分类';

  @override
  String get importFieldAccount => '账户';

  @override
  String get importFieldNote => '备注';

  @override
  String get importPreview => '预览：';

  @override
  String importPreviewLimit(Object shown, Object total) {
    return '仅预览前 $shown 行，共 $total 行';
  }

  @override
  String get importCategoryNotSelected => '未选择\"分类\"列，请点击\"上一步\"返回并设置\"分类\"的列，再继续。';

  @override
  String get importCategoryMappingDescription => '请将左侧\"源分类名\"映射到系统内已有分类（或保持原名自动创建/合并）';

  @override
  String get importKeepOriginalName => '保持原名（自动创建/合并）';

  @override
  String importProgress(Object fail, Object ok) {
    return '导入中… 成功 $ok，失败 $fail';
  }

  @override
  String get importCancelImport => '取消导入';

  @override
  String get importCompleteTitle => '导入完成';

  @override
  String get importSelectCategoryFirst => '请先选择\"分类\"列再继续';

  @override
  String get importNextStep => '下一步';

  @override
  String get importPreviousStep => '上一步';

  @override
  String get importStartImport => '开始导入';

  @override
  String get importAutoDetect => '自动';

  @override
  String get importInProgress => '正在导入…';

  @override
  String importProgressDetail(Object done, Object fail, Object ok, Object total) {
    return '已完成：$done/$total，成功 $ok，失败 $fail';
  }

  @override
  String get importBackgroundImport => '后台导入';

  @override
  String get importCancelled => '（已取消）';

  @override
  String importCompleted(Object cancelled, Object fail, Object ok) {
    return '导入完成$cancelled：成功 $ok 条，失败 $fail 条';
  }

  @override
  String importSkippedNonTransactionTypes(int count) {
    return '跳过 $count 条非收支记录（债务等）';
  }

  @override
  String importTransactionFailed(Object error) {
    return '导入失败，已回滚所有更改：$error';
  }

  @override
  String importFileOpenError(String error) {
    return '无法打开文件选择器：$error';
  }

  @override
  String get mineTitle => '我的';

  @override
  String get mineReminder => '提醒设置';

  @override
  String get mineImport => '导入数据';

  @override
  String get mineExport => '导出数据';

  @override
  String get mineCloud => '云服务';

  @override
  String get mineUpdate => '检查更新';

  @override
  String get mineLanguageSettings => '语言';

  @override
  String get languageTitle => '语言设置';

  @override
  String get languageChinese => '中文';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSystemDefault => '跟随系统';

  @override
  String get deleteConfirmTitle => '删除确认';

  @override
  String get deleteConfirmMessage => '确定要删除这条记账吗？';

  @override
  String get mineSlogan => '蜜蜂记账，一笔一蜜';

  @override
  String get mineDisplayNameEditTitle => '设置昵称';

  @override
  String get mineDisplayNameHint => '输入昵称';

  @override
  String get mineDisplayNameSaved => '昵称已更新';

  @override
  String get mineGreetingMorning => '早上好';

  @override
  String get mineGreetingNoon => '中午好';

  @override
  String get mineGreetingAfternoon => '下午好';

  @override
  String get mineGreetingEvening => '晚上好';

  @override
  String get mineGreetingNight => '夜深了';

  @override
  String mineGreetingNamed(String greeting, String name) {
    return '$greeting，$name';
  }

  @override
  String get mineProfileEditTitle => '编辑资料';

  @override
  String get headerSkinTitle => '皮肤';

  @override
  String get headerSkinSubtitle => '跟随主题色,叠在头部之上';

  @override
  String get headerSkinGroupBasic => '基础';

  @override
  String get headerSkinGroupAnniversary => '周年纪念';

  @override
  String get headerSkinGroupGradient => '渐变';

  @override
  String get headerSkinGroupScene => '场景';

  @override
  String get headerSkinGroupPattern => '图案';

  @override
  String get headerSkinGroupGeometric => '几何艺术';

  @override
  String get headerSkinNone => '纯色';

  @override
  String get headerSkinAnniversary => '一岁星座';

  @override
  String get headerSkinAnnivCake => '周年蛋糕';

  @override
  String get headerSkinTabAll => '全部';

  @override
  String get headerSkinTabAnimated => '动态';

  @override
  String get headerSkinTabStatic => '静态';

  @override
  String get headerSkinAnimatedBadge => '动';

  @override
  String get headerSkinFixedPalette => '自带配色';

  @override
  String personalizeLockedBySkin(String skin) {
    return '当前皮肤「$skin」自带配色,主题色已随皮肤设定,暂不可更改。换回其它皮肤即可恢复你原来的颜色。';
  }

  @override
  String get personalizeFixedSkinAction => '换皮肤';

  @override
  String get headerSkinAurora => '极光';

  @override
  String get headerSkinMountains => '山峦';

  @override
  String get headerSkinBokeh => '光斑';

  @override
  String get headerSkinWaves => '波浪';

  @override
  String get headerSkinSunset => '日落';

  @override
  String get headerSkinClouds => '云朵';

  @override
  String get headerSkinExample => '示例';

  @override
  String get headerSkinHoneycomb => '蜂巢';

  @override
  String get headerSkinStarry => '星河';

  @override
  String get headerSkinStripes => '斜纹';

  @override
  String get headerSkinSkyline => '城市';

  @override
  String get headerSkinSakura => '樱花';

  @override
  String get headerSkinMeteor => '流星';

  @override
  String get headerSkinMemphis => '孟菲斯';

  @override
  String get headerSkinSilk => '丝带';

  @override
  String get headerSkinBubbles => '气泡';

  @override
  String get headerSkinGalaxy => '星系';

  @override
  String get headerSkinLowPoly => '低多边形';

  @override
  String get headerSkinPrism => '棱镜';

  @override
  String get headerSkinTerrazzo => '水磨石';

  @override
  String get mineAvatarTitle => '头像设置';

  @override
  String get mineAvatarFromGallery => '从相册选择';

  @override
  String get mineAvatarFromCamera => '拍照';

  @override
  String get mineAvatarDelete => '删除头像';

  @override
  String get annualInviteName => '一笔一光年';

  @override
  String get annualInviteDay => '你点亮了 1 天';

  @override
  String annualInviteYear(String year) {
    return '$year 年度账单';
  }

  @override
  String annualInviteDays(String days) {
    return '你点亮了 $days 天';
  }

  @override
  String annualInviteEntries(String entries) {
    return '你记下的 $entries 笔收支，连成了星图。';
  }

  @override
  String get annualInviteShort => '每一笔，都是一颗星';

  @override
  String get annualInviteOne => '这一笔，也值得记住';

  @override
  String get annualInviteQuiet => '你的年度星图已就绪';

  @override
  String get annualInvitePrivacy => '回顾这一年，金额默认隐藏。';

  @override
  String annualInviteStart(String year) {
    return '进入我的 $year';
  }

  @override
  String get annualInviteMute => '以后不再提醒我看年报';

  @override
  String get annualInviteMuted => '已关闭今后的年报提醒';

  @override
  String get annualInviteSetting => '跨年时提醒我查看年报';

  @override
  String get annualInviteUndo => '撤销';

  @override
  String get annualInviteOpen => '查看';

  @override
  String get annualInviteClose => '收起本年度提示条';

  @override
  String get annualInviteFailed => '年报暂时没能打开';

  @override
  String get annualInviteRetry => '重新加载';

  @override
  String get annualInviteReturn => '返回';

  @override
  String get annualInviteWait => '正在点亮星图…';

  @override
  String get annualStoryTitle => '一笔一光年';

  @override
  String get annualStoryFailed => '暂时无法打开沉浸版，请重试。';

  @override
  String get annualReportTitle => '年度账单';

  @override
  String annualReportSubtitle(int year) {
    return '回顾你的$year年财务足迹';
  }

  @override
  String get annualReportEntrySubtitle => '生成专属年度报告，分享你的记账故事';

  @override
  String annualReportNoData(int year) {
    return '暂无$year年数据';
  }

  @override
  String get annualReportPage1Title => '年度总览';

  @override
  String annualReportPage1Subtitle(int year) {
    return '$year年记账之旅';
  }

  @override
  String get annualReportTotalDays => '记账天数';

  @override
  String get annualReportTotalRecords => '记账笔数';

  @override
  String get annualReportTotalIncome => '总收入';

  @override
  String get annualReportTotalExpense => '总支出';

  @override
  String get annualReportNetSavings => '年度结余';

  @override
  String get annualReportPage2Title => '支出分析';

  @override
  String get annualReportPage2Subtitle => '你的钱花在哪了';

  @override
  String get annualReportPage3Title => '月度趋势';

  @override
  String get annualReportPage3Subtitle => '12个月的收支变化';

  @override
  String get annualReportHighestMonth => '支出最高月份';

  @override
  String get annualReportLowestMonth => '支出最低月份';

  @override
  String get annualReportPage4Title => '特别时刻';

  @override
  String get annualReportPage4Subtitle => '那些值得铭记的账单';

  @override
  String get annualReportLargestExpense => '年度最大支出';

  @override
  String get annualReportLargestIncome => '年度最大收入';

  @override
  String get annualReportFirstRecord => '第一笔记录';

  @override
  String get annualReportPage5Title => '年度成就';

  @override
  String get annualReportPage5Subtitle => '你的记账成就徽章';

  @override
  String get annualReportAchievementConsistent => '持之以恒';

  @override
  String annualReportAchievementConsistentDesc(int days) {
    return '连续记账超过$days天';
  }

  @override
  String get annualReportAchievementSaver => '精打细算';

  @override
  String get annualReportAchievementSaverDesc => '年度结余为正';

  @override
  String get annualReportAchievementDetail => '明察秋毫';

  @override
  String annualReportAchievementDetailDesc(int count) {
    return '记账笔数超过$count笔';
  }

  @override
  String get annualReportShareButton => '生成分享海报';

  @override
  String get annualReportGenerating => '正在生成年度报告...';

  @override
  String get annualReportSaveSuccess => '年度报告海报已保存';

  @override
  String get mineShareApp => '分享应用';

  @override
  String get mineShareWithFriends => '和好友分享蜜蜂记账';

  @override
  String get mineCopyPromoText => '复制推广文案';

  @override
  String get mineCopyPromoSubtitle => '一键复制分享给好友';

  @override
  String get mineShareGenerating => '正在生成分享海报...';

  @override
  String get sharePosterAppName => '蜜蜂记账';

  @override
  String get sharePosterSlogan => '一笔一蜜，记录美好生活';

  @override
  String get sharePosterFeature1 => '数据安全·你做主';

  @override
  String get sharePosterFeature2 => '完全开源·可审计';

  @override
  String get sharePosterFeature3 => 'AI智能记账·图片语音';

  @override
  String get sharePosterFeature4 => '拍照记账·自动识别';

  @override
  String get sharePosterFeature5 => '多账本·暗黑模式';

  @override
  String get sharePosterFeature6 => '自建云同步·永久免费';

  @override
  String get sharePosterScanText => '扫码访问开源项目';

  @override
  String get appPromoTagOpenSource => '开源';

  @override
  String get appPromoTagFree => '免费';

  @override
  String get appPromoFooterText => '让每一笔都有迹可循';

  @override
  String userProfileJourneyYears(int years) {
    return '记账达人 $years 年';
  }

  @override
  String get userProfileJourneyOneYear => '记账满一年';

  @override
  String get userProfileJourneyHalfYear => '坚持记账半年';

  @override
  String get userProfileJourneyThreeMonths => '记账三个月';

  @override
  String get userProfileJourneyOneMonth => '记账满一个月';

  @override
  String get userProfileJourneyOneWeek => '记账一周';

  @override
  String get userProfileJourneyStart => '开始记账之旅';

  @override
  String get userProfileDailyAverage => '日均记账';

  @override
  String get sharePosterSave => '保存到相册';

  @override
  String get sharePosterShare => '分享';

  @override
  String get sharePosterHideIncome => '隐藏收入';

  @override
  String get sharePosterShowIncome => '显示收入';

  @override
  String get sharePosterSaveSuccess => '已保存到相册';

  @override
  String get shareGuidanceCopyText => '用蜜蜂记账记录生活，开源免费无广告！🐝 下载地址：https://github.com/TNT-Likely/BeeCount';

  @override
  String get shareGuidanceCopied => '文案已复制';

  @override
  String get sharePosterSaveFailed => '保存失败';

  @override
  String get sharePosterPermissionDenied => '相册权限被拒绝，请在设置中开启';

  @override
  String get sharePosterGenerating => '生成中...';

  @override
  String get sharePosterGenerateFailed => '生成海报失败，请重试';

  @override
  String get sharePosterNoLedger => '请先选择一个账本';

  @override
  String get sharePosterYearTitle => '我的记账年度报告';

  @override
  String get sharePosterYearSubtitle => '用数据记录生活 用理性规划未来';

  @override
  String get sharePosterMonthTitle => '月度账单报告';

  @override
  String get sharePosterMonthSubtitle => '精打细算 理性消费';

  @override
  String get sharePosterLedgerTitle => '账本统计报告';

  @override
  String get sharePosterRecordDays => '记账天数';

  @override
  String get sharePosterRecordCount => '记账笔数';

  @override
  String get sharePosterTotalExpense => '总支出';

  @override
  String get sharePosterTotalIncome => '总收入';

  @override
  String get sharePosterYearBalance => '年度结余';

  @override
  String get sharePosterYearDeficit => '年度赤字';

  @override
  String get sharePosterMonthBalance => '月度结余';

  @override
  String get sharePosterBalance => '总结余';

  @override
  String get sharePosterAvgMonthlyExpense => '月均支出';

  @override
  String get sharePosterAvgMonthlyIncome => '月均收入';

  @override
  String get sharePosterAvgDailyExpense => '日均支出';

  @override
  String get sharePosterMaxExpenseMonth => '支出最高月份';

  @override
  String get sharePosterTopExpense => 'TOP 3 支出';

  @override
  String get sharePosterCompareLastMonth => '环比上月';

  @override
  String get sharePosterIncreaseRate => '较上月增长';

  @override
  String get sharePosterDecreaseRate => '较上月减少';

  @override
  String get sharePosterSavedMoneyTitle => '恭喜！本月比上月省了';

  @override
  String get sharePosterLedgerName => '账本名称';

  @override
  String get sharePosterUnitDay => '天';

  @override
  String get sharePosterUnitCount => '笔';

  @override
  String get sharePosterUnitYuan => '元';

  @override
  String userProfilePosterStartDate(String date) {
    return '记账始于 $date';
  }

  @override
  String get userProfilePosterRecordDays => '记账天数';

  @override
  String get userProfilePosterDaysUnit => '天';

  @override
  String get userProfilePosterRecordCount => '记账笔数';

  @override
  String get userProfilePosterCountUnit => '笔';

  @override
  String get userProfilePosterLedgerCount => '账本数量';

  @override
  String get userProfilePosterLedgerUnit => '本';

  @override
  String get mineDaysCount => '记账天数';

  @override
  String get mineTotalRecords => '总笔数';

  @override
  String get mineCurrentBalance => '账本结余';

  @override
  String get mineCloudService => '云服务';

  @override
  String get mineCloudServiceLoading => '加载中…';

  @override
  String get mineCloudServiceOffline => '默认模式 (离线)';

  @override
  String get mineCloudServiceCustom => '自定义 Supabase';

  @override
  String get mineCloudServiceWebDAV => '自定义云服务 (WebDAV)';

  @override
  String get mineSyncTitle => '同步';

  @override
  String get mineSyncNotLoggedIn => '未登录';

  @override
  String get mineSyncNotConfigured => '未配置云端';

  @override
  String get mineSyncNoRemote => '云端暂无数据';

  @override
  String mineSyncInSync(Object count) {
    return '已同步 (本地$count条)';
  }

  @override
  String get mineSyncInSyncSimple => '已同步';

  @override
  String mineSyncLocalNewer(Object count) {
    return '本地有更新 (本地$count条, 建议上传)';
  }

  @override
  String get mineSyncLocalNewerSimple => '本地有更新';

  @override
  String get mineSyncCloudNewer => '云端有更新 (建议下载同步)';

  @override
  String get mineSyncCloudNewerSimple => '云端有更新';

  @override
  String get mineSyncDifferent => '本地与云端有差异，建议下载对比';

  @override
  String get mineSyncError => '状态获取失败';

  @override
  String get mineSyncDetailTitle => '同步状态详情';

  @override
  String mineSyncLocalRecords(Object count) {
    return '本地记录数: $count';
  }

  @override
  String mineSyncCloudRecords(Object count) {
    return '云端记录数: $count';
  }

  @override
  String mineSyncCloudLatest(Object time) {
    return '云端最新记账时间: $time';
  }

  @override
  String mineSyncLocalFingerprint(Object fingerprint) {
    return '本地指纹: $fingerprint';
  }

  @override
  String mineSyncCloudFingerprint(Object fingerprint) {
    return '云端指纹: $fingerprint';
  }

  @override
  String mineSyncMessage(Object message) {
    return '说明: $message';
  }

  @override
  String get mineUploadTitle => '上传';

  @override
  String get mineUploadNeedLogin => '需登录';

  @override
  String get mineUploadNeedCloudService => '仅限云服务模式可用';

  @override
  String get mineUploadInProgress => '正在上传中…';

  @override
  String get mineUploadRefreshing => '刷新中…';

  @override
  String get mineUploadSynced => '已同步';

  @override
  String get mineUploadSuccess => '已上传';

  @override
  String get mineUploadSuccessMessage => '当前账本已同步到云端';

  @override
  String get mineDownloadTitle => '下载同步';

  @override
  String get mineDownloadNeedCloudService => '仅限云服务模式可用';

  @override
  String get mineDownloadComplete => '同步完成';

  @override
  String mineDownloadResult(Object inserted) {
    return '新增 $inserted 笔账单';
  }

  @override
  String get mineLoginTitle => '登录';

  @override
  String get mineLoginSubtitle => '仅在同步时需要';

  @override
  String get cloudReloginTitle => '重新登录';

  @override
  String get cloudReloginSuccess => '已重新登录';

  @override
  String get cloudReloginFailed => '重新登录失败';

  @override
  String get mineLoggedInEmail => '已登录';

  @override
  String get mineLogoutSubtitle => '点击可退出登录';

  @override
  String get mineLogoutConfirmTitle => '退出登录';

  @override
  String get mineLogoutConfirmMessage => '确定要退出当前账号登录吗？\n退出后将无法使用云同步功能。';

  @override
  String get mineLogoutButton => '退出';

  @override
  String get mineAutoSyncTitle => '自动同步账本';

  @override
  String get mineAutoSyncSubtitle => '记账后自动上传到云端';

  @override
  String get mineAutoSyncNeedLogin => '需登录后可开启';

  @override
  String get mineImportProgressTitle => '后台导入中…';

  @override
  String mineImportProgressSubtitle(Object done, Object fail, Object ok, Object total) {
    return '进度：$done/$total，成功 $ok，失败 $fail';
  }

  @override
  String get mineImportCompleteTitle => '导入完成';

  @override
  String get mineCategoryManagement => '分类管理';

  @override
  String get mineCategoryManagementSubtitle => '编辑自定义分类';

  @override
  String get mineCategoryMigration => '分类迁移';

  @override
  String get mineCategoryMigrationSubtitle => '将分类数据迁移到其他分类';

  @override
  String get mineRecurringTransactions => '周期账单';

  @override
  String get mineRecurringTransactionsSubtitle => '管理周期性账单';

  @override
  String get mineReminderSettings => '记账提醒';

  @override
  String get mineReminderSettingsSubtitle => '设置每日记账提醒';

  @override
  String get minePersonalize => '个性装扮';

  @override
  String get mineDisplayScale => '显示缩放';

  @override
  String get mineDisplayScaleSubtitle => '调整文字和界面元素大小';

  @override
  String get mineCheckUpdate => '检测更新';

  @override
  String get mineCheckUpdateSubtitle => '正在检查最新版本';

  @override
  String get mineUpdateDownload => '下载更新';

  @override
  String get mineFeedback => '问题反馈';

  @override
  String get mineFeedbackSubtitle => '提交问题或建议';

  @override
  String get feedbackChooseType => '选择反馈类型';

  @override
  String get feedbackBug => 'Bug 报告';

  @override
  String get feedbackQuestion => '使用问题';

  @override
  String get feedbackFeature => '功能请求';

  @override
  String get feedbackBugHint => '报告崩溃、报错或异常结果';

  @override
  String get feedbackQuestionHint => '询问现有功能的使用方法';

  @override
  String get feedbackFeatureHint => '提出新功能或改进建议';

  @override
  String get mineHelp => '使用帮助';

  @override
  String get helpCenterOpenInBrowser => '在浏览器中打开';

  @override
  String get helpCenterLoadFailed => '加载失败，请检查网络';

  @override
  String get helpCenterRetry => '重试';

  @override
  String get mineHelpSubtitle => '查看使用文档和常见问题';

  @override
  String get mineSupportAuthor => '给项目 Star ⭐️';

  @override
  String mineSupportAuthorSubtitle(String count) {
    return '开源免费，已有 $count 人 Star';
  }

  @override
  String get githubStarGuideTitle => '如何给项目 Star';

  @override
  String get githubStarGuideContent => '点击下方按钮打开 GitHub 页面后，点击图中标注的位置即可完成 Star';

  @override
  String get githubStarGuideButton => '前往 GitHub';

  @override
  String get categoryEditTitle => '编辑分类';

  @override
  String get categoryNewTitle => '新建分类';

  @override
  String get categoryDetailTooltip => '分类详情';

  @override
  String get categoryMigrationTooltip => '分类迁移';

  @override
  String get categoryMigrationTitle => '分类迁移';

  @override
  String get categoryMigrationDescription => '分类迁移说明';

  @override
  String get categoryMigrationDescriptionContent => '• 迁移所有个人账本中直接记到来源分类的账单。\n• 子分类及其账单保留原样。\n• 确认前请核对各账本笔数，迁移无法撤销。';

  @override
  String get categoryMigrationTypeLabel => '选择类型';

  @override
  String get categoryMigrationFromLabel => '迁出分类';

  @override
  String get categoryMigrationFromHint => '选择要迁出的分类';

  @override
  String get categoryMigrationToLabel => '迁入分类';

  @override
  String get categoryMigrationToHint => '选择迁入的分类';

  @override
  String get categoryMigrationToHintFirst => '请先选择迁出分类';

  @override
  String get categoryMigrationStartButton => '开始迁移';

  @override
  String get categoryMigrationCannotTitle => '无法迁移';

  @override
  String get categoryMigrationCannotMessage => '选择的分类无法进行迁移，请检查分类状态。';

  @override
  String get categoryExpenseType => '支出分类';

  @override
  String get categoryIncomeType => '收入分类';

  @override
  String get categoryDefaultTitle => '默认分类';

  @override
  String get categoryNameLabel => '分类名称';

  @override
  String get categoryNameHint => '请输入分类名称';

  @override
  String get categoryNameRequired => '请输入分类名称';

  @override
  String get categoryNameTooLong => '分类名称不能超过10个字';

  @override
  String get categoryNameDuplicate => '分类名称已存在';

  @override
  String get categoryIconLabel => '分类图标';

  @override
  String get categoryCustomIconTitle => '自定义图标';

  @override
  String get categoryCustomIconTapToSelect => '点击选择图片';

  @override
  String get categoryCustomIconTapToChange => '点击更换图片';

  @override
  String get categoryCustomIconError => '选择图片时出错';

  @override
  String get categoryCustomIconRequired => '请选择自定义图标图片';

  @override
  String get categoryCustomIconCrop => '裁剪图标';

  @override
  String get categoryDangerousOperations => '危险操作';

  @override
  String get categoryDeleteTitle => '删除分类';

  @override
  String get categoryDeleteSubtitle => '删除后无法恢复';

  @override
  String get categorySaveError => '保存失败';

  @override
  String categoryUpdated(Object name) {
    return '分类\"$name\"已更新';
  }

  @override
  String categoryCreated(Object name) {
    return '分类\"$name\"已创建';
  }

  @override
  String get categoryCannotDelete => '无法删除';

  @override
  String categoryCannotDeleteMessage(int count) {
    return '该分类下还有 $count 笔交易记录，请先处理这些记录。';
  }

  @override
  String get categoryShare => '分享分类';

  @override
  String get categoryImport => '导入分类';

  @override
  String get categoryClearUnused => '清理未使用分类';

  @override
  String get categoryClearUnusedTitle => '清理未使用分类';

  @override
  String categoryClearUnusedMessage(int count) {
    return '确定要删除 $count 个未使用的分类吗？此操作无法撤销。';
  }

  @override
  String get categoryClearUnusedListTitle => '将被删除的分类：';

  @override
  String get categoryClearUnusedEmpty => '没有未使用的分类';

  @override
  String categoryClearUnusedSuccess(int count) {
    return '已删除 $count 个分类';
  }

  @override
  String get categoryClearUnusedFailed => '清空失败';

  @override
  String get categoryShareScopeTitle => '选择分享范围';

  @override
  String get categoryShareScopeExpense => '仅支出分类';

  @override
  String get categoryShareScopeIncome => '仅收入分类';

  @override
  String get categoryShareScopeAll => '全部分类';

  @override
  String categoryShareSuccess(Object path) {
    return '已保存到 $path';
  }

  @override
  String get categoryShareSubject => 'BeeCount 分类配置';

  @override
  String get categoryShareFailed => '分享失败';

  @override
  String get categoryImportInvalidFile => '请选择分类包文件（.zip）';

  @override
  String get categoryImportModeTitle => '选择导入模式';

  @override
  String get categoryImportModeMerge => '合并';

  @override
  String get categoryImportModeMergeDesc => '保留现有分类，新增不存在的';

  @override
  String get categoryImportModeOverwrite => '覆盖';

  @override
  String get categoryImportModeOverwriteDesc => '预览并删除包内收支类型下未使用的分类';

  @override
  String get categoryImportSuccess => '导入成功';

  @override
  String categoryImportSuccessDetail(int imported, int skipped, int icons) {
    return '已导入 $imported 个分类，跳过 $skipped 个，导入 $icons 个图标';
  }

  @override
  String get categoryImportFailed => '导入失败';

  @override
  String get categoryDeleteConfirmTitle => '删除分类';

  @override
  String categoryDeleteConfirmMessage(Object name) {
    return '确定要删除分类\"$name\"吗？此操作无法撤销。';
  }

  @override
  String get categoryDeleteError => '删除失败';

  @override
  String categoryDeleted(Object name) {
    return '分类\"$name\"已删除';
  }

  @override
  String get categoryManageChildren => '管理';

  @override
  String get categorySubCategoryTitle => '二级分类';

  @override
  String get categorySubCategoryDescriptionEnabled => '此分类属于某个一级分类';

  @override
  String get categorySubCategoryDescriptionDisabled => '此分类为独立的一级分类';

  @override
  String get categoryParentCategoryTitle => '父分类';

  @override
  String get categoryParentCategoryHint => '请选择父分类';

  @override
  String get categorySelectParentTitle => '选择父分类';

  @override
  String categorySubCategoryCreated(Object name) {
    return '已添加二级分类：$name';
  }

  @override
  String get categoryParentRequired => '请选择父分类';

  @override
  String get categoryParentRequiredTitle => '错误';

  @override
  String get categoryExpenseList => '餐饮-交通-购物-娱乐-居家-家庭-通讯-水电-住房-医疗-教育-宠物-运动-数码-旅行-烟酒-母婴-美容-维修-社交-学习-汽车-打车-地铁-外卖-物业-停车-捐赠-送礼-纳税-饮料-服装-零食-发红包-水果-游戏-书-爱人-装修-日用品-彩票-股票-社保-快递-工作';

  @override
  String get categoryIncomeList => '工资-理财-收红包-奖金-报销-兼职-收礼-利息-退款-投资收益-二手转卖-社会保障-退税退费-公积金';

  @override
  String get categoryExpenseDining => '餐饮-早餐-午餐-晚餐-美团外卖-饿了么外卖-京东外卖-餐厅-美食';

  @override
  String get categoryExpenseSnacks => '零食-饼干-薯片-糖果-巧克力-坚果';

  @override
  String get categoryExpenseFruit => '水果-苹果-香蕉-橙子-葡萄-西瓜-其他水果';

  @override
  String get categoryExpenseBeverage => '饮品-奶茶-咖啡-果汁-汽水-矿泉水';

  @override
  String get categoryExpensePastry => '糕点-蛋糕-面包-甜点-曲奇';

  @override
  String get categoryExpenseCooking => '做饭食材-蔬菜-肉类-水产-调料-粮油';

  @override
  String get categoryExpenseShopping => '购物-服装-鞋帽-包包-配饰-日用百货';

  @override
  String get categoryExpensePets => '宠物-宠物食品-宠物用品-宠物医疗-宠物美容';

  @override
  String get categoryExpenseTransport => '交通-地铁-公交-出租车-网约车-停车费-加油';

  @override
  String get categoryExpenseCar => '汽车-汽车保养-汽车维修-汽车保险-洗车-违章罚款';

  @override
  String get categoryExpenseClothing => '服饰-上衣-裤子-裙子-鞋子-服饰配件';

  @override
  String get categoryExpenseDailyGoods => '日用品-洗护用品-纸品-清洁用品-厨房用品';

  @override
  String get categoryExpenseEducation => '教育-学费-培训费-书籍-文具-办公用品';

  @override
  String get categoryExpenseInvestLoss => '投资亏损-股票亏损-基金亏损-其他投资亏损';

  @override
  String get categoryExpenseEntertainment => '娱乐-电影-KTV-游乐场-酒吧-其他娱乐';

  @override
  String get categoryExpenseGame => '游戏-游戏充值-游戏装备-游戏会员';

  @override
  String get categoryExpenseHealthProducts => '保健品-维生素-保健食品-营养品';

  @override
  String get categoryExpenseSubscription => '订阅服务-视频会员-音乐会员-云存储-其他订阅';

  @override
  String get categoryExpenseSports => '运动-健身房-运动装备-运动课程-户外活动';

  @override
  String get categoryExpenseHousing => '住房-房租-物业费-房贷-装修';

  @override
  String get categoryExpenseHome => '居家-家具-家电-装饰品-床上用品';

  @override
  String get categoryExpenseBeauty => '美容-护肤品-化妆品-美容美发-美甲';

  @override
  String get categoryIncomeSalary => '工资-基本工资-绩效奖金-年终奖-加班费';

  @override
  String get categoryIncomeInvestment => '理财-基金收益-股票分红-理财产品-其他理财';

  @override
  String get categoryIncomeRedPacket => '红包-节日红包-生日红包-随礼回礼';

  @override
  String get categoryIncomeBonus => '奖金-年度奖金-季度奖-项目奖金-其他奖金';

  @override
  String get categoryIncomeReimbursement => '报销-差旅报销-餐费报销-其他报销';

  @override
  String get categoryIncomePartTime => '兼职-兼职收入-外快';

  @override
  String get categoryIncomeGift => '礼金-结婚礼金-生日礼金-其他礼金';

  @override
  String get categoryIncomeInterest => '利息-银行利息-其他利息';

  @override
  String get categoryIncomeRefund => '退款-购物退款-服务退款-其他退款';

  @override
  String get categoryIncomeInvestIncome => '投资收益-股票收益-基金投资-其他投资收益';

  @override
  String get categoryIncomeSecondHand => '二手交易-闲置物品-二手商品';

  @override
  String get categoryIncomeSocialBenefit => '社会福利-失业保险-生育津贴-其他补贴';

  @override
  String get categoryIncomeTaxRefund => '退税-个税退税-其他退费';

  @override
  String get categoryIncomeProvidentFund => '公积金-公积金提取-公积金利息';

  @override
  String get personalizeTitle => '主题色';

  @override
  String get personalizeSubtitle => '选择或自定义应用主题色';

  @override
  String get personalizeCustomColor => '选择自定义颜色';

  @override
  String get personalizeCustomTitle => '自定义';

  @override
  String personalizeHue(Object value) {
    return '色相 ($value°)';
  }

  @override
  String personalizeSaturation(Object value) {
    return '饱和度 ($value%)';
  }

  @override
  String personalizeBrightness(Object value) {
    return '亮度 ($value%)';
  }

  @override
  String get personalizeSelectColor => '选择此颜色';

  @override
  String get appearanceThemeMode => '外观模式';

  @override
  String get appearanceThemeModeSystem => '跟随系统';

  @override
  String get appearanceThemeModeLight => '亮色模式';

  @override
  String get appearanceThemeModeDark => '暗黑模式';

  @override
  String get appearanceDarkModePattern => '暗黑模式头部图案';

  @override
  String get appearancePatternNone => '无';

  @override
  String get appearancePatternIcons => '图标平铺';

  @override
  String get appearancePatternParticles => '粒子星星';

  @override
  String get appearancePatternHoneycomb => '蜂巢六边形';

  @override
  String get appearanceAmountFormat => '余额显示格式';

  @override
  String get appearanceAmountFormatFull => '完整金额';

  @override
  String get appearanceAmountFormatFullDesc => '显示完整金额，如 123,456.78';

  @override
  String get appearanceAmountFormatCompact => '简洁显示';

  @override
  String get appearanceAmountFormatCompactDesc => '大金额缩写，如 12.3万（仅对账户余额生效）';

  @override
  String get appearanceSkinAnimation => '皮肤动效';

  @override
  String get appearanceSkinAnimationDesc => '关闭后动态皮肤停在静止画面，更省电';

  @override
  String get appearanceShowTransactionTime => '显示交易时间';

  @override
  String get appearanceShowTransactionTimeDesc => '在账单列表显示时分，编辑时可选择时间';

  @override
  String get appearanceNoteDisplay => '备注显示方式';

  @override
  String get appearanceNoteDisplayCategory => '分类优先';

  @override
  String get appearanceNoteDisplayCategoryDesc => '显示分类名,备注以括号附在后面';

  @override
  String get appearanceNoteDisplayNote => '备注优先';

  @override
  String get appearanceNoteDisplayNoteDesc => '有备注时显示备注,无备注时显示分类名';

  @override
  String get appearanceNoteHistory => '历史备注';

  @override
  String get appearanceNoteHistoryScope => '展示范围';

  @override
  String get appearanceNoteHistoryScopeAllCategories => '全部分类';

  @override
  String get appearanceNoteHistoryScopeCurrentCategory => '当前分类';

  @override
  String get appearanceNoteHistorySort => '排序方式';

  @override
  String get appearanceNoteHistorySortFrequency => '使用频次';

  @override
  String get appearanceNoteHistorySortRecent => '最近使用';

  @override
  String get appearanceNoteHistoryLimit => '显示数量';

  @override
  String get appearanceNoteHistoryLimitHint => '可设置 1 至 100 条';

  @override
  String get appearanceNoteHistoryLimitInvalid => '请输入 1 至 100 的整数';

  @override
  String get appearanceColorScheme => '收支颜色方案';

  @override
  String get appearanceColorSchemeOn => '红色收入 · 绿色支出';

  @override
  String get appearanceColorSchemeOff => '红色支出 · 绿色收入';

  @override
  String get appearanceColorSchemeOnDesc => '红色表示收入，绿色表示支出';

  @override
  String get appearanceColorSchemeOffDesc => '红色表示支出，绿色表示收入';

  @override
  String fontSettingsCurrentScale(Object scale) {
    return '当前缩放：x$scale';
  }

  @override
  String get fontSettingsPreview => '实时预览';

  @override
  String get fontSettingsPreviewText => '今天吃饭花了 23.50 元，记一笔；\n本月已记账 45 天，共 320 条记录；\n坚持就是胜利！';

  @override
  String fontSettingsCurrentLevel(Object level, Object scale) {
    return '当前档位：$level  (倍率 x$scale)';
  }

  @override
  String get fontSettingsQuickLevel => '快速档位';

  @override
  String get fontSettingsCustomAdjust => '自定义调整';

  @override
  String get fontSettingsDescription => '说明：此设置确保所有设备在1.0倍时显示效果一致，设备差异已自动补偿；调整数值可在一致基础上进行个性化缩放。';

  @override
  String get fontSettingsExtraSmall => '极小';

  @override
  String get fontSettingsVerySmall => '很小';

  @override
  String get fontSettingsSmall => '较小';

  @override
  String get fontSettingsStandard => '标准';

  @override
  String get fontSettingsLarge => '较大';

  @override
  String get fontSettingsBig => '大';

  @override
  String get fontSettingsVeryBig => '很大';

  @override
  String get fontSettingsExtraBig => '极大';

  @override
  String get fontSettingsMoreStyles => '更多风格';

  @override
  String get fontSettingsPageTitle => '页面标题';

  @override
  String get fontSettingsBlockTitle => '区块标题';

  @override
  String get fontSettingsBodyExample => '正文示例';

  @override
  String get fontSettingsLabelExample => '标签说明';

  @override
  String get fontSettingsStrongNumber => '强调数字';

  @override
  String get fontSettingsListTitle => '列表项标题';

  @override
  String get fontSettingsListSubtitle => '辅助说明文本';

  @override
  String get fontSettingsScreenInfo => '屏幕适配信息';

  @override
  String get fontSettingsScreenDensity => '屏幕密度';

  @override
  String get fontSettingsScreenWidth => '屏幕宽度';

  @override
  String get fontSettingsDeviceScale => '设备缩放';

  @override
  String get fontSettingsUserScale => '用户缩放';

  @override
  String get fontSettingsFinalScale => '最终缩放';

  @override
  String get fontSettingsBaseDevice => '基准设备';

  @override
  String get fontSettingsRecommendedScale => '推荐缩放';

  @override
  String get fontSettingsYes => '是';

  @override
  String get fontSettingsNo => '否';

  @override
  String get fontSettingsScaleExample => '此方框和间距会根据设备自动缩放';

  @override
  String get fontSettingsPreciseAdjust => '精确调整';

  @override
  String get fontSettingsResetTo1x => '重置到1.0x';

  @override
  String get fontSettingsAdaptBase => '适配基准';

  @override
  String get reminderTitle => '记账提醒';

  @override
  String get reminderSubtitle => '设置每日记账提醒时间';

  @override
  String get reminderDailyTitle => '每日记账提醒';

  @override
  String get reminderDailySubtitle => '开启后将在指定时间提醒您记账';

  @override
  String get reminderDailyBody => '别忘了记录今天的收支哦 💰';

  @override
  String get reminderTimeTitle => '提醒时间';

  @override
  String get commonSelectTime => '选择时间';

  @override
  String get reminderTestNotification => '发送测试通知';

  @override
  String get reminderTestSent => '测试通知已发送';

  @override
  String get reminderTestTitle => '测试通知';

  @override
  String get reminderTestBody => '这是一条测试通知，点击查看效果';

  @override
  String get reminderCheckBattery => '检查电池优化状态';

  @override
  String get reminderBatteryStatus => '电池优化状态';

  @override
  String reminderManufacturer(Object value) {
    return '设备制造商: $value';
  }

  @override
  String reminderModel(Object value) {
    return '设备型号: $value';
  }

  @override
  String reminderAndroidVersion(Object value) {
    return 'Android版本: $value';
  }

  @override
  String get reminderBatteryIgnored => '电池优化状态: 已忽略 ✅';

  @override
  String get reminderBatteryNotIgnored => '电池优化状态: 未忽略 ⚠️';

  @override
  String get reminderBatteryAdvice => '建议关闭电池优化以确保通知正常工作';

  @override
  String get reminderCheckChannel => '检查通知渠道设置';

  @override
  String get reminderChannelStatus => '通知渠道状态';

  @override
  String get reminderChannelEnabled => '渠道启用: 是 ✅';

  @override
  String get reminderChannelDisabled => '渠道启用: 否 ❌';

  @override
  String reminderChannelImportance(Object value) {
    return '重要性: $value';
  }

  @override
  String get reminderChannelSoundOn => '声音: 开启 🔊';

  @override
  String get reminderChannelSoundOff => '声音: 关闭 🔇';

  @override
  String get reminderChannelVibrationOn => '震动: 开启 📳';

  @override
  String get reminderChannelVibrationOff => '震动: 关闭';

  @override
  String get reminderChannelDndBypass => '勿扰模式: 可绕过';

  @override
  String get reminderChannelDndNoBypass => '勿扰模式: 不可绕过';

  @override
  String get reminderChannelAdvice => '⚠️ 建议设置：';

  @override
  String get reminderChannelAdviceImportance => '• 重要性：紧急或高';

  @override
  String get reminderChannelAdviceSound => '• 开启声音和震动';

  @override
  String get reminderChannelAdviceBanner => '• 允许横幅通知';

  @override
  String get reminderChannelAdviceXiaomi => '• 小米手机需单独设置每个渠道';

  @override
  String get reminderChannelGood => '✅ 通知渠道配置良好';

  @override
  String get reminderOpenAppSettings => '打开应用设置';

  @override
  String get reminderAppSettingsMessage => '请在设置中允许通知、关闭电池优化';

  @override
  String get reminderDescription => '提示：开启记账提醒后，系统会在每天指定时间发送通知提醒您记录收支。';

  @override
  String get reminderIOSInstructions => '🍎 iOS通知设置：\n• 设置 > 通知 > 蜜蜂记账\n• 开启\"允许通知\"\n• 设置通知样式：横幅或提醒\n• 开启声音和震动\n\n⚠️ 重要提示：\n• iOS本地通知依赖应用进程\n• 请勿在任务管理器中划掉应用\n• 应用在后台或前台时通知正常\n• 完全关闭应用会导致通知失效\n\n💡 使用建议：\n• 日常使用后直接按Home键退出\n• iOS会自动管理后台应用\n• 保持应用在后台即可收到提醒';

  @override
  String get reminderAndroidInstructions => '如果通知无法正常工作，请检查：\n• 已允许应用发送通知\n• 关闭应用的电池优化/省电模式\n• 允许应用在后台运行和自启动\n• Android 12+需要精确闹钟权限\n\n📱 小米手机特殊设置：\n• 设置 > 应用管理 > 蜜蜂记账 > 通知管理\n• 点击\"记账提醒\"渠道\n• 设置重要性为\"紧急\"或\"高\"\n• 开启\"横幅通知\"、\"声音\"、\"震动\"\n• 安全中心 > 应用管理 > 权限 > 自启动\n\n🔒 锁定后台方法：\n• 最近任务中找到蜜蜂记账\n• 向下拉动应用卡片显示锁定图标\n• 点击锁定图标防止被清理';

  @override
  String get categoryDetailLoadFailed => '加载失败';

  @override
  String get categoryDetailSummaryTitle => '分类汇总';

  @override
  String get categoryDetailTotalCount => '总笔数';

  @override
  String get categoryDetailTotalAmount => '总金额';

  @override
  String get categoryDetailAverageAmount => '平均金额';

  @override
  String get categoryDetailSortTitle => '排序';

  @override
  String get categoryDetailSortTimeDesc => '时间↓';

  @override
  String get categoryDetailSortTimeAsc => '时间↑';

  @override
  String get categoryDetailSortAmountDesc => '金额↓';

  @override
  String get categoryDetailSortAmountAsc => '金额↑';

  @override
  String get categoryDetailNoTransactions => '暂无交易记录';

  @override
  String get categoryDetailNoTransactionsSubtext => '该分类下还没有任何交易记录';

  @override
  String get categoryDetailDeleteFailed => '删除失败';

  @override
  String get categoryMigrationConfirmTitle => '确认迁移';

  @override
  String categoryMigrationConfirmMessage(Object count, Object fromName, Object toName) {
    return '确定要将「$fromName」的 $count 笔交易迁移到「$toName」吗？\n\n此操作不可撤销！';
  }

  @override
  String get categoryMigrationConfirmOk => '确认迁移';

  @override
  String get categoryMigrationCompleteTitle => '迁移完成';

  @override
  String categoryMigrationCompleteMessage(Object count, Object fromName, Object toName) {
    return '成功将 $count 笔交易从「$fromName」迁移到「$toName」。';
  }

  @override
  String get categoryMigrationFailedTitle => '迁移失败';

  @override
  String categoryMigrationFailedMessage(Object error) {
    return '迁移过程中发生错误：$error';
  }

  @override
  String categoryMigrationTransactionLabel(int count) {
    return '$count笔';
  }

  @override
  String get mineImportCompleteAllSuccess => '全部成功';

  @override
  String get mineCheckUpdateDetecting => '检测更新中...';

  @override
  String get mineCheckUpdateSubtitleDetecting => '正在检查最新版本';

  @override
  String get mineUpdateDownloadTitle => '下载更新';

  @override
  String get cloudTest => '测试';

  @override
  String get cloudSwitched => '已切换';

  @override
  String get cloudSwitchFailed => '切换失败';

  @override
  String get cloudSupabaseUrlLabel => 'Supabase URL';

  @override
  String get cloudSupabaseUrlHint => 'https://xxx.supabase.co';

  @override
  String get cloudAnonKeyLabel => 'Anon Key';

  @override
  String get cloudSelectServiceType => '选择云服务类型';

  @override
  String get cloudMultiDeviceWarningTitle => '多设备使用提醒';

  @override
  String get cloudMultiDeviceWarningMessage => '换设备前记得先上传，到新设备后先下载再记账。不要同时在两台设备上记同一个账本。点击查看详情 →';

  @override
  String get cloudWebdavUrlLabel => 'WebDAV 服务器地址';

  @override
  String get cloudWebdavUrlHint => 'https://dav.jianguoyun.com/dav/';

  @override
  String get cloudWebdavUsernameLabel => '用户名';

  @override
  String get cloudWebdavPasswordLabel => '密码';

  @override
  String get cloudWebdavPathHint => '/BeeCount';

  @override
  String get cloudS3EndpointLabel => '端点地址';

  @override
  String get cloudS3EndpointHint => 's3.amazonaws.com 或自定义端点';

  @override
  String get cloudS3RegionLabel => '区域';

  @override
  String get cloudS3RegionHint => 'us-east-1（留空自动）';

  @override
  String get cloudS3AccessKeyLabel => 'Access Key';

  @override
  String get cloudS3AccessKeyHint => '您的 Access Key ID';

  @override
  String get cloudS3SecretKeyLabel => 'Secret Key';

  @override
  String get cloudS3SecretKeyHint => '您的 Secret Access Key';

  @override
  String get cloudS3BucketLabel => '存储桶名称';

  @override
  String get cloudS3BucketHint => 'beecount-data';

  @override
  String get cloudS3UseSSLLabel => '使用 HTTPS';

  @override
  String get cloudS3PortLabel => '端口（可选）';

  @override
  String get cloudS3PortHint => '留空使用默认端口';

  @override
  String get cloudSupabaseBucketLabel => 'Storage Bucket 名称';

  @override
  String get cloudSupabaseBucketHint => '留空使用默认值 beecount-backups';

  @override
  String get authRememberAccount => '记住账号密码';

  @override
  String get authRememberAccountHint => '下次登录时自动填充（仅Supabase）';

  @override
  String get cloudConfigSaved => '配置已保存';

  @override
  String get cloudTestSuccess => '连接测试成功！';

  @override
  String get cloudTestFailed => '连接测试失败，请检查配置是否正确。';

  @override
  String get cloudTestError => '测试失败';

  @override
  String get authLogin => '登录';

  @override
  String get authEmail => '邮箱';

  @override
  String get authPassword => '密码';

  @override
  String get authInvalidEmail => '请输入有效的邮箱地址';

  @override
  String get authNoAccountYet => '还没有账号？';

  @override
  String get authViewRegisterGuide => '查看注册指引';

  @override
  String get authErrorInvalidCredentials => '邮箱或密码不正确。';

  @override
  String get authErrorEmailNotConfirmed => '邮箱未验证，请先到邮箱完成验证再登录。';

  @override
  String get authErrorRateLimit => '操作过于频繁，请稍后再试。';

  @override
  String get authErrorNetworkIssue => '网络异常，请检查网络后重试。';

  @override
  String get authErrorLoginFailed => '登录失败，请稍后再试。';

  @override
  String get authErrorEmailInvalid => '邮箱地址无效，请检查是否拼写有误。';

  @override
  String get authErrorWeakPassword => '密码过于简单，请包含字母和数字，长度至少 6 位。';

  @override
  String get importSelectCsvFile => '请选择文件进行导入（支持 CSV/TSV/XLSX 格式）';

  @override
  String get exportTitle => '导出';

  @override
  String get exportDescription => '将所选账本的账单导出为 CSV。';

  @override
  String get exportDateRange => '时间范围';

  @override
  String get exportAllDates => '全部时间';

  @override
  String get exportThisMonth => '本月';

  @override
  String get exportLastMonth => '上月';

  @override
  String get exportCustomDates => '自定义';

  @override
  String get exportCustomDateRangeTitle => '自定义时间范围';

  @override
  String get exportCountingTransactions => '正在统计账单…';

  @override
  String get exportRetryCount => '重试';

  @override
  String get exportCountFailed => '无法统计账单笔数。';

  @override
  String get exportEmptyRange => '该时间范围内没有账单，CSV 将保留表头。';

  @override
  String exportCountedButton(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '导出 $countString 笔';
  }

  @override
  String exportCountedShareButton(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '导出并分享 $countString 笔';
  }

  @override
  String get exportButtonIOS => '导出并分享';

  @override
  String get exportButtonAndroid => '导出数据';

  @override
  String exportSavedTo(String path) {
    return '已保存到：$path';
  }

  @override
  String get exportCsvHeaderType => '类型';

  @override
  String get exportCsvHeaderCategory => '分类';

  @override
  String get exportCsvHeaderSubCategory => '二级分类';

  @override
  String get exportCsvHeaderAmount => '金额';

  @override
  String get exportCsvHeaderAccount => '账户';

  @override
  String get exportCsvHeaderFromAccount => '转出账户';

  @override
  String get exportCsvHeaderToAccount => '转入账户';

  @override
  String get exportCsvHeaderNote => '备注';

  @override
  String get exportCsvHeaderTime => '时间';

  @override
  String get exportCsvHeaderTags => '标签';

  @override
  String get exportCsvHeaderAttachments => '附件';

  @override
  String get exportShareText => 'BeeCount 导出文件';

  @override
  String get exportSuccessTitle => '导出成功';

  @override
  String exportSuccessMessageIOS(String path) {
    return '已保存并可在分享历史中找到：\n$path';
  }

  @override
  String exportSuccessMessageAndroid(String path) {
    return '已保存到：\n$path';
  }

  @override
  String get exportFailedTitle => '导出失败';

  @override
  String get exportTypeIncome => '收入';

  @override
  String get exportTypeExpense => '支出';

  @override
  String get exportTypeTransfer => '转账';

  @override
  String get personalizeThemeHoney => '蜜蜂黄';

  @override
  String get personalizeThemeOrange => '火焰橙';

  @override
  String get personalizeThemeGreen => '琉璃绿';

  @override
  String get personalizeThemePurple => '青莲紫';

  @override
  String get personalizeThemePink => '樱绯红';

  @override
  String get personalizeThemeBlue => '晴空蓝';

  @override
  String get personalizeThemeMint => '林间月';

  @override
  String get personalizeThemeSand => '黄昏沙丘';

  @override
  String get personalizeThemeLavender => '雪与松';

  @override
  String get personalizeThemeSky => '迷雾仙境';

  @override
  String get personalizeThemeWarmOrange => '暖阳橘';

  @override
  String get personalizeThemeMintGreen => '薄荷青';

  @override
  String get personalizeThemeRoseGold => '玫瑰金';

  @override
  String get personalizeThemeDeepBlue => '深海蓝';

  @override
  String get personalizeThemeMapleRed => '枫叶红';

  @override
  String get personalizeThemeEmerald => '翡翠绿';

  @override
  String get personalizeThemeLavenderPurple => '薰衣草';

  @override
  String get personalizeThemeAmber => '琥珀黄';

  @override
  String get personalizeThemeRouge => '胭脂红';

  @override
  String get personalizeThemeIndigo => '靛青蓝';

  @override
  String get personalizeThemeOlive => '橄榄绿';

  @override
  String get personalizeThemeCoral => '珊瑚粉';

  @override
  String get personalizeThemeDarkGreen => '墨绿色';

  @override
  String get personalizeThemeViolet => '紫罗兰';

  @override
  String get personalizeThemeSunset => '日落橙';

  @override
  String get personalizeThemePeacock => '孔雀蓝';

  @override
  String get personalizeThemeLime => '柠檬绿';

  @override
  String get analyticsMonthlyAvg => '月均';

  @override
  String get analyticsDailyAvg => '日均';

  @override
  String get analyticsOverallAvg => '平均值';

  @override
  String get analyticsTotalIncome => '总收入： ';

  @override
  String get analyticsTotalExpense => '总支出： ';

  @override
  String get analyticsBalance => '结余： ';

  @override
  String analyticsAvgIncome(String avgLabel) {
    return '$avgLabel收入： ';
  }

  @override
  String analyticsAvgExpense(String avgLabel) {
    return '$avgLabel支出： ';
  }

  @override
  String get analyticsExpense => '支出';

  @override
  String get analyticsIncome => '收入';

  @override
  String analyticsTotal(String type) {
    return '总$type： ';
  }

  @override
  String analyticsAverage(String avgLabel) {
    return '$avgLabel： ';
  }

  @override
  String get updateCheckTitle => '检查更新';

  @override
  String updateNewVersionTitle(String version) {
    return '发现新版本 $version';
  }

  @override
  String get updateNoApkFound => '未找到APK下载链接';

  @override
  String get updateAlreadyLatest => '当前已是最新版本';

  @override
  String get updateCheckFailed => '检查更新失败';

  @override
  String get updatePermissionDenied => '权限被拒绝';

  @override
  String get updateUserCancelled => '用户取消';

  @override
  String get updateDownloadTitle => '下载更新';

  @override
  String updateDownloading(String percent) {
    return '下载中: $percent%';
  }

  @override
  String get updateDownloadBackgroundHint => '可以将应用切换到后台，下载会继续进行';

  @override
  String get updateCancelButton => '取消';

  @override
  String get updateBackgroundDownload => '后台下载';

  @override
  String get updateLaterButton => '稍后';

  @override
  String get updateDownloadButton => '下载';

  @override
  String get updateInstallingCachedApk => '正在安装缓存的APK';

  @override
  String get updateDownloadComplete => '下载完成';

  @override
  String get updateInstallStarted => '下载完成，安装程序已启动';

  @override
  String get updateInstallFailed => '安装失败';

  @override
  String get updateDownloadFailed => '下载失败';

  @override
  String get updateInstallNow => '立即安装';

  @override
  String get updateNotificationPermissionTitle => '通知权限被拒绝';

  @override
  String get updateCheckFailedTitle => '检测更新失败';

  @override
  String get updateDownloadFailedTitle => '下载失败';

  @override
  String get updateGoToGitHub => '前往GitHub';

  @override
  String get updateCannotOpenLink => '无法打开链接';

  @override
  String get updateManualVisit => '请手动在浏览器中访问：\\nhttps://github.com/TNT-Likely/BeeCount/releases';

  @override
  String get updateNoLocalApkTitle => '未找到更新包';

  @override
  String get updateInstallPackageTitle => '安装更新包';

  @override
  String get updateMultiplePackagesTitle => '找到多个更新包';

  @override
  String get updateSearchFailedTitle => '查找失败';

  @override
  String get updateFoundCachedPackageTitle => '发现已下载的更新包';

  @override
  String get updateIgnoreButton => '忽略';

  @override
  String get updateInstallFailedTitle => '安装失败';

  @override
  String get updateInstallFailedMessage => '无法启动APK安装程序，请检查文件权限。';

  @override
  String get updateErrorTitle => '错误';

  @override
  String get updateCheckingPermissions => '检查权限...';

  @override
  String get updateCheckingCache => '检查本地缓存...';

  @override
  String get updatePreparingDownload => '准备下载...';

  @override
  String get updateUserCancelledDownload => '用户取消下载';

  @override
  String get updateStartingInstaller => '正在启动安装...';

  @override
  String get updateInstallerStarted => '安装程序已启动';

  @override
  String get updateInstallationFailed => '安装失败';

  @override
  String get updateDownloadCompleted => '下载完成';

  @override
  String get updateDownloadCompletedManual => '下载完成，可以手动安装';

  @override
  String get updateDownloadCompletedDialog => '下载完成，请手动安装（弹窗异常）';

  @override
  String get updateDownloadCompletedContext => '下载完成，请手动安装';

  @override
  String get updateDownloadFailedGeneric => '下载失败';

  @override
  String get updateCheckingUpdate => '正在检查更新...';

  @override
  String get updateCurrentLatestVersion => '当前已是最新版本';

  @override
  String get updateCheckFailedGeneric => '检查更新失败';

  @override
  String updateDownloadProgress(String percent) {
    return '下载中: $percent%';
  }

  @override
  String updateCheckingUpdateError(String error) {
    return '检查更新失败: $error';
  }

  @override
  String get updateNoLocalApkFoundMessage => '没有找到已下载的更新包文件。\n\n请先通过\"检查更新\"下载新版本。';

  @override
  String updateInstallPackageFoundMessage(String fileName, String fileSize, String time) {
    return '找到更新包：\n\n文件名：$fileName\n大小：${fileSize}MB\n下载时间：$time\n\n是否立即安装？';
  }

  @override
  String updateMultiplePackagesFoundMessage(int count, String path) {
    return '找到 $count 个更新包文件。\n\n建议使用最新下载的版本，或手动到文件管理器中安装。\n\n文件位置：$path';
  }

  @override
  String updateSearchLocalApkError(String error) {
    return '查找本地更新包时发生错误：$error';
  }

  @override
  String updateCachedPackageFoundMessage(String fileName, String fileSize) {
    return '检测到之前下载的更新包：\n\n文件名：$fileName\n大小：${fileSize}MB\n\n是否立即安装？';
  }

  @override
  String updateReadCachedPackageError(String error) {
    return '读取缓存更新包失败：$error';
  }

  @override
  String get updateOk => '知道了';

  @override
  String get updateCannotOpenLinkTitle => '无法打开链接';

  @override
  String get updateCachedVersionTitle => '发现已下载版本';

  @override
  String get updateCachedVersionMessage => '已找到之前下载的安装包...点击\\\"确定\\\"立即安装，点击\\\"取消\\\"关闭...';

  @override
  String get updateConfirmDownload => '立即下载并安装';

  @override
  String get updateDownloadCompleteTitle => '下载完成';

  @override
  String get updateInstallConfirmMessage => '新版本已下载完成，是否立即安装？';

  @override
  String get updateMirrorSelectTitle => '选择下载加速器';

  @override
  String get updateMirrorSelectHint => '如果下载缓慢，可以选择一个加速镜像。点击「测速」检测各镜像延迟。';

  @override
  String get updateMirrorTestButton => '测速';

  @override
  String updateMirrorTesting(int completed, int total) {
    return '正在测试 $completed/$total...';
  }

  @override
  String get updateMirrorDirectHint => '适合网络通畅的用户';

  @override
  String updateDownloadMirror(String mirror) {
    return '下载源: $mirror';
  }

  @override
  String get updateMirrorSettingTitle => '下载加速器';

  @override
  String get updateNotificationPermissionGuideText => '下载进度通知被关闭，但不影响下载功能。如需查看进度：';

  @override
  String get updateNotificationGuideStep1 => '进入系统设置 > 应用管理';

  @override
  String get updateNotificationGuideStep2 => '找到\\\"蜜蜂记账\\\"应用';

  @override
  String get updateNotificationGuideStep3 => '开启通知权限';

  @override
  String get updateNotificationGuideInfo => '即使不开启通知，下载也会在后台正常进行';

  @override
  String get currencyCNY => '人民币';

  @override
  String get currencyUSD => '美元';

  @override
  String get currencyEUR => '欧元';

  @override
  String get currencyJPY => '日元';

  @override
  String get currencyHKD => '港币';

  @override
  String get currencyTWD => '新台币';

  @override
  String get currencyGBP => '英镑';

  @override
  String get currencyAUD => '澳元';

  @override
  String get currencyCAD => '加元';

  @override
  String get currencyKRW => '韩元';

  @override
  String get currencySGD => '新加坡元';

  @override
  String get currencyMYR => '马来西亚林吉特';

  @override
  String get currencyTHB => '泰铢';

  @override
  String get currencyIDR => '印尼卢比';

  @override
  String get currencyPHP => '菲律宾比索';

  @override
  String get currencyVND => '越南盾';

  @override
  String get currencyINR => '印度卢比';

  @override
  String get currencyRUB => '俄罗斯卢布';

  @override
  String get currencyBYN => '白俄罗斯卢布';

  @override
  String get currencyNZD => '新西兰元';

  @override
  String get currencyCHF => '瑞士法郎';

  @override
  String get currencySEK => '瑞典克朗';

  @override
  String get currencyNOK => '挪威克朗';

  @override
  String get currencyDKK => '丹麦克朗';

  @override
  String get currencyBRL => '巴西雷亚尔';

  @override
  String get currencyMXN => '墨西哥比索';

  @override
  String get currencyTRY => '土耳其里拉';

  @override
  String get currencyZAR => '南非兰特';

  @override
  String get currencyAED => '阿联酋迪拉姆';

  @override
  String get currencySAR => '沙特里亚尔';

  @override
  String get currencyPLN => '波兰兹罗提';

  @override
  String get currencyCZK => '捷克克朗';

  @override
  String get currencyHUF => '匈牙利福林';

  @override
  String get currencyARS => '阿根廷比索';

  @override
  String get currencyCLP => '智利比索';

  @override
  String get currencyCOP => '哥伦比亚比索';

  @override
  String get currencyPEN => '秘鲁索尔';

  @override
  String get currencyEGP => '埃及镑';

  @override
  String get currencyNGN => '尼日利亚奈拉';

  @override
  String get currencyKZT => '哈萨克斯坦坚戈';

  @override
  String get currencyUAH => '乌克兰格里夫纳';

  @override
  String get currencyILS => '以色列新谢克尔';

  @override
  String get currencyPKR => '巴基斯坦卢比';

  @override
  String get currencyBDT => '孟加拉塔卡';

  @override
  String get currencyLKR => '斯里兰卡卢比';

  @override
  String get currencyMMK => '缅甸元';

  @override
  String get webdavConfiguredTitle => 'WebDAV 云服务已配置';

  @override
  String get webdavConfiguredMessage => 'WebDAV 云服务使用配置时提供的凭据，无需额外登录。';

  @override
  String get recurringTransactionTitle => '周期账单';

  @override
  String get recurringTransactionAdd => '添加周期账单';

  @override
  String get recurringTransactionEdit => '编辑周期账单';

  @override
  String get recurringTransactionFrequency => '周期频率';

  @override
  String get recurringTransactionDaily => '每天';

  @override
  String get recurringTransactionWeekly => '每周';

  @override
  String get recurringTransactionMonthly => '每月';

  @override
  String get recurringTransactionYearly => '每年';

  @override
  String get recurringTransactionInterval => '间隔';

  @override
  String get recurringTransactionDayOfMonth => '每月第几天';

  @override
  String get recurringTransactionStartDate => '开始日期';

  @override
  String get recurringTransactionEndDate => '结束日期';

  @override
  String get recurringTransactionNoEndDate => '永久周期';

  @override
  String get recurringTransactionDeleteConfirm => '确定要删除这个周期账单吗？';

  @override
  String get recurringTransactionEmpty => '暂无周期账单';

  @override
  String get recurringTransactionEmptyHint => '点击右上角 + 按钮添加';

  @override
  String recurringTransactionEveryNDays(int n) {
    return '每 $n 天';
  }

  @override
  String recurringTransactionEveryNWeeks(int n) {
    return '每 $n 周';
  }

  @override
  String recurringTransactionEveryNMonths(int n) {
    return '每 $n 个月';
  }

  @override
  String recurringTransactionEveryNYears(int n) {
    return '每 $n 年';
  }

  @override
  String get recurringTransactionUsageTitle => '使用说明';

  @override
  String get recurringTransactionUsageContent => '打开或切回 App、保存规则时会自动检查并补齐到期账单。点击卡片可编辑规则并查看接下来 3 次记账日期。';

  @override
  String get ledgerSelectTitle => '选择账本';

  @override
  String get ledgerSelect => '选择账本';

  @override
  String get syncNotConfiguredMessage => '未配置云端';

  @override
  String get syncNotLoggedInMessage => '未登录';

  @override
  String get syncCloudBackupCorruptedMessage => '云端备份内容无法解析，可能是早期版本编码问题造成的损坏。请点击\\\"上传当前账本到云端\\\"覆盖修复。';

  @override
  String get syncNoCloudBackupMessage => '云端暂无备份';

  @override
  String get syncAccessDeniedMessage => '403 拒绝访问（检查 storage RLS 策略与路径）';

  @override
  String get cloudTestConnection => '测试连接';

  @override
  String get cloudLocalStorageTitle => '本地存储';

  @override
  String get cloudLocalStorageSubtitle => '数据仅保存在本地设备';

  @override
  String get cloudCustomSupabaseTitle => '自定义 Supabase';

  @override
  String get cloudCustomSupabaseSubtitle => '点击配置自建Supabase服务';

  @override
  String get cloudCustomWebdavTitle => '自定义 WebDAV';

  @override
  String get cloudCustomWebdavSubtitle => '点击配置坚果云/Nextcloud等';

  @override
  String get cloudCustomS3Title => 'S3 协议存储';

  @override
  String get cloudCustomS3Subtitle => 'AWS S3 / Cloudflare R2 / MinIO';

  @override
  String get cloudBeeCountCloudTitle => 'BeeCount Cloud';

  @override
  String get cloudBeeCountCloudSubtitle => '自建云服务 · 增量同步 · 多设备协同';

  @override
  String get cloudConfigureBeeCountCloudTitle => '配置 BeeCount Cloud';

  @override
  String get cloudBeeCountCloudUrlLabel => '服务器地址';

  @override
  String get cloudBeeCountCloudUrlHint => 'https://your-server.com';

  @override
  String get cloudBeeCountCloudApiPrefixLabel => 'API 前缀';

  @override
  String get cloudBeeCountCloudApiPrefixHint => '/api/v1';

  @override
  String get cloudBeeCountCloudEmailLabel => '邮箱';

  @override
  String get cloudBeeCountCloudEmailHint => 'your@email.com';

  @override
  String get cloudBeeCountCloudPasswordLabel => '密码';

  @override
  String get cloudBeeCountCloudPasswordHint => '输入密码';

  @override
  String get cloudBeeCountCloudLoginSuccess => '登录成功';

  @override
  String get cloudBeeCountCloudLoginFailed => '登录失败';

  @override
  String get cloudBeeCountCloudSyncSubtitle => '增量同步 · 多设备协同';

  @override
  String get cloudBeeCountCloudConnected => '已连接';

  @override
  String get cloudBeeCountCloudNotConnected => '未连接';

  @override
  String get cloudBeeCountCloudNotConnectedHint => '请先在云服务设置中配置并登录';

  @override
  String get cloudBeeCountCloudAutoSync => '增量同步';

  @override
  String get cloudBeeCountCloudAutoSyncHint => '数据变更自动同步到云端，无需手动操作';

  @override
  String get cloudBeeCountCloudMultiDevice => '多设备协同';

  @override
  String get cloudBeeCountCloudMultiDeviceHint => '多台设备间自动保持数据一致';

  @override
  String get cloudBeeCountCloudAttachment => '附件同步';

  @override
  String get cloudBeeCountCloudAttachmentHint => '账单图片等附件自动云端备份';

  @override
  String get cloudTabOffline => '离线模式';

  @override
  String get cloudTabBackup => '备份同步';

  @override
  String get cloudTabCloudSync => '云端协同';

  @override
  String get cloudIcloudSubtitle => '使用 Apple ID 自动同步';

  @override
  String get cloudIcloudNotAvailableTitle => 'iCloud 不可用';

  @override
  String get cloudIcloudNotAvailableMessage => '请在系统设置中登录 iCloud 账户后再试';

  @override
  String get cloudIcloudHelpTitle => 'iCloud 使用说明';

  @override
  String get cloudIcloudHelpPrerequisites => '前提条件';

  @override
  String get cloudIcloudHelpPrereq1 => '1. 设备已登录 Apple ID';

  @override
  String get cloudIcloudHelpPrereq2 => '2. 已开启 iCloud Drive';

  @override
  String get cloudIcloudHelpPrereq3 => '3. 设备已联网';

  @override
  String get cloudIcloudHelpCheckTitle => '如何检查 iCloud Drive';

  @override
  String get cloudIcloudHelpCheck1 => '1. 打开「设置」';

  @override
  String get cloudIcloudHelpCheck2 => '2. 点击顶部的 Apple ID';

  @override
  String get cloudIcloudHelpCheck3 => '3. 点击「iCloud」';

  @override
  String get cloudIcloudHelpCheck4 => '4. 确保「iCloud 云盘」已开启';

  @override
  String get cloudIcloudHelpFaqTitle => '常见问题';

  @override
  String get cloudIcloudHelpFaq1 => '如果提示不可用，请检查 iCloud Drive 是否开启';

  @override
  String get cloudIcloudHelpFaq2 => '首次使用可能需要等待几秒钟初始化';

  @override
  String get cloudIcloudHelpFaq3 => '数据存储在您的私人 iCloud 空间中';

  @override
  String get cloudIcloudHelpFaq4 => '同一 Apple ID 的设备可自动同步';

  @override
  String get cloudIcloudHelpNote => 'iCloud 同步使用您的 Apple ID，无需额外配置';

  @override
  String get cloudSupabaseHelpTitle => 'Supabase 配置说明';

  @override
  String get cloudSupabaseHelpIntro => '什么是 Supabase';

  @override
  String get cloudSupabaseHelpIntro1 => 'Supabase 是一个开源的后端即服务平台';

  @override
  String get cloudSupabaseHelpIntro2 => '提供免费套餐，足够个人使用';

  @override
  String get cloudSupabaseHelpIntro3 => '数据完全由您掌控';

  @override
  String get cloudSupabaseHelpSteps => '配置步骤';

  @override
  String get cloudSupabaseHelpStep1 => '1. 访问 supabase.com 注册账号';

  @override
  String get cloudSupabaseHelpStep2 => '2. 创建新项目（选择免费套餐）';

  @override
  String get cloudSupabaseHelpStep3 => '3. 进入项目设置 > API';

  @override
  String get cloudSupabaseHelpStep4 => '4. 复制 Project URL 和 anon key';

  @override
  String get cloudSupabaseHelpStep5 => '5. 粘贴到应用的配置中';

  @override
  String get cloudSupabaseHelpFaq => '常见问题';

  @override
  String get cloudSupabaseHelpFaq1 => '免费套餐有 500MB 存储空间';

  @override
  String get cloudSupabaseHelpFaq2 => '数据加密存储，安全可靠';

  @override
  String get cloudSupabaseHelpFaq3 => '支持多设备同步';

  @override
  String get cloudSupabaseHelpNote => '配置完成后需要注册/登录账号才能使用同步功能';

  @override
  String get cloudDetailedTutorial => '详细教程';

  @override
  String get cloudWebdavHelpTitle => 'WebDAV 配置说明';

  @override
  String get cloudWebdavHelpIntro => '什么是 WebDAV';

  @override
  String get cloudWebdavHelpIntro1 => 'WebDAV 是一种网络文件协议';

  @override
  String get cloudWebdavHelpIntro2 => '支持多种云盘和NAS设备';

  @override
  String get cloudWebdavHelpIntro3 => '数据存储在您自己的服务器上';

  @override
  String get cloudWebdavHelpProviders => '支持的服务商';

  @override
  String get cloudWebdavHelpProvider1 => '• 坚果云（推荐国内用户）';

  @override
  String get cloudWebdavHelpProvider2 => '• Nextcloud / ownCloud';

  @override
  String get cloudWebdavHelpProvider3 => '• 群晖 / 威联通 NAS';

  @override
  String get cloudWebdavHelpProvider4 => '• 其他支持 WebDAV 的服务';

  @override
  String get cloudWebdavHelpSteps => '配置步骤（以坚果云为例）';

  @override
  String get cloudWebdavHelpStep1 => '1. 登录坚果云网页版';

  @override
  String get cloudWebdavHelpStep2 => '2. 点击右上角账户名 > 账户信息';

  @override
  String get cloudWebdavHelpStep3 => '3. 选择「安全选项」标签';

  @override
  String get cloudWebdavHelpStep4 => '4. 添加应用密码（用于第三方应用）';

  @override
  String get cloudWebdavHelpStep5 => '5. 复制服务器地址、账号、应用密码';

  @override
  String get cloudWebdavHelpNote => '建议使用应用专用密码，而非账号密码';

  @override
  String get cloudS3HelpTitle => 'S3 存储配置说明';

  @override
  String get cloudS3HelpIntro => '什么是 S3';

  @override
  String get cloudS3HelpIntro1 => 'S3 是一种标准的对象存储协议';

  @override
  String get cloudS3HelpIntro2 => '支持多家云服务商';

  @override
  String get cloudS3HelpIntro3 => '数据存储在您选择的云服务中';

  @override
  String get cloudS3HelpProviders => '支持的服务商';

  @override
  String get cloudS3HelpProvider1 => '• AWS S3（Amazon Web Services）';

  @override
  String get cloudS3HelpProvider2 => '• Cloudflare R2（免费 10GB/月）';

  @override
  String get cloudS3HelpProvider3 => '• Backblaze B2（免费 10GB）';

  @override
  String get cloudS3HelpProvider4 => '• MinIO（自建服务）';

  @override
  String get cloudS3HelpProvider5 => '• 阿里云 OSS';

  @override
  String get cloudS3HelpProvider6 => '• 腾讯云 COS';

  @override
  String get cloudS3HelpProvider7 => '• 七牛云 Kodo';

  @override
  String get cloudS3HelpSteps => '配置步骤（以 Cloudflare R2 为例）';

  @override
  String get cloudS3HelpStep1 => '1. 登录 Cloudflare 控制台';

  @override
  String get cloudS3HelpStep2 => '2. 进入 R2 > 创建存储桶';

  @override
  String get cloudS3HelpStep3 => '3. 进入 R2 > 管理 R2 API 令牌';

  @override
  String get cloudS3HelpStep4 => '4. 创建 API 令牌并复制凭据';

  @override
  String get cloudS3HelpStep5 => '5. 粘贴端点、访问密钥、私密密钥和存储桶名称';

  @override
  String get cloudS3HelpNote => '推荐使用 Cloudflare R2，提供 10GB 免费存储且无流量费';

  @override
  String get cloudStatusNotTested => '未测试';

  @override
  String get cloudStatusNormal => '连接正常';

  @override
  String get cloudStatusFailed => '连接失败';

  @override
  String get cloudCannotOpenLink => '无法打开链接';

  @override
  String get cloudErrorAuthFailed => '认证失败: API Key 无效';

  @override
  String cloudErrorServerStatus(String code) {
    return '服务器返回状态码 $code';
  }

  @override
  String get cloudErrorWebdavNotSupported => '服务器不支持 WebDAV 协议';

  @override
  String get cloudErrorAuthFailedCredentials => '认证失败: 用户名或密码错误';

  @override
  String get cloudErrorAccessDenied => '访问被拒绝: 请检查权限';

  @override
  String cloudErrorPathNotFound(String path) {
    return '服务器路径不存在: $path';
  }

  @override
  String cloudErrorNetwork(String message) {
    return '网络错误: $message';
  }

  @override
  String get cloudTestSuccessTitle => '测试成功';

  @override
  String get cloudTestSuccessMessage => '连接正常,配置有效';

  @override
  String get cloudTestFailedTitle => '测试失败';

  @override
  String get cloudTestFailedMessage => '连接失败';

  @override
  String get cloudTestErrorTitle => '测试错误';

  @override
  String get cloudSwitchConfirmTitle => '切换云服务';

  @override
  String get cloudSwitchConfirmMessage => '切换云服务将登出当前账号,确认切换?';

  @override
  String get cloudSwitchFailedTitle => '切换失败';

  @override
  String get cloudSwitchFailedConfigMissing => '请先配置该云服务';

  @override
  String get cloudConfigInvalidTitle => '配置无效';

  @override
  String get cloudConfigInvalidMessage => '请填写完整信息';

  @override
  String get cloudSaveFailed => '保存失败';

  @override
  String cloudSwitchedTo(String type) {
    return '已切换到$type';
  }

  @override
  String get cloudConfigureSupabaseTitle => '配置 Supabase';

  @override
  String get cloudConfigureWebdavTitle => '配置 WebDAV';

  @override
  String get cloudConfigureS3Title => '配置 S3';

  @override
  String get cloudSupabaseAnonKeyHintLong => '粘贴完整的 anon key';

  @override
  String get cloudWebdavRemotePathHelp => '数据存储的远程目录路径';

  @override
  String get cloudWebdavRemotePathLabel => '远程路径';

  @override
  String get cloudWebdavRemotePathHelperText => '数据存储的远程目录路径';

  @override
  String get accountsTitle => '资产管理';

  @override
  String get accountsEmptyMessage => '还没有账户，点击右上角添加';

  @override
  String get accountAddTooltip => '添加账户';

  @override
  String get accountAddButton => '添加账户';

  @override
  String get accountBalance => '余额';

  @override
  String get accountUpdateBalance => '修改余额';

  @override
  String get accountBalanceAdjustmentTitle => '确认余额变更';

  @override
  String get accountBalanceAdjustmentChooseAction => '请选择这次余额变更的保存方式';

  @override
  String get accountBalanceAdjustmentOnly => '仅修改余额';

  @override
  String get accountBalanceAdjustmentOnlyMessage => '不创建交易；历史余额趋势会按新的余额基线重新计算。';

  @override
  String get accountBalanceAdjustmentCreate => '生成平账交易';

  @override
  String get accountBalanceAdjustmentCreateMessage => '同时新增一笔普通收入或支出，归入“平账”分类，并计入收支和预算统计。';

  @override
  String get accountBalanceAdjustmentConfirmOnly => '确认仅修改余额';

  @override
  String get accountBalanceAdjustmentConfirmCreate => '确认并生成平账交易';

  @override
  String get accountBalanceCurrent => '当前余额';

  @override
  String get accountBalanceAfterAdjustment => '调整后余额';

  @override
  String get accountBalanceDifference => '本次差额';

  @override
  String get accountBalanceUnchanged => '余额未发生变化';

  @override
  String get accountEditTitle => '编辑账户';

  @override
  String get accountNewTitle => '新建账户';

  @override
  String get accountNameLabel => '账户名称';

  @override
  String get accountNameHint => '例如：工商银行、支付宝等';

  @override
  String get accountNameRequired => '请输入账户名称';

  @override
  String get accountNameDuplicate => '账户名称已存在，请使用其他名称';

  @override
  String get accountTypeLabel => '账户类型';

  @override
  String get accountTypeCash => '现金';

  @override
  String get accountTypeBankCard => '银行卡';

  @override
  String get accountTypeCreditCard => '信用卡';

  @override
  String get accountTypeAlipay => '支付宝';

  @override
  String get accountTypeWechat => '微信';

  @override
  String get accountTypeOther => '其他';

  @override
  String get accountInitialBalance => '初始资金';

  @override
  String get accountInitialBalanceHint => '请输入初始资金（可选）';

  @override
  String get accountDeleteWarningTitle => '确认删除';

  @override
  String accountDeleteWarningMessage(int count) {
    return '该账户有 $count 笔关联交易，删除后交易记录中的账户信息将被清空。确认删除吗？';
  }

  @override
  String get accountDeleteConfirm => '确认删除该账户吗？';

  @override
  String get accountSelectTitle => '选择账户';

  @override
  String get accountNone => '不选择账户';

  @override
  String get accountsEnableFeature => '启用账户功能';

  @override
  String get accountHide => '隐藏账户';

  @override
  String get accountUnhide => '恢复账户';

  @override
  String get accountRestore => '恢复';

  @override
  String get accountHiddenTag => '已隐藏';

  @override
  String get accountHiddenSection => '已隐藏';

  @override
  String accountHiddenSectionSummary(int count, String total) {
    return '已隐藏 $count · 合计 $total';
  }

  @override
  String get accountHideConfirmTitle => '隐藏此账户？';

  @override
  String get accountHideConfirmBody => '隐藏后无法再记账到它，新增记账时也不再显示；历史交易与余额保留，可随时恢复。';

  @override
  String accountHideRecurringWarn(int count) {
    return '有 $count 个周期账单在用此账户，隐藏后这些账单将跳过生成，建议先改到其他账户。';
  }

  @override
  String get accountHideClearedDefault => '已取消其默认账户设置';

  @override
  String get accountHiddenToast => '已隐藏';

  @override
  String get accountRestoredToast => '已恢复';

  @override
  String get privacyOpenSourceUrlError => '无法打开链接';

  @override
  String get updateCorruptedFileTitle => '安装包已损坏';

  @override
  String get updateCorruptedFileMessage => '检测到之前下载的安装包不完整或已损坏，是否删除并重新下载？';

  @override
  String get welcomeTitle => '欢迎使用 BeeCount';

  @override
  String get welcomeDescription => '一个真正尊重您隐私的记账应用';

  @override
  String get welcomeCurrencyDescription => '选择您常用的货币，之后可以随时在设置中更改';

  @override
  String get welcomeCreateDefaultLedger => '创建默认账本';

  @override
  String get welcomePrivacyTitle => '开源透明 · 社群驱动';

  @override
  String get welcomePrivacyFeature1 => '100% 开源代码，接受社区监督';

  @override
  String get welcomePrivacyFeature2 => '无隐私顾虑，数据完全本地存储';

  @override
  String get welcomeOpenSourceFeature1 => '活跃的开发者社群，持续改进';

  @override
  String get welcomeViewGitHub => '访问 GitHub 仓库';

  @override
  String get welcomeCloudSyncTitle => '可选的云同步';

  @override
  String get welcomeCloudSyncDescription => 'BeeCount 支持多种同步方式，数据完全由你掌控';

  @override
  String get welcomeCloudSyncFeature1 => '完全离线使用，无需云服务';

  @override
  String get welcomeCloudSyncFeature2 => 'BeeCount Cloud 自建云（多设备实时协同 + Web 端）';

  @override
  String get welcomeCloudSyncFeature3 => 'iCloud / WebDAV / Supabase / S3 任选';

  @override
  String get widgetManagement => '桌面小组件';

  @override
  String get widgetManagementDesc => '在主屏幕快速查看收支情况';

  @override
  String get widgetPreview => '小组件预览';

  @override
  String get widgetPreviewDesc => '小组件会自动显示当前账本的实际数据，主题色跟随应用设置';

  @override
  String get widgetGalleryTitle => '组件库';

  @override
  String get widgetGalleryDesc => '以下为示例效果，实际将显示当前账本的真实数据，主题色跟随 App 设置';

  @override
  String get widgetGalleryGlanceTitle => '收支速览';

  @override
  String get widgetGalleryGlanceDesc => '今日和本月收支一目了然';

  @override
  String get widgetGalleryNetWorthDesc => '总资产、总负债与净值趋势';

  @override
  String get widgetGalleryQuickAddTitle => '快速记账';

  @override
  String get widgetGalleryQuickAddDesc => '查看常用分类，轻点卡片记一笔支出。';

  @override
  String get widgetGalleryBudgetDesc => '预算进度实时掌握';

  @override
  String get widgetGalleryRecentDesc => '快速查看最近几笔账单';

  @override
  String get widgetGalleryDashboardTitle => '综合仪表盘';

  @override
  String get widgetDashboardTitle => '本月概览';

  @override
  String get widgetGalleryDashboardDesc => '收支、趋势与最近交易一屏看尽';

  @override
  String get widgetGalleryConsumptionRhythmDesc => '近 30 天消费节奏一眼看清';

  @override
  String get widgetGalleryBeeTrailDesc => '用蜂巢格养成每日记账习惯';

  @override
  String get widgetSizeSmall => '小号';

  @override
  String get widgetSizeMedium => '中号';

  @override
  String get widgetSizeLarge => '大号';

  @override
  String get howToAddWidget => '如何添加小组件';

  @override
  String get iosWidgetStep1 => '长按主屏幕空白区域，进入编辑模式';

  @override
  String get iosWidgetStep2 => '点击左上角的\"+\"按钮';

  @override
  String get iosWidgetStep3 => '搜索并选择\"蜜蜂记账\"';

  @override
  String get iosWidgetStep4 => '选择所需尺寸，将小组件添加到主屏幕';

  @override
  String get androidWidgetStep1 => '长按主屏幕空白区域';

  @override
  String get androidWidgetStep2 => '选择\"小组件\"或\"Widgets\"';

  @override
  String get androidWidgetStep3 => '找到并长按\"蜜蜂记账\"小组件';

  @override
  String get androidWidgetStep4 => '拖动到主屏幕合适位置';

  @override
  String get aboutWidget => '关于小组件';

  @override
  String get widgetDescription => '小组件显示最近一次更新的账本数据。语言和外观设为跟随系统时，可以在桌面直接切换。';

  @override
  String get widgetQuickEntryTitle => '快捷记账';

  @override
  String get widgetQuickEntryDesc => '轻点中号「收支速览」左侧记支出，右侧记收入。「快速记账」整张卡都可以点按。转账可通过快捷指令打开 beecount://new?type=transfer。';

  @override
  String get appName => '蜜蜂记账';

  @override
  String get monthSuffix => '月';

  @override
  String get todayExpense => '今日支出';

  @override
  String get todayIncome => '今日收入';

  @override
  String get monthExpense => '本月支出';

  @override
  String get monthIncome => '本月收入';

  @override
  String get autoScreenshotBilling => '截图自动记账';

  @override
  String get autoScreenshotBillingDesc => '截图后自动识别支付信息';

  @override
  String get autoScreenshotBillingTitle => '截图自动记账';

  @override
  String get featureDescription => '功能说明';

  @override
  String get featureDescriptionContent => '截图支付页面后，系统会自动识别金额和商家信息，并创建支出记录。\n\n⚡ 识别速度约 2-3 秒（部分设备可能更长）\n🤖 智能匹配分类\n📝 自动填写备注\n\n⚠️ 注意：\n• 不同设备截图入库速度不同，识别延迟可能 5-10 秒\n• 部分设备可能无法正常工作，取决于系统实现\n• 识别成功后会自动跳过已处理的截图\n• 受Android分区存储限制（Android 10+），应用无法删除系统截图，需手动清理相册';

  @override
  String get autoBilling => '自动记账';

  @override
  String get enabled => '已启用';

  @override
  String get disabled => '已禁用';

  @override
  String get photosPermissionRequired => '需要照片权限才能监听截图';

  @override
  String get enableSuccess => '自动记账已启用';

  @override
  String get disableSuccess => '自动记账已禁用';

  @override
  String get autoBillingBatteryTitle => '保持后台运行';

  @override
  String get autoBillingBatteryGuideTitle => '电池优化设置';

  @override
  String get autoBillingBatteryDesc => '自动记账需要应用在后台保持运行。部分手机会在锁屏后自动清理后台应用，导致自动记账功能失效。建议关闭电池优化以确保功能正常工作。';

  @override
  String get autoBillingCheckBattery => '检查电池优化状态';

  @override
  String get autoBillingBatteryWarning => '⚠️ 未关闭电池优化，应用可能会被系统自动清理，导致自动记账失效。建议点击上方\"去设置\"按钮关闭电池优化。';

  @override
  String get enableFailed => '启用失败';

  @override
  String get disableFailed => '禁用失败';

  @override
  String get iosAutoFeatureDesc => '通过iOS\"快捷指令\"应用，实现截图后自动识别支付信息并记账。设置后，每次截图都会自动触发识别。';

  @override
  String get iosAutoShortcutConfigTitle => '配置步骤：';

  @override
  String get iosAutoShortcutStep1 => '打开\"快捷指令\"应用，点击右上角\"+\"创建新快捷指令';

  @override
  String get iosAutoShortcutStep2 => '添加\"截屏\"操作';

  @override
  String get iosAutoShortcutStep3 => '搜索并添加\"蜜蜂记账 - 截图自动记账\"操作';

  @override
  String get iosAutoShortcutStep4 => '将\"蜜蜂记账\"的截图参数设置为上一步的\"截屏\"';

  @override
  String get iosAutoShortcutStep5 => '（可选）在系统设置 > 辅助功能 > 触控 > 轻点背面中，绑定此快捷指令';

  @override
  String get iosAutoShortcutStep6 => '完成！支付时双击手机背部即可快速记账';

  @override
  String get iosAutoShortcutRecommendedTip => '✅ 推荐：在\"轻点背面\"中绑定快捷指令后，支付时双击手机背部即可自动截图并识别记账，无需手动截图。';

  @override
  String get iosAutoBackTapTitle => '💡 双击背部快速触发（推荐）';

  @override
  String get iosAutoBackTapDesc => '设置 > 辅助功能 > 触控 > 轻点背面\n• 选择\"轻点两下\"或\"轻点三下\"\n• 选择刚创建的快捷指令\n• 完成后，支付时双击手机背面即可自动记账，无需截图';

  @override
  String get iosAutoTutorialTitle => '视频教程';

  @override
  String get iosAutoTutorialDesc => '查看详细配置视频教程';

  @override
  String get iosAutoImportTitle => '一键获取快捷指令';

  @override
  String get iosAutoImportDesc => '点击下方按钮，自动导入已配置好的「截屏 → 自动记账」快捷指令，无需手动添加“截屏”操作和连接参数。导入后建议在「轻点背面」中绑定它。';

  @override
  String get iosAutoImportButton => '获取快捷指令';

  @override
  String get iosAutoImportFailed => '无法打开快捷指令链接，请检查网络后重试';

  @override
  String get iosAutoManualConfigTitle => '手动配置（高级）';

  @override
  String get iosAutoManualConfigDesc => '若一键导入不可用，可按以下步骤手动创建快捷指令。';

  @override
  String get aiSettingsTitle => 'AI小助手';

  @override
  String get aiSettingsSubtitle => '配置 AI 服务商和能力绑定';

  @override
  String get aiEnableTitle => '启用AI小助手';

  @override
  String get aiEnableSubtitle => '使用 AI 视觉识别账单截图,提取金额、商家、时间等信息,并支持自然语言对话';

  @override
  String get aiEnableToastOn => 'AI小助手已启用';

  @override
  String get aiEnableToastOff => 'AI小助手已关闭';

  @override
  String get aiStrategyTitle => '执行策略';

  @override
  String get aiStrategyLocalFirst => '本地优先（推荐）';

  @override
  String get aiStrategyCloudFirst => '云端优先';

  @override
  String get aiStrategyCloudFirstDesc => '优先使用云端API，失败后降级到本地';

  @override
  String get aiStrategyLocalOnly => '仅本地';

  @override
  String get aiStrategyCloudOnly => '仅云端';

  @override
  String get aiStrategyCloudOnlyDesc => '只使用云端API，不下载模型';

  @override
  String get aiStrategyUnavailable => '本地模型训练中，敬请期待';

  @override
  String aiStrategySwitched(String strategy) {
    return '已切换: $strategy';
  }

  @override
  String get aiCloudApiKeyHint => '输入智谱AI的API Key';

  @override
  String get aiCloudApiKeyHintCustom => '输入API Key';

  @override
  String get aiCloudApiKeyHelper => '请从对应服务商获取 API Key，资费与额度由各平台决定';

  @override
  String get aiCloudApiGetKey => '获取API Key';

  @override
  String get aiCloudApiTutorial => '详细教程';

  @override
  String get aiCloudApiTestKey => '测试连接';

  @override
  String get aiChatConfigWarning => '未配置 AI 服务商，请先在设置中添加并绑定';

  @override
  String get aiChatGoToSettings => '去设置';

  @override
  String get aiOcrRecognizing => '正在识别账单...';

  @override
  String get aiOcrNoAmount => '未识别到有效金额，请手动记账';

  @override
  String get aiNotConfiguredHint => '未配置 AI 服务，请前往「我的 → AI 设置」配置';

  @override
  String get aiOcrCheckLog => '识别失败，请查看日志了解详情';

  @override
  String get aiOcrNoBill => '未识别到账单信息，请确认图片是账单后重试';

  @override
  String get aiNotConfiguredNotificationTitle => '❌ 无法识别截图';

  @override
  String get aiNotConfiguredNotificationBody => '未配置 AI 服务，点击前往设置';

  @override
  String get autoBillingNotifyDetectedTitle => '✅ 检测到截图';

  @override
  String get autoBillingNotifyWaitingFileBody => '正在等待文件写入...';

  @override
  String get autoBillingNotifyRecognizingScreenshotTitle => '正在识别截图...';

  @override
  String get autoBillingNotifyVisionAnalyzingBody => '正在调用 AI 视觉分析支付信息，请稍候';

  @override
  String get autoBillingNotifyRecognizingTextTitle => '⏳ 正在识别';

  @override
  String get autoBillingNotifyTextAnalyzingBody => '正在调用 AI 解析支付信息...';

  @override
  String get autoBillingNotifyRecognizeFailedTitle => '❌ 识别失败';

  @override
  String get autoBillingNotifyRecognizeFailedBody => '无法从截图提取账单信息，请检查 AI 配置或图片';

  @override
  String get autoBillingNotifyNoBillTitle => '未识别到账单';

  @override
  String get autoBillingNotifyNoBillBody => '这张截图未识别到账单信息，可能不是账单';

  @override
  String get autoBillingNotifyFileUnavailableTitle => '识别失败';

  @override
  String get autoBillingNotifyFileUnavailableBody => '截图文件不可用';

  @override
  String get autoBillingNotifyNoLedgerTitle => '❌ 自动记账失败';

  @override
  String get autoBillingNotifyNoLedgerBody => '无可用账本，请先创建账本';

  @override
  String get autoBillingNotifyNoAmountBody => '未能识别出金额信息';

  @override
  String get autoBillingNotifyCreateFailedTitle => '❌ 创建失败';

  @override
  String get autoBillingNotifyCreateFailedBody => '无法创建交易记录';

  @override
  String get autoBillingNotifyProcessFailedTitle => '❌ 处理失败';

  @override
  String autoBillingNotifyProcessFailedBody(String error) {
    return '错误：$error';
  }

  @override
  String autoBillingNotifySuccessSingleTitle(String amount) {
    return '✅ 自动记账成功 ¥$amount';
  }

  @override
  String autoBillingNotifySuccessMultiTitle(int count) {
    return '✅ 自动记账成功 $count 笔';
  }

  @override
  String autoBillingNotifySuccessMultiBody(String amount) {
    return '合计 ¥$amount';
  }

  @override
  String autoBillingNotifySuccessSingleBodyNote(String note) {
    return '备注：$note';
  }

  @override
  String get autoBillingNotifySuccessSingleBodyDefault => '已自动创建记录';

  @override
  String get aiOcrNoLedger => '未找到账本';

  @override
  String aiBillingRateMissingHint(String currency) {
    return '⚠️ 未取到 $currency 汇率，已按 1:1 暂记，可在统计页「补折算」修正';
  }

  @override
  String get aiPromptVarCurrencies => '账本主币种 + 已在用的外币账户';

  @override
  String get aiPromptVarBillGuard => '账单过滤段（仅截图 / 自动记账时注入）';

  @override
  String aiPromptMissingVarsHint(String vars) {
    return '你的自定义模板缺少这些变量，对应能力会失效：$vars';
  }

  @override
  String aiPromptInsertVarSection(String name) {
    return '插入 $name 段落';
  }

  @override
  String aiPromptVarSectionInserted(String name) {
    return '已追加 $name 段落，确认后保存';
  }

  @override
  String aiOcrSuccess(String type, String amount) {
    return '✅ $type账单创建成功 ¥$amount';
  }

  @override
  String aiOcrFailed(String error) {
    return '识别失败: $error';
  }

  @override
  String get aiOcrCreateFailed => '创建账单失败';

  @override
  String get aiTypeIncome => '收入';

  @override
  String get aiTypeExpense => '支出';

  @override
  String get cloudSyncPageTitle => '云同步';

  @override
  String get cloudSyncPageSubtitle => '手动上传和下载账本数据';

  @override
  String get cloudTutorialTitle => '使用教程';

  @override
  String get cloudTutorialIntro => 'BeeCount Cloud 是可以自建的云同步服务端,支持多设备实时协同。流程很简单:';

  @override
  String get cloudTutorialStep1Title => '第一步:部署或选择服务器';

  @override
  String get cloudTutorialStep1Desc => '自己部署:Docker 一行命令拉起(见 GitHub README 的 Docker 指南)。或直接使用朋友/团队已有的 BeeCount Cloud 服务器。';

  @override
  String get cloudTutorialStep2Title => '第二步:获取账号';

  @override
  String get cloudTutorialStep2Desc => 'BeeCount Cloud 不支持自助注册(避免公网服务被滥用)。自己部署的同学:首次启动 Docker 日志里会打印随机管理员账号密码,直接用。加入他人服务器的同学:让管理员在 Web 后台 →「用户」里帮你添加账号。';

  @override
  String get cloudTutorialStep3Title => '第三步:登录并开启同步';

  @override
  String get cloudTutorialStep3Desc => 'App 里选「BeeCount Cloud」,填服务器地址 + 管理员给你的账号,登录。首次会全量上传你本地所有账本数据,之后每次编辑实时推送。';

  @override
  String get cloudTutorialStep4Title => '第四步:其他设备登录';

  @override
  String get cloudTutorialStep4Desc => '手机、平板、Web 三端用同一账号登录,数据即刻互通。修改几秒内互相感知。';

  @override
  String get cloudTutorialTipTitle => '小贴士';

  @override
  String get cloudTutorialTipDesc => 'Web 端地址 = 服务器地址,浏览器直接访问即可。登录后可以管理账本、成员、查看日志。';

  @override
  String get cloudTutorialFeaturesTitle => '特色功能';

  @override
  String get cloudTutorialFeature1 => '📱 多设备实时协同:手机 A + 手机 B + Web 三端同账号,数据秒级同步';

  @override
  String get cloudTutorialFeature2 => '🌐 自带 Web 管理端:一个 Docker 镜像包含 server + web,浏览器即可使用';

  @override
  String get cloudTutorialFeature3 => '👥 多用户独立:一个服务器可以多人注册,各自数据完全隔离';

  @override
  String get cloudTutorialFeature4 => '🤝 共享账本:邀请家人 / 团队一起记同一本,实时秒级同步';

  @override
  String get cloudTutorialGotIt => '我知道了';

  @override
  String get cloudSyncHint => '下载时可自动对比差异并逐条预览。非实时同步，请避免多设备同时编辑同一账本。同步范围为账本数据（含关联的账户、分类、标签），不含附件。';

  @override
  String get cloudSyncNow => '立即同步';

  @override
  String get cloudSyncNowHint => '推送本地变更并拉取远端更新';

  @override
  String get cloudSyncInProgress => '正在同步...';

  @override
  String cloudSyncComplete(int pushed, int pulled) {
    return '同步完成：推送 $pushed 条，拉取 $pulled 条';
  }

  @override
  String get cloudAutoSyncHint => '数据变更后自动同步到云端';

  @override
  String get dataManagement => '数据管理';

  @override
  String get dataManagementDesc => '导入导出、分类账户管理';

  @override
  String get dataManagementPageTitle => '数据管理';

  @override
  String get dataManagementPageSubtitle => '管理账单数据和分类';

  @override
  String get dataManagementAttachmentHint => '还原数据时，请先导入附件包，再导入账本数据（CSV或云同步），以确保附件正确关联。';

  @override
  String get smartBilling => '智能记账';

  @override
  String get smartBillingDesc => 'AI 助手、智能识别、自动记账';

  @override
  String get smartBillingPageTitle => '智能记账';

  @override
  String get smartBillingPageSubtitle => 'AI和自动化记账功能';

  @override
  String get smartBillingGuideHint => '长按首页底部中间的 + 按钮，即可快速使用这些功能';

  @override
  String get smartBillingImageBilling => '图片记账';

  @override
  String get smartBillingImageBillingDesc => '从相册选择支付截图进行识别';

  @override
  String get smartBillingImageBillingGuide => '在首页长按底部中间的 + 按钮,选择「相册」即可使用图片记账功能。需先在「我的 → AI 设置」配置 AI 服务,AI 视觉模型会自动识别金额、商家、时间等账单信息。';

  @override
  String get smartBillingVisionAIRequired => '图片识别必须配置 AI 视觉服务，请先在「我的 → AI 设置」中配置';

  @override
  String get smartBillingCameraBilling => '拍照记账';

  @override
  String get smartBillingCameraBillingDesc => '拍摄支付截图进行识别';

  @override
  String get smartBillingCameraBillingGuide => '在首页长按底部中间的 + 按钮,选择「拍照」即可使用拍照记账功能。需先在「我的 → AI 设置」配置 AI 服务,AI 视觉模型会自动识别金额、商家、时间等账单信息。';

  @override
  String get smartBillingVoiceBilling => '语音记账';

  @override
  String get smartBillingVoiceBillingDesc => '通过语音输入快速记账';

  @override
  String get smartBillingVoiceBillingGuide => '在首页长按底部中间的 + 按钮，选择「语音」即可使用语音记账功能。语音记账需要通过AI将语音转为文字并提取账单信息。';

  @override
  String get smartBillingAIRequired => '语音记账必须配置 AI 语音识别服务，请先在「我的 → AI 设置」中配置';

  @override
  String get smartBillingAutoTags => '添加记账方式标签';

  @override
  String get smartBillingAutoTagsDesc => '添加「AI记账」「图片记账」等标签。关闭后仍保留 AI 识别出的标签。';

  @override
  String get smartBillingAutoAttachment => '自动添加附件';

  @override
  String get smartBillingAutoAttachmentDesc => '图片/拍照记账时自动将原图添加为附件';

  @override
  String get autoScreenshotBillingIosTitle => '自动记账';

  @override
  String get autoScreenshotBillingIosDesc => '通过快捷指令自动识别支付信息记账';

  @override
  String get shareBilling => '分享记账';

  @override
  String get shareBillingDesc => '从支付宝/微信分享支付截图即可记账';

  @override
  String get shareBillingGuide => '在支付宝、微信、相册等应用中看到支付截图时，点击「分享」并选择「蜜蜂记账」，即可自动识别金额、商家、时间等信息并记账，无需先保存截图。';

  @override
  String get shareBillingActionHint => '分享后会在后台自动识别记账，无需手动打开蜜蜂记账';

  @override
  String get automation => '自动化';

  @override
  String get automationDesc => '周期记账、记账提醒';

  @override
  String get automationPageTitle => '自动化功能';

  @override
  String get automationPageSubtitle => '周期记账和提醒设置';

  @override
  String get appearanceSettings => '个性化设置';

  @override
  String get appearanceSettingsDesc => '主题、字号、语言、应用锁等';

  @override
  String get appearanceSettingsPageTitle => '个性化设置';

  @override
  String get appearanceSettingsPageSubtitle => '外观、显示、安全等应用偏好';

  @override
  String get about => '关于';

  @override
  String get aboutDesc => '版本信息、帮助与反馈';

  @override
  String get mineRateApp => '给应用评分';

  @override
  String get mineRateAppSubtitle => '在App Store上为我们打分';

  @override
  String get aboutPageTitle => '关于';

  @override
  String get aboutPageSubtitle => '应用信息和帮助';

  @override
  String get aboutPageLoadingVersion => '加载版本号中...';

  @override
  String get aboutWebsite => '官方网站';

  @override
  String get aboutGitHubRepo => 'GitHub 仓库';

  @override
  String get aboutXiaohongshu => '小红书';

  @override
  String get aboutDouyin => '抖音';

  @override
  String get aboutTelegram => 'Telegram 群';

  @override
  String get aboutSupportDevelopment => '支持开发';

  @override
  String get aboutSupportDevelopmentSubtitle => '请开发者喝杯咖啡';

  @override
  String get aboutDeveloperStoryTitle => '开发者的话';

  @override
  String get aboutDeveloperStory => '从 2015 年实习起，我坚持记账至今已超过十年。因为担心记账软件的广告、付费、隐私泄露和停运跑路，我决定自己做一个——最初只是给自己和家人用的小工具。\n\n2025 年 9 月，蜜蜂记账发布了第一个版本。说实话，那时候心里没什么底，不知道会不会有人用。但慢慢地，开始收到用户的反馈——有人说终于找到了一款干净的记账软件，有人提了很好的建议，也有人默默给了五星好评。每一条反馈都让我觉得，这件事值得继续做下去。\n\n蜜蜂记账没有广告、没有会员、完全免费开源。你的每一笔数据都只存在你自己的手机里，不会被上传到任何第三方服务器。但上架和维护一款 App 并非零成本——开发者账号、服务器等开支目前靠社区捐赠勉强支撑，每一次适配新系统、修复 Bug、开发新功能，也都是工作之余一点点完成的。\n\n如果你觉得蜜蜂记账对你有帮助，一个好评、一次分享或一笔捐赠，都能让这个小项目走得更远。谢谢你的信任。';

  @override
  String get aboutRelatedProducts => '更多产品';

  @override
  String get aboutBeeAssets => '蜜蜂家当 BeeAssets';

  @override
  String get aboutBeeAssetsSubtitle => '可视化你的全部资产配置';

  @override
  String get aboutBeeAssetsIntro => '蜜蜂记账侧重日常流水,蜜蜂家当是它的开源姐妹产品,专注资产配置可视化:跨账户净资产趋势、房产 / 投资 / 加密资产分类、收益率与持仓时长、配置占比一目了然。完全开源免费,数据本地加密,不上传任何个人信息。';

  @override
  String get aboutBeeDNS => '蜜蜂域名 BeeDNS';

  @override
  String get aboutBeeDNSSubtitle => '简洁高效的 DNS 管理工具';

  @override
  String get aboutBeeDNSIntro => '如果你的域名分散在 Cloudflare 和阿里云,蜜蜂域名把它们聚合在一处管理:批量改记录、A/AAAA 切换、解析迁移、子域名批量管理 — 不用在两家控制台来回切。';

  @override
  String get aboutSunkept => '曦纪 Sunkept';

  @override
  String get aboutSunkeptSubtitle => '倒数日与纪念日';

  @override
  String get aboutSunkeptIntro => '用桌面小组件看倒数和纪念日。iPhone 支持灵动岛和锁屏实时活动。';

  @override
  String get aboutSunkeptAndroidBetaGuide => '1. 点「发送邮件」，附上 Google Play 登录邮箱。\n2. 获批后用同一账号在测试页点「成为测试人员」。\n3. 前往 Google Play 安装曦纪。';

  @override
  String get aboutSunkeptJoinAndroidBeta => '打开 Google Play 测试页';

  @override
  String get productPromoAndroidTitle => '申请加入内测';

  @override
  String get productPromoAndroidMessage => '这款 App 还在 Google Play 内测阶段,需要邀请才能下载。\n\n申请方式:发邮件给我们,告诉我们你的 Google 账号邮箱(必填),以及简单说明使用场景(可选)。我们会在 1-3 天内回复并加你到内测白名单。';

  @override
  String get productPromoOpenStore => '前往应用商店';

  @override
  String get productPromoTestFlight => 'TestFlight 内测';

  @override
  String get productPromoLearnMore => 'Pro';

  @override
  String get productPromoEmailLabel => '申请邮箱(点击复制)';

  @override
  String get productPromoCopiedToast => '邮箱已复制到剪贴板';

  @override
  String get productPromoMailUnavailable => '未检测到邮件应用,邮箱已复制到剪贴板,请打开任意邮件应用粘贴发送';

  @override
  String get productPromoEmailButton => '发送邮件';

  @override
  String get productPromoWebsiteButton => '前往官网';

  @override
  String productPromoEmailSubject(String productName) {
    return '申请内测 - $productName';
  }

  @override
  String productPromoEmailBody(String productName) {
    return '你好,\n\n我希望加入「$productName」的 Google Play 内测,我的 Google 账号邮箱是:\n\n(请填写你的 Gmail / Google 账号邮箱)\n\n谢谢!';
  }

  @override
  String get logCenterTitle => '日志中心';

  @override
  String get logCenterSubtitle => '查看应用运行日志';

  @override
  String get logCenterSearchHint => '搜索日志内容或标签...';

  @override
  String get logCenterFilterLevel => '日志级别';

  @override
  String get logCenterFilterPlatform => '平台';

  @override
  String get logCenterTotal => '全部';

  @override
  String get logCenterFiltered => '已过滤';

  @override
  String get logCenterEmpty => '暂无日志';

  @override
  String get logCenterExport => '导出';

  @override
  String get logCenterClear => '清空';

  @override
  String get logCenterExportFailed => '导出失败';

  @override
  String get logCenterClearConfirmTitle => '清空日志';

  @override
  String get logCenterClearConfirmMessage => '确定要清空所有日志吗？此操作不可恢复。';

  @override
  String get logCenterCleared => '日志已清空';

  @override
  String get logCenterCopied => '已复制到剪贴板';

  @override
  String get logCenterErrors => '错误';

  @override
  String get logCenterNoErrors => '暂无错误日志';

  @override
  String logCenterOtherLogs(int count) {
    return '还有 $count 条其他级别的日志';
  }

  @override
  String get logCenterNoMatches => '没有符合筛选条件的日志';

  @override
  String get logCenterViewAll => '查看全部日志';

  @override
  String logCenterSearchAll(int count) {
    return '在全部日志中搜索（$count）';
  }

  @override
  String get logCenterResetFilters => '清除筛选，查看全部';

  @override
  String get logShareTitle => '分享日志';

  @override
  String logShareScope(int count) {
    return '将分享全部 $count 条日志原文。';
  }

  @override
  String get logShareOriginalHint => '原文可能包含邮箱、账单内容或服务地址。';

  @override
  String get logSharePreview => '文件预览';

  @override
  String get logShareFullscreen => '全屏';

  @override
  String get logShareSend => '分享 TXT 文件';

  @override
  String get logSharePreparing => '正在准备文件…';

  @override
  String get logShareLoadFailed => '未能生成日志文件。';

  @override
  String get logShareFailed => '系统分享未打开。可以重试或保存这份文件。';

  @override
  String get logShareSaveFile => '保存文件';

  @override
  String get logShareSaveFailed => '保存失败，可以重试。';

  @override
  String get logShareSubject => 'BeeCount 运行日志';

  @override
  String get configImportExportTitle => '配置导入导出';

  @override
  String get configImportExportSubtitle => '备份和恢复应用配置';

  @override
  String get configImportExportInfoTitle => '功能说明';

  @override
  String get configImportExportInfoMessage => '此功能用于导出和导入应用配置，包括云服务配置、AI配置等。配置文件采用YAML格式，方便查看和编辑。\n\n⚠️ 配置文件包含敏感信息（如API密钥、密码等），请妥善保管。';

  @override
  String get configExportTitle => '导出配置';

  @override
  String get configExportSubtitle => '将当前配置导出为YAML文件';

  @override
  String get configExportShareSubject => 'BeeCount 配置文件';

  @override
  String get configExportSuccess => '配置导出成功';

  @override
  String get configExportFailed => '配置导出失败';

  @override
  String get configImportTitle => '导入配置';

  @override
  String get configImportSubtitle => '从YAML文件恢复配置';

  @override
  String get configImportNoFilePath => '未选择文件';

  @override
  String get configImportConfirmTitle => '确认导入';

  @override
  String get configImportSuccess => '配置导入成功';

  @override
  String get configImportFailed => '配置导入失败';

  @override
  String get configImportRestartTitle => '需要重启';

  @override
  String get configImportRestartMessage => '配置已导入，部分配置需要重启应用后生效。';

  @override
  String get configImportExportIncludesTitle => '包含的配置项';

  @override
  String configExportSavedTo(String path) {
    return '已保存至: $path';
  }

  @override
  String get configExportViewContent => '查看内容';

  @override
  String get configExportCopyContent => '复制内容';

  @override
  String get configExportContentCopied => '已复制到剪贴板';

  @override
  String get configExportReadFileFailed => '读取文件失败';

  @override
  String get configIncludeLedgers => '账本';

  @override
  String get configIncludeSupabase => 'Supabase 云服务配置';

  @override
  String get configIncludeWebdav => 'WebDAV 云服务配置';

  @override
  String get configIncludeS3 => 'S3 云服务配置';

  @override
  String get configIncludeAI => 'AI 智能识别配置';

  @override
  String get configIncludeAISubtitle => '服务商、能力绑定、模型设置等';

  @override
  String get configIncludeAppSettings => '应用设置（语言、外观、提醒、默认账户等）';

  @override
  String get configIncludeRecurringTransactions => '周期账单';

  @override
  String get configIncludeAccounts => '账户';

  @override
  String get configIncludeCategories => '分类';

  @override
  String get configIncludeTags => '标签';

  @override
  String get configIncludeBudgets => '预算';

  @override
  String get configIncludeOtherSettings => '其他设置';

  @override
  String get configIncludeOtherSettingsSubtitle => '包含云服务配置、AI配置、应用设置等';

  @override
  String get configExportSelectTitle => '选择导出内容';

  @override
  String get configExportPreviewTitle => '导出预览';

  @override
  String get configExportConfirmTitle => '确认导出';

  @override
  String get configImportSelectTitle => '选择导入内容';

  @override
  String get configImportPreviewTitle => '导入预览';

  @override
  String get ledgersConflictTitle => '同步冲突';

  @override
  String get ledgersConflictMessage => '本地和云端账本数据不一致，请选择操作：';

  @override
  String ledgersConflictLocalInfo(int count) {
    return '本地：$count 笔账单';
  }

  @override
  String ledgersConflictRemoteInfo(int count) {
    return '云端：$count 笔账单';
  }

  @override
  String ledgersConflictRemoteUpdated(String time) {
    return '云端更新：$time';
  }

  @override
  String ledgersConflictLocalFingerprint(String fp) {
    return '本地指纹：$fp';
  }

  @override
  String ledgersConflictRemoteFingerprint(String fp) {
    return '云端指纹：$fp';
  }

  @override
  String get ledgersConflictUpload => '上传到云端';

  @override
  String get ledgersConflictDownload => '下载到本地';

  @override
  String get ledgersConflictUploading => '正在上传...';

  @override
  String get ledgersConflictDownloading => '正在下载...';

  @override
  String get ledgersConflictUploadSuccess => '上传成功';

  @override
  String ledgersConflictDownloadSuccess(int inserted) {
    return '下载完成，新增 $inserted 笔账单';
  }

  @override
  String get storageManagementTitle => '存储空间管理';

  @override
  String get storageManagementSubtitle => '清理缓存释放空间';

  @override
  String get storageAIModels => 'AI模型';

  @override
  String get storageAPKFiles => '安装包';

  @override
  String get storageNoData => '无数据';

  @override
  String get storageFiles => '个文件';

  @override
  String get storageHint => '点击项目可清理对应的缓存文件';

  @override
  String get storageClearConfirmTitle => '确认清理';

  @override
  String storageClearAIModelsMessage(String size) {
    return '确定要清理所有AI模型吗？大小: $size';
  }

  @override
  String storageClearAPKMessage(String size) {
    return '确定要清理所有安装包吗？大小: $size';
  }

  @override
  String get storageClearSuccess => '清理成功';

  @override
  String get accountNoTransactions => '暂无交易记录';

  @override
  String get accountTransactionHistory => '交易记录';

  @override
  String get accountTotalBalance => '净资产';

  @override
  String get accountCurrencyLocked => '该账户已有交易记录，不允许修改币种';

  @override
  String get accountDefaultIncomeTitle => '默认收入账户';

  @override
  String get accountDefaultExpenseTitle => '默认支出账户';

  @override
  String get accountDefaultNone => '不设置';

  @override
  String get commonNotice => '提示';

  @override
  String get transferTitle => '转账';

  @override
  String get transferIconSettings => '转账图标设置';

  @override
  String get transferIconSettingsDesc => '自定义转账记录的显示图标';

  @override
  String get transferFromAccount => '转出账户';

  @override
  String get transferToAccount => '转入账户';

  @override
  String get transferSelectAccount => '选择账户';

  @override
  String get transferCreateSuccess => '转账创建成功';

  @override
  String get transferUpdateSuccess => '转账更新成功';

  @override
  String get transferDifferentCurrencyError => '转账仅支持相同币种的账户';

  @override
  String get transferToPrefix => '转账至';

  @override
  String get transferFromPrefix => '来自';

  @override
  String get welcomeCategoryModeTitle => '选择分类模式';

  @override
  String get welcomeCategoryModeDescription => '选择更适合您使用习惯的分类方式';

  @override
  String get welcomeCategoryModeFlatTitle => '一级分类';

  @override
  String get welcomeCategoryModeFlatDescription => '简单直观，快速记账';

  @override
  String get welcomeCategoryModeFlatFeature1 => '扁平化结构，操作简单';

  @override
  String get welcomeCategoryModeFlatFeature2 => '适合习惯简单分类的用户';

  @override
  String get welcomeCategoryModeFlatFeature3 => '快速选择，高效记账';

  @override
  String get welcomeCategoryModeHierarchicalTitle => '二级分类';

  @override
  String get welcomeCategoryModeHierarchicalDescription => '精细管理，清晰明了';

  @override
  String get welcomeCategoryModeHierarchicalFeature1 => '支持父子分类层级';

  @override
  String get welcomeCategoryModeHierarchicalFeature2 => '更细致的账单归类';

  @override
  String get welcomeCategoryModeHierarchicalFeature3 => '适合需要精细管理的用户';

  @override
  String get welcomeCategoryModeNoneTitle => '不创建分类';

  @override
  String get welcomeCategoryModeNoneDescription => '完全自定义，按需添加';

  @override
  String get welcomeCategoryModeNoneFeature1 => '不预置任何分类';

  @override
  String get welcomeCategoryModeNoneFeature2 => '完全按自己需求创建';

  @override
  String get welcomeCategoryModeNoneFeature3 => '适合有特殊分类需求的用户';

  @override
  String get welcomeExistingUserTitle => '老用户？';

  @override
  String get welcomeExistingUserButton => '导入配置';

  @override
  String get welcomeImportingConfig => '正在导入配置...';

  @override
  String get welcomeImportSuccess => '配置导入成功';

  @override
  String welcomeImportFailed(String error) {
    return '配置导入失败: $error';
  }

  @override
  String get welcomeImportNoFile => '未选择文件';

  @override
  String get welcomeImportAttachmentTitle => '导入附件';

  @override
  String get welcomeImportAttachmentDesc => '检测到您导入了配置文件，是否需要导入附件文件？';

  @override
  String get welcomeImportAttachmentButton => '选择附件文件';

  @override
  String get welcomeImportAttachmentSkip => '跳过';

  @override
  String welcomeImportAttachmentSuccess(int imported) {
    return '附件导入完成：导入 $imported 个';
  }

  @override
  String welcomeImportAttachmentFailed(String error) {
    return '附件导入失败: $error';
  }

  @override
  String get welcomeImportingAttachment => '正在导入附件...';

  @override
  String get iosVersionWarningTitle => '需要 iOS 16.0 或更高版本';

  @override
  String get iosVersionWarningDesc => '截图自动记账功能使用了 iOS 16 引入的 App Intents 框架。您的设备系统版本较低，暂不支持此功能。\n\n请升级到 iOS 16 或更高版本以使用此功能。';

  @override
  String get aiChatTitle => 'AI助手';

  @override
  String get aiChatClearHistory => '清除对话历史';

  @override
  String get aiChatClearHistoryDialogTitle => '清除对话历史';

  @override
  String get aiChatClearHistoryDialogContent => '清空后将移除这段聊天记录，已记下的账单会保留。';

  @override
  String get aiChatInputHint => '例如: 买了杯咖啡35块';

  @override
  String get aiQuickCommandsTitle => '试试这些';

  @override
  String get agentSuggestionOverviewTitle => '本月收支';

  @override
  String get agentSuggestionOverviewPrompt => '总结本月收入、支出和结余。';

  @override
  String get agentSuggestionCategoryTitle => '分类占比';

  @override
  String get agentSuggestionCategoryPrompt => '本月一级分类支出占比是多少？';

  @override
  String get aiQuickCommandsOpen => '打开快捷指令';

  @override
  String get aiChatEmptyMessages => '暂无消息';

  @override
  String get aiChatEmptyCurrentLedger => '当前账本';

  @override
  String get aiChatEmptyStartTitle => '从一笔账，或一个问题开始';

  @override
  String get aiChatEmptyStartDescription => '我会基于当前账本回答，并在需要时请求你的授权。';

  @override
  String get aiChatEmptyMonthExpense => '本月支出';

  @override
  String get aiChatEmptyRecordedTransactions => '已记录交易';

  @override
  String aiChatEmptyTransactionCount(int count) {
    return '$count 笔';
  }

  @override
  String get aiChatEmptyQuestionExample => '试着问：本月哪项花得最多？';

  @override
  String get aiChatEmptyFirstTransactionTitle => '从今天的第一笔开始';

  @override
  String get aiChatEmptyFirstTransactionDescription => '直接告诉我金额和用途，我会帮你完成记账。';

  @override
  String get aiChatEmptyFirstTransactionExample => '例如：午饭花了 28 元';

  @override
  String aiChatMessagesLoadFailed(String error) {
    return '加载失败: $error';
  }

  @override
  String get aiChatThinking => '思考中...';

  @override
  String get aiChatHistoryCleared => '对话历史已清空';

  @override
  String get aiChatCopy => '复制';

  @override
  String get aiChatCopied => '已复制到剪贴板';

  @override
  String get aiChatDeleteMessageConfirm => '确定要删除这条消息吗？';

  @override
  String get aiChatMessageDeleted => '消息已删除';

  @override
  String get aiChatUndone => '已撤销';

  @override
  String get aiChatUndoFailed => '撤销失败';

  @override
  String get aiChatTransactionNotFound => '交易记录不存在';

  @override
  String get aiChatOpenEditorFailed => '打开编辑页面失败';

  @override
  String get aiChatSendFailed => '发送失败';

  @override
  String get agentRunFailed => 'AI 服务暂时不可用，请稍后重试。';

  @override
  String get agentNativeToolsUnsupported => '当前模型可以进行普通对话，但不支持读取或操作账本所需的原生工具调用。请前往“设置 > AI 设置 > 服务商管理”切换模型或运行文本模型测试。';

  @override
  String get agentTurnTimedOut => 'AI 响应超时，请稍后重试。';

  @override
  String get agentRecordIncomplete => '未识别到完整的记账信息，请补充金额和用途后重试。';

  @override
  String agentRecordCreated(int count) {
    return '已创建 $count 笔账单。';
  }

  @override
  String get agentStepsExceeded => '这次操作步骤过多，请简化后重试。';

  @override
  String agentExecutingTool(Object tool) {
    return '正在执行：$tool';
  }

  @override
  String agentToolCompleted(Object tool) {
    return '已完成：$tool';
  }

  @override
  String agentToolFailed(Object tool) {
    return '执行失败：$tool';
  }

  @override
  String get agentToolQueryTransactions => '查询交易';

  @override
  String get agentToolSpendingSummary => '汇总支出';

  @override
  String get agentToolTransactionSummary => '汇总交易';

  @override
  String get agentToolBudgetStatus => '查询预算';

  @override
  String get agentToolRecurringTransactions => '查看周期账单';

  @override
  String get agentToolRecordTransaction => '记录交易';

  @override
  String get agentToolSaveMemory => '保存记忆';

  @override
  String get agentToolForgetMemory => '遗忘记忆';

  @override
  String get agentPermissionsTitle => 'AI助手权限';

  @override
  String get agentPermissionsIntro => '在这里管理 AI助手可以执行的操作。查询类工具只读取数据，修改类工具会在执行前请求授权。';

  @override
  String get agentPermissionsReadOnlySection => '只读工具';

  @override
  String get agentPermissionsReadOnlySectionDescription => '查看账本信息，不会修改任何数据。';

  @override
  String get agentPermissionsWriteSection => '数据修改工具';

  @override
  String get agentPermissionsWriteSectionDescription => '会改变账本或本地记忆，建议保持每次询问。';

  @override
  String get agentPermissionsDefaultsActive => '所有工具都在使用默认策略';

  @override
  String agentPermissionsModifiedCount(int count) {
    return '已自定义 $count 项设置';
  }

  @override
  String get agentPermissionsRestoreDefaults => '恢复默认';

  @override
  String get agentPermissionsRestoreTitle => '恢复默认权限？';

  @override
  String get agentPermissionsRestoreDescription => '这会清除所有“始终允许”设置，并恢复每个工具的默认权限。';

  @override
  String get agentPermissionsRestoreConfirm => '恢复';

  @override
  String get agentPermissionAsk => '每次询问';

  @override
  String get agentPermissionAlwaysAllow => '始终允许';

  @override
  String get agentPermissionWaiting => '等待你的授权';

  @override
  String get agentPermissionWriteFailed => '权限设置保存失败，请重试。';

  @override
  String get agentAuthorizationPersistenceFailed => '权限保存失败，本次操作仍按你的选择处理。';

  @override
  String get agentToolQueryTransactionsDescription => '查看当前账本内指定时间范围的交易。';

  @override
  String get agentToolSpendingSummaryDescription => '汇总当前账本在指定时间范围内的支出。';

  @override
  String get agentToolTransactionSummaryDescription => '按类型、分类、标签、账户或时间周期汇总当前账本的交易。';

  @override
  String get agentToolBudgetStatusDescription => '查看当前账本的预算状态。';

  @override
  String get agentToolRecurringTransactionsDescription => '查看当前账本启用中的周期账单。';

  @override
  String get agentToolRecordTransactionDescription => '根据你发送的原始文本记录一笔交易。';

  @override
  String get agentToolSaveMemoryDescription => '保存你明确要求助手记住的内容。';

  @override
  String get agentToolForgetMemoryDescription => '删除一条已保存的本地记忆。';

  @override
  String get agentToolUnknownDescription => '执行本地 Agent 工具。';

  @override
  String get agentAuthorizationTitle => '允许 Agent 执行操作？';

  @override
  String agentAuthorizationCurrentLedger(int ledgerId) {
    return '账本：当前账本（ID $ledgerId）';
  }

  @override
  String get agentAuthorizationAllLedgers => '账本：所有可访问账本';

  @override
  String get agentAuthorizationParameters => '本次会使用的信息';

  @override
  String get agentAuthorizationNoParameters => '没有需要展示的参数。';

  @override
  String get agentAuthorizationSourceText => '原始记账文本';

  @override
  String get agentAuthorizationTimeRange => '查询时间范围';

  @override
  String get agentAuthorizationSummaryTypes => '交易类型';

  @override
  String get agentAuthorizationSummaryGroupBy => '分组方式';

  @override
  String get agentAuthorizationCategoryIds => '分类编号';

  @override
  String get agentAuthorizationTagIds => '标签编号';

  @override
  String get agentAuthorizationAccountIds => '账户编号';

  @override
  String get agentAuthorizationMemoryContent => '记忆内容';

  @override
  String get agentAuthorizationMemoryId => '记忆编号';

  @override
  String get agentAuthorizationDeny => '拒绝';

  @override
  String get agentAuthorizationAllowOnce => '本次允许';

  @override
  String get agentAuthorizationAlwaysAllow => '始终允许';

  @override
  String get billCardSuccess => '记账成功';

  @override
  String get billCardUndone => '已撤销';

  @override
  String get billCardAmount => '💰 金额';

  @override
  String get billCardCategory => '🏷️ 分类';

  @override
  String get billCardTime => '📅 时间';

  @override
  String get billCardNote => '📝 备注';

  @override
  String get billCardAccount => '💳 账户';

  @override
  String get billCardTransferAccounts => '🔁 转账账户';

  @override
  String get billCardType => '↕️ 类型';

  @override
  String get billCardExpense => '支出';

  @override
  String get billCardIncome => '收入';

  @override
  String get billCardTransfer => '转账';

  @override
  String get billCardCurrency => '💱 币种';

  @override
  String get billCardTags => '🏷️ 标签';

  @override
  String get billCardUndo => '撤销';

  @override
  String get billCardEdit => '修改';

  @override
  String get donationTitle => '捐赠';

  @override
  String get donationSubtitle => '请我喝杯咖啡';

  @override
  String get donationEntrySubtitle => '支持应用持续开发';

  @override
  String get donationDescription => '说明';

  @override
  String get donationDescriptionDetail => '感谢您使用蜜蜂记账！如果这个应用对您有帮助，欢迎请开发者喝杯咖啡作为鼓励。您的支持是我持续改进的动力。';

  @override
  String get donationNoFeatures => '注: 打赏不会解锁任何功能，所有功能继续完全免费。';

  @override
  String get donationNoProducts => '暂无可用商品';

  @override
  String get donationThankYouTitle => '感谢支持！';

  @override
  String donationThankYouMessage(String productName) {
    return '感谢您购买 $productName！您的支持对我意义重大，我会继续努力改进蜜蜂记账，让它变得更好用！';
  }

  @override
  String get aiQuickCommandFinancialHealthTitle => '财务健康分析';

  @override
  String get aiQuickCommandFinancialHealthDesc => '分析收支平衡和储蓄率';

  @override
  String get aiQuickCommandFinancialHealthPrompt => '请根据以下数据分析我的财务健康状况：\n\n[monthlyStats]\n\n[recentTrends]\n\n请从收支平衡、储蓄率、消费趋势等角度给出专业分析和建议。请用简体中文回复。';

  @override
  String get aiQuickCommandMonthlyExpenseTitle => '本月支出总结';

  @override
  String get aiQuickCommandMonthlyExpenseDesc => '月度支出分析和建议';

  @override
  String get aiQuickCommandMonthlyExpensePrompt => '请总结我本月的支出情况：\n\n[monthlyStats]\n\n[categoryStats]\n\n请分析主要支出类别，并给出节约开支的建议。请用简体中文回复。';

  @override
  String get aiQuickCommandCategoryAnalysisTitle => '分类占比分析';

  @override
  String get aiQuickCommandCategoryAnalysisDesc => '各分类支出占比和趋势';

  @override
  String get aiQuickCommandCategoryAnalysisPrompt => '请分析我的各分类支出占比：\n\n[categoryStats]\n\n请指出哪些分类支出过高，并给出优化建议。请用简体中文回复。';

  @override
  String get aiQuickCommandBudgetPlanningTitle => '预算规划建议';

  @override
  String get aiQuickCommandBudgetPlanningDesc => '基于历史数据的预算建议';

  @override
  String get aiQuickCommandBudgetPlanningPrompt => '请基于以下数据帮我制定下月预算：\n\n[monthlyStats]\n\n[recentTrends]\n\n请给出各分类的预算建议和注意事项。请用简体中文回复。';

  @override
  String get aiQuickCommandAbnormalExpenseTitle => '异常支出提醒';

  @override
  String get aiQuickCommandAbnormalExpenseDesc => '识别大额或异常支出';

  @override
  String get aiQuickCommandAbnormalExpensePrompt => '请检查我最近是否有异常支出：\n\n[recentTransactions]\n\n[monthlyStats]\n\n请指出可能的异常消费，并分析原因。请用简体中文回复。';

  @override
  String get aiQuickCommandSavingTipsTitle => '省钱小贴士';

  @override
  String get aiQuickCommandSavingTipsDesc => '根据消费习惯给建议';

  @override
  String get aiQuickCommandSavingTipsPrompt => '请根据我的消费习惯给出省钱建议：\n\n[categoryStats]\n\n[recentTrends]\n\n请提供3-5条实用的省钱技巧。请用简体中文回复。';

  @override
  String get billCardUnknownLedger => '未知账本';

  @override
  String get aiPromptEditTitle => '提示词编辑';

  @override
  String get aiPromptEditSubtitle => '自定义AI账单识别提示词';

  @override
  String get aiPromptAdvancedSettings => '高级设置';

  @override
  String get aiAdvancedSettingsDesc => '自定义账单识别提示词';

  @override
  String get aiPromptEditEntry => '提示词编辑';

  @override
  String get aiPromptEditEntryDesc => '自定义AI账单识别提示词，可分享给其他用户';

  @override
  String get aiPromptVariables => '变量说明';

  @override
  String get aiPromptVariablesHint => '点击展开查看可用变量';

  @override
  String get aiPromptContent => '提示词内容';

  @override
  String get aiPromptUnsaved => '未保存';

  @override
  String get aiPromptInputHint => '输入提示词...';

  @override
  String get aiPromptPreview => '预览';

  @override
  String get aiPromptSave => '保存';

  @override
  String get aiPromptSaved => '提示词已保存';

  @override
  String get aiPromptResetDefault => '恢复默认';

  @override
  String get aiPromptResetConfirmTitle => '恢复默认';

  @override
  String get aiPromptResetConfirmMessage => '确定要恢复默认提示词吗？您的自定义内容将会丢失。';

  @override
  String get aiPromptPasted => '已粘贴';

  @override
  String get aiPromptPreviewTitle => '提示词预览';

  @override
  String get aiPromptPreviewNote => '以上预览使用示例数据替换变量，实际运行时会使用真实数据';

  @override
  String get aiPromptVarInputSource => '输入来源描述，如\"从以下支付账单文本中\"';

  @override
  String get aiPromptVarCurrentTime => '当前日期和时间，如\"2025-01-15 14:30\"';

  @override
  String get aiPromptVarCurrentDate => '当前日期，如\"2025-01-15\"';

  @override
  String get aiPromptVarOcrText => '用户输入的文本内容';

  @override
  String get aiPromptVarCategories => '支出和收入分类列表';

  @override
  String get aiPromptVarAccounts => '用户的账户列表（可能为空）';

  @override
  String get aiModelTitle => '文本推理模型';

  @override
  String get aiVisionModelTitle => '视觉模型';

  @override
  String get aiModelFast => '快速';

  @override
  String get aiModelAccurate => '准确';

  @override
  String aiModelSwitched(String modelName) {
    return '已切换到 $modelName';
  }

  @override
  String get aiCustomBaseUrlHelper => '标准聊天接口或自建服务地址，例如 https://api.example.com/v1';

  @override
  String get aiTextModelTitle => '文本模型';

  @override
  String get aiAudioModelTitle => '语音模型';

  @override
  String get tagManageTitle => '标签管理';

  @override
  String get tagManageSubtitle => '管理交易标签';

  @override
  String get tagManageEmpty => '暂无标签';

  @override
  String get tagManageEmptyHint => '点击右上角添加标签';

  @override
  String get tagManageGenerateDefault => '生成默认标签';

  @override
  String get tagManageGenerateDefaultConfirm => '确定要生成默认标签吗？已有同名标签不会被覆盖。';

  @override
  String get tagManageGenerateDefaultSuccess => '默认标签已生成';

  @override
  String get tagEditTitle => '编辑标签';

  @override
  String get tagAddTitle => '新增标签';

  @override
  String get tagNameLabel => '标签名称';

  @override
  String get tagNameHint => '请输入标签名称';

  @override
  String get tagNameRequired => '标签名称不能为空';

  @override
  String get tagNameDuplicate => '标签名称已存在';

  @override
  String get tagColorLabel => '标签颜色';

  @override
  String get tagCreateSuccess => '标签创建成功';

  @override
  String get tagUpdateSuccess => '标签更新成功';

  @override
  String get tagDeleteConfirmTitle => '删除标签';

  @override
  String tagDeleteConfirmMessage(String name) {
    return '确定要删除标签「$name」吗？此操作不会影响已关联的交易记录。';
  }

  @override
  String get tagDeleteSuccess => '标签已删除';

  @override
  String get tagSelectTitle => '选择标签';

  @override
  String get tagSelectHint => '可多选';

  @override
  String get tagSelectCreateNew => '新建标签';

  @override
  String get tagSelectOwnerManaged => '共享账本标签由所有者管理';

  @override
  String get tagSelectRecentlyUsed => '最近使用';

  @override
  String get tagSelectAllTags => '全部标签';

  @override
  String tagTransactionCount(int count) {
    return '$count笔';
  }

  @override
  String get tagDetailTitle => '标签详情';

  @override
  String get tagDetailTotalCount => '交易笔数';

  @override
  String get tagDetailTotalExpense => '总支出';

  @override
  String get tagDetailTotalIncome => '总收入';

  @override
  String get tagDetailTransactionList => '关联交易';

  @override
  String get tagDetailNoTransactions => '暂无关联交易';

  @override
  String get tagDetailNoTransactionsHint => '使用此标签的交易将在此显示';

  @override
  String get tagNotFound => '标签不存在';

  @override
  String get tagDefaultMeituan => '美团';

  @override
  String get tagDefaultEleme => '饿了么';

  @override
  String get tagDefaultTaobao => '淘宝';

  @override
  String get tagDefaultJD => '京东';

  @override
  String get tagDefaultPDD => '拼多多';

  @override
  String get tagDefaultStarbucks => '星巴克';

  @override
  String get tagDefaultLuckin => '瑞幸咖啡';

  @override
  String get tagDefaultMcDonalds => '麦当劳';

  @override
  String get tagDefaultKFC => '肯德基';

  @override
  String get tagDefaultHema => '盒马';

  @override
  String get tagDefaultSams => '山姆';

  @override
  String get tagDefaultCostco => 'Costco';

  @override
  String get tagDefaultBusinessTrip => '出差';

  @override
  String get tagDefaultTravel => '旅行';

  @override
  String get tagDefaultDining => '聚餐';

  @override
  String get tagDefaultOnlineShopping => '网购';

  @override
  String get tagDefaultDaily => '日常';

  @override
  String get tagDefaultReimbursement => '报销';

  @override
  String get tagDefaultRefundable => '可退款';

  @override
  String get tagDefaultRefunded => '已退款';

  @override
  String get tagDefaultVoiceBilling => '语音记账';

  @override
  String get tagDefaultImageBilling => '图片记账';

  @override
  String get tagDefaultCameraBilling => '拍照记账';

  @override
  String get tagDefaultAiBilling => 'AI记账';

  @override
  String get tagShare => '分享标签';

  @override
  String get tagImport => '导入标签';

  @override
  String get tagClearUnused => '清理未使用';

  @override
  String tagShareSuccess(String path) {
    return '已保存到 $path';
  }

  @override
  String get tagShareSubject => 'BeeCount 标签配置';

  @override
  String get tagShareFailed => '分享失败';

  @override
  String get tagImportInvalidFile => '请选择 YAML 配置文件';

  @override
  String get tagImportNoTags => '文件中没有标签数据';

  @override
  String get tagImportModeTitle => '选择导入模式';

  @override
  String get tagImportModeMerge => '合并';

  @override
  String get tagImportModeMergeDesc => '保留现有标签，新增不存在的';

  @override
  String get tagImportModeOverwrite => '覆盖';

  @override
  String get tagImportModeOverwriteDesc => '清空未使用标签后导入';

  @override
  String get tagImportSuccess => '导入成功';

  @override
  String get tagImportFailed => '导入失败';

  @override
  String get tagClearUnusedEmpty => '没有未使用的标签';

  @override
  String get tagClearUnusedTitle => '清理未使用标签';

  @override
  String tagClearUnusedMessage(int count) {
    return '确定要删除 $count 个未使用的标签吗？';
  }

  @override
  String tagClearUnusedSuccess(int count) {
    return '已删除 $count 个标签';
  }

  @override
  String get tagClearUnusedFailed => '清理失败';

  @override
  String get homeSwitchLedger => '选择账本';

  @override
  String get homeManageLedgers => '管理账本';

  @override
  String get budgetTitle => '预算管理';

  @override
  String get budgetShowOnHome => '在首页显示预算';

  @override
  String get budgetEmptyHint => '还没有设置预算';

  @override
  String get budgetAddTotal => '添加总预算';

  @override
  String get budgetMonthlyBudget => '本月预算';

  @override
  String get budgetUsed => '已用';

  @override
  String get budgetRemaining => '剩余';

  @override
  String get budgetReserveToggle => '预留本期周期支出';

  @override
  String get budgetReserved => '周期支出预留';

  @override
  String get budgetDisposable => '可支配';

  @override
  String get budgetReserveUnavailable => '暂时无法估算本期周期支出';

  @override
  String get budgetReserveDetails => '明细';

  @override
  String get budgetReserveTitle => '本期预留明细';

  @override
  String get budgetReservePending => '尚未入账';

  @override
  String budgetReserveCount(int count) {
    return '共 $count 笔 · 合计';
  }

  @override
  String get budgetReserveTotal => '合计';

  @override
  String get budgetReserveEmpty => '本期没有待入账的周期支出';

  @override
  String get budgetReserveNoItems => '当前服务仅提供预留合计，暂时无法查看明细。';

  @override
  String budgetReserveDays(int days) {
    return '剩余 $days 天（含今天）';
  }

  @override
  String budgetDaysRemaining(int days) {
    return '剩余 $days 天';
  }

  @override
  String budgetDailyAvailable(String amount) {
    return '日均可用 $amount';
  }

  @override
  String get budgetCategoryBudgets => '分类预算';

  @override
  String get budgetEditTitle => '编辑预算';

  @override
  String get budgetAddTitle => '添加预算';

  @override
  String get budgetTypeTotalLabel => '总预算';

  @override
  String get budgetTypeCategoryLabel => '分类预算';

  @override
  String get budgetAmountLabel => '预算金额';

  @override
  String get budgetAmountHint => '请输入预算金额';

  @override
  String get budgetCategoryLabel => '选择分类';

  @override
  String get budgetCategoryHint => '请选择预算分类';

  @override
  String get budgetCategoryAlreadySet => '该分类已有预算，请选择其他分类';

  @override
  String get budgetNoAvailableCategory => '没有可选的预算分类';

  @override
  String get budgetStartDayLabel => '起始日';

  @override
  String get budgetPeriodLabel => '周期';

  @override
  String get budgetSaveSuccess => '预算保存成功';

  @override
  String get budgetDeleteConfirm => '确定删除此预算？';

  @override
  String get budgetDeleteSuccess => '预算已删除';

  @override
  String get attachmentAdd => '添加图片';

  @override
  String get attachmentTakePhoto => '拍照';

  @override
  String get attachmentChooseFromGallery => '从相册选择';

  @override
  String get attachmentMaxReached => '已达到最大附件数量';

  @override
  String get attachmentDeleteConfirm => '确定删除此附件？';

  @override
  String attachmentCount(int count) {
    return '$count张图片';
  }

  @override
  String get commonDeleted => '已删除';

  @override
  String get attachmentExportTitle => '导出附件';

  @override
  String get attachmentExportSubtitle => '将所有附件打包导出为压缩文件';

  @override
  String get attachmentImportTitle => '导入附件';

  @override
  String get attachmentImportSubtitle => '从压缩文件导入附件';

  @override
  String get attachmentExportEmpty => '没有附件需要导出';

  @override
  String attachmentExportProgress(int current, int total) {
    return '正在导出附件 ($current/$total)';
  }

  @override
  String attachmentExportProgressDetail(int attachmentCount, int iconCount, int current, int total) {
    return '正在导出 $attachmentCount 个附件 + $iconCount 个图标 ($current/$total)';
  }

  @override
  String get attachmentExportSuccess => '附件导出成功';

  @override
  String attachmentExportSavedTo(String path) {
    return '已保存到: $path';
  }

  @override
  String get attachmentImportConflictStrategy => '冲突处理策略';

  @override
  String get attachmentImportConflictSkip => '跳过已存在的附件';

  @override
  String get attachmentImportConflictOverwrite => '覆盖已存在的附件';

  @override
  String attachmentImportProgress(int current, int total) {
    return '正在导入附件 ($current/$total)';
  }

  @override
  String attachmentImportResult(int imported, int skipped, int overwritten, int failed) {
    return '导入 $imported 张，跳过 $skipped 张，覆盖 $overwritten 张，失败 $failed 张';
  }

  @override
  String get attachmentImportFailed => '附件导入失败';

  @override
  String attachmentArchiveInfo(int count, String date) {
    return '$count 个附件，导出于 $date';
  }

  @override
  String get attachmentStartImport => '开始导入';

  @override
  String get attachmentPreview => '预览附件';

  @override
  String attachmentPreviewSubtitle(int count) {
    return '共 $count 张图片';
  }

  @override
  String get attachmentPreviewEmpty => '暂无附件';

  @override
  String get attachmentExportPreviewTitle => '导出预览';

  @override
  String get attachmentImportPreviewTitle => '导入预览';

  @override
  String get shortcutsGuide => '快捷指令';

  @override
  String get shortcutsGuideDesc => '快速打开语音、拍照等记账方式';

  @override
  String get shortcutsIntroTitle => '快速记账';

  @override
  String get shortcutsIntroDesc => '使用快捷指令，可以在桌面直接打开语音记账、拍照记账等功能，无需先打开 App。';

  @override
  String get availableShortcuts => '可用快捷指令';

  @override
  String get shortcutVoice => '语音记账';

  @override
  String get shortcutVoiceDesc => '通过语音快速记录账单';

  @override
  String get shortcutImage => '图片记账';

  @override
  String get shortcutImageDesc => '从相册选择图片识别账单';

  @override
  String get shortcutCamera => '拍照记账';

  @override
  String get shortcutCameraDesc => '拍照识别账单';

  @override
  String get shortcutNewExpense => '快捷记支出';

  @override
  String get shortcutNewExpenseDesc => '直接打开支出记账页面';

  @override
  String get shortcutNewIncome => '快捷记收入';

  @override
  String get shortcutNewIncomeDesc => '直接打开收入记账页面';

  @override
  String get shortcutNewTransfer => '快捷记转账';

  @override
  String get shortcutNewTransferDesc => '直接打开转账记账页面';

  @override
  String get shortcutUrlCopied => '链接已复制到剪贴板';

  @override
  String get howToAddShortcut => '如何添加快捷指令';

  @override
  String get iosShortcutStep1 => '打开「快捷指令」App';

  @override
  String get iosShortcutStep2 => '点击右上角「+」新建快捷指令';

  @override
  String get iosShortcutStep3 => '添加「打开 URL」操作';

  @override
  String get iosShortcutStep4 => '粘贴上方复制的链接（如 beecount://voice）';

  @override
  String get iosShortcutStep5 => '保存后，可添加到桌面使用';

  @override
  String get androidShortcutStep1 => '下载支持创建快捷方式的应用（如 Shortcut Maker）';

  @override
  String get androidShortcutStep2 => '选择「URL 快捷方式」';

  @override
  String get androidShortcutStep3 => '粘贴上方复制的链接（如 beecount://voice）';

  @override
  String get androidShortcutStep4 => '设置图标和名称后添加到桌面';

  @override
  String get shortcutsTip => '小贴士';

  @override
  String get shortcutsTipDesc => '快捷指令需要配合 AI 功能使用。请确保已开启智能识别并配置好 API Key。';

  @override
  String get shortcutOpenShortcutsApp => '打开快捷指令 App';

  @override
  String get shortcutAutoAdd => '自动记账接口';

  @override
  String get shortcutAutoAddDesc => '通过 URL 参数自动创建账单，适合与快捷指令、自动化工具配合使用。';

  @override
  String get shortcutAutoAddExample => '示例链接：';

  @override
  String get shortcutAutoAddParams => '支持的参数：';

  @override
  String get shortcutParamAmount => '金额（必填）';

  @override
  String get shortcutParamType => '类型：expense（支出）/ income（收入）/ transfer（转账）';

  @override
  String get shortcutParamCategory => '分类名称（需与App中已有分类匹配）';

  @override
  String get shortcutParamNote => '备注';

  @override
  String get shortcutParamAccount => '账户名称（需与App中已有账户匹配）';

  @override
  String get shortcutParamTags => '标签（多个用逗号分隔）';

  @override
  String get shortcutParamDate => '日期（ISO格式，如 2024-01-15）';

  @override
  String get quickActionImage => '图片记账';

  @override
  String get quickActionCamera => '拍照记账';

  @override
  String get quickActionVoice => '语音记账';

  @override
  String get quickActionAiChat => 'AI 小助手';

  @override
  String get calendarTitle => '日历';

  @override
  String get calendarToday => '今天';

  @override
  String get calendarNoTransactions => '当天无交易';

  @override
  String get calendarAddTransaction => '在该日记账';

  @override
  String get calendarAddTransactionTooltip => '添加该日记账';

  @override
  String get commonUncategorized => '未分类';

  @override
  String get commonSaved => '已保存';

  @override
  String get aiProviderManageTitle => '服务商管理';

  @override
  String get aiProviderManageSubtitle => '管理AI服务商配置';

  @override
  String get aiProviderAdd => '添加服务商';

  @override
  String get aiProviderBuiltIn => '内置';

  @override
  String get aiProviderEmpty => '暂无服务商配置';

  @override
  String get aiProviderNoApiKey => '未配置 API Key';

  @override
  String get aiProviderTapToEdit => '点击编辑';

  @override
  String get aiProviderDeleteTitle => '删除服务商';

  @override
  String aiProviderDeleteConfirm(String name) {
    return '确定删除服务商「$name」吗？使用该服务商的能力将自动切换到默认服务商。';
  }

  @override
  String get aiProviderDeleted => '服务商已删除';

  @override
  String get aiProviderEditTitle => '编辑服务商';

  @override
  String get aiProviderAddTitle => '添加服务商';

  @override
  String get aiProviderBasicInfo => '基本信息';

  @override
  String get aiProviderName => '服务商名称';

  @override
  String get aiProviderNameHint => '如：硅基流动、DeepSeek';

  @override
  String get aiProviderNameRequired => '请输入服务商名称';

  @override
  String get aiProviderBaseUrlRequired => '请输入 Base URL';

  @override
  String get aiProviderModels => '模型配置';

  @override
  String get aiProviderModelsHint => '留空的能力将无法使用该服务商';

  @override
  String get aiCapabilityText => '文本';

  @override
  String get aiCapabilityVision => '视觉';

  @override
  String get aiCapabilitySpeech => '语音';

  @override
  String get aiCapabilitySelectTitle => '能力绑定';

  @override
  String get aiCapabilitySelectSubtitle => '为每个AI能力选择服务商';

  @override
  String get aiCapabilityTextChat => '文本对话';

  @override
  String get aiCapabilityTextChatDesc => '用于AI对话和文本账单提取';

  @override
  String get aiCapabilityImageUnderstand => '图片理解';

  @override
  String get aiCapabilityImageUnderstandDesc => '用于图片账单识别';

  @override
  String get aiCapabilitySpeechToText => '语音转文字';

  @override
  String get aiCapabilitySpeechToTextDesc => '用于语音记账';

  @override
  String get aiProviderTestRun => '点击测试';

  @override
  String get aiProviderTestRunning => '测试中...';

  @override
  String get aiProviderTestSuccess => '测试通过';

  @override
  String get aiProviderTestFailed => '测试失败';

  @override
  String get aiProviderTestAll => '一键测试全部';

  @override
  String get aiProviderTestAllRetry => '重新测试';

  @override
  String get aiModelInputHelper => '留空则使用默认模型';

  @override
  String get syncPreviewTitle => '同步预览';

  @override
  String get syncPreviewSelectAll => '全选';

  @override
  String get syncPreviewDeselectAll => '取消全选';

  @override
  String get syncPreviewAdded => '新增';

  @override
  String get syncPreviewModified => '修改';

  @override
  String get syncPreviewDeleted => '删除';

  @override
  String syncPreviewAddedCount(int count) {
    return '新增 $count 条';
  }

  @override
  String syncPreviewModifiedCount(int count) {
    return '修改 $count 条';
  }

  @override
  String syncPreviewDeletedCount(int count) {
    return '删除 $count 条';
  }

  @override
  String syncPreviewApply(int count) {
    return '应用 $count 项';
  }

  @override
  String get syncPreviewEmpty => '云端数据与本地一致，无需同步';

  @override
  String get syncPreviewOldFormat => '云端数据格式较旧，将执行全量替换';

  @override
  String get syncPreviewOldFormatMessage => '云端数据不包含同步标识，无法逐条对比。将清空当前账本数据并从云端重新导入。';

  @override
  String syncPreviewApplied(int count) {
    return '已应用 $count 项变更';
  }

  @override
  String get cloudSyncGuideTitle => '云同步使用指南';

  @override
  String get cloudSyncGuideGotIt => '我知道了';

  @override
  String get cloudSyncGuideHowItWorks => '工作原理';

  @override
  String get cloudSyncGuideHowItem1 => '上传：将当前账本的全部数据打包上传到云端，覆盖云端旧数据';

  @override
  String get cloudSyncGuideHowItem2 => '下载：从云端拉取数据，与本地逐条对比差异，你可以选择要同步哪些变更';

  @override
  String get cloudSyncGuideHowItem3 => '云端始终只保存最后一次上传的完整快照，不保留历史版本';

  @override
  String get cloudSyncGuideCorrect => '正确的使用方式';

  @override
  String get cloudSyncGuideCorrectItem1 => '同一时间只在一台设备上记账，完成后上传';

  @override
  String get cloudSyncGuideCorrectItem2 => '切换设备前，先在新设备上下载同步';

  @override
  String get cloudSyncGuideCorrectItem3 => '下载时仔细查看预览，确认每条变更再应用';

  @override
  String get cloudSyncGuideCorrectItem4 => '养成「编辑→上传→切换设备→下载→编辑」的习惯';

  @override
  String get cloudSyncGuideWrong => '应避免的用法';

  @override
  String get cloudSyncGuideWrongItem1 => '两台设备同时编辑同一个账本，后上传的会覆盖先上传的改动';

  @override
  String get cloudSyncGuideWrongItem2 => '上传后立刻在另一台设备下载，文件服务可能有几秒到几分钟的同步延迟，等一会再试';

  @override
  String get cloudSyncGuideWrongItem3 => '长时间不同步后一次性下载大量变更，容易遗漏需要处理的差异';

  @override
  String get cloudSyncGuideLimitations => '已知限制';

  @override
  String get cloudSyncGuideLimitItem1 => '非实时同步：需要手动点击上传和下载';

  @override
  String get cloudSyncGuideLimitItem2 => '无冲突合并：不会自动合并两端的修改，以最后上传的为准';

  @override
  String get cloudSyncGuideLimitItem3 => '文件服务延迟：上传后云端文件可能需要几秒到几分钟才能被其他设备读取，取决于你使用的云服务';

  @override
  String get cloudSyncGuideLimitItem4 => '不含附件：交易的图片附件不参与同步，需通过数据管理单独导出';

  @override
  String get mineMultiDeviceSyncTitle => '多设备同步';

  @override
  String get mineMultiDeviceSyncSubtitle => '进入页面时自动检查云端变更';

  @override
  String get appLockTitle => '应用锁';

  @override
  String get appLockDesc => 'PIN码与生物识别保护隐私';

  @override
  String get appLockEnable => '启用应用锁';

  @override
  String get appLockEnableDesc => '启动和切回应用时需要验证身份';

  @override
  String get appLockSetPin => '设置密码';

  @override
  String get appLockChangePin => '修改密码';

  @override
  String get appLockVerifyPin => '验证密码';

  @override
  String get appLockVerifyCurrentPin => '请输入当前密码';

  @override
  String get appLockSetNewPin => '请设置新密码';

  @override
  String get appLockConfirmPin => '请再次输入密码';

  @override
  String get appLockEnterPin => '请输入密码';

  @override
  String get appLockPinSetSuccess => '密码设置成功';

  @override
  String get appLockDisabled => '应用锁已关闭';

  @override
  String get appLockBiometric => '生物识别解锁';

  @override
  String get appLockBiometricDesc => '使用Face ID或指纹快速解锁';

  @override
  String get appLockBiometricReason => '请验证身份以解锁蜜蜂记账';

  @override
  String get appLockTimeout => '自动锁定时间';

  @override
  String get appLockTimeoutImmediate => '立即';

  @override
  String get appLockTimeout1Min => '1分钟后';

  @override
  String get appLockTimeout5Min => '5分钟后';

  @override
  String get appLockTimeout15Min => '15分钟后';

  @override
  String get creditCardSettings => '信用卡设置';

  @override
  String get accountTabValuation => '估值账户';

  @override
  String get creditCardDaysRequired => '请选择账单日和还款日';

  @override
  String get creditLimit => '信用额度';

  @override
  String get creditLimitHint => '请输入信用额度';

  @override
  String get billingDay => '账单日';

  @override
  String get paymentDueDay => '还款日';

  @override
  String get creditUsed => '已用额度';

  @override
  String get creditAvailable => '估算可用';

  @override
  String get creditCardOwed => '当前欠款';

  @override
  String dayOfMonth(int day) {
    return '每月$day日';
  }

  @override
  String get creditCardReminderTitle => '还款提醒';

  @override
  String get creditCardReminderDesc => '在还款日前提醒还款';

  @override
  String creditCardReminderDaysBefore(int days) {
    return '提前$days天提醒';
  }

  @override
  String get creditCardInitialBalanceHint => '当前欠款（填负数）';

  @override
  String get selectDay => '选择日期';

  @override
  String get accountBankName => '开户行';

  @override
  String get accountBankNameHint => '例如：工商银行';

  @override
  String get accountCardLastFour => '卡号后四位';

  @override
  String get accountCardLastFourHint => '例如：1234';

  @override
  String get accountNote => '备注';

  @override
  String get accountNoteHint => '添加备注信息';

  @override
  String get accountMetaInfo => '账户信息';

  @override
  String get accountBalanceTrend => '余额趋势';

  @override
  String get accountCategoryBreakdown => '分类统计';

  @override
  String get accountCategoryExpense => '支出';

  @override
  String get accountCategoryIncome => '收入';

  @override
  String get accountNoMoreData => '没有更多数据了';

  @override
  String get totalAssets => '总资产';

  @override
  String get totalLiabilities => '总负债';

  @override
  String get assetAccounts => '资产账户';

  @override
  String get liabilityAccounts => '负债账户';

  @override
  String get assetComposition => '资产构成';

  @override
  String get accountTypeInvestment => '投资理财';

  @override
  String get accountTypeLoan => '贷款';

  @override
  String get accountTypeReceivable => '应收款';

  @override
  String get accountTypeRealEstate => '不动产';

  @override
  String get accountTypeVehicle => '车辆';

  @override
  String get accountTypeInsurance => '保险';

  @override
  String get accountTypeSocialFund => '公积金/社保';

  @override
  String get valuationCurrentValue => '当前估值';

  @override
  String get valuationCurrentDebt => '当前欠款';

  @override
  String get valuationUpdateValue => '更新估值';

  @override
  String get valuationUpdateDebt => '更新欠款';

  @override
  String valuationLastUpdated(String date) {
    return '上次更新: $date';
  }

  @override
  String get valuationAccountHint => '请输入当前估值';

  @override
  String get valuationDebtHint => '请输入当前欠款金额';

  @override
  String get accountGroupTradable => '日常账户';

  @override
  String get accountGroupValuation => '资产/负债';

  @override
  String creditCardBillingInfo(int billingDay, int paymentDueDay) {
    return '每月$billingDay日出账 · $paymentDueDay日还款';
  }

  @override
  String creditCardDaysUntilPayment(int days) {
    return '距还款日还有$days天';
  }

  @override
  String get creditCardPaymentDueToday => '今天是还款日';

  @override
  String get creditCardQuickRepay => '记一笔还款';

  @override
  String get budgetManagement => '预算管理';

  @override
  String get budgetManagementDesc => '设置月度预算，控制支出';

  @override
  String get budgetSetupHint => '设置预算，轻松掌控每月开支';

  @override
  String get budgetSetupAction => '去设置';

  @override
  String cloudSyncPushConflicts(int count) {
    return '发现 $count 项版本冲突。';
  }

  @override
  String cloudSyncPushUnconfirmed(int count) {
    return '$count 项变更尚未得到确认，已保留待传。';
  }

  @override
  String get syncPullBlocked => '云端更新受阻';

  @override
  String syncPullInvalidField(String field) {
    return '无法识别这笔账单的$field';
  }

  @override
  String syncPullAmbiguousName(String field) {
    return '有多个同名$field，无法确定这笔账单用的是哪一个';
  }

  @override
  String get syncPullInvalidFormat => '本机无法读取云端发来的部分内容';

  @override
  String get syncPullMultipleMatches => '找到了多条相符的记录，无法确定该用哪一条';

  @override
  String get syncPullUnknownError => '这次云端更新未能保存到本机，原因暂时不明';

  @override
  String get syncPullTransaction => '账单';

  @override
  String syncPullTransactionTime(String time) {
    return '账单时间 $time';
  }

  @override
  String get syncPullImpact => '所有账本暂时收不到云端更新，你仍可在本机记账。';

  @override
  String get syncHealthTitle => '同步状态';

  @override
  String get cloudSyncHelpTitle => '同步说明 · 为什么有时同步不动？';

  @override
  String get cloudSyncHelpModesTitle => '三种同步方式';

  @override
  String get cloudSyncHelpModesBody => '• 增量同步（日常自动）：记一笔 / 改一笔后，只把这条变化自动上传下载，快、无需手动操作 —— 平时一直在跑的就是它。\n• 全量上传：首次开启云同步、或云端还没有这个账本的数据时，把本地全部数据一次性推上云。\n• 全量下载：换新设备、重装、或本地为空时，从云端把全部数据拉下来。';

  @override
  String get cloudSyncHelpWhenFullTitle => '什么时候才会走全量？';

  @override
  String get cloudSyncHelpWhenFullBody => '全量只在某一端数据为空时才会自动触发（首次开启云同步 / 换新设备 / 重装 / 清空了本地或云端数据）。只要两端都有数据，之后一直走增量，不会无故重来。想强制重新全量同步，得先清空对应端的数据。';

  @override
  String get cloudSyncHelpStuckTitle => '为什么有时同步不动 / 卡住';

  @override
  String get cloudSyncHelpStuckBody => '• 全量上传 / 下载不支持断点续传：中途断网、或 App 被切到后台被系统杀掉，会从头重来，不会接着传。数据多时请用稳定网络（建议 Wi-Fi）耐心等它跑完，别中途切走。\n• 增量同步是断点安全的，日常同步不受影响。';

  @override
  String get cloudSyncHelpTroubleshootTitle => '排查办法';

  @override
  String get cloudSyncHelpTroubleshootBody => '• 先在本页下拉做一次「深度检测」，对比本地与云端差异。\n• 仍有问题，去「日志中心」查看同步日志（含失败原因），方便反馈。';

  @override
  String get cloudSyncHelpOpenLogCenter => '打开日志中心';

  @override
  String syncHealthCheckFailed(String msg) {
    return '检测失败：$msg';
  }

  @override
  String get syncHealthHasDiff => '检测到差异，已自动同步';

  @override
  String get syncHealthInSync => '本地与云端一致';

  @override
  String get syncHealthGroupCurrentLedger => '当前账本';

  @override
  String get syncHealthGroupAll => '全部账本';

  @override
  String get syncHealthRowTx => '交易';

  @override
  String get syncHealthRowAttachment => '附件';

  @override
  String get syncHealthRowCategoryIcon => '分类图标';

  @override
  String get syncHealthRowBudget => '预算';

  @override
  String get syncHealthRowAccount => '账户';

  @override
  String get syncHealthRowCategory => '分类';

  @override
  String get syncHealthRowTag => '标签';

  @override
  String get syncHealthRowUnpushed => '未推送变更';

  @override
  String syncHealthRecentConflicts(int count) {
    return '过去 7 天有 $count 项本地更改因版本冲突未被云端接受。';
  }

  @override
  String syncHealthValue(int local, int remote) {
    return '本地 $local · 云端 $remote';
  }

  @override
  String syncHealthValueRemoteMissing(int local) {
    return '本地 $local · 云端 —';
  }

  @override
  String get twofaChallengeTitle => '二次验证';

  @override
  String get twofaMethodTotp => '动态码';

  @override
  String get twofaMethodRecovery => '恢复码';

  @override
  String get twofaTotpHint => '请输入 authenticator app(Google Authenticator / 1Password / Authy 等)上的 6 位动态码。';

  @override
  String get twofaRecoveryHint => '请输入启用 2FA 时保存的恢复码(如 abcd-efgh),每个码只能使用一次。';

  @override
  String get twofaTotpInputPlaceholder => '输入 6 位动态码';

  @override
  String get twofaRecoveryInputPlaceholder => '输入恢复码';

  @override
  String twofaCountdown(String time) {
    return '剩余时间 $time';
  }

  @override
  String get twofaVerifyButton => '验证';

  @override
  String get twofaStatusTitle => '二次验证';

  @override
  String get twofaStatusEnabled => '已启用 ✓';

  @override
  String get twofaStatusDisabled => '未启用';

  @override
  String twofaStatusEnabledAt(String date) {
    return '启用于 $date';
  }

  @override
  String get twofaStatusManageHint => '请前往 Web 端管理(启用 / 禁用 / 重新生成恢复码)';

  @override
  String get twofaStatusOpenWeb => '前往 Web 端启用 →';

  @override
  String get sharedRoleOwner => '所有者';

  @override
  String get sharedRoleEditor => '编辑者';

  @override
  String get sharedRoleViewer => '查看者';

  @override
  String get commonCopied => '已复制';

  @override
  String get commonRemove => '移除';

  @override
  String get sharedJoinPageTitle => '加入共享账本';

  @override
  String get sharedJoinPageSubtitle => '输入邀请码或点击对方分享的链接';

  @override
  String get sharedJoinEnterCode => '输入邀请码';

  @override
  String get sharedJoinEnterCodeHint => '邀请码 6 位,全大写字母数字。也可直接点击邀请方分享的短链跳过此步。';

  @override
  String get sharedJoinPreviewButton => '验证邀请码';

  @override
  String get sharedJoinAcceptButton => '加入账本';

  @override
  String sharedJoinInvitedBy(String name) {
    return '$name 邀请你加入';
  }

  @override
  String sharedJoinRoleLine(String role) {
    return '角色:$role';
  }

  @override
  String sharedJoinExpiresInMinutes(int n) {
    return '有效期还剩 $n 分钟';
  }

  @override
  String sharedJoinExpiresInHours(int n) {
    return '有效期还剩 $n 小时';
  }

  @override
  String sharedJoinExpiresInDays(int n) {
    return '有效期还剩 $n 天';
  }

  @override
  String sharedJoinSuccess(String name) {
    return '已加入「$name」';
  }

  @override
  String get sharedJoinCodeFormatError => '邀请码格式不对,请输入 6 位字母数字';

  @override
  String get sharedJoinInvalidOrExpired => '邀请码无效或已过期,请向邀请人索取新码';

  @override
  String get sharedJoinAlreadyMember => '你已经是该账本成员';

  @override
  String get sharedJoinMemberLimit => '该账本成员已满,请联系账本所有者';

  @override
  String get sharedInvitePageTitle => '邀请新成员';

  @override
  String get sharedInviteFormRole => '角色';

  @override
  String get sharedInviteFormExpiry => '有效期';

  @override
  String sharedInviteExpiryHours(int n) {
    return '$n 小时';
  }

  @override
  String sharedInviteExpiryDays(int n) {
    return '$n 天';
  }

  @override
  String get sharedInviteGenerate => '生成邀请码';

  @override
  String get sharedInviteGenerateAnother => '生成另一个邀请码';

  @override
  String get sharedInviteCopyCode => '复制邀请码';

  @override
  String get sharedInviteCopyLink => '复制链接';

  @override
  String get sharedInviteShareLink => '分享给好友';

  @override
  String sharedInviteExpiresAt(String dt) {
    return '邀请将在 $dt 失效';
  }

  @override
  String get sharedInviteWarning => '⚠️ 不要把邀请码发到公开群 / 朋友圈。拿到码的任何人都可加入账本;泄露后请到成员管理页撤销并重新生成。';

  @override
  String get sharedInviteInstruction => '把邀请码或短链发给对方。对方装上 BeeCount 后,点击链接或在「我的 → 加入共享账本」输入码即可加入。';

  @override
  String sharedInviteShareText(String ledger, String code, String url) {
    return '邀请你加入 BeeCount 共享账本「$ledger」\n\n邀请码:$code\n链接:$url\n\n点击链接或在 BeeCount → 我的 → 加入共享账本输入此码即可。';
  }

  @override
  String get sharedMembersPageTitle => '成员管理';

  @override
  String get sharedMembersYou => '你';

  @override
  String get sharedMembersInviteCta => '邀请新成员';

  @override
  String get sharedMembersLeaveCta => '退出账本';

  @override
  String get sharedMembersLeaveTitle => '退出账本';

  @override
  String sharedMembersLeaveConfirm(String name) {
    return '退出「$name」后将无法再访问其中的交易。确定继续吗?';
  }

  @override
  String get sharedMembersLeaveDone => '已退出账本';

  @override
  String get sharedMembersRemoveTitle => '移除成员';

  @override
  String get sharedMembersRemoveCta => '移除该成员';

  @override
  String sharedMembersRemoveConfirm(String name) {
    return '确定移除 $name?ta 将立即失去对该账本的访问。';
  }

  @override
  String get sharedMembersRemoved => '已移除成员';

  @override
  String get sharedMembersTransferTitle => '转让所有权';

  @override
  String get sharedMembersTransferTo => '转让给该成员';

  @override
  String sharedMembersTransferConfirm(String name) {
    return '把账本所有权转给 $name?你将变为编辑者,无法再邀请人 / 改账本名 / 删账本。';
  }

  @override
  String get sharedMembersTransferConfirmCta => '确认转让';

  @override
  String get sharedMembersTransferDone => '已转让所有权';

  @override
  String sharedTxRecordedBy(String name) {
    return '$name 记的';
  }

  @override
  String sharedTxCreatedBy(String name) {
    return '$name 创建';
  }

  @override
  String sharedTxEditedBy(String name) {
    return '$name 最后编辑';
  }

  @override
  String sharedTxCreatedAndEditedBy(String name) {
    return '$name 创建并编辑';
  }

  @override
  String get sharedRequiresCloudSync => '请先启用云同步';

  @override
  String get sharedMembersStatsTitle => '成员收支';

  @override
  String get sharedMembersStatsEmpty => '本期暂无记账';

  @override
  String get sharedMembersStatsLoading => '加载中…';

  @override
  String get sharedMembersStatsIncome => '总收入';

  @override
  String get sharedMembersStatsExpense => '总支出';

  @override
  String sharedMembersStatsTxCount(int count) {
    return '$count笔';
  }

  @override
  String get maintenanceOrphanCleanupTitle => '数据清理';

  @override
  String get maintenanceOrphanCleanupSubtitle => '检查并清理本地孤儿数据';

  @override
  String get maintenanceOrphanRescan => '重新扫描';

  @override
  String get maintenanceOrphanEmpty => '本地数据干净,未发现孤儿数据';

  @override
  String get maintenanceOrphanGroupDb => '数据库孤儿';

  @override
  String get maintenanceOrphanGroupFile => '磁盘文件孤儿';

  @override
  String get maintenanceOrphanGroupSync => '同步状态孤儿';

  @override
  String maintenanceOrphanSummary(int count) {
    return '发现 $count 项异常';
  }

  @override
  String maintenanceOrphanSummarySize(String size) {
    return '可释放空间约 $size';
  }

  @override
  String get maintenanceOrphanSelectAll => '全选';

  @override
  String get maintenanceOrphanDeselectAll => '取消全选';

  @override
  String get maintenanceOrphanDeleteOne => '删除此项';

  @override
  String maintenanceOrphanSelectedHint(int count) {
    return '已选 $count 项';
  }

  @override
  String get maintenanceOrphanCleanSelected => '清理已选';

  @override
  String get maintenanceOrphanConfirmTitle => '确认清理';

  @override
  String maintenanceOrphanConfirmDeleteOne(String title) {
    return '确定清理「$title」吗？操作不可撤销。';
  }

  @override
  String maintenanceOrphanConfirmDeleteBatch(int count) {
    return '确定清理选中的 $count 项吗？操作不可撤销。';
  }

  @override
  String maintenanceOrphanCleanSuccess(int count) {
    return '已清理 $count 项';
  }

  @override
  String maintenanceOrphanCleanPartial(int ok, int fail) {
    return '成功 $ok 项,失败 $fail 项';
  }

  @override
  String get syncProgressTitle => '正在同步';

  @override
  String syncProgressCount(int applied, int total) {
    return '$applied / $total 条';
  }

  @override
  String get exchangeRatePageTitle => '汇率管理';

  @override
  String get exchangeRateEntrySubtitle => '自动获取汇率，支持手动修正';

  @override
  String get baseCurrencyLabel => '主币种';

  @override
  String get rateSourceAuto => '自动';

  @override
  String get rateSourceManual => '手动';

  @override
  String rateUpdatedAt(String date) {
    return '$date 更新';
  }

  @override
  String get rateNotFetched => '未获取';

  @override
  String get rateTapToSet => '点击手动设置';

  @override
  String get rateEditTitle => '编辑汇率';

  @override
  String rateInverseHint(String base, String rate, String quote) {
    return '反向参考:1 $base ≈ $rate $quote';
  }

  @override
  String get rateResetToAuto => '恢复自动';

  @override
  String get rateRefreshSuccess => '汇率已更新';

  @override
  String get rateRefreshFailed => '获取失败,可手动设置汇率';

  @override
  String get ratesEmptyHint => '给账户设置不同币种后,这里会出现可管理的汇率';

  @override
  String get rateDisclaimer => '数据来源:开源汇率数据,每日更新;折算仅供参考,可能与银行实际牌价有差异。';

  @override
  String convertedNetWorth(String currency) {
    return '净资产(折$currency)';
  }

  @override
  String convertedFootnote(String date) {
    return '按 $date 汇率折算,点击管理汇率';
  }

  @override
  String convertedPartialWarning(String currencies) {
    return '$currencies 未折算,点击设置汇率';
  }

  @override
  String get unconvertedBadge => '未折算';

  @override
  String get commonDetail => '详情';

  @override
  String get conversionDetailTitle => '折算详情';

  @override
  String get assetConversionToggle => '按主币种折算';

  @override
  String rateManualApplied(int count) {
    return '已应用 $count 条手动汇率';
  }

  @override
  String get netWorthTrendTitle => '净值趋势';

  @override
  String get netWorthTrend3M => '3个月';

  @override
  String get netWorthTrend6M => '6个月';

  @override
  String get netWorthTrend12M => '12个月';

  @override
  String get netWorthTrendAll => '全部';

  @override
  String get netWorthTrendLineNet => '净资产';

  @override
  String get netWorthTrendLineAssets => '总资产';

  @override
  String get netWorthTrendLineLiabilities => '总负债';

  @override
  String get netWorthTrendMultiCurrencyNote => '按当前汇率折算为主币种；缺少汇率的账户暂不计入。';

  @override
  String get txFlagExcludeFromStats => '不计入收支';

  @override
  String get txFlagExcludeFromBudget => '不计入预算';

  @override
  String get txFlagMoreOptions => '更多选项';

  @override
  String get txFlagDialogTitle => '账单标记';

  @override
  String get txFlagExcludeFromStatsHint => '不计入收支统计,但仍计入账户余额';

  @override
  String get txFlagExcludeFromBudgetHint => '不占用预算额度';

  @override
  String get txFlagExcludedTag => '不计收支';

  @override
  String get txFlagBudgetExcludedTag => '不计预算';

  @override
  String get txCurrencyLabel => '币种';

  @override
  String get txRateLabel => '汇率';

  @override
  String get transactionDoubleTapHint => '双击再记';

  @override
  String get transactionSavedNextCategory => '已保存，请选下一笔分类';

  @override
  String txConvertedPreview(Object amount, Object currency) {
    return '≈ $amount $currency';
  }

  @override
  String get txRateMissingHint => '请手动填写本笔汇率后保存';

  @override
  String get txCrossCurrencyTransferBlocked => '暂不支持跨币种转账,请分别记两笔或使用同币种账户';

  @override
  String get ledgerBaseCurrencyLabel => '主币种';

  @override
  String statsConvertedFootnote(Object currency) {
    return '含外币,已按各笔记账时汇率折算为 $currency';
  }

  @override
  String get ledgerCurrencyChangeRecalcHint => '修改本位币将按当前汇率重算全部历史交易的折算值';

  @override
  String get recalcForeignTxBanner => '检测到该账本有未折算的外币交易';

  @override
  String get recalcForeignTxAction => '按当前汇率重算折算';

  @override
  String recalcForeignTxDone(int count) {
    return '已重算 $count 笔外币交易的折算值';
  }

  @override
  String get txCurrencyPickerTitle => '选择币种';

  @override
  String recalcSyncCountHint(int count) {
    return '将重算并同步 $count 笔交易';
  }

  @override
  String get exportCsvHeaderCurrency => '币种';

  @override
  String get importFieldCurrency => '币种';

  @override
  String get currencyMOP => '澳门元';

  @override
  String get currencyMNT => '蒙古图格里克';

  @override
  String get currencyKPW => '朝鲜元';

  @override
  String get currencyKHR => '柬埔寨瑞尔';

  @override
  String get currencyLAK => '老挝基普';

  @override
  String get currencyBND => '文莱元';

  @override
  String get currencyNPR => '尼泊尔卢比';

  @override
  String get currencyBTN => '不丹努尔特鲁姆';

  @override
  String get currencyMVR => '马尔代夫拉菲亚';

  @override
  String get currencyAFN => '阿富汗尼';

  @override
  String get currencyUZS => '乌兹别克斯坦索姆';

  @override
  String get currencyTJS => '塔吉克斯坦索莫尼';

  @override
  String get currencyTMT => '土库曼斯坦马纳特';

  @override
  String get currencyKGS => '吉尔吉斯斯坦索姆';

  @override
  String get currencyQAR => '卡塔尔里亚尔';

  @override
  String get currencyKWD => '科威特第纳尔';

  @override
  String get currencyBHD => '巴林第纳尔';

  @override
  String get currencyOMR => '阿曼里亚尔';

  @override
  String get currencyJOD => '约旦第纳尔';

  @override
  String get currencyLBP => '黎巴嫩镑';

  @override
  String get currencyIQD => '伊拉克第纳尔';

  @override
  String get currencyIRR => '伊朗里亚尔';

  @override
  String get currencyYER => '也门里亚尔';

  @override
  String get currencySYP => '叙利亚镑';

  @override
  String get currencyGEL => '格鲁吉亚拉里';

  @override
  String get currencyAMD => '亚美尼亚德拉姆';

  @override
  String get currencyAZN => '阿塞拜疆马纳特';

  @override
  String get currencyRON => '罗马尼亚列伊';

  @override
  String get currencyBGN => '保加利亚列弗';

  @override
  String get currencyRSD => '塞尔维亚第纳尔';

  @override
  String get currencyISK => '冰岛克朗';

  @override
  String get currencyMDL => '摩尔多瓦列伊';

  @override
  String get currencyALL => '阿尔巴尼亚列克';

  @override
  String get currencyMKD => '北马其顿第纳尔';

  @override
  String get currencyBAM => '波黑可兑换马克';

  @override
  String get currencyGIP => '直布罗陀镑';

  @override
  String get currencyGTQ => '危地马拉格查尔';

  @override
  String get currencyHNL => '洪都拉斯伦皮拉';

  @override
  String get currencyNIO => '尼加拉瓜科多巴';

  @override
  String get currencyCRC => '哥斯达黎加科朗';

  @override
  String get currencyPAB => '巴拿马巴波亚';

  @override
  String get currencyDOP => '多米尼加比索';

  @override
  String get currencyCUP => '古巴比索';

  @override
  String get currencyJMD => '牙买加元';

  @override
  String get currencyTTD => '特立尼达和多巴哥元';

  @override
  String get currencyBSD => '巴哈马元';

  @override
  String get currencyBBD => '巴巴多斯元';

  @override
  String get currencyBZD => '伯利兹元';

  @override
  String get currencyHTG => '海地古德';

  @override
  String get currencyXCD => '东加勒比元';

  @override
  String get currencyKYD => '开曼群岛元';

  @override
  String get currencyAWG => '阿鲁巴弗罗林';

  @override
  String get currencyANG => '荷属安的列斯盾';

  @override
  String get currencyBMD => '百慕大元';

  @override
  String get currencyUYU => '乌拉圭比索';

  @override
  String get currencyPYG => '巴拉圭瓜拉尼';

  @override
  String get currencyBOB => '玻利维亚诺';

  @override
  String get currencyVES => '委内瑞拉玻利瓦尔';

  @override
  String get currencyGYD => '圭亚那元';

  @override
  String get currencySRD => '苏里南元';

  @override
  String get currencyFJD => '斐济元';

  @override
  String get currencyPGK => '巴布亚新几内亚基那';

  @override
  String get currencySBD => '所罗门群岛元';

  @override
  String get currencyTOP => '汤加潘加';

  @override
  String get currencyVUV => '瓦努阿图瓦图';

  @override
  String get currencyWST => '萨摩亚塔拉';

  @override
  String get currencyXPF => '太平洋法郎';

  @override
  String get currencyKES => '肯尼亚先令';

  @override
  String get currencyGHS => '加纳塞地';

  @override
  String get currencyMAD => '摩洛哥迪拉姆';

  @override
  String get currencyDZD => '阿尔及利亚第纳尔';

  @override
  String get currencyTND => '突尼斯第纳尔';

  @override
  String get currencyLYD => '利比亚第纳尔';

  @override
  String get currencyETB => '埃塞俄比亚比尔';

  @override
  String get currencyUGX => '乌干达先令';

  @override
  String get currencyTZS => '坦桑尼亚先令';

  @override
  String get currencyRWF => '卢旺达法郎';

  @override
  String get currencyXAF => '中非法郎';

  @override
  String get currencyXOF => '西非法郎';

  @override
  String get currencyMUR => '毛里求斯卢比';

  @override
  String get currencyBWP => '博茨瓦纳普拉';

  @override
  String get currencyNAD => '纳米比亚元';

  @override
  String get currencyZMW => '赞比亚克瓦查';

  @override
  String get currencyMWK => '马拉维克瓦查';

  @override
  String get currencyMZN => '莫桑比克梅蒂卡尔';

  @override
  String get currencyAOA => '安哥拉宽扎';

  @override
  String get currencyCDF => '刚果法郎';

  @override
  String get currencyGMD => '冈比亚达拉西';

  @override
  String get currencyGNF => '几内亚法郎';

  @override
  String get currencyLRD => '利比里亚元';

  @override
  String get currencySLE => '塞拉利昂利昂';

  @override
  String get currencySDG => '苏丹镑';

  @override
  String get currencySSP => '南苏丹镑';

  @override
  String get currencySOS => '索马里先令';

  @override
  String get currencyDJF => '吉布提法郎';

  @override
  String get currencyERN => '厄立特里亚纳克法';

  @override
  String get currencyBIF => '布隆迪法郎';

  @override
  String get currencyCVE => '佛得角埃斯库多';

  @override
  String get currencySTN => '圣多美多布拉';

  @override
  String get currencySCR => '塞舌尔卢比';

  @override
  String get currencyKMF => '科摩罗法郎';

  @override
  String get currencyLSL => '莱索托洛蒂';

  @override
  String get currencySZL => '斯威士兰里兰吉尼';

  @override
  String get currencyMGA => '马达加斯加阿里亚里';

  @override
  String get currencyMRU => '毛里塔尼亚乌吉亚';

  @override
  String get agentAssistantSettingsTitle => 'AI助手';

  @override
  String get agentAssistantSettingsSubtitle => '管理助手如何使用本地数据和工具。';

  @override
  String get agentAssistantPermissionsEntry => '权限';

  @override
  String get agentAssistantPermissionsEntryDescription => '设置修改数据的工具何时需要你的授权。';

  @override
  String get agentAssistantMemoryEntry => '本地记忆';

  @override
  String get agentAssistantMemoryEntryDescription => '查看和移除仅保存在本机的记忆。';

  @override
  String get agentAssistantActivityEntry => '最近活动';

  @override
  String get agentAssistantActivityEntryDescription => '查看本地工具调用及其结果。';

  @override
  String get agentExecutionDepthEntry => '执行深度';

  @override
  String get agentExecutionDepthEntryDescription => '更高的上限可处理更多步骤，但响应可能更慢。';

  @override
  String agentExecutionDepthSelected(int turns) {
    return '最多 $turns 个模型回合';
  }

  @override
  String get agentExecutionDepthChooseTitle => '执行深度';

  @override
  String get agentExecutionDepthQuick => '快速';

  @override
  String get agentExecutionDepthStandard => '标准';

  @override
  String get agentExecutionDepthDeep => '深入';

  @override
  String get agentExecutionDepthCustom => '自定义';

  @override
  String get agentMemoryTitle => '本地记忆';

  @override
  String get agentMemoryIntro => '这些记忆仅保存在本机，并且只会用于当前账本。';

  @override
  String get agentMemoryEmpty => '暂时没有本地记忆。';

  @override
  String get agentMemoryDeleteTitle => '删除这条记忆？';

  @override
  String get agentMemoryDeleteDescription => '删除后，AI助手将不再使用这条记忆。';

  @override
  String get agentMemoryClear => '清空当前账本记忆';

  @override
  String get agentMemoryClearTitle => '清空当前账本的全部记忆？';

  @override
  String get agentMemoryClearDescription => '这会移除当前账本的所有本地记忆，且无法撤销。';

  @override
  String get agentActivityTitle => '最近活动';

  @override
  String get agentActivityIntro => '活动记录仅保存在本机，不会参与同步。';

  @override
  String get agentActivityEmpty => '暂时没有助手活动。';

  @override
  String get agentActivityCompleted => '已完成';

  @override
  String get agentActivityFailed => '失败';

  @override
  String get agentActivityRunning => '进行中';

  @override
  String get agentActivityCancelled => '已取消';

  @override
  String get agentActivityTools => '工具';

  @override
  String get agentActivityToolCompleted => '已完成';

  @override
  String get agentActivityToolDenied => '已拒绝';

  @override
  String get agentActivityToolFailed => '失败';

  @override
  String get agentRunCancelled => '本次操作已停止。';

  @override
  String get agentRunStop => '停止';

  @override
  String get agentQueryValidationFailed => '查询参数未能纠正，暂时无法给出可靠结果。请重试。';

  @override
  String get annualReportInsightsTitle => '年度洞察';

  @override
  String get annualReportInsightsSubtitle => '从数据中发现你的消费习惯';

  @override
  String get annualReportAveragePerRecord => '平均每笔消费';

  @override
  String get annualReportAveragePerRecordDesc => '你每次记账的平均金额';

  @override
  String get annualReportDailyAverage => '日均支出';

  @override
  String get annualReportDailyAverageDesc => '平均每天花费金额';

  @override
  String get annualReportMonthlyAverage => '月均支出';

  @override
  String get annualReportMonthlyAverageDesc => '平均每月花费金额';

  @override
  String get annualReportBusiestMonth => '最活跃月份';

  @override
  String get annualReportBusiestMonthDesc => '记账活动最频繁的月份';

  @override
  String get annualReportCategoryCount => '消费分类数';

  @override
  String get annualReportCategoryCountDesc => '你使用过的消费分类数量';

  @override
  String annualReportCategoryCountValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count个',
    );
    return '$_temp0';
  }

  @override
  String get annualReportSavingsRate => '储蓄率';

  @override
  String get annualReportSavingsRatePositive => '今年你攒下了收入的这个比例';

  @override
  String get annualReportSavingsRateNegative => '今年支出超过了收入';

  @override
  String get annualReportComparisonTitle => '收支对比';

  @override
  String get annualReportComparisonSubtitle => '每月收入与支出的对比';

  @override
  String get annualReportHighestIncome => '收入最高';

  @override
  String get annualReportHighestExpense => '支出最高';

  @override
  String get annualReportConsistency => '记账坚持';

  @override
  String annualReportDaysValue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days天',
    );
    return '$_temp0';
  }

  @override
  String get annualReportSavingsPositive => '恭喜你攒下了';

  @override
  String get annualReportSavingsNegative => '今年花超了';

  @override
  String get annualReportMonthlyExpenseTrend => '月度支出趋势';

  @override
  String get annualReportAchieved => '已达成';

  @override
  String get annualReportNotAchieved => '未达成';

  @override
  String get annualReportDownloadHint => '扫码下载蜜蜂记账，开启你的记账之旅';

  @override
  String get attachmentKeepOriginal => '附件保存原图';

  @override
  String get attachmentKeepOriginalDesc => '保留原图，增加存储和同步流量';

  @override
  String get transactionCopyAction => '复制为新交易';

  @override
  String get transactionCopyUnavailable => '无法复制这笔交易，请检查账本和访问权限。';

  @override
  String get aiChatGenericFailure => '抱歉,处理失败,请重试';

  @override
  String get aiChatRecordSuccessOne => '✅ 记账成功';

  @override
  String aiChatRecordSuccessMany(int count) {
    return '✅ 已记账 $count 笔';
  }

  @override
  String get agentEmptyFinalReply => '已完成。';

  @override
  String creditCardReminderDueSoonTitle(String accountName) {
    return '$accountName还款日即将到来';
  }

  @override
  String creditCardReminderDueBody(int paymentDueDay) {
    return '还款日为每月$paymentDueDay日，请及时还款';
  }

  @override
  String get reminderBackupChannelName => '记账提醒备用';

  @override
  String get reminderBackupChannelDescription => '记账提醒备用通道';

  @override
  String get autoBillingChannelName => '截图识别';

  @override
  String get autoBillingChannelDescription => '截图自动识别通知';

  @override
  String get appLinkOpenVoiceBilling => '打开语音记账';

  @override
  String get appLinkOpenImageBilling => '打开图片记账';

  @override
  String get appLinkOpenCameraBilling => '打开拍照记账';

  @override
  String get appLinkOpenAiAssistant => '打开AI小助手';

  @override
  String get appLinkOpenManualBilling => '打开手动记账';

  @override
  String get appLinkNoTargetPage => '未提供目标页面';

  @override
  String appLinkOpenPage(String page) {
    return '打开页面: $page';
  }

  @override
  String appLinkUnknownAction(String action) {
    return '未知的操作: $action';
  }

  @override
  String get appLinkNoLedger => '请先选择账本';

  @override
  String get appLinkMissingAmount => '未记账:请填写有效金额';

  @override
  String get appLinkMissingCategory => '未记账:请指定分类';

  @override
  String appLinkCategoryNotFound(String name) {
    return '未记账:分类「$name」不存在';
  }

  @override
  String get appLinkTypeIncome => '收入';

  @override
  String get appLinkTypeExpense => '支出';

  @override
  String get appLinkTypeTransfer => '转账';

  @override
  String appLinkRecorded(String type, String amount) {
    return '已记录 $type $amount 元';
  }

  @override
  String get appLinkRecordSuccess => '记账成功';

  @override
  String appLinkParamError(String message) {
    return '参数错误: $message';
  }

  @override
  String appLinkRecordFailed(String error) {
    return '记账失败: $error';
  }

  @override
  String get appLinkTextDone => '文本处理完成';

  @override
  String appLinkTextFailed(String error) {
    return '文本记账失败: $error';
  }

  @override
  String get appLinkNoText => '未提供文本内容';

  @override
  String orphanBudgetTitle(String id) {
    return '预算 #$id';
  }

  @override
  String orphanBudgetNoLedger(String type, String amount, String id) {
    return '$type · ¥$amount · 账本已删 (ledgerId=$id)';
  }

  @override
  String orphanAttachmentRowTitle(String id) {
    return '附件行 #$id';
  }

  @override
  String orphanAttachmentNoTx(String fileName, String id) {
    return '$fileName · 交易已删 (txId=$id)';
  }

  @override
  String orphanTagLinkTitle(String id) {
    return '标签关联 #$id';
  }

  @override
  String orphanTagLinkNoTx(String txId, String tagId) {
    return '交易已删 (txId=$txId, tagId=$tagId)';
  }

  @override
  String orphanTagLinkNoTag(String txId, String tagId) {
    return '标签已删 (txId=$txId, tagId=$tagId)';
  }

  @override
  String orphanTxTitle(String id) {
    return '交易 #$id';
  }

  @override
  String orphanTxNoMissing(String type, String amount, String missing) {
    return '$type · ¥$amount · $missing 已删';
  }

  @override
  String orphanTxNoCategory(String type, String amount, String id) {
    return '$type · ¥$amount · 分类已删 (categoryId=$id)';
  }

  @override
  String orphanSubcategoryTitle(String name, String id) {
    return '二级分类「$name」#$id';
  }

  @override
  String orphanSubcategoryNoParent(String kind, String id) {
    return '$kind · 父分类已删 (parentId=$id)';
  }

  @override
  String orphanBudgetNoCategory(String type, String amount, String id) {
    return '$type · ¥$amount · 分类已删 (categoryId=$id)';
  }

  @override
  String orphanSharedSubcategoryTitle(String name) {
    return '共享二级分类「$name」';
  }

  @override
  String orphanSharedSubcategoryNoParent(String id) {
    return '父分类已删 (parentSyncId=$id)';
  }

  @override
  String get orphanSharedTagOverrideTitle => '共享标签 override';

  @override
  String orphanSharedTagNoTx(String txId, String tagId) {
    return '交易已删 (txSyncId=$txId, tagSyncId=$tagId)';
  }

  @override
  String get orphanFileNoRef => '附件文件无 DB 引用';

  @override
  String get orphanCustomIconNoRef => '分类自定义图标无 DB 引用';

  @override
  String get orphanSharedIconNoRef => '共享分类图标缓存无 DB 引用';

  @override
  String orphanSyncChangeTitle(String id) {
    return '同步变更 #$id';
  }

  @override
  String orphanSyncChangeNoEntity(String entityType, String action, String id) {
    return '$entityType · $action · 实体已删 (syncId=$id)';
  }

  @override
  String get customIconFileMissing => '图片文件不存在';

  @override
  String get customIconFileTooLarge => '图片文件过大，最大支持 5MB';

  @override
  String get customIconUnsupportedFormat => '不支持的图片格式';

  @override
  String get customIconCompressFailed => '图片压缩失败';

  @override
  String customIconSaveFailed(String error) {
    return '保存图标失败: $error';
  }

  @override
  String get sharePosterAppText => 'BeeCount - 蜜蜂记账';

  @override
  String get sharePosterDefaultLedgerName => '默认账本';

  @override
  String get aiProviderNotConfiguredText => '未配置文本对话服务商';

  @override
  String aiProviderMissingTextModelFor(String name) {
    return '服务商 $name 未配置文本模型';
  }

  @override
  String get aiProviderNotConfiguredTextUsable => '未配置可用的文本对话服务商';

  @override
  String get aiProviderNotConfiguredVision => '未配置图片理解服务商';

  @override
  String get aiProviderNotConfiguredSpeech => '未配置语音转文字服务商';

  @override
  String get aiProviderNoVisionModel => '未配置视觉模型';

  @override
  String get aiProviderNoSpeechModel => '未配置语音模型';

  @override
  String get aiProviderEmptyResponse => 'API返回空响应';

  @override
  String get xlsxEmptyFile => 'Excel 文件为空或无法读取';

  @override
  String get xlsxEmptySheet => '工作表为空';

  @override
  String xlsxParseFailed(String error) {
    return '解析 Excel 文件失败: $error';
  }

  @override
  String rateFetchAllSourcesFailed(String errors) {
    return '全部源失败: $errors';
  }

  @override
  String rateFetchSourcePayloadInvalid(String source) {
    return '汇率源 $source 返回格式异常';
  }

  @override
  String donationPurchaseFailedWith(String error) {
    return '购买失败: $error';
  }

  @override
  String get donationPurchaseRequestFailed => '购买请求失败';

  @override
  String get donationUnknownError => '未知错误';

  @override
  String get donationVerificationFailed => '购买验证失败';

  @override
  String donationRestoreFailed(String error) {
    return '恢复购买失败: $error';
  }

  @override
  String get updateDownloadDone => '完成';

  @override
  String get attachmentArchiveMissing => '归档文件不存在';

  @override
  String get attachmentArchiveInvalidFormat => '归档格式错误：缺少 metadata.json';

  @override
  String get categoryPackageCompressFailed => '压缩失败';

  @override
  String get categoryPackageFileMissing => '文件不存在';

  @override
  String get categoryPackageMissingYaml => '无效的分类包：缺少 categories.yaml';

  @override
  String get categoryPackageInvalidFormat => '无效的配置文件格式';

  @override
  String get configExportInvalidYaml => '无效的YAML格式';

  @override
  String get configExportTransferCategoryMissing => '转账分类不存在';

  @override
  String configExportFileMissing(String path) {
    return '文件不存在: $path';
  }

  @override
  String ledgerTargetIdExists(String id) {
    return '目标账本ID已存在: $id';
  }

  @override
  String get ledgerMissing => '账本不存在';

  @override
  String get sharedLedgerBalanceRestricted => '共享账本成员不能修改账户余额';

  @override
  String get accountMissing => '账户不存在';

  @override
  String get syncCloudUnavailable => '云服务不可用，请检查配置或登录状态';

  @override
  String syncHealthLedgerMissing(String id) {
    return '本地找不到 ledger=$id';
  }

  @override
  String get logExportTitle => '=== BeeCount 日志导出 ===';

  @override
  String logExportTime(String time) {
    return '导出时间: $time';
  }

  @override
  String logExportCount(int count) {
    return '日志数量: $count';
  }

  @override
  String get creditCardOverpayment => '溢缴款';

  @override
  String get creditCardDebtHint => '填写当前总欠款，输入正数；没有欠款填 0。';

  @override
  String get creditCardOverpaymentHint => '填写多还后留在信用卡里的金额，输入正数。';

  @override
  String get creditCardAmountInvalid => '请输入有效金额；信用卡欠款或溢缴款请填写非负数。';

  @override
  String get creditCardReminderDueRequired => '开启提醒前，请填写还款日。';

  @override
  String get creditCardEstimateHint => '按已记流水估算，实际可用金额以银行为准。';

  @override
  String get accountAllFlows => '全部流水';

  @override
  String get accountOutflows => '支出与转出';

  @override
  String get accountInflows => '收入与转入';

  @override
  String get positiveAssetBalance => '正余额资产';

  @override
  String get negativeAssetBalanceHint => '账户负余额已从总资产扣减。';

  @override
  String get importAccountCurrencyPreview => '确认账户币种';

  @override
  String get importAccountCurrencyPreviewHint => '根据账单币种建立或复用账户；同名多币种及已有账户冲突会按币种拆分，不修改旧账户。缺失币种继承已有账户，否则使用可确定的账户币种或账本币种。';

  @override
  String get importCurrencyInvalid => '币种无效，请修正对应行：';

  @override
  String get transactionReceiptAction => '生成小票';

  @override
  String get transactionReceiptTitle => '记账小票';

  @override
  String get transactionReceiptFields => '选择小票中展示的信息';

  @override
  String get transactionReceiptLedger => '账本';

  @override
  String get transactionReceiptTags => '标签';

  @override
  String get transactionReceiptFooter => '认真记录，好好生活';

  @override
  String get transactionReceiptUnavailable => '无法生成小票，请检查这笔交易是否仍然存在。';

  @override
  String get transactionReceiptShareFailed => '分享失败，请重试。';

  @override
  String get v4RecordingMoreCategories => '更多分类';

  @override
  String get v4RecordingCategoryColumns => '快捷分类每行数量';

  @override
  String get v4RecordingCategoryColumnsFour => '4 个（默认）';

  @override
  String get v4RecordingCategoryColumnsFive => '5 个';

  @override
  String get v4RecordingCategoryColumnsScope => '在本机的收支记账页生效';

  @override
  String get v4RecordingCategorySort => '分类排序';

  @override
  String get v4RecordingCategorySortCustom => '自定义';

  @override
  String get v4RecordingCategorySortCount => '按笔数';

  @override
  String get v4RecordingCategorySortRecent => '最近使用';

  @override
  String get v4RecordingCategorySortHint => '最近使用按当前账本的账单日期排序';

  @override
  String get v4RecordingCalculationHint => '支持 + − × ÷ 四则运算';

  @override
  String v4RecordingActualAmount(String amount) {
    return '实际入账：$amount';
  }

  @override
  String get v4RecordingSaveNext => '再记一笔';

  @override
  String get v4RecordingClearAmount => '清空金额';

  @override
  String get v4RecordingSelectCategory => '请选择分类';

  @override
  String get v4RecordingSaveFailed => '保存失败，请重试';

  @override
  String get v4RecordingCategoriesFailed => '分类加载失败';

  @override
  String get v4RecordingRetry => '重试';

  @override
  String get v4RecordingDiscardTitle => '放弃本次记账？';

  @override
  String get v4RecordingDiscardMessage => '尚未保存的金额、备注和选择将被清除。';

  @override
  String get v4RateInvalid => '请输入大于 0 的有效汇率';

  @override
  String v4RecordingConvertedLabel(String currency) {
    return '折合 $currency';
  }

  @override
  String get v4CategoryToolsTitle => '分类工具';

  @override
  String get v4CategoryToolsHint => '排序、导入、分享与默认分类';

  @override
  String get v4AttachmentPending => '待保存';

  @override
  String get v4ClearSelection => '清空选择';

  @override
  String get v4HomeAllTransactions => '全部明细';

  @override
  String get v4HomeBatch => '批量';

  @override
  String get v4HomeMonthShare => '月账单分享';

  @override
  String get v4HomeBrandShow => '显示蜜蜂记账品牌';

  @override
  String get v4HomeBrandHide => '隐藏蜜蜂记账品牌';

  @override
  String get v4HomeMonthExpense => '本月支出';

  @override
  String get v4HomeMonthIncome => '本月收入';

  @override
  String get v4HomeMonthBalance => '本月结余';

  @override
  String get v4AmountsShow => '显示金额';

  @override
  String get v4AmountsHide => '隐藏金额';

  @override
  String get v4SearchTitle => '账单搜索';

  @override
  String get v4SearchRecent => '最近搜索';

  @override
  String get v4SearchClearHistory => '清除搜索历史';

  @override
  String get v4SearchInvert => '反选';

  @override
  String get v4SearchScope => '调整范围';

  @override
  String get v4SearchOriginalAmount => '原币金额';

  @override
  String get v4SearchLedgerAmount => '折算金额';

  @override
  String get v4SearchInvalidRange => '请填写有效的非负金额，并确认起止范围正确';

  @override
  String get v4SearchSetTags => '设置标签';

  @override
  String get v4SearchTagsSaved => '所选账单的标签已更新';

  @override
  String get v4SearchAll => '全部';

  @override
  String get v4SearchHint => '搜索备注、分类、金额、标签';

  @override
  String get v4SearchFilterActive => '已应用筛选';

  @override
  String v4SearchSelected(int count) {
    return '已选择 $count 笔';
  }

  @override
  String get v4DetailMonth => '本月';

  @override
  String get v4DetailYear => '本年';

  @override
  String get v4DetailCumulative => '累计';

  @override
  String get v4DetailCustom => '指定周期';

  @override
  String get v4DetailTrend => '累计金额趋势';

  @override
  String get v4DetailShare => '占比';

  @override
  String get v4DetailMissingCategory => '分类已不存在';

  @override
  String get v4DetailRecent => '近期账单';

  @override
  String get v4DetailCollapse => '收起明细';

  @override
  String v4DetailCategoryChildren(int count) {
    return '一级分类 · $count 个二级分类';
  }

  @override
  String v4DetailAmountLabel(String period, String kind) {
    return '$period$kind';
  }

  @override
  String v4DetailAllTransactions(int count) {
    return '查看全部 $count 笔';
  }

  @override
  String v4DetailRecord(String name) {
    return '记一笔 · $name';
  }

  @override
  String get v4MineCloudGroup => '云服务与同步';

  @override
  String get v4MineFeaturesGroup => '功能管理';

  @override
  String get v4MineHelpGroup => '帮助与信息';

  @override
  String get v4MineSupportGroup => '支持我们';

  @override
  String get v4ConfigImportWarning => '导入将覆盖现有配置，建议先备份当前配置。';

  @override
  String get v4CategoryPresetIcons => '预设图标';

  @override
  String get v4CategoryCommonIcons => '常用';

  @override
  String get v4CategoryImageHint => '保留图片原色与透明背景，选择后裁剪为正方形。';

  @override
  String get welcomePreferencesLater => '这些偏好之后都可以修改。';

  @override
  String get welcomeRestoreTitle => '欢迎回来。';

  @override
  String get welcomeRestoreDescription => '恢复熟悉的账本，接着记录你的日常。';

  @override
  String get welcomeReadyDescription => '放心记下日常，数据始终由你掌控。';

  @override
  String get welcomeCloudLater => '无需现在配置。进入后可在「我的 · 云服务」中开启。';

  @override
  String get welcomeSelectBackup => '选择备份文件';

  @override
  String get welcomeRestoreContinue => '导入配置并继续';

  @override
  String get welcomeRestoreLedgersAccounts => '账本与账户';

  @override
  String get welcomeRestoreCategoriesTags => '分类与标签';

  @override
  String get welcomeRestoreSettings => '应用设置与偏好';

  @override
  String get welcomeAttachmentRestoreTitle => '把回忆也带回来。';

  @override
  String get welcomeAttachmentRestoreDescription => '先恢复附件文件。导入账单 CSV 或进行云同步后，附件会关联到对应账单。';

  @override
  String get welcomeAttachmentBackupDescription => 'TAR.GZ · 票据、截图等附件';

  @override
  String get welcomeImportAttachmentsContinue => '导入附件并完成';

  @override
  String get v4QuickAddSlideHint => '长按后滑向目标，松手进入';

  @override
  String get v4AccountDetailTitle => '账户详情';

  @override
  String get v4AmountInvalid => '请输入有效金额';

  @override
  String get v4TagCategories => '关联分类';

  @override
  String get v4TagRecord => '使用此标签记一笔';

  @override
  String get v4TagDistribution => '分类分布';

  @override
  String get v4TagOriginalLedgerTotals => '按原账本金额汇总';

  @override
  String get v4TagToolsTitle => '标签工具';

  @override
  String get v4TagToolsHint => '新增、导入、默认生成与清理';

  @override
  String get v4TrendClosing => '期末金额';

  @override
  String get v4TrendOpening => '期初金额';

  @override
  String get v4TrendChange => '期间变化';

  @override
  String get v4TrendChangeRate => '变化比例';

  @override
  String get v4DataBills => '账单数据';

  @override
  String get v4DataCategories => '分类与标签';

  @override
  String get v4DataConfiguration => '应用配置与空间';

  @override
  String get v4DataAttachments => '账单附件';

  @override
  String get v4CustomIcons => '自定义图标';

  @override
  String get v4AnalyticsTrend => '收支趋势';

  @override
  String get v4AnalyticsShowRanking => '显示分类排行';

  @override
  String get v4AnalyticsShowPie => '显示分类环图';

  @override
  String get v4AnalyticsView => '统计视角';

  @override
  String get v4AnalyticsRecalculate => '补折算';

  @override
  String get aiProviderShowKey => '显示密钥';

  @override
  String get aiProviderHideKey => '隐藏密钥';

  @override
  String get aiPromptShare => '分享提示词';

  @override
  String get aiPromptPaste => '粘贴提示词';

  @override
  String get v4AIChatSend => '发送消息';

  @override
  String get v4RecurringLastGeneratedLabel => '最近生成';

  @override
  String get v4TransactionDetailTitle => '账单详情';

  @override
  String get v4TransactionDetailSnapshot => '历史折算';

  @override
  String get v4TransactionDetailSnapshotRate => '记账时汇率';

  @override
  String v4DetailConvertedScope(String currency) {
    return '已按当前账本币种 $currency 汇总';
  }

  @override
  String v4DetailMissingConversion(int count, String currencies) {
    return '$count 笔未折算 · $currencies，暂不显示汇总金额';
  }

  @override
  String v4DetailRateDate(String date) {
    return '汇率日期 $date';
  }

  @override
  String v4DetailRatesStale(String date) {
    return '汇率已超过 7 天 · $date';
  }

  @override
  String get v4ShareCardTitle => '分享卡片';

  @override
  String get v4ShareCardProfile => '我的档案';

  @override
  String get v4InsightsCategoryShare => '分类占比';

  @override
  String get v4InsightsShareHint => '点选分类，查看它在总额中的占比';

  @override
  String get v4InsightsTapBar => '点柱形，查看对应收支';

  @override
  String get v4InsightsAverageTitle => '平均值怎么算';

  @override
  String get v4InsightsAverageDays => '按本周期截至今天已发生的天数计算，没有记账的日期也计入；不包含未来日期。';

  @override
  String get v4InsightsAverageMonths => '按本年度截至今天已发生的月份计算，没有记账的月份也计入；不包含未来月份。';

  @override
  String get v4InsightsAverageYears => '按账本记录跨越的年份计算，没有记账的年份也计入；不包含未来年份。';

  @override
  String get v4InsightsDaysUnit => '天';

  @override
  String get v4InsightsMonthsUnit => '个月';

  @override
  String get v4InsightsYearsUnit => '年';

  @override
  String get v4InsightsBalanceComposition => '收支构成';

  @override
  String get v4InsightsBalanceEquation => '结余 = 收入 − 支出';

  @override
  String get v4InsightsPreviousPeriod => '上一期';

  @override
  String get v4InsightsNextPeriod => '下一期';

  @override
  String get v4InsightsOtherCategories => '其他分类';

  @override
  String get v4InsightsSortedByAmount => '按金额排序';

  @override
  String get v4InsightsNoData => '换个统计周期，或点上方 Tab 切换收支视角。';

  @override
  String v4InsightsTrendTitle(String type) {
    return '$type趋势';
  }

  @override
  String v4InsightsAmountUnit(String currency) {
    return '单位：$currency';
  }

  @override
  String get v4InsightsCollapseCategories => '收起分类';

  @override
  String v4InsightsAllCategories(int count) {
    return '全部 $count 个分类';
  }

  @override
  String get v4AssetsAllAccounts => '全部账户';

  @override
  String get v4AssetsByCurrency => '按币种查看';

  @override
  String get v4AssetsUnifiedConversion => '统一折算';

  @override
  String get v4AssetsCurrencyView => '金额显示方式';

  @override
  String get v4AssetsHiddenIncluded => '隐藏账户仍计入净资产';

  @override
  String v4AssetsIncludesHidden(int count) {
    return '含 $count 个隐藏账户';
  }

  @override
  String get v4AssetsOrder => '账户排序';

  @override
  String get v4AssetsOrderHint => '在同一账户类型内调整顺序，不改变余额。';

  @override
  String get v4AssetsSeparateCurrencyHint => '分别查看各币种，不混合相加。';

  @override
  String get v4AssetsOriginal => '原币';

  @override
  String get v4AssetsDefaultExpense => '默认支出';

  @override
  String get v4AssetsDefaultIncome => '默认收入';

  @override
  String get v4AssetsTrend => '趋势';

  @override
  String get v4AssetsComposition => '构成';

  @override
  String get v4TransactionRowFieldsTitle => '完整账单字段';

  @override
  String v4TransactionRowMoreFields(int count) {
    return '更多$count项';
  }

  @override
  String get v4TransactionRowReadOnly => '只读';

  @override
  String get v4TransactionRowAccess => '访问状态';

  @override
  String get v4SharePosterProfileEyebrow => '这是我的记账日常';

  @override
  String get v4SharePosterDayCaption => '天，把生活认真记下。';

  @override
  String get v4SharePosterProfileJourney => '把记录，变成一个小习惯。';

  @override
  String get v4SharePosterPromoInvite => '一起，把日子记下来。';

  @override
  String get v4SharePosterOpenSourceBody => '数据由你掌握，代码向你开放。\n和社区一起，让记账保持简单。';

  @override
  String get v4SharePosterOpenSourceAction => '了解开源';

  @override
  String get v4SharePosterRecommend => '推荐给朋友';

  @override
  String get v4SharePosterTopIncome => 'TOP 3 收入';

  @override
  String get v4SharePosterAverageRecords => '日均记账';

  @override
  String get v4ResourceParent => '上级';

  @override
  String get v4AccountNetWorthLabel => '计入净资产';

  @override
  String get v4AccountIncluded => '已计入';

  @override
  String get v4AccountLinkedBooks => '关联账本';

  @override
  String get v4AccountCashflow => '账户收支';

  @override
  String get v4AccountNetIncome => '收支差额';

  @override
  String get v4AccountStatsExcludeTransfers => '转账不计入收支';

  @override
  String get v4AccountBalanceRangeNote => '当前余额不随时间范围改变。';

  @override
  String get v4AccountNoTrend => '当前范围暂无历史记录';

  @override
  String get v4AccountNoPeer => '请先添加另一个同币种账户，再进行转账。';

  @override
  String get v4AccountActions => '账户操作';

  @override
  String get v4DetailAllTime => '全部时间';

  @override
  String v4AccountLedgerCount(int count) {
    return '$count 个账本';
  }

  @override
  String get appearanceCardMaterial => '皮肤卡片材质';

  @override
  String get appearanceCardMaterialDescription => '调整皮肤上卡片的透明度和磨砂。列表行共用外层卡片，底部导航保持清晰。';

  @override
  String get appearanceCardTransparency => '卡片透明度';

  @override
  String get appearanceCardOpaque => '不透明';

  @override
  String get appearanceCardTransparent => '更透明';

  @override
  String get appearanceCardBlur => '磨砂强度';

  @override
  String get appearanceCardBlurOff => '关闭';

  @override
  String get appearanceCardBlurStrong => '更强';

  @override
  String get appearanceCardMaterialReset => '恢复默认材质';

  @override
  String get appearanceCardMaterialPreview => '即时预览';

  @override
  String get appearanceCardMaterialPreviewBody => '卡片文字与图标保持清晰';

  @override
  String appearanceCardMaterialSummary(int transparency, int blur) {
    return '透明度 $transparency% · 磨砂 $blur';
  }

  @override
  String get aboutBrandStatement => '记下生活，也把数据留给自己。';

  @override
  String get aboutHelpSupport => '帮助与支持';

  @override
  String get aboutProductDetails => '了解这款产品';

  @override
  String get v4HomeBudgetAvailable => '预算可用';

  @override
  String get v4HomeUseCompactSummary => '切换为紧凑汇总';

  @override
  String get v4HomeUseStandardSummary => '切换为完整汇总';

  @override
  String get v4HomeSummaryStyle => '汇总样式';

  @override
  String get v4HomeSummaryFull => '完整';

  @override
  String get v4HomeSummaryCompact => '精简';

  @override
  String get v4HomeSummarySliding => '滑动';

  @override
  String v4HomeSummaryStyleOption(String style) {
    return '$style汇总';
  }

  @override
  String get v4HomeSummaryFullDescription => '突出支出，显示收入、结余和预算';

  @override
  String get v4HomeSummaryCompactDescription => '预算环与支出、收入、结余同屏';

  @override
  String get v4HomeSummarySlidingDescription => '固定预算环，横滑查看收支与结余';

  @override
  String get v4HomeBudgetExceeded => '超支';

  @override
  String get recordingProgressSaving => '正在记账';

  @override
  String get recordingProgressRecognizing => '正在识别账单';

  @override
  String get recordingProgressRecognizingDetail => '整理金额、分类与备注';

  @override
  String get recordingProgressSavingDetail => '正在保存本次识别的记录';

  @override
  String get recordingProgressSlow => '这次处理时间稍长，仍在继续处理。';

  @override
  String get v4RecurringNotGeneratedYet => '尚未生成';

  @override
  String v4RecurringNextToday(String date) {
    return '下次 $date · 今天';
  }

  @override
  String v4RecurringNextTomorrow(String date) {
    return '下次 $date · 明天';
  }

  @override
  String v4RecurringNextInDays(String date, int days) {
    return '下次 $date · $days天后';
  }

  @override
  String get v4RecurringStatusPaused => '已暂停';

  @override
  String get v4RecurringStatusCompleted => '已完结';

  @override
  String get v4RecurringStatusBlocked => '等待账户恢复';

  @override
  String v4RecurringAccountHiddenWarning(String account) {
    return '关联账户「$account」已隐藏，暂停自动记账';
  }

  @override
  String v4RecurringToAccountHiddenWarning(String account) {
    return '转入账户「$account」已隐藏，暂停自动记账';
  }

  @override
  String get v4RecurringAccountMissingWarning => '关联账户不存在，请重新选择账户';

  @override
  String v4RecurringMonthlyOnDay(String freq, int day) {
    return '$freq $day 日';
  }

  @override
  String v4RecurringWithAnchor(String freq, String anchor) {
    return '$freq · $anchor';
  }

  @override
  String get v4RecurringPreviewTitle => '接下来的记账日期';

  @override
  String v4RecurringPreviewCount(int count) {
    return '接下来 $count 次';
  }

  @override
  String get v4RecurringPreviewEmptyEnded => '已超过结束日期，后续不再产生新的记账排期。';

  @override
  String get v4RecurringPreviewPausedHint => '当前规则处于已暂停状态，开启后将按周期恢复自动记账。';

  @override
  String get v4RecurringPreviewDueToday => '今天 · 保存后立即生成';

  @override
  String get v4RecurringPreviewPendingCatchUp => '待补记 · 保存后立即生成';

  @override
  String get v4RecurringPreviewTomorrow => '明天';

  @override
  String v4RecurringPreviewInDays(int days) {
    return '$days天后';
  }

  @override
  String v4RecurringPreviewMonthEndTag(String when) {
    return '$when · 月末对齐';
  }

  @override
  String v4RecurringPreviewPreservedNote(String date) {
    return '已保留上次进度（$date），修改金额或备注不会重复生成当期账单。';
  }

  @override
  String v4RecurringPreviewMonthEndNote(int day) {
    return '月末对齐：遇到天数不足的月份，自动在该月最后一天记账，次月恢复 $day 日。';
  }

  @override
  String get v4RecurringAccountHiddenBadge => '（已隐藏）';

  @override
  String get v4RecurringAmountExpense => '每次支出';

  @override
  String get v4RecurringAmountIncome => '每次收入';

  @override
  String get v4RecurringAmountTransfer => '每次转账';

  @override
  String get v4RecurringAutomatic => '自动记账';

  @override
  String v4RecurringNextCaption(String when) {
    return '下次记账 · $when';
  }

  @override
  String get v4RecurringUsageSummary => '打开或回到 App 时，自动补记到期账单。点击卡片可编辑规则。';

  @override
  String get fullDataExportTitle => '导出全部数据';

  @override
  String get fullDataExportSubtitle => '所有账本、图片附件和配置 · ZIP';

  @override
  String get fullDataExportDescription => '将此设备上的所有账本打包成一个 ZIP。解压后可按账本名称浏览账单 CSV 和图片附件。';

  @override
  String get fullDataExportLedgers => '所有账本与账单';

  @override
  String get fullDataExportAttachments => '图片附件';

  @override
  String get fullDataExportConfiguration => '账户、分类、标签与其他配置';

  @override
  String get fullDataExportPrivacy => 'ZIP 包含个人记账数据，请妥善保管。';

  @override
  String get fullDataExportGenerate => '生成 ZIP';

  @override
  String get fullDataExportGenerating => '正在生成 ZIP…';

  @override
  String fullDataExportReady(int ledgers, int attachments) {
    return 'ZIP 已生成 · $ledgers 个账本 · $attachments 个图片文件';
  }

  @override
  String fullDataExportMissing(int count) {
    return '$count 项文件未能加入。缺失项见 missing_files.csv。';
  }

  @override
  String get fullDataExportShare => '保存或分享 ZIP';

  @override
  String get fullDataExportAgain => '重新生成';

  @override
  String get fullDataExportError => '生成 ZIP 失败。请检查可用存储空间后重试。';

  @override
  String get fullDataExportShareError => '无法打开系统分享，请重试。';

  @override
  String get transactionMoveAction => '移到账本';

  @override
  String get transactionMoveChooseLedger => '选择目标账本';

  @override
  String get transactionMoveNoTarget => '需要另一个本位币相同的个人账本。';

  @override
  String get transactionMoveConfirmTitle => '确认移动';

  @override
  String transactionMoveConfirmMessage(int count, String source, String target) {
    return '将 $count 笔账单从「$source」移动到「$target」。';
  }

  @override
  String get transactionMoveCommit => '移动';

  @override
  String get transactionMoveWorking => '正在移动账单';

  @override
  String transactionMoveDone(int count) {
    return '已移动 $count 笔账单';
  }

  @override
  String get transactionMoveChanged => '账本或所选账单已变更，请刷新后重新选择。';

  @override
  String get transactionMoveUnsynced => '请先同步两个账本及附件，再移动账单。';

  @override
  String get transactionMovePending => '等待云端确认。联网后将继续恢复。';

  @override
  String get transactionMoveFailed => '移动账单失败，请检查连接后重试。';

  @override
  String get cloudRecurringOwner => '由 Cloud 按期入账';

  @override
  String get cloudRecurringPausedService => 'Cloud 自动记账已停用，请检查服务器设置。';

  @override
  String get cloudRecurringPending => '本机周期账单';

  @override
  String get cloudRecurringWaiting => '等待同步';

  @override
  String get cloudRecurringReview => '核对';

  @override
  String get cloudRecurringSimilar => 'Cloud 有相似账单，请选择关联或分别保留。';

  @override
  String get cloudRecurringInvalid => '请核对关联的分类、账户和记账日期。';

  @override
  String get cloudRecurringAdopt => '交给 Cloud';

  @override
  String get cloudRecurringCreateSeparate => '创建独立的云规则';

  @override
  String get cloudRecurringLink => '选择同一笔已有规则，或创建独立的云规则。';

  @override
  String get cloudRecurringConflict => '规则已在其他设备更新或正在入账，请核对最新版本。';

  @override
  String get cloudRecurringUpgrade => '当前 Cloud 无法读取此账本的周期规则。请确认账本已同步，并将服务器升级到支持周期规则的版本。';

  @override
  String get cloudRecurringCached => '离线 · 显示上次同步的规则，Cloud 仍按已确认规则执行。';

  @override
  String get cloudRecurringDraft => '本机草稿，待提交';

  @override
  String get cloudRecurringSaveDraft => '保存草稿';

  @override
  String get cloudRecurringName => '规则名称';

  @override
  String get cloudRecurringZone => '规则时区';

  @override
  String get cloudRecurringConfirm => '确认这些记账日期后保存到 Cloud。';

  @override
  String get cloudRecurringDistinct => '确认这是另一笔独立的周期账单';

  @override
  String get cloudRecurringConflictDraft => '采用最新规则后重新编辑';

  @override
  String get cloudRecurringManualReview => '这笔本机流水有修改或附件，请先在明细中核对两笔记录，再处理重复项。';

  @override
  String get cloudRecurringDeletedHistory => '部分期次的云端流水已删除。确认后将移除这些流水的本机副本。';

  @override
  String get cloudRecurringKeepCloud => '以下期次已有流水。确认后保留已入账的一笔，移除本机尚未上传的重复副本。';

  @override
  String get cloudRecurringDraftChanges => '草稿中修改的字段';

  @override
  String get cloudRecurringWeekDay => '每周星期几';

  @override
  String get cloudRecurringYearMonth => '每年第几月';

  @override
  String get cloudRecurringSyncFirst => '请先完成账本同步再交接。';

  @override
  String get aiChatNavigation => '对话操作';

  @override
  String get aiChatNew => '新对话';

  @override
  String get aiChatHistory => '历史对话';

  @override
  String get aiChatNoHistory => '这个账本还没有历史对话。';

  @override
  String get aiChatPermissionsDepth => '权限与执行深度';

  @override
  String get aiChatClearCurrent => '清空这段对话';

  @override
  String get aiChatAnswerActions => '回答操作';

  @override
  String get aiChatCopyAnswer => '复制回答';

  @override
  String get aiChatAskAgain => '再问一次';

  @override
  String get aiChatRepeatQuery => '按相同条件重新查询';

  @override
  String aiChatCheckedCount(int count) {
    return '已查账 $count 项';
  }

  @override
  String get aiChatQueryProcess => '执行过程';

  @override
  String get aiChatWriteAccess => '记账授权';

  @override
  String get aiChatWriteQuestion => '把这笔写入账本？';

  @override
  String get aiChatConfirmWrite => '确认记账';

  @override
  String get aiChatWriteCancelled => '已取消，这笔没有记入账本。';

  @override
  String get aiChatInterrupted => '回答中断';

  @override
  String get aiChatStopped => '已停止回答';

  @override
  String get aiChatHiddenMessage => '隐私模式已隐藏消息内容';

  @override
  String get aiChatReceiptView => '查看这笔账单';

  @override
  String get aiChatReplyDetails => '展开完整回答';

  @override
  String get agentAnswerIncomeExpense => '收支结余';

  @override
  String agentAnswerMonthBalance(String month) {
    return '$month结余';
  }

  @override
  String get agentAnswerAccountBreakdown => '分账户支出';

  @override
  String get agentAnswerLowerExpense => '比上期少支出';

  @override
  String get agentAnswerHigherExpense => '比上期多支出';

  @override
  String get agentAnswerEqualExpense => '与上期支出持平';

  @override
  String get agentAnswerUnassignedAccount => '未指定账户';

  @override
  String agentAnswerTransferNote(int count) {
    return '收支已排除 $count 笔内部转账。';
  }

  @override
  String get agentAnswerFrozenBill => '回答时的账单';

  @override
  String get agentAnswerCurrentBill => '查看当前账单';

  @override
  String get agentAnswerBillChanged => '这笔账单在回答后有修改。';

  @override
  String get agentAnswerBillGone => '原账单已不在此账本，这里保留回答时的记录。';

  @override
  String get agentAnswerCurrentAmount => '当前金额';

  @override
  String get agentAnswerCurrentAccount => '当前账户';

  @override
  String get agentAnswerLegacyEvidence => '这条旧回复仅保存了查询条件，可按这些条件查看当前账单。';

  @override
  String get agentAnswerLookupCurrent => '查询当前账单';

  @override
  String get agentAnswerCurrentResults => '按原条件查到的当前账单';

  @override
  String get agentAnswerSnapshotUnavailable => '无法读取回答时保存的明细。';

  @override
  String get aiChatStartTitle => '想从哪笔账聊起？';

  @override
  String get aiChatStartExpense => '本期累计支出';

  @override
  String aiChatStartExpenseCount(int count) {
    return '$count 笔支出';
  }

  @override
  String get aiChatStartTrend => '支出走势';

  @override
  String get aiChatStartReview => '复盘这段收支';

  @override
  String aiChatStartReviewPrompt(String start, String end) {
    return '请复盘这个账本从 $start 到 $end 的收支（含首尾两天）。';
  }

  @override
  String get aiChatStartTopics => '也可以这样问';

  @override
  String get aiChatStartFood => '餐饮主要花在哪些账户？';

  @override
  String aiChatStartFoodPrompt(String start, String end) {
    return '从 $start 到 $end（含首尾两天），餐饮主要花在哪些账户？分别花了多少？';
  }

  @override
  String get aiChatStartCompare => '比上期同期多花了多少？';

  @override
  String aiChatStartComparePrompt(String start, String end) {
    return '请比较这个账本从 $start 到 $end（含首尾两天）和上个账期同期的支出。';
  }

  @override
  String get aiChatStartShopping => '这段时间购物花了多少？';

  @override
  String aiChatStartShoppingPrompt(String start, String end) {
    return '从 $start 到 $end（含首尾两天），购物一共花了多少？';
  }

  @override
  String get aiChatStartRecord => '记一笔午餐';

  @override
  String get aiChatStartRecordDraft => '记一笔午餐，金额是';

  @override
  String get aiChatStartNoBills => '从第一笔开始';

  @override
  String get aiChatStartNoBillsDetail => '这个账本还没有流水。告诉我金额和用途，确认后就能记下第一笔。';

  @override
  String get aiChatStartNoModel => '先选一个文本模型';

  @override
  String get aiChatStartNoModelDetail => '连接文本服务后，AI 助手就能理解你的问题并调用账本工具。';

  @override
  String get aiChatStartModelSettings => '打开 AI 服务设置';

  @override
  String get aiChatStartLoadError => '账本概览未能加载';

  @override
  String get aiChatStartLoading => '正在读取账本…';

  @override
  String get aiChatStartQuickActions => '快捷操作';

  @override
  String get aiChatComposerHint => '问账本，或记一笔…';

  @override
  String get aiChatRetryAnswer => '重试';

  @override
  String get aiChatPreviousPeriod => '上个月呢？';

  @override
  String get aiChatDiningAccounts => '餐饮按账户看';

  @override
  String agentAnswerSnapshotLimit(int saved, int total) {
    return '共匹配 $total 笔，已保存回答时最近 $saved 笔的明细。';
  }

  @override
  String get aiChatComposerUnconfigured => '配置文本模型后可提问';

  @override
  String get aiChatAssistantName => 'AI 助手';

  @override
  String skinCollectionCount(int count) {
    return '$count 款合集';
  }

  @override
  String skinOwnedCollectionCount(int count) {
    return '已购 · $count 款';
  }

  @override
  String skinUnlockPack(int count, String price) {
    return '解锁 $count 款 · $price';
  }

  @override
  String skinRestoreOwned(String names) {
    return '已恢复购买，可用合集为「$names」。';
  }

  @override
  String skinRestoreMissingPack(String name) {
    return '未找到「$name」的购买记录。请用购买时的 Apple 账户重新查询。';
  }

  @override
  String get skinRedeemDetails => '在 App Store 的系统面板输入赠送码，可解锁该码对应的皮肤合集。';

  @override
  String get skinPreviewExpand => '全屏试穿';

  @override
  String get skinPreviewLedger => '示例账本';

  @override
  String get skinPreviewLight => '浅色';

  @override
  String get skinPreviewDark => '深色';

  @override
  String get skinPreviewLunch => '午餐';

  @override
  String get skinPreviewMetro => '地铁';

  @override
  String get skinPreviewCoffee => '咖啡';

  @override
  String get skinPreviewIncome => '兼职收入';

  @override
  String get cloudVersionRecommendCloudTitle => '建议升级 BeeCount Cloud';

  @override
  String get cloudVersionRequireCloudTitle => '请先升级 BeeCount Cloud';

  @override
  String get cloudVersionRecommendAppTitle => '建议更新 BeeCount App';

  @override
  String get cloudVersionRequireAppTitle => '请先更新 BeeCount App';

  @override
  String get cloudVersionHomePauseCloudTitle => '云同步已暂停 · 请升级 Cloud';

  @override
  String get cloudVersionHomePauseAppTitle => '云同步已暂停 · 请更新 App';

  @override
  String cloudVersionRecommendCloudDesc(String target) {
    return '当前 Cloud 低于本版 App 推荐版本（v$target+），部分新功能或同步体验可能不可用，建议升级服务端。';
  }

  @override
  String cloudVersionRequireCloudDesc(String target) {
    return '当前 Cloud 低于最低要求（v$target+），为避免同步异常已暂停云同步。本地记账不受影响，升级服务端后点击重新检测即可恢复。';
  }

  @override
  String cloudVersionRecommendAppDesc(String target) {
    return '服务端已升级到较新版本，建议更新 App 至 v$target+ 以获得完整配套体验。';
  }

  @override
  String cloudVersionRequireAppDesc(String server, String target) {
    return '服务端 Cloud v$server 要求 App v$target+，当前已暂停云同步。本地记账不受影响，更新 App 后即可恢复。';
  }

  @override
  String cloudVersionHomeRecommendCloudDesc(String server, String target) {
    return '当前服务端为 v$server，升级至 v$target+ 可匹配新版 App。';
  }

  @override
  String cloudVersionHomePauseCloudDesc(String server, String target) {
    return '当前 Cloud v$server 低于最低要求 v$target。本地记账不受影响，升级后将自动恢复同步。';
  }

  @override
  String cloudVersionHomeRecommendAppDesc(String server, String target) {
    return '服务端已升级至 v$server，建议更新 App 至 v$target+。';
  }

  @override
  String cloudVersionHomePauseAppDesc(String server, String target) {
    return '服务端 Cloud v$server 需要 App v$target+。本地记账不受影响，更新后将自动恢复同步。';
  }

  @override
  String cloudVersionChipMinCloud(String version) {
    return '最低 Cloud v$version+';
  }

  @override
  String cloudVersionChipRecCloud(String version) {
    return '推荐 Cloud v$version+';
  }

  @override
  String cloudVersionChipMinApp(String version) {
    return '最低 App v$version+';
  }

  @override
  String cloudVersionChipRecApp(String version) {
    return '推荐 App v$version+';
  }

  @override
  String get cloudVersionRecheckAction => '重新检测';

  @override
  String get cloudVersionUpgradeGuideAction => '查看升级说明';

  @override
  String get cloudVersionGoUpdateAction => '前往更新';

  @override
  String get cloudVersionViewAction => '去查看';

  @override
  String get cloudVersionDismissAction => '知道了';

  @override
  String get cloudVersionUseOfflineAction => '先离线记账';

  @override
  String get cloudVersionBadgeRecommend => '建议升级';

  @override
  String get cloudVersionBadgeOutdated => '版本过低';

  @override
  String get cloudVersionBadgeUpdateApp => '建议更新 App';

  @override
  String get cloudVersionSyncPausedCloud => '同步已暂停 · 请升级 Cloud';

  @override
  String get cloudVersionSyncPausedApp => '同步已暂停 · 请更新 App';

  @override
  String get cloudVersionMatchedShort => '版本已匹配';

  @override
  String cloudVersionRecheckMatched(String version) {
    return '已检测到 Cloud v$version，版本已匹配';
  }

  @override
  String get cloudVersionRecheckStillMismatch => '版本仍不匹配，请完成升级后再试';

  @override
  String get cloudVersionRecheckFailed => '暂时无法连接服务端，请检查网络后重试';

  @override
  String cloudTestSuccessVersionMatched(String version) {
    return '连接成功 · BeeCount Cloud v$version（与当前 App 版本已匹配）';
  }

  @override
  String cloudTestVersionRecommendCloud(String version, String target) {
    return '连接成功（BeeCount Cloud v$version），但低于推荐版本 v$target，建议先升级服务端。仍可保存并继续使用。';
  }

  @override
  String cloudTestVersionRequireCloud(String version, String target) {
    return '已连通 BeeCount Cloud v$version，但低于本版 App 最低要求 v$target。请先升级服务端再开启同步。';
  }

  @override
  String cloudTestVersionRecommendApp(String version, String target) {
    return '连接成功（BeeCount Cloud v$version），服务端推荐搭配 App v$target+，建议稍后更新应用。';
  }

  @override
  String cloudTestVersionRequireApp(String version, String target) {
    return '已连通 BeeCount Cloud v$version，但服务端最低要求 App v$target。请先更新 App 后再同步。';
  }

  @override
  String get accountsEmptyTitle => '开始管理你的资产与负债';

  @override
  String get accountsEmptyDescription => '添加常用账户后，即可自动汇总净资产、追踪余额趋势与多币种分布。';

  @override
  String get accountsEmptyAction => '添加第一个账户';

  @override
  String get headerSkinGroupCommunity => '社区荣誉典藏';

  @override
  String get headerSkinCommunityWoodblockLamp => '青灯刻木';

  @override
  String get headerSkinCommunityHoneyJar => '松间采蜜';

  @override
  String get headerSkinCommunityStarlitHive => '星野归巢';

  @override
  String get githubCommunityTitle => 'GitHub 社区';

  @override
  String get githubRateLimitUpdateHint => 'GitHub 匿名请求已达速率上限（60 次/小时）。配置只读 GitHub Token 可提升至 5,000 次/小时。';

  @override
  String get githubConfigureTokenAction => '配置 Token';

  @override
  String get githubAboutEntrySubtitleWithUpdate => '配置只读 Token 解除更新限流，并查看社区贡献与荣誉';

  @override
  String get githubAboutEntrySubtitleCommunityOnly => '关联只读 Token 查看生态项目贡献与社区荣誉';

  @override
  String get githubAboutEntryExpired => 'Token 已失效，请重新配置';

  @override
  String get githubUpdateBoostedSubtitle => '已启用 GitHub Token 加速（5,000 次/小时）';

  @override
  String get githubTokenSetupTitle => '配置个人访问令牌 (PAT)';

  @override
  String get githubTokenExpiredTitle => 'Token 已失效';

  @override
  String get githubTokenExpiredTag => '需重新配置';

  @override
  String get githubQuotaAnonTag => '匿名 60/h';

  @override
  String get githubTokenSetupDescWithUpdate => '填写零写权限（公共仓库只读）的 GitHub Token，即可解除检查更新 403 限流，并自动统计你在 BeeCount 家族全部项目的贡献与捐赠荣誉。';

  @override
  String get githubTokenSetupDescCommunityOnly => '填写零写权限（公共仓库只读）的 GitHub Token，自动统计你在 BeeCount 家族全部项目的贡献并解锁对应社区荣誉。';

  @override
  String githubTokenExpiredDesc(String token) {
    return '当前保存的令牌 $token 已过期或被撤销，请更换新令牌或清除。';
  }

  @override
  String get githubTokenInputLabel => 'GitHub Personal Access Token';

  @override
  String get githubTokenVerifyAndSave => '验证并保存';

  @override
  String get githubTokenVerifying => '正在验证…';

  @override
  String get githubTokenVerifySuccess => 'GitHub 身份已验证并保存';

  @override
  String get githubTokenCreateAction => '去生成';

  @override
  String get githubTokenSecurityNote => '零写权限只读令牌，保存在本机并在开启 BeeCount Cloud 时随个人账号多端同步，绝不写入配置导出文件或日志。';

  @override
  String get githubTokenInvalidError => 'Token 无效或已过期（HTTP 401/403），请检查后重试。';

  @override
  String get githubRateLimitedError => '当前 GitHub API 配额已用尽，请稍后再试。';

  @override
  String get githubNetworkError => '无法连接 GitHub，请检查网络环境后重试。';

  @override
  String get githubRefreshAction => '刷新数据';

  @override
  String get githubRefreshSuccess => '社区贡献与配额已更新';

  @override
  String get githubBenefitsTitle => '关联后可获得';

  @override
  String get githubBenefitQuotaTitle => '检查更新 API 速率配额';

  @override
  String get githubBenefitReposTitle => '核心仓库贡献聚合';

  @override
  String get githubBenefitReposValue => '3 个核心仓库';

  @override
  String get githubBenefitDonationTitle => '项目捐赠支持核验';

  @override
  String get githubBenefitDonationValue => '自动匹配支持者名单';

  @override
  String get githubBenefitRewardsTitle => '社区荣誉与典藏皮肤';

  @override
  String get githubBenefitRewardsValue => '光环 · 皮肤 · 落款印';

  @override
  String get githubStarredMain => '已 Star 主仓库';

  @override
  String get githubNotStarredMain => '未 Star 主仓库';

  @override
  String get githubApiQuotaLabel => 'API 速率配额（每小时重置）';

  @override
  String get githubContributionsTitle => '核心仓库贡献统计';

  @override
  String githubReposCoverage(int active, int total) {
    return '覆盖 $active / $total 个仓库';
  }

  @override
  String get githubStatCommits => 'Commits';

  @override
  String get githubStatMergedPrs => '已合并 PR';

  @override
  String get githubStatIssues => 'Issues 反馈';

  @override
  String get githubContributionsEmpty => '暂未在 BeeCount 核心 3 仓中检索到代码或 Issue 记录。';

  @override
  String get githubDonationTitle => '项目捐赠支持';

  @override
  String get githubDonationVerified => '已核验';

  @override
  String get githubDonationThanks => '感谢你的慷慨支持，每一份心意都在让蜜蜂记账走得更稳更远。';

  @override
  String get githubMaintainerHonorNote => '项目维护者特权：自动享有最高级「蜂巢共创者」荣誉与全部社区典藏奖励。';

  @override
  String githubDonationNotFound(String login) {
    return '暂未在支持者名单中匹配到 @$login。';
  }

  @override
  String get githubDonationRegisterAction => '已捐赠？前往登记';

  @override
  String get githubRewardsTitle => '社区荣誉奖励';

  @override
  String githubRewardsOpenSkins(int count) {
    return '查看典藏皮肤 ($count)';
  }

  @override
  String get githubRewardHaloTitle => '「我的」页头像光环与徽章';

  @override
  String get githubRewardHaloDesc => '在个人资料卡展示专属荣誉光环与身份胶囊';

  @override
  String get githubRewardGreetingTitle => '社区致谢副标题';

  @override
  String get githubRewardGreetingDesc => '在「我的」页替换默认标语，展示同行纪念语';

  @override
  String get githubRewardPosterChopTitle => '分享海报纸面落款印';

  @override
  String get githubRewardPosterChopDesc => '在分享卡片与年度报告右下角加盖对应身份方印';

  @override
  String get githubRewardPosterChopPreview => '导出分享卡片时落款示意';

  @override
  String get githubCurrentTokenLabel => '当前只读令牌（支持云同步）';

  @override
  String get githubUnbindAction => '解绑';

  @override
  String get githubUnbindTitle => '解除 GitHub 关联';

  @override
  String get githubUnbindMessage => '解绑后将同步清除本机与云端保存的 Token，已启用的社区典藏皮肤与荣誉装饰将自动恢复默认。';

  @override
  String get githubUnbindConfirm => '确认解绑';

  @override
  String get githubUnboundToast => '已清除 GitHub Token';

  @override
  String get githubSkinLockedHintIOS => '社区共创荣誉限定';

  @override
  String get githubSkinUnlockAction => '前往社区页解锁';

  @override
  String get githubTierCoCreator => '蜂巢共创者';

  @override
  String get githubTierCoreContributor => '核心工蜂';

  @override
  String get githubTierBuilder => '筑巢者';

  @override
  String get githubTierHiveGuardian => '蜂巢守护者';

  @override
  String get githubTierGoldPatron => '黄金蜜友';

  @override
  String get githubTierSupporter => '暖心赞助者';

  @override
  String get githubTierStargazer => '社区星友';

  @override
  String githubGreetingMaintainer(String login) {
    return 'BeeCount 创建者 · @$login';
  }

  @override
  String githubGreetingCoCreator(int commits, String amount) {
    return '与蜜蜂记账共创同行 · $commits 次提交 · 已支持 ¥$amount';
  }

  @override
  String githubGreetingContributor(int commits, int prs) {
    return '感谢你的开源贡献 · $commits 次提交 · $prs 个 PR';
  }

  @override
  String githubGreetingSupporter(String tier) {
    return '感谢你的温暖支持 · $tier';
  }

  @override
  String get githubGreetingStargazer => '感谢点亮 Star · 与蜜蜂记账同行';

  @override
  String get mineProfileBindGitHub => '绑定 GitHub';

  @override
  String get mineProfileBindGitHubSubtitle => '关联开源贡献、荣誉光环与典藏皮肤';

  @override
  String get githubHonorTiersAction => '荣誉等级体系';

  @override
  String get githubHonorTiersTitle => '社区荣誉等级体系';

  @override
  String get githubHonorTiersSubtitle => '按代码贡献与项目支持双轨累计；达成后自动解锁对应头像光环、徽章、落款印与典藏皮肤。';

  @override
  String get githubHonorTierCurrentHighest => '当前 · 最高等级';

  @override
  String get githubHonorTierCurrent => '当前等级';

  @override
  String get githubHonorTierUnlocked => '已达成';

  @override
  String get githubHonorRuleStargazer => 'Star 主仓库 TNT-Likely/BeeCount';

  @override
  String get githubHonorRuleBuilder => '核心 3 仓 ≥1 次 Commit 或 ≥1 个已合并 PR（不含 Issue）';

  @override
  String get githubHonorRuleCoreContributor => '≥5 个已合并 PR / ≥20 次 Commit / 跨 ≥2 个核心仓库';

  @override
  String get githubHonorRuleSupporter => '累计支持 > ¥0（匹配支持者名单）';

  @override
  String get githubHonorRuleGoldPatron => '累计支持 ≥ ¥50';

  @override
  String get githubHonorRuleHiveGuardian => '累计支持 ≥ ¥150';

  @override
  String get githubHonorRuleCoCreator => '同时达成代码贡献 + 项目支持，或项目维护者（最高荣誉）';

  @override
  String get githubHonorRewardStargazer => '星点虚线环 · 社区星友徽章';

  @override
  String get githubHonorRewardCode => '青瓷/靛青环 · 解锁「青灯刻木」皮肤 · 筑巢落款印';

  @override
  String get githubHonorRewardDonation => '琥珀金环 · 解锁「松间采蜜」皮肤 · 暖蜜落款印';

  @override
  String get githubHonorRewardCoCreator => '双层金青皇冠环 · 解锁全部 3 套典藏皮肤 · 共创朱砂落款印';

  @override
  String get v4InsightsCustomRangeTitle => '自定义时间';

  @override
  String get v4InsightsCustomPresets => '快捷区间';

  @override
  String get v4InsightsCustomDates => '起止日期';

  @override
  String get v4InsightsCustomStartDate => '开始日期';

  @override
  String get v4InsightsCustomEndDate => '结束日期';

  @override
  String get v4InsightsCustomApply => '应用';

  @override
  String get v4InsightsPresetLast7Days => '近 7 天';

  @override
  String get v4InsightsPresetLast30Days => '近 30 天';

  @override
  String get v4InsightsPresetThisQuarter => '本季度';

  @override
  String get v4InsightsPresetLastQuarter => '上季度';

  @override
  String get v4InsightsPresetLast6Months => '近半年';

  @override
  String get v4InsightsPresetLastYear => '近一年';

  @override
  String v4InsightsCustomSpanDays(int count) {
    return '共 $count 天';
  }

  @override
  String v4InsightsCustomHintDay(int count) {
    return '已选 $count 天 · 趋势图将按天展示';
  }

  @override
  String v4InsightsCustomHintMonth(int count) {
    return '已选 $count 天 · 趋势图将自动按月聚合';
  }

  @override
  String v4InsightsCustomHintYear(int count) {
    return '已选 $count 天 · 趋势图将自动按年聚合';
  }

  @override
  String get v4InsightsCustomInvalidOrder => '开始日期不能晚于结束日期';

  @override
  String get v4InsightsCustomFutureDate => '结束日期不能晚于今天';

  @override
  String get v4InsightsBucketDay => '按天';

  @override
  String get v4InsightsBucketMonth => '按月';

  @override
  String get v4InsightsBucketYear => '按年';

  @override
  String get v4InsightsAverageCustomDays => '按自定义区间内截至今天已发生的天数计算，没有记账的日期也计入；不包含未来日期。';

  @override
  String get v4InsightsCustomPosterSubtitle => '自定义区间收支总结';

  @override
  String get pollEntryTitle => '产品投票';

  @override
  String pollEntryPendingMulti(int count) {
    return '有 $count 份调研进行中 · 期待你的声音';
  }

  @override
  String get pollEntryAllCompleted => '已完成全部调研 · 可随时查看';

  @override
  String get pollBadgeOngoing => '进行中';

  @override
  String pollBadgePendingCount(int count) {
    return '$count 项待参与';
  }

  @override
  String get pollBadgePending => '待参与';

  @override
  String get pollBadgeVoted => '已参与';

  @override
  String get pollBannerAction => '去投票';

  @override
  String pollBannerMetaMulti(int count) {
    return '官方投票 · 共 $count 份进行中';
  }

  @override
  String get pollBannerMetaLongTerm => '官方投票 · 长期开放';

  @override
  String pollBannerMetaDeadline(String date) {
    return '官方投票 · $date 截止';
  }

  @override
  String pollSheetTitle(int count) {
    return '进行中的投票 ($count)';
  }

  @override
  String get pollMetaLongTerm => '长期开放';

  @override
  String pollMetaDeadline(String date) {
    return '$date 截止';
  }

  @override
  String get pollLoadFailed => '无法加载投票页，请检查网络或使用浏览器打开';

  @override
  String get creditStatementDueTitle => '本期应还';

  @override
  String creditStatementBilledRange(String range) {
    return '$range · 已出账';
  }

  @override
  String creditStatementDatesShort(String billingDate, String dueDate) {
    return '账单日 $billingDate · 还款日 $dueDate';
  }

  @override
  String creditStatementBillDateOnly(String billingDate) {
    return '账单日 $billingDate';
  }

  @override
  String creditStatementDatesMonthly(int billingDay, int dueDay) {
    return '账单日 每月$billingDay日 · 还款日 每月$dueDay日';
  }

  @override
  String creditStatementBillingDayOnly(int billingDay) {
    return '账单日 每月$billingDay日';
  }

  @override
  String creditStatementDaysLeft(int days) {
    return '剩 $days 天';
  }

  @override
  String get creditStatementDueTodayShort => '今天还款';

  @override
  String get creditStatementPaidOff => '已还清';

  @override
  String get creditStatementDetailsShort => '明细';

  @override
  String creditStatementUnbilledHint(String amount) {
    return '未出账消费 $amount（计入下期）';
  }

  @override
  String get creditStatementNoUnbilledHint => '账单日后暂无新增未出账消费';

  @override
  String get creditStatementRuleButton => '口径';

  @override
  String get creditStatementExpandBreakdown => '查看本期明细';

  @override
  String get creditStatementCollapseBreakdown => '收起本期明细';

  @override
  String get creditStatementCarryover => '上期结转';

  @override
  String get creditStatementOpeningOverpayment => '期初溢缴款';

  @override
  String get creditStatementCycleExpense => '本期消费';

  @override
  String get creditStatementCashOutSublabel => '其中含取现 / 转出';

  @override
  String get creditStatementCashOutBadge => '单独标注';

  @override
  String get creditStatementCycleRefund => '本期退款';

  @override
  String get creditStatementCycleRepayment => '周期内还款';

  @override
  String get creditStatementTotalDue => '本期应还合计';

  @override
  String get creditStatementRuleSummaryPrefix => '归属规则：';

  @override
  String get creditStatementRuleModify => '修改';

  @override
  String get creditStatementDisclaimer => '按已记流水与设定账单日估算，账单日后的消费与还款计入下期，实际应还以银行为准。';

  @override
  String get creditStatementLoadFailed => '本期账单加载失败';

  @override
  String get creditStatementLoadFailedDetail => '总欠款不受影响，可重试读取本地账期统计。';

  @override
  String get creditBillingDayRuleTitle => '账单日当天消费归属';

  @override
  String get creditBillingDayRuleNextCycle => '计入下期（默认）';

  @override
  String get creditBillingDayRuleCurrentCycle => '计入本期';

  @override
  String get creditBillingDayRuleNextCycleShort => '账单日当天计入下期';

  @override
  String get creditBillingDayRuleCurrentCycleShort => '账单日当天计入本期';

  @override
  String get creditBillingDayRuleNeedDay => '请先选择账单日后再设置当天消费归属。';

  @override
  String creditBillingDayRuleNextCycleDesc(int day) {
    return '账单日（每月$day日）当天消费计入下一账期，符合多数银行规则。';
  }

  @override
  String creditBillingDayRuleCurrentCycleDesc(int day) {
    return '账单日（每月$day日）当天消费计入当期账单。';
  }

  @override
  String get creditDetailLimitAndAccount => '额度与账户';

  @override
  String get creditDetailAccountInfo => '账户信息';

  @override
  String creditDetailUsedPercent(String percent) {
    return '已用 $percent';
  }

  @override
  String get creditDetailTotalDebtNetWorth => '当前总欠款（计入净资产）';

  @override
  String get creditDetailOverpaymentNetWorth => '当前溢缴款（计入净资产）';

  @override
  String get creditDetailUnbilledNextCycle => '未出账消费（计入下期）';

  @override
  String get creditDetailUnbilledLabel => '未出账消费';

  @override
  String get creditDetailUnbilledNone => '暂无';

  @override
  String get creditDetailTotalDebtLabel => '当前总欠款';

  @override
  String get creditDetailCardNoteLabel => '卡片备注';

  @override
  String get creditDetailPaymentDueLabel => '还款日';

  @override
  String get creditDetailSetBillingDayPrompt => '设置账单日后可自动计算本期应还';

  @override
  String get creditDetailSetBillingDayAction => '去设置';

  @override
  String get creditDetailEstimateFootnote => '估算可用与本期应还均按已记流水计算，实际以银行为准。';

  @override
  String get creditDetailStatementFootnote => '按已记流水估算，实际应还以银行为准。';

  @override
  String get creditDetailStatementFallbackError => '本期账单计算失败，已回退展示总欠款';

  @override
  String creditDetailDatesCompact(int billingDay, int dueDay) {
    return '每月$billingDay日出账 · $dueDay日还款';
  }

  @override
  String creditDetailBillingDayCompact(int billingDay) {
    return '每月$billingDay日出账';
  }

  @override
  String get creditDetailRuleCurrentPill => '账单日计入本期';

  @override
  String creditDetailPaymentDayCountdown(int day, String countdown) {
    return '每月$day日 · $countdown';
  }

  @override
  String get creditCardBillingDayRequired => '请选择账单日';

  @override
  String get creditCardPaymentDueDayRequired => '请选择还款日';

  @override
  String get creditCardDaysSoftHint => '补充账单日与还款日，以启用本期账单与还款提醒';

  @override
  String get creditDetailBillingDayMissingTitle => '未设置账单日，本期账单未启用';

  @override
  String get creditDetailBillingDayMissingBody => '当前仅展示总欠款；补充账单日与还款日后，即可自动计算本期应还并开启还款提醒。';

  @override
  String get creditDetailPaymentDueMissingTitle => '未设置还款日，还款提醒未启用';

  @override
  String get creditDetailPaymentDueMissingBody => '补充还款日后，可显示还款倒计时并开启到期还款提醒。';

  @override
  String get creditListBillingDayMissingTag => '未设账单日 ›';

  @override
  String get creditListPaymentDueMissingTag => '未设还款日 ›';

  @override
  String categoryPickerUseParent(String name) {
    return '使用「$name」';
  }

  @override
  String get analyticsCategoryUnspecified => '未细分';

  @override
  String get categoryDetailBackToFamily => '查看全部';

  @override
  String get categoryDetailDirectOnlyHint => '仅一级直属交易';

  @override
  String get updateBannerAction => '去更新';

  @override
  String updateAvailablePill(String version) {
    return '新版本 $version';
  }

  @override
  String get agentRecordNotSaved => '这笔账未写入账本，请重试。';

  @override
  String get aiCloudConsentRequired => '请在 AI 设置中选择云端服务商并同意数据共享。';

  @override
  String get aiOnDeviceProvider => '本机';

  @override
  String aiOnDeviceModelSize(String size) {
    return '文本模型 · 约 $size';
  }

  @override
  String aiOnDeviceBaseSize(String size) {
    return '基础模型 · 约 $size';
  }

  @override
  String get aiOnDeviceBaseRemoveConfirm => '移除基础模型后，本机文本对话和图片理解会暂停使用。重新下载后可继续使用。';

  @override
  String get aiOnDeviceVisionTitle => '视觉扩展';

  @override
  String aiOnDeviceVisionSize(String size) {
    return '约 $size · 与基础模型配合使用';
  }

  @override
  String get aiOnDeviceVisionNeedsBase => '请先下载基础模型';

  @override
  String get aiOnDeviceVisionDownload => '下载视觉扩展';

  @override
  String get aiOnDeviceVisionTest => '测试图片理解';

  @override
  String get aiOnDeviceVisionTestPassed => '测试通过，本机模型已识别示例图片。';

  @override
  String get aiOnDeviceVisionRemove => '移除视觉扩展';

  @override
  String get aiOnDeviceVisionRemoveConfirm => '移除视觉扩展后，本机图片理解会暂停使用。重新下载后可继续使用。';

  @override
  String get aiOnDeviceVisionChooseHint => '在「能力绑定 → 图片理解」选择本机后，可离线识别照片中的账单。';

  @override
  String get aiOnDeviceVisionRecovery => '本机图片理解暂不可用。请在 AI 设置中检查基础模型和视觉扩展，或选择其他图片服务商。';

  @override
  String get aiOnDeviceInvalidImage => '无法读取这张图片，请换一张重试。';

  @override
  String aiOnDeviceSpeechSize(String size) {
    return '语音模型 · 约 $size';
  }

  @override
  String get aiOnDeviceSpeechDownload => '下载语音模型';

  @override
  String get aiOnDeviceSpeechTest => '测试语音转文字';

  @override
  String aiOnDeviceSpeechTestPassed(String transcript) {
    return '示例转写：$transcript';
  }

  @override
  String get aiOnDeviceSpeechRemove => '移除语音模型';

  @override
  String get aiOnDeviceSpeechRemoveConfirm => '移除后，本机语音转文字会暂停使用。重新下载后可继续使用。';

  @override
  String get aiOnDeviceSpeechChooseHint => '在「能力绑定 → 语音转文字」选择本机。将「文本对话」也选为本机，即可离线完成语音记账。';

  @override
  String get aiOnDeviceSpeechRecovery => '本机语音转文字暂不可用。请在 AI 设置中检查语音模型，或选择其他语音服务商。';

  @override
  String get aiOnDeviceInvalidAudio => '无法读取这段录音，请重新录制。';

  @override
  String get aiOnDevicePending => '待下载';

  @override
  String get aiOnDeviceDownloading => '正在下载模型';

  @override
  String get aiOnDevicePaused => '下载已暂停';

  @override
  String get aiOnDeviceVerifying => '正在校验模型文件';

  @override
  String get aiOnDeviceReady => '可使用';

  @override
  String get aiOnDeviceDownloadFailed => '下载中断，请检查网络后继续。';

  @override
  String get aiOnDeviceIntegrityFailed => '模型文件校验失败，请重新下载。';

  @override
  String get aiOnDeviceStorageFailed => '无法存取模型，请检查设备空间后重试。';

  @override
  String get aiOnDeviceDownload => '下载模型';

  @override
  String get aiOnDeviceResume => '继续下载';

  @override
  String get aiOnDevicePause => '暂停';

  @override
  String get aiOnDeviceRemove => '移除模型';

  @override
  String get aiOnDeviceRemoveConfirm => '移除模型会释放存储空间。若已选用本机，重新下载后可继续使用，也可以手动切换服务商。';

  @override
  String get aiOnDeviceTest => '测试模型';

  @override
  String get aiOnDeviceTestPassed => '测试通过，本机模型已完成示例工具调用。';

  @override
  String get aiOnDeviceDownloadHint => '安装模型后，文本对话可在离线时运行。';

  @override
  String get aiOnDeviceChooseHint => '在「能力绑定 → 文本对话」选择本机后，AI 助手会使用此模型。';

  @override
  String get aiOnDeviceUnsupported => '当前设备或 App 版本无法运行本机模型。';

  @override
  String get aiOnDeviceRecovery => '本机模型无法使用。请在 AI 设置中检查模型，或选择其他文本服务商。';

  @override
  String get aiOnDeviceContextTooLong => '这次对话超出本机模型的处理长度。请缩短问题或开启新对话。';

  @override
  String get aiOnDeviceTimedOut => '本机模型处理超时，请重试。';

  @override
  String get aiOnDeviceFailed => '本机模型未能完成这次请求，请重试。';

  @override
  String get aiOnDeviceSourceTitle => '下载源';

  @override
  String aiOnDeviceSourceRow(String source) {
    return '$source · 连不上时换下一个站点';
  }

  @override
  String get aiOnDeviceSourceAutomatic => '自动';

  @override
  String get aiOnDeviceSourceAutomaticHint => '优先使用上次连通的站点';

  @override
  String get aiOnDeviceSourceModelScope => '魔搭 ModelScope';

  @override
  String get aiOnDeviceSourceModelScopeHint => '国内网络可以直接连接';

  @override
  String get aiOnDeviceSourceHuggingFace => 'Hugging Face';

  @override
  String get aiOnDeviceSourceHuggingFaceHint => '模型原作者发布的站点';

  @override
  String aiOnDeviceConnectingSource(String source) {
    return '正在连接 $source…';
  }

  @override
  String aiOnDeviceDownloadSource(String source) {
    return '下载源: $source';
  }

  @override
  String get smartBillingGroupAiAndTasks => 'AI 与任务';

  @override
  String get smartBillingGroupExecution => '识别与入账方式';

  @override
  String get smartBillingGroupAutomation => '系统自动化触发';

  @override
  String get smartBillingGroupPreferences => '记账偏好';

  @override
  String get smartBillingGroupGuide => '使用指南';

  @override
  String get smartBillingGuideAccordionTitle => '触发方式说明';

  @override
  String get smartBillingGuideAccordionSubtitle => '长按底部「记账」可使用拍照、相册、语音记账';

  @override
  String get smartBillingBackgroundModeTitle => '后台静默执行';

  @override
  String get smartBillingBackgroundModeDesc => '选图、拍照或语音后立即返回，识别完成后通知结果';

  @override
  String get smartBillingReviewModeTitle => '识别结果先进入待确认区';

  @override
  String get smartBillingReviewModeDesc => '默认自动识别并自动记账；开启后先在任务中心核对再入账';

  @override
  String get smartBillingModeSummaryDefault => '当前生效：前台识别 · 自动入账（默认）\n提交后弹窗等待并直接写入账本；耗时较久时可点「转入后台」。';

  @override
  String get smartBillingModeSummaryBgAuto => '当前生效：后台静默执行 · 自动入账\n提交后立即返回原页，后台完成自动记账并通知；异常项留存任务中心可重试。';

  @override
  String get smartBillingModeSummaryFgReview => '当前生效：前台识别 · 先入待确认区\n识别完成后不直接写账本，统一进入任务中心待确认区核对后一键或编辑入账。';

  @override
  String get smartBillingModeSummaryBgReview => '当前生效：后台静默执行 · 待确认区核对\n提交秒返不阻塞，后台完成后首页提醒；集中核对原图/原文后一键或编辑入账。';

  @override
  String get smartBillingAiStatusEnabled => '已启用';

  @override
  String get smartBillingAiStatusDisabled => '未启用';

  @override
  String get smartBillingAutoStatusOn => '已开启';

  @override
  String get smartBillingAutoStatusOff => '未开启';

  @override
  String get aiTaskCenterTitle => 'AI 任务中心';

  @override
  String get aiTaskCenterSubtitle => '查看后台进度、待确认账单与近 7 天记录';

  @override
  String aiTaskBadgePending(int count) {
    return '$count 笔待确认';
  }

  @override
  String aiTaskBadgeRunning(int count) {
    return '$count 项识别中';
  }

  @override
  String aiTaskBadgeFailed(int count) {
    return '$count 项未完成';
  }

  @override
  String get aiTaskBadgeHistory => '近 7 天记录';

  @override
  String get aiTaskTabPending => '待确认';

  @override
  String get aiTaskTabRunning => '进行中';

  @override
  String get aiTaskTabAnomaly => '异常';

  @override
  String get aiTaskTabDone => '已处理';

  @override
  String aiTaskHomeBannerPendingTitle(int count) {
    return '$count 笔 AI 账单待确认';
  }

  @override
  String get aiTaskHomeBannerPendingDetail => '点击核对原图、语音原文与分类后入账';

  @override
  String aiTaskHomeBannerPendingWithRunning(int runningCount) {
    return '另有 $runningCount 项正在后台识别 · 核对后入账';
  }

  @override
  String aiTaskHomeBannerRunningTitle(int count) {
    return 'AI 正在后台识别（$count）';
  }

  @override
  String aiTaskHomeBannerRunningDetail(String source) {
    return '$source · 可继续浏览或记其他账';
  }

  @override
  String aiTaskHomeBannerFailedTitle(int count) {
    return '$count 项 AI 识别未完成';
  }

  @override
  String get aiTaskHomeBannerFailedDetail => '可一键重新识别或带原图手动补记';

  @override
  String get aiTaskHomeBannerGoReview => '去确认';

  @override
  String get aiTaskHomeBannerView => '查看';

  @override
  String get aiTaskSourceImage => '相册图片';

  @override
  String get aiTaskSourceCamera => '拍照记账';

  @override
  String get aiTaskSourceVoice => '语音记账';

  @override
  String get aiTaskSourceScreenshot => '自动截图';

  @override
  String get aiTaskSourceShare => '分享图片';

  @override
  String get aiTaskSourceShortcut => '快捷指令';

  @override
  String aiTaskStageQueued(int ahead) {
    return '排队等待中（前方还有 $ahead 项）';
  }

  @override
  String get aiTaskStagePreparing => '正在准备识别数据…';

  @override
  String get aiTaskStageTranscribing => '正在将语音转为文字…';

  @override
  String get aiTaskStageInferring => 'AI 正在解析账单内容…';

  @override
  String get aiTaskStageMatching => '正在匹配分类与账户…';

  @override
  String get aiTaskRunningHintReview => '完成后将放入待确认区，可安全离开当前页';

  @override
  String get aiTaskRunningHintAuto => '完成后将自动入账并通知，可安全离开当前页';

  @override
  String get aiTaskQueueSerialHint => '串行执行，保护本机内存稳定';

  @override
  String get aiTaskEvidenceImageTitle => '已暂存原始凭证图片';

  @override
  String get aiTaskEvidenceImageSubtitle => '点击放大核对原图 · 入账自动附为附件';

  @override
  String get aiTaskEvidenceImageNoAttach => '点击放大核对原图';

  @override
  String get aiTaskEvidenceVoiceSubtitle => '语音转写原文 · 核对后可直接入账';

  @override
  String get aiTaskEvidenceTextSubtitle => '快捷指令传入原文';

  @override
  String get aiTaskWarningFallbackCategory => '兜底分类';

  @override
  String get aiTaskWarningMissingAccount => '未匹配账户';

  @override
  String get aiTaskWarningMissingRate => '外币暂缺汇率（1:1 暂记）';

  @override
  String get aiTaskWarningPossibleDuplicate => '疑似重复账单';

  @override
  String get aiTaskWarningLedgerMissing => '目标账本已失效，请修改';

  @override
  String get aiTaskActionConfirm => '确认入账';

  @override
  String aiTaskActionConfirmSelected(int count) {
    return '确认勾选（$count笔）';
  }

  @override
  String get aiTaskActionConfirmAll => '全部确认入账';

  @override
  String get aiTaskActionEdit => '修改';

  @override
  String get aiTaskActionDiscard => '忽略';

  @override
  String get aiTaskActionDiscardGroup => '忽略整组';

  @override
  String get aiTaskActionCancel => '取消任务';

  @override
  String get aiTaskActionRetry => '重新识别';

  @override
  String get aiTaskActionManualBook => '手动补记';

  @override
  String get aiTaskActionDelete => '删除';

  @override
  String get aiTaskActionClearDone => '清空记录';

  @override
  String get aiTaskActionMoveToBackground => '转入后台';

  @override
  String get aiTaskActionViewOriginal => '看原图';

  @override
  String aiTaskBatchSummary(int count) {
    return '已选 $count 笔待确认';
  }

  @override
  String get aiTaskBatchSub => '确认后写入账本并同步';

  @override
  String get aiTaskConfirmAllDialogTitle => '全部确认入账？';

  @override
  String aiTaskConfirmAllDialogBody(int count) {
    return '将把当前 $count 笔待确认草稿写入对应账本并触发同步。';
  }

  @override
  String get aiTaskStatusFailedBadge => '识别失败';

  @override
  String get aiTaskStatusNoBillBadge => '未检测到账单';

  @override
  String get aiTaskStatusConfirmedBadge => '已确认入账';

  @override
  String get aiTaskStatusAutoBookedBadge => '自动入账';

  @override
  String get aiTaskStatusDiscardedBadge => '已忽略';

  @override
  String get aiTaskStatusCancelledBadge => '已取消';

  @override
  String get aiTaskNoBillReason => '未检测到有效支付账单（可能是非账单截图或录音不清）';

  @override
  String get aiTaskDoneRetentionHint => '本地保留 7 天，过期自动清理暂存文件';

  @override
  String aiTaskBookedBills(int count) {
    return '本次入账 · $count 笔';
  }

  @override
  String get aiTaskEmptyPendingTitle => '暂无待确认账单';

  @override
  String get aiTaskEmptyPendingDescReview => '新的 AI 识别完成后会出现在这里，核对后可一键入账或进完整记账页修改。';

  @override
  String get aiTaskEmptyPendingDescAuto => '当前为默认自动记账模式；如需先核对再入账，可在智能记账设置中开启待确认区。';

  @override
  String get aiTaskEmptyRunningTitle => '当前没有进行中的识别任务';

  @override
  String get aiTaskEmptyRunningDesc => '开启「后台静默执行」后，选图或语音会在这里按序执行，不阻塞前台操作。';

  @override
  String get aiTaskEmptyAnomalyTitle => '暂无异常或未识别任务';

  @override
  String get aiTaskEmptyAnomalyDesc => '后台超时、失败或未识别出账单的条目会暂存于此，方便重跑或带原图补记。';

  @override
  String get aiTaskEmptyDoneTitle => '近 7 天暂无已处理记录';

  @override
  String get aiTaskEmptyDoneDesc => '已确认入账、后台自动入账及已忽略的任务会在这里保留 7 天。';

  @override
  String get aiTaskToastQueuedReview => '已转入后台识别，完成后将放入待确认区';

  @override
  String get aiTaskToastQueuedAuto => '已转入后台识别，完成后将自动记账并通知';

  @override
  String aiTaskToastConfirmedCount(int count) {
    return '已确认入账 $count 笔';
  }

  @override
  String aiTaskToastConfirmedPartial(int confirmed, int skipped) {
    return '已确认 $confirmed 笔，跳过 $skipped 笔异常项';
  }

  @override
  String get aiTaskToastDiscarded => '已忽略并清理暂存文件';

  @override
  String get aiTaskToastRetried => '已重新加入后台识别队列';

  @override
  String get aiTaskToastRetryMediaMissing => '原始凭证文件已失效，请手动补记';

  @override
  String get aiTaskToastCancelled => '已取消该识别任务';

  @override
  String get aiTaskToastDoneCleared => '已清空历史记录';

  @override
  String aiTaskToastPendingReady(int count) {
    return 'AI 识别完成，有 $count 笔账单待确认';
  }

  @override
  String aiTaskToastAutoBooked(String amount) {
    return '后台自动记账成功：$amount';
  }

  @override
  String get aiTaskToastFailed => '后台识别未完成，可在任务中心重试';

  @override
  String aiTaskEditorBannerVoice(String text) {
    return '语音原文：$text';
  }

  @override
  String aiTaskEditorBannerImage(String source) {
    return '已关联$source原始凭证，保存后自动作为附件';
  }

  @override
  String aiTaskEditorBannerText(String text) {
    return '识别原文：$text';
  }

  @override
  String get aiTaskNotifyChannelName => 'AI 识别任务通知';

  @override
  String get aiTaskNotifyChannelDesc => '后台 AI 识别进度、待确认提醒与自动记账结果';

  @override
  String get aiTaskBgServiceTitle => '蜜蜂记账正在识别账单';

  @override
  String aiTaskBgServiceBody(int count) {
    return '后台队列剩余 $count 项任务，完成后将自动停止';
  }

  @override
  String aiTaskNotifyPendingTitle(int count) {
    return '$count 笔 AI 账单待确认';
  }

  @override
  String aiTaskNotifyPendingBody(String amount, String note) {
    return '金额 $amount · $note，点击进入任务中心核对';
  }

  @override
  String get aiTaskNotifyTapToReview => '点击打开 AI 任务中心核对并入账';

  @override
  String get aiTaskNotifyIosPausedTitle => '后台识别已暂存';

  @override
  String get aiTaskNotifyIosPausedBody => '受系统后台时长限制，下次打开蜜蜂记账将自动继续识别';

  @override
  String get aiTaskErrorInterrupted => '应用在识别途中被系统关闭，可点击重新识别';

  @override
  String get aiTaskErrorMediaMissing => '原始图片或录音文件已不存在';

  @override
  String get aiTaskAccountUnmatched => '未指定账户';

  @override
  String get storageAiTaskCache => 'AI 任务暂存文件';

  @override
  String storageClearAiTaskCacheMessage(String size) {
    return '将清理已完成或过期的 AI 任务暂存文件（$size），不会影响进行中或待确认的任务。';
  }

  @override
  String get accountTypeDeposit => '定期存款';

  @override
  String get loanOverpayment => '贷款溢缴';

  @override
  String get accountGroupDaily => '日常资金';

  @override
  String get accountGroupLiability => '信用与负债';

  @override
  String get accountGroupInvestment => '投资与储蓄';

  @override
  String get accountGroupFixedReceivable => '固定与应收';

  @override
  String get accountExcludeFromTotal => '不计入总资产';

  @override
  String get accountExcludeFromTotalDesc => '开启后该账户余额不计入净资产、总资产/总负债、资产构成与净值趋势，仍可正常记账和转账';

  @override
  String get accountExcludedTag => '不计入';

  @override
  String accountExcludedSummaryCount(int count) {
    return '$count 个账户不计入总资产';
  }

  @override
  String get accountGroupHasExcluded => '含不计入';

  @override
  String accountMoreAccountsCount(int count) {
    return '更多账户 +$count';
  }

  @override
  String get accountGroupCollapsedHint => '默认折叠';

  @override
  String get accountReconcileUpdateMarketValue => '更新市值';

  @override
  String get accountReconcileUpdateValuation => '更新估值';

  @override
  String get accountReconcileUpdateDebt => '更新欠款';

  @override
  String get accountReconcileAdjustBalance => '校准余额';

  @override
  String get accountReconcileActionRepay => '还本/转账';

  @override
  String get accountReconcileActionCollect => '收款/借出';

  @override
  String accountReconcileTargetLedger(String name) {
    return '账本: $name';
  }

  @override
  String get accountReconcileSelectLedger => '选择平账流水记入的账本';

  @override
  String accountReconcileCategoryChip(String name) {
    return '分类: $name';
  }

  @override
  String get accountReconcileExcludeStats => '不计入收支';

  @override
  String get accountReconcileExcludeBudget => '不计入预算';

  @override
  String get accountReconcileLoanInputHint => '直接输入当前剩余欠款正数，系统内部自动按负债记录。';

  @override
  String accountReconcileLoanOverpayNotice(String amount) {
    return '当前贷款账户余额已转正（$amount），将作为正资产统计，不会冲抵其他负债。';
  }

  @override
  String accountBalanceAdjustmentNote(String oldBalance, String newBalance) {
    return '平账：$oldBalance → $newBalance';
  }

  @override
  String get accountTypeSwitchAssetOnlyHint => '资产类可自由切换，禁止与负债跨向互改';

  @override
  String get accountTypeSwitchLiabilityOnlyHint => '负债类禁止直接改为资产类账户';

  @override
  String accountLegacyFlowBannerTitle(int count, String delta) {
    return '升级核对：检测到 $count 笔历史遗留流水（$delta）';
  }

  @override
  String get accountLegacyFlowBannerBody => '已开启云同步，为防止多设备重复扣减未自动改写初始基线，请一键确认：';

  @override
  String accountLegacyFlowKeepOld(String amount) {
    return '保持原估值 $amount';
  }

  @override
  String accountLegacyFlowRecalc(String amount) {
    return '按流水重算 $amount';
  }

  @override
  String get accountSharedBalanceHidden => '共享可用';

  @override
  String accountReconcileCreateDescExcludeBoth(String category) {
    return '同时新增一笔「$category」流水留痕，不计入收支与预算统计。';
  }

  @override
  String accountReconcileCreateDescExcludeStats(String category) {
    return '同时新增一笔「$category」流水，不计入收支统计，计入预算统计。';
  }

  @override
  String accountReconcileCreateDescExcludeBudget(String category) {
    return '同时新增一笔「$category」流水，计入收支统计，不计入预算统计。';
  }

  @override
  String accountReconcileCreateDescIncludeBoth(String category) {
    return '同时新增一笔「$category」流水，计入收支和预算统计。';
  }

  @override
  String get accountReconcileNoWritableLedgerHint => '当前无自有可写账本，暂仅支持「仅修改余额」；创建个人账本后可生成平账流水。';

  @override
  String get accountDetailNoOwnedLedgerHint => '当前无自有可写账本，请先创建个人账本后再记录该账户流水。';

  @override
  String get accountIncludedInNetWorth => '该账户余额计入净资产、总资产/总负债、资产构成与净值趋势';

  @override
  String get v4AssetsHiddenAllExcluded => '以下隐藏账户均不计入净资产';

  @override
  String get v4AssetsHiddenPartialIncluded => '未设为不计入的隐藏账户仍计入净资产';

  @override
  String get widgetGuideExpand => '展开步骤';

  @override
  String get widgetGuideCollapse => '收起';

  @override
  String get widgetAndroidRomTip => '小米澎湃 OS / MIUI 提示：若首页未见「蜜蜂记账」，请点击右上角「全部」→ 底部「安卓小部件」查找。';

  @override
  String get widgetCategoryAll => '全部';

  @override
  String get widgetCategoryFlow => '收支明细';

  @override
  String get widgetCategoryAsset => '资产预算';

  @override
  String get widgetCategoryHabit => '快捷与习惯';

  @override
  String get widgetHotzoneGlance => '点击左半记支出 · 右半记收入';

  @override
  String get widgetHotzoneQuickAdd => '轻点卡片直接记一笔支出';

  @override
  String get widgetHotzoneDashboard => '上方看明细 · 底部按钮记一笔';

  @override
  String get widgetHotzoneNetWorth => '轻点打开资产账户总览';

  @override
  String get widgetHotzoneBudget => '轻点打开预算管理详情';

  @override
  String get widgetHotzoneRecent => '轻点回到账单流水页';

  @override
  String get widgetHotzoneRhythm => '轻点查看统计洞察图表';

  @override
  String get widgetHotzoneBeeTrail => '轻点记一笔点亮今日蜂巢';

  @override
  String get widgetStageWallpaper => '桌面壁纸';

  @override
  String get widgetStageWhite => '纯白底';

  @override
  String widgetGridLabel(String grid) {
    return '桌面网格 $grid';
  }

  @override
  String get widgetRhythmLess => '少';

  @override
  String get widgetRhythmMore => '多';

  @override
  String get widgetBeeTrailActive => '连记中';

  @override
  String widgetRecentCount(int count) {
    return '近 $count 笔';
  }

  @override
  String widgetBudgetDaysLeft(int days) {
    return '剩 $days 天';
  }

  @override
  String get assetCompositionByType => '按类型';

  @override
  String get assetCompositionByGroup => '按分组';

  @override
  String assetCompositionOtherCount(int count) {
    return '其他 ($count项)';
  }

  @override
  String assetCompositionGroupCount(int count) {
    return '$count 大分组';
  }

  @override
  String aiTaskHomeBannerPendingWithAnomaly(int anomalyCount) {
    return '另有 $anomalyCount 项识别异常 · 点击核对';
  }

  @override
  String aiTaskBadgePendingAndAnomaly(int pendingCount, int anomalyCount) {
    return '$pendingCount 待确认 · $anomalyCount 异常';
  }

  @override
  String get aiOnDeviceTestStatusPassed => '测试通过';

  @override
  String get aiOnDeviceTestStatusFailed => '测试失败';

  @override
  String get aiOnDeviceTestInputLabel => '测试输入';

  @override
  String get aiOnDeviceTestOutputLabel => '模型输出';

  @override
  String aiOnDeviceTestExpectedHint(String expected) {
    return '预期：$expected';
  }

  @override
  String aiOnDeviceSpeechTestInput(String sample) {
    return '内置中文示例音频（$sample）';
  }

  @override
  String get aiOnDeviceVisionTestImageLabel => '224×224 纯色测试图';

  @override
  String get accountReconcileLedgerLabel => '记入账本';

  @override
  String get accountReconcileCategoryLabel => '平账分类';

  @override
  String get accountReconcileSelectCategory => '选择平账分类';

  @override
  String get aiSceneSectionTitle => '按场景选择模型';

  @override
  String get aiSceneChat => 'AI 聊天';

  @override
  String get aiSceneTextBookkeeping => '文字记账';

  @override
  String get aiSceneImageBookkeeping => '图片记账';

  @override
  String get aiSceneSpeechToText => '语音转文字';

  @override
  String get aiRouteLocalTag => '本机';

  @override
  String get aiRouteCloudTag => '云端';

  @override
  String get aiSpeechPipelineAllLocalNote => '语音转写后交给文字记账模型，两步都在本机完成。';

  @override
  String aiSpeechPipelineMixedNote(String speechTarget, String textTarget) {
    return '语音先用 $speechTarget 转写，再由 $textTarget 提取账单。';
  }

  @override
  String get aiSettingsTaskCenterTitle => 'AI 任务中心';

  @override
  String get aiSettingsTaskCenterSubtitle => '查看记账任务和对话进度';

  @override
  String aiSettingsTaskCenterActiveCount(int count) {
    return '有 $count 条对话需要查看';
  }

  @override
  String get aiSettingsProviderManageSubtitle => '检索模型和测试连接';

  @override
  String aiSettingsProviderConfiguredCount(int count) {
    return '$count 个已配置';
  }

  @override
  String get aiScenePickerChatNote => '查账需要工具调用能力。选择本机模型时，回复可能较慢。';

  @override
  String get aiScenePickerTextNote => '用于快捷文字记账、通知和语音转写后的账单提取。';

  @override
  String get aiScenePickerVisionNote => '用于相册、拍照和截图识别。';

  @override
  String get aiScenePickerSpeechNote => '转写后的文字还会交给「文字记账」提取账单。';

  @override
  String get aiSceneManageProvidersAction => '管理服务商和模型';

  @override
  String get aiSceneModelCapLedgerTools => '可查账';

  @override
  String get aiSceneModelCapThinking => '可调思考';

  @override
  String get aiSceneModelCapUnverified => '能力待检测';

  @override
  String get aiSceneModelCapChatOnly => '仅对话，不可查账';

  @override
  String aiSceneModelSelectedToast(String scene, String model) {
    return '$scene已选用 $model';
  }

  @override
  String aiSceneConsentTitle(String provider, String scene) {
    return '使用 $provider 处理$scene？';
  }

  @override
  String get aiSceneConsentChatBody => '将发送你的问题和回答所需的账本数据。数据由该服务商处理，可能产生费用。';

  @override
  String get aiSceneConsentTextBody => '将发送待提取文字，包括语音转写后的内容。数据由该服务商处理，可能产生费用。';

  @override
  String get aiSceneConsentVisionBody => '将发送用于识别的图片，图片可能包含个人信息。数据由该服务商处理，可能产生费用。';

  @override
  String get aiSceneConsentSpeechBody => '将发送用于转写的录音。数据由该服务商处理，可能产生费用。';

  @override
  String get aiSceneConsentIncludeHistoryTitle => '带入已有对话';

  @override
  String get aiSceneConsentIncludeHistorySubtitle => '关闭时，从本条开始新上下文';

  @override
  String get aiSceneConsentNoFallbackNote => '不会自动切换其他服务商。拒绝后保留原设置。';

  @override
  String get aiSceneConsentAgreeUse => '同意并使用';

  @override
  String get aiSceneConsentAllowOnce => '仅允许这次';

  @override
  String get aiProviderManageIntro => '一个服务商可以保存多个模型，按场景分别使用。';

  @override
  String aiProviderConfiguredSection(int count) {
    return '已配置 · $count';
  }

  @override
  String get aiProviderBuiltInSection => '内置';

  @override
  String aiProviderModelsCount(int count) {
    return '$count 个模型';
  }

  @override
  String get aiProviderUnassigned => '未分配用途';

  @override
  String get aiProviderGoConfigure => '去配置';

  @override
  String get aiProviderAddAction => '添加服务商';

  @override
  String get aiProviderPostAddNote => '添加服务商后，需选择用途才会用于聊天或记账。';

  @override
  String get aiProviderHelpAction => '如何配置服务商';

  @override
  String get aiProviderHelpTitle => '如何配置服务商';

  @override
  String get aiProviderHelpStep1Title => '选择服务商';

  @override
  String get aiProviderHelpStep1Body => '选择已有模板，或填写自建服务的接口地址。';

  @override
  String get aiProviderHelpStep2Title => '填写密钥';

  @override
  String get aiProviderHelpStep2Body => '从所选平台获取密钥，确认地址后测试连接。';

  @override
  String get aiProviderHelpStep3Title => '检索和测试模型';

  @override
  String get aiProviderHelpStep3Body => '按用途筛选，查账请选支持工具调用的模型。';

  @override
  String get aiProviderHelpStep4Title => '选择用途';

  @override
  String get aiProviderHelpStep4Body => '保存后分别选择聊天和三类记账模型。';

  @override
  String get aiProviderHelpPrivacyNote => '连接测试不会发送账本数据。使用云端模型前，请确认要发送的内容。';

  @override
  String get aiProviderLegacyBannerTitle => '有一项旧配置不可用';

  @override
  String get aiProviderLegacyBannerSubtitle => '已保留原配置，未发送任何请求';

  @override
  String get aiProviderLegacyDialogTitle => '旧配置不可用';

  @override
  String get aiProviderLegacyDialogBody => '此服务在当前版本中不可用。原配置和聊天记录已保留，未发起请求，也不会自动切换服务商。';

  @override
  String get aiProviderLegacyChooseOther => '选择其他模型';

  @override
  String get aiProviderLibraryTitle => '添加服务商';

  @override
  String get aiProviderLibrarySearchHint => '搜索名称，如千问、Kimi';

  @override
  String get aiProviderCustomName => '自定义服务商';

  @override
  String get aiProviderCustomSubtitle => '标准聊天接口或自建服务';

  @override
  String aiProviderPresetSection(int count) {
    return '内置模板 · $count';
  }

  @override
  String get aiProviderSectionDomestic => '国内服务商';

  @override
  String get aiProviderSectionInternational => '国际服务商';

  @override
  String get aiProviderAlreadyAdded => '已添加';

  @override
  String get aiProviderNoMatchTitle => '没有找到匹配的模板';

  @override
  String get aiProviderNoMatchSubtitle => '可以使用下方的自定义服务商';

  @override
  String get aiProviderTemplateNote => '模板预填接口地址，不包含密钥或免费额度。';

  @override
  String get aiProviderTextModelHint => '输入文本模型 ID';

  @override
  String get aiProviderVisionModelHint => '输入图片模型 ID';

  @override
  String get aiProviderSpeechModelHint => '输入语音模型 ID';

  @override
  String get aiProviderTestConnection => '测试连接';

  @override
  String get aiProviderTestingConnection => '正在测试…';

  @override
  String get aiProviderConnectSuccess => '连接成功，可继续检索和测试模型。';

  @override
  String get aiProviderConnectFailed => '连接失败，请检查接口地址、密钥或网络。';

  @override
  String get aiProviderSyntheticTestNote => '连接测试使用合成请求，可能产生少量费用，不会发送账本数据。';

  @override
  String get aiProviderSavedTitle => '已保存到服务商管理';

  @override
  String aiProviderSavedSummary(int count) {
    return '已保存 $count 个模型，尚未更改模型分配。';
  }

  @override
  String get aiProviderAssignLater => '暂不分配';

  @override
  String get aiProviderChooseUsage => '选择用途';

  @override
  String get aiProviderInUseTitle => '此模型正在使用';

  @override
  String get aiProviderInUseBody => '请先到「AI 小助手」更换对应场景的模型。移除后不会自动将数据发给其他服务商。';

  @override
  String aiProviderDeleteConfirmTitle(String name) {
    return '删除 $name？';
  }

  @override
  String get aiProviderDeleteConfirmBody => '将移除这个服务商和已保存的模型。原有对话记录会保留。';

  @override
  String get aiModelDiscoveryTitle => '检索模型';

  @override
  String get aiModelDiscoveryEntrySubtitle => '获取列表或手填模型 ID';

  @override
  String aiModelDiscoverySelectedCount(int count) {
    return '$count 个已选';
  }

  @override
  String get aiModelDiscoverySearchHint => '搜索名称或模型 ID';

  @override
  String get aiModelFilterAll => '全部';

  @override
  String get aiModelFilterTools => '可查账';

  @override
  String get aiModelFilterThinking => '可思考';

  @override
  String get aiModelFilterVision => '图片';

  @override
  String get aiModelFilterSpeech => '语音';

  @override
  String get aiModelDiscoveryFetching => '正在获取模型…';

  @override
  String get aiModelDiscoveryFresh => '刚刚更新';

  @override
  String aiModelDiscoveryLastUpdated(String time) {
    return '上次更新 $time';
  }

  @override
  String get aiModelDiscoveryEndpointHint => '可手动输入接入点 ID';

  @override
  String get aiModelDiscoveryCachedFallback => '仍可使用上次列表';

  @override
  String get aiModelDiscoveryRefresh => '刷新';

  @override
  String get aiModelDiscoveryUnavailableNotice => '模型列表暂时不可用。可以重试，或点右上角手动添加。';

  @override
  String get aiModelDiscoveryEmptyTitle => '没有匹配的模型';

  @override
  String get aiModelDiscoveryNote => '查账需要工具调用能力。模型可见不代表当前密钥可用，请测试后再选择。';

  @override
  String get aiModelDiscoveryDone => '完成选择';

  @override
  String aiModelDiscoveryDoneCount(int count) {
    return '完成选择 · $count 个';
  }

  @override
  String get aiModelManualAddTitle => '手动添加模型';

  @override
  String get aiModelManualAddAction => '手动输入模型 ID';

  @override
  String get aiModelManualIdLabel => '模型或接入点 ID';

  @override
  String get aiModelManualIdHint => '输入完整 ID，例如 ep-…';

  @override
  String get aiModelManualTypeLabel => '模型类型';

  @override
  String get aiModelManualTypeText => '文本对话';

  @override
  String get aiModelManualTypeVision => '图片识别';

  @override
  String get aiModelManualTypeSpeech => '语音转写';

  @override
  String get aiModelManualNote => '用于未列出或私有部署的模型。添加后先测试能力，测试不会使用真实账本。';

  @override
  String get aiModelManualSubmit => '添加到已选';

  @override
  String get aiModelManualInvalidId => '请输入有效的模型 ID';

  @override
  String get aiModelDiagTitle => '模型测试';

  @override
  String get aiModelDiagRunning => '正在发送合成请求…';

  @override
  String get aiModelDiagText => '文本请求';

  @override
  String get aiModelDiagStream => '流式回复';

  @override
  String get aiModelDiagTools => '账本工具调用';

  @override
  String get aiModelDiagThinking => '模型思考';

  @override
  String get aiModelDiagVision => '图片识别';

  @override
  String get aiModelDiagSpeech => '语音识别';

  @override
  String get aiModelDiagPass => '通过';

  @override
  String get aiModelDiagUnverified => '未验证';

  @override
  String get aiModelDiagUnavailable => '不可用';

  @override
  String aiModelDiagLatency(String seconds) {
    return '收到首段文字用时 $seconds 秒';
  }

  @override
  String get aiModelDiagNoToolsNotice => '未确认工具能力。普通对话可用，查账前需验证。';

  @override
  String get aiModelDiagNote => '测试只发合成数据，真实响应速度取决于网络和模型。';

  @override
  String get aiModelDiagRetest => '重新测试';

  @override
  String get aiModelTagChatOnly => '仅文本';

  @override
  String get aiModelTagPending => '待验证';

  @override
  String get aiModelTagInUseTest => '使用中 · 点击测试';

  @override
  String get aiModelTagClickTest => '点击测试能力';

  @override
  String get aiChatSettingsTitle => '聊天设置';

  @override
  String get aiChatDefaultModelSection => '默认聊天模型';

  @override
  String get aiChatLocalSlowSubtitle => '本机处理，响应可能较慢';

  @override
  String get aiChatCanCallTools => '可调用账本工具';

  @override
  String get aiChatOnlyPlainChat => '仅支持普通对话';

  @override
  String get aiThinkingTitle => '模型思考';

  @override
  String get aiThinkingOff => '关闭';

  @override
  String get aiThinkingFollowModel => '跟随模型';

  @override
  String get aiThinkingOn => '开启';

  @override
  String get aiThinkingFastLabel => '快速';

  @override
  String get aiThinkingModelDefaultLabel => '模型默认';

  @override
  String get aiThinkingActiveLabel => '思考';

  @override
  String get aiThinkingNotAdjustable => '不可调';

  @override
  String get aiThinkingUnsupportedSubtitle => '此模型暂不支持调节';

  @override
  String get aiThinkingFixedOnSubtitle => '此模型固定开启思考，无法关闭';

  @override
  String get aiThinkingOffSubtitle => '日常查账优先响应速度';

  @override
  String get aiThinkingOnSubtitle => '复杂问题可能需要更多时间';

  @override
  String get aiThinkingOffDesc => '关闭额外推理，适合日常记账和简单查账。';

  @override
  String get aiThinkingFollowDesc => '使用服务商的默认设置，可能会开启思考。';

  @override
  String get aiThinkingOnDesc => '更适合复杂复盘，可能增加等待时间和费用。';

  @override
  String get aiThinkingDepthNote => '只调整模型的推理方式，助手可以查询几轮账由执行深度控制。';

  @override
  String get aiThinkingEffortTitle => '思考强度';

  @override
  String get aiThinkingEffortSubtitle => '仅对开启思考的请求生效';

  @override
  String get aiThinkingEffortLow => '低';

  @override
  String get aiThinkingEffortHigh => '高';

  @override
  String get aiThinkingEffortMax => '最高';

  @override
  String get aiThinkingBookkeepingTitle => '文字记账思考模式';

  @override
  String get aiThinkingBookkeepingSubtitle => '快捷文字、通知与语音转写后的账单提取';

  @override
  String get aiChatOnceTip => '在输入框上方可以临时切换模型和思考模式，只影响下一条消息。';

  @override
  String get aiChatOnceTitle => '仅下一条消息';

  @override
  String get aiChatOnceNote => '发送后恢复默认设置，记账模型保持不变。';

  @override
  String get aiChatOncePrefix => '仅本次 · ';

  @override
  String get aiChatOnceApply => '仅本次使用';

  @override
  String get aiChatOnceReset => '恢复默认';

  @override
  String get aiChatOnceSettingsLabel => '本次设置';

  @override
  String get aiChatSpeedBannerText => '本机回复可能较慢，可单独改聊天模型。';

  @override
  String get aiChatSpeedBannerAction => '去设置';

  @override
  String get aiContextWindowTitle => '带入的历史对话';

  @override
  String get aiContextWindowSubtitle => '控制随问题发送的历史消息';

  @override
  String get aiContextWindowNote => '仅控制对话历史，不删除本地消息。自动模式会压缩较长的历史。';

  @override
  String get aiContextWindowOnlyCurrent => '仅本条';

  @override
  String get aiContextWindowLast3 => '最近 3 轮';

  @override
  String get aiContextWindowLast6 => '最近 6 轮';

  @override
  String get aiContextWindowAuto => '自动';

  @override
  String get aiGenOptionsTitle => '生成选项';

  @override
  String get aiGenOptionsSubtitle => '流式输出、回复长度和超时';

  @override
  String get aiGenOptionsNote => '只影响之后的聊天回复。模型不支持的参数会自动隐藏。';

  @override
  String get aiGenStreamTitle => '流式输出';

  @override
  String get aiGenStreamSubtitle => '支持时边生成边显示';

  @override
  String get aiGenMaxTokensTitle => '最终回复上限 · Token';

  @override
  String get aiGenTimeoutTitle => '等待响应超时';

  @override
  String aiGenTimeoutSeconds(int seconds) {
    return '$seconds 秒';
  }

  @override
  String get aiGenTimeoutNote => '长时间思考和本机推理更适合自动超时。设置过短可能使回答中断。';

  @override
  String get aiChatBookkeepingScopeNote => '聊天中发出的记账指令也会交给聊天模型。快捷记账单独设置。';

  @override
  String get aiChatRunBackgroundHint => '离开聊天后仍会继续，完成后可回到这里查看。';

  @override
  String get aiChatRunBackHome => '先返回首页';

  @override
  String get aiChatRunViewTasks => '查看任务';

  @override
  String get aiChatRunReturnToChat => '回到对话';

  @override
  String get aiChatRunGoConfirm => '去确认';

  @override
  String get aiChatRunViewAnswer => '查看回答';

  @override
  String get aiChatRunStopAction => '停止生成';

  @override
  String get aiChatRunRetryAction => '重新生成';

  @override
  String get aiChatRunStatusRunning => '正在生成回答';

  @override
  String get aiChatRunStatusDone => '回答已完成';

  @override
  String get aiChatRunStatusWait => '有一笔记账待确认';

  @override
  String get aiChatRunStatusStopped => '已停止回答';

  @override
  String get aiChatRunStatusInterrupted => '回答中断，可重新生成';

  @override
  String get aiChatRunStatusFailed => '回答失败，可重新生成';

  @override
  String get aiChatRunStoppedNotice => '已停止，保留了收到的内容。';

  @override
  String get aiChatRunInterruptedNotice => '任务已中断。已保留问题和部分回答，不会自动重发。';

  @override
  String get aiChatRunWriteWaitNote => '离开后将保留待确认状态，不会自动入账。';

  @override
  String get aiChatRunOsKillNote => '若应用被系统挂起或终止，未完成的回答会标记为中断。';

  @override
  String get aiChatRunClearActiveConfirm => '当前对话有正在进行的回答，清空将会停止任务。确定继续吗？';

  @override
  String aiChatRunPrivacySummary(String ledger) {
    return 'AI 助手 · $ledger';
  }

  @override
  String get annualSpecialBadge => '跨年特别企划';

  @override
  String get annualSpecialReplayBadge => '3D 星轨回放';

  @override
  String annualSpecialHeadline(int year) {
    return '开启 $year 沉浸式三维年度旅程';
  }

  @override
  String get annualSpecialSubtitle => '带配乐回顾全年星轨，可保存专属年度星图';

  @override
  String get annualSpecialAction => '开启';

  @override
  String get annualReportPreferences => '年度账单偏好';

  @override
  String get categoryChildTitle => '添加子分类';

  @override
  String categoryAddUnder(String name) {
    return '为「$name」添加子分类';
  }

  @override
  String categoryChildCount(int count) {
    return '$count 个子分类';
  }

  @override
  String categoryQuickExisting(String path) {
    return '已有分类  $path';
  }

  @override
  String get categoryQuickChanged => '分类或使用情况已变化，请重新检查。';

  @override
  String get categoryMoveExisting => '移入已有分类';

  @override
  String get categoryMoveOut => '移出，独立使用';

  @override
  String get categoryMoveTitle => '调整分类归属';

  @override
  String get categoryMoveHint => '账单仍关联原分类。历史分组和预算用量可能变化。';

  @override
  String get categoryMoveBlocked => '请先处理子分类、预算、周期账单或待确认草稿。';

  @override
  String get categoryActionScope => '所有个人账本 · 仅直属账单，不含子分类';

  @override
  String get categoryHistoryPick => '在当前账本中选择账单';

  @override
  String get categoryHistoryAll => '迁移全部直属账单';

  @override
  String get categoryClearScope => '仅当前收支类型，已检查所有个人账本。勾选父分类会同时勾选其子分类。';

  @override
  String get categoryProtected => '受保护 · 预算、周期账单或待确认草稿';

  @override
  String get categoryPendingDraft => '待确认草稿';

  @override
  String get categoryImportPreview => '确认分类变更';

  @override
  String get categoryPreviewSkip => '保留已有';

  @override
  String get categoryPreviewAdd => '将新增';

  @override
  String categoryChildSortTitle(String name) {
    return '$name · 子分类排序';
  }

  @override
  String categorySortHint(String mode) {
    return '记账页使用「$mode」，切到「自定义」后生效。';
  }

  @override
  String get categoryOrderSaveError => '保存失败，已保留本次调整。请重试。';

  @override
  String get categoryOrderRetry => '重新保存';

  @override
  String get categorySortUp => '上移';

  @override
  String get categorySortDown => '下移';

  @override
  String get tagSearchHint => '搜索标签';

  @override
  String tagRuleCount(int count) {
    return '$count 个周期';
  }

  @override
  String get tagPinned => '置顶';

  @override
  String get tagPin => '置顶标签';

  @override
  String get tagUnpin => '取消置顶';

  @override
  String get tagClearSearch => '清除搜索';

  @override
  String get tagMatchAny => '任一';

  @override
  String get tagMatchAll => '全部匹配';

  @override
  String get tagUntagged => '无标签';

  @override
  String get tagAppend => '追加';

  @override
  String get tagRemove => '移除';

  @override
  String get tagReplace => '替换全部';

  @override
  String get tagClearAll => '清空标签';

  @override
  String get tagChanged => '标签或关联已变化，请重新核对。';

  @override
  String get tagUpgrade => '请先升级 BeeCount Cloud 并完成同步。';

  @override
  String get tagMerge => '合并标签';

  @override
  String get tagRules => '周期在用';

  @override
  String get tagUnused => '本机未用';

  @override
  String get tagSortTitle => '标签排序';

  @override
  String get tagSortAndPin => '排序与置顶';

  @override
  String get tagSortCustom => '自定义';

  @override
  String get tagSortName => '按名称';

  @override
  String get tagSortCustomHint => '置顶优先，其余使用自定义顺序';

  @override
  String get tagSortFrequentHint => '使用次数多的排在前面';

  @override
  String get tagSortRecentHint => '当前账本优先';

  @override
  String get tagSortNameHint => '按名称排序';

  @override
  String get tagAdjustOrder => '调整标签顺序';

  @override
  String get tagManagePins => '管理置顶';

  @override
  String get tagMergeInto => '合并到其他标签';

  @override
  String get tagCustom => '自定义顺序';

  @override
  String get tagFrequent => '使用次数';

  @override
  String get tagRecent => '最近使用';

  @override
  String get tagImpact => '涉及账本与周期规则';

  @override
  String get tagDuplicates => '重复关联';

  @override
  String get tagPending => '待核对';

  @override
  String get tagRetryOnline => '无法核对云端范围，已保留操作。联网后请重新核对并确认。';

  @override
  String get tagKeep => '保留现有';

  @override
  String get tagPreview => '核对变更';

  @override
  String get tagPaused => '已暂停';

  @override
  String get tagActive => '运行中';

  @override
  String get tagLocalData => '本机';

  @override
  String get tagRemoveLinks => '将同时移除账单和周期规则中的标签，保留账单和规则。';

  @override
  String get tagSwitch => '切换账本将移除这些标签';

  @override
  String get tagPickLedger => '请先切换到你管理的账本';

  @override
  String get tagNoMatch => '没有匹配的标签';

  @override
  String get tagServerData => '云端';

  @override
  String get tagKeepCloud => '使用云端版本';

  @override
  String get tagPendingOrder => '顺序已在本机保存，稍后同步。';
}

/// The translations for Chinese, as used in Taiwan (`zh_TW`).
class AppLocalizationsZhTw extends AppLocalizationsZh {
  AppLocalizationsZhTw(): super('zh_TW');

  @override
  String get galleryBatchTitle => '相簿多選記帳';

  @override
  String gallerySelected(int total) {
    return '已選 $total 張圖片';
  }

  @override
  String get galleryComplete => '記帳完成';

  @override
  String get galleryResult => '記帳結果';

  @override
  String galleryRetryOne(int index) {
    return '重試第 $index 張';
  }

  @override
  String get galleryRetrying => '正在重新辨識';

  @override
  String galleryRetryDetail(int index) {
    return '第 $index 張圖片 · 已儲存的帳單不會重複記帳';
  }

  @override
  String galleryProgress(int done, int total) {
    return '已處理 $done/$total 張圖片';
  }

  @override
  String gallerySummary(int success, int total, int bills) {
    return '$total 張圖片中有 $success 張已記帳，共儲存 $bills 筆。';
  }

  @override
  String galleryImageIssue(int index, String issue) {
    return '第 $index 張：$issue';
  }

  @override
  String get galleryRecognitionFailed => '辨識失敗。';

  @override
  String get galleryAttachmentFailed => '帳單已儲存，但附件儲存失敗。';

  @override
  String get galleryRetry => '重試辨識失敗的圖片';

  @override
  String agentQueryFlowCount(int count, String flow) {
    return '$count 筆$flow';
  }

  @override
  String agentQueryOpenBills(String countLabel) {
    return '查看 $countLabel';
  }

  @override
  String get agentQueryIncomeAndExpense => '收支';

  @override
  String agentQueryTotalByDate(String date, String flow) {
    return '截至$date，本月$flow';
  }

  @override
  String get agentQueryBasis => '查帳依據';

  @override
  String agentQueryReading(String scope) {
    return '正在查$scope';
  }

  @override
  String agentQueryThisMonthFlow(String flow) {
    return '本月$flow';
  }

  @override
  String agentQueryReady(String countLabel) {
    return '已查 $countLabel，整理中';
  }

  @override
  String get agentQueryReadyPrivate => '已查到結果，整理中';

  @override
  String agentQueryBasisRange(String start, String end) {
    return '$start 至 $end';
  }

  @override
  String get agentQueryStatsExcluded => '排除內部轉帳及不計收支的帳單';

  @override
  String get agentQueryStatsIncluded => '含標為不計收支的帳單，排除內部轉帳';

  @override
  String get agentQueryRetained => '文字解讀已中斷，查帳結果已保留';

  @override
  String get agentQueryResume => '繼續解讀';

  @override
  String get agentQueryRetry => '重新查帳';

  @override
  String get agentQueryReadFailed => '帳本查詢未完成';

  @override
  String get agentEvidenceScope => '查詢範圍';

  @override
  String get agentEvidenceNextPage => '下一頁';

  @override
  String get agentEvidenceLedgerChanged => '目前帳本已切換';

  @override
  String get agentEvidenceBills => '查看相關帳單';

  @override
  String agentEvidenceCount(int count) {
    return '共 $count 筆';
  }

  @override
  String get agentEvidenceFirstPage => '回到第一頁';

  @override
  String get agentEvidenceExcluded => '已依本次試算排除';

  @override
  String get agentDepthAuto => '自動';

  @override
  String get agentDepthAutoDescription => '隨問題調整，綜合回顧最多 8 輪';

  @override
  String get agentReceiptUnavailable => '原收據中有帳單已撤銷或已移出這個帳本。';

  @override
  String get agentReceiptInterrupted => '帳單已儲存，後續答覆中斷了。';

  @override
  String get agentReceiptPartlySaved => '部分帳單未能儲存，以下是已記入的帳單。';

  @override
  String get agentQueryPartial => '仍有查詢尚未完成，可以接著核對。';

  @override
  String get agentMonthlyReview => '回顧這個帳期';

  @override
  String get agentMonthlyReviewPrompt => '回顧洞察頁選取的帳期，對比上一個可比期間的收支與分類，解釋最大的變化。';

  @override
  String get agentActivityPreparing => '正在處理你的問題…';

  @override
  String get agentActivityAwaitingModel => '正在等待模型回應…';

  @override
  String get agentActivityThinking => '模型正在思考…';

  @override
  String get agentActivityGenerating => '正在整理回答…';

  @override
  String agentExecutionCompletedSummary(int count) {
    return '已完成 $count 項操作';
  }

  @override
  String get agentExecutionFailedSummary => '部分操作未完成';

  @override
  String get agentActivityUnknownTool => '本機操作';

  @override
  String get agentActivityOverview => '收支概覽';

  @override
  String get agentActivityTrend => '支出趨勢';

  @override
  String get agentActivityCategories => '支出分類';

  @override
  String get agentActivityLeafCategories => '明細分類';

  @override
  String agentActivityCategoryScope(String categories) {
    return '分類：$categories';
  }

  @override
  String agentActivityReturnedRows(int count) {
    return '已傳回 $count 筆交易';
  }

  @override
  String agentActivityReturnedGroups(int count) {
    return '已傳回 $count 個分組';
  }

  @override
  String get agentActivityTruncated => '僅傳回部分結果';

  @override
  String get agentFollowUpRotate => '換一組';

  @override
  String get agentScrollToLatest => '回到最新訊息';

  @override
  String get agentSuggestionHealthTitle => '財務健康分析';

  @override
  String get agentSuggestionHealthPrompt => '分析本月收支平衡和儲蓄率，並按月列出最近六個月的支出趨勢。根據查詢結果給出財務健康分析和建議，資料不足時說明限制。';

  @override
  String get agentSuggestionSummaryTitle => '本月支出總結';

  @override
  String get agentSuggestionSummaryPrompt => '總結本月支出，分析主要一級分類及佔比，並給出節約開支的建議。請依據實際查詢結果，資料不足時說明限制。';

  @override
  String get agentSuggestionAnalysisTitle => '分類佔比分析';

  @override
  String get agentSuggestionAnalysisPrompt => '分析本月一級分類支出佔比和主要支出類別，給出最佳化建議。不要僅憑佔比斷言某項消費不合理，資料不足時說明限制。';

  @override
  String get agentSuggestionBudgetTitle => '預算規劃建議';

  @override
  String get agentSuggestionBudgetPrompt => '根據本月收支、一級分類支出佔比和最近六個月的月度支出趨勢，提供下月分類預算規劃建議。僅提供建議，不會建立或修改預算；資料不足時說明限制。';

  @override
  String get agentSuggestionAnomalyTitle => '異常支出檢查';

  @override
  String get agentSuggestionAnomalyPrompt => '查看最近三十天的交易明細及收支概覽，指出其中值得關注的大額或重複交易，並說明判斷依據。這只是傳回明細範圍內的初步檢查，不代表全部交易的異常掃描，不把正常消費直接定性為異常。';

  @override
  String get agentSuggestionSavingTitle => '省錢小訣竅';

  @override
  String get agentSuggestionSavingPrompt => '分析本月一級分類支出佔比和最近六個月的月度支出趨勢，給出三到五條實用的省錢建議。依據實際查詢結果，不推斷未提供的個人情況；資料不足時說明限制。';

  @override
  String get agentFollowUpTitle => '繼續了解';

  @override
  String agentFollowUpRange(String start, String end) {
    return '$start 至 $end（不含結束時間）';
  }

  @override
  String get agentFollowUpAllCategories => '全部支出分類';

  @override
  String get agentFollowUpCategoryTitle => '查看分類佔比';

  @override
  String agentFollowUpCategoryPrompt(String range) {
    return '查詢 $range 的一級分類支出佔比。';
  }

  @override
  String get agentFollowUpTrendTitle => '查看支出趨勢';

  @override
  String agentFollowUpTrendPrompt(String category, String range) {
    return '按月列出 $range 中$category的支出，不做年增或月增比較。';
  }

  @override
  String get agentFollowUpCompareTitle => '查看逐月變化';

  @override
  String agentFollowUpComparePrompt(String category, String range) {
    return '按月列出 $range 中$category的支出及相鄰月份相比的變化。';
  }

  @override
  String agentFollowUpLeafTitle(String category) {
    return '細看$category';
  }

  @override
  String agentFollowUpLeafPrompt(String category, String range) {
    return '查詢 $range 中「$category」的明細分類支出佔比。';
  }

  @override
  String get agentFollowUpOverviewTitle => '查看收支概覽';

  @override
  String agentFollowUpOverviewPrompt(String range) {
    return '查詢 $range 的總收入、總支出和結餘。';
  }

  @override
  String get aiConsentTitle => '使用雲端 AI 服務前';

  @override
  String get aiConsentBody => '雲端 AI 功能會將相關資料傳送給你所設定的第三方 AI 服務商進行處理:\n\n• 傳送給誰:預設「智譜 GLM」(open.bigmodel.cn,由智譜華章營運);若你自行設定了其它第三方 AI 服務商,則傳送給你填寫的服務商。\n• 傳送什麼:你主動用於辨識/對話的內容 —— 帳單圖片、語音錄音、你輸入的文字,以及為完成辨識/分析所需的分類名稱、帳戶名稱和相關交易記錄。\n• 用途:僅用於帳單辨識、記帳與你發起的對話分析;蜜蜂記帳本身不收集、不儲存這些資料。\n\n資料由該第三方服務商依其隱私政策處理。同意後可使用雲端 AI 服務。';

  @override
  String get aiConsentAgree => '同意';

  @override
  String get aboutPrivacyPolicy => '隱私政策';

  @override
  String get aboutChangelog => '更新日誌';

  @override
  String get appTitle => '蜜蜂記帳';

  @override
  String get tabHome => '明細';

  @override
  String get tabInsights => '洞察';

  @override
  String get tabAssets => '資產';

  @override
  String get tabRecord => '記帳';

  @override
  String get tabMine => '我的';

  @override
  String get commonCancel => '取消';

  @override
  String get commonConfirm => '確定';

  @override
  String get commonSave => '儲存';

  @override
  String get commonDelete => '刪除';

  @override
  String get commonAdd => '新增';

  @override
  String get commonEdit => '編輯';

  @override
  String get commonMore => '更多';

  @override
  String get commonOk => '確定';

  @override
  String get commonKnow => '知道了';

  @override
  String get commonNo => '否';

  @override
  String get commonEmpty => '暫無資料';

  @override
  String get commonError => '錯誤';

  @override
  String get commonSuccess => '成功';

  @override
  String get commonFailed => '失敗';

  @override
  String get commonBack => '返回';

  @override
  String get commonNext => '下一步';

  @override
  String get fabActionCamera => '拍照';

  @override
  String get fabActionGallery => '相簿';

  @override
  String get fabActionVoice => '語音';

  @override
  String get fabActionVoiceDisabled => '需要啟用AI並配置 GLM API';

  @override
  String get voiceRecordingTitle => '語音記帳';

  @override
  String get voiceRecordingPreparing => '準備錄音...';

  @override
  String get voiceRecordingInProgress => '正在錄音...';

  @override
  String get voiceRecordingPreview => '雲端轉寫預覽';

  @override
  String get voiceRecordingReleaseButton => '鬆手結束';

  @override
  String get voiceRecordingHoldWaiting => '按住下方按鈕開始錄音';

  @override
  String get voiceRecordingHoldHint => '鬆手後自動辨識';

  @override
  String get voiceRecordingProcessing => '正在識別...';

  @override
  String voiceRecordingDuration(int duration) {
    return '錄音時長: $duration秒';
  }

  @override
  String get voiceRecordingSuccess => '語音記帳成功';

  @override
  String get voiceMicPermissionRestricted => '裝置管理原則限制了麥克風權限';

  @override
  String get voiceRecordingNoLedger => '未找到當前帳本';

  @override
  String get voiceRecordingNoInfo => '未識別到記帳資訊';

  @override
  String get voiceRecordingPermissionDenied => '需要麥克風權限才能錄音';

  @override
  String get voiceRecordingPermissionDeniedTitle => '需要麥克風權限';

  @override
  String get voiceRecordingPermissionDeniedMessage => '語音記帳功能需要使用麥克風權限。請在系統設定中允許蜜蜂記帳存取麥克風。';

  @override
  String voiceRecordingStartFailed(String error) {
    return '啟動錄音失敗: $error';
  }

  @override
  String voiceRecordingFailed(String error) {
    return '錄音失敗: $error';
  }

  @override
  String voiceRecordingRecognizeFailed(String error) {
    return '識別失敗: $error';
  }

  @override
  String voiceRecordingNoInfoDetected(String text) {
    return '未能識別帳單資訊: $text';
  }

  @override
  String get voiceRecordingNoSpeech => '未檢測到語音輸入';

  @override
  String get voiceRecordingHoldToTalk => '按住說話';

  @override
  String get voiceRecordingReleaseToFinish => '鬆手結束錄音';

  @override
  String get voiceRecordingTooShort => '錄音時間過短';

  @override
  String get voiceRecordingResultLabel => '識別結果：';

  @override
  String get voiceRecordingAutoHintSpoken => '說完後停頓即可自動識別';

  @override
  String get voiceRecordingAutoHintWaiting => '請開始說話...';

  @override
  String get smartBillingVoiceTrigger => '語音觸發方式';

  @override
  String get voiceTriggerModeAuto => '自動偵測停頓';

  @override
  String get voiceTriggerModeAutoDesc => '錄音後自動判斷說完，適合短句快速記帳';

  @override
  String get voiceTriggerModeHold => '按住說話';

  @override
  String get voiceTriggerModeHoldDesc => '長按錄音、鬆開結束，適合一次說較多內容';

  @override
  String get smartBillingVoiceSilenceTimeout => '停頓結束時長';

  @override
  String smartBillingVoiceSilenceTimeoutValue(String seconds) {
    return '停頓 $seconds 秒後自動結束辨識';
  }

  @override
  String get commonPrevious => '上一步';

  @override
  String get commonFinish => '完成';

  @override
  String get commonClose => '關閉';

  @override
  String get commonOther => '其他';

  @override
  String get commonYesterday => '昨天';

  @override
  String get commonSearch => '搜尋';

  @override
  String get commonNoteHint => '備註…';

  @override
  String get commonSettings => '設定';

  @override
  String get commonGoSettings => '前往設定';

  @override
  String get commonLanguage => '語言';

  @override
  String get commonCurrent => '當前';

  @override
  String get commonTutorial => '教學';

  @override
  String get commonConfigure => '配置';

  @override
  String get commonPressAgainToExit => '再按一次退出應用程式';

  @override
  String get commonWeekdayMonday => '星期一';

  @override
  String get commonWeekdayTuesday => '星期二';

  @override
  String get commonWeekdayWednesday => '星期三';

  @override
  String get commonWeekdayThursday => '星期四';

  @override
  String get commonWeekdayFriday => '星期五';

  @override
  String get commonWeekdaySaturday => '星期六';

  @override
  String get commonWeekdaySunday => '星期日';

  @override
  String get homeIncome => '收入';

  @override
  String get homeExpense => '支出';

  @override
  String get homeBalance => '結餘';

  @override
  String get homeNoRecords => '還沒有記帳';

  @override
  String get homeSelectDate => '選擇日期';

  @override
  String get homeAppTitle => '蜜蜂記帳';

  @override
  String get homeSearch => '搜尋';

  @override
  String homeYear(int year) {
    return '$year年';
  }

  @override
  String homeMonth(String month) {
    return '$month月';
  }

  @override
  String get homeNoRecordsSubtext => '點擊底部加號，馬上記一筆';

  @override
  String get homeLastMonthReportSubtitle => '查看上月消費報告並分享';

  @override
  String get homeLastMonthReportView => '查看';

  @override
  String homeAnnualReportReminder(int year) {
    return '$year年度帳單已生成，回顧你的財務足跡';
  }

  @override
  String get homeAnnualReportView => '查看';

  @override
  String get widgetTodayExpense => '今日支出';

  @override
  String get widgetConsumptionRhythmTitle => '消費節奏';

  @override
  String get widgetConsumptionRhythmRange => '近 30 天';

  @override
  String get widgetConsumptionRhythmStable => '消費很均勻';

  @override
  String get widgetConsumptionRhythmIncrease => '比上週更快';

  @override
  String get widgetConsumptionRhythmDecrease => '比上週更穩';

  @override
  String get widgetConsumptionRhythmEmpty => '本月還沒有支出';

  @override
  String get widgetBeeTrailTitle => '記帳連續蜂跡';

  @override
  String get widgetBeeTrailStreakSuffix => '天';

  @override
  String get widgetBeeTrailCompletion => '近 28 天完成率';

  @override
  String get widgetBeeTrailEmpty => '今天記一筆，點亮第一格';

  @override
  String get widgetTodayIncome => '今日收入';

  @override
  String get widgetMonthExpense => '本月支出';

  @override
  String get widgetMonthIncome => '本月收入';

  @override
  String get widgetMonthSuffix => '月';

  @override
  String get widgetToday => '今日';

  @override
  String get widgetFrequentCategories => '常用分類';

  @override
  String get widgetNoFrequentCategories => '暫無常用分類';

  @override
  String get widgetAccountBalances => '帳戶餘額';

  @override
  String get widgetSpendingShare => '支出占比';

  @override
  String get widgetAddExpense => '記一筆';

  @override
  String get widgetQuickAddLabel => '記一筆';

  @override
  String get widgetBudgetTotal => '總額';

  @override
  String get widgetBudgetRemaining => '剩';

  @override
  String get widgetNoBudget => '未設預算';

  @override
  String get widgetNoTransactions => '暫無交易';

  @override
  String get widgetRecentTransactions => '最近交易';

  @override
  String get widgetNoAccounts => '暫無帳戶';

  @override
  String get searchTitle => '搜尋';

  @override
  String get searchHint => '搜尋備註、分類或金額...';

  @override
  String get searchCategoryHint => '搜尋分類名稱...';

  @override
  String get searchCategoryFilter => '分類篩選';

  @override
  String get searchMinAmount => '最小金額';

  @override
  String get searchMaxAmount => '最大金額';

  @override
  String get searchNoInput => '輸入關鍵詞開始搜尋';

  @override
  String get searchNoResults => '未找到符合的結果';

  @override
  String get searchBatchMode => '批次操作';

  @override
  String searchBatchModeWithCount(Object selected, Object total) {
    return '批次操作 ($selected/$total)';
  }

  @override
  String get searchExitBatchMode => '退出批次操作';

  @override
  String get searchSelectAll => '全選';

  @override
  String get searchDeselectAll => '取消全選';

  @override
  String searchSelectedCount(Object count) {
    return '已選擇 $count 項';
  }

  @override
  String get searchBatchSetNote => '設定備註';

  @override
  String get searchBatchChangeCategory => '調整分類';

  @override
  String get searchBatchDeleteConfirmTitle => '確認刪除';

  @override
  String searchBatchDeleteConfirmMessage(int count) {
    return '確定要刪除選中的 $count 筆記帳嗎?\n此操作無法復原。';
  }

  @override
  String get searchBatchSetNoteTitle => '批次設定備註';

  @override
  String searchBatchSetNoteMessage(Object count) {
    return '將為選中的 $count 筆記帳設定相同的備註';
  }

  @override
  String get searchBatchSetNoteHint => '輸入備註內容 (留空則清空備註)';

  @override
  String searchBatchDeleteSuccess(int count) {
    return '成功刪除 $count 筆記帳';
  }

  @override
  String searchBatchDeleteFailed(Object error) {
    return '刪除失敗: $error';
  }

  @override
  String searchBatchSetNoteSuccess(Object count) {
    return '成功為 $count 筆記帳設定備註';
  }

  @override
  String searchBatchSetNoteFailed(Object error) {
    return '設定備註失敗: $error';
  }

  @override
  String searchBatchChangeCategorySuccess(Object count) {
    return '成功為 $count 筆記帳調整分類';
  }

  @override
  String searchBatchChangeCategoryFailed(Object error) {
    return '調整分類失敗: $error';
  }

  @override
  String searchResultsCount(int count) {
    return '共 $count 條結果';
  }

  @override
  String get searchSummaryIncome => '收入';

  @override
  String get searchSummaryExpense => '支出';

  @override
  String get searchFilterTitle => '篩選';

  @override
  String get searchAmountFilter => '金額篩選';

  @override
  String get searchDateFilter => '時間篩選';

  @override
  String get searchStartDate => '開始日期';

  @override
  String get searchEndDate => '結束日期';

  @override
  String get searchNotSet => '未設定';

  @override
  String get searchClearFilter => '清空篩選';

  @override
  String get searchBatchCategoryTransferError => '選中的交易包含轉帳，無法修改分類';

  @override
  String get searchBatchCategoryTypeError => '選中的交易類型不一致，請選擇全部為收入或全部為支出的交易';

  @override
  String get searchDateStart => '開始';

  @override
  String get searchDateEnd => '結束';

  @override
  String get analyticsMonth => '月';

  @override
  String get analyticsYear => '年';

  @override
  String get analyticsAll => '全部';

  @override
  String get analyticsCategoryRanking => '分類排行';

  @override
  String get analyticsTotalAmount => '總計';

  @override
  String get analyticsNoDataSubtext => '可左右滑動切換週期，或點擊按鈕切換收入/支出';

  @override
  String get analyticsSwipeHint => '左右滑動切換週期';

  @override
  String analyticsSwitchTo(String type) {
    return '切換到$type';
  }

  @override
  String get analyticsTipHeader => '提示：頂部膠囊可切換月/年/全部';

  @override
  String get analyticsSwipeToSwitch => '橫滑切換';

  @override
  String get analyticsAllYears => '全部年份';

  @override
  String get analyticsToday => '今天';

  @override
  String get splashAppName => '蜜蜂記帳';

  @override
  String get splashSlogan => '一筆一蜜';

  @override
  String get splashSecurityTitle => '開源資料安全';

  @override
  String get splashSecurityFeature1 => '• 資料本地儲存，隱私完全自控';

  @override
  String get splashSecurityFeature2 => '• 開源程式碼透明，安全值得信賴';

  @override
  String get splashSecurityFeature3 => '• 可選雲端同步，多裝置資料一致';

  @override
  String get splashPreparingRecords => '正在準備你的記錄';

  @override
  String get splashSecuritySummary => '本機儲存 · 開源透明';

  @override
  String get splashSecurityCaption => '雲端同步由你選擇，資料始終由你掌握';

  @override
  String get splashSecurityLocalTitle => '資料本機儲存';

  @override
  String get splashSecurityOpenTitle => '開源程式碼透明';

  @override
  String get splashSecuritySyncTitle => '可選雲端同步';

  @override
  String get splashSecurityFootnote => '無需帳號也能開始記錄，雲端同步由你選擇。';

  @override
  String get splashInitializing => '正在初始化資料...';

  @override
  String get ledgersTitle => '帳本管理';

  @override
  String get ledgersNew => '新建帳本';

  @override
  String get ledgersClear => '清空當前帳本';

  @override
  String ledgersClearMessage(Object name) {
    return '確定要清空帳本「$name」的所有帳單嗎？此操作不可復原。\n帳本本身會保留，僅刪除帳單資料。';
  }

  @override
  String get ledgerDefaultName => '預設帳本';

  @override
  String get ledgersEdit => '編輯帳本';

  @override
  String get ledgersDelete => '刪除帳本';

  @override
  String get ledgersDeleteConfirm => '刪除帳本';

  @override
  String get ledgersDeleteMessage => '確定要刪除該帳本及其全部記錄嗎？此操作不可復原。\\n若雲端存在備份，也會一併刪除。';

  @override
  String get ledgersDeleted => '已刪除';

  @override
  String get ledgersDeleteFailed => '刪除失敗';

  @override
  String get ledgersClearTitle => '清空帳本';

  @override
  String get ledgersClearSuccess => '帳本已清空';

  @override
  String get ledgersDeleteLocal => '僅刪除本地帳本';

  @override
  String get ledgersDeleteLocalTitle => '刪除本地帳本';

  @override
  String ledgersDeleteLocalMessage(Object name) {
    return '確定要刪除本地帳本「$name」嗎？\n雲端備份會保留，您可以隨時恢復。';
  }

  @override
  String get ledgersDeleteLocalSuccess => '本地帳本已刪除';

  @override
  String get ledgersName => '名稱';

  @override
  String get ledgersDefaultLedgerName => '預設帳本';

  @override
  String get ledgersCurrency => '幣種';

  @override
  String get ledgersMonthStartDay => '每月起始日';

  @override
  String get ledgersMonthStartDayHint => '統計與預算按該日作為每月週期起點（1-28）';

  @override
  String get ledgersMonthStartDayNatural => '1日（自然月）';

  @override
  String ledgersMonthStartDayValue(int day) {
    return '每月$day日';
  }

  @override
  String get ledgersSelectCurrency => '選擇幣種';

  @override
  String get ledgersSearchCurrency => '搜尋：中文或代碼';

  @override
  String get ledgersCreate => '建立';

  @override
  String get ledgersActions => '操作';

  @override
  String ledgersRecords(String count) {
    return '筆數：$count';
  }

  @override
  String ledgersBalance(String balance) {
    return '餘額：$balance';
  }

  @override
  String get ledgerCardDownloadCloud => '下載雲帳本';

  @override
  String get ledgersLocal => '本地帳本';

  @override
  String get ledgersRemote => '雲端帳本';

  @override
  String get ledgersEmpty => '暫無帳本';

  @override
  String get ledgersRestoreAll => '全部恢復';

  @override
  String ledgersSwitched(String name) {
    return '已切換到帳本「$name」';
  }

  @override
  String get ledgersDownloadTitle => '下載帳本';

  @override
  String ledgersDownloadMessage(String name) {
    return '確認下載帳本「$name」到本地？';
  }

  @override
  String get ledgersDownloading => '下載中...';

  @override
  String ledgersDownloadSuccess(String name) {
    return '帳本「$name」下載成功';
  }

  @override
  String get ledgersDownload => '下載';

  @override
  String get ledgersDeleteRemote => '刪除雲端帳本';

  @override
  String get ledgersDeleteRemoteConfirm => '刪除雲端帳本';

  @override
  String ledgersDeleteRemoteMessage(String name) {
    return '確認刪除雲端帳本「$name」？此操作無法復原。';
  }

  @override
  String get ledgersDeleting => '刪除中...';

  @override
  String get ledgersDeleteRemoteSuccess => '已刪除雲端帳本';

  @override
  String get ledgersCannotDeleteLastOne => '無法刪除最後一個帳本';

  @override
  String get ledgersRestoreAllTitle => '批次恢復';

  @override
  String ledgersRestoreAllMessage(int count) {
    return '確認恢復所有雲端帳本？共 $count 個。';
  }

  @override
  String get ledgersRestoring => '恢復中...';

  @override
  String get ledgersRestoreComplete => '恢復完成';

  @override
  String ledgersRestoreResult(int success, int failed) {
    return '成功: $success，失敗: $failed';
  }

  @override
  String get categoryTitle => '分類管理';

  @override
  String get categoryIconGroupBasic => '基礎';

  @override
  String get categoryIconGroupFoodDining => '餐飲美食';

  @override
  String get categoryIconGroupTransportation => '交通出行';

  @override
  String get categoryIconGroupShopping => '購物消費';

  @override
  String get categoryIconGroupHomeLiving => '居住生活';

  @override
  String get categoryIconGroupCommunicationDevices => '通訊裝置';

  @override
  String get categoryIconGroupEntertainmentLeisure => '娛樂休閒';

  @override
  String get categoryIconGroupHealthMedical => '健康醫療';

  @override
  String get categoryIconGroupEducationLearning => '教育學習';

  @override
  String get categoryIconGroupPetsAnimals => '寵物動物';

  @override
  String get categoryIconGroupClothingBeauty => '服飾美容';

  @override
  String get categoryIconGroupOtherMiscellaneous => '其他雜項';

  @override
  String get categoryIconGroupWorkCareer => '工作職業';

  @override
  String get categoryIconGroupFinance => '金融理財';

  @override
  String get categoryIconGroupRewardsGifts => '獎勵禮品';

  @override
  String get categoryIconGroupInvestmentReturns => '投資收益';

  @override
  String get categoryIconGroupOtherIncome => '其他收入';

  @override
  String get categoryGenerateDefault => '補充預設分類';

  @override
  String get categoryGenerateDefaultFlat => '一級分類';

  @override
  String get categoryGenerateDefaultHierarchical => '二級分類';

  @override
  String get categoryGenerateDefaultHint => '現有分類會保留，同名的預設分類會略過。';

  @override
  String categoryGenerateDefaultSuccess(int count) {
    return '已產生 $count 個預設分類';
  }

  @override
  String get categoryGenerateDefaultNoChanges => '預設分類已存在，無需產生';

  @override
  String get categoryGenerateDefaultFailed => '產生預設分類失敗，請重試';

  @override
  String get categoryNew => '新建分類';

  @override
  String get categoryExpense => '支出分類';

  @override
  String get categoryIncome => '收入分類';

  @override
  String get categoryEmpty => '暫無分類';

  @override
  String get categoryDefault => '預設分類';

  @override
  String get categoryReorderTip => '長按分類可拖曳調整順序';

  @override
  String categoryLoadFailed(String error) {
    return '載入失敗: $error';
  }

  @override
  String get iconPickerTitle => '選擇圖示';

  @override
  String get iconCategoryTransport => '交通';

  @override
  String get iconCategoryShopping => '購物';

  @override
  String get iconCategoryEntertainment => '娛樂';

  @override
  String get iconCategoryLife => '生活';

  @override
  String get iconCategoryHealth => '健康';

  @override
  String get iconCategoryEducation => '學習';

  @override
  String get iconCategoryWork => '工作';

  @override
  String get iconCategoryFinance => '理財';

  @override
  String get iconCategoryReward => '獎勵';

  @override
  String get iconCategoryOther => '其他';

  @override
  String get iconCategoryDining => '餐飲';

  @override
  String get importTitle => '匯入帳單';

  @override
  String get importBillType => '帳單類型';

  @override
  String get importBillTypeGeneric => '通用CSV';

  @override
  String get importBillTypeAlipay => '支付寶';

  @override
  String get importBillTypeWechat => '微信';

  @override
  String get importChooseFile => '選擇檔案';

  @override
  String get importNoFileSelected => '未選擇檔案';

  @override
  String get importHint => '提示：請選擇一個檔案開始匯入（支援 CSV/TSV/XLSX）';

  @override
  String get importReading => '讀取檔案中…';

  @override
  String get importPreparing => '準備中…';

  @override
  String importColumnNumber(Object number) {
    return '第$number列';
  }

  @override
  String get importConfirmMapping => '確認對應';

  @override
  String get importCategoryMapping => '分類對應';

  @override
  String get importNoDataParsed => '未解析到任何資料，請返回上一頁檢查 CSV 內容或分隔符。';

  @override
  String get importFieldDate => '日期';

  @override
  String get importFieldType => '類型';

  @override
  String get importFieldAmount => '金額';

  @override
  String get importFieldCategory => '分類';

  @override
  String get importFieldAccount => '帳戶';

  @override
  String get importFieldNote => '備註';

  @override
  String get importPreview => '資料預覽';

  @override
  String importPreviewLimit(Object shown, Object total) {
    return '僅預覽前 $shown 行，共 $total 行';
  }

  @override
  String get importCategoryNotSelected => '未選擇\"分類\"列，請點擊\"上一步\"返回並設定\"分類\"的列，再繼續。';

  @override
  String get importCategoryMappingDescription => '請將左側\"源分類名\"對應到系統內已有分類（或保持原名自動建立/合併）';

  @override
  String get importKeepOriginalName => '保持原名（自動建立/合併）';

  @override
  String importProgress(Object fail, Object ok) {
    return '匯入中… 成功 $ok，失敗 $fail';
  }

  @override
  String get importCancelImport => '取消匯入';

  @override
  String get importCompleteTitle => '匯入完成';

  @override
  String get importSelectCategoryFirst => '請先選擇\"分類\"列再繼續';

  @override
  String get importNextStep => '下一步';

  @override
  String get importPreviousStep => '上一步';

  @override
  String get importStartImport => '開始匯入';

  @override
  String get importAutoDetect => '自動檢測';

  @override
  String get importInProgress => '正在匯入…';

  @override
  String importProgressDetail(Object done, Object fail, Object ok, Object total) {
    return '已完成：$done/$total，成功 $ok，失敗 $fail';
  }

  @override
  String get importBackgroundImport => '背景匯入';

  @override
  String get importCancelled => '（已取消）';

  @override
  String importCompleted(Object cancelled, Object fail, Object ok) {
    return '匯入完成$cancelled：成功 $ok 條，失敗 $fail 條';
  }

  @override
  String importSkippedNonTransactionTypes(int count) {
    return '跳過 $count 條非收支記錄（債務等）';
  }

  @override
  String importTransactionFailed(Object error) {
    return '匯入失敗，已回滾所有更改：$error';
  }

  @override
  String importFileOpenError(String error) {
    return '無法開啟檔案選擇器：$error';
  }

  @override
  String get mineTitle => '我的';

  @override
  String get mineReminder => '提醒設定';

  @override
  String get mineImport => '匯入資料';

  @override
  String get mineExport => '匯出資料';

  @override
  String get mineCloud => '雲服務';

  @override
  String get mineUpdate => '檢查更新';

  @override
  String get mineLanguageSettings => '語言';

  @override
  String get languageTitle => '語言設定';

  @override
  String get languageChinese => '中文';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSystemDefault => '跟隨系統';

  @override
  String get deleteConfirmTitle => '刪除確認';

  @override
  String get deleteConfirmMessage => '確定要刪除這條記帳嗎？';

  @override
  String get mineSlogan => '蜜蜂記帳，一筆一蜜';

  @override
  String get mineDisplayNameEditTitle => '設定暱稱';

  @override
  String get mineDisplayNameHint => '輸入暱稱';

  @override
  String get mineDisplayNameSaved => '暱稱已更新';

  @override
  String get mineGreetingMorning => '早安';

  @override
  String get mineGreetingNoon => '中午好';

  @override
  String get mineGreetingAfternoon => '午安';

  @override
  String get mineGreetingEvening => '晚安';

  @override
  String get mineGreetingNight => '夜深了';

  @override
  String mineGreetingNamed(String greeting, String name) {
    return '$greeting，$name';
  }

  @override
  String get mineProfileEditTitle => '編輯資料';

  @override
  String get headerSkinTitle => '皮膚';

  @override
  String get headerSkinSubtitle => '跟隨主題色,疊在頁首之上';

  @override
  String get headerSkinGroupBasic => '基礎';

  @override
  String get headerSkinGroupAnniversary => '週年紀念';

  @override
  String get headerSkinGroupGradient => '漸層';

  @override
  String get headerSkinGroupScene => '場景';

  @override
  String get headerSkinGroupPattern => '圖案';

  @override
  String get headerSkinGroupGeometric => '幾何藝術';

  @override
  String get headerSkinNone => '純色';

  @override
  String get headerSkinAnniversary => '一歲星座';

  @override
  String get headerSkinAnnivCake => '週年蛋糕';

  @override
  String get headerSkinTabAll => '全部';

  @override
  String get headerSkinTabAnimated => '動態';

  @override
  String get headerSkinTabStatic => '靜態';

  @override
  String get headerSkinAnimatedBadge => '動';

  @override
  String get headerSkinFixedPalette => '自帶配色';

  @override
  String personalizeLockedBySkin(String skin) {
    return '目前皮膚「$skin」自帶配色,主題色已隨皮膚設定,暫不可更改。換回其它皮膚即可恢復你原來的顏色。';
  }

  @override
  String get personalizeFixedSkinAction => '換皮膚';

  @override
  String get headerSkinAurora => '極光';

  @override
  String get headerSkinMountains => '山巒';

  @override
  String get headerSkinBokeh => '光斑';

  @override
  String get headerSkinWaves => '波浪';

  @override
  String get headerSkinSunset => '日落';

  @override
  String get headerSkinClouds => '雲朵';

  @override
  String get headerSkinExample => '示例';

  @override
  String get headerSkinHoneycomb => '蜂巢';

  @override
  String get headerSkinStarry => '星河';

  @override
  String get headerSkinStripes => '斜紋';

  @override
  String get headerSkinSkyline => '城市';

  @override
  String get headerSkinSakura => '櫻花';

  @override
  String get headerSkinMeteor => '流星';

  @override
  String get headerSkinMemphis => '孟菲斯';

  @override
  String get headerSkinSilk => '絲帶';

  @override
  String get headerSkinBubbles => '氣泡';

  @override
  String get headerSkinGalaxy => '星系';

  @override
  String get headerSkinLowPoly => '低多邊形';

  @override
  String get headerSkinPrism => '稜鏡';

  @override
  String get headerSkinTerrazzo => '水磨石';

  @override
  String get mineAvatarTitle => '頭像設定';

  @override
  String get mineAvatarFromGallery => '從相簿選擇';

  @override
  String get mineAvatarFromCamera => '拍照';

  @override
  String get mineAvatarDelete => '刪除頭像';

  @override
  String get annualInviteName => '一筆一光年';

  @override
  String get annualInviteDay => '你點亮了 1 天';

  @override
  String annualInviteYear(String year) {
    return '$year 年度帳單';
  }

  @override
  String annualInviteDays(String days) {
    return '你點亮了 $days 天';
  }

  @override
  String annualInviteEntries(String entries) {
    return '你記下的 $entries 筆收支，連成了星圖。';
  }

  @override
  String get annualInviteShort => '每一筆，都是一顆星';

  @override
  String get annualInviteOne => '這一筆，也值得記住';

  @override
  String get annualInviteQuiet => '你的年度星圖已就緒';

  @override
  String get annualInvitePrivacy => '回顧這一年，金額預設隱藏。';

  @override
  String annualInviteStart(String year) {
    return '進入我的 $year';
  }

  @override
  String get annualInviteMute => '以後不再提醒我看年報';

  @override
  String get annualInviteMuted => '已關閉今後的年報提醒';

  @override
  String get annualInviteSetting => '跨年時提醒我查看年報';

  @override
  String get annualInviteUndo => '復原';

  @override
  String get annualInviteOpen => '查看';

  @override
  String get annualInviteClose => '收起本年度提示條';

  @override
  String get annualInviteFailed => '暫時無法開啟年報';

  @override
  String get annualInviteRetry => '重新載入';

  @override
  String get annualInviteReturn => '返回';

  @override
  String get annualInviteWait => '正在點亮星圖…';

  @override
  String get annualStoryTitle => '一筆一光年';

  @override
  String get annualStoryFailed => '暫時無法開啟沉浸版，請再試一次。';

  @override
  String get annualReportTitle => '年度帳單';

  @override
  String annualReportSubtitle(int year) {
    return '回顧你的$year年財務足跡';
  }

  @override
  String get annualReportEntrySubtitle => '生成專屬年度報告，分享你的記帳故事';

  @override
  String annualReportNoData(int year) {
    return '暫無$year年資料';
  }

  @override
  String get annualReportPage1Title => '年度總覽';

  @override
  String annualReportPage1Subtitle(int year) {
    return '$year年記帳之旅';
  }

  @override
  String get annualReportTotalDays => '記帳天數';

  @override
  String get annualReportTotalRecords => '記帳筆數';

  @override
  String get annualReportTotalIncome => '總收入';

  @override
  String get annualReportTotalExpense => '總支出';

  @override
  String get annualReportNetSavings => '年度結餘';

  @override
  String get annualReportPage2Title => '支出分析';

  @override
  String get annualReportPage2Subtitle => '你的錢花在哪了';

  @override
  String get annualReportPage3Title => '月度趨勢';

  @override
  String get annualReportPage3Subtitle => '12個月的收支變化';

  @override
  String get annualReportHighestMonth => '支出最高月份';

  @override
  String get annualReportLowestMonth => '支出最低月份';

  @override
  String get annualReportPage4Title => '特別時刻';

  @override
  String get annualReportPage4Subtitle => '那些值得銘記的帳單';

  @override
  String get annualReportLargestExpense => '年度最大支出';

  @override
  String get annualReportLargestIncome => '年度最大收入';

  @override
  String get annualReportFirstRecord => '第一筆記錄';

  @override
  String get annualReportPage5Title => '年度成就';

  @override
  String get annualReportPage5Subtitle => '你的記帳成就徽章';

  @override
  String get annualReportAchievementConsistent => '持之以恆';

  @override
  String annualReportAchievementConsistentDesc(int days) {
    return '連續記帳超過$days天';
  }

  @override
  String get annualReportAchievementSaver => '精打細算';

  @override
  String get annualReportAchievementSaverDesc => '年度結餘為正';

  @override
  String get annualReportAchievementDetail => '明察秋毫';

  @override
  String annualReportAchievementDetailDesc(int count) {
    return '記帳筆數超過$count筆';
  }

  @override
  String get annualReportShareButton => '生成分享海報';

  @override
  String get annualReportGenerating => '正在生成年度報告...';

  @override
  String get annualReportSaveSuccess => '年度報告海報已儲存';

  @override
  String get mineShareApp => '分享應用程式';

  @override
  String get mineShareWithFriends => '和好友分享蜜蜂記帳';

  @override
  String get mineCopyPromoText => '複製推廣文案';

  @override
  String get mineCopyPromoSubtitle => '一鍵複製分享給好友';

  @override
  String get mineShareGenerating => '正在生成分享海報...';

  @override
  String get sharePosterAppName => '蜜蜂記帳';

  @override
  String get sharePosterSlogan => '一筆一蜜，記錄美好生活';

  @override
  String get sharePosterFeature1 => '資料安全·你做主';

  @override
  String get sharePosterFeature2 => '完全開源·可審計';

  @override
  String get sharePosterFeature3 => 'AI智能記帳·圖片語音';

  @override
  String get sharePosterFeature4 => '拍照記帳·自動識別';

  @override
  String get sharePosterFeature5 => '多帳本·暗黑模式';

  @override
  String get sharePosterFeature6 => '自建雲同步·永久免費';

  @override
  String get sharePosterScanText => '掃碼訪問開源專案';

  @override
  String get appPromoTagOpenSource => '開源';

  @override
  String get appPromoTagFree => '免費';

  @override
  String get appPromoFooterText => '讓每一筆都有跡可循';

  @override
  String userProfileJourneyYears(int years) {
    return '記帳達人 $years 年';
  }

  @override
  String get userProfileJourneyOneYear => '記帳滿一年';

  @override
  String get userProfileJourneyHalfYear => '堅持記帳半年';

  @override
  String get userProfileJourneyThreeMonths => '記帳三個月';

  @override
  String get userProfileJourneyOneMonth => '記帳滿一個月';

  @override
  String get userProfileJourneyOneWeek => '記帳一週';

  @override
  String get userProfileJourneyStart => '開始記帳之旅';

  @override
  String get userProfileDailyAverage => '日均記帳';

  @override
  String get sharePosterSave => '儲存到相簿';

  @override
  String get sharePosterShare => '分享';

  @override
  String get sharePosterHideIncome => '隱藏收入';

  @override
  String get sharePosterShowIncome => '顯示收入';

  @override
  String get sharePosterSaveSuccess => '已儲存到相簿';

  @override
  String get shareGuidanceCopyText => '用蜜蜂記帳記錄生活，開源免費無廣告！🐝 下載地址：https://github.com/TNT-Likely/BeeCount';

  @override
  String get shareGuidanceCopied => '文案已複製';

  @override
  String get sharePosterSaveFailed => '儲存失敗';

  @override
  String get sharePosterPermissionDenied => '相簿權限被拒絕，請在設定中開啟';

  @override
  String get sharePosterGenerating => '生成中...';

  @override
  String get sharePosterGenerateFailed => '生成海報失敗，請重試';

  @override
  String get sharePosterNoLedger => '請先選擇一個帳本';

  @override
  String get sharePosterYearTitle => '我的記帳年度報告';

  @override
  String get sharePosterYearSubtitle => '用數據記錄生活 用理性規劃未來';

  @override
  String get sharePosterMonthTitle => '月度帳單報告';

  @override
  String get sharePosterMonthSubtitle => '精打細算 理性消費';

  @override
  String get sharePosterLedgerTitle => '帳本統計報告';

  @override
  String get sharePosterRecordDays => '記帳天數';

  @override
  String get sharePosterRecordCount => '記帳筆數';

  @override
  String get sharePosterTotalExpense => '總支出';

  @override
  String get sharePosterTotalIncome => '總收入';

  @override
  String get sharePosterYearBalance => '年度結餘';

  @override
  String get sharePosterYearDeficit => '年度赤字';

  @override
  String get sharePosterMonthBalance => '月度結餘';

  @override
  String get sharePosterBalance => '總結餘';

  @override
  String get sharePosterAvgMonthlyExpense => '月均支出';

  @override
  String get sharePosterAvgMonthlyIncome => '月均收入';

  @override
  String get sharePosterAvgDailyExpense => '日均支出';

  @override
  String get sharePosterMaxExpenseMonth => '支出最高月份';

  @override
  String get sharePosterTopExpense => 'TOP 3 支出';

  @override
  String get sharePosterCompareLastMonth => '環比上月';

  @override
  String get sharePosterIncreaseRate => '較上月增長';

  @override
  String get sharePosterDecreaseRate => '較上月減少';

  @override
  String get sharePosterSavedMoneyTitle => '恭喜！本月比上月省了';

  @override
  String get sharePosterLedgerName => '帳本名稱';

  @override
  String get sharePosterUnitDay => '天';

  @override
  String get sharePosterUnitCount => '筆';

  @override
  String get sharePosterUnitYuan => '元';

  @override
  String userProfilePosterStartDate(String date) {
    return '記帳始於 $date';
  }

  @override
  String get userProfilePosterRecordDays => '記帳天數';

  @override
  String get userProfilePosterDaysUnit => '天';

  @override
  String get userProfilePosterRecordCount => '記帳筆數';

  @override
  String get userProfilePosterCountUnit => '筆';

  @override
  String get userProfilePosterLedgerCount => '帳本數量';

  @override
  String get userProfilePosterLedgerUnit => '本';

  @override
  String get mineDaysCount => '記帳天數';

  @override
  String get mineTotalRecords => '總筆數';

  @override
  String get mineCurrentBalance => '帳本結餘';

  @override
  String get mineCloudService => '雲服務';

  @override
  String get mineCloudServiceLoading => '載入中…';

  @override
  String get mineCloudServiceOffline => '預設模式 (離線)';

  @override
  String get mineCloudServiceCustom => '自訂 Supabase';

  @override
  String get mineCloudServiceWebDAV => '自訂雲服務 (WebDAV)';

  @override
  String get mineSyncTitle => '同步';

  @override
  String get mineSyncNotLoggedIn => '未登入';

  @override
  String get mineSyncNotConfigured => '未設定雲端';

  @override
  String get mineSyncNoRemote => '雲端暫無資料';

  @override
  String mineSyncInSync(Object count) {
    return '已同步 (本地$count條)';
  }

  @override
  String get mineSyncInSyncSimple => '已同步';

  @override
  String mineSyncLocalNewer(Object count) {
    return '本機有更新 (本機$count條, 建議上傳)';
  }

  @override
  String get mineSyncLocalNewerSimple => '本機有更新';

  @override
  String get mineSyncCloudNewer => '雲端有更新 (建議下載同步)';

  @override
  String get mineSyncCloudNewerSimple => '雲端有更新';

  @override
  String get mineSyncDifferent => '本機與雲端有差異，建議下載對比';

  @override
  String get mineSyncError => '狀態取得失敗';

  @override
  String get mineSyncDetailTitle => '同步狀態詳情';

  @override
  String mineSyncLocalRecords(Object count) {
    return '本地記錄數: $count';
  }

  @override
  String mineSyncCloudRecords(Object count) {
    return '雲端記錄數: $count';
  }

  @override
  String mineSyncCloudLatest(Object time) {
    return '雲端最新記帳時間: $time';
  }

  @override
  String mineSyncLocalFingerprint(Object fingerprint) {
    return '本地指紋: $fingerprint';
  }

  @override
  String mineSyncCloudFingerprint(Object fingerprint) {
    return '雲端指紋: $fingerprint';
  }

  @override
  String mineSyncMessage(Object message) {
    return '說明: $message';
  }

  @override
  String get mineUploadTitle => '上傳';

  @override
  String get mineUploadNeedLogin => '需登入';

  @override
  String get mineUploadNeedCloudService => '僅限雲端服務模式可用';

  @override
  String get mineUploadInProgress => '正在上傳中…';

  @override
  String get mineUploadRefreshing => '重新整理中…';

  @override
  String get mineUploadSynced => '已同步';

  @override
  String get mineUploadSuccess => '已上傳';

  @override
  String get mineUploadSuccessMessage => '當前帳本已同步到雲端';

  @override
  String get mineDownloadTitle => '下載同步';

  @override
  String get mineDownloadNeedCloudService => '僅限雲端服務模式可用';

  @override
  String get mineDownloadComplete => '同步完成';

  @override
  String mineDownloadResult(Object inserted) {
    return '新增 $inserted 筆帳單';
  }

  @override
  String get mineLoginTitle => '登入';

  @override
  String get mineLoginSubtitle => '僅在同步時需要';

  @override
  String get cloudReloginTitle => '重新登入';

  @override
  String get cloudReloginSuccess => '已重新登入';

  @override
  String get cloudReloginFailed => '重新登入失敗';

  @override
  String get mineLoggedInEmail => '已登入';

  @override
  String get mineLogoutSubtitle => '點擊可退出登入';

  @override
  String get mineLogoutConfirmTitle => '退出登入';

  @override
  String get mineLogoutConfirmMessage => '確定要退出當前帳號登入嗎？\n退出後將無法使用雲同步功能。';

  @override
  String get mineLogoutButton => '退出';

  @override
  String get mineAutoSyncTitle => '自動同步帳本';

  @override
  String get mineAutoSyncSubtitle => '記帳後自動上傳到雲端';

  @override
  String get mineAutoSyncNeedLogin => '需登入後可開啟';

  @override
  String get mineImportProgressTitle => '後台匯入中…';

  @override
  String mineImportProgressSubtitle(Object done, Object fail, Object ok, Object total) {
    return '進度：$done/$total，成功 $ok，失敗 $fail';
  }

  @override
  String get mineImportCompleteTitle => '匯入完成';

  @override
  String get mineCategoryManagement => '分類管理';

  @override
  String get mineCategoryManagementSubtitle => '編輯自訂分類';

  @override
  String get mineCategoryMigration => '分類遷移';

  @override
  String get mineCategoryMigrationSubtitle => '將分類資料遷移到其他分類';

  @override
  String get mineRecurringTransactions => '週期帳單';

  @override
  String get mineRecurringTransactionsSubtitle => '管理週期性帳單';

  @override
  String get mineReminderSettings => '記帳提醒';

  @override
  String get mineReminderSettingsSubtitle => '設定每日記帳提醒';

  @override
  String get minePersonalize => '個性裝扮';

  @override
  String get mineDisplayScale => '顯示縮放';

  @override
  String get mineDisplayScaleSubtitle => '調整文字和介面元素大小';

  @override
  String get mineCheckUpdate => '檢測更新';

  @override
  String get mineCheckUpdateSubtitle => '正在檢查最新版本';

  @override
  String get mineUpdateDownload => '下載更新';

  @override
  String get mineFeedback => '問題回饋';

  @override
  String get mineFeedbackSubtitle => '提交問題或建議';

  @override
  String get feedbackChooseType => '選擇回饋類型';

  @override
  String get feedbackBug => 'Bug 回報';

  @override
  String get feedbackQuestion => '使用問題';

  @override
  String get feedbackFeature => '功能建議';

  @override
  String get feedbackBugHint => '回報閃退、錯誤或異常結果';

  @override
  String get feedbackQuestionHint => '詢問現有功能的使用方式';

  @override
  String get feedbackFeatureHint => '提出新功能或改善建議';

  @override
  String get mineHelp => '使用說明';

  @override
  String get helpCenterOpenInBrowser => '在瀏覽器中開啟';

  @override
  String get helpCenterLoadFailed => '載入失敗，請檢查網路';

  @override
  String get helpCenterRetry => '重試';

  @override
  String get mineHelpSubtitle => '查看使用文件和常見問題';

  @override
  String get mineSupportAuthor => '給專案 Star ⭐️';

  @override
  String mineSupportAuthorSubtitle(String count) {
    return '開源免費，已有 $count 人 Star';
  }

  @override
  String get githubStarGuideTitle => '如何給專案 Star';

  @override
  String get githubStarGuideContent => '點擊下方按鈕開啟 GitHub 頁面後，點擊圖中標註的位置即可完成 Star';

  @override
  String get githubStarGuideButton => '前往 GitHub';

  @override
  String get categoryEditTitle => '編輯分類';

  @override
  String get categoryNewTitle => '新建分類';

  @override
  String get categoryDetailTooltip => '分類詳情';

  @override
  String get categoryMigrationTooltip => '分類遷移';

  @override
  String get categoryMigrationTitle => '分類遷移';

  @override
  String get categoryMigrationDescription => '分類遷移說明';

  @override
  String get categoryMigrationDescriptionContent => '• 移轉所有個人帳本中直接記到來源分類的帳單。\n• 子分類及其帳單維持原樣。\n• 確認前請核對各帳本筆數，移轉後無法復原。';

  @override
  String get categoryMigrationTypeLabel => '選擇類型';

  @override
  String get categoryMigrationFromLabel => '遷出分類';

  @override
  String get categoryMigrationFromHint => '選擇要遷出的分類';

  @override
  String get categoryMigrationToLabel => '遷入分類';

  @override
  String get categoryMigrationToHint => '選擇遷入的分類';

  @override
  String get categoryMigrationToHintFirst => '請先選擇遷出分類';

  @override
  String get categoryMigrationStartButton => '開始遷移';

  @override
  String get categoryMigrationCannotTitle => '無法遷移';

  @override
  String get categoryMigrationCannotMessage => '選擇的分類無法進行遷移，請檢查分類狀態。';

  @override
  String get categoryExpenseType => '支出分類';

  @override
  String get categoryIncomeType => '收入分類';

  @override
  String get categoryDefaultTitle => '預設分類';

  @override
  String get categoryNameLabel => '分類名稱';

  @override
  String get categoryNameHint => '請輸入分類名稱';

  @override
  String get categoryNameRequired => '請輸入分類名稱';

  @override
  String get categoryNameTooLong => '分類名稱不能超過10個字';

  @override
  String get categoryNameDuplicate => '分類名稱已存在';

  @override
  String get categoryIconLabel => '分類圖示';

  @override
  String get categoryCustomIconTitle => '自訂圖示';

  @override
  String get categoryCustomIconTapToSelect => '點擊選擇圖片';

  @override
  String get categoryCustomIconTapToChange => '點擊更換圖片';

  @override
  String get categoryCustomIconError => '選擇圖片時出錯';

  @override
  String get categoryCustomIconRequired => '請選擇自訂圖示圖片';

  @override
  String get categoryCustomIconCrop => '裁剪圖示';

  @override
  String get categoryDangerousOperations => '危險操作';

  @override
  String get categoryDeleteTitle => '刪除分類';

  @override
  String get categoryDeleteSubtitle => '刪除後無法復原';

  @override
  String get categorySaveError => '儲存失敗';

  @override
  String categoryUpdated(Object name) {
    return '分類\"$name\"已更新';
  }

  @override
  String categoryCreated(Object name) {
    return '分類\"$name\"已建立';
  }

  @override
  String get categoryCannotDelete => '無法刪除';

  @override
  String categoryCannotDeleteMessage(int count) {
    return '該分類下還有 $count 筆交易記錄，請先處理這些記錄。';
  }

  @override
  String get categoryShare => '分享分類';

  @override
  String get categoryImport => '匯入分類';

  @override
  String get categoryClearUnused => '清理未使用分類';

  @override
  String get categoryClearUnusedTitle => '清理未使用分類';

  @override
  String categoryClearUnusedMessage(int count) {
    return '確定要刪除 $count 個未使用的分類嗎？此操作無法撤銷。';
  }

  @override
  String get categoryClearUnusedListTitle => '將被刪除的分類：';

  @override
  String get categoryClearUnusedEmpty => '沒有未使用的分類';

  @override
  String categoryClearUnusedSuccess(int count) {
    return '已刪除 $count 個分類';
  }

  @override
  String get categoryClearUnusedFailed => '清空失敗';

  @override
  String get categoryShareScopeTitle => '選擇分享範圍';

  @override
  String get categoryShareScopeExpense => '僅支出分類';

  @override
  String get categoryShareScopeIncome => '僅收入分類';

  @override
  String get categoryShareScopeAll => '全部分類';

  @override
  String categoryShareSuccess(Object path) {
    return '已儲存到 $path';
  }

  @override
  String get categoryShareSubject => 'BeeCount 分類配置';

  @override
  String get categoryShareFailed => '分享失敗';

  @override
  String get categoryImportInvalidFile => '請選擇分類包檔案（.zip）';

  @override
  String get categoryImportModeTitle => '選擇匯入模式';

  @override
  String get categoryImportModeMerge => '合併';

  @override
  String get categoryImportModeMergeDesc => '保留現有分類，新增不存在的';

  @override
  String get categoryImportModeOverwrite => '覆蓋';

  @override
  String get categoryImportModeOverwriteDesc => '預覽並刪除套件內收支類型下未使用的分類';

  @override
  String get categoryImportSuccess => '匯入成功';

  @override
  String categoryImportSuccessDetail(int imported, int skipped, int icons) {
    return '已匯入 $imported 個分類，跳過 $skipped 個，匯入 $icons 個圖示';
  }

  @override
  String get categoryImportFailed => '匯入失敗';

  @override
  String get categoryDeleteConfirmTitle => '刪除分類';

  @override
  String categoryDeleteConfirmMessage(Object name) {
    return '確定要刪除分類\"$name\"嗎？此操作無法撤銷。';
  }

  @override
  String get categoryDeleteError => '刪除失敗';

  @override
  String categoryDeleted(Object name) {
    return '分類\"$name\"已刪除';
  }

  @override
  String get categoryManageChildren => '管理';

  @override
  String get categorySubCategoryTitle => '二級分類';

  @override
  String get categorySubCategoryDescriptionEnabled => '此分類屬於某個一級分類';

  @override
  String get categorySubCategoryDescriptionDisabled => '此分類為獨立的一級分類';

  @override
  String get categoryParentCategoryTitle => '父分類';

  @override
  String get categoryParentCategoryHint => '請選擇父分類';

  @override
  String get categorySelectParentTitle => '選擇父分類';

  @override
  String categorySubCategoryCreated(Object name) {
    return '已新增二級分類：$name';
  }

  @override
  String get categoryParentRequired => '請選擇父分類';

  @override
  String get categoryParentRequiredTitle => '錯誤';

  @override
  String get categoryExpenseList => '餐飲-交通-購物-娛樂-居家-家庭-通訊-水電-住房-醫療-教育-寵物-運動-數碼-旅行-煙酒-母嬰-美容-維修-社交-學習-汽車-打車-地鐵-外賣-物業-停車-捐贈-送禮-納稅-飲料-服裝-零食-發紅包-水果-遊戲-書-愛人-裝修-日用品-彩票-股票-社保-快遞-工作';

  @override
  String get categoryIncomeList => '工資-理財-收紅包-獎金-報銷-兼職-收禮-利息-退款-投資收益-二手轉賣-社會保障-退稅退費-公積金';

  @override
  String get categoryExpenseDining => '餐飲-早餐-午餐-晚餐-美團外賣-餓了麼外賣-京東外賣-餐廳-美食';

  @override
  String get categoryExpenseSnacks => '零食-餅乾-薯片-糖果-巧克力-堅果';

  @override
  String get categoryExpenseFruit => '水果-蘋果-香蕉-橙子-葡萄-西瓜-其他水果';

  @override
  String get categoryExpenseBeverage => '飲品-奶茶-咖啡-果汁-汽水-礦泉水';

  @override
  String get categoryExpensePastry => '糕點-蛋糕-麵包-甜點-曲奇';

  @override
  String get categoryExpenseCooking => '做飯食材-蔬菜-肉類-水產-調料-糧油';

  @override
  String get categoryExpenseShopping => '購物-服裝-鞋帽-包包-配飾-日用百貨';

  @override
  String get categoryExpensePets => '寵物-寵物食品-寵物用品-寵物醫療-寵物美容';

  @override
  String get categoryExpenseTransport => '交通-地鐵-公交-出租車-網約車-停車費-加油';

  @override
  String get categoryExpenseCar => '汽車-汽車保養-汽車維修-汽車保險-洗車-違章罰款';

  @override
  String get categoryExpenseClothing => '服飾-上衣-褲子-裙子-鞋子-服飾配件';

  @override
  String get categoryExpenseDailyGoods => '日用品-洗護用品-紙品-清潔用品-廚房用品';

  @override
  String get categoryExpenseEducation => '教育-學費-培訓費-書籍-文具-辦公用品';

  @override
  String get categoryExpenseInvestLoss => '投資虧損-股票虧損-基金虧損-其他投資虧損';

  @override
  String get categoryExpenseEntertainment => '娛樂-電影-KTV-遊樂場-酒吧-其他娛樂';

  @override
  String get categoryExpenseGame => '遊戲-遊戲儲值-遊戲裝備-遊戲會員';

  @override
  String get categoryExpenseHealthProducts => '保健品-維生素-保健食品-營養品';

  @override
  String get categoryExpenseSubscription => '訂閱服務-視頻會員-音樂會員-雲端儲存-其他訂閱';

  @override
  String get categoryExpenseSports => '運動-健身房-運動裝備-運動課程-戶外活動';

  @override
  String get categoryExpenseHousing => '住房-房租-物業費-房貸-裝修';

  @override
  String get categoryExpenseHome => '居家-傢俱-家電-裝飾品-床上用品';

  @override
  String get categoryExpenseBeauty => '美容-護膚品-化妝品-美容美髮-美甲';

  @override
  String get categoryIncomeSalary => '工資-基本工資-績效獎金-年終獎-加班費';

  @override
  String get categoryIncomeInvestment => '理財-基金收益-股票分紅-理財產品-其他理財';

  @override
  String get categoryIncomeRedPacket => '紅包-節日紅包-生日紅包-隨禮回禮';

  @override
  String get categoryIncomeBonus => '獎金-年度獎金-季度獎-項目獎金-其他獎金';

  @override
  String get categoryIncomeReimbursement => '報銷-差旅報銷-餐費報銷-其他報銷';

  @override
  String get categoryIncomePartTime => '兼職-兼職收入-外快';

  @override
  String get categoryIncomeGift => '禮金-結婚禮金-生日禮金-其他禮金';

  @override
  String get categoryIncomeInterest => '利息-銀行利息-其他利息';

  @override
  String get categoryIncomeRefund => '退款-購物退款-服務退款-其他退款';

  @override
  String get categoryIncomeInvestIncome => '投資收益-股票收益-基金投資-其他投資收益';

  @override
  String get categoryIncomeSecondHand => '二手交易-閒置物品-二手商品';

  @override
  String get categoryIncomeSocialBenefit => '社會福利-失業保險-生育津貼-其他補貼';

  @override
  String get categoryIncomeTaxRefund => '退稅-個稅退稅-其他退費';

  @override
  String get categoryIncomeProvidentFund => '公積金-公積金提取-公積金利息';

  @override
  String get personalizeTitle => '主題色';

  @override
  String get personalizeSubtitle => '選擇或自訂應用主題色';

  @override
  String get personalizeCustomColor => '選擇自訂顏色';

  @override
  String get personalizeCustomTitle => '自訂';

  @override
  String personalizeHue(Object value) {
    return '色相 ($value°)';
  }

  @override
  String personalizeSaturation(Object value) {
    return '飽和度 ($value%)';
  }

  @override
  String personalizeBrightness(Object value) {
    return '亮度 ($value%)';
  }

  @override
  String get personalizeSelectColor => '選擇此顏色';

  @override
  String get appearanceThemeMode => '外觀模式';

  @override
  String get appearanceThemeModeSystem => '跟隨系統';

  @override
  String get appearanceThemeModeLight => '亮色模式';

  @override
  String get appearanceThemeModeDark => '暗黑模式';

  @override
  String get appearanceDarkModePattern => '暗黑模式頂部圖案';

  @override
  String get appearancePatternNone => '無';

  @override
  String get appearancePatternIcons => '圖標平鋪';

  @override
  String get appearancePatternParticles => '粒子星星';

  @override
  String get appearancePatternHoneycomb => '蜂巢六邊形';

  @override
  String get appearanceAmountFormat => '餘額顯示格式';

  @override
  String get appearanceAmountFormatFull => '完整金額';

  @override
  String get appearanceAmountFormatFullDesc => '顯示完整金額，如 123,456.78';

  @override
  String get appearanceAmountFormatCompact => '簡潔顯示';

  @override
  String get appearanceAmountFormatCompactDesc => '大金額縮寫，如 12.3萬（僅對帳戶餘額生效）';

  @override
  String get appearanceSkinAnimation => '面板動效';

  @override
  String get appearanceSkinAnimationDesc => '關閉後動態面板停在靜止畫面，更省電';

  @override
  String get appearanceShowTransactionTime => '顯示交易時間';

  @override
  String get appearanceShowTransactionTimeDesc => '在帳單列表顯示時分，編輯時可選擇時間';

  @override
  String get appearanceNoteDisplay => '備註顯示方式';

  @override
  String get appearanceNoteDisplayCategory => '分類優先';

  @override
  String get appearanceNoteDisplayCategoryDesc => '顯示分類名,備註以括號附在後面';

  @override
  String get appearanceNoteDisplayNote => '備註優先';

  @override
  String get appearanceNoteDisplayNoteDesc => '有備註時顯示備註,無備註時顯示分類名';

  @override
  String get appearanceNoteHistory => '歷史備註';

  @override
  String get appearanceNoteHistoryScope => '顯示範圍';

  @override
  String get appearanceNoteHistoryScopeAllCategories => '全部分類';

  @override
  String get appearanceNoteHistoryScopeCurrentCategory => '目前分類';

  @override
  String get appearanceNoteHistorySort => '排序方式';

  @override
  String get appearanceNoteHistorySortFrequency => '使用頻次';

  @override
  String get appearanceNoteHistorySortRecent => '最近使用';

  @override
  String get appearanceNoteHistoryLimit => '顯示數量';

  @override
  String get appearanceNoteHistoryLimitHint => '可設定 1 至 100 筆';

  @override
  String get appearanceNoteHistoryLimitInvalid => '請輸入 1 至 100 的整數';

  @override
  String get appearanceColorScheme => '收支顏色方案';

  @override
  String get appearanceColorSchemeOn => '紅色收入 · 綠色支出';

  @override
  String get appearanceColorSchemeOff => '紅色支出 · 綠色收入';

  @override
  String get appearanceColorSchemeOnDesc => '紅色表示收入，綠色表示支出';

  @override
  String get appearanceColorSchemeOffDesc => '紅色表示支出，綠色表示收入';

  @override
  String fontSettingsCurrentScale(Object scale) {
    return '當前縮放：x$scale';
  }

  @override
  String get fontSettingsPreview => '即時預覽';

  @override
  String get fontSettingsPreviewText => '今天吃飯花了 23.50 元，記一筆；\n本月已記帳 45 天，共 320 條記錄；\n堅持就是勝利！';

  @override
  String fontSettingsCurrentLevel(Object level, Object scale) {
    return '當前檔位：$level  (倍率 x$scale)';
  }

  @override
  String get fontSettingsQuickLevel => '快速檔位';

  @override
  String get fontSettingsCustomAdjust => '自訂調整';

  @override
  String get fontSettingsDescription => '說明：此設定確保所有裝置在1.0倍時顯示效果一致，裝置差異已自動補償；調整數值可在一致基礎上進行個性化縮放。';

  @override
  String get fontSettingsExtraSmall => '極小';

  @override
  String get fontSettingsVerySmall => '很小';

  @override
  String get fontSettingsSmall => '較小';

  @override
  String get fontSettingsStandard => '標準';

  @override
  String get fontSettingsLarge => '較大';

  @override
  String get fontSettingsBig => '大';

  @override
  String get fontSettingsVeryBig => '很大';

  @override
  String get fontSettingsExtraBig => '極大';

  @override
  String get fontSettingsMoreStyles => '更多風格';

  @override
  String get fontSettingsPageTitle => '頁面標題';

  @override
  String get fontSettingsBlockTitle => '區塊標題';

  @override
  String get fontSettingsBodyExample => '正文範例';

  @override
  String get fontSettingsLabelExample => '標籤說明';

  @override
  String get fontSettingsStrongNumber => '強調數字';

  @override
  String get fontSettingsListTitle => '清單項標題';

  @override
  String get fontSettingsListSubtitle => '輔助說明文字';

  @override
  String get fontSettingsScreenInfo => '螢幕適配資訊';

  @override
  String get fontSettingsScreenDensity => '螢幕密度';

  @override
  String get fontSettingsScreenWidth => '螢幕寬度';

  @override
  String get fontSettingsDeviceScale => '裝置縮放';

  @override
  String get fontSettingsUserScale => '使用者縮放';

  @override
  String get fontSettingsFinalScale => '最終縮放';

  @override
  String get fontSettingsBaseDevice => '基準裝置';

  @override
  String get fontSettingsRecommendedScale => '建議縮放';

  @override
  String get fontSettingsYes => '是';

  @override
  String get fontSettingsNo => '否';

  @override
  String get fontSettingsScaleExample => '此方框和間距會根據裝置自動縮放';

  @override
  String get fontSettingsPreciseAdjust => '精確調整';

  @override
  String get fontSettingsResetTo1x => '重設到1.0x';

  @override
  String get fontSettingsAdaptBase => '適配基準';

  @override
  String get reminderTitle => '記帳提醒';

  @override
  String get reminderSubtitle => '設定每日記帳提醒時間';

  @override
  String get reminderDailyTitle => '每日記帳提醒';

  @override
  String get reminderDailySubtitle => '開啟後將在指定時間提醒您記帳';

  @override
  String get reminderDailyBody => '別忘了記錄今天的收支哦 💰';

  @override
  String get reminderTimeTitle => '提醒時間';

  @override
  String get commonSelectTime => '選擇時間';

  @override
  String get reminderTestNotification => '發送測試通知';

  @override
  String get reminderTestSent => '測試通知已發送';

  @override
  String get reminderTestTitle => '測試通知';

  @override
  String get reminderTestBody => '這是一條測試通知，點擊檢視效果';

  @override
  String get reminderCheckBattery => '檢查電池最佳化狀態';

  @override
  String get reminderBatteryStatus => '電池最佳化狀態';

  @override
  String reminderManufacturer(Object value) {
    return '裝置製造商: $value';
  }

  @override
  String reminderModel(Object value) {
    return '裝置型號: $value';
  }

  @override
  String reminderAndroidVersion(Object value) {
    return 'Android版本: $value';
  }

  @override
  String get reminderBatteryIgnored => '電池最佳化狀態: 已忽略 ✅';

  @override
  String get reminderBatteryNotIgnored => '電池最佳化狀態: 未忽略 ⚠️';

  @override
  String get reminderBatteryAdvice => '建議關閉電池最佳化以確保通知正常工作';

  @override
  String get reminderCheckChannel => '檢查通知頻道設定';

  @override
  String get reminderChannelStatus => '通知頻道狀態';

  @override
  String get reminderChannelEnabled => '頻道啟用: 是 ✅';

  @override
  String get reminderChannelDisabled => '頻道啟用: 否 ❌';

  @override
  String reminderChannelImportance(Object value) {
    return '重要性: $value';
  }

  @override
  String get reminderChannelSoundOn => '聲音: 開啟 🔊';

  @override
  String get reminderChannelSoundOff => '聲音: 關閉 🔇';

  @override
  String get reminderChannelVibrationOn => '震動: 開啟 📳';

  @override
  String get reminderChannelVibrationOff => '震動: 關閉';

  @override
  String get reminderChannelDndBypass => '勿擾模式: 可繞過';

  @override
  String get reminderChannelDndNoBypass => '勿擾模式: 不可繞過';

  @override
  String get reminderChannelAdvice => '⚠️ 建議設定：';

  @override
  String get reminderChannelAdviceImportance => '• 重要性：緊急或高';

  @override
  String get reminderChannelAdviceSound => '• 開啟聲音和震動';

  @override
  String get reminderChannelAdviceBanner => '• 允許橫幅通知';

  @override
  String get reminderChannelAdviceXiaomi => '• 小米手機需單獨設定每個頻道';

  @override
  String get reminderChannelGood => '✅ 通知頻道設定良好';

  @override
  String get reminderOpenAppSettings => '開啟應用程式設定';

  @override
  String get reminderAppSettingsMessage => '請在設定中允許通知、關閉電池最佳化';

  @override
  String get reminderDescription => '提示：開啟記帳提醒後，系統會在每天指定時間發送通知提醒您記錄收支。';

  @override
  String get reminderIOSInstructions => '🍎 iOS通知設定：\n• 設定 > 通知 > 蜜蜂記帳\n• 開啟\"允許通知\"\n• 設定通知樣式：橫幅或提醒\n• 開啟聲音和震動\n\n⚠️ 重要提示：\n• iOS本地通知依賴應用程序進程\n• 請勿在任務管理器中划掉應用\n• 應用在後台或前台時通知正常\n• 完全關閉應用會導致通知失效\n\n💡 使用建議：\n• 日常使用後直接按Home鍵退出\n• iOS會自動管理後台應用\n• 保持應用在後台即可收到提醒';

  @override
  String get reminderAndroidInstructions => '如果通知無法正常工作，請檢查：\n• 已允許應用程式發送通知\n• 關閉應用程式的電池最佳化/省電模式\n• 允許應用程式在背景執行和自啟動\n• Android 12+需要精確鬧鐘權限\n\n📱 小米手機特殊設定：\n• 設定 > 應用程式管理 > 蜜蜂記帳 > 通知管理\n• 點擊\"記帳提醒\"頻道\n• 設定重要性為\"緊急\"或\"高\"\n• 開啟\"橫幅通知\"、\"聲音\"、\"震動\"\n• 安全中心 > 應用程式管理 > 權限 > 自啟動\n\n🔒 鎖定背景方法：\n• 最近任務中找到蜜蜂記帳\n• 向下拉動應用程式卡片顯示鎖定圖示\n• 點擊鎖定圖示防止被清理';

  @override
  String get categoryDetailLoadFailed => '載入失敗';

  @override
  String get categoryDetailSummaryTitle => '分類匯總';

  @override
  String get categoryDetailTotalCount => '總筆數';

  @override
  String get categoryDetailTotalAmount => '總金額';

  @override
  String get categoryDetailAverageAmount => '平均金額';

  @override
  String get categoryDetailSortTitle => '排序';

  @override
  String get categoryDetailSortTimeDesc => '時間↓';

  @override
  String get categoryDetailSortTimeAsc => '時間↑';

  @override
  String get categoryDetailSortAmountDesc => '金額↓';

  @override
  String get categoryDetailSortAmountAsc => '金額↑';

  @override
  String get categoryDetailNoTransactions => '暫無交易記錄';

  @override
  String get categoryDetailNoTransactionsSubtext => '該分類下還沒有任何交易記錄';

  @override
  String get categoryDetailDeleteFailed => '刪除失敗';

  @override
  String get categoryMigrationConfirmTitle => '確認遷移';

  @override
  String categoryMigrationConfirmMessage(Object count, Object fromName, Object toName) {
    return '確定要將「$fromName」的 $count 筆交易遷移到「$toName」嗎？\n\n此操作不可撤銷！';
  }

  @override
  String get categoryMigrationConfirmOk => '確認遷移';

  @override
  String get categoryMigrationCompleteTitle => '遷移完成';

  @override
  String categoryMigrationCompleteMessage(Object count, Object fromName, Object toName) {
    return '成功將 $count 筆交易從「$fromName」遷移到「$toName」。';
  }

  @override
  String get categoryMigrationFailedTitle => '遷移失敗';

  @override
  String categoryMigrationFailedMessage(Object error) {
    return '遷移過程中發生錯誤：$error';
  }

  @override
  String categoryMigrationTransactionLabel(int count) {
    return '$count筆';
  }

  @override
  String get mineImportCompleteAllSuccess => '全部成功';

  @override
  String get mineCheckUpdateDetecting => '檢測更新中...';

  @override
  String get mineCheckUpdateSubtitleDetecting => '正在檢查最新版本';

  @override
  String get mineUpdateDownloadTitle => '下載更新';

  @override
  String get cloudTest => '測試';

  @override
  String get cloudSwitched => '已切換';

  @override
  String get cloudSwitchFailed => '切換失敗';

  @override
  String get cloudSupabaseUrlLabel => 'Supabase URL';

  @override
  String get cloudSupabaseUrlHint => 'https://xxx.supabase.co';

  @override
  String get cloudAnonKeyLabel => 'Anon Key';

  @override
  String get cloudSelectServiceType => '選擇雲端服務類型';

  @override
  String get cloudMultiDeviceWarningTitle => '多裝置使用提醒';

  @override
  String get cloudMultiDeviceWarningMessage => '換裝置前記得先上傳，到新裝置後先下載再記帳。不要同時在兩台裝置上記同一個帳本。點擊查看詳情 →';

  @override
  String get cloudWebdavUrlLabel => 'WebDAV 伺服器地址';

  @override
  String get cloudWebdavUrlHint => 'https://dav.jianguoyun.com/dav/';

  @override
  String get cloudWebdavUsernameLabel => '使用者名稱';

  @override
  String get cloudWebdavPasswordLabel => '密碼';

  @override
  String get cloudWebdavPathHint => '/BeeCount';

  @override
  String get cloudS3EndpointLabel => '端點地址';

  @override
  String get cloudS3EndpointHint => 's3.amazonaws.com 或自訂端點';

  @override
  String get cloudS3RegionLabel => '區域';

  @override
  String get cloudS3RegionHint => 'us-east-1（留空自動）';

  @override
  String get cloudS3AccessKeyLabel => 'Access Key';

  @override
  String get cloudS3AccessKeyHint => '您的 Access Key ID';

  @override
  String get cloudS3SecretKeyLabel => 'Secret Key';

  @override
  String get cloudS3SecretKeyHint => '您的 Secret Access Key';

  @override
  String get cloudS3BucketLabel => '儲存桶名稱';

  @override
  String get cloudS3BucketHint => 'beecount-data';

  @override
  String get cloudS3UseSSLLabel => '使用 HTTPS';

  @override
  String get cloudS3PortLabel => '連接埠（選填）';

  @override
  String get cloudS3PortHint => '留空使用預設連接埠';

  @override
  String get cloudSupabaseBucketLabel => 'Storage Bucket 名稱';

  @override
  String get cloudSupabaseBucketHint => '留空使用預設值 beecount-backups';

  @override
  String get authRememberAccount => '記住帳號密碼';

  @override
  String get authRememberAccountHint => '下次登入時自動填入（僅Supabase）';

  @override
  String get cloudConfigSaved => '設定已儲存';

  @override
  String get cloudTestSuccess => '連接測試成功！';

  @override
  String get cloudTestFailed => '連接測試失敗，請檢查設定是否正確。';

  @override
  String get cloudTestError => '測試失敗';

  @override
  String get authLogin => '登入';

  @override
  String get authEmail => '電子郵件';

  @override
  String get authPassword => '密碼';

  @override
  String get authInvalidEmail => '請輸入有效的電子郵件地址';

  @override
  String get authNoAccountYet => '還沒有帳號？';

  @override
  String get authViewRegisterGuide => '查看註冊指引';

  @override
  String get authErrorInvalidCredentials => '電子郵件或密碼不正確。';

  @override
  String get authErrorEmailNotConfirmed => '電子郵件未驗證，請先到電子郵件完成驗證再登入。';

  @override
  String get authErrorRateLimit => '操作過於頻繁，請稍後再試。';

  @override
  String get authErrorNetworkIssue => '網路異常，請檢查網路後重試。';

  @override
  String get authErrorLoginFailed => '登入失敗，請稍後再試。';

  @override
  String get authErrorEmailInvalid => '電子郵件地址無效，請檢查是否拼寫有誤。';

  @override
  String get authErrorWeakPassword => '密碼過於簡單，請包含字母和數字，長度至少 6 位。';

  @override
  String get importSelectCsvFile => '請選擇檔案進行匯入（支援 CSV/TSV/XLSX 格式）';

  @override
  String get exportTitle => '匯出';

  @override
  String get exportDescription => '將所選帳本的帳單匯出為 CSV。';

  @override
  String get exportDateRange => '時間範圍';

  @override
  String get exportAllDates => '全部時間';

  @override
  String get exportThisMonth => '本月';

  @override
  String get exportLastMonth => '上月';

  @override
  String get exportCustomDates => '自訂';

  @override
  String get exportCustomDateRangeTitle => '自訂時間範圍';

  @override
  String get exportCountingTransactions => '正在統計帳單…';

  @override
  String get exportRetryCount => '重試';

  @override
  String get exportCountFailed => '無法統計帳單筆數。';

  @override
  String get exportEmptyRange => '該時間範圍內沒有帳單，CSV 將保留表頭。';

  @override
  String exportCountedButton(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '匯出 $countString 筆';
  }

  @override
  String exportCountedShareButton(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '匯出並分享 $countString 筆';
  }

  @override
  String get exportButtonIOS => '匯出並分享';

  @override
  String get exportButtonAndroid => '匯出資料';

  @override
  String exportSavedTo(String path) {
    return '已儲存到：$path';
  }

  @override
  String get exportCsvHeaderType => '類型';

  @override
  String get exportCsvHeaderCategory => '分類';

  @override
  String get exportCsvHeaderSubCategory => '二級分類';

  @override
  String get exportCsvHeaderAmount => '金額';

  @override
  String get exportCsvHeaderAccount => '帳戶';

  @override
  String get exportCsvHeaderFromAccount => '轉出帳戶';

  @override
  String get exportCsvHeaderToAccount => '轉入帳戶';

  @override
  String get exportCsvHeaderNote => '備註';

  @override
  String get exportCsvHeaderTime => '時間';

  @override
  String get exportCsvHeaderTags => '標籤';

  @override
  String get exportCsvHeaderAttachments => '附件';

  @override
  String get exportShareText => 'BeeCount 匯出檔案';

  @override
  String get exportSuccessTitle => '匯出成功';

  @override
  String exportSuccessMessageIOS(String path) {
    return '已儲存並可在分享歷史中找到：\n$path';
  }

  @override
  String exportSuccessMessageAndroid(String path) {
    return '已儲存到：\n$path';
  }

  @override
  String get exportFailedTitle => '匯出失敗';

  @override
  String get exportTypeIncome => '收入';

  @override
  String get exportTypeExpense => '支出';

  @override
  String get exportTypeTransfer => '轉帳';

  @override
  String get personalizeThemeHoney => '蜜蜂黃';

  @override
  String get personalizeThemeOrange => '火焰橙';

  @override
  String get personalizeThemeGreen => '琉璃綠';

  @override
  String get personalizeThemePurple => '青蓮紫';

  @override
  String get personalizeThemePink => '櫻緋紅';

  @override
  String get personalizeThemeBlue => '晴空藍';

  @override
  String get personalizeThemeMint => '林間月';

  @override
  String get personalizeThemeSand => '黃昏沙丘';

  @override
  String get personalizeThemeLavender => '雪與松';

  @override
  String get personalizeThemeSky => '迷霧仙境';

  @override
  String get personalizeThemeWarmOrange => '暖陽橘';

  @override
  String get personalizeThemeMintGreen => '薄荷青';

  @override
  String get personalizeThemeRoseGold => '玫瑰金';

  @override
  String get personalizeThemeDeepBlue => '深海藍';

  @override
  String get personalizeThemeMapleRed => '楓葉紅';

  @override
  String get personalizeThemeEmerald => '翡翠綠';

  @override
  String get personalizeThemeLavenderPurple => '薰衣草';

  @override
  String get personalizeThemeAmber => '琥珀黃';

  @override
  String get personalizeThemeRouge => '胭脂紅';

  @override
  String get personalizeThemeIndigo => '靛青藍';

  @override
  String get personalizeThemeOlive => '橄欖綠';

  @override
  String get personalizeThemeCoral => '珊瑚粉';

  @override
  String get personalizeThemeDarkGreen => '墨綠色';

  @override
  String get personalizeThemeViolet => '紫羅蘭';

  @override
  String get personalizeThemeSunset => '日落橙';

  @override
  String get personalizeThemePeacock => '孔雀藍';

  @override
  String get personalizeThemeLime => '檸檬綠';

  @override
  String get analyticsMonthlyAvg => '月均';

  @override
  String get analyticsDailyAvg => '日均';

  @override
  String get analyticsOverallAvg => '平均值';

  @override
  String get analyticsTotalIncome => '總收入： ';

  @override
  String get analyticsTotalExpense => '總支出： ';

  @override
  String get analyticsBalance => '結餘： ';

  @override
  String analyticsAvgIncome(String avgLabel) {
    return '$avgLabel收入： ';
  }

  @override
  String analyticsAvgExpense(String avgLabel) {
    return '$avgLabel支出： ';
  }

  @override
  String get analyticsExpense => '支出';

  @override
  String get analyticsIncome => '收入';

  @override
  String analyticsTotal(String type) {
    return '總$type： ';
  }

  @override
  String analyticsAverage(String avgLabel) {
    return '$avgLabel： ';
  }

  @override
  String get updateCheckTitle => '檢查更新';

  @override
  String updateNewVersionTitle(String version) {
    return '發現新版本 $version';
  }

  @override
  String get updateNoApkFound => '未找到APK下載連結';

  @override
  String get updateAlreadyLatest => '當前已是最新版本';

  @override
  String get updateCheckFailed => '檢查更新失敗';

  @override
  String get updatePermissionDenied => '權限被拒絕';

  @override
  String get updateUserCancelled => '使用者取消';

  @override
  String get updateDownloadTitle => '下載更新';

  @override
  String updateDownloading(String percent) {
    return '下載中: $percent%';
  }

  @override
  String get updateDownloadBackgroundHint => '可以將應用程式切換到背景，下載會繼續進行';

  @override
  String get updateCancelButton => '取消';

  @override
  String get updateBackgroundDownload => '背景下載';

  @override
  String get updateLaterButton => '稍後';

  @override
  String get updateDownloadButton => '下載';

  @override
  String get updateInstallingCachedApk => '正在安裝快取的APK';

  @override
  String get updateDownloadComplete => '下載完成';

  @override
  String get updateInstallStarted => '下載完成，安裝程式已啟動';

  @override
  String get updateInstallFailed => '安裝失敗';

  @override
  String get updateDownloadFailed => '下載失敗';

  @override
  String get updateInstallNow => '立即安裝';

  @override
  String get updateNotificationPermissionTitle => '通知權限被拒絕';

  @override
  String get updateCheckFailedTitle => '檢測更新失敗';

  @override
  String get updateDownloadFailedTitle => '下載失敗';

  @override
  String get updateGoToGitHub => '前往GitHub';

  @override
  String get updateCannotOpenLink => '無法開啟連結';

  @override
  String get updateManualVisit => '請手動在瀏覽器中存取：\\nhttps://github.com/TNT-Likely/BeeCount/releases';

  @override
  String get updateNoLocalApkTitle => '未找到更新包';

  @override
  String get updateInstallPackageTitle => '安裝更新包';

  @override
  String get updateMultiplePackagesTitle => '找到多個更新包';

  @override
  String get updateSearchFailedTitle => '查找失敗';

  @override
  String get updateFoundCachedPackageTitle => '發現已下載的更新包';

  @override
  String get updateIgnoreButton => '忽略';

  @override
  String get updateInstallFailedTitle => '安裝失敗';

  @override
  String get updateInstallFailedMessage => '無法啟動APK安裝程式，請檢查檔案權限。';

  @override
  String get updateErrorTitle => '錯誤';

  @override
  String get updateCheckingPermissions => '檢查權限...';

  @override
  String get updateCheckingCache => '檢查本地快取...';

  @override
  String get updatePreparingDownload => '準備下載...';

  @override
  String get updateUserCancelledDownload => '使用者取消下載';

  @override
  String get updateStartingInstaller => '正在啟動安裝...';

  @override
  String get updateInstallerStarted => '安裝程式已啟動';

  @override
  String get updateInstallationFailed => '安裝失敗';

  @override
  String get updateDownloadCompleted => '下載完成';

  @override
  String get updateDownloadCompletedManual => '下載完成，可以手動安裝';

  @override
  String get updateDownloadCompletedDialog => '下載完成，請手動安裝（彈窗異常）';

  @override
  String get updateDownloadCompletedContext => '下載完成，請手動安裝';

  @override
  String get updateDownloadFailedGeneric => '下載失敗';

  @override
  String get updateCheckingUpdate => '正在檢查更新...';

  @override
  String get updateCurrentLatestVersion => '當前已是最新版本';

  @override
  String get updateCheckFailedGeneric => '檢查更新失敗';

  @override
  String updateDownloadProgress(String percent) {
    return '下載中: $percent%';
  }

  @override
  String updateCheckingUpdateError(String error) {
    return '檢查更新失敗: $error';
  }

  @override
  String get updateNoLocalApkFoundMessage => '沒有找到已下載的更新包檔案。\n\n請先透過\"檢查更新\"下載新版本。';

  @override
  String updateInstallPackageFoundMessage(String fileName, String fileSize, String time) {
    return '找到更新包：\n\n檔案名：$fileName\n大小：${fileSize}MB\n下載時間：$time\n\n是否立即安裝？';
  }

  @override
  String updateMultiplePackagesFoundMessage(int count, String path) {
    return '找到 $count 個更新包檔案。\n\n建議使用最新下載的版本，或手動到檔案管理器中安裝。\n\n檔案位置：$path';
  }

  @override
  String updateSearchLocalApkError(String error) {
    return '查找本地更新包時發生錯誤：$error';
  }

  @override
  String updateCachedPackageFoundMessage(String fileName, String fileSize) {
    return '檢測到之前下載的更新包：\n\n檔案名：$fileName\n大小：${fileSize}MB\n\n是否立即安裝？';
  }

  @override
  String updateReadCachedPackageError(String error) {
    return '讀取快取更新包失敗：$error';
  }

  @override
  String get updateOk => '知道了';

  @override
  String get updateCannotOpenLinkTitle => '無法開啟連結';

  @override
  String get updateCachedVersionTitle => '發現已下載版本';

  @override
  String get updateCachedVersionMessage => '已找到之前下載的安裝包...點擊\\\"確定\\\"立即安裝，點擊\\\"取消\\\"關閉...';

  @override
  String get updateConfirmDownload => '立即下載並安裝';

  @override
  String get updateDownloadCompleteTitle => '下載完成';

  @override
  String get updateInstallConfirmMessage => '新版本已下載完成，是否立即安裝？';

  @override
  String get updateMirrorSelectTitle => '選擇下載加速器';

  @override
  String get updateMirrorSelectHint => '如果下載緩慢，可以選擇一個加速映像。點擊「測速」檢測各映像延遲。';

  @override
  String get updateMirrorTestButton => '測速';

  @override
  String updateMirrorTesting(int completed, int total) {
    return '正在測試 $completed/$total...';
  }

  @override
  String get updateMirrorDirectHint => '適合網路暢通的使用者';

  @override
  String updateDownloadMirror(String mirror) {
    return '下載源: $mirror';
  }

  @override
  String get updateMirrorSettingTitle => '下載加速器';

  @override
  String get updateNotificationPermissionGuideText => '下載進度通知被關閉，但不影響下載功能。如需檢視進度：';

  @override
  String get updateNotificationGuideStep1 => '進入系統設定 > 應用程式管理';

  @override
  String get updateNotificationGuideStep2 => '找到\\\"蜜蜂記帳\\\"應用程式';

  @override
  String get updateNotificationGuideStep3 => '開啟通知權限';

  @override
  String get updateNotificationGuideInfo => '即使不開啟通知，下載也會在背景正常進行';

  @override
  String get currencyCNY => '人民幣';

  @override
  String get currencyUSD => '美元';

  @override
  String get currencyEUR => '歐元';

  @override
  String get currencyJPY => '日元';

  @override
  String get currencyHKD => '港幣';

  @override
  String get currencyTWD => '新台幣';

  @override
  String get currencyGBP => '英鎊';

  @override
  String get currencyAUD => '澳元';

  @override
  String get currencyCAD => '加元';

  @override
  String get currencyKRW => '韓元';

  @override
  String get currencySGD => '新加坡元';

  @override
  String get currencyMYR => '馬來西亞令吉';

  @override
  String get currencyTHB => '泰銖';

  @override
  String get currencyIDR => '印尼盾';

  @override
  String get currencyPHP => '菲律賓披索';

  @override
  String get currencyVND => '越南盾';

  @override
  String get currencyINR => '印度盧比';

  @override
  String get currencyRUB => '俄羅斯盧布';

  @override
  String get currencyBYN => '白俄羅斯盧布';

  @override
  String get currencyNZD => '紐西蘭元';

  @override
  String get currencyCHF => '瑞士法郎';

  @override
  String get currencySEK => '瑞典克朗';

  @override
  String get currencyNOK => '挪威克朗';

  @override
  String get currencyDKK => '丹麥克朗';

  @override
  String get currencyBRL => '巴西雷亞爾';

  @override
  String get currencyMXN => '墨西哥披索';

  @override
  String get currencyTRY => '土耳其里拉';

  @override
  String get currencyZAR => '南非蘭特';

  @override
  String get currencyAED => '阿聯酋迪拉姆';

  @override
  String get currencySAR => '沙烏地里亞爾';

  @override
  String get currencyPLN => '波蘭茲羅提';

  @override
  String get currencyCZK => '捷克克朗';

  @override
  String get currencyHUF => '匈牙利福林';

  @override
  String get currencyARS => '阿根廷披索';

  @override
  String get currencyCLP => '智利披索';

  @override
  String get currencyCOP => '哥倫比亞披索';

  @override
  String get currencyPEN => '秘魯索爾';

  @override
  String get currencyEGP => '埃及鎊';

  @override
  String get currencyNGN => '奈及利亞奈拉';

  @override
  String get currencyKZT => '哈薩克坦吉';

  @override
  String get currencyUAH => '烏克蘭格里夫納';

  @override
  String get currencyILS => '以色列新謝克爾';

  @override
  String get currencyPKR => '巴基斯坦盧比';

  @override
  String get currencyBDT => '孟加拉塔卡';

  @override
  String get currencyLKR => '斯里蘭卡盧比';

  @override
  String get currencyMMK => '緬甸元';

  @override
  String get webdavConfiguredTitle => 'WebDAV 雲服務已設定';

  @override
  String get webdavConfiguredMessage => 'WebDAV 雲服務使用設定時提供的憑證，無需額外登入。';

  @override
  String get recurringTransactionTitle => '週期帳單';

  @override
  String get recurringTransactionAdd => '新增週期帳單';

  @override
  String get recurringTransactionEdit => '編輯週期帳單';

  @override
  String get recurringTransactionFrequency => '週期頻率';

  @override
  String get recurringTransactionDaily => '每天';

  @override
  String get recurringTransactionWeekly => '每週';

  @override
  String get recurringTransactionMonthly => '每月';

  @override
  String get recurringTransactionYearly => '每年';

  @override
  String get recurringTransactionInterval => '間隔';

  @override
  String get recurringTransactionDayOfMonth => '每月第幾天';

  @override
  String get recurringTransactionStartDate => '開始日期';

  @override
  String get recurringTransactionEndDate => '結束日期';

  @override
  String get recurringTransactionNoEndDate => '永久週期';

  @override
  String get recurringTransactionDeleteConfirm => '確定要刪除這個週期帳單嗎？';

  @override
  String get recurringTransactionEmpty => '暫無週期帳單';

  @override
  String get recurringTransactionEmptyHint => '點擊右上角 + 按鈕新增';

  @override
  String recurringTransactionEveryNDays(int n) {
    return '每 $n 天';
  }

  @override
  String recurringTransactionEveryNWeeks(int n) {
    return '每 $n 週';
  }

  @override
  String recurringTransactionEveryNMonths(int n) {
    return '每 $n 個月';
  }

  @override
  String recurringTransactionEveryNYears(int n) {
    return '每 $n 年';
  }

  @override
  String get recurringTransactionUsageTitle => '使用說明';

  @override
  String get recurringTransactionUsageContent => '週期記帳會在每次冷啟動進入 App 時自動掃描並產生帳單。設定日期後，系統會在該日期之後的冷啟動時建立對應帳單。例如：設定 11 月 27 日，則會在 11 月 27 日之後的首次啟動時自動記帳。';

  @override
  String get ledgerSelectTitle => '選擇帳本';

  @override
  String get ledgerSelect => '選擇帳本';

  @override
  String get syncNotConfiguredMessage => '未設定雲端';

  @override
  String get syncNotLoggedInMessage => '未登入';

  @override
  String get syncCloudBackupCorruptedMessage => '雲端備份內容無法解析，可能是早期版本編碼問題造成的損壞。請點擊\\\"上傳當前帳本到雲端\\\"覆蓋修復。';

  @override
  String get syncNoCloudBackupMessage => '雲端暫無備份';

  @override
  String get syncAccessDeniedMessage => '403 拒絕存取（檢查 storage RLS 策略與路徑）';

  @override
  String get cloudTestConnection => '測試連線';

  @override
  String get cloudLocalStorageTitle => '本機儲存';

  @override
  String get cloudLocalStorageSubtitle => '資料僅儲存在本機裝置';

  @override
  String get cloudCustomSupabaseTitle => '自訂 Supabase';

  @override
  String get cloudCustomSupabaseSubtitle => '點擊設定自建Supabase服務';

  @override
  String get cloudCustomWebdavTitle => '自訂 WebDAV';

  @override
  String get cloudCustomWebdavSubtitle => '點擊設定堅果雲/Nextcloud等';

  @override
  String get cloudCustomS3Title => 'S3 協議儲存';

  @override
  String get cloudCustomS3Subtitle => 'AWS S3 / Cloudflare R2 / MinIO';

  @override
  String get cloudBeeCountCloudTitle => 'BeeCount Cloud';

  @override
  String get cloudBeeCountCloudSubtitle => '自建雲服務 · 增量同步 · 多裝置協同';

  @override
  String get cloudConfigureBeeCountCloudTitle => '設定 BeeCount Cloud';

  @override
  String get cloudBeeCountCloudUrlLabel => '伺服器地址';

  @override
  String get cloudBeeCountCloudUrlHint => 'https://your-server.com';

  @override
  String get cloudBeeCountCloudApiPrefixLabel => 'API 前綴';

  @override
  String get cloudBeeCountCloudApiPrefixHint => '/api/v1';

  @override
  String get cloudBeeCountCloudEmailLabel => '電子郵件';

  @override
  String get cloudBeeCountCloudEmailHint => 'your@email.com';

  @override
  String get cloudBeeCountCloudPasswordLabel => '密碼';

  @override
  String get cloudBeeCountCloudPasswordHint => '輸入密碼';

  @override
  String get cloudBeeCountCloudLoginSuccess => '登入成功';

  @override
  String get cloudBeeCountCloudLoginFailed => '登入失敗';

  @override
  String get cloudBeeCountCloudSyncSubtitle => '增量同步 · 多裝置協同';

  @override
  String get cloudBeeCountCloudConnected => '已連接';

  @override
  String get cloudBeeCountCloudNotConnected => '未連接';

  @override
  String get cloudBeeCountCloudNotConnectedHint => '請先在雲服務設定中配置並登入';

  @override
  String get cloudBeeCountCloudAutoSync => '增量同步';

  @override
  String get cloudBeeCountCloudAutoSyncHint => '資料變更自動同步到雲端，無需手動操作';

  @override
  String get cloudBeeCountCloudMultiDevice => '多裝置協同';

  @override
  String get cloudBeeCountCloudMultiDeviceHint => '多台裝置間自動保持資料一致';

  @override
  String get cloudBeeCountCloudAttachment => '附件同步';

  @override
  String get cloudBeeCountCloudAttachmentHint => '帳單圖片等附件自動雲端備份';

  @override
  String get cloudTabOffline => '離線模式';

  @override
  String get cloudTabBackup => '備份同步';

  @override
  String get cloudTabCloudSync => '雲端協同';

  @override
  String get cloudIcloudSubtitle => '使用 Apple ID 自動同步';

  @override
  String get cloudIcloudNotAvailableTitle => 'iCloud 不可用';

  @override
  String get cloudIcloudNotAvailableMessage => '請在系統設定中登入 iCloud 帳戶後再試';

  @override
  String get cloudIcloudHelpTitle => 'iCloud 使用說明';

  @override
  String get cloudIcloudHelpPrerequisites => '前提條件';

  @override
  String get cloudIcloudHelpPrereq1 => '1. 裝置已登入 Apple ID';

  @override
  String get cloudIcloudHelpPrereq2 => '2. 已開啟 iCloud Drive';

  @override
  String get cloudIcloudHelpPrereq3 => '3. 裝置已連網';

  @override
  String get cloudIcloudHelpCheckTitle => '如何檢查 iCloud Drive';

  @override
  String get cloudIcloudHelpCheck1 => '1. 開啟「設定」';

  @override
  String get cloudIcloudHelpCheck2 => '2. 點擊頂部的 Apple ID';

  @override
  String get cloudIcloudHelpCheck3 => '3. 點擊「iCloud」';

  @override
  String get cloudIcloudHelpCheck4 => '4. 確保「iCloud 雲碟」已開啟';

  @override
  String get cloudIcloudHelpFaqTitle => '常見問題';

  @override
  String get cloudIcloudHelpFaq1 => '如果提示不可用，請檢查 iCloud Drive 是否開啟';

  @override
  String get cloudIcloudHelpFaq2 => '首次使用可能需要等待幾秒鐘初始化';

  @override
  String get cloudIcloudHelpFaq3 => '資料儲存在您的私人 iCloud 空間中';

  @override
  String get cloudIcloudHelpFaq4 => '同一 Apple ID 的裝置可自動同步';

  @override
  String get cloudIcloudHelpNote => 'iCloud 同步使用您的 Apple ID，無需額外設定';

  @override
  String get cloudSupabaseHelpTitle => 'Supabase 設定說明';

  @override
  String get cloudSupabaseHelpIntro => '什麼是 Supabase';

  @override
  String get cloudSupabaseHelpIntro1 => 'Supabase 是一個開源的後端即服務平台';

  @override
  String get cloudSupabaseHelpIntro2 => '提供免費方案，足夠個人使用';

  @override
  String get cloudSupabaseHelpIntro3 => '資料完全由您掌控';

  @override
  String get cloudSupabaseHelpSteps => '設定步驟';

  @override
  String get cloudSupabaseHelpStep1 => '1. 前往 supabase.com 註冊帳號';

  @override
  String get cloudSupabaseHelpStep2 => '2. 建立新專案（選擇免費方案）';

  @override
  String get cloudSupabaseHelpStep3 => '3. 進入專案設定 > API';

  @override
  String get cloudSupabaseHelpStep4 => '4. 複製 Project URL 和 anon key';

  @override
  String get cloudSupabaseHelpStep5 => '5. 貼到應用程式的設定中';

  @override
  String get cloudSupabaseHelpFaq => '常見問題';

  @override
  String get cloudSupabaseHelpFaq1 => '免費方案有 500MB 儲存空間';

  @override
  String get cloudSupabaseHelpFaq2 => '資料加密儲存，安全可靠';

  @override
  String get cloudSupabaseHelpFaq3 => '支援多裝置同步';

  @override
  String get cloudSupabaseHelpNote => '設定完成後需要註冊/登入帳號才能使用同步功能';

  @override
  String get cloudDetailedTutorial => '詳細教學';

  @override
  String get cloudWebdavHelpTitle => 'WebDAV 設定說明';

  @override
  String get cloudWebdavHelpIntro => '什麼是 WebDAV';

  @override
  String get cloudWebdavHelpIntro1 => 'WebDAV 是一種網路檔案通訊協定';

  @override
  String get cloudWebdavHelpIntro2 => '支援多種雲端硬碟和 NAS 裝置';

  @override
  String get cloudWebdavHelpIntro3 => '資料儲存在您自己的伺服器上';

  @override
  String get cloudWebdavHelpProviders => '支援的服務商';

  @override
  String get cloudWebdavHelpProvider1 => '• 堅果雲（推薦國內用戶）';

  @override
  String get cloudWebdavHelpProvider2 => '• Nextcloud / ownCloud';

  @override
  String get cloudWebdavHelpProvider3 => '• 群暉 / 威聯通 NAS';

  @override
  String get cloudWebdavHelpProvider4 => '• 其他支援 WebDAV 的服務';

  @override
  String get cloudWebdavHelpSteps => '設定步驟（以堅果雲為例）';

  @override
  String get cloudWebdavHelpStep1 => '1. 登入堅果雲網頁版';

  @override
  String get cloudWebdavHelpStep2 => '2. 點擊右上角帳戶名 > 帳戶資訊';

  @override
  String get cloudWebdavHelpStep3 => '3. 選擇「安全選項」標籤';

  @override
  String get cloudWebdavHelpStep4 => '4. 新增應用程式密碼（用於第三方應用程式）';

  @override
  String get cloudWebdavHelpStep5 => '5. 複製伺服器地址、帳號、應用程式密碼';

  @override
  String get cloudWebdavHelpNote => '建議使用應用程式專用密碼，而非帳號密碼';

  @override
  String get cloudS3HelpTitle => 'S3 儲存設定說明';

  @override
  String get cloudS3HelpIntro => '什麼是 S3';

  @override
  String get cloudS3HelpIntro1 => 'S3 是一種標準的物件儲存通訊協定';

  @override
  String get cloudS3HelpIntro2 => '支援多家雲端服務商';

  @override
  String get cloudS3HelpIntro3 => '資料儲存在您選擇的雲端服務中';

  @override
  String get cloudS3HelpProviders => '支援的服務商';

  @override
  String get cloudS3HelpProvider1 => '• AWS S3（Amazon Web Services）';

  @override
  String get cloudS3HelpProvider2 => '• Cloudflare R2（免費 10GB/月）';

  @override
  String get cloudS3HelpProvider3 => '• Backblaze B2（免費 10GB）';

  @override
  String get cloudS3HelpProvider4 => '• MinIO（自建服務）';

  @override
  String get cloudS3HelpProvider5 => '• 阿里雲 OSS';

  @override
  String get cloudS3HelpProvider6 => '• 騰訊雲 COS';

  @override
  String get cloudS3HelpProvider7 => '• 七牛雲 Kodo';

  @override
  String get cloudS3HelpSteps => '設定步驟（以 Cloudflare R2 為例）';

  @override
  String get cloudS3HelpStep1 => '1. 登入 Cloudflare 控制台';

  @override
  String get cloudS3HelpStep2 => '2. 進入 R2 > 建立儲存桶';

  @override
  String get cloudS3HelpStep3 => '3. 進入 R2 > 管理 R2 API 令牌';

  @override
  String get cloudS3HelpStep4 => '4. 建立 API 令牌並複製憑據';

  @override
  String get cloudS3HelpStep5 => '5. 貼上端點、存取金鑰、私密金鑰和儲存桶名稱';

  @override
  String get cloudS3HelpNote => '推薦使用 Cloudflare R2，提供 10GB 免費儲存且無流量費';

  @override
  String get cloudStatusNotTested => '未測試';

  @override
  String get cloudStatusNormal => '連線正常';

  @override
  String get cloudStatusFailed => '連線失敗';

  @override
  String get cloudCannotOpenLink => '無法開啟連結';

  @override
  String get cloudErrorAuthFailed => '認證失敗: API Key 無效';

  @override
  String cloudErrorServerStatus(String code) {
    return '伺服器返回狀態碼 $code';
  }

  @override
  String get cloudErrorWebdavNotSupported => '伺服器不支援 WebDAV 通訊協定';

  @override
  String get cloudErrorAuthFailedCredentials => '認證失敗: 使用者名稱或密碼錯誤';

  @override
  String get cloudErrorAccessDenied => '存取被拒絕: 請檢查權限';

  @override
  String cloudErrorPathNotFound(String path) {
    return '伺服器路徑不存在: $path';
  }

  @override
  String cloudErrorNetwork(String message) {
    return '網路錯誤: $message';
  }

  @override
  String get cloudTestSuccessTitle => '測試成功';

  @override
  String get cloudTestSuccessMessage => '連線正常，設定有效';

  @override
  String get cloudTestFailedTitle => '測試失敗';

  @override
  String get cloudTestFailedMessage => '連線失敗';

  @override
  String get cloudTestErrorTitle => '測試錯誤';

  @override
  String get cloudSwitchConfirmTitle => '切換雲端服務';

  @override
  String get cloudSwitchConfirmMessage => '切換雲端服務將登出目前帳號。確認切換？';

  @override
  String get cloudSwitchFailedTitle => '切換失敗';

  @override
  String get cloudSwitchFailedConfigMissing => '請先設定此雲端服務';

  @override
  String get cloudConfigInvalidTitle => '無效設定';

  @override
  String get cloudConfigInvalidMessage => '請填寫完整資訊';

  @override
  String get cloudSaveFailed => '儲存失敗';

  @override
  String cloudSwitchedTo(String type) {
    return '已切換至 $type';
  }

  @override
  String get cloudConfigureSupabaseTitle => '設定 Supabase';

  @override
  String get cloudConfigureWebdavTitle => '設定 WebDAV';

  @override
  String get cloudConfigureS3Title => '設定 S3';

  @override
  String get cloudSupabaseAnonKeyHintLong => '貼上完整的 anon key';

  @override
  String get cloudWebdavRemotePathHelp => '數據存储的远程目錄路径';

  @override
  String get cloudWebdavRemotePathLabel => '遠端路徑';

  @override
  String get cloudWebdavRemotePathHelperText => '資料儲存的遠端目錄路徑';

  @override
  String get accountsTitle => '資產管理';

  @override
  String get accountsEmptyMessage => '還沒有帳戶，點擊右上角添加';

  @override
  String get accountAddTooltip => '添加帳戶';

  @override
  String get accountAddButton => '添加帳戶';

  @override
  String get accountBalance => '餘額';

  @override
  String get accountUpdateBalance => '修改餘額';

  @override
  String get accountBalanceAdjustmentTitle => '確認餘額變更';

  @override
  String get accountBalanceAdjustmentChooseAction => '請選擇這次餘額變更的儲存方式';

  @override
  String get accountBalanceAdjustmentOnly => '僅修改餘額';

  @override
  String get accountBalanceAdjustmentOnlyMessage => '不會建立交易；歷史餘額趨勢會按新的餘額基準重新計算。';

  @override
  String get accountBalanceAdjustmentCreate => '產生平帳交易';

  @override
  String get accountBalanceAdjustmentCreateMessage => '同時新增一筆普通收入或支出，歸入「平帳」分類，並計入收支和預算統計。';

  @override
  String get accountBalanceAdjustmentConfirmOnly => '確認僅修改餘額';

  @override
  String get accountBalanceAdjustmentConfirmCreate => '確認並產生平帳交易';

  @override
  String get accountBalanceCurrent => '目前餘額';

  @override
  String get accountBalanceAfterAdjustment => '調整後餘額';

  @override
  String get accountBalanceDifference => '本次差額';

  @override
  String get accountBalanceUnchanged => '餘額沒有變化';

  @override
  String get accountEditTitle => '編輯帳戶';

  @override
  String get accountNewTitle => '新建帳戶';

  @override
  String get accountNameLabel => '帳戶名稱';

  @override
  String get accountNameHint => '例如：工商銀行、支付寶等';

  @override
  String get accountNameRequired => '請輸入帳戶名稱';

  @override
  String get accountNameDuplicate => '帳戶名稱已存在，請使用其他名稱';

  @override
  String get accountTypeLabel => '帳戶類型';

  @override
  String get accountTypeCash => '現金';

  @override
  String get accountTypeBankCard => '銀行卡';

  @override
  String get accountTypeCreditCard => '信用卡';

  @override
  String get accountTypeAlipay => '支付寶';

  @override
  String get accountTypeWechat => '微信';

  @override
  String get accountTypeOther => '其他';

  @override
  String get accountInitialBalance => '初始資金';

  @override
  String get accountInitialBalanceHint => '請輸入初始資金（可選）';

  @override
  String get accountDeleteWarningTitle => '確認刪除';

  @override
  String accountDeleteWarningMessage(int count) {
    return '該帳戶有 $count 筆關聯交易，刪除後交易記錄中的帳戶信息將被清空。確認刪除嗎？';
  }

  @override
  String get accountDeleteConfirm => '確認刪除該帳戶嗎？';

  @override
  String get accountSelectTitle => '選擇帳戶';

  @override
  String get accountNone => '不選擇帳戶';

  @override
  String get accountsEnableFeature => '啟用帳戶功能';

  @override
  String get accountHide => '隱藏帳戶';

  @override
  String get accountUnhide => '恢復帳戶';

  @override
  String get accountRestore => '恢復';

  @override
  String get accountHiddenTag => '已隱藏';

  @override
  String get accountHiddenSection => '已隱藏';

  @override
  String accountHiddenSectionSummary(int count, String total) {
    return '已隱藏 $count · 合計 $total';
  }

  @override
  String get accountHideConfirmTitle => '隱藏此帳戶？';

  @override
  String get accountHideConfirmBody => '隱藏後無法再記帳到它，新增記帳時也不再顯示；歷史交易與餘額保留，可隨時恢復。';

  @override
  String accountHideRecurringWarn(int count) {
    return '有 $count 個週期帳單在用此帳戶，隱藏後這些帳單將跳過產生，建議先改到其他帳戶。';
  }

  @override
  String get accountHideClearedDefault => '已取消其預設帳戶設定';

  @override
  String get accountHiddenToast => '已隱藏';

  @override
  String get accountRestoredToast => '已恢復';

  @override
  String get privacyOpenSourceUrlError => '無法打開鏈接';

  @override
  String get updateCorruptedFileTitle => '安裝包已損壞';

  @override
  String get updateCorruptedFileMessage => '檢測到之前下載的安裝包不完整或已損壞，是否刪除並重新下載？';

  @override
  String get welcomeTitle => '歡迎使用 BeeCount';

  @override
  String get welcomeDescription => '一個真正尊重您隱私的記帳應用';

  @override
  String get welcomeCurrencyDescription => '選擇您常用的貨幣，之後可以隨時在設定中更改';

  @override
  String get welcomeCreateDefaultLedger => '建立預設帳本';

  @override
  String get welcomePrivacyTitle => '開源透明 · 社群驅動';

  @override
  String get welcomePrivacyFeature1 => '100% 開源代碼，接受社區監督';

  @override
  String get welcomePrivacyFeature2 => '無隱私顧慮，資料完全本地儲存';

  @override
  String get welcomeOpenSourceFeature1 => '活躍的開發者社群，持續改進';

  @override
  String get welcomeViewGitHub => '訪問 GitHub 倉庫';

  @override
  String get welcomeCloudSyncTitle => '可選的雲端同步';

  @override
  String get welcomeCloudSyncDescription => 'BeeCount 支援多種同步方式，資料完全由你掌控';

  @override
  String get welcomeCloudSyncFeature1 => '完全離線使用，無需雲端服務';

  @override
  String get welcomeCloudSyncFeature2 => 'BeeCount Cloud 自建雲（多裝置即時協同 + Web 端）';

  @override
  String get welcomeCloudSyncFeature3 => 'iCloud / WebDAV / Supabase / S3 任選';

  @override
  String get widgetManagement => '桌面小組件';

  @override
  String get widgetManagementDesc => '在主屏幕快速查看收支情况';

  @override
  String get widgetPreview => '小組件預覽';

  @override
  String get widgetPreviewDesc => '小組件會自動顯示當前帳本的實際數據，主題色跟隨應用設置';

  @override
  String get widgetGalleryTitle => '組件庫';

  @override
  String get widgetGalleryDesc => '以下為示例效果，實際將顯示目前帳本的真實資料，主題色跟隨 App 設定';

  @override
  String get widgetGalleryGlanceTitle => '收支速覽';

  @override
  String get widgetGalleryGlanceDesc => '今日和本月收支一目了然';

  @override
  String get widgetGalleryNetWorthDesc => '總資產、總負債與淨值趨勢';

  @override
  String get widgetGalleryQuickAddTitle => '快速記帳';

  @override
  String get widgetGalleryQuickAddDesc => '查看常用分類，輕點卡片記一筆支出。';

  @override
  String get widgetGalleryBudgetDesc => '預算進度即時掌握';

  @override
  String get widgetGalleryRecentDesc => '快速查看最近幾筆帳單';

  @override
  String get widgetGalleryDashboardTitle => '綜合儀表盤';

  @override
  String get widgetDashboardTitle => '本月概覽';

  @override
  String get widgetGalleryDashboardDesc => '收支、趨勢與最近交易一屏看盡';

  @override
  String get widgetGalleryConsumptionRhythmDesc => '近 30 天消費節奏一眼看清';

  @override
  String get widgetGalleryBeeTrailDesc => '用蜂巢格養成每日記帳習慣';

  @override
  String get widgetSizeSmall => '小號';

  @override
  String get widgetSizeMedium => '中號';

  @override
  String get widgetSizeLarge => '大號';

  @override
  String get howToAddWidget => '如何添加小組件';

  @override
  String get iosWidgetStep1 => '長按主屏幕空白區域，進入編輯模式';

  @override
  String get iosWidgetStep2 => '點擊左上角的\"+\"按鈕';

  @override
  String get iosWidgetStep3 => '搜索並選擇\"蜜蜂記帳\"';

  @override
  String get iosWidgetStep4 => '選擇所需尺寸，將小工具加入主畫面';

  @override
  String get androidWidgetStep1 => '長按主屏幕空白區域';

  @override
  String get androidWidgetStep2 => '選擇\"小組件\"或\"Widgets\"';

  @override
  String get androidWidgetStep3 => '找到並長按\"蜜蜂記帳\"小組件';

  @override
  String get androidWidgetStep4 => '拖動到主屏幕合适位置';

  @override
  String get aboutWidget => '關于小組件';

  @override
  String get widgetDescription => '小工具顯示最近一次更新的帳本資料。語言和外觀設為跟隨系統時，可以在主畫面直接切換。';

  @override
  String get widgetQuickEntryTitle => '快捷記帳';

  @override
  String get widgetQuickEntryDesc => '輕點中型「收支速覽」左側記支出，右側記收入。「快速記帳」整張卡片都可以點按。轉帳可透過捷徑開啟 beecount://new?type=transfer。';

  @override
  String get appName => '蜜蜂記帳';

  @override
  String get monthSuffix => '月';

  @override
  String get todayExpense => '今日支出';

  @override
  String get todayIncome => '今日收入';

  @override
  String get monthExpense => '本月支出';

  @override
  String get monthIncome => '本月收入';

  @override
  String get autoScreenshotBilling => '截圖自動記帳';

  @override
  String get autoScreenshotBillingDesc => '截圖後自動識別支付資訊';

  @override
  String get autoScreenshotBillingTitle => '截圖自動記帳';

  @override
  String get featureDescription => '功能說明';

  @override
  String get featureDescriptionContent => '截圖支付頁面後，系統會自動識別金額和商家資訊，並建立支出記錄。\n\n⚡ 識別速度約 2-3 秒\n🤖 智慧配對分類\n📝 自動填寫備註';

  @override
  String get autoBilling => '自動記帳';

  @override
  String get enabled => '已啟用';

  @override
  String get disabled => '已停用';

  @override
  String get photosPermissionRequired => '需要相片權限才能監聽截圖';

  @override
  String get enableSuccess => '自動記帳已啟用';

  @override
  String get disableSuccess => '自動記帳已停用';

  @override
  String get autoBillingBatteryTitle => '保持背景執行';

  @override
  String get autoBillingBatteryGuideTitle => '電池最佳化設定';

  @override
  String get autoBillingBatteryDesc => '自動記帳需要應用程式在背景保持執行。部分手機會在鎖屏後自動清理背景應用程式，導致自動記帳功能失效。建議關閉電池最佳化以確保功能正常工作。';

  @override
  String get autoBillingCheckBattery => '檢查電池最佳化狀態';

  @override
  String get autoBillingBatteryWarning => '⚠️ 未關閉電池最佳化，應用程式可能會被系統自動清理，導致自動記帳失效。建議點擊上方「前往設定」按鈕關閉電池最佳化。';

  @override
  String get enableFailed => '啟用失敗';

  @override
  String get disableFailed => '停用失敗';

  @override
  String get iosAutoFeatureDesc => '透過 iOS「捷徑」應用程式，實現截圖後自動識別支付資訊並記帳。設定後，每次截圖都會自動觸發識別。';

  @override
  String get iosAutoShortcutConfigTitle => '設定步驟（推薦方式 - URL 參數傳遞）：';

  @override
  String get iosAutoShortcutStep1 => '開啟「捷徑」應用程式，點擊右上角「+」建立新捷徑';

  @override
  String get iosAutoShortcutStep2 => '新增「截圖」操作';

  @override
  String get iosAutoShortcutStep3 => '搜尋並新增「蜜蜂記帳 - 截圖自動記帳」操作';

  @override
  String get iosAutoShortcutStep4 => '將「蜜蜂記帳」的截圖參數設定為上一步的「截圖」';

  @override
  String get iosAutoShortcutStep5 => '（可選）在系統設定 > 輔助使用 > 觸控 > 輕點背面中，綁定此捷徑';

  @override
  String get iosAutoShortcutStep6 => '完成！支付時雙擊手機背部即可快速記帳';

  @override
  String get iosAutoShortcutRecommendedTip => '✅ 推薦：在「輕點背面」中綁定捷徑後，支付時雙擊手機背部即可自動截圖並識別記帳，無需手動截圖。';

  @override
  String get iosAutoBackTapTitle => '💡 雙擊背面快速觸發（推薦）';

  @override
  String get iosAutoBackTapDesc => '設定 > 輔助使用 > 觸控 > 背面輕點\n• 選擇「點兩下」或「點三下」\n• 選擇剛建立的捷徑\n• 完成後，支付時雙擊手機背面即可自動記帳，無需截圖';

  @override
  String get iosAutoTutorialTitle => '影片教學';

  @override
  String get iosAutoTutorialDesc => '查看詳細設定影片教學';

  @override
  String get iosAutoImportTitle => '一鍵取得捷徑';

  @override
  String get iosAutoImportDesc => '點擊下方按鈕，自動匯入已設定好的「截圖 → 自動記帳」捷徑，無需手動新增“截圖”操作和連接參數。匯入後建議在「輕點背面」中綁定它。';

  @override
  String get iosAutoImportButton => '取得捷徑';

  @override
  String get iosAutoImportFailed => '無法開啟捷徑連結，請檢查網路後重試';

  @override
  String get iosAutoManualConfigTitle => '手動設定（進階）';

  @override
  String get iosAutoManualConfigDesc => '若一鍵匯入無法使用，可依照以下步驟手動建立捷徑。';

  @override
  String get aiSettingsTitle => 'AI 小助手';

  @override
  String get aiSettingsSubtitle => '設定 AI 服務商和能力綁定';

  @override
  String get aiEnableTitle => '啟用 AI 小助手';

  @override
  String get aiEnableSubtitle => '使用 AI 視覺識別帳單截圖,提取金額、商家、時間等資訊,並支援自然語言對話';

  @override
  String get aiEnableToastOn => 'AI 小助手已啟用';

  @override
  String get aiEnableToastOff => 'AI 小助手已關閉';

  @override
  String get aiStrategyTitle => '執行策略';

  @override
  String get aiStrategyLocalFirst => '本機優先（推薦）';

  @override
  String get aiStrategyCloudFirst => '雲端優先';

  @override
  String get aiStrategyCloudFirstDesc => '優先使用雲端 API，失敗後降級到本機';

  @override
  String get aiStrategyLocalOnly => '僅本機';

  @override
  String get aiStrategyCloudOnly => '僅雲端';

  @override
  String get aiStrategyCloudOnlyDesc => '只使用雲端 API，不下載模型';

  @override
  String get aiStrategyUnavailable => '本機模型訓練中，敬請期待';

  @override
  String aiStrategySwitched(String strategy) {
    return '已切換: $strategy';
  }

  @override
  String get aiCloudApiKeyHint => '輸入智譜 AI 的 API Key';

  @override
  String get aiCloudApiKeyHintCustom => '輸入 API Key';

  @override
  String get aiCloudApiKeyHelper => '請從對應服務商取得 API Key，資費與額度由各平台決定';

  @override
  String get aiCloudApiGetKey => '取得 API Key';

  @override
  String get aiCloudApiTutorial => '詳細教學';

  @override
  String get aiCloudApiTestKey => '測試連線';

  @override
  String get aiChatConfigWarning => '未設定 AI 服務商，請先在設定中新增並綁定';

  @override
  String get aiChatGoToSettings => '前往設定';

  @override
  String get aiOcrRecognizing => '正在識別帳單...';

  @override
  String get aiOcrNoAmount => '未識別到有效金額，請手動記帳';

  @override
  String get aiNotConfiguredHint => '未配置 AI 服務，請前往「我的 → AI 設定」配置';

  @override
  String get aiOcrCheckLog => '識別失敗，請查看日誌瞭解詳情';

  @override
  String get aiOcrNoBill => '未識別到帳單資訊，請確認圖片是帳單後重試';

  @override
  String get aiNotConfiguredNotificationTitle => '❌ 無法識別截圖';

  @override
  String get aiNotConfiguredNotificationBody => '未配置 AI 服務，點選前往設定';

  @override
  String get autoBillingNotifyDetectedTitle => '✅ 偵測到截圖';

  @override
  String get autoBillingNotifyWaitingFileBody => '正在等待檔案寫入...';

  @override
  String get autoBillingNotifyRecognizingScreenshotTitle => '正在識別截圖...';

  @override
  String get autoBillingNotifyVisionAnalyzingBody => '正在呼叫 AI 視覺分析支付資訊，請稍候';

  @override
  String get autoBillingNotifyRecognizingTextTitle => '⏳ 正在識別';

  @override
  String get autoBillingNotifyTextAnalyzingBody => '正在呼叫 AI 解析支付資訊...';

  @override
  String get autoBillingNotifyRecognizeFailedTitle => '❌ 識別失敗';

  @override
  String get autoBillingNotifyRecognizeFailedBody => '無法從截圖提取帳單資訊，請檢查 AI 配置或圖片';

  @override
  String get autoBillingNotifyNoBillTitle => '未識別到帳單';

  @override
  String get autoBillingNotifyNoBillBody => '這張截圖未識別到帳單資訊，可能不是帳單';

  @override
  String get autoBillingNotifyFileUnavailableTitle => '識別失敗';

  @override
  String get autoBillingNotifyFileUnavailableBody => '截圖檔案不可用';

  @override
  String get autoBillingNotifyNoLedgerTitle => '❌ 自動記帳失敗';

  @override
  String get autoBillingNotifyNoLedgerBody => '無可用帳本，請先建立帳本';

  @override
  String get autoBillingNotifyNoAmountBody => '未能識別出金額資訊';

  @override
  String get autoBillingNotifyCreateFailedTitle => '❌ 建立失敗';

  @override
  String get autoBillingNotifyCreateFailedBody => '無法建立交易記錄';

  @override
  String get autoBillingNotifyProcessFailedTitle => '❌ 處理失敗';

  @override
  String autoBillingNotifyProcessFailedBody(String error) {
    return '錯誤：$error';
  }

  @override
  String autoBillingNotifySuccessSingleTitle(String amount) {
    return '✅ 自動記帳成功 ¥$amount';
  }

  @override
  String autoBillingNotifySuccessMultiTitle(int count) {
    return '✅ 自動記帳成功 $count 筆';
  }

  @override
  String autoBillingNotifySuccessMultiBody(String amount) {
    return '合計 ¥$amount';
  }

  @override
  String autoBillingNotifySuccessSingleBodyNote(String note) {
    return '備註：$note';
  }

  @override
  String get autoBillingNotifySuccessSingleBodyDefault => '已自動建立記錄';

  @override
  String get aiOcrNoLedger => '未找到帳本';

  @override
  String aiBillingRateMissingHint(String currency) {
    return '⚠️ 未取得 $currency 匯率，已按 1:1 暫記，可在統計頁「補折算」修正';
  }

  @override
  String get aiPromptVarCurrencies => '帳本主幣種 + 已在用的外幣帳戶';

  @override
  String get aiPromptVarBillGuard => '帳單過濾段（僅截圖 / 自動記帳時注入）';

  @override
  String aiPromptMissingVarsHint(String vars) {
    return '你的自訂範本缺少這些變數，對應能力會失效：$vars';
  }

  @override
  String aiPromptInsertVarSection(String name) {
    return '插入 $name 段落';
  }

  @override
  String aiPromptVarSectionInserted(String name) {
    return '已追加 $name 段落，確認後儲存';
  }

  @override
  String aiOcrSuccess(String type, String amount) {
    return '✅ $type帳單建立成功 ¥$amount';
  }

  @override
  String aiOcrFailed(String error) {
    return '識別失敗: $error';
  }

  @override
  String get aiOcrCreateFailed => '建立帳單失敗';

  @override
  String get aiTypeIncome => '收入';

  @override
  String get aiTypeExpense => '支出';

  @override
  String get cloudSyncPageTitle => '雲同步';

  @override
  String get cloudSyncPageSubtitle => '手動上傳和下載帳本資料';

  @override
  String get cloudTutorialTitle => '使用教程';

  @override
  String get cloudTutorialIntro => 'BeeCount Cloud 是可自建的雲同步服務端,支援多裝置即時協同。流程很簡單:';

  @override
  String get cloudTutorialStep1Title => '第一步:部署或選擇伺服器';

  @override
  String get cloudTutorialStep1Desc => '自行部署:Docker 一行指令拉起(詳見 GitHub README 的 Docker 指南)。或直接使用朋友/團隊既有的 BeeCount Cloud 伺服器。';

  @override
  String get cloudTutorialStep2Title => '第二步:取得帳號';

  @override
  String get cloudTutorialStep2Desc => 'BeeCount Cloud 不支援自助註冊(避免公網服務被濫用)。自行部署:Docker 首次啟動日誌會印出隨機管理員帳密,直接用。加入他人伺服器:請管理員在 Web 後台 →「使用者」裡為你建立帳號。';

  @override
  String get cloudTutorialStep3Title => '第三步:登入並開啟同步';

  @override
  String get cloudTutorialStep3Desc => 'App 內選「BeeCount Cloud」,填伺服器位址 + 管理員給你的帳號,登入。首次會全量上傳你本機所有帳本資料,之後每次編輯即時推送。';

  @override
  String get cloudTutorialStep4Title => '第四步:其他裝置登入';

  @override
  String get cloudTutorialStep4Desc => '手機、平板、Web 三端用同一帳號登入,資料即刻互通。修改數秒內互相感知。';

  @override
  String get cloudTutorialTipTitle => '小提示';

  @override
  String get cloudTutorialTipDesc => 'Web 端地址 = 伺服器位址,瀏覽器直接開啟即可。登入後可管理帳本、成員、查看紀錄。';

  @override
  String get cloudTutorialFeaturesTitle => '特色功能';

  @override
  String get cloudTutorialFeature1 => '📱 多裝置即時協同:手機 A + 手機 B + Web 三端同帳號,資料秒級同步';

  @override
  String get cloudTutorialFeature2 => '🌐 內建 Web 管理端:一個 Docker 映像檔含 server + web,瀏覽器即可使用';

  @override
  String get cloudTutorialFeature3 => '👥 多用戶獨立:一個伺服器可多人註冊,各自資料完全隔離';

  @override
  String get cloudTutorialFeature4 => '🤝 共享帳本:邀請家人 / 團隊一起記同一本,即時秒級同步';

  @override
  String get cloudTutorialGotIt => '我知道了';

  @override
  String get cloudSyncHint => '下載時可自動對比差異並逐條預覽。非即時同步，請避免多裝置同時編輯同一帳本。同步範圍為帳本資料（含關聯的帳戶、分類、標籤），不含附件。';

  @override
  String get cloudSyncNow => '立即同步';

  @override
  String get cloudSyncNowHint => '推送本機變更並拉取遠端更新';

  @override
  String get cloudSyncInProgress => '正在同步...';

  @override
  String cloudSyncComplete(int pushed, int pulled) {
    return '同步完成：推送 $pushed 條，拉取 $pulled 條';
  }

  @override
  String get cloudAutoSyncHint => '資料變更後自動同步到雲端';

  @override
  String get dataManagement => '資料管理';

  @override
  String get dataManagementDesc => '匯入匯出、分類帳戶管理';

  @override
  String get dataManagementPageTitle => '資料管理';

  @override
  String get dataManagementPageSubtitle => '管理帳單資料和分類';

  @override
  String get dataManagementAttachmentHint => '還原資料時，請先匯入附件包，再匯入帳本資料（CSV或雲同步），以確保附件正確關聯。';

  @override
  String get smartBilling => '智慧記帳';

  @override
  String get smartBillingDesc => 'AI 助手、智慧識別、自動記帳';

  @override
  String get smartBillingPageTitle => '智慧記帳';

  @override
  String get smartBillingPageSubtitle => 'AI和自動化記帳功能';

  @override
  String get smartBillingGuideHint => '長按首頁底部中間的 + 按鈕，即可快速使用這些功能';

  @override
  String get smartBillingImageBilling => '圖片記帳';

  @override
  String get smartBillingImageBillingDesc => '從相簿選擇支付截圖進行識別';

  @override
  String get smartBillingImageBillingGuide => '在首頁長按底部中間的 + 按鈕,選擇「相簿」即可使用圖片記帳功能。需先在「我的 → AI 設定」配置 AI 服務,AI 視覺模型會自動識別金額、商家、時間等帳單資訊。';

  @override
  String get smartBillingVisionAIRequired => '圖片辨識必須配置 AI 視覺服務，請先在「我的 → AI 設定」中配置';

  @override
  String get smartBillingCameraBilling => '拍照記帳';

  @override
  String get smartBillingCameraBillingDesc => '拍攝支付截圖進行識別';

  @override
  String get smartBillingCameraBillingGuide => '在首頁長按底部中間的 + 按鈕,選擇「拍照」即可使用拍照記帳功能。需先在「我的 → AI 設定」配置 AI 服務,AI 視覺模型會自動識別金額、商家、時間等帳單資訊。';

  @override
  String get smartBillingVoiceBilling => '語音記帳';

  @override
  String get smartBillingVoiceBillingDesc => '透過語音輸入快速記帳';

  @override
  String get smartBillingVoiceBillingGuide => '在首頁長按底部中間的 + 按鈕，選擇「語音」即可使用語音記帳功能。語音記帳需要透過AI將語音轉為文字並提取帳單資訊。';

  @override
  String get smartBillingAIRequired => '語音記帳必須配置 AI 語音辨識服務，請先在「我的 → AI 設定」中配置';

  @override
  String get smartBillingAutoTags => '加入記帳方式標籤';

  @override
  String get smartBillingAutoTagsDesc => '加入「AI 記帳」「圖片記帳」等標籤。關閉後仍保留 AI 辨識出的標籤。';

  @override
  String get smartBillingAutoAttachment => '自動新增附件';

  @override
  String get smartBillingAutoAttachmentDesc => '圖片/拍照記帳時自動將原圖新增為附件';

  @override
  String get autoScreenshotBillingIosTitle => '自動記帳';

  @override
  String get autoScreenshotBillingIosDesc => '透過快捷指令自動識別支付資訊記帳';

  @override
  String get shareBilling => '分享記帳';

  @override
  String get shareBillingDesc => '從支付寶/微信分享支付截圖即可記帳';

  @override
  String get shareBillingGuide => '在支付寶、微信、相簿等應用中看到支付截圖時，點擊「分享」並選擇「蜜蜂記帳」，即可自動識別金額、商家、時間等資訊並記帳，無需先儲存截圖。';

  @override
  String get shareBillingActionHint => '分享後會在背景自動識別記帳，無需手動開啟蜜蜂記帳';

  @override
  String get automation => '自動化';

  @override
  String get automationDesc => '週期記帳、記帳提醒';

  @override
  String get automationPageTitle => '自動化功能';

  @override
  String get automationPageSubtitle => '週期記帳和提醒設定';

  @override
  String get appearanceSettings => '個性化設定';

  @override
  String get appearanceSettingsDesc => '主題、字號、語言、應用鎖等';

  @override
  String get appearanceSettingsPageTitle => '個性化設定';

  @override
  String get appearanceSettingsPageSubtitle => '外觀、顯示、安全等應用偏好';

  @override
  String get about => '關於';

  @override
  String get aboutDesc => '版本資訊、說明與回饋';

  @override
  String get mineRateApp => '給應用評分';

  @override
  String get mineRateAppSubtitle => '在App Store上為我們打分';

  @override
  String get aboutPageTitle => '關於';

  @override
  String get aboutPageSubtitle => '應用程式資訊和說明';

  @override
  String get aboutPageLoadingVersion => '載入版本號中...';

  @override
  String get aboutWebsite => '官方網站';

  @override
  String get aboutGitHubRepo => 'GitHub 儲存庫';

  @override
  String get aboutXiaohongshu => '小紅書';

  @override
  String get aboutDouyin => '抖音';

  @override
  String get aboutTelegram => 'Telegram 群';

  @override
  String get aboutSupportDevelopment => '支持開發';

  @override
  String get aboutSupportDevelopmentSubtitle => '請開發者喝杯咖啡';

  @override
  String get aboutDeveloperStoryTitle => '開發者的話';

  @override
  String get aboutDeveloperStory => '從 2015 年實習起，我堅持記帳至今已超過十年。因為擔心記帳軟體的廣告、付費、隱私洩露和停運跑路，我決定自己做一個——最初只是給自己和家人用的小工具。\n\n2025 年 9 月，蜜蜂記帳發佈了第一個版本。說實話，那時候心裡沒什麼底，不知道會不會有人用。但慢慢地，開始收到用戶的回饋——有人說終於找到了一款乾淨的記帳軟體，有人提了很好的建議，也有人默默給了五星好評。每一條回饋都讓我覺得，這件事值得繼續做下去。\n\n蜜蜂記帳沒有廣告、沒有會員、完全免費開源。你的每一筆資料都只存在你自己的手機裡，不會被上傳到任何第三方伺服器。但上架和維護一款 App 並非零成本——開發者帳號、伺服器等開支目前靠社群捐贈勉強支撐，每一次適配新系統、修復 Bug、開發新功能，也都是工作之餘一點點完成的。\n\n如果你覺得蜜蜂記帳對你有幫助，一個好評、一次分享或一筆捐贈，都能讓這個小專案走得更遠。謝謝你的信任。';

  @override
  String get aboutRelatedProducts => '更多產品';

  @override
  String get aboutBeeAssets => '蜜蜂家當 BeeAssets';

  @override
  String get aboutBeeAssetsSubtitle => '視覺化你的全部資產配置';

  @override
  String get aboutBeeAssetsIntro => '蜜蜂記帳側重日常流水,蜜蜂家當是它的開源姐妹產品,專注資產配置視覺化:跨帳戶淨資產趨勢、房產 / 投資 / 加密資產分類、收益率與持倉時長、配置占比一目了然。完全開源免費,資料本機加密,不上傳任何個人資訊。';

  @override
  String get aboutBeeDNS => '蜜蜂域名 BeeDNS';

  @override
  String get aboutBeeDNSSubtitle => '簡潔高效的 DNS 管理工具';

  @override
  String get aboutBeeDNSIntro => '如果你的域名分散在 Cloudflare 和阿里雲,蜜蜂域名把它們聚合在一處管理:批次改記錄、A/AAAA 切換、解析遷移、子網域批次管理 — 不用在兩家控制台來回切。';

  @override
  String get aboutSunkept => '曦紀 Sunkept';

  @override
  String get aboutSunkeptSubtitle => '倒數日與紀念日';

  @override
  String get aboutSunkeptIntro => '用主畫面小工具查看倒數和紀念日。iPhone 支援動態島和鎖定畫面的即時動態。';

  @override
  String get aboutSunkeptAndroidBetaGuide => '1. 點「寄送郵件」，附上 Google Play 登入信箱。\n2. 獲准後用同一帳號在測試頁點「成為測試人員」。\n3. 前往 Google Play 安裝曦紀。';

  @override
  String get aboutSunkeptJoinAndroidBeta => '開啟 Google Play 測試頁面';

  @override
  String get productPromoAndroidTitle => '申請加入內測';

  @override
  String get productPromoAndroidMessage => '這款 App 還在 Google Play 內測階段,需要邀請才能下載。\n\n申請方式:寄信給我們,告訴我們你的 Google 帳號信箱(必填),以及簡單說明使用場景(選填)。我們會在 1-3 天內回覆並加你到內測白名單。';

  @override
  String get productPromoOpenStore => '前往應用商店';

  @override
  String get productPromoTestFlight => 'TestFlight 內測';

  @override
  String get productPromoLearnMore => 'Pro';

  @override
  String get productPromoEmailLabel => '申請信箱(點擊複製)';

  @override
  String get productPromoCopiedToast => '信箱已複製到剪貼簿';

  @override
  String get productPromoMailUnavailable => '未偵測到郵件應用,信箱已複製到剪貼簿,請開啟任意郵件應用貼上寄出';

  @override
  String get productPromoEmailButton => '寄送郵件';

  @override
  String get productPromoWebsiteButton => '前往官網';

  @override
  String productPromoEmailSubject(String productName) {
    return '申請內測 - $productName';
  }

  @override
  String productPromoEmailBody(String productName) {
    return '你好,\n\n我希望加入「$productName」的 Google Play 內測,我的 Google 帳號信箱是:\n\n(請填寫你的 Gmail / Google 帳號信箱)\n\n謝謝!';
  }

  @override
  String get logCenterTitle => '日誌中心';

  @override
  String get logCenterSubtitle => '查看應用程式執行日誌';

  @override
  String get logCenterSearchHint => '搜尋日誌內容或標籤...';

  @override
  String get logCenterFilterLevel => '日誌級別';

  @override
  String get logCenterFilterPlatform => '平台';

  @override
  String get logCenterTotal => '全部';

  @override
  String get logCenterFiltered => '已過濾';

  @override
  String get logCenterEmpty => '暫無日誌';

  @override
  String get logCenterExport => '匯出';

  @override
  String get logCenterClear => '清空';

  @override
  String get logCenterExportFailed => '匯出失敗';

  @override
  String get logCenterClearConfirmTitle => '清空日誌';

  @override
  String get logCenterClearConfirmMessage => '確定要清空所有日誌嗎？此操作無法復原。';

  @override
  String get logCenterCleared => '日誌已清空';

  @override
  String get logCenterCopied => '已複製到剪貼簿';

  @override
  String get logCenterErrors => '錯誤';

  @override
  String get logCenterNoErrors => '目前沒有錯誤日誌';

  @override
  String logCenterOtherLogs(int count) {
    return '還有 $count 筆其他層級的日誌';
  }

  @override
  String get logCenterNoMatches => '沒有符合篩選條件的日誌';

  @override
  String get logCenterViewAll => '查看全部日誌';

  @override
  String logCenterSearchAll(int count) {
    return '在全部日誌中搜尋（$count）';
  }

  @override
  String get logCenterResetFilters => '清除篩選，查看全部';

  @override
  String get logShareTitle => '分享日誌';

  @override
  String logShareScope(int count) {
    return '將分享全部 $count 筆日誌原文。';
  }

  @override
  String get logShareOriginalHint => '原文可能包含電子郵件、帳務內容或服務位址。';

  @override
  String get logSharePreview => '檔案預覽';

  @override
  String get logShareFullscreen => '全螢幕';

  @override
  String get logShareSend => '分享 TXT 檔案';

  @override
  String get logSharePreparing => '正在準備檔案…';

  @override
  String get logShareLoadFailed => '無法產生日誌檔案。';

  @override
  String get logShareFailed => '無法開啟系統分享。可以重試或儲存這份檔案。';

  @override
  String get logShareSaveFile => '儲存檔案';

  @override
  String get logShareSaveFailed => '儲存失敗，可以重試。';

  @override
  String get logShareSubject => 'BeeCount 執行日誌';

  @override
  String get configImportExportTitle => '配置匯入匯出';

  @override
  String get configImportExportSubtitle => '備份和恢復應用配置';

  @override
  String get configImportExportInfoTitle => '功能說明';

  @override
  String get configImportExportInfoMessage => '此功能用於匯出和匯入應用配置，包括雲端服務配置、AI配置等。配置檔案採用YAML格式，方便檢視和編輯。\\n\\n⚠️ 配置檔案包含敏感資訊（如API金鑰、密碼等），請妥善保管。';

  @override
  String get configExportTitle => '匯出配置';

  @override
  String get configExportSubtitle => '將目前配置匯出為YAML檔案';

  @override
  String get configExportShareSubject => 'BeeCount 配置檔案';

  @override
  String get configExportSuccess => '配置匯出成功';

  @override
  String get configExportFailed => '配置匯出失敗';

  @override
  String get configImportTitle => '匯入配置';

  @override
  String get configImportSubtitle => '從YAML檔案恢復配置';

  @override
  String get configImportNoFilePath => '未選擇檔案';

  @override
  String get configImportConfirmTitle => '確認匯入';

  @override
  String get configImportSuccess => '配置匯入成功';

  @override
  String get configImportFailed => '配置匯入失敗';

  @override
  String get configImportRestartTitle => '需要重新啟動';

  @override
  String get configImportRestartMessage => '配置已匯入，部分配置需要重新啟動應用程式後生效。';

  @override
  String get configImportExportIncludesTitle => '包含的配置項';

  @override
  String configExportSavedTo(String path) {
    return '已儲存至: $path';
  }

  @override
  String get configExportViewContent => '檢視內容';

  @override
  String get configExportCopyContent => '複製內容';

  @override
  String get configExportContentCopied => '已複製到剪貼簿';

  @override
  String get configExportReadFileFailed => '讀取檔案失敗';

  @override
  String get configIncludeLedgers => '帳本';

  @override
  String get configIncludeSupabase => 'Supabase 雲端服務配置';

  @override
  String get configIncludeWebdav => 'WebDAV 雲端服務配置';

  @override
  String get configIncludeS3 => 'S3 雲端服務配置';

  @override
  String get configIncludeAI => 'AI 智慧識別配置';

  @override
  String get configIncludeAISubtitle => '服務商、能力綁定、模型設定等';

  @override
  String get configIncludeAppSettings => '應用程式設定（語言、外觀、提醒、預設帳戶等）';

  @override
  String get configIncludeRecurringTransactions => '週期帳單';

  @override
  String get configIncludeAccounts => '帳戶';

  @override
  String get configIncludeCategories => '分類';

  @override
  String get configIncludeTags => '標籤';

  @override
  String get configIncludeBudgets => '預算';

  @override
  String get configIncludeOtherSettings => '其他設定';

  @override
  String get configIncludeOtherSettingsSubtitle => '包含雲端服務配置、AI配置、應用程式設定等';

  @override
  String get configExportSelectTitle => '選擇匯出內容';

  @override
  String get configExportPreviewTitle => '匯出預覽';

  @override
  String get configExportConfirmTitle => '確認匯出';

  @override
  String get configImportSelectTitle => '選擇匯入內容';

  @override
  String get configImportPreviewTitle => '匯入預覽';

  @override
  String get ledgersConflictTitle => '同步衝突';

  @override
  String get ledgersConflictMessage => '本地和雲端帳本資料不一致，請選擇操作：';

  @override
  String ledgersConflictLocalInfo(int count) {
    return '本地：$count 筆帳單';
  }

  @override
  String ledgersConflictRemoteInfo(int count) {
    return '雲端：$count 筆帳單';
  }

  @override
  String ledgersConflictRemoteUpdated(String time) {
    return '雲端更新：$time';
  }

  @override
  String ledgersConflictLocalFingerprint(String fp) {
    return '本地指紋：$fp';
  }

  @override
  String ledgersConflictRemoteFingerprint(String fp) {
    return '雲端指紋：$fp';
  }

  @override
  String get ledgersConflictUpload => '上傳到雲端';

  @override
  String get ledgersConflictDownload => '下載到本地';

  @override
  String get ledgersConflictUploading => '正在上傳...';

  @override
  String get ledgersConflictDownloading => '正在下載...';

  @override
  String get ledgersConflictUploadSuccess => '上傳成功';

  @override
  String ledgersConflictDownloadSuccess(int inserted) {
    return '下載完成，新增 $inserted 筆帳單';
  }

  @override
  String get storageManagementTitle => '儲存空間管理';

  @override
  String get storageManagementSubtitle => '清理快取釋放空間';

  @override
  String get storageAIModels => 'AI模型';

  @override
  String get storageAPKFiles => '安裝包';

  @override
  String get storageNoData => '無資料';

  @override
  String get storageFiles => '個檔案';

  @override
  String get storageHint => '點擊項目可清理對應的快取檔案';

  @override
  String get storageClearConfirmTitle => '確認清理';

  @override
  String storageClearAIModelsMessage(String size) {
    return '確定要清理所有AI模型嗎？大小：$size';
  }

  @override
  String storageClearAPKMessage(String size) {
    return '確定要清理所有安裝包嗎？大小：$size';
  }

  @override
  String get storageClearSuccess => '清理成功';

  @override
  String get accountNoTransactions => '無交易記錄';

  @override
  String get accountTransactionHistory => '交易歷史';

  @override
  String get accountTotalBalance => '淨資產';

  @override
  String get accountCurrencyLocked => '該帳戶已有交易記錄，無法變更幣別';

  @override
  String get accountDefaultIncomeTitle => '預設收入帳戶';

  @override
  String get accountDefaultExpenseTitle => '預設支出帳戶';

  @override
  String get accountDefaultNone => '不設定';

  @override
  String get commonNotice => '提示';

  @override
  String get transferTitle => '轉帳';

  @override
  String get transferIconSettings => '轉帳圖示設定';

  @override
  String get transferIconSettingsDesc => '自訂轉帳記錄的顯示圖示';

  @override
  String get transferFromAccount => '轉出帳戶';

  @override
  String get transferToAccount => '轉入帳戶';

  @override
  String get transferSelectAccount => '選擇帳戶';

  @override
  String get transferCreateSuccess => '轉帳記錄建立成功';

  @override
  String get transferUpdateSuccess => '轉帳記錄更新成功';

  @override
  String get transferDifferentCurrencyError => '轉帳只支援相同幣別的帳戶';

  @override
  String get transferToPrefix => '轉入';

  @override
  String get transferFromPrefix => '轉出';

  @override
  String get welcomeCategoryModeTitle => '選擇分類模式';

  @override
  String get welcomeCategoryModeDescription => '選擇適合您需求的分類結構';

  @override
  String get welcomeCategoryModeFlatTitle => '扁平分類';

  @override
  String get welcomeCategoryModeFlatDescription => '簡單快捷';

  @override
  String get welcomeCategoryModeFlatFeature1 => '扁平化結構，簡單易用';

  @override
  String get welcomeCategoryModeFlatFeature2 => '適合簡單分類需求';

  @override
  String get welcomeCategoryModeFlatFeature3 => '快速選擇，高效記帳';

  @override
  String get welcomeCategoryModeHierarchicalTitle => '階層分類';

  @override
  String get welcomeCategoryModeHierarchicalDescription => '精細管理';

  @override
  String get welcomeCategoryModeHierarchicalFeature1 => '支援父子分類層級';

  @override
  String get welcomeCategoryModeHierarchicalFeature2 => '更精細的交易分類';

  @override
  String get welcomeCategoryModeHierarchicalFeature3 => '適合精細化管理';

  @override
  String get welcomeCategoryModeNoneTitle => '不建立分類';

  @override
  String get welcomeCategoryModeNoneDescription => '完全自訂，按需新增';

  @override
  String get welcomeCategoryModeNoneFeature1 => '不預設任何分類';

  @override
  String get welcomeCategoryModeNoneFeature2 => '完全按自己需求建立';

  @override
  String get welcomeCategoryModeNoneFeature3 => '適合有特殊分類需求的使用者';

  @override
  String get welcomeExistingUserTitle => '老用戶？';

  @override
  String get welcomeExistingUserButton => '匯入配置';

  @override
  String get welcomeImportingConfig => '正在匯入配置...';

  @override
  String get welcomeImportSuccess => '配置匯入成功';

  @override
  String welcomeImportFailed(String error) {
    return '配置匯入失敗: $error';
  }

  @override
  String get welcomeImportNoFile => '未選擇檔案';

  @override
  String get welcomeImportAttachmentTitle => '匯入附件';

  @override
  String get welcomeImportAttachmentDesc => '檢測到您匯入了配置檔案，是否需要匯入附件檔案？';

  @override
  String get welcomeImportAttachmentButton => '選擇附件檔案';

  @override
  String get welcomeImportAttachmentSkip => '跳過';

  @override
  String welcomeImportAttachmentSuccess(int imported) {
    return '附件匯入完成：匯入 $imported 個';
  }

  @override
  String welcomeImportAttachmentFailed(String error) {
    return '附件匯入失敗: $error';
  }

  @override
  String get welcomeImportingAttachment => '正在匯入附件...';

  @override
  String get iosVersionWarningTitle => '需要 iOS 16.0 或更高版本';

  @override
  String get iosVersionWarningDesc => '截圖自動記帳功能使用了 iOS 16 引入的 App Intents 框架。您的裝置系統版本較低，暫不支援此功能。\n\n請升級到 iOS 16 或更高版本以使用此功能。';

  @override
  String get aiChatTitle => 'AI助手';

  @override
  String get aiChatClearHistory => '清除對話歷史';

  @override
  String get aiChatClearHistoryDialogTitle => '清除對話歷史';

  @override
  String get aiChatClearHistoryDialogContent => '清空後將移除這段聊天記錄，已記下的帳單會保留。';

  @override
  String get aiChatInputHint => '例如：買了杯咖啡35元';

  @override
  String get aiQuickCommandsTitle => '試試這些';

  @override
  String get agentSuggestionOverviewTitle => '本月收支';

  @override
  String get agentSuggestionOverviewPrompt => '總結本月收入、支出和結餘。';

  @override
  String get agentSuggestionCategoryTitle => '分類佔比';

  @override
  String get agentSuggestionCategoryPrompt => '本月一級分類支出佔比是多少？';

  @override
  String get aiQuickCommandsOpen => '開啟快捷指令';

  @override
  String get aiChatEmptyMessages => '目前沒有訊息';

  @override
  String get aiChatEmptyCurrentLedger => '目前帳本';

  @override
  String get aiChatEmptyStartTitle => '從一筆帳，或一個問題開始';

  @override
  String get aiChatEmptyStartDescription => '我會根據目前帳本回答，並在需要時請求你的授權。';

  @override
  String get aiChatEmptyMonthExpense => '本月支出';

  @override
  String get aiChatEmptyRecordedTransactions => '已記錄交易';

  @override
  String aiChatEmptyTransactionCount(int count) {
    return '$count 筆';
  }

  @override
  String get aiChatEmptyQuestionExample => '試著問：本月哪一項花費最多？';

  @override
  String get aiChatEmptyFirstTransactionTitle => '從今天的第一筆開始';

  @override
  String get aiChatEmptyFirstTransactionDescription => '直接告訴我金額和用途，我會幫你完成記帳。';

  @override
  String get aiChatEmptyFirstTransactionExample => '例如：午餐花了 28 元';

  @override
  String aiChatMessagesLoadFailed(String error) {
    return '載入失敗：$error';
  }

  @override
  String get aiChatThinking => '思考中...';

  @override
  String get aiChatHistoryCleared => '對話歷史已清空';

  @override
  String get aiChatCopy => '複製';

  @override
  String get aiChatCopied => '已複製到剪貼簿';

  @override
  String get aiChatDeleteMessageConfirm => '確定要刪除這條訊息嗎？';

  @override
  String get aiChatMessageDeleted => '訊息已刪除';

  @override
  String get aiChatUndone => '已撤銷';

  @override
  String get aiChatUndoFailed => '撤銷失敗';

  @override
  String get aiChatTransactionNotFound => '交易記錄不存在';

  @override
  String get aiChatOpenEditorFailed => '打開編輯頁面失敗';

  @override
  String get aiChatSendFailed => '發送失敗';

  @override
  String get agentRunFailed => 'AI 服務暫時無法使用，請稍後重試。';

  @override
  String get agentNativeToolsUnsupported => '目前模型可以進行一般對話，但不支援讀取或操作帳本所需的原生工具呼叫。請前往「設定 > AI 設定 > 服務供應商管理」切換模型或執行文字模型測試。';

  @override
  String get agentTurnTimedOut => 'AI 回應逾時，請稍後重試。';

  @override
  String get agentRecordIncomplete => '未識別到完整的記帳資訊，請補充金額和用途後重試。';

  @override
  String agentRecordCreated(int count) {
    return '已建立 $count 筆帳單。';
  }

  @override
  String get agentStepsExceeded => '這次操作步驟過多，請簡化後重試。';

  @override
  String agentExecutingTool(Object tool) {
    return '正在執行：$tool';
  }

  @override
  String agentToolCompleted(Object tool) {
    return '已完成：$tool';
  }

  @override
  String agentToolFailed(Object tool) {
    return '執行失敗：$tool';
  }

  @override
  String get agentToolQueryTransactions => '查詢交易';

  @override
  String get agentToolSpendingSummary => '彙總支出';

  @override
  String get agentToolTransactionSummary => '彙總交易';

  @override
  String get agentToolBudgetStatus => '查詢預算';

  @override
  String get agentToolRecurringTransactions => '查看週期帳單';

  @override
  String get agentToolRecordTransaction => '記錄交易';

  @override
  String get agentToolSaveMemory => '儲存記憶';

  @override
  String get agentToolForgetMemory => '遺忘記憶';

  @override
  String get agentPermissionsTitle => 'AI 助理權限';

  @override
  String get agentPermissionsIntro => '在這裡管理 AI 助理可以執行的操作。查詢類工具只會讀取資料，修改類工具會在執行前請求授權。';

  @override
  String get agentPermissionsReadOnlySection => '唯讀工具';

  @override
  String get agentPermissionsReadOnlySectionDescription => '查看帳本資訊，不會修改任何資料。';

  @override
  String get agentPermissionsWriteSection => '資料修改工具';

  @override
  String get agentPermissionsWriteSectionDescription => '會改變帳本或本機記憶，建議保持每次詢問。';

  @override
  String get agentPermissionsDefaultsActive => '所有工具都在使用預設政策';

  @override
  String agentPermissionsModifiedCount(int count) {
    return '已自訂 $count 項設定';
  }

  @override
  String get agentPermissionsRestoreDefaults => '恢復預設';

  @override
  String get agentPermissionsRestoreTitle => '恢復預設權限？';

  @override
  String get agentPermissionsRestoreDescription => '這會清除所有「一律允許」設定，並恢復每個工具的預設權限。';

  @override
  String get agentPermissionsRestoreConfirm => '恢復';

  @override
  String get agentPermissionAsk => '每次詢問';

  @override
  String get agentPermissionAlwaysAllow => '一律允許';

  @override
  String get agentPermissionWaiting => '等待你的授權';

  @override
  String get agentPermissionWriteFailed => '權限設定儲存失敗，請重試。';

  @override
  String get agentAuthorizationPersistenceFailed => '權限儲存失敗，本次操作仍依你的選擇處理。';

  @override
  String get agentToolQueryTransactionsDescription => '查看目前帳本內指定時間範圍的交易。';

  @override
  String get agentToolSpendingSummaryDescription => '彙總目前帳本在指定時間範圍內的支出。';

  @override
  String get agentToolTransactionSummaryDescription => '按類型、分類、標籤、帳戶或時間週期彙總目前帳本的交易。';

  @override
  String get agentToolBudgetStatusDescription => '查看目前帳本的預算狀態。';

  @override
  String get agentToolRecurringTransactionsDescription => '查看目前帳本啟用中的週期帳單。';

  @override
  String get agentToolRecordTransactionDescription => '根據你傳送的原始文字記錄一筆交易。';

  @override
  String get agentToolSaveMemoryDescription => '儲存你明確要求助理記住的內容。';

  @override
  String get agentToolForgetMemoryDescription => '刪除一條已儲存的本機記憶。';

  @override
  String get agentToolUnknownDescription => '執行本機 Agent 工具。';

  @override
  String get agentAuthorizationTitle => '允許 Agent 執行操作？';

  @override
  String agentAuthorizationCurrentLedger(int ledgerId) {
    return '帳本：目前帳本（ID $ledgerId）';
  }

  @override
  String get agentAuthorizationAllLedgers => '帳本：所有可存取的帳本';

  @override
  String get agentAuthorizationParameters => '本次會使用的資訊';

  @override
  String get agentAuthorizationNoParameters => '沒有需要顯示的參數。';

  @override
  String get agentAuthorizationSourceText => '原始記帳文字';

  @override
  String get agentAuthorizationTimeRange => '查詢時間範圍';

  @override
  String get agentAuthorizationSummaryTypes => '交易類型';

  @override
  String get agentAuthorizationSummaryGroupBy => '分組方式';

  @override
  String get agentAuthorizationCategoryIds => '分類編號';

  @override
  String get agentAuthorizationTagIds => '標籤編號';

  @override
  String get agentAuthorizationAccountIds => '帳戶編號';

  @override
  String get agentAuthorizationMemoryContent => '記憶內容';

  @override
  String get agentAuthorizationMemoryId => '記憶編號';

  @override
  String get agentAuthorizationDeny => '拒絕';

  @override
  String get agentAuthorizationAllowOnce => '本次允許';

  @override
  String get agentAuthorizationAlwaysAllow => '一律允許';

  @override
  String get billCardSuccess => '記帳成功';

  @override
  String get billCardUndone => '已撤銷';

  @override
  String get billCardAmount => '💰 金額';

  @override
  String get billCardCategory => '🏷️ 分類';

  @override
  String get billCardTime => '📅 時間';

  @override
  String get billCardNote => '📝 備註';

  @override
  String get billCardAccount => '💳 帳戶';

  @override
  String get billCardTransferAccounts => '🔁 轉帳帳戶';

  @override
  String get billCardType => '↕️ 類型';

  @override
  String get billCardExpense => '支出';

  @override
  String get billCardIncome => '收入';

  @override
  String get billCardTransfer => '轉帳';

  @override
  String get billCardCurrency => '💱 幣別';

  @override
  String get billCardTags => '🏷️ 標籤';

  @override
  String get billCardUndo => '撤銷';

  @override
  String get billCardEdit => '修改';

  @override
  String get donationTitle => '捐贈';

  @override
  String get donationSubtitle => '請我喝杯咖啡';

  @override
  String get donationEntrySubtitle => '支持應用持續開發';

  @override
  String get donationDescription => '說明';

  @override
  String get donationDescriptionDetail => '感謝您使用蜜蜂記帳！如果這個應用對您有幫助，歡迎請開發者喝杯咖啡作為鼓勵。您的支持是我持續改進的動力。';

  @override
  String get donationNoFeatures => '注：打賞不會解鎖任何功能，所有功能繼續完全免費。';

  @override
  String get donationNoProducts => '暫無可用商品';

  @override
  String get donationThankYouTitle => '感謝支持！';

  @override
  String donationThankYouMessage(String productName) {
    return '感謝您購買 $productName！您的支持對我意義重大，我會繼續努力改進蜜蜂記帳，讓它變得更好用！';
  }

  @override
  String get aiQuickCommandFinancialHealthTitle => '財務健康分析';

  @override
  String get aiQuickCommandFinancialHealthDesc => '分析收支平衡和儲蓄率';

  @override
  String get aiQuickCommandFinancialHealthPrompt => '請根據以下資料分析我的財務健康狀況：\n\n[monthlyStats]\n\n[recentTrends]\n\n請從收支平衡、儲蓄率、消費趨勢等角度給出專業分析和建議。請用繁體中文回覆。';

  @override
  String get aiQuickCommandMonthlyExpenseTitle => '本月支出總結';

  @override
  String get aiQuickCommandMonthlyExpenseDesc => '月度支出分析和建議';

  @override
  String get aiQuickCommandMonthlyExpensePrompt => '請根據以下資料總結我本月的支出情況：\n\n[monthlyStats]\n\n[categoryStats]\n\n請分析哪些分類佔比最高，並給出優化建議。請用繁體中文回覆。';

  @override
  String get aiQuickCommandCategoryAnalysisTitle => '分類佔比分析';

  @override
  String get aiQuickCommandCategoryAnalysisDesc => '分析各分類支出分佈';

  @override
  String get aiQuickCommandCategoryAnalysisPrompt => '請根據以下資料分析我的分類支出情況：\n\n[categoryStats]\n\n請指出是否存在不合理的支出比例，並給出優化建議。請用繁體中文回覆。';

  @override
  String get aiQuickCommandBudgetPlanningTitle => '預算規劃建議';

  @override
  String get aiQuickCommandBudgetPlanningDesc => '智能預算推薦';

  @override
  String get aiQuickCommandBudgetPlanningPrompt => '請根據以下資料幫我規劃合理的預算：\n\n[monthlyStats]\n\n[recentTrends]\n\n請給出各分類的具體預算金額和執行建議。請用繁體中文回覆。';

  @override
  String get aiQuickCommandAbnormalExpenseTitle => '異常支出提醒';

  @override
  String get aiQuickCommandAbnormalExpenseDesc => '識別異常消費';

  @override
  String get aiQuickCommandAbnormalExpensePrompt => '請根據以下資料檢查是否有異常支出：\n\n[recentTransactions]\n\n[monthlyStats]\n\n請識別出明顯高於平常的支出，並給出分析。請用繁體中文回覆。';

  @override
  String get aiQuickCommandSavingTipsTitle => '省錢小貼士';

  @override
  String get aiQuickCommandSavingTipsDesc => '個性化省錢建議';

  @override
  String get aiQuickCommandSavingTipsPrompt => '請根據以下資料給出實用的省錢建議：\n\n[categoryStats]\n\n[recentTrends]\n\n請給出3-5條具體可行的建議。請用繁體中文回覆。';

  @override
  String get billCardUnknownLedger => '未知帳本';

  @override
  String get aiPromptEditTitle => '提示詞編輯';

  @override
  String get aiPromptEditSubtitle => '自訂 AI 帳單識別提示詞';

  @override
  String get aiPromptAdvancedSettings => '進階設定';

  @override
  String get aiAdvancedSettingsDesc => '自訂帳單辨識提示詞';

  @override
  String get aiPromptEditEntry => '提示詞編輯';

  @override
  String get aiPromptEditEntryDesc => '自訂 AI 帳單識別提示詞，可分享給其他使用者';

  @override
  String get aiPromptVariables => '變數說明';

  @override
  String get aiPromptVariablesHint => '點擊展開檢視可用變數';

  @override
  String get aiPromptContent => '提示詞內容';

  @override
  String get aiPromptUnsaved => '未儲存';

  @override
  String get aiPromptInputHint => '輸入提示詞...';

  @override
  String get aiPromptPreview => '預覽';

  @override
  String get aiPromptSave => '儲存';

  @override
  String get aiPromptSaved => '提示詞已儲存';

  @override
  String get aiPromptResetDefault => '恢復預設';

  @override
  String get aiPromptResetConfirmTitle => '恢復預設';

  @override
  String get aiPromptResetConfirmMessage => '確定要恢復預設提示詞嗎？您的自訂內容將會遺失。';

  @override
  String get aiPromptPasted => '已貼上';

  @override
  String get aiPromptPreviewTitle => '提示詞預覽';

  @override
  String get aiPromptPreviewNote => '以上預覽使用範例資料替換變數，實際執行時會使用真實資料';

  @override
  String get aiPromptVarInputSource => '輸入來源描述，如「從以下支付帳單文字中」';

  @override
  String get aiPromptVarCurrentTime => '目前日期和時間，如「2025-01-15 14:30」';

  @override
  String get aiPromptVarCurrentDate => '目前日期，如「2025-01-15」';

  @override
  String get aiPromptVarOcrText => '使用者輸入的文字內容';

  @override
  String get aiPromptVarCategories => '支出和收入分類清單';

  @override
  String get aiPromptVarAccounts => '使用者的帳戶清單（可能為空）';

  @override
  String get aiModelTitle => '文字推理模型';

  @override
  String get aiVisionModelTitle => '視覺模型';

  @override
  String get aiModelFast => '快速';

  @override
  String get aiModelAccurate => '準確';

  @override
  String aiModelSwitched(String modelName) {
    return '已切換到 $modelName';
  }

  @override
  String get aiCustomBaseUrlHelper => '標準聊天介面或自建服務位址，例如 https://api.example.com/v1';

  @override
  String get aiTextModelTitle => '文字模型';

  @override
  String get aiAudioModelTitle => '語音模型';

  @override
  String get tagManageTitle => '標籤管理';

  @override
  String get tagManageSubtitle => '管理交易標籤';

  @override
  String get tagManageEmpty => '暫無標籤';

  @override
  String get tagManageEmptyHint => '點擊右上角新增標籤';

  @override
  String get tagManageGenerateDefault => '產生預設標籤';

  @override
  String get tagManageGenerateDefaultConfirm => '確定要產生預設標籤嗎？已有同名標籤不會被覆蓋。';

  @override
  String get tagManageGenerateDefaultSuccess => '預設標籤已產生';

  @override
  String get tagEditTitle => '編輯標籤';

  @override
  String get tagAddTitle => '新增標籤';

  @override
  String get tagNameLabel => '標籤名稱';

  @override
  String get tagNameHint => '請輸入標籤名稱';

  @override
  String get tagNameRequired => '標籤名稱不能為空';

  @override
  String get tagNameDuplicate => '標籤名稱已存在';

  @override
  String get tagColorLabel => '標籤顏色';

  @override
  String get tagCreateSuccess => '標籤建立成功';

  @override
  String get tagUpdateSuccess => '標籤更新成功';

  @override
  String get tagDeleteConfirmTitle => '刪除標籤';

  @override
  String tagDeleteConfirmMessage(String name) {
    return '確定要刪除標籤「$name」嗎？此操作不會影響已關聯的交易記錄。';
  }

  @override
  String get tagDeleteSuccess => '標籤已刪除';

  @override
  String get tagSelectTitle => '選擇標籤';

  @override
  String get tagSelectHint => '可多選';

  @override
  String get tagSelectCreateNew => '新建標籤';

  @override
  String get tagSelectOwnerManaged => '共享帳本標籤由所有者管理';

  @override
  String get tagSelectRecentlyUsed => '最近使用';

  @override
  String get tagSelectAllTags => '全部標籤';

  @override
  String tagTransactionCount(int count) {
    return '$count筆';
  }

  @override
  String get tagDetailTitle => '標籤詳情';

  @override
  String get tagDetailTotalCount => '交易筆數';

  @override
  String get tagDetailTotalExpense => '總支出';

  @override
  String get tagDetailTotalIncome => '總收入';

  @override
  String get tagDetailTransactionList => '關聯交易';

  @override
  String get tagDetailNoTransactions => '暫無關聯交易';

  @override
  String get tagDetailNoTransactionsHint => '使用此標籤的交易將在此顯示';

  @override
  String get tagNotFound => '標籤不存在';

  @override
  String get tagDefaultMeituan => '美團';

  @override
  String get tagDefaultEleme => '餓了麼';

  @override
  String get tagDefaultTaobao => '淘寶';

  @override
  String get tagDefaultJD => '京東';

  @override
  String get tagDefaultPDD => '拼多多';

  @override
  String get tagDefaultStarbucks => '星巴克';

  @override
  String get tagDefaultLuckin => '瑞幸咖啡';

  @override
  String get tagDefaultMcDonalds => '麥當勞';

  @override
  String get tagDefaultKFC => '肯德基';

  @override
  String get tagDefaultHema => '盒馬';

  @override
  String get tagDefaultSams => '山姆';

  @override
  String get tagDefaultCostco => 'Costco';

  @override
  String get tagDefaultBusinessTrip => '出差';

  @override
  String get tagDefaultTravel => '旅行';

  @override
  String get tagDefaultDining => '聚餐';

  @override
  String get tagDefaultOnlineShopping => '網購';

  @override
  String get tagDefaultDaily => '日常';

  @override
  String get tagDefaultReimbursement => '報銷';

  @override
  String get tagDefaultRefundable => '可退款';

  @override
  String get tagDefaultRefunded => '已退款';

  @override
  String get tagDefaultVoiceBilling => '語音記帳';

  @override
  String get tagDefaultImageBilling => '圖片記帳';

  @override
  String get tagDefaultCameraBilling => '拍照記帳';

  @override
  String get tagDefaultAiBilling => 'AI記帳';

  @override
  String get tagShare => '分享標籤';

  @override
  String get tagImport => '匯入標籤';

  @override
  String get tagClearUnused => '清理未使用';

  @override
  String tagShareSuccess(String path) {
    return '已儲存到 $path';
  }

  @override
  String get tagShareSubject => 'BeeCount 標籤配置';

  @override
  String get tagShareFailed => '分享失敗';

  @override
  String get tagImportInvalidFile => '請選擇 YAML 配置檔案';

  @override
  String get tagImportNoTags => '檔案中沒有標籤資料';

  @override
  String get tagImportModeTitle => '選擇匯入模式';

  @override
  String get tagImportModeMerge => '合併';

  @override
  String get tagImportModeMergeDesc => '保留現有標籤，新增不存在的';

  @override
  String get tagImportModeOverwrite => '覆蓋';

  @override
  String get tagImportModeOverwriteDesc => '清空未使用標籤後匯入';

  @override
  String get tagImportSuccess => '匯入成功';

  @override
  String get tagImportFailed => '匯入失敗';

  @override
  String get tagClearUnusedEmpty => '沒有未使用的標籤';

  @override
  String get tagClearUnusedTitle => '清理未使用標籤';

  @override
  String tagClearUnusedMessage(int count) {
    return '確定要刪除 $count 個未使用的標籤嗎？';
  }

  @override
  String tagClearUnusedSuccess(int count) {
    return '已刪除 $count 個標籤';
  }

  @override
  String get tagClearUnusedFailed => '清理失敗';

  @override
  String get homeSwitchLedger => '選擇帳本';

  @override
  String get homeManageLedgers => '管理帳本';

  @override
  String get budgetTitle => '預算管理';

  @override
  String get budgetShowOnHome => '在首頁顯示預算';

  @override
  String get budgetEmptyHint => '還沒有設定預算';

  @override
  String get budgetAddTotal => '新增總預算';

  @override
  String get budgetMonthlyBudget => '本月預算';

  @override
  String get budgetUsed => '已用';

  @override
  String get budgetRemaining => '剩餘';

  @override
  String get budgetReserveToggle => '預留本期週期支出';

  @override
  String get budgetReserved => '週期支出預留';

  @override
  String get budgetDisposable => '可支配';

  @override
  String get budgetReserveUnavailable => '暫時無法估算本期週期支出';

  @override
  String get budgetReserveDetails => '明細';

  @override
  String get budgetReserveTitle => '本期預留明細';

  @override
  String get budgetReservePending => '尚未入帳';

  @override
  String budgetReserveCount(int count) {
    return '共 $count 筆 · 合計';
  }

  @override
  String get budgetReserveTotal => '合計';

  @override
  String get budgetReserveEmpty => '本期沒有待入帳的週期支出';

  @override
  String get budgetReserveNoItems => '目前服務僅提供預留合計，暫時無法查看明細。';

  @override
  String budgetReserveDays(int days) {
    return '剩餘 $days 天（含今天）';
  }

  @override
  String budgetDaysRemaining(int days) {
    return '剩餘 $days 天';
  }

  @override
  String budgetDailyAvailable(String amount) {
    return '日均可用 $amount';
  }

  @override
  String get budgetCategoryBudgets => '分類預算';

  @override
  String get budgetEditTitle => '編輯預算';

  @override
  String get budgetAddTitle => '新增預算';

  @override
  String get budgetTypeTotalLabel => '總預算';

  @override
  String get budgetTypeCategoryLabel => '分類預算';

  @override
  String get budgetAmountLabel => '預算金額';

  @override
  String get budgetAmountHint => '請輸入預算金額';

  @override
  String get budgetCategoryLabel => '選擇分類';

  @override
  String get budgetCategoryHint => '請選擇預算分類';

  @override
  String get budgetCategoryAlreadySet => '此分類已有預算，請選擇其他分類';

  @override
  String get budgetNoAvailableCategory => '沒有可選的預算分類';

  @override
  String get budgetStartDayLabel => '起始日';

  @override
  String get budgetPeriodLabel => '週期';

  @override
  String get budgetSaveSuccess => '預算儲存成功';

  @override
  String get budgetDeleteConfirm => '確定刪除此預算？';

  @override
  String get budgetDeleteSuccess => '預算已刪除';

  @override
  String get attachmentAdd => '添加圖片';

  @override
  String get attachmentTakePhoto => '拍照';

  @override
  String get attachmentChooseFromGallery => '從相簿選擇';

  @override
  String get attachmentMaxReached => '已達到最大附件數量';

  @override
  String get attachmentDeleteConfirm => '確定刪除此附件？';

  @override
  String attachmentCount(int count) {
    return '$count張圖片';
  }

  @override
  String get commonDeleted => '已刪除';

  @override
  String get attachmentExportTitle => '匯出附件';

  @override
  String get attachmentExportSubtitle => '將所有附件打包匯出為壓縮檔案';

  @override
  String get attachmentImportTitle => '匯入附件';

  @override
  String get attachmentImportSubtitle => '從壓縮檔案匯入附件';

  @override
  String get attachmentExportEmpty => '沒有附件需要匯出';

  @override
  String attachmentExportProgress(int current, int total) {
    return '正在匯出附件 ($current/$total)';
  }

  @override
  String attachmentExportProgressDetail(int attachmentCount, int iconCount, int current, int total) {
    return '正在匯出 $attachmentCount 個附件 + $iconCount 個圖標 ($current/$total)';
  }

  @override
  String get attachmentExportSuccess => '附件匯出成功';

  @override
  String attachmentExportSavedTo(String path) {
    return '已儲存到: $path';
  }

  @override
  String get attachmentImportConflictStrategy => '衝突處理策略';

  @override
  String get attachmentImportConflictSkip => '跳過已存在的附件';

  @override
  String get attachmentImportConflictOverwrite => '覆蓋已存在的附件';

  @override
  String attachmentImportProgress(int current, int total) {
    return '正在匯入附件 ($current/$total)';
  }

  @override
  String attachmentImportResult(int imported, int skipped, int overwritten, int failed) {
    return '匯入 $imported 張，跳過 $skipped 張，覆蓋 $overwritten 張，失敗 $failed 張';
  }

  @override
  String get attachmentImportFailed => '附件匯入失敗';

  @override
  String attachmentArchiveInfo(int count, String date) {
    return '$count 個附件，匯出於 $date';
  }

  @override
  String get attachmentStartImport => '開始匯入';

  @override
  String get attachmentPreview => '預覽附件';

  @override
  String attachmentPreviewSubtitle(int count) {
    return '共 $count 張圖片';
  }

  @override
  String get attachmentPreviewEmpty => '暫無附件';

  @override
  String get attachmentExportPreviewTitle => '匯出預覽';

  @override
  String get attachmentImportPreviewTitle => '匯入預覽';

  @override
  String get shortcutsGuide => '快捷指令';

  @override
  String get shortcutsGuideDesc => '快速開啟語音、拍照等記帳方式';

  @override
  String get shortcutsIntroTitle => '快速記帳';

  @override
  String get shortcutsIntroDesc => '使用快捷指令，可以在桌面直接開啟語音記帳、拍照記帳等功能，無需先開啟 App。';

  @override
  String get availableShortcuts => '可用快捷指令';

  @override
  String get shortcutVoice => '語音記帳';

  @override
  String get shortcutVoiceDesc => '透過語音快速記錄帳單';

  @override
  String get shortcutImage => '圖片記帳';

  @override
  String get shortcutImageDesc => '從相簿選擇圖片識別帳單';

  @override
  String get shortcutCamera => '拍照記帳';

  @override
  String get shortcutCameraDesc => '拍照識別帳單';

  @override
  String get shortcutNewExpense => '快捷記支出';

  @override
  String get shortcutNewExpenseDesc => '直接打開支出記帳頁面';

  @override
  String get shortcutNewIncome => '快捷記收入';

  @override
  String get shortcutNewIncomeDesc => '直接打開收入記帳頁面';

  @override
  String get shortcutNewTransfer => '快捷記轉帳';

  @override
  String get shortcutNewTransferDesc => '直接打開轉帳記帳頁面';

  @override
  String get shortcutUrlCopied => '連結已複製到剪貼簿';

  @override
  String get howToAddShortcut => '如何新增快捷指令';

  @override
  String get iosShortcutStep1 => '開啟「捷徑」App';

  @override
  String get iosShortcutStep2 => '點擊右上角「+」新建捷徑';

  @override
  String get iosShortcutStep3 => '加入「開啟 URL」動作';

  @override
  String get iosShortcutStep4 => '貼上上方複製的連結（如 beecount://voice）';

  @override
  String get iosShortcutStep5 => '儲存後，可加入桌面使用';

  @override
  String get androidShortcutStep1 => '下載支援建立捷徑的應用程式（如 Shortcut Maker）';

  @override
  String get androidShortcutStep2 => '選擇「URL 捷徑」';

  @override
  String get androidShortcutStep3 => '貼上上方複製的連結（如 beecount://voice）';

  @override
  String get androidShortcutStep4 => '設定圖示和名稱後加入桌面';

  @override
  String get shortcutsTip => '小提示';

  @override
  String get shortcutsTipDesc => '快捷指令需要搭配 AI 功能使用。請確保已開啟智慧識別並設定好 API Key。';

  @override
  String get shortcutOpenShortcutsApp => '開啟捷徑 App';

  @override
  String get shortcutAutoAdd => '自動記帳介面';

  @override
  String get shortcutAutoAddDesc => '透過 URL 參數自動建立帳單，適合與快捷指令、自動化工具配合使用。';

  @override
  String get shortcutAutoAddExample => '範例連結：';

  @override
  String get shortcutAutoAddParams => '支援的參數：';

  @override
  String get shortcutParamAmount => '金額（必填）';

  @override
  String get shortcutParamType => '類型：expense（支出）/ income（收入）/ transfer（轉帳）';

  @override
  String get shortcutParamCategory => '分類名稱（需與App中已有分類相符）';

  @override
  String get shortcutParamNote => '備註';

  @override
  String get shortcutParamAccount => '帳戶名稱（需與App中已有帳戶相符）';

  @override
  String get shortcutParamTags => '標籤（多個用逗號分隔）';

  @override
  String get shortcutParamDate => '日期（ISO格式，如 2024-01-15）';

  @override
  String get quickActionImage => '圖片記帳';

  @override
  String get quickActionCamera => '拍照記帳';

  @override
  String get quickActionVoice => '語音記帳';

  @override
  String get quickActionAiChat => 'AI 小助手';

  @override
  String get calendarTitle => '日曆';

  @override
  String get calendarToday => '今天';

  @override
  String get calendarNoTransactions => '當天無交易';

  @override
  String get calendarAddTransaction => '在該日記帳';

  @override
  String get calendarAddTransactionTooltip => '新增該日記帳';

  @override
  String get commonUncategorized => '未分類';

  @override
  String get commonSaved => '已儲存';

  @override
  String get aiProviderManageTitle => '服務商管理';

  @override
  String get aiProviderManageSubtitle => '管理AI服務商設定';

  @override
  String get aiProviderAdd => '新增服務商';

  @override
  String get aiProviderBuiltIn => '內建';

  @override
  String get aiProviderEmpty => '暫無服務商設定';

  @override
  String get aiProviderNoApiKey => '未設定 API Key';

  @override
  String get aiProviderTapToEdit => '點擊編輯';

  @override
  String get aiProviderDeleteTitle => '刪除服務商';

  @override
  String aiProviderDeleteConfirm(String name) {
    return '確定刪除服務商「$name」嗎？使用該服務商的能力將自動切換到預設服務商。';
  }

  @override
  String get aiProviderDeleted => '服務商已刪除';

  @override
  String get aiProviderEditTitle => '編輯服務商';

  @override
  String get aiProviderAddTitle => '新增服務商';

  @override
  String get aiProviderBasicInfo => '基本資訊';

  @override
  String get aiProviderName => '服務商名稱';

  @override
  String get aiProviderNameHint => '如：矽基流動、DeepSeek';

  @override
  String get aiProviderNameRequired => '請輸入服務商名稱';

  @override
  String get aiProviderBaseUrlRequired => '請輸入 Base URL';

  @override
  String get aiProviderModels => '模型設定';

  @override
  String get aiProviderModelsHint => '留空的能力將無法使用該服務商';

  @override
  String get aiCapabilityText => '文字';

  @override
  String get aiCapabilityVision => '視覺';

  @override
  String get aiCapabilitySpeech => '語音';

  @override
  String get aiCapabilitySelectTitle => '能力綁定';

  @override
  String get aiCapabilitySelectSubtitle => '為每個AI能力選擇服務商';

  @override
  String get aiCapabilityTextChat => '文字對話';

  @override
  String get aiCapabilityTextChatDesc => '用於AI對話和文字帳單提取';

  @override
  String get aiCapabilityImageUnderstand => '圖片理解';

  @override
  String get aiCapabilityImageUnderstandDesc => '用於圖片帳單識別';

  @override
  String get aiCapabilitySpeechToText => '語音轉文字';

  @override
  String get aiCapabilitySpeechToTextDesc => '用於語音記帳';

  @override
  String get aiProviderTestRun => '點擊測試';

  @override
  String get aiProviderTestRunning => '測試中...';

  @override
  String get aiProviderTestSuccess => '測試通過';

  @override
  String get aiProviderTestFailed => '測試失敗';

  @override
  String get aiProviderTestAll => '一鍵測試全部';

  @override
  String get aiProviderTestAllRetry => '重新測試';

  @override
  String get aiModelInputHelper => '留空則使用預設模型';

  @override
  String get syncPreviewTitle => '同步預覽';

  @override
  String get syncPreviewSelectAll => '全選';

  @override
  String get syncPreviewDeselectAll => '取消全選';

  @override
  String get syncPreviewAdded => '新增';

  @override
  String get syncPreviewModified => '修改';

  @override
  String get syncPreviewDeleted => '刪除';

  @override
  String syncPreviewAddedCount(int count) {
    return '新增 $count 條';
  }

  @override
  String syncPreviewModifiedCount(int count) {
    return '修改 $count 條';
  }

  @override
  String syncPreviewDeletedCount(int count) {
    return '刪除 $count 條';
  }

  @override
  String syncPreviewApply(int count) {
    return '套用 $count 項';
  }

  @override
  String get syncPreviewEmpty => '雲端資料與本機一致，無需同步';

  @override
  String get syncPreviewOldFormat => '雲端資料格式較舊，將執行全量替換';

  @override
  String get syncPreviewOldFormatMessage => '雲端資料不包含同步標識，無法逐條對比。將清空當前帳本資料並從雲端重新匯入。';

  @override
  String syncPreviewApplied(int count) {
    return '已套用 $count 項變更';
  }

  @override
  String get cloudSyncGuideTitle => '雲端同步使用指南';

  @override
  String get cloudSyncGuideGotIt => '我知道了';

  @override
  String get cloudSyncGuideHowItWorks => '運作原理';

  @override
  String get cloudSyncGuideHowItem1 => '上傳：將當前帳本的全部資料打包上傳至雲端，覆蓋雲端舊資料';

  @override
  String get cloudSyncGuideHowItem2 => '下載：從雲端拉取資料，與本機逐條比對差異，您可以選擇要同步哪些變更';

  @override
  String get cloudSyncGuideHowItem3 => '雲端始終只儲存最後一次上傳的完整快照，不保留歷史版本';

  @override
  String get cloudSyncGuideCorrect => '正確的使用方式';

  @override
  String get cloudSyncGuideCorrectItem1 => '同一時間只在一台裝置上記帳，完成後上傳';

  @override
  String get cloudSyncGuideCorrectItem2 => '切換裝置前，先在新裝置上下載同步';

  @override
  String get cloudSyncGuideCorrectItem3 => '下載時仔細查看預覽，確認每條變更再套用';

  @override
  String get cloudSyncGuideCorrectItem4 => '養成「編輯→上傳→切換裝置→下載→編輯」的習慣';

  @override
  String get cloudSyncGuideWrong => '應避免的用法';

  @override
  String get cloudSyncGuideWrongItem1 => '兩台裝置同時編輯同一帳本，後上傳的會覆蓋先上傳的改動';

  @override
  String get cloudSyncGuideWrongItem2 => '上傳後立刻在另一台裝置下載，檔案服務可能有數秒到數分鐘的同步延遲，請稍候再試';

  @override
  String get cloudSyncGuideWrongItem3 => '長時間不同步後一次性下載大量變更，容易遺漏需要處理的差異';

  @override
  String get cloudSyncGuideLimitations => '已知限制';

  @override
  String get cloudSyncGuideLimitItem1 => '非即時同步：需手動點擊上傳和下載';

  @override
  String get cloudSyncGuideLimitItem2 => '無衝突合併：不會自動合併兩端的修改，以最後上傳的為準';

  @override
  String get cloudSyncGuideLimitItem3 => '檔案服務延遲：上傳後雲端檔案可能需要數秒到數分鐘才能被其他裝置讀取，取決於您使用的雲端服務';

  @override
  String get cloudSyncGuideLimitItem4 => '不含附件：交易的圖片附件不參與同步，需透過資料管理單獨匯出';

  @override
  String get mineMultiDeviceSyncTitle => '多裝置同步';

  @override
  String get mineMultiDeviceSyncSubtitle => '進入頁面時自動檢查雲端變更';

  @override
  String get appLockTitle => '應用鎖';

  @override
  String get appLockDesc => 'PIN碼與生物辨識保護隱私';

  @override
  String get appLockEnable => '啟用應用鎖';

  @override
  String get appLockEnableDesc => '啟動和切回應用時需要驗證身份';

  @override
  String get appLockSetPin => '設定密碼';

  @override
  String get appLockChangePin => '修改密碼';

  @override
  String get appLockVerifyPin => '驗證密碼';

  @override
  String get appLockVerifyCurrentPin => '請輸入當前密碼';

  @override
  String get appLockSetNewPin => '請設定新密碼';

  @override
  String get appLockConfirmPin => '請再次輸入密碼';

  @override
  String get appLockEnterPin => '請輸入密碼';

  @override
  String get appLockPinSetSuccess => '密碼設定成功';

  @override
  String get appLockDisabled => '應用鎖已關閉';

  @override
  String get appLockBiometric => '生物辨識解鎖';

  @override
  String get appLockBiometricDesc => '使用Face ID或指紋快速解鎖';

  @override
  String get appLockBiometricReason => '請驗證身份以解鎖蜜蜂記帳';

  @override
  String get appLockTimeout => '自動鎖定時間';

  @override
  String get appLockTimeoutImmediate => '立即';

  @override
  String get appLockTimeout1Min => '1分鐘後';

  @override
  String get appLockTimeout5Min => '5分鐘後';

  @override
  String get appLockTimeout15Min => '15分鐘後';

  @override
  String get creditCardSettings => '信用卡設定';

  @override
  String get accountTabValuation => '估值帳戶';

  @override
  String get creditCardDaysRequired => '請選擇帳單日和還款日';

  @override
  String get creditLimit => '信用額度';

  @override
  String get creditLimitHint => '請輸入信用額度';

  @override
  String get billingDay => '帳單日';

  @override
  String get paymentDueDay => '還款日';

  @override
  String get creditUsed => '已用額度';

  @override
  String get creditAvailable => '可用額度';

  @override
  String get creditCardOwed => '待還款';

  @override
  String dayOfMonth(int day) {
    return '每月$day日';
  }

  @override
  String get creditCardReminderTitle => '還款提醒';

  @override
  String get creditCardReminderDesc => '在還款日前提醒還款';

  @override
  String creditCardReminderDaysBefore(int days) {
    return '提前$days天提醒';
  }

  @override
  String get creditCardInitialBalanceHint => '目前欠款（填負數）';

  @override
  String get selectDay => '選擇日期';

  @override
  String get accountBankName => '開戶行';

  @override
  String get accountBankNameHint => '例如：工商銀行';

  @override
  String get accountCardLastFour => '卡號後四位';

  @override
  String get accountCardLastFourHint => '例如：1234';

  @override
  String get accountNote => '備註';

  @override
  String get accountNoteHint => '新增備註資訊';

  @override
  String get accountMetaInfo => '帳戶資訊';

  @override
  String get accountBalanceTrend => '餘額趨勢';

  @override
  String get accountCategoryBreakdown => '分類統計';

  @override
  String get accountCategoryExpense => '支出';

  @override
  String get accountCategoryIncome => '收入';

  @override
  String get accountNoMoreData => '沒有更多資料了';

  @override
  String get totalAssets => '總資產';

  @override
  String get totalLiabilities => '總負債';

  @override
  String get assetAccounts => '資產帳戶';

  @override
  String get liabilityAccounts => '負債帳戶';

  @override
  String get assetComposition => '資產構成';

  @override
  String get accountTypeInvestment => '投資理財';

  @override
  String get accountTypeLoan => '貸款';

  @override
  String get accountTypeReceivable => '應收款';

  @override
  String get accountTypeRealEstate => '不動產';

  @override
  String get accountTypeVehicle => '車輛';

  @override
  String get accountTypeInsurance => '保險';

  @override
  String get accountTypeSocialFund => '公積金/社保';

  @override
  String get valuationCurrentValue => '當前估值';

  @override
  String get valuationCurrentDebt => '當前欠款';

  @override
  String get valuationUpdateValue => '更新估值';

  @override
  String get valuationUpdateDebt => '更新欠款';

  @override
  String valuationLastUpdated(String date) {
    return '上次更新: $date';
  }

  @override
  String get valuationAccountHint => '請輸入當前估值';

  @override
  String get valuationDebtHint => '請輸入當前欠款金額';

  @override
  String get accountGroupTradable => '日常帳戶';

  @override
  String get accountGroupValuation => '資產/負債';

  @override
  String creditCardBillingInfo(int billingDay, int paymentDueDay) {
    return '每月$billingDay日出帳 · $paymentDueDay日還款';
  }

  @override
  String creditCardDaysUntilPayment(int days) {
    return '距還款日還有$days天';
  }

  @override
  String get creditCardPaymentDueToday => '今天是還款日';

  @override
  String get creditCardQuickRepay => '記一筆還款';

  @override
  String get budgetManagement => '預算管理';

  @override
  String get budgetManagementDesc => '設置月度預算，控制支出';

  @override
  String get budgetSetupHint => '設置預算，輕鬆掌控每月開支';

  @override
  String get budgetSetupAction => '去設置';

  @override
  String cloudSyncPushConflicts(int count) {
    return '發現 $count 項版本衝突。';
  }

  @override
  String cloudSyncPushUnconfirmed(int count) {
    return '$count 項變更尚未得到確認，已保留待傳。';
  }

  @override
  String get syncPullBlocked => '雲端更新受阻';

  @override
  String syncPullInvalidField(String field) {
    return '無法辨識這筆帳單的$field';
  }

  @override
  String syncPullAmbiguousName(String field) {
    return '有多個同名$field，無法確定這筆帳單用的是哪一個';
  }

  @override
  String get syncPullInvalidFormat => '本機無法讀取雲端傳來的部分內容';

  @override
  String get syncPullMultipleMatches => '找到多筆相符的紀錄，無法確定該用哪一筆';

  @override
  String get syncPullUnknownError => '這次雲端更新未能儲存到本機，原因暫時不明';

  @override
  String get syncPullTransaction => '帳單';

  @override
  String syncPullTransactionTime(String time) {
    return '帳單時間 $time';
  }

  @override
  String get syncPullImpact => '所有帳本暫時收不到雲端更新，你仍可在本機記帳。';

  @override
  String get syncHealthTitle => '同步狀態';

  @override
  String get cloudSyncHelpTitle => '同步說明 · 為什麼有時同步不動？';

  @override
  String get cloudSyncHelpModesTitle => '三種同步方式';

  @override
  String get cloudSyncHelpModesBody => '• 增量同步（日常自動）：記一筆 / 改一筆後，只把這條變化自動上傳下載，快、無需手動操作 —— 平時一直在跑的就是它。\n• 全量上傳：首次開啟雲同步、或雲端還沒有這個帳本的資料時，把本機全部資料一次性推上雲。\n• 全量下載：換新裝置、重裝、或本機為空時，從雲端把全部資料拉下來。';

  @override
  String get cloudSyncHelpWhenFullTitle => '什麼時候才會走全量？';

  @override
  String get cloudSyncHelpWhenFullBody => '全量只在某一端資料為空時才會自動觸發（首次開啟雲同步 / 換新裝置 / 重裝 / 清空了本機或雲端資料）。只要兩端都有資料，之後一直走增量，不會無故重來。想強制重新全量同步，得先清空對應端的資料。';

  @override
  String get cloudSyncHelpStuckTitle => '為什麼有時同步不動 / 卡住';

  @override
  String get cloudSyncHelpStuckBody => '• 全量上傳 / 下載不支援斷點續傳：中途斷網、或 App 被切到背景被系統清掉，會從頭重來，不會接著傳。資料多時請用穩定網路（建議 Wi-Fi）耐心等它跑完，別中途切走。\n• 增量同步是斷點安全的，日常同步不受影響。';

  @override
  String get cloudSyncHelpTroubleshootTitle => '排查辦法';

  @override
  String get cloudSyncHelpTroubleshootBody => '• 先在本頁下拉做一次「深度檢測」，對比本機與雲端差異。\n• 仍有問題，去「日誌中心」查看同步日誌（含失敗原因），方便回報。';

  @override
  String get cloudSyncHelpOpenLogCenter => '開啟日誌中心';

  @override
  String syncHealthCheckFailed(String msg) {
    return '檢測失敗：$msg';
  }

  @override
  String get syncHealthHasDiff => '偵測到差異，已自動同步';

  @override
  String get syncHealthInSync => '本地與雲端一致';

  @override
  String get syncHealthGroupCurrentLedger => '當前帳本';

  @override
  String get syncHealthGroupAll => '全部帳本';

  @override
  String get syncHealthRowTx => '交易';

  @override
  String get syncHealthRowAttachment => '附件';

  @override
  String get syncHealthRowCategoryIcon => '分類圖示';

  @override
  String get syncHealthRowBudget => '預算';

  @override
  String get syncHealthRowAccount => '帳戶';

  @override
  String get syncHealthRowCategory => '分類';

  @override
  String get syncHealthRowTag => '標籤';

  @override
  String get syncHealthRowUnpushed => '未推送變更';

  @override
  String syncHealthRecentConflicts(int count) {
    return '過去 7 天有 $count 項本機變更因版本衝突未獲雲端接受。';
  }

  @override
  String syncHealthValue(int local, int remote) {
    return '本地 $local · 雲端 $remote';
  }

  @override
  String syncHealthValueRemoteMissing(int local) {
    return '本地 $local · 雲端 —';
  }

  @override
  String get twofaChallengeTitle => '二次驗證';

  @override
  String get twofaMethodTotp => '動態碼';

  @override
  String get twofaMethodRecovery => '恢復碼';

  @override
  String get twofaTotpHint => '請輸入 authenticator app(Google Authenticator / 1Password / Authy 等)上的 6 位動態碼。';

  @override
  String get twofaRecoveryHint => '請輸入啟用 2FA 時保存的恢復碼(如 abcd-efgh),每個碼只能使用一次。';

  @override
  String get twofaTotpInputPlaceholder => '輸入 6 位動態碼';

  @override
  String get twofaRecoveryInputPlaceholder => '輸入恢復碼';

  @override
  String twofaCountdown(String time) {
    return '剩餘時間 $time';
  }

  @override
  String get twofaVerifyButton => '驗證';

  @override
  String get twofaStatusTitle => '二次驗證';

  @override
  String get twofaStatusEnabled => '已啟用 ✓';

  @override
  String get twofaStatusDisabled => '未啟用';

  @override
  String twofaStatusEnabledAt(String date) {
    return '啟用於 $date';
  }

  @override
  String get twofaStatusManageHint => '請前往 Web 端管理(啟用 / 禁用 / 重新生成恢復碼)';

  @override
  String get twofaStatusOpenWeb => '前往 Web 端啟用 →';

  @override
  String get sharedRoleOwner => '所有者';

  @override
  String get sharedRoleEditor => '編輯者';

  @override
  String get sharedRoleViewer => '查看者';

  @override
  String get commonCopied => '已複製';

  @override
  String get commonRemove => '移除';

  @override
  String get sharedJoinPageTitle => '加入共享帳本';

  @override
  String get sharedJoinPageSubtitle => '輸入邀請碼或點擊對方分享的連結';

  @override
  String get sharedJoinEnterCode => '輸入邀請碼';

  @override
  String get sharedJoinEnterCodeHint => '邀請碼 6 位,全大寫字母數字。也可直接點擊邀請方分享的短連結跳過此步。';

  @override
  String get sharedJoinPreviewButton => '驗證邀請碼';

  @override
  String get sharedJoinAcceptButton => '加入帳本';

  @override
  String sharedJoinInvitedBy(String name) {
    return '$name 邀請你加入';
  }

  @override
  String sharedJoinRoleLine(String role) {
    return '角色:$role';
  }

  @override
  String sharedJoinExpiresInMinutes(int n) {
    return '有效期還剩 $n 分鐘';
  }

  @override
  String sharedJoinExpiresInHours(int n) {
    return '有效期還剩 $n 小時';
  }

  @override
  String sharedJoinExpiresInDays(int n) {
    return '有效期還剩 $n 天';
  }

  @override
  String sharedJoinSuccess(String name) {
    return '已加入「$name」';
  }

  @override
  String get sharedJoinCodeFormatError => '邀請碼格式不對,請輸入 6 位字母數字';

  @override
  String get sharedJoinInvalidOrExpired => '邀請碼無效或已過期,請向邀請人索取新碼';

  @override
  String get sharedJoinAlreadyMember => '你已經是該帳本成員';

  @override
  String get sharedJoinMemberLimit => '該帳本成員已滿,請聯絡帳本所有者';

  @override
  String get sharedInvitePageTitle => '邀請新成員';

  @override
  String get sharedInviteFormRole => '角色';

  @override
  String get sharedInviteFormExpiry => '有效期';

  @override
  String sharedInviteExpiryHours(int n) {
    return '$n 小時';
  }

  @override
  String sharedInviteExpiryDays(int n) {
    return '$n 天';
  }

  @override
  String get sharedInviteGenerate => '生成邀請碼';

  @override
  String get sharedInviteGenerateAnother => '生成另一個邀請碼';

  @override
  String get sharedInviteCopyCode => '複製邀請碼';

  @override
  String get sharedInviteCopyLink => '複製連結';

  @override
  String get sharedInviteShareLink => '分享給好友';

  @override
  String sharedInviteExpiresAt(String dt) {
    return '邀請將在 $dt 失效';
  }

  @override
  String get sharedInviteWarning => '⚠️ 不要把邀請碼發到公開群 / 朋友圈。拿到碼的任何人都可加入帳本;洩漏後請到成員管理頁撤銷並重新生成。';

  @override
  String get sharedInviteInstruction => '把邀請碼或短連結發給對方。對方裝上 BeeCount 後,點擊連結或在「我的 → 加入共享帳本」輸入碼即可加入。';

  @override
  String sharedInviteShareText(String ledger, String code, String url) {
    return '邀請你加入 BeeCount 共享帳本「$ledger」\n\n邀請碼:$code\n連結:$url\n\n點擊連結或在 BeeCount → 我的 → 加入共享帳本輸入此碼即可。';
  }

  @override
  String get sharedMembersPageTitle => '成員管理';

  @override
  String get sharedMembersYou => '你';

  @override
  String get sharedMembersInviteCta => '邀請新成員';

  @override
  String get sharedMembersLeaveCta => '退出帳本';

  @override
  String get sharedMembersLeaveTitle => '退出帳本';

  @override
  String sharedMembersLeaveConfirm(String name) {
    return '退出「$name」後將無法再訪問其中的交易。確定繼續嗎?';
  }

  @override
  String get sharedMembersLeaveDone => '已退出帳本';

  @override
  String get sharedMembersRemoveTitle => '移除成員';

  @override
  String get sharedMembersRemoveCta => '移除該成員';

  @override
  String sharedMembersRemoveConfirm(String name) {
    return '確定移除 $name?ta 將立即失去對該帳本的訪問。';
  }

  @override
  String get sharedMembersRemoved => '已移除成員';

  @override
  String get sharedMembersTransferTitle => '轉讓所有權';

  @override
  String get sharedMembersTransferTo => '轉讓給該成員';

  @override
  String sharedMembersTransferConfirm(String name) {
    return '把帳本所有權轉給 $name?你將變為編輯者,無法再邀請人 / 改帳本名 / 刪帳本。';
  }

  @override
  String get sharedMembersTransferConfirmCta => '確認轉讓';

  @override
  String get sharedMembersTransferDone => '已轉讓所有權';

  @override
  String sharedTxRecordedBy(String name) {
    return '$name 記的';
  }

  @override
  String sharedTxCreatedBy(String name) {
    return '$name 建立';
  }

  @override
  String sharedTxEditedBy(String name) {
    return '$name 最後編輯';
  }

  @override
  String sharedTxCreatedAndEditedBy(String name) {
    return '$name 建立並編輯';
  }

  @override
  String get sharedRequiresCloudSync => '請先啟用雲端同步';

  @override
  String get sharedMembersStatsTitle => '成員收支';

  @override
  String get sharedMembersStatsEmpty => '本期暫無記帳';

  @override
  String get sharedMembersStatsLoading => '載入中…';

  @override
  String get sharedMembersStatsIncome => '總收入';

  @override
  String get sharedMembersStatsExpense => '總支出';

  @override
  String sharedMembersStatsTxCount(int count) {
    return '$count筆';
  }

  @override
  String get maintenanceOrphanCleanupTitle => '資料清理';

  @override
  String get maintenanceOrphanCleanupSubtitle => '檢查並清理本地孤兒資料';

  @override
  String get maintenanceOrphanRescan => '重新掃描';

  @override
  String get maintenanceOrphanEmpty => '本地資料乾淨,未發現孤兒資料';

  @override
  String get maintenanceOrphanGroupDb => '資料庫孤兒';

  @override
  String get maintenanceOrphanGroupFile => '磁碟檔案孤兒';

  @override
  String get maintenanceOrphanGroupSync => '同步狀態孤兒';

  @override
  String maintenanceOrphanSummary(int count) {
    return '發現 $count 項異常';
  }

  @override
  String maintenanceOrphanSummarySize(String size) {
    return '可釋放空間約 $size';
  }

  @override
  String get maintenanceOrphanSelectAll => '全選';

  @override
  String get maintenanceOrphanDeselectAll => '取消全選';

  @override
  String get maintenanceOrphanDeleteOne => '刪除此項';

  @override
  String maintenanceOrphanSelectedHint(int count) {
    return '已選 $count 項';
  }

  @override
  String get maintenanceOrphanCleanSelected => '清理已選';

  @override
  String get maintenanceOrphanConfirmTitle => '確認清理';

  @override
  String maintenanceOrphanConfirmDeleteOne(String title) {
    return '確定清理「$title」嗎？操作不可撤銷。';
  }

  @override
  String maintenanceOrphanConfirmDeleteBatch(int count) {
    return '確定清理選中的 $count 項嗎？操作不可撤銷。';
  }

  @override
  String maintenanceOrphanCleanSuccess(int count) {
    return '已清理 $count 項';
  }

  @override
  String maintenanceOrphanCleanPartial(int ok, int fail) {
    return '成功 $ok 項,失敗 $fail 項';
  }

  @override
  String get syncProgressTitle => '正在同步';

  @override
  String syncProgressCount(int applied, int total) {
    return '$applied / $total 條';
  }

  @override
  String get exchangeRatePageTitle => '匯率管理';

  @override
  String get exchangeRateEntrySubtitle => '自動取得匯率，支援手動修正';

  @override
  String get baseCurrencyLabel => '主幣種';

  @override
  String get rateSourceAuto => '自動';

  @override
  String get rateSourceManual => '手動';

  @override
  String rateUpdatedAt(String date) {
    return '$date 更新';
  }

  @override
  String get rateNotFetched => '未取得';

  @override
  String get rateTapToSet => '點擊手動設定';

  @override
  String get rateEditTitle => '編輯匯率';

  @override
  String rateInverseHint(String base, String rate, String quote) {
    return '反向參考:1 $base ≈ $rate $quote';
  }

  @override
  String get rateResetToAuto => '恢復自動';

  @override
  String get rateRefreshSuccess => '匯率已更新';

  @override
  String get rateRefreshFailed => '取得失敗,可手動設定匯率';

  @override
  String get ratesEmptyHint => '給帳戶設定不同幣種後,這裡會出現可管理的匯率';

  @override
  String get rateDisclaimer => '資料來源:開源匯率資料,每日更新;折算僅供參考,可能與銀行實際牌價有差異。';

  @override
  String convertedNetWorth(String currency) {
    return '淨資產(折$currency)';
  }

  @override
  String convertedFootnote(String date) {
    return '按 $date 匯率折算,點擊管理匯率';
  }

  @override
  String convertedPartialWarning(String currencies) {
    return '$currencies 未折算,點擊設定匯率';
  }

  @override
  String get unconvertedBadge => '未折算';

  @override
  String get commonDetail => '詳情';

  @override
  String get conversionDetailTitle => '折算詳情';

  @override
  String get assetConversionToggle => '按主幣種折算';

  @override
  String rateManualApplied(int count) {
    return '已套用 $count 條手動匯率';
  }

  @override
  String get netWorthTrendTitle => '淨值趨勢';

  @override
  String get netWorthTrend3M => '3個月';

  @override
  String get netWorthTrend6M => '6個月';

  @override
  String get netWorthTrend12M => '12個月';

  @override
  String get netWorthTrendAll => '全部';

  @override
  String get netWorthTrendLineNet => '淨資產';

  @override
  String get netWorthTrendLineAssets => '總資產';

  @override
  String get netWorthTrendLineLiabilities => '總負債';

  @override
  String get netWorthTrendMultiCurrencyNote => '歷史淨值為各幣種原值相加,未折算';

  @override
  String get txFlagExcludeFromStats => '不計入收支';

  @override
  String get txFlagExcludeFromBudget => '不計入預算';

  @override
  String get txFlagMoreOptions => '更多選項';

  @override
  String get txFlagDialogTitle => '帳單標記';

  @override
  String get txFlagExcludeFromStatsHint => '不計入收支統計,但仍計入帳戶餘額';

  @override
  String get txFlagExcludeFromBudgetHint => '不佔用預算額度';

  @override
  String get txFlagExcludedTag => '不計收支';

  @override
  String get txFlagBudgetExcludedTag => '不計預算';

  @override
  String get txCurrencyLabel => '幣種';

  @override
  String get txRateLabel => '匯率';

  @override
  String get transactionDoubleTapHint => '雙擊再記';

  @override
  String get transactionSavedNextCategory => '已儲存，請選下一筆分類';

  @override
  String txConvertedPreview(Object amount, Object currency) {
    return '≈ $amount $currency';
  }

  @override
  String get txRateMissingHint => '請手動填寫本筆匯率後儲存';

  @override
  String get txCrossCurrencyTransferBlocked => '暫不支援跨幣種轉帳,請分別記兩筆或使用同幣種帳戶';

  @override
  String get ledgerBaseCurrencyLabel => '主幣種';

  @override
  String statsConvertedFootnote(Object currency) {
    return '含外幣,已按各筆記帳時匯率折算為 $currency';
  }

  @override
  String get ledgerCurrencyChangeRecalcHint => '修改本位幣將按當前匯率重算全部歷史交易的折算值';

  @override
  String get recalcForeignTxBanner => '偵測到該帳本有未折算的外幣交易';

  @override
  String get recalcForeignTxAction => '按當前匯率重算折算';

  @override
  String recalcForeignTxDone(int count) {
    return '已重算 $count 筆外幣交易的折算值';
  }

  @override
  String get txCurrencyPickerTitle => '選擇幣種';

  @override
  String recalcSyncCountHint(int count) {
    return '將重算並同步 $count 筆交易';
  }

  @override
  String get exportCsvHeaderCurrency => '幣種';

  @override
  String get importFieldCurrency => '幣種';

  @override
  String get currencyMOP => '澳門元';

  @override
  String get currencyMNT => '蒙古圖格里克';

  @override
  String get currencyKPW => '朝鲜元';

  @override
  String get currencyKHR => '柬埔寨瑞爾';

  @override
  String get currencyLAK => '老撾基普';

  @override
  String get currencyBND => '文萊元';

  @override
  String get currencyNPR => '尼泊爾盧比';

  @override
  String get currencyBTN => '不丹努爾特魯姆';

  @override
  String get currencyMVR => '馬爾地夫拉菲亞';

  @override
  String get currencyAFN => '阿富汗尼';

  @override
  String get currencyUZS => '烏茲別克斯坦索姆';

  @override
  String get currencyTJS => '塔吉克斯坦索莫尼';

  @override
  String get currencyTMT => '土庫曼馬納特';

  @override
  String get currencyKGS => '吉爾吉斯斯坦索姆';

  @override
  String get currencyQAR => '卡塔爾里亞爾';

  @override
  String get currencyKWD => '科威特第納爾';

  @override
  String get currencyBHD => '巴林第納爾';

  @override
  String get currencyOMR => '阿曼里亞爾';

  @override
  String get currencyJOD => '约旦第納爾';

  @override
  String get currencyLBP => '黎巴嫩鎊';

  @override
  String get currencyIQD => '伊拉克第納爾';

  @override
  String get currencyIRR => '伊朗里亞爾';

  @override
  String get currencyYER => '也門里亞爾';

  @override
  String get currencySYP => '敘利亞鎊';

  @override
  String get currencyGEL => '格魯吉亞拉里';

  @override
  String get currencyAMD => '亞美尼亞德拉姆';

  @override
  String get currencyAZN => '亞塞拜然馬納特';

  @override
  String get currencyRON => '羅馬尼亞列伊';

  @override
  String get currencyBGN => '保加利亞列弗';

  @override
  String get currencyRSD => '塞爾維亞第納爾';

  @override
  String get currencyISK => '冰島克朗';

  @override
  String get currencyMDL => '摩爾多瓦列伊';

  @override
  String get currencyALL => '阿爾巴尼亞列克';

  @override
  String get currencyMKD => '北馬其頓第納爾';

  @override
  String get currencyBAM => '波赫可兌換馬克';

  @override
  String get currencyGIP => '直布羅陀鎊';

  @override
  String get currencyGTQ => '瓜地馬拉格查爾';

  @override
  String get currencyHNL => '洪都拉斯伦皮拉';

  @override
  String get currencyNIO => '尼加拉瓜科多巴';

  @override
  String get currencyCRC => '哥斯達黎加科朗';

  @override
  String get currencyPAB => '巴拿馬巴波亞';

  @override
  String get currencyDOP => '多米尼加比索';

  @override
  String get currencyCUP => '古巴比索';

  @override
  String get currencyJMD => '牙買加元';

  @override
  String get currencyTTD => '特立尼達和多巴哥元';

  @override
  String get currencyBSD => '巴哈馬元';

  @override
  String get currencyBBD => '巴巴多斯元';

  @override
  String get currencyBZD => '伯利茲元';

  @override
  String get currencyHTG => '海地古德';

  @override
  String get currencyXCD => '東加勒比元';

  @override
  String get currencyKYD => '開曼群島元';

  @override
  String get currencyAWG => '阿魯巴弗羅林';

  @override
  String get currencyANG => '荷屬安的列斯盾';

  @override
  String get currencyBMD => '百慕大元';

  @override
  String get currencyUYU => '烏拉圭比索';

  @override
  String get currencyPYG => '巴拉圭瓜拉尼';

  @override
  String get currencyBOB => '玻利維亞诺';

  @override
  String get currencyVES => '委內瑞拉玻利瓦爾';

  @override
  String get currencyGYD => '圭亞那元';

  @override
  String get currencySRD => '蘇里南元';

  @override
  String get currencyFJD => '斐濟元';

  @override
  String get currencyPGK => '巴布亞新幾內亞基那';

  @override
  String get currencySBD => '所羅門群島元';

  @override
  String get currencyTOP => '湯加潘加';

  @override
  String get currencyVUV => '瓦努阿圖瓦圖';

  @override
  String get currencyWST => '薩摩亞塔拉';

  @override
  String get currencyXPF => '太平洋法郎';

  @override
  String get currencyKES => '肯尼亞先令';

  @override
  String get currencyGHS => '加納塞地';

  @override
  String get currencyMAD => '摩洛哥迪拉姆';

  @override
  String get currencyDZD => '阿爾及利亞第納爾';

  @override
  String get currencyTND => '突尼斯第納爾';

  @override
  String get currencyLYD => '利比亞第納爾';

  @override
  String get currencyETB => '埃塞俄比亞比爾';

  @override
  String get currencyUGX => '烏干達先令';

  @override
  String get currencyTZS => '坦桑尼亞先令';

  @override
  String get currencyRWF => '盧旺達法郎';

  @override
  String get currencyXAF => '中非法郎';

  @override
  String get currencyXOF => '西非法郎';

  @override
  String get currencyMUR => '毛里求斯盧比';

  @override
  String get currencyBWP => '博茨瓦納普拉';

  @override
  String get currencyNAD => '納米比亞元';

  @override
  String get currencyZMW => '贊比亞克瓦查';

  @override
  String get currencyMWK => '馬拉威乖查';

  @override
  String get currencyMZN => '莫桑比克梅蒂卡爾';

  @override
  String get currencyAOA => '安哥拉宽扎';

  @override
  String get currencyCDF => '剛果法郎';

  @override
  String get currencyGMD => '岡比亞達拉西';

  @override
  String get currencyGNF => '幾內亞法郎';

  @override
  String get currencyLRD => '利比里亞元';

  @override
  String get currencySLE => '塞拉利昂利昂';

  @override
  String get currencySDG => '蘇丹鎊';

  @override
  String get currencySSP => '南蘇丹鎊';

  @override
  String get currencySOS => '索馬利亞先令';

  @override
  String get currencyDJF => '吉布提法郎';

  @override
  String get currencyERN => '厄立特里亞納克法';

  @override
  String get currencyBIF => '布隆迪法郎';

  @override
  String get currencyCVE => '佛得角埃斯庫多';

  @override
  String get currencySTN => '聖多美多布拉';

  @override
  String get currencySCR => '塞舌爾盧比';

  @override
  String get currencyKMF => '科摩羅法郎';

  @override
  String get currencyLSL => '萊索托洛蒂';

  @override
  String get currencySZL => '斯威士蘭里蘭吉尼';

  @override
  String get currencyMGA => '馬達加斯加阿里亞里';

  @override
  String get currencyMRU => '毛里塔尼亞烏吉亞';

  @override
  String get agentAssistantSettingsTitle => 'AI 助理';

  @override
  String get agentAssistantSettingsSubtitle => '管理助理如何使用本機資料和工具。';

  @override
  String get agentAssistantPermissionsEntry => '權限';

  @override
  String get agentAssistantPermissionsEntryDescription => '設定修改資料的工具何時需要你的授權。';

  @override
  String get agentAssistantMemoryEntry => '本機記憶';

  @override
  String get agentAssistantMemoryEntryDescription => '查看和移除僅儲存在本機的記憶。';

  @override
  String get agentAssistantActivityEntry => '最近活動';

  @override
  String get agentAssistantActivityEntryDescription => '查看本機工具呼叫及其結果。';

  @override
  String get agentExecutionDepthEntry => '執行深度';

  @override
  String get agentExecutionDepthEntryDescription => '更高的上限可處理更多步驟，但回應可能較慢。';

  @override
  String agentExecutionDepthSelected(int turns) {
    return '最多 $turns 個模型回合';
  }

  @override
  String get agentExecutionDepthChooseTitle => '執行深度';

  @override
  String get agentExecutionDepthQuick => '快速';

  @override
  String get agentExecutionDepthStandard => '標準';

  @override
  String get agentExecutionDepthDeep => '深入';

  @override
  String get agentExecutionDepthCustom => '自訂';

  @override
  String get agentMemoryTitle => '本機記憶';

  @override
  String get agentMemoryIntro => '這些記憶僅儲存在本機，並且只會用於目前帳本。';

  @override
  String get agentMemoryEmpty => '目前沒有本機記憶。';

  @override
  String get agentMemoryDeleteTitle => '刪除這條記憶？';

  @override
  String get agentMemoryDeleteDescription => '刪除後，AI 助理將不再使用這條記憶。';

  @override
  String get agentMemoryClear => '清空目前帳本記憶';

  @override
  String get agentMemoryClearTitle => '清空目前帳本的全部記憶？';

  @override
  String get agentMemoryClearDescription => '這會移除目前帳本的所有本機記憶，且無法復原。';

  @override
  String get agentActivityTitle => '最近活動';

  @override
  String get agentActivityIntro => '活動紀錄僅儲存在本機，不會參與同步。';

  @override
  String get agentActivityEmpty => '目前沒有助理活動。';

  @override
  String get agentActivityCompleted => '已完成';

  @override
  String get agentActivityFailed => '失敗';

  @override
  String get agentActivityRunning => '進行中';

  @override
  String get agentActivityCancelled => '已取消';

  @override
  String get agentActivityTools => '工具';

  @override
  String get agentActivityToolCompleted => '已完成';

  @override
  String get agentActivityToolDenied => '已拒絕';

  @override
  String get agentActivityToolFailed => '失敗';

  @override
  String get agentRunCancelled => '本次操作已停止。';

  @override
  String get agentRunStop => '停止';

  @override
  String get agentQueryValidationFailed => '查詢參數未能修正，目前無法給出可靠結果。請重試。';

  @override
  String get annualReportInsightsTitle => '年度洞察';

  @override
  String get annualReportInsightsSubtitle => '從資料中發現你的消費習慣';

  @override
  String get annualReportAveragePerRecord => '平均每筆消費';

  @override
  String get annualReportAveragePerRecordDesc => '你每次記帳的平均金額';

  @override
  String get annualReportDailyAverage => '日均支出';

  @override
  String get annualReportDailyAverageDesc => '平均每天花費金額';

  @override
  String get annualReportMonthlyAverage => '月均支出';

  @override
  String get annualReportMonthlyAverageDesc => '平均每月花費金額';

  @override
  String get annualReportBusiestMonth => '最活躍月份';

  @override
  String get annualReportBusiestMonthDesc => '記帳活動最頻繁的月份';

  @override
  String get annualReportCategoryCount => '消費分類數';

  @override
  String get annualReportCategoryCountDesc => '你使用過的消費分類數量';

  @override
  String annualReportCategoryCountValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個',
    );
    return '$_temp0';
  }

  @override
  String get annualReportSavingsRate => '儲蓄率';

  @override
  String get annualReportSavingsRatePositive => '今年你存下了收入的這個比例';

  @override
  String get annualReportSavingsRateNegative => '今年支出超過了收入';

  @override
  String get annualReportComparisonTitle => '收支對比';

  @override
  String get annualReportComparisonSubtitle => '每月收入與支出的對比';

  @override
  String get annualReportHighestIncome => '收入最高';

  @override
  String get annualReportHighestExpense => '支出最高';

  @override
  String get annualReportConsistency => '記帳堅持';

  @override
  String annualReportDaysValue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days天',
    );
    return '$_temp0';
  }

  @override
  String get annualReportSavingsPositive => '恭喜你存下了';

  @override
  String get annualReportSavingsNegative => '今年花超了';

  @override
  String get annualReportMonthlyExpenseTrend => '月度支出趨勢';

  @override
  String get annualReportAchieved => '已達成';

  @override
  String get annualReportNotAchieved => '未達成';

  @override
  String get annualReportDownloadHint => '掃碼下載蜜蜂記帳，開啟你的記帳之旅';

  @override
  String get attachmentKeepOriginal => '附件保留原圖';

  @override
  String get attachmentKeepOriginalDesc => '保留原圖，增加儲存和同步流量';

  @override
  String get transactionCopyAction => '複製為新交易';

  @override
  String get transactionCopyUnavailable => '無法複製這筆交易，請檢查帳本和存取權限。';

  @override
  String get aiChatGenericFailure => '抱歉，處理失敗，請重試。';

  @override
  String get aiChatRecordSuccessOne => '✅ 記帳成功';

  @override
  String aiChatRecordSuccessMany(int count) {
    return '✅ 已記帳 $count 筆';
  }

  @override
  String get agentEmptyFinalReply => '已完成。';

  @override
  String creditCardReminderDueSoonTitle(String accountName) {
    return '$accountName繳款日即將到來';
  }

  @override
  String creditCardReminderDueBody(int paymentDueDay) {
    return '繳款日為每月$paymentDueDay日，請及時還款';
  }

  @override
  String get reminderBackupChannelName => '記帳提醒備用';

  @override
  String get reminderBackupChannelDescription => '記帳提醒備用頻道';

  @override
  String get autoBillingChannelName => '螢幕截圖辨識';

  @override
  String get autoBillingChannelDescription => '螢幕截圖自動辨識通知';

  @override
  String get appLinkOpenVoiceBilling => '開啟語音記帳';

  @override
  String get appLinkOpenImageBilling => '開啟圖片記帳';

  @override
  String get appLinkOpenCameraBilling => '開啟拍照記帳';

  @override
  String get appLinkOpenAiAssistant => '開啟 AI 小助理';

  @override
  String get appLinkOpenManualBilling => '開啟手動記帳';

  @override
  String get appLinkNoTargetPage => '未提供目標頁面';

  @override
  String appLinkOpenPage(String page) {
    return '開啟頁面：$page';
  }

  @override
  String appLinkUnknownAction(String action) {
    return '未知的操作：$action';
  }

  @override
  String get appLinkNoLedger => '請先選擇帳本';

  @override
  String get appLinkMissingAmount => '未記帳：請填寫有效金額';

  @override
  String get appLinkMissingCategory => '未記帳：請指定分類';

  @override
  String appLinkCategoryNotFound(String name) {
    return '未記帳：分類「$name」不存在';
  }

  @override
  String get appLinkTypeIncome => '收入';

  @override
  String get appLinkTypeExpense => '支出';

  @override
  String get appLinkTypeTransfer => '轉帳';

  @override
  String appLinkRecorded(String type, String amount) {
    return '已記錄 $type $amount 元';
  }

  @override
  String get appLinkRecordSuccess => '記帳成功';

  @override
  String appLinkParamError(String message) {
    return '參數錯誤：$message';
  }

  @override
  String appLinkRecordFailed(String error) {
    return '記帳失敗：$error';
  }

  @override
  String get appLinkTextDone => '文字處理完成';

  @override
  String appLinkTextFailed(String error) {
    return '文字記帳失敗：$error';
  }

  @override
  String get appLinkNoText => '未提供文字內容';

  @override
  String orphanBudgetTitle(String id) {
    return '預算 #$id';
  }

  @override
  String orphanBudgetNoLedger(String type, String amount, String id) {
    return '$type · ¥$amount · 帳本已刪除（id=$id）';
  }

  @override
  String orphanAttachmentRowTitle(String id) {
    return '附件行 #$id';
  }

  @override
  String orphanAttachmentNoTx(String fileName, String id) {
    return '$fileName · 交易已刪除（txId=$id）';
  }

  @override
  String orphanTagLinkTitle(String id) {
    return '標籤關聯 #$id';
  }

  @override
  String orphanTagLinkNoTx(String txId, String tagId) {
    return '交易已刪除（txId=$txId, tagId=$tagId）';
  }

  @override
  String orphanTagLinkNoTag(String txId, String tagId) {
    return '標籤已刪除（txId=$txId, tagId=$tagId）';
  }

  @override
  String orphanTxTitle(String id) {
    return '交易 #$id';
  }

  @override
  String orphanTxNoMissing(String type, String amount, String missing) {
    return '$type · ¥$amount · $missing 已刪除';
  }

  @override
  String orphanTxNoCategory(String type, String amount, String id) {
    return '$type · ¥$amount · 分類已刪除（categoryId=$id）';
  }

  @override
  String orphanSubcategoryTitle(String name, String id) {
    return '子分類「$name」#$id';
  }

  @override
  String orphanSubcategoryNoParent(String kind, String id) {
    return '$kind · 父分類已刪除（parentId=$id）';
  }

  @override
  String orphanBudgetNoCategory(String type, String amount, String id) {
    return '$type · ¥$amount · 分類已刪除（categoryId=$id）';
  }

  @override
  String orphanSharedSubcategoryTitle(String name) {
    return '共享子分類「$name」';
  }

  @override
  String orphanSharedSubcategoryNoParent(String id) {
    return '父分類已刪除（parentSyncId=$id）';
  }

  @override
  String get orphanSharedTagOverrideTitle => '共享標籤覆寫';

  @override
  String orphanSharedTagNoTx(String txId, String tagId) {
    return '交易已刪除（txSyncId=$txId, tagSyncId=$tagId）';
  }

  @override
  String get orphanFileNoRef => '附件檔案無資料庫引用';

  @override
  String get orphanCustomIconNoRef => '分類自訂圖示無資料庫引用';

  @override
  String get orphanSharedIconNoRef => '共享分類圖示快取無資料庫引用';

  @override
  String orphanSyncChangeTitle(String id) {
    return '同步變更 #$id';
  }

  @override
  String orphanSyncChangeNoEntity(String entityType, String action, String id) {
    return '$entityType · $action · 實體已刪除（syncId=$id）';
  }

  @override
  String get customIconFileMissing => '圖片檔案不存在';

  @override
  String get customIconFileTooLarge => '圖片檔案過大，最大支援 5MB';

  @override
  String get customIconUnsupportedFormat => '不支援的圖片格式';

  @override
  String get customIconCompressFailed => '圖片壓縮失敗';

  @override
  String customIconSaveFailed(String error) {
    return '儲存圖示失敗：$error';
  }

  @override
  String get sharePosterAppText => 'BeeCount - 蜜蜂記帳';

  @override
  String get sharePosterDefaultLedgerName => '預設帳本';

  @override
  String get aiProviderNotConfiguredText => '未設定文字對話服務商';

  @override
  String aiProviderMissingTextModelFor(String name) {
    return '服務商 $name 未設定文字模型';
  }

  @override
  String get aiProviderNotConfiguredTextUsable => '未設定可用的文字對話服務商';

  @override
  String get aiProviderNotConfiguredVision => '未設定圖像理解服務商';

  @override
  String get aiProviderNotConfiguredSpeech => '未設定語音轉文字服務商';

  @override
  String get aiProviderNoVisionModel => '未設定視覺模型';

  @override
  String get aiProviderNoSpeechModel => '未設定語音模型';

  @override
  String get aiProviderEmptyResponse => 'API 回傳空回應';

  @override
  String get xlsxEmptyFile => 'Excel 檔案為空或無法讀取';

  @override
  String get xlsxEmptySheet => '工作表為空';

  @override
  String xlsxParseFailed(String error) {
    return '解析 Excel 檔案失敗：$error';
  }

  @override
  String rateFetchAllSourcesFailed(String errors) {
    return '全部來源失敗：$errors';
  }

  @override
  String rateFetchSourcePayloadInvalid(String source) {
    return '匯率來源 $source 回傳格式異常';
  }

  @override
  String donationPurchaseFailedWith(String error) {
    return '購買失敗：$error';
  }

  @override
  String get donationPurchaseRequestFailed => '購買請求失敗';

  @override
  String get donationUnknownError => '未知錯誤';

  @override
  String get donationVerificationFailed => '購買驗證失敗';

  @override
  String donationRestoreFailed(String error) {
    return '恢復購買失敗：$error';
  }

  @override
  String get updateDownloadDone => '完成';

  @override
  String get attachmentArchiveMissing => '附件歸檔檔案不存在';

  @override
  String get attachmentArchiveInvalidFormat => '附件歸檔格式錯誤：缺少 metadata.json';

  @override
  String get categoryPackageCompressFailed => '壓縮失敗';

  @override
  String get categoryPackageFileMissing => '檔案不存在';

  @override
  String get categoryPackageMissingYaml => '無效的分類包：缺少 categories.yaml';

  @override
  String get categoryPackageInvalidFormat => '無效的設定檔格式';

  @override
  String get configExportInvalidYaml => '無效的 YAML 格式';

  @override
  String get configExportTransferCategoryMissing => '轉帳分類不存在';

  @override
  String configExportFileMissing(String path) {
    return '檔案不存在：$path';
  }

  @override
  String ledgerTargetIdExists(String id) {
    return '目標帳本 ID 已存在：$id';
  }

  @override
  String get ledgerMissing => '帳本不存在';

  @override
  String get sharedLedgerBalanceRestricted => '共享帳本成員無法修改帳戶餘額';

  @override
  String get accountMissing => '帳戶不存在';

  @override
  String get syncCloudUnavailable => '雲端服務無法使用，請檢查設定或登入狀態';

  @override
  String syncHealthLedgerMissing(String id) {
    return '本機找不到 ledger=$id';
  }

  @override
  String get logExportTitle => '=== BeeCount 日誌匯出 ===';

  @override
  String logExportTime(String time) {
    return '匯出時間：$time';
  }

  @override
  String logExportCount(int count) {
    return '日誌數量：$count';
  }

  @override
  String get creditCardOverpayment => '溢繳款';

  @override
  String get creditCardDebtHint => '填寫目前總欠款，輸入正數；沒有欠款填 0。';

  @override
  String get creditCardOverpaymentHint => '填寫多還後留在信用卡裡的金額，輸入正數。';

  @override
  String get creditCardAmountInvalid => '請輸入有效金額；信用卡欠款或溢繳款請填寫非負數。';

  @override
  String get creditCardReminderDueRequired => '開啟提醒前，請填寫繳款日。';

  @override
  String get creditCardEstimateHint => '按已記流水估算，實際可用金額以銀行為準。';

  @override
  String get accountAllFlows => '全部流水';

  @override
  String get accountOutflows => '支出與轉出';

  @override
  String get accountInflows => '收入與轉入';

  @override
  String get positiveAssetBalance => '正餘額資產';

  @override
  String get negativeAssetBalanceHint => '帳戶負餘額已從總資產扣減。';

  @override
  String get importAccountCurrencyPreview => '確認帳戶幣種';

  @override
  String get importAccountCurrencyPreviewHint => '根據帳單幣種建立或複用帳戶；同名多幣種及已有帳戶衝突會按幣種拆分，不修改舊帳戶。缺失幣種繼承已有帳戶，否則使用可確定的帳戶幣種或帳本幣種。';

  @override
  String get importCurrencyInvalid => '幣種無效，請修正對應行：';

  @override
  String get transactionReceiptAction => '產生小票';

  @override
  String get transactionReceiptTitle => '記帳小票';

  @override
  String get transactionReceiptFields => '選擇小票中展示的資訊';

  @override
  String get transactionReceiptLedger => '帳本';

  @override
  String get transactionReceiptTags => '標籤';

  @override
  String get transactionReceiptFooter => '認真記錄，好好生活';

  @override
  String get transactionReceiptUnavailable => '無法產生小票，請檢查這筆交易是否仍然存在。';

  @override
  String get transactionReceiptShareFailed => '分享失敗，請重試。';

  @override
  String get v4RecordingMoreCategories => '更多分類';

  @override
  String get v4RecordingCategoryColumns => '快捷分類每行數量';

  @override
  String get v4RecordingCategoryColumnsFour => '4 個（預設）';

  @override
  String get v4RecordingCategoryColumnsFive => '5 個';

  @override
  String get v4RecordingCategoryColumnsScope => '在此裝置的收支記帳頁生效';

  @override
  String get v4RecordingCategorySort => '分類排序';

  @override
  String get v4RecordingCategorySortCustom => '自訂';

  @override
  String get v4RecordingCategorySortCount => '按筆數';

  @override
  String get v4RecordingCategorySortRecent => '最近使用';

  @override
  String get v4RecordingCategorySortHint => '最近使用按目前帳本的帳單日期排序';

  @override
  String get v4RecordingCalculationHint => '支援 + − × ÷ 四則運算';

  @override
  String v4RecordingActualAmount(String amount) {
    return '實際入帳：$amount';
  }

  @override
  String get v4RecordingSaveNext => '再記一筆';

  @override
  String get v4RecordingClearAmount => '清空金額';

  @override
  String get v4RecordingSelectCategory => '請選擇分類';

  @override
  String get v4RecordingSaveFailed => '儲存失敗，請重試';

  @override
  String get v4RecordingCategoriesFailed => '分類載入失敗';

  @override
  String get v4RecordingRetry => '重試';

  @override
  String get v4RecordingDiscardTitle => '放棄本次記帳？';

  @override
  String get v4RecordingDiscardMessage => '尚未儲存的金額、備註和選擇將被清除。';

  @override
  String get v4RateInvalid => '請輸入大於 0 的有效匯率';

  @override
  String v4RecordingConvertedLabel(String currency) {
    return '折合 $currency';
  }

  @override
  String get v4CategoryToolsTitle => '分類工具';

  @override
  String get v4CategoryToolsHint => '排序、匯入、分享與預設分類';

  @override
  String get v4AttachmentPending => '待儲存';

  @override
  String get v4ClearSelection => '清空選擇';

  @override
  String get v4HomeAllTransactions => '全部明細';

  @override
  String get v4HomeBatch => '批次';

  @override
  String get v4HomeMonthShare => '月帳單分享';

  @override
  String get v4HomeBrandShow => '顯示蜜蜂記帳品牌';

  @override
  String get v4HomeBrandHide => '隱藏蜜蜂記帳品牌';

  @override
  String get v4HomeMonthExpense => '本月支出';

  @override
  String get v4HomeMonthIncome => '本月收入';

  @override
  String get v4HomeMonthBalance => '本月結餘';

  @override
  String get v4AmountsShow => '顯示金額';

  @override
  String get v4AmountsHide => '隱藏金額';

  @override
  String get v4SearchTitle => '帳單搜尋';

  @override
  String get v4SearchRecent => '最近搜尋';

  @override
  String get v4SearchClearHistory => '清除搜尋紀錄';

  @override
  String get v4SearchInvert => '反選';

  @override
  String get v4SearchScope => '調整範圍';

  @override
  String get v4SearchOriginalAmount => '原幣金額';

  @override
  String get v4SearchLedgerAmount => '折算金額';

  @override
  String get v4SearchInvalidRange => '請填寫有效的非負金額，並確認起止範圍正確';

  @override
  String get v4SearchSetTags => '設定標籤';

  @override
  String get v4SearchTagsSaved => '所選帳單的標籤已更新';

  @override
  String get v4SearchAll => '全部';

  @override
  String get v4SearchHint => '搜尋備註、分類、金額、標籤';

  @override
  String get v4SearchFilterActive => '已套用篩選';

  @override
  String v4SearchSelected(int count) {
    return '已選擇 $count 筆';
  }

  @override
  String get v4DetailMonth => '本月';

  @override
  String get v4DetailYear => '本年';

  @override
  String get v4DetailCumulative => '累計';

  @override
  String get v4DetailCustom => '指定週期';

  @override
  String get v4DetailTrend => '累計金額趨勢';

  @override
  String get v4DetailShare => '佔比';

  @override
  String get v4DetailMissingCategory => '分類已不存在';

  @override
  String get v4DetailRecent => '近期帳單';

  @override
  String get v4DetailCollapse => '收起明細';

  @override
  String v4DetailCategoryChildren(int count) {
    return '一級分類 · $count 個二級分類';
  }

  @override
  String v4DetailAmountLabel(String period, String kind) {
    return '$period$kind';
  }

  @override
  String v4DetailAllTransactions(int count) {
    return '檢視全部 $count 筆';
  }

  @override
  String v4DetailRecord(String name) {
    return '記一筆 · $name';
  }

  @override
  String get v4MineCloudGroup => '雲端服務與同步';

  @override
  String get v4MineFeaturesGroup => '功能管理';

  @override
  String get v4MineHelpGroup => '幫助與資訊';

  @override
  String get v4MineSupportGroup => '支持我們';

  @override
  String get v4ConfigImportWarning => '匯入將覆蓋現有設定，建議先備份目前設定。';

  @override
  String get v4CategoryPresetIcons => '預設圖示';

  @override
  String get v4CategoryCommonIcons => '常用';

  @override
  String get v4CategoryImageHint => '保留圖片原色與透明背景，選擇後裁切為正方形。';

  @override
  String get welcomePreferencesLater => '這些偏好之後都可以修改。';

  @override
  String get welcomeRestoreTitle => '歡迎回來。';

  @override
  String get welcomeRestoreDescription => '恢復熟悉的帳本，接著記錄你的日常。';

  @override
  String get welcomeReadyDescription => '放心記下日常，資料始終由你掌控。';

  @override
  String get welcomeCloudLater => '無需現在設定。進入後可在「我的 · 雲端服務」中開啟。';

  @override
  String get welcomeSelectBackup => '選擇備份檔案';

  @override
  String get welcomeRestoreContinue => '匯入設定並繼續';

  @override
  String get welcomeRestoreLedgersAccounts => '帳本與帳戶';

  @override
  String get welcomeRestoreCategoriesTags => '分類與標籤';

  @override
  String get welcomeRestoreSettings => '應用設定與偏好';

  @override
  String get welcomeAttachmentRestoreTitle => '把回憶也帶回來。';

  @override
  String get welcomeAttachmentRestoreDescription => '先還原附件檔案。匯入帳單 CSV 或進行雲端同步後，附件會連結到對應帳單。';

  @override
  String get welcomeAttachmentBackupDescription => 'TAR.GZ · 票據、截圖等附件';

  @override
  String get welcomeImportAttachmentsContinue => '匯入附件並完成';

  @override
  String get v4QuickAddSlideHint => '長按後滑向目標，放開進入';

  @override
  String get v4AccountDetailTitle => '帳戶詳情';

  @override
  String get v4AmountInvalid => '請輸入有效金額';

  @override
  String get v4TagCategories => '關聯分類';

  @override
  String get v4TagRecord => '使用此標籤記一筆';

  @override
  String get v4TagDistribution => '分類分佈';

  @override
  String get v4TagOriginalLedgerTotals => '按原帳本金額彙總';

  @override
  String get v4TagToolsTitle => '標籤工具';

  @override
  String get v4TagToolsHint => '新增、匯入、預設產生與清理';

  @override
  String get v4TrendClosing => '期末金額';

  @override
  String get v4TrendOpening => '期初金額';

  @override
  String get v4TrendChange => '期間變化';

  @override
  String get v4TrendChangeRate => '變化比例';

  @override
  String get v4DataBills => '帳單資料';

  @override
  String get v4DataCategories => '分類與標籤';

  @override
  String get v4DataConfiguration => '應用設定與空間';

  @override
  String get v4DataAttachments => '帳單附件';

  @override
  String get v4CustomIcons => '自訂圖示';

  @override
  String get v4AnalyticsTrend => '收支趨勢';

  @override
  String get v4AnalyticsShowRanking => '顯示分類排行';

  @override
  String get v4AnalyticsShowPie => '顯示分類環圖';

  @override
  String get v4AnalyticsView => '統計視角';

  @override
  String get v4AnalyticsRecalculate => '補折算';

  @override
  String get aiProviderShowKey => '顯示密鑰';

  @override
  String get aiProviderHideKey => '隱藏密鑰';

  @override
  String get aiPromptShare => '分享提示詞';

  @override
  String get aiPromptPaste => '貼上提示詞';

  @override
  String get v4AIChatSend => '傳送訊息';

  @override
  String get v4RecurringLastGeneratedLabel => '最近產生';

  @override
  String get v4TransactionDetailTitle => '帳單詳情';

  @override
  String get v4TransactionDetailSnapshot => '歷史折算';

  @override
  String get v4TransactionDetailSnapshotRate => '記帳時匯率';

  @override
  String v4DetailConvertedScope(String currency) {
    return '已按目前帳本幣種 $currency 彙總';
  }

  @override
  String v4DetailMissingConversion(int count, String currencies) {
    return '$count 筆未折算 · $currencies，暫不顯示彙總金額';
  }

  @override
  String v4DetailRateDate(String date) {
    return '匯率日期 $date';
  }

  @override
  String v4DetailRatesStale(String date) {
    return '匯率已超過 7 天 · $date';
  }

  @override
  String get v4ShareCardTitle => '分享卡片';

  @override
  String get v4ShareCardProfile => '我的檔案';

  @override
  String get v4InsightsCategoryShare => '分類佔比';

  @override
  String get v4InsightsShareHint => '點選分類，檢視它在總額中的佔比';

  @override
  String get v4InsightsTapBar => '點柱形，檢視對應收支';

  @override
  String get v4InsightsAverageTitle => '平均值怎麼算';

  @override
  String get v4InsightsAverageDays => '按本週期截至今天已發生的天數計算，沒有記帳的日期也計入；不包含未來日期。';

  @override
  String get v4InsightsAverageMonths => '按本年度截至今天已發生的月份計算，沒有記帳的月份也計入；不包含未來月份。';

  @override
  String get v4InsightsAverageYears => '按帳本記錄跨越的年份計算，沒有記帳的年份也計入；不包含未來年份。';

  @override
  String get v4InsightsDaysUnit => '天';

  @override
  String get v4InsightsMonthsUnit => '個月';

  @override
  String get v4InsightsYearsUnit => '年';

  @override
  String get v4InsightsBalanceComposition => '收支構成';

  @override
  String get v4InsightsBalanceEquation => '結餘 = 收入 − 支出';

  @override
  String get v4InsightsPreviousPeriod => '上一期';

  @override
  String get v4InsightsNextPeriod => '下一期';

  @override
  String get v4InsightsOtherCategories => '其他分類';

  @override
  String get v4InsightsSortedByAmount => '按金額排序';

  @override
  String get v4InsightsNoData => '換個統計週期，或點上方 Tab 切換收支視角。';

  @override
  String v4InsightsTrendTitle(String type) {
    return '$type趨勢';
  }

  @override
  String v4InsightsAmountUnit(String currency) {
    return '單位：$currency';
  }

  @override
  String get v4InsightsCollapseCategories => '收起分類';

  @override
  String v4InsightsAllCategories(int count) {
    return '全部 $count 個分類';
  }

  @override
  String get v4AssetsAllAccounts => '全部帳戶';

  @override
  String get v4AssetsByCurrency => '按幣種檢視';

  @override
  String get v4AssetsUnifiedConversion => '統一折算';

  @override
  String get v4AssetsCurrencyView => '金額顯示方式';

  @override
  String get v4AssetsHiddenIncluded => '隱藏帳戶仍計入淨資產';

  @override
  String v4AssetsIncludesHidden(int count) {
    return '含 $count 個隱藏帳戶';
  }

  @override
  String get v4AssetsOrder => '帳戶排序';

  @override
  String get v4AssetsOrderHint => '在同一帳戶類型內調整順序，不改變餘額。';

  @override
  String get v4AssetsSeparateCurrencyHint => '分別檢視各幣種，不混合相加。';

  @override
  String get v4AssetsOriginal => '原幣';

  @override
  String get v4AssetsDefaultExpense => '預設支出';

  @override
  String get v4AssetsDefaultIncome => '預設收入';

  @override
  String get v4AssetsTrend => '趨勢';

  @override
  String get v4AssetsComposition => '構成';

  @override
  String get v4TransactionRowFieldsTitle => '完整帳單欄位';

  @override
  String v4TransactionRowMoreFields(int count) {
    return '更多$count項';
  }

  @override
  String get v4TransactionRowReadOnly => '唯讀';

  @override
  String get v4TransactionRowAccess => '存取狀態';

  @override
  String get v4SharePosterProfileEyebrow => '這是我的記帳日常';

  @override
  String get v4SharePosterDayCaption => '天，把生活認真記下。';

  @override
  String get v4SharePosterProfileJourney => '把記錄，變成一個小習慣。';

  @override
  String get v4SharePosterPromoInvite => '一起，把日子記下來。';

  @override
  String get v4SharePosterOpenSourceBody => '資料由你掌握，程式碼向你開放。\n和社群一起，讓記帳保持簡單。';

  @override
  String get v4SharePosterOpenSourceAction => '了解開源';

  @override
  String get v4SharePosterRecommend => '推薦給朋友';

  @override
  String get v4SharePosterTopIncome => 'TOP 3 收入';

  @override
  String get v4SharePosterAverageRecords => '日均記帳';

  @override
  String get v4ResourceParent => '上級';

  @override
  String get v4AccountNetWorthLabel => '計入淨資產';

  @override
  String get v4AccountIncluded => '已計入';

  @override
  String get v4AccountLinkedBooks => '關聯帳本';

  @override
  String get v4AccountCashflow => '帳戶收支';

  @override
  String get v4AccountNetIncome => '收支差額';

  @override
  String get v4AccountStatsExcludeTransfers => '轉帳不計入收支';

  @override
  String get v4AccountBalanceRangeNote => '目前餘額不隨時間範圍改變。';

  @override
  String get v4AccountNoTrend => '目前範圍暫無歷史記錄';

  @override
  String get v4AccountNoPeer => '請先新增另一個同幣種帳戶，再進行轉帳。';

  @override
  String get v4AccountActions => '帳戶操作';

  @override
  String get v4DetailAllTime => '全部時間';

  @override
  String v4AccountLedgerCount(int count) {
    return '$count 個帳本';
  }

  @override
  String get appearanceCardMaterial => '面板卡片材質';

  @override
  String get appearanceCardMaterialDescription => '調整面板上卡片的透明度和磨砂。列表行共用外層卡片，底部導覽保持清晰。';

  @override
  String get appearanceCardTransparency => '卡片透明度';

  @override
  String get appearanceCardOpaque => '不透明';

  @override
  String get appearanceCardTransparent => '更透明';

  @override
  String get appearanceCardBlur => '磨砂強度';

  @override
  String get appearanceCardBlurOff => '關閉';

  @override
  String get appearanceCardBlurStrong => '更強';

  @override
  String get appearanceCardMaterialReset => '恢復預設材質';

  @override
  String get appearanceCardMaterialPreview => '即時預覽';

  @override
  String get appearanceCardMaterialPreviewBody => '卡片文字與圖示保持清晰';

  @override
  String appearanceCardMaterialSummary(int transparency, int blur) {
    return '透明度 $transparency% · 磨砂 $blur';
  }

  @override
  String get aboutBrandStatement => '記下生活，也把資料留給自己。';

  @override
  String get aboutHelpSupport => '幫助與支援';

  @override
  String get aboutProductDetails => '了解這款產品';

  @override
  String get v4HomeBudgetAvailable => '預算可用';

  @override
  String get v4HomeUseCompactSummary => '切換為精簡彙總';

  @override
  String get v4HomeUseStandardSummary => '切換為完整彙總';

  @override
  String get v4HomeSummaryStyle => '彙總樣式';

  @override
  String get v4HomeSummaryFull => '完整';

  @override
  String get v4HomeSummaryCompact => '精簡';

  @override
  String get v4HomeSummarySliding => '滑動';

  @override
  String v4HomeSummaryStyleOption(String style) {
    return '$style彙總';
  }

  @override
  String get v4HomeSummaryFullDescription => '突出支出，顯示收入、結餘和預算';

  @override
  String get v4HomeSummaryCompactDescription => '預算環與支出、收入、結餘同頁顯示';

  @override
  String get v4HomeSummarySlidingDescription => '固定預算環，橫滑檢視收支與結餘';

  @override
  String get v4HomeBudgetExceeded => '超支';

  @override
  String get recordingProgressSaving => '正在記帳';

  @override
  String get recordingProgressRecognizing => '正在辨識帳單';

  @override
  String get recordingProgressRecognizingDetail => '整理金額、分類與備註';

  @override
  String get recordingProgressSavingDetail => '正在儲存本次辨識的記錄';

  @override
  String get recordingProgressSlow => '這次處理時間稍長，仍在繼續處理。';

  @override
  String get v4RecurringNotGeneratedYet => '尚未產生';

  @override
  String v4RecurringNextToday(String date) {
    return '下次 $date · 今天';
  }

  @override
  String v4RecurringNextTomorrow(String date) {
    return '下次 $date · 明天';
  }

  @override
  String v4RecurringNextInDays(String date, int days) {
    return '下次 $date · $days天後';
  }

  @override
  String get v4RecurringStatusPaused => '已暫停';

  @override
  String get v4RecurringStatusCompleted => '已完結';

  @override
  String get v4RecurringStatusBlocked => '等待帳戶恢復';

  @override
  String v4RecurringAccountHiddenWarning(String account) {
    return '關聯帳戶「$account」已隱藏，暫停自動記帳';
  }

  @override
  String v4RecurringToAccountHiddenWarning(String account) {
    return '轉入帳戶「$account」已隱藏，暫停自動記帳';
  }

  @override
  String get v4RecurringAccountMissingWarning => '關聯帳戶不存在，請重新選擇帳戶';

  @override
  String v4RecurringMonthlyOnDay(String freq, int day) {
    return '$freq $day 日';
  }

  @override
  String v4RecurringWithAnchor(String freq, String anchor) {
    return '$freq · $anchor';
  }

  @override
  String get v4RecurringPreviewTitle => '接下來的記帳日期';

  @override
  String v4RecurringPreviewCount(int count) {
    return '接下來 $count 次';
  }

  @override
  String get v4RecurringPreviewEmptyEnded => '已超過結束日期，後續不再產生新的記帳排程。';

  @override
  String get v4RecurringPreviewPausedHint => '目前規則處於已暫停狀態，開啟後將按週期恢復自動記帳。';

  @override
  String get v4RecurringPreviewDueToday => '今天 · 儲存後立即產生';

  @override
  String get v4RecurringPreviewPendingCatchUp => '待補記 · 儲存後立即產生';

  @override
  String get v4RecurringPreviewTomorrow => '明天';

  @override
  String v4RecurringPreviewInDays(int days) {
    return '$days天後';
  }

  @override
  String v4RecurringPreviewMonthEndTag(String when) {
    return '$when · 月末對齊';
  }

  @override
  String v4RecurringPreviewPreservedNote(String date) {
    return '已保留上次進度（$date），修改金額或備註不會重複產生當期帳單。';
  }

  @override
  String v4RecurringPreviewMonthEndNote(int day) {
    return '月末對齊：遇到天數不足的月份，自動在該月最後一天記帳，次月恢復 $day 日。';
  }

  @override
  String get v4RecurringAccountHiddenBadge => '（已隱藏）';

  @override
  String get v4RecurringAmountExpense => '每次支出';

  @override
  String get v4RecurringAmountIncome => '每次收入';

  @override
  String get v4RecurringAmountTransfer => '每次轉帳';

  @override
  String get v4RecurringAutomatic => '自動記帳';

  @override
  String v4RecurringNextCaption(String when) {
    return '下次記帳 · $when';
  }

  @override
  String get v4RecurringUsageSummary => '開啟或回到 App 時，自動補記到期帳單。點擊卡片可編輯規則。';

  @override
  String get fullDataExportTitle => '匯出全部資料';

  @override
  String get fullDataExportSubtitle => '所有帳本、圖片附件和設定 · ZIP';

  @override
  String get fullDataExportDescription => '將此裝置上的所有帳本打包成一個 ZIP。解壓後可按帳本名稱瀏覽帳單 CSV 和圖片附件。';

  @override
  String get fullDataExportLedgers => '所有帳本與帳單';

  @override
  String get fullDataExportAttachments => '圖片附件';

  @override
  String get fullDataExportConfiguration => '帳戶、分類、標籤與其他設定';

  @override
  String get fullDataExportPrivacy => 'ZIP 包含個人記帳資料，請妥善保管。';

  @override
  String get fullDataExportGenerate => '產生 ZIP';

  @override
  String get fullDataExportGenerating => '正在產生 ZIP…';

  @override
  String fullDataExportReady(int ledgers, int attachments) {
    return 'ZIP 已產生 · $ledgers 個帳本 · $attachments 個圖片檔案';
  }

  @override
  String fullDataExportMissing(int count) {
    return '$count 項檔案未能加入。缺失項見 missing_files.csv。';
  }

  @override
  String get fullDataExportShare => '儲存或分享 ZIP';

  @override
  String get fullDataExportAgain => '重新產生';

  @override
  String get fullDataExportError => '產生 ZIP 失敗。請檢查可用儲存空間後重試。';

  @override
  String get fullDataExportShareError => '無法開啟系統分享，請重試。';

  @override
  String get transactionMoveAction => '移至帳本';

  @override
  String get transactionMoveChooseLedger => '選擇目標帳本';

  @override
  String get transactionMoveNoTarget => '需要另一本本位幣相同的個人帳本。';

  @override
  String get transactionMoveConfirmTitle => '確認移動';

  @override
  String transactionMoveConfirmMessage(int count, String source, String target) {
    return '將 $count 筆帳單從「$source」移至「$target」。';
  }

  @override
  String get transactionMoveCommit => '移動';

  @override
  String get transactionMoveWorking => '正在移動帳單';

  @override
  String transactionMoveDone(int count) {
    return '已移動 $count 筆帳單';
  }

  @override
  String get transactionMoveChanged => '帳本或所選帳單已變更，請重新整理後再選擇。';

  @override
  String get transactionMoveUnsynced => '請先同步兩本帳本及附件，再移動帳單。';

  @override
  String get transactionMovePending => '等待雲端確認。重新連線後會繼續恢復。';

  @override
  String get transactionMoveFailed => '無法移動帳單，請確認連線後再試一次。';

  @override
  String get cloudRecurringOwner => '由 Cloud 按期入帳';

  @override
  String get cloudRecurringPausedService => 'Cloud 自動記帳已停用，請檢查伺服器設定。';

  @override
  String get cloudRecurringPending => '本機週期帳單';

  @override
  String get cloudRecurringWaiting => '等待同步';

  @override
  String get cloudRecurringReview => '核對';

  @override
  String get cloudRecurringSimilar => 'Cloud 有相似帳單，請選擇關聯或分別保留。';

  @override
  String get cloudRecurringInvalid => '請核對關聯的分類、帳戶和記帳日期。';

  @override
  String get cloudRecurringAdopt => '交給 Cloud';

  @override
  String get cloudRecurringCreateSeparate => '建立獨立的雲端規則';

  @override
  String get cloudRecurringLink => '選擇同一筆既有規則，或建立獨立的雲端規則。';

  @override
  String get cloudRecurringConflict => '規則已在其他裝置更新或正在入帳，請核對最新版本。';

  @override
  String get cloudRecurringUpgrade => '目前 Cloud 無法讀取此帳本的週期規則。請確認帳本已同步，並將伺服器升級至支援週期規則的版本。';

  @override
  String get cloudRecurringCached => '離線 · 顯示上次同步的規則，Cloud 仍依已確認規則執行。';

  @override
  String get cloudRecurringDraft => '本機草稿，待提交';

  @override
  String get cloudRecurringSaveDraft => '儲存草稿';

  @override
  String get cloudRecurringName => '規則名稱';

  @override
  String get cloudRecurringZone => '規則時區';

  @override
  String get cloudRecurringConfirm => '確認這些記帳日期後儲存至 Cloud。';

  @override
  String get cloudRecurringDistinct => '確認這是另一筆獨立的週期帳單';

  @override
  String get cloudRecurringConflictDraft => '採用最新規則後重新編輯';

  @override
  String get cloudRecurringManualReview => '這筆本機流水有修改或附件，請先在明細中核對兩筆記錄，再處理重複項目。';

  @override
  String get cloudRecurringDeletedHistory => '部分期次的雲端流水已刪除。確認後將移除這些流水的本機副本。';

  @override
  String get cloudRecurringKeepCloud => '以下期次已有流水。確認後保留已入帳的一筆，移除本機尚未上傳的重複副本。';

  @override
  String get cloudRecurringDraftChanges => '草稿中修改的欄位';

  @override
  String get cloudRecurringWeekDay => '每週星期幾';

  @override
  String get cloudRecurringYearMonth => '每年第幾月';

  @override
  String get cloudRecurringSyncFirst => '請先完成帳本同步再交接。';

  @override
  String get aiChatNavigation => '對話操作';

  @override
  String get aiChatNew => '新對話';

  @override
  String get aiChatHistory => '歷史對話';

  @override
  String get aiChatNoHistory => '這個帳本還沒有歷史對話。';

  @override
  String get aiChatPermissionsDepth => '權限與執行深度';

  @override
  String get aiChatClearCurrent => '清空這段對話';

  @override
  String get aiChatAnswerActions => '回答操作';

  @override
  String get aiChatCopyAnswer => '複製回答';

  @override
  String get aiChatAskAgain => '再問一次';

  @override
  String get aiChatRepeatQuery => '按相同條件重新查詢';

  @override
  String aiChatCheckedCount(int count) {
    return '已查帳 $count 項';
  }

  @override
  String get aiChatQueryProcess => '執行過程';

  @override
  String get aiChatWriteAccess => '記帳授權';

  @override
  String get aiChatWriteQuestion => '將這筆寫入帳本？';

  @override
  String get aiChatConfirmWrite => '確認記帳';

  @override
  String get aiChatWriteCancelled => '已取消，這筆沒有記入帳本。';

  @override
  String get aiChatInterrupted => '回答中斷';

  @override
  String get aiChatStopped => '已停止回答';

  @override
  String get aiChatHiddenMessage => '隱私模式已隱藏訊息內容';

  @override
  String get aiChatReceiptView => '查看這筆帳單';

  @override
  String get aiChatReplyDetails => '展開完整回答';

  @override
  String get agentAnswerIncomeExpense => '收支結餘';

  @override
  String agentAnswerMonthBalance(String month) {
    return '$month結餘';
  }

  @override
  String get agentAnswerAccountBreakdown => '分帳戶支出';

  @override
  String get agentAnswerLowerExpense => '比上期少支出';

  @override
  String get agentAnswerHigherExpense => '比上期多支出';

  @override
  String get agentAnswerEqualExpense => '與上期支出持平';

  @override
  String get agentAnswerUnassignedAccount => '未指定帳戶';

  @override
  String agentAnswerTransferNote(int count) {
    return '收支已排除 $count 筆內部轉帳。';
  }

  @override
  String get agentAnswerFrozenBill => '回答時的帳單';

  @override
  String get agentAnswerCurrentBill => '查看當前帳單';

  @override
  String get agentAnswerBillChanged => '這筆帳單在回答後有修改。';

  @override
  String get agentAnswerBillGone => '原帳單已不在此帳本，這裡保留回答時的記錄。';

  @override
  String get agentAnswerCurrentAmount => '當前金額';

  @override
  String get agentAnswerCurrentAccount => '當前帳戶';

  @override
  String get agentAnswerLegacyEvidence => '這條舊回覆僅保存了查詢條件，可按這些條件查看當前帳單。';

  @override
  String get agentAnswerLookupCurrent => '查詢當前帳單';

  @override
  String get agentAnswerCurrentResults => '按原條件查到的當前帳單';

  @override
  String get agentAnswerSnapshotUnavailable => '無法讀取回答時保存的明細。';

  @override
  String get aiChatStartTitle => '想從哪筆帳聊起？';

  @override
  String get aiChatStartExpense => '本期累計支出';

  @override
  String aiChatStartExpenseCount(int count) {
    return '$count 筆支出';
  }

  @override
  String get aiChatStartTrend => '支出走勢';

  @override
  String get aiChatStartReview => '回顧這段收支';

  @override
  String aiChatStartReviewPrompt(String start, String end) {
    return '請回顧這個帳本從 $start 到 $end 的收支（含首尾兩天）。';
  }

  @override
  String get aiChatStartTopics => '也可以這樣問';

  @override
  String get aiChatStartFood => '餐飲主要花在哪些帳戶？';

  @override
  String aiChatStartFoodPrompt(String start, String end) {
    return '從 $start 到 $end（含首尾兩天），餐飲主要花在哪些帳戶？分別花了多少？';
  }

  @override
  String get aiChatStartCompare => '比上期同期多花了多少？';

  @override
  String aiChatStartComparePrompt(String start, String end) {
    return '請比較這個帳本從 $start 到 $end（含首尾兩天）和上個帳期同期的支出。';
  }

  @override
  String get aiChatStartShopping => '這段時間購物花了多少？';

  @override
  String aiChatStartShoppingPrompt(String start, String end) {
    return '從 $start 到 $end（含首尾兩天），購物一共花了多少？';
  }

  @override
  String get aiChatStartRecord => '記一筆午餐';

  @override
  String get aiChatStartRecordDraft => '記一筆午餐，金額是';

  @override
  String get aiChatStartNoBills => '從第一筆開始';

  @override
  String get aiChatStartNoBillsDetail => '這個帳本還沒有流水。告訴我金額和用途，確認後就能記下第一筆。';

  @override
  String get aiChatStartNoModel => '先選一個文字模型';

  @override
  String get aiChatStartNoModelDetail => '連接文字服務後，AI 助手就能理解你的問題並使用帳本工具。';

  @override
  String get aiChatStartModelSettings => '開啟 AI 服務設定';

  @override
  String get aiChatStartLoadError => '帳本概覽未能載入';

  @override
  String get aiChatStartLoading => '正在讀取帳本…';

  @override
  String get aiChatStartQuickActions => '快捷操作';

  @override
  String get aiChatComposerHint => '問帳本，或記一筆…';

  @override
  String get aiChatRetryAnswer => '重試';

  @override
  String get aiChatPreviousPeriod => '上個月呢？';

  @override
  String get aiChatDiningAccounts => '餐飲按帳戶看';

  @override
  String agentAnswerSnapshotLimit(int saved, int total) {
    return '共符合 $total 筆，已保存回答時最近 $saved 筆的明細。';
  }

  @override
  String get aiChatComposerUnconfigured => '設定文字模型後即可提問';

  @override
  String get aiChatAssistantName => 'AI 助手';

  @override
  String skinCollectionCount(int count) {
    return '$count 款合輯';
  }

  @override
  String skinOwnedCollectionCount(int count) {
    return '已購 · $count 款';
  }

  @override
  String skinUnlockPack(int count, String price) {
    return '解鎖 $count 款 · $price';
  }

  @override
  String skinRestoreOwned(String names) {
    return '已恢復購買，可用合輯為「$names」。';
  }

  @override
  String skinRestoreMissingPack(String name) {
    return '找不到「$name」的購買記錄。請使用購買時的 Apple 帳號重新查詢。';
  }

  @override
  String get skinRedeemDetails => '在 App Store 的系統面板輸入贈送碼，即可解鎖該代碼對應的皮膚合輯。';

  @override
  String get skinPreviewExpand => '全螢幕試用';

  @override
  String get skinPreviewLedger => '範例帳本';

  @override
  String get skinPreviewLight => '淺色';

  @override
  String get skinPreviewDark => '深色';

  @override
  String get skinPreviewLunch => '午餐';

  @override
  String get skinPreviewMetro => '捷運';

  @override
  String get skinPreviewCoffee => '咖啡';

  @override
  String get skinPreviewIncome => '兼職收入';

  @override
  String get cloudVersionRecommendCloudTitle => '建議升級 BeeCount Cloud';

  @override
  String get cloudVersionRequireCloudTitle => '請先升級 BeeCount Cloud';

  @override
  String get cloudVersionRecommendAppTitle => '建議更新 BeeCount App';

  @override
  String get cloudVersionRequireAppTitle => '請先更新 BeeCount App';

  @override
  String get cloudVersionHomePauseCloudTitle => '雲同步已暫停 · 請升級 Cloud';

  @override
  String get cloudVersionHomePauseAppTitle => '雲同步已暫停 · 請更新 App';

  @override
  String cloudVersionRecommendCloudDesc(String target) {
    return '目前 Cloud 低於本版 App 推薦版本（v$target+），部分新功能或同步體驗可能無法使用，建議升級伺服器端。';
  }

  @override
  String cloudVersionRequireCloudDesc(String target) {
    return '目前 Cloud 低於最低要求（v$target+），為避免同步異常已暫停雲同步。本機記帳不受影響，升級伺服器端後點擊重新偵測即可恢復。';
  }

  @override
  String cloudVersionRecommendAppDesc(String target) {
    return '伺服器端已升級至較新版本，建議更新 App 至 v$target+ 以獲得完整配套體驗。';
  }

  @override
  String cloudVersionRequireAppDesc(String server, String target) {
    return '伺服器端 Cloud v$server 要求 App v$target+，目前已暫停雲同步。本機記帳不受影響，更新 App 後即可恢復。';
  }

  @override
  String cloudVersionHomeRecommendCloudDesc(String server, String target) {
    return '目前伺服器端為 v$server，升級至 v$target+ 可搭配新版 App。';
  }

  @override
  String cloudVersionHomePauseCloudDesc(String server, String target) {
    return '目前 Cloud v$server 低於最低要求 v$target。本機記帳不受影響，升級後將自動恢復同步。';
  }

  @override
  String cloudVersionHomeRecommendAppDesc(String server, String target) {
    return '伺服器端已升級至 v$server，建議更新 App 至 v$target+。';
  }

  @override
  String cloudVersionHomePauseAppDesc(String server, String target) {
    return '伺服器端 Cloud v$server 需要 App v$target+。本機記帳不受影響，更新後將自動恢復同步。';
  }

  @override
  String cloudVersionChipMinCloud(String version) {
    return '最低 Cloud v$version+';
  }

  @override
  String cloudVersionChipRecCloud(String version) {
    return '推薦 Cloud v$version+';
  }

  @override
  String cloudVersionChipMinApp(String version) {
    return '最低 App v$version+';
  }

  @override
  String cloudVersionChipRecApp(String version) {
    return '推薦 App v$version+';
  }

  @override
  String get cloudVersionRecheckAction => '重新偵測';

  @override
  String get cloudVersionUpgradeGuideAction => '查看升級說明';

  @override
  String get cloudVersionGoUpdateAction => '前往更新';

  @override
  String get cloudVersionViewAction => '前往查看';

  @override
  String get cloudVersionDismissAction => '知道了';

  @override
  String get cloudVersionUseOfflineAction => '先離線記帳';

  @override
  String get cloudVersionBadgeRecommend => '建議升級';

  @override
  String get cloudVersionBadgeOutdated => '版本過低';

  @override
  String get cloudVersionBadgeUpdateApp => '建議更新 App';

  @override
  String get cloudVersionSyncPausedCloud => '同步已暫停 · 請升級 Cloud';

  @override
  String get cloudVersionSyncPausedApp => '同步已暫停 · 請更新 App';

  @override
  String get cloudVersionMatchedShort => '版本已匹配';

  @override
  String cloudVersionRecheckMatched(String version) {
    return '已偵測到 Cloud v$version，版本已匹配';
  }

  @override
  String get cloudVersionRecheckStillMismatch => '版本仍不匹配，請完成升級後再試';

  @override
  String get cloudVersionRecheckFailed => '暫時無法連線伺服器端，請檢查網路後重試';

  @override
  String cloudTestSuccessVersionMatched(String version) {
    return '連線成功 · BeeCount Cloud v$version（與目前 App 版本已匹配）';
  }

  @override
  String cloudTestVersionRecommendCloud(String version, String target) {
    return '連線成功（BeeCount Cloud v$version），但低於推薦版本 v$target，建議先升級伺服器端。仍可儲存並繼續使用。';
  }

  @override
  String cloudTestVersionRequireCloud(String version, String target) {
    return '已連通 BeeCount Cloud v$version，但低於本版 App 最低要求 v$target。請先升級伺服器端再開啟同步。';
  }

  @override
  String cloudTestVersionRecommendApp(String version, String target) {
    return '連線成功（BeeCount Cloud v$version），伺服器端推薦搭配 App v$target+，建議稍後更新應用程式。';
  }

  @override
  String cloudTestVersionRequireApp(String version, String target) {
    return '已連通 BeeCount Cloud v$version，但伺服器端最低要求 App v$target。請先更新 App 後再同步。';
  }

  @override
  String get accountsEmptyTitle => '開始管理你的資產與負債';

  @override
  String get accountsEmptyDescription => '新增常用帳戶後，即可自動彙總淨資產、追蹤餘額趨勢與多幣別分布。';

  @override
  String get accountsEmptyAction => '新增第一個帳戶';

  @override
  String get headerSkinGroupCommunity => '社群榮譽典藏';

  @override
  String get headerSkinCommunityWoodblockLamp => '青燈刻木';

  @override
  String get headerSkinCommunityHoneyJar => '松間採蜜';

  @override
  String get headerSkinCommunityStarlitHive => '星野歸巢';

  @override
  String get githubCommunityTitle => 'GitHub 社群';

  @override
  String get githubRateLimitUpdateHint => 'GitHub 匿名請求已達速率上限（60 次/小時）。設定唯讀 GitHub Token 可提升至 5,000 次/小時。';

  @override
  String get githubConfigureTokenAction => '設定 Token';

  @override
  String get githubAboutEntrySubtitleWithUpdate => '設定唯讀 Token 解除更新限流，並查看社群貢獻與榮譽';

  @override
  String get githubAboutEntrySubtitleCommunityOnly => '連結唯讀 Token 查看生態專案貢獻與社群榮譽';

  @override
  String get githubAboutEntryExpired => 'Token 已失效，請重新設定';

  @override
  String get githubUpdateBoostedSubtitle => '已啟用 GitHub Token 加速（5,000 次/小時）';

  @override
  String get githubTokenSetupTitle => '設定個人存取權杖 (PAT)';

  @override
  String get githubTokenExpiredTitle => 'Token 已失效';

  @override
  String get githubTokenExpiredTag => '需重新設定';

  @override
  String get githubQuotaAnonTag => '匿名 60/h';

  @override
  String get githubTokenSetupDescWithUpdate => '填寫零寫入權限（公開倉庫唯讀）的 GitHub Token，即可解除檢查更新 403 限流，並自動統計你在 BeeCount 家族全部專案的貢獻與贊助榮譽。';

  @override
  String get githubTokenSetupDescCommunityOnly => '填寫零寫入權限（公開倉庫唯讀）的 GitHub Token，自動統計你在 BeeCount 家族全部專案的貢獻並解鎖對應社群榮譽。';

  @override
  String githubTokenExpiredDesc(String token) {
    return '目前儲存的權杖 $token 已過期或被撤銷，請更換新權杖或清除。';
  }

  @override
  String get githubTokenInputLabel => 'GitHub Personal Access Token';

  @override
  String get githubTokenVerifyAndSave => '驗證並儲存';

  @override
  String get githubTokenVerifying => '正在驗證…';

  @override
  String get githubTokenVerifySuccess => 'GitHub 身分已驗證並儲存';

  @override
  String get githubTokenCreateAction => '前往產生';

  @override
  String get githubTokenSecurityNote => '零寫入權限唯讀權杖，儲存於本機並在開啟 BeeCount Cloud 時隨個人帳號多端同步，絕不寫入設定匯出檔案或日誌。';

  @override
  String get githubTokenInvalidError => 'Token 無效或已過期（HTTP 401/403），請檢查後重試。';

  @override
  String get githubRateLimitedError => '目前 GitHub API 配額已用盡，請稍後再試。';

  @override
  String get githubNetworkError => '無法連線 GitHub，請檢查網路環境後重試。';

  @override
  String get githubRefreshAction => '重新整理資料';

  @override
  String get githubRefreshSuccess => '社群貢獻與配額已更新';

  @override
  String get githubBenefitsTitle => '連結後可獲得';

  @override
  String get githubBenefitQuotaTitle => '檢查更新 API 速率配額';

  @override
  String get githubBenefitReposTitle => '核心倉庫貢獻彙整';

  @override
  String get githubBenefitReposValue => '3 個核心倉庫';

  @override
  String get githubBenefitDonationTitle => '專案贊助支持核驗';

  @override
  String get githubBenefitDonationValue => '自動比對支持者名單';

  @override
  String get githubBenefitRewardsTitle => '社群榮譽與典藏皮膚';

  @override
  String get githubBenefitRewardsValue => '光環 · 皮膚 · 落款印';

  @override
  String get githubStarredMain => '已 Star 主倉庫';

  @override
  String get githubNotStarredMain => '未 Star 主倉庫';

  @override
  String get githubApiQuotaLabel => 'API 速率配額（每小時重置）';

  @override
  String get githubContributionsTitle => '核心倉庫貢獻統計';

  @override
  String githubReposCoverage(int active, int total) {
    return '涵蓋 $active / $total 個倉庫';
  }

  @override
  String get githubStatCommits => 'Commits';

  @override
  String get githubStatMergedPrs => '已合併 PR';

  @override
  String get githubStatIssues => 'Issues 回饋';

  @override
  String get githubContributionsEmpty => '暫未在 BeeCount 核心 3 倉中檢索到程式碼或 Issue 紀錄。';

  @override
  String get githubDonationTitle => '專案贊助支持';

  @override
  String get githubDonationVerified => '已核驗';

  @override
  String get githubDonationThanks => '感謝你的慷慨支持，每一份心意都在讓蜜蜂記帳走得更穩更遠。';

  @override
  String get githubMaintainerHonorNote => '專案維護者特權：自動享有最高級「蜂巢共創者」榮譽與全部社群典藏獎勵。';

  @override
  String githubDonationNotFound(String login) {
    return '暫未在支持者名單中比對到 @$login。';
  }

  @override
  String get githubDonationRegisterAction => '已贊助？前往登記';

  @override
  String get githubRewardsTitle => '社群榮譽獎勵';

  @override
  String githubRewardsOpenSkins(int count) {
    return '查看典藏皮膚 ($count)';
  }

  @override
  String get githubRewardHaloTitle => '「我的」頁頭像光環與徽章';

  @override
  String get githubRewardHaloDesc => '在個人資料卡展示專屬榮譽光環與身分膠囊';

  @override
  String get githubRewardGreetingTitle => '社群致謝副標題';

  @override
  String get githubRewardGreetingDesc => '在「我的」頁取代預設標語，展示同行紀念語';

  @override
  String get githubRewardPosterChopTitle => '分享海報紙面落款印';

  @override
  String get githubRewardPosterChopDesc => '在分享卡片與年度報告右下角加蓋對應身分方印';

  @override
  String get githubRewardPosterChopPreview => '匯出分享卡片時落款示意';

  @override
  String get githubCurrentTokenLabel => '目前唯讀權杖（支援雲端同步）';

  @override
  String get githubUnbindAction => '解除連結';

  @override
  String get githubUnbindTitle => '解除 GitHub 連結';

  @override
  String get githubUnbindMessage => '解除後將同步清除本機與雲端儲存的 Token，已啟用的社群典藏皮膚與榮譽裝飾將自動恢復預設。';

  @override
  String get githubUnbindConfirm => '確認解除';

  @override
  String get githubUnboundToast => '已清除 GitHub Token';

  @override
  String get githubSkinLockedHintIOS => '社群共創榮譽限定';

  @override
  String get githubSkinUnlockAction => '前往社群頁解鎖';

  @override
  String get githubTierCoCreator => '蜂巢共創者';

  @override
  String get githubTierCoreContributor => '核心工蜂';

  @override
  String get githubTierBuilder => '築巢者';

  @override
  String get githubTierHiveGuardian => '蜂巢守護者';

  @override
  String get githubTierGoldPatron => '黃金蜜友';

  @override
  String get githubTierSupporter => '暖心贊助者';

  @override
  String get githubTierStargazer => '社群星友';

  @override
  String githubGreetingMaintainer(String login) {
    return 'BeeCount 建立者 · @$login';
  }

  @override
  String githubGreetingCoCreator(int commits, String amount) {
    return '與蜜蜂記帳共創同行 · $commits 次提交 · 已支持 ¥$amount';
  }

  @override
  String githubGreetingContributor(int commits, int prs) {
    return '感謝你的開源貢獻 · $commits 次提交 · $prs 個 PR';
  }

  @override
  String githubGreetingSupporter(String tier) {
    return '感謝你的溫暖支持 · $tier';
  }

  @override
  String get githubGreetingStargazer => '感謝點亮 Star · 與蜜蜂記帳同行';

  @override
  String get mineProfileBindGitHub => '綁定 GitHub';

  @override
  String get mineProfileBindGitHubSubtitle => '關聯開源貢獻、榮譽光環與典藏皮膚';

  @override
  String get githubHonorTiersAction => '榮譽等級體系';

  @override
  String get githubHonorTiersTitle => '社群榮譽等級體系';

  @override
  String get githubHonorTiersSubtitle => '依程式碼貢獻與專案支持雙軌累計；達成後自動解鎖對應頭像光環、徽章、落款印與典藏皮膚。';

  @override
  String get githubHonorTierCurrentHighest => '目前 · 最高等級';

  @override
  String get githubHonorTierCurrent => '目前等級';

  @override
  String get githubHonorTierUnlocked => '已達成';

  @override
  String get githubHonorRuleStargazer => 'Star 主倉庫 TNT-Likely/BeeCount';

  @override
  String get githubHonorRuleBuilder => '核心 3 倉 ≥1 次 Commit 或 ≥1 個已合併 PR（不含 Issue）';

  @override
  String get githubHonorRuleCoreContributor => '≥5 個已合併 PR / ≥20 次 Commit / 跨 ≥2 個核心倉庫';

  @override
  String get githubHonorRuleSupporter => '累計支持 > ¥0（比對支持者名單）';

  @override
  String get githubHonorRuleGoldPatron => '累計支持 ≥ ¥50';

  @override
  String get githubHonorRuleHiveGuardian => '累計支持 ≥ ¥150';

  @override
  String get githubHonorRuleCoCreator => '同時達成程式碼貢獻 + 專案支持，或專案維護者（最高榮譽）';

  @override
  String get githubHonorRewardStargazer => '星點虛線環 · 社群星友徽章';

  @override
  String get githubHonorRewardCode => '青瓷/靛青環 · 解鎖「青燈刻木」皮膚 · 築巢落款印';

  @override
  String get githubHonorRewardDonation => '琥珀金環 · 解鎖「松間採蜜」皮膚 · 暖蜜落款印';

  @override
  String get githubHonorRewardCoCreator => '雙層金青皇冠環 · 解鎖全部 3 套典藏皮膚 · 共創硃砂落款印';

  @override
  String get v4InsightsCustomRangeTitle => '自訂時間';

  @override
  String get v4InsightsCustomPresets => '快捷區間';

  @override
  String get v4InsightsCustomDates => '起止日期';

  @override
  String get v4InsightsCustomStartDate => '開始日期';

  @override
  String get v4InsightsCustomEndDate => '結束日期';

  @override
  String get v4InsightsCustomApply => '套用';

  @override
  String get v4InsightsPresetLast7Days => '近 7 天';

  @override
  String get v4InsightsPresetLast30Days => '近 30 天';

  @override
  String get v4InsightsPresetThisQuarter => '本季度';

  @override
  String get v4InsightsPresetLastQuarter => '上季度';

  @override
  String get v4InsightsPresetLast6Months => '近半年';

  @override
  String get v4InsightsPresetLastYear => '近一年';

  @override
  String v4InsightsCustomSpanDays(int count) {
    return '共 $count 天';
  }

  @override
  String v4InsightsCustomHintDay(int count) {
    return '已選 $count 天 · 趨勢圖將按天顯示';
  }

  @override
  String v4InsightsCustomHintMonth(int count) {
    return '已選 $count 天 · 趨勢圖將自動按月彙總';
  }

  @override
  String v4InsightsCustomHintYear(int count) {
    return '已選 $count 天 · 趨勢圖將自動按年彙總';
  }

  @override
  String get v4InsightsCustomInvalidOrder => '開始日期不能晚於結束日期';

  @override
  String get v4InsightsCustomFutureDate => '結束日期不能晚於今天';

  @override
  String get v4InsightsBucketDay => '按天';

  @override
  String get v4InsightsBucketMonth => '按月';

  @override
  String get v4InsightsBucketYear => '按年';

  @override
  String get v4InsightsAverageCustomDays => '按自訂區間內截至今天已發生的天數計算，沒有記帳的日期也計入；不包含未來日期。';

  @override
  String get v4InsightsCustomPosterSubtitle => '自訂區間收支總結';

  @override
  String get pollEntryTitle => '產品投票';

  @override
  String pollEntryPendingMulti(int count) {
    return '有 $count 份調研進行中 · 期待你的聲音';
  }

  @override
  String get pollEntryAllCompleted => '已完成全部調研 · 可隨時查看';

  @override
  String get pollBadgeOngoing => '進行中';

  @override
  String pollBadgePendingCount(int count) {
    return '$count 項待參與';
  }

  @override
  String get pollBadgePending => '待參與';

  @override
  String get pollBadgeVoted => '已參與';

  @override
  String get pollBannerAction => '去投票';

  @override
  String pollBannerMetaMulti(int count) {
    return '官方投票 · 共 $count 份進行中';
  }

  @override
  String get pollBannerMetaLongTerm => '官方投票 · 長期開放';

  @override
  String pollBannerMetaDeadline(String date) {
    return '官方投票 · $date 截止';
  }

  @override
  String pollSheetTitle(int count) {
    return '進行中的投票 ($count)';
  }

  @override
  String get pollMetaLongTerm => '長期開放';

  @override
  String pollMetaDeadline(String date) {
    return '$date 截止';
  }

  @override
  String get pollLoadFailed => '無法載入投票頁，請檢查網路或使用瀏覽器開啟';

  @override
  String get creditStatementDueTitle => '本期應還';

  @override
  String creditStatementBilledRange(String range) {
    return '$range · 已出帳';
  }

  @override
  String creditStatementDatesShort(String billingDate, String dueDate) {
    return '結帳日 $billingDate · 繳款日 $dueDate';
  }

  @override
  String creditStatementBillDateOnly(String billingDate) {
    return '結帳日 $billingDate';
  }

  @override
  String creditStatementDatesMonthly(int billingDay, int dueDay) {
    return '結帳日 每月$billingDay日 · 繳款日 每月$dueDay日';
  }

  @override
  String creditStatementBillingDayOnly(int billingDay) {
    return '結帳日 每月$billingDay日';
  }

  @override
  String creditStatementDaysLeft(int days) {
    return '剩 $days 天';
  }

  @override
  String get creditStatementDueTodayShort => '今日繳款';

  @override
  String get creditStatementPaidOff => '已繳清';

  @override
  String get creditStatementDetailsShort => '明細';

  @override
  String creditStatementUnbilledHint(String amount) {
    return '未出帳消費 $amount（計入下期）';
  }

  @override
  String get creditStatementNoUnbilledHint => '結帳日後暫無新增未出帳消費';

  @override
  String get creditStatementRuleButton => '口徑';

  @override
  String get creditStatementExpandBreakdown => '查看本期明細';

  @override
  String get creditStatementCollapseBreakdown => '收起本期明細';

  @override
  String get creditStatementCarryover => '上期結轉';

  @override
  String get creditStatementOpeningOverpayment => '期初溢繳款';

  @override
  String get creditStatementCycleExpense => '本期消費';

  @override
  String get creditStatementCashOutSublabel => '其中含預借現金 / 轉出';

  @override
  String get creditStatementCashOutBadge => '單獨標註';

  @override
  String get creditStatementCycleRefund => '本期退款';

  @override
  String get creditStatementCycleRepayment => '週期內還款';

  @override
  String get creditStatementTotalDue => '本期應還合計';

  @override
  String get creditStatementRuleSummaryPrefix => '歸屬規則：';

  @override
  String get creditStatementRuleModify => '修改';

  @override
  String get creditStatementDisclaimer => '依已記流水與設定結帳日估算，結帳日後的消費與還款計入下期，實際應還以銀行為準。';

  @override
  String get creditStatementLoadFailed => '本期帳單載入失敗';

  @override
  String get creditStatementLoadFailedDetail => '總欠款不受影響，可重試讀取本地帳期統計。';

  @override
  String get creditBillingDayRuleTitle => '結帳日當天消費歸屬';

  @override
  String get creditBillingDayRuleNextCycle => '計入下期（預設）';

  @override
  String get creditBillingDayRuleCurrentCycle => '計入本期';

  @override
  String get creditBillingDayRuleNextCycleShort => '結帳日當天計入下期';

  @override
  String get creditBillingDayRuleCurrentCycleShort => '結帳日當天計入本期';

  @override
  String get creditBillingDayRuleNeedDay => '請先選擇結帳日後再設定當天消費歸屬。';

  @override
  String creditBillingDayRuleNextCycleDesc(int day) {
    return '結帳日（每月$day日）當天消費計入下一帳期，符合多數銀行規則。';
  }

  @override
  String creditBillingDayRuleCurrentCycleDesc(int day) {
    return '結帳日（每月$day日）當天消費計入當期帳單。';
  }

  @override
  String get creditDetailLimitAndAccount => '額度與帳戶';

  @override
  String get creditDetailAccountInfo => '帳戶資訊';

  @override
  String creditDetailUsedPercent(String percent) {
    return '已用 $percent';
  }

  @override
  String get creditDetailTotalDebtNetWorth => '目前總欠款（計入淨資產）';

  @override
  String get creditDetailOverpaymentNetWorth => '目前溢繳款（計入淨資產）';

  @override
  String get creditDetailUnbilledNextCycle => '未出帳消費（計入下期）';

  @override
  String get creditDetailUnbilledLabel => '未出帳消費';

  @override
  String get creditDetailUnbilledNone => '暫無';

  @override
  String get creditDetailTotalDebtLabel => '目前總欠款';

  @override
  String get creditDetailCardNoteLabel => '卡片備註';

  @override
  String get creditDetailPaymentDueLabel => '繳款日';

  @override
  String get creditDetailSetBillingDayPrompt => '設定結帳日後可自動計算本期應還';

  @override
  String get creditDetailSetBillingDayAction => '去設定';

  @override
  String get creditDetailEstimateFootnote => '估算可用與本期應還均依已記流水計算，實際以銀行為準。';

  @override
  String get creditDetailStatementFootnote => '依已記流水估算，實際應還以銀行為準。';

  @override
  String get creditDetailStatementFallbackError => '本期帳單計算失敗，已回退顯示總欠款';

  @override
  String creditDetailDatesCompact(int billingDay, int dueDay) {
    return '每月$billingDay日結帳 · $dueDay日繳款';
  }

  @override
  String creditDetailBillingDayCompact(int billingDay) {
    return '每月$billingDay日結帳';
  }

  @override
  String get creditDetailRuleCurrentPill => '結帳日計入本期';

  @override
  String creditDetailPaymentDayCountdown(int day, String countdown) {
    return '每月$day日 · $countdown';
  }

  @override
  String get creditCardBillingDayRequired => '請選擇帳單日';

  @override
  String get creditCardPaymentDueDayRequired => '請選擇還款日';

  @override
  String get creditCardDaysSoftHint => '補充帳單日與還款日，以啟用本期帳單與還款提醒';

  @override
  String get creditDetailBillingDayMissingTitle => '未設定結帳日，本期帳單未啟用';

  @override
  String get creditDetailBillingDayMissingBody => '目前僅顯示總欠款；補充結帳日與還款日後，即可自動計算本期應還並開啟還款提醒。';

  @override
  String get creditDetailPaymentDueMissingTitle => '未設定還款日，還款提醒未啟用';

  @override
  String get creditDetailPaymentDueMissingBody => '補充還款日後，可顯示還款倒數並開啟到期還款提醒。';

  @override
  String get creditListBillingDayMissingTag => '未設結帳日 ›';

  @override
  String get creditListPaymentDueMissingTag => '未設還款日 ›';

  @override
  String categoryPickerUseParent(String name) {
    return '使用「$name」';
  }

  @override
  String get analyticsCategoryUnspecified => '未細分';

  @override
  String get categoryDetailBackToFamily => '檢視全部';

  @override
  String get categoryDetailDirectOnlyHint => '僅一級直屬交易';

  @override
  String get updateBannerAction => '去更新';

  @override
  String updateAvailablePill(String version) {
    return '新版本 $version';
  }

  @override
  String get agentRecordNotSaved => '這筆帳未寫入帳本，請重試。';

  @override
  String get aiCloudConsentRequired => '請在 AI 設定中選擇雲端服務商並同意資料共享。';

  @override
  String get aiOnDeviceProvider => '本機';

  @override
  String aiOnDeviceModelSize(String size) {
    return '文字模型 · 約 $size';
  }

  @override
  String aiOnDeviceBaseSize(String size) {
    return '基礎模型 · 約 $size';
  }

  @override
  String get aiOnDeviceBaseRemoveConfirm => '移除基礎模型後，本機文字對話和圖片理解會暫停使用。重新下載後可繼續使用。';

  @override
  String get aiOnDeviceVisionTitle => '視覺擴充';

  @override
  String aiOnDeviceVisionSize(String size) {
    return '約 $size · 與基礎模型搭配使用';
  }

  @override
  String get aiOnDeviceVisionNeedsBase => '請先下載基礎模型';

  @override
  String get aiOnDeviceVisionDownload => '下載視覺擴充';

  @override
  String get aiOnDeviceVisionTest => '測試圖片理解';

  @override
  String get aiOnDeviceVisionTestPassed => '測試通過，本機模型已辨識示例圖片。';

  @override
  String get aiOnDeviceVisionRemove => '移除視覺擴充';

  @override
  String get aiOnDeviceVisionRemoveConfirm => '移除視覺擴充後，本機圖片理解會暫停使用。重新下載後可繼續使用。';

  @override
  String get aiOnDeviceVisionChooseHint => '在「能力綁定 → 圖片理解」選擇本機後，可離線辨識照片中的帳單。';

  @override
  String get aiOnDeviceVisionRecovery => '本機圖片理解暫時無法使用。請在 AI 設定中檢查基礎模型和視覺擴充，或選擇其他圖片服務商。';

  @override
  String get aiOnDeviceInvalidImage => '無法讀取這張圖片，請換一張重試。';

  @override
  String aiOnDeviceSpeechSize(String size) {
    return '語音模型 · 約 $size';
  }

  @override
  String get aiOnDeviceSpeechDownload => '下載語音模型';

  @override
  String get aiOnDeviceSpeechTest => '測試語音轉文字';

  @override
  String aiOnDeviceSpeechTestPassed(String transcript) {
    return '範例轉寫：$transcript';
  }

  @override
  String get aiOnDeviceSpeechRemove => '移除語音模型';

  @override
  String get aiOnDeviceSpeechRemoveConfirm => '移除後，本機語音轉文字會暫停使用。重新下載後可繼續使用。';

  @override
  String get aiOnDeviceSpeechChooseHint => '在「能力綁定 → 語音轉文字」選擇本機。將「文字對話」也選為本機，即可離線完成語音記帳。';

  @override
  String get aiOnDeviceSpeechRecovery => '本機語音轉文字暫時無法使用。請在 AI 設定中檢查語音模型，或選擇其他語音服務商。';

  @override
  String get aiOnDeviceInvalidAudio => '無法讀取這段錄音，請重新錄製。';

  @override
  String get aiOnDevicePending => '待下載';

  @override
  String get aiOnDeviceDownloading => '正在下載模型';

  @override
  String get aiOnDevicePaused => '下載已暫停';

  @override
  String get aiOnDeviceVerifying => '正在驗證模型檔案';

  @override
  String get aiOnDeviceReady => '可使用';

  @override
  String get aiOnDeviceDownloadFailed => '下載中斷，請檢查網路後繼續。';

  @override
  String get aiOnDeviceIntegrityFailed => '模型檔案驗證失敗，請重新下載。';

  @override
  String get aiOnDeviceStorageFailed => '無法存取模型，請檢查裝置空間後重試。';

  @override
  String get aiOnDeviceDownload => '下載模型';

  @override
  String get aiOnDeviceResume => '繼續下載';

  @override
  String get aiOnDevicePause => '暫停';

  @override
  String get aiOnDeviceRemove => '移除模型';

  @override
  String get aiOnDeviceRemoveConfirm => '移除模型會釋放儲存空間。若已選用本機，重新下載後可繼續使用，也可以手動切換服務商。';

  @override
  String get aiOnDeviceTest => '測試模型';

  @override
  String get aiOnDeviceTestPassed => '測試通過，本機模型已完成範例工具呼叫。';

  @override
  String get aiOnDeviceDownloadHint => '安裝模型後，文字對話可在離線時執行。';

  @override
  String get aiOnDeviceChooseHint => '在「能力綁定 → 文字對話」選擇本機後，AI 助手會使用此模型。';

  @override
  String get aiOnDeviceUnsupported => '目前裝置或 App 版本無法執行本機模型。';

  @override
  String get aiOnDeviceRecovery => '本機模型無法使用。請在 AI 設定中檢查模型，或選擇其他文字服務商。';

  @override
  String get aiOnDeviceContextTooLong => '這次對話超出本機模型的處理長度。請縮短問題或開啟新對話。';

  @override
  String get aiOnDeviceTimedOut => '本機模型處理逾時，請重試。';

  @override
  String get aiOnDeviceFailed => '本機模型未能完成這次請求，請重試。';

  @override
  String get aiOnDeviceSourceTitle => '下載源';

  @override
  String aiOnDeviceSourceRow(String source) {
    return '$source · 連不上時換下一個站點';
  }

  @override
  String get aiOnDeviceSourceAutomatic => '自動';

  @override
  String get aiOnDeviceSourceAutomaticHint => '優先使用上次連通的站點';

  @override
  String get aiOnDeviceSourceModelScope => '魔搭 ModelScope';

  @override
  String get aiOnDeviceSourceModelScopeHint => '國內網路可以直接連線';

  @override
  String get aiOnDeviceSourceHuggingFace => 'Hugging Face';

  @override
  String get aiOnDeviceSourceHuggingFaceHint => '模型原作者發布的站點';

  @override
  String aiOnDeviceConnectingSource(String source) {
    return '正在連接 $source…';
  }

  @override
  String aiOnDeviceDownloadSource(String source) {
    return '下載源: $source';
  }

  @override
  String get smartBillingGroupAiAndTasks => 'AI 與任務';

  @override
  String get smartBillingGroupExecution => '辨識與入帳方式';

  @override
  String get smartBillingGroupAutomation => '系統自動化觸發';

  @override
  String get smartBillingGroupPreferences => '記帳偏好';

  @override
  String get smartBillingGroupGuide => '使用指南';

  @override
  String get smartBillingGuideAccordionTitle => '觸發方式說明';

  @override
  String get smartBillingGuideAccordionSubtitle => '長按底部「記帳」可使用拍照、相簿、語音記帳';

  @override
  String get smartBillingBackgroundModeTitle => '背景靜默執行';

  @override
  String get smartBillingBackgroundModeDesc => '選圖、拍照或語音後立即返回，辨識完成後通知結果';

  @override
  String get smartBillingReviewModeTitle => '辨識結果先進入待確認區';

  @override
  String get smartBillingReviewModeDesc => '預設自動辨識並自動記帳；開啟後先在任務中心核對再入帳';

  @override
  String get smartBillingModeSummaryDefault => '目前生效：前景辨識 · 自動入帳（預設）\n提交後彈窗等待並直接寫入帳本；耗時較久時可點「轉入背景」。';

  @override
  String get smartBillingModeSummaryBgAuto => '目前生效：背景靜默執行 · 自動入帳\n提交後立即返回原頁，背景完成自動記帳並通知；異常項留存任務中心可重試。';

  @override
  String get smartBillingModeSummaryFgReview => '目前生效：前景辨識 · 先入待確認區\n辨識完成後不直接寫入帳本，統一進入任務中心待確認區核對後一鍵或編輯入帳。';

  @override
  String get smartBillingModeSummaryBgReview => '目前生效：背景靜默執行 · 待確認區核對\n提交即返不阻塞，背景完成後首頁提醒；集中核對原圖/原文後一鍵或編輯入帳。';

  @override
  String get smartBillingAiStatusEnabled => '已啟用';

  @override
  String get smartBillingAiStatusDisabled => '未啟用';

  @override
  String get smartBillingAutoStatusOn => '已開啟';

  @override
  String get smartBillingAutoStatusOff => '未開啟';

  @override
  String get aiTaskCenterTitle => 'AI 任務中心';

  @override
  String get aiTaskCenterSubtitle => '檢視背景進度、待確認帳單與近 7 天紀錄';

  @override
  String aiTaskBadgePending(int count) {
    return '$count 筆待確認';
  }

  @override
  String aiTaskBadgeRunning(int count) {
    return '$count 項辨識中';
  }

  @override
  String aiTaskBadgeFailed(int count) {
    return '$count 項未完成';
  }

  @override
  String get aiTaskBadgeHistory => '近 7 天紀錄';

  @override
  String get aiTaskTabPending => '待確認';

  @override
  String get aiTaskTabRunning => '進行中';

  @override
  String get aiTaskTabAnomaly => '異常';

  @override
  String get aiTaskTabDone => '已處理';

  @override
  String aiTaskHomeBannerPendingTitle(int count) {
    return '$count 筆 AI 帳單待確認';
  }

  @override
  String get aiTaskHomeBannerPendingDetail => '點擊核對原圖、語音原文與分類後入帳';

  @override
  String aiTaskHomeBannerPendingWithRunning(int runningCount) {
    return '另有 $runningCount 項正在背景辨識 · 核對後入帳';
  }

  @override
  String aiTaskHomeBannerRunningTitle(int count) {
    return 'AI 正在背景辨識（$count）';
  }

  @override
  String aiTaskHomeBannerRunningDetail(String source) {
    return '$source · 可繼續瀏覽或記其他帳';
  }

  @override
  String aiTaskHomeBannerFailedTitle(int count) {
    return '$count 項 AI 辨識未完成';
  }

  @override
  String get aiTaskHomeBannerFailedDetail => '可一鍵重新辨識或帶原圖手動補記';

  @override
  String get aiTaskHomeBannerGoReview => '去確認';

  @override
  String get aiTaskHomeBannerView => '檢視';

  @override
  String get aiTaskSourceImage => '相簿圖片';

  @override
  String get aiTaskSourceCamera => '拍照記帳';

  @override
  String get aiTaskSourceVoice => '語音記帳';

  @override
  String get aiTaskSourceScreenshot => '自動截圖';

  @override
  String get aiTaskSourceShare => '分享圖片';

  @override
  String get aiTaskSourceShortcut => '捷徑指令';

  @override
  String aiTaskStageQueued(int ahead) {
    return '排隊等待中（前方還有 $ahead 項）';
  }

  @override
  String get aiTaskStagePreparing => '正在準備辨識資料…';

  @override
  String get aiTaskStageTranscribing => '正在將語音轉為文字…';

  @override
  String get aiTaskStageInferring => 'AI 正在解析帳單內容…';

  @override
  String get aiTaskStageMatching => '正在配對分類與帳戶…';

  @override
  String get aiTaskRunningHintReview => '完成後將放入待確認區，可安全離開目前頁面';

  @override
  String get aiTaskRunningHintAuto => '完成後將自動入帳並通知，可安全離開目前頁面';

  @override
  String get aiTaskQueueSerialHint => '串行執行，保護本機記憶體穩定';

  @override
  String get aiTaskEvidenceImageTitle => '已暫存原始憑證圖片';

  @override
  String get aiTaskEvidenceImageSubtitle => '點擊放大核對原圖 · 入帳自動附為附件';

  @override
  String get aiTaskEvidenceImageNoAttach => '點擊放大核對原圖';

  @override
  String get aiTaskEvidenceVoiceSubtitle => '語音轉寫原文 · 核對後可直接入帳';

  @override
  String get aiTaskEvidenceTextSubtitle => '捷徑傳入原文';

  @override
  String get aiTaskWarningFallbackCategory => '預設分類';

  @override
  String get aiTaskWarningMissingAccount => '未配對帳戶';

  @override
  String get aiTaskWarningMissingRate => '外幣暫缺匯率（1:1 暫記）';

  @override
  String get aiTaskWarningPossibleDuplicate => '疑似重複帳單';

  @override
  String get aiTaskWarningLedgerMissing => '目標帳本已失效，請修改';

  @override
  String get aiTaskActionConfirm => '確認入帳';

  @override
  String aiTaskActionConfirmSelected(int count) {
    return '確認勾選（$count筆）';
  }

  @override
  String get aiTaskActionConfirmAll => '全部確認入帳';

  @override
  String get aiTaskActionEdit => '修改';

  @override
  String get aiTaskActionDiscard => '忽略';

  @override
  String get aiTaskActionDiscardGroup => '忽略整組';

  @override
  String get aiTaskActionCancel => '取消任務';

  @override
  String get aiTaskActionRetry => '重新辨識';

  @override
  String get aiTaskActionManualBook => '手動補記';

  @override
  String get aiTaskActionDelete => '刪除';

  @override
  String get aiTaskActionClearDone => '清空紀錄';

  @override
  String get aiTaskActionMoveToBackground => '轉入背景';

  @override
  String get aiTaskActionViewOriginal => '看原圖';

  @override
  String aiTaskBatchSummary(int count) {
    return '已選 $count 筆待確認';
  }

  @override
  String get aiTaskBatchSub => '確認後寫入帳本並同步';

  @override
  String get aiTaskConfirmAllDialogTitle => '全部確認入帳？';

  @override
  String aiTaskConfirmAllDialogBody(int count) {
    return '將把目前 $count 筆待確認草稿寫入對應帳本並觸發同步。';
  }

  @override
  String get aiTaskStatusFailedBadge => '辨識失敗';

  @override
  String get aiTaskStatusNoBillBadge => '未偵測到帳單';

  @override
  String get aiTaskStatusConfirmedBadge => '已確認入帳';

  @override
  String get aiTaskStatusAutoBookedBadge => '自動入帳';

  @override
  String get aiTaskStatusDiscardedBadge => '已忽略';

  @override
  String get aiTaskStatusCancelledBadge => '已取消';

  @override
  String get aiTaskNoBillReason => '未偵測到有效支付帳單（可能是非帳單截圖或錄音不清）';

  @override
  String get aiTaskDoneRetentionHint => '本機保留 7 天，過期自動清理暫存檔案';

  @override
  String aiTaskBookedBills(int count) {
    return '本次入帳 · $count 筆';
  }

  @override
  String get aiTaskEmptyPendingTitle => '暫無待確認帳單';

  @override
  String get aiTaskEmptyPendingDescReview => '新的 AI 辨識完成後會出現在這裡，核對後可一鍵入帳或進完整記帳頁修改。';

  @override
  String get aiTaskEmptyPendingDescAuto => '目前為預設自動記帳模式；如需先核對再入帳，可在智慧記帳設定中開啟待確認區。';

  @override
  String get aiTaskEmptyRunningTitle => '目前沒有進行中的辨識任務';

  @override
  String get aiTaskEmptyRunningDesc => '開啟「背景靜默執行」後，選圖或語音會在這裡依序執行，不阻塞前景操作。';

  @override
  String get aiTaskEmptyAnomalyTitle => '暫無異常或未辨識任務';

  @override
  String get aiTaskEmptyAnomalyDesc => '背景逾時、失敗或未辨識出帳單的項目會暫存於此，方便重跑或帶原圖補記。';

  @override
  String get aiTaskEmptyDoneTitle => '近 7 天暫無已處理紀錄';

  @override
  String get aiTaskEmptyDoneDesc => '已確認入帳、背景自動入帳及已忽略的任務會在這裡保留 7 天。';

  @override
  String get aiTaskToastQueuedReview => '已轉入背景辨識，完成後將放入待確認區';

  @override
  String get aiTaskToastQueuedAuto => '已轉入背景辨識，完成後將自動記帳並通知';

  @override
  String aiTaskToastConfirmedCount(int count) {
    return '已確認入帳 $count 筆';
  }

  @override
  String aiTaskToastConfirmedPartial(int confirmed, int skipped) {
    return '已確認 $confirmed 筆，跳過 $skipped 筆異常項';
  }

  @override
  String get aiTaskToastDiscarded => '已忽略並清理暫存檔案';

  @override
  String get aiTaskToastRetried => '已重新加入背景辨識佇列';

  @override
  String get aiTaskToastRetryMediaMissing => '原始憑證檔案已失效，請手動補記';

  @override
  String get aiTaskToastCancelled => '已取消該辨識任務';

  @override
  String get aiTaskToastDoneCleared => '已清空歷史紀錄';

  @override
  String aiTaskToastPendingReady(int count) {
    return 'AI 辨識完成，有 $count 筆帳單待確認';
  }

  @override
  String aiTaskToastAutoBooked(String amount) {
    return '背景自動記帳成功：$amount';
  }

  @override
  String get aiTaskToastFailed => '背景辨識未完成，可在任務中心重試';

  @override
  String aiTaskEditorBannerVoice(String text) {
    return '語音原文：$text';
  }

  @override
  String aiTaskEditorBannerImage(String source) {
    return '已關聯$source原始憑證，儲存後自動作為附件';
  }

  @override
  String aiTaskEditorBannerText(String text) {
    return '辨識原文：$text';
  }

  @override
  String get aiTaskNotifyChannelName => 'AI 辨識任務通知';

  @override
  String get aiTaskNotifyChannelDesc => '背景 AI 辨識進度、待確認提醒與自動記帳結果';

  @override
  String get aiTaskBgServiceTitle => '蜜蜂記帳正在辨識帳單';

  @override
  String aiTaskBgServiceBody(int count) {
    return '背景佇列剩餘 $count 項任務，完成後將自動停止';
  }

  @override
  String aiTaskNotifyPendingTitle(int count) {
    return '$count 筆 AI 帳單待確認';
  }

  @override
  String aiTaskNotifyPendingBody(String amount, String note) {
    return '金額 $amount · $note，點擊進入任務中心核對';
  }

  @override
  String get aiTaskNotifyTapToReview => '點擊開啟 AI 任務中心核對並入帳';

  @override
  String get aiTaskNotifyIosPausedTitle => '背景辨識已暫存';

  @override
  String get aiTaskNotifyIosPausedBody => '受系統背景時長限制，下次開啟蜜蜂記帳將自動繼續辨識';

  @override
  String get aiTaskErrorInterrupted => '應用程式在辨識途中被系統關閉，可點擊重新辨識';

  @override
  String get aiTaskErrorMediaMissing => '原始圖片或錄音檔案已不存在';

  @override
  String get aiTaskAccountUnmatched => '未指定帳戶';

  @override
  String get storageAiTaskCache => 'AI 任務暫存檔案';

  @override
  String storageClearAiTaskCacheMessage(String size) {
    return '將清理已完成或過期的 AI 任務暫存檔案（$size），不會影響進行中或待確認的任務。';
  }

  @override
  String get accountTypeDeposit => '定期存款';

  @override
  String get loanOverpayment => '貸款溢繳';

  @override
  String get accountGroupDaily => '日常資金';

  @override
  String get accountGroupLiability => '信用與負債';

  @override
  String get accountGroupInvestment => '投資與儲蓄';

  @override
  String get accountGroupFixedReceivable => '固定與應收';

  @override
  String get accountExcludeFromTotal => '不計入總資產';

  @override
  String get accountExcludeFromTotalDesc => '開啟後該帳戶餘額不計入淨資產、總資產/總負債、資產構成與淨值趨勢，仍可正常記帳和轉帳';

  @override
  String get accountExcludedTag => '不計入';

  @override
  String accountExcludedSummaryCount(int count) {
    return '$count 個帳戶不計入總資產';
  }

  @override
  String get accountGroupHasExcluded => '含不計入';

  @override
  String accountMoreAccountsCount(int count) {
    return '更多帳戶 +$count';
  }

  @override
  String get accountGroupCollapsedHint => '預設摺疊';

  @override
  String get accountReconcileUpdateMarketValue => '更新市值';

  @override
  String get accountReconcileUpdateValuation => '更新估值';

  @override
  String get accountReconcileUpdateDebt => '更新欠款';

  @override
  String get accountReconcileAdjustBalance => '校準餘額';

  @override
  String get accountReconcileActionRepay => '還本/轉帳';

  @override
  String get accountReconcileActionCollect => '收款/借出';

  @override
  String accountReconcileTargetLedger(String name) {
    return '帳本: $name';
  }

  @override
  String get accountReconcileSelectLedger => '選擇平帳流水記入的帳本';

  @override
  String accountReconcileCategoryChip(String name) {
    return '分類: $name';
  }

  @override
  String get accountReconcileExcludeStats => '不計入收支';

  @override
  String get accountReconcileExcludeBudget => '不計入預算';

  @override
  String get accountReconcileLoanInputHint => '直接輸入目前剩餘欠款正數，系統內部自動按負債記錄。';

  @override
  String accountReconcileLoanOverpayNotice(String amount) {
    return '目前貸款帳戶餘額已轉正（$amount），將作為正資產統計，不會沖抵其他負債。';
  }

  @override
  String accountBalanceAdjustmentNote(String oldBalance, String newBalance) {
    return '平帳：$oldBalance → $newBalance';
  }

  @override
  String get accountTypeSwitchAssetOnlyHint => '資產類可自由切換，禁止與負債跨向互改';

  @override
  String get accountTypeSwitchLiabilityOnlyHint => '負債類禁止直接改為資產類帳戶';

  @override
  String accountLegacyFlowBannerTitle(int count, String delta) {
    return '升級核對：偵測到 $count 筆歷史遺留流水（$delta）';
  }

  @override
  String get accountLegacyFlowBannerBody => '已開啟雲端同步，為防止多裝置重複扣減未自動改寫初始基準，請一鍵確認：';

  @override
  String accountLegacyFlowKeepOld(String amount) {
    return '保持原估值 $amount';
  }

  @override
  String accountLegacyFlowRecalc(String amount) {
    return '按流水重算 $amount';
  }

  @override
  String get accountSharedBalanceHidden => '共享可用';

  @override
  String accountReconcileCreateDescExcludeBoth(String category) {
    return '同時新增一筆「$category」流水留痕，不計入收支與預算統計。';
  }

  @override
  String accountReconcileCreateDescExcludeStats(String category) {
    return '同時新增一筆「$category」流水，不計入收支統計，計入預算統計。';
  }

  @override
  String accountReconcileCreateDescExcludeBudget(String category) {
    return '同時新增一筆「$category」流水，計入收支統計，不計入預算統計。';
  }

  @override
  String accountReconcileCreateDescIncludeBoth(String category) {
    return '同時新增一筆「$category」流水，計入收支和預算統計。';
  }

  @override
  String get accountReconcileNoWritableLedgerHint => '目前無自有可寫帳本，暫僅支援「僅修改餘額」；建立個人帳本後可產生平帳流水。';

  @override
  String get accountDetailNoOwnedLedgerHint => '目前無自有可寫帳本，請先建立個人帳本後再記錄該帳戶流水。';

  @override
  String get accountIncludedInNetWorth => '該帳戶餘額計入淨資產、總資產/總負債、資產構成與淨值趨勢';

  @override
  String get v4AssetsHiddenAllExcluded => '以下隱藏帳戶均不計入淨資產';

  @override
  String get v4AssetsHiddenPartialIncluded => '未設為不計入的隱藏帳戶仍計入淨資產';

  @override
  String get widgetGuideExpand => '展開步驟';

  @override
  String get widgetGuideCollapse => '收起';

  @override
  String get widgetAndroidRomTip => '小米澎湃 OS / MIUI 提示：若首頁未見「蜜蜂記帳」，請點擊右上角「全部」→ 底部「Android 小工具」尋找。';

  @override
  String get widgetCategoryAll => '全部';

  @override
  String get widgetCategoryFlow => '收支明細';

  @override
  String get widgetCategoryAsset => '資產預算';

  @override
  String get widgetCategoryHabit => '快捷與習慣';

  @override
  String get widgetHotzoneGlance => '點擊左半記支出 · 右半記收入';

  @override
  String get widgetHotzoneQuickAdd => '輕點卡片直接記一筆支出';

  @override
  String get widgetHotzoneDashboard => '上方看明細 · 底部按鈕記一筆';

  @override
  String get widgetHotzoneNetWorth => '輕點開啟資產帳戶總覽';

  @override
  String get widgetHotzoneBudget => '輕點開啟預算管理詳情';

  @override
  String get widgetHotzoneRecent => '輕點回到帳單明細頁';

  @override
  String get widgetHotzoneRhythm => '輕點查看統計洞察圖表';

  @override
  String get widgetHotzoneBeeTrail => '輕點記一筆點亮今日蜂巢';

  @override
  String get widgetStageWallpaper => '桌面桌布';

  @override
  String get widgetStageWhite => '純白底';

  @override
  String widgetGridLabel(String grid) {
    return '桌面網格 $grid';
  }

  @override
  String get widgetRhythmLess => '少';

  @override
  String get widgetRhythmMore => '多';

  @override
  String get widgetBeeTrailActive => '連記中';

  @override
  String widgetRecentCount(int count) {
    return '近 $count 筆';
  }

  @override
  String widgetBudgetDaysLeft(int days) {
    return '剩 $days 天';
  }

  @override
  String get assetCompositionByType => '按類型';

  @override
  String get assetCompositionByGroup => '按分組';

  @override
  String assetCompositionOtherCount(int count) {
    return '其他 ($count項)';
  }

  @override
  String assetCompositionGroupCount(int count) {
    return '$count 大分組';
  }

  @override
  String aiTaskHomeBannerPendingWithAnomaly(int anomalyCount) {
    return '另有 $anomalyCount 項辨識異常 · 點擊核對';
  }

  @override
  String aiTaskBadgePendingAndAnomaly(int pendingCount, int anomalyCount) {
    return '$pendingCount 待確認 · $anomalyCount 異常';
  }

  @override
  String get aiOnDeviceTestStatusPassed => '測試通過';

  @override
  String get aiOnDeviceTestStatusFailed => '測試失敗';

  @override
  String get aiOnDeviceTestInputLabel => '測試輸入';

  @override
  String get aiOnDeviceTestOutputLabel => '模型輸出';

  @override
  String aiOnDeviceTestExpectedHint(String expected) {
    return '預期：$expected';
  }

  @override
  String aiOnDeviceSpeechTestInput(String sample) {
    return '內建中文範例音訊（$sample）';
  }

  @override
  String get aiOnDeviceVisionTestImageLabel => '224×224 純色測試圖';

  @override
  String get accountReconcileLedgerLabel => '記入帳本';

  @override
  String get accountReconcileCategoryLabel => '平帳分類';

  @override
  String get accountReconcileSelectCategory => '選擇平帳分類';

  @override
  String get aiSceneSectionTitle => '按場景選擇模型';

  @override
  String get aiSceneChat => 'AI 聊天';

  @override
  String get aiSceneTextBookkeeping => '文字記帳';

  @override
  String get aiSceneImageBookkeeping => '圖片記帳';

  @override
  String get aiSceneSpeechToText => '語音轉文字';

  @override
  String get aiRouteLocalTag => '本機';

  @override
  String get aiRouteCloudTag => '雲端';

  @override
  String get aiSpeechPipelineAllLocalNote => '語音轉寫後交給文字記帳模型，兩步都在本機完成。';

  @override
  String aiSpeechPipelineMixedNote(String speechTarget, String textTarget) {
    return '語音先用 $speechTarget 轉寫，再由 $textTarget 提取帳單。';
  }

  @override
  String get aiSettingsTaskCenterTitle => 'AI 任務中心';

  @override
  String get aiSettingsTaskCenterSubtitle => '查看記帳任務與對話進度';

  @override
  String aiSettingsTaskCenterActiveCount(int count) {
    return '有 $count 則對話需要查看';
  }

  @override
  String get aiSettingsProviderManageSubtitle => '檢索模型與測試連線';

  @override
  String aiSettingsProviderConfiguredCount(int count) {
    return '$count 個已設定';
  }

  @override
  String get aiScenePickerChatNote => '查帳需要工具呼叫能力。選擇本機模型時，回覆可能較慢。';

  @override
  String get aiScenePickerTextNote => '用於快捷文字記帳、通知與語音轉寫後的帳單提取。';

  @override
  String get aiScenePickerVisionNote => '用於相簿、拍照與截圖辨識。';

  @override
  String get aiScenePickerSpeechNote => '轉寫後的文字還會交給「文字記帳」提取帳單。';

  @override
  String get aiSceneManageProvidersAction => '管理服務商與模型';

  @override
  String get aiSceneModelCapLedgerTools => '可查帳';

  @override
  String get aiSceneModelCapThinking => '可調思考';

  @override
  String get aiSceneModelCapUnverified => '能力待檢測';

  @override
  String get aiSceneModelCapChatOnly => '僅對話，不可查帳';

  @override
  String aiSceneModelSelectedToast(String scene, String model) {
    return '$scene已選用 $model';
  }

  @override
  String aiSceneConsentTitle(String provider, String scene) {
    return '使用 $provider 處理$scene？';
  }

  @override
  String get aiSceneConsentChatBody => '將傳送你的問題與回答所需的帳本資料。資料由該服務商處理，可能產生費用。';

  @override
  String get aiSceneConsentTextBody => '將傳送待提取文字，包含語音轉寫後的內容。資料由該服務商處理，可能產生費用。';

  @override
  String get aiSceneConsentVisionBody => '將傳送用於辨識的圖片，圖片可能包含個人資訊。資料由該服務商處理，可能產生費用。';

  @override
  String get aiSceneConsentSpeechBody => '將傳送用於轉寫的錄音。資料由該服務商處理，可能產生費用。';

  @override
  String get aiSceneConsentIncludeHistoryTitle => '帶入已有對話';

  @override
  String get aiSceneConsentIncludeHistorySubtitle => '關閉時，從本則訊息開始新上下文';

  @override
  String get aiSceneConsentNoFallbackNote => '不會自動切換其他服務商。拒絕後保留原設定。';

  @override
  String get aiSceneConsentAgreeUse => '同意並使用';

  @override
  String get aiSceneConsentAllowOnce => '僅允許這次';

  @override
  String get aiProviderManageIntro => '一個服務商可以儲存多個模型，按場景分別使用。';

  @override
  String aiProviderConfiguredSection(int count) {
    return '已設定 · $count';
  }

  @override
  String get aiProviderBuiltInSection => '內建';

  @override
  String aiProviderModelsCount(int count) {
    return '$count 個模型';
  }

  @override
  String get aiProviderUnassigned => '未分配用途';

  @override
  String get aiProviderGoConfigure => '去設定';

  @override
  String get aiProviderAddAction => '新增服務商';

  @override
  String get aiProviderPostAddNote => '新增服務商後，需選擇用途才會用於聊天或記帳。';

  @override
  String get aiProviderHelpAction => '如何設定服務商';

  @override
  String get aiProviderHelpTitle => '如何設定服務商';

  @override
  String get aiProviderHelpStep1Title => '選擇服務商';

  @override
  String get aiProviderHelpStep1Body => '選擇現有範本，或填寫自建服務的介面位址。';

  @override
  String get aiProviderHelpStep2Title => '填寫金鑰';

  @override
  String get aiProviderHelpStep2Body => '從所選平台取得金鑰，確認位址後測試連線。';

  @override
  String get aiProviderHelpStep3Title => '檢索與測試模型';

  @override
  String get aiProviderHelpStep3Body => '按用途篩選，查帳請選支援工具呼叫的模型。';

  @override
  String get aiProviderHelpStep4Title => '選擇用途';

  @override
  String get aiProviderHelpStep4Body => '儲存後分別選擇聊天與三類記帳模型。';

  @override
  String get aiProviderHelpPrivacyNote => '連線測試不會傳送帳本資料。使用雲端模型前，請確認要傳送的內容。';

  @override
  String get aiProviderLegacyBannerTitle => '有一項舊設定無法使用';

  @override
  String get aiProviderLegacyBannerSubtitle => '已保留原設定，未傳送任何請求';

  @override
  String get aiProviderLegacyDialogTitle => '舊設定無法使用';

  @override
  String get aiProviderLegacyDialogBody => '此服務在目前版本中無法使用。原設定與聊天紀錄已保留，未發起請求，也不會自動切換服務商。';

  @override
  String get aiProviderLegacyChooseOther => '選擇其他模型';

  @override
  String get aiProviderLibraryTitle => '新增服務商';

  @override
  String get aiProviderLibrarySearchHint => '搜尋名稱，如千問、Kimi';

  @override
  String get aiProviderCustomName => '自訂服務商';

  @override
  String get aiProviderCustomSubtitle => '標準聊天介面或自建服務';

  @override
  String aiProviderPresetSection(int count) {
    return '內建範本 · $count';
  }

  @override
  String get aiProviderSectionDomestic => '國內服務商';

  @override
  String get aiProviderSectionInternational => '國際服務商';

  @override
  String get aiProviderAlreadyAdded => '已新增';

  @override
  String get aiProviderNoMatchTitle => '沒有找到符合的範本';

  @override
  String get aiProviderNoMatchSubtitle => '可以使用下方的自訂服務商';

  @override
  String get aiProviderTemplateNote => '範本預填介面位址，不包含金鑰或免費額度。';

  @override
  String get aiProviderTextModelHint => '輸入文字模型 ID';

  @override
  String get aiProviderVisionModelHint => '輸入圖片模型 ID';

  @override
  String get aiProviderSpeechModelHint => '輸入語音模型 ID';

  @override
  String get aiProviderTestConnection => '測試連線';

  @override
  String get aiProviderTestingConnection => '正在測試…';

  @override
  String get aiProviderConnectSuccess => '連線成功，可繼續檢索與測試模型。';

  @override
  String get aiProviderConnectFailed => '連線失敗，請檢查介面位址、金鑰或網路。';

  @override
  String get aiProviderSyntheticTestNote => '連線測試使用合成請求，可能產生少量費用，不會傳送帳本資料。';

  @override
  String get aiProviderSavedTitle => '已儲存至服務商管理';

  @override
  String aiProviderSavedSummary(int count) {
    return '已儲存 $count 個模型，尚未變更模型分配。';
  }

  @override
  String get aiProviderAssignLater => '暫不分配';

  @override
  String get aiProviderChooseUsage => '選擇用途';

  @override
  String get aiProviderInUseTitle => '此模型正在使用';

  @override
  String get aiProviderInUseBody => '請先到「AI 小助手」更換對應場景的模型。移除後不會自動將資料傳給其他服務商。';

  @override
  String aiProviderDeleteConfirmTitle(String name) {
    return '刪除 $name？';
  }

  @override
  String get aiProviderDeleteConfirmBody => '將移除這個服務商與已儲存的模型。原有對話紀錄會保留。';

  @override
  String get aiModelDiscoveryTitle => '檢索模型';

  @override
  String get aiModelDiscoveryEntrySubtitle => '取得清單或手填模型 ID';

  @override
  String aiModelDiscoverySelectedCount(int count) {
    return '$count 個已選';
  }

  @override
  String get aiModelDiscoverySearchHint => '搜尋名稱或模型 ID';

  @override
  String get aiModelFilterAll => '全部';

  @override
  String get aiModelFilterTools => '可查帳';

  @override
  String get aiModelFilterThinking => '可思考';

  @override
  String get aiModelFilterVision => '圖片';

  @override
  String get aiModelFilterSpeech => '語音';

  @override
  String get aiModelDiscoveryFetching => '正在取得模型…';

  @override
  String get aiModelDiscoveryFresh => '剛剛更新';

  @override
  String aiModelDiscoveryLastUpdated(String time) {
    return '上次更新 $time';
  }

  @override
  String get aiModelDiscoveryEndpointHint => '可手動輸入接入點 ID';

  @override
  String get aiModelDiscoveryCachedFallback => '仍可使用上次清單';

  @override
  String get aiModelDiscoveryRefresh => '重新整理';

  @override
  String get aiModelDiscoveryUnavailableNotice => '模型清單暫時無法使用。可以重試，或點右上角手動新增。';

  @override
  String get aiModelDiscoveryEmptyTitle => '沒有符合的模型';

  @override
  String get aiModelDiscoveryNote => '查帳需要工具呼叫能力。模型可見不代表目前金鑰可用，請測試後再選擇。';

  @override
  String get aiModelDiscoveryDone => '完成選擇';

  @override
  String aiModelDiscoveryDoneCount(int count) {
    return '完成選擇 · $count 個';
  }

  @override
  String get aiModelManualAddTitle => '手動新增模型';

  @override
  String get aiModelManualAddAction => '手動輸入模型 ID';

  @override
  String get aiModelManualIdLabel => '模型或接入點 ID';

  @override
  String get aiModelManualIdHint => '輸入完整 ID，例如 ep-…';

  @override
  String get aiModelManualTypeLabel => '模型類型';

  @override
  String get aiModelManualTypeText => '文字對話';

  @override
  String get aiModelManualTypeVision => '圖片辨識';

  @override
  String get aiModelManualTypeSpeech => '語音轉寫';

  @override
  String get aiModelManualNote => '用於未列出或私有部署的模型。新增後先測試能力，測試不會使用真實帳本。';

  @override
  String get aiModelManualSubmit => '加入已選';

  @override
  String get aiModelManualInvalidId => '請輸入有效的模型 ID';

  @override
  String get aiModelDiagTitle => '模型測試';

  @override
  String get aiModelDiagRunning => '正在傳送合成請求…';

  @override
  String get aiModelDiagText => '文字請求';

  @override
  String get aiModelDiagStream => '串流回覆';

  @override
  String get aiModelDiagTools => '帳本工具呼叫';

  @override
  String get aiModelDiagThinking => '模型思考';

  @override
  String get aiModelDiagVision => '圖片辨識';

  @override
  String get aiModelDiagSpeech => '語音辨識';

  @override
  String get aiModelDiagPass => '通過';

  @override
  String get aiModelDiagUnverified => '未驗證';

  @override
  String get aiModelDiagUnavailable => '不可用';

  @override
  String aiModelDiagLatency(String seconds) {
    return '收到首段文字用時 $seconds 秒';
  }

  @override
  String get aiModelDiagNoToolsNotice => '未確認工具能力。一般對話可用，查帳前需驗證。';

  @override
  String get aiModelDiagNote => '測試僅傳送合成資料，實際回應速度取決於網路與模型。';

  @override
  String get aiModelDiagRetest => '重新測試';

  @override
  String get aiModelTagChatOnly => '僅文字';

  @override
  String get aiModelTagPending => '待驗證';

  @override
  String get aiModelTagInUseTest => '使用中 · 點擊測試';

  @override
  String get aiModelTagClickTest => '點擊測試能力';

  @override
  String get aiChatSettingsTitle => '聊天設定';

  @override
  String get aiChatDefaultModelSection => '預設聊天模型';

  @override
  String get aiChatLocalSlowSubtitle => '本機處理，回應可能較慢';

  @override
  String get aiChatCanCallTools => '可呼叫帳本工具';

  @override
  String get aiChatOnlyPlainChat => '僅支援一般對話';

  @override
  String get aiThinkingTitle => '模型思考';

  @override
  String get aiThinkingOff => '關閉';

  @override
  String get aiThinkingFollowModel => '跟隨模型';

  @override
  String get aiThinkingOn => '開啟';

  @override
  String get aiThinkingFastLabel => '快速';

  @override
  String get aiThinkingModelDefaultLabel => '模型預設';

  @override
  String get aiThinkingActiveLabel => '思考';

  @override
  String get aiThinkingNotAdjustable => '不可調';

  @override
  String get aiThinkingUnsupportedSubtitle => '此模型暫不支援調整';

  @override
  String get aiThinkingFixedOnSubtitle => '此模型固定開啟思考，無法關閉';

  @override
  String get aiThinkingOffSubtitle => '日常查帳優先回應速度';

  @override
  String get aiThinkingOnSubtitle => '複雜問題可能需要更多時間';

  @override
  String get aiThinkingOffDesc => '關閉額外推理，適合日常記帳與簡單查帳。';

  @override
  String get aiThinkingFollowDesc => '使用服務商的預設設定，可能會開啟思考。';

  @override
  String get aiThinkingOnDesc => '更適合複雜回顧，可能增加等待時間與費用。';

  @override
  String get aiThinkingDepthNote => '只調整模型的推理方式，助手可以查詢幾輪帳由執行深度控制。';

  @override
  String get aiThinkingEffortTitle => '思考強度';

  @override
  String get aiThinkingEffortSubtitle => '僅對開啟思考的請求生效';

  @override
  String get aiThinkingEffortLow => '低';

  @override
  String get aiThinkingEffortHigh => '高';

  @override
  String get aiThinkingEffortMax => '最高';

  @override
  String get aiThinkingBookkeepingTitle => '文字記帳思考模式';

  @override
  String get aiThinkingBookkeepingSubtitle => '快捷文字、通知與語音轉寫後的帳單提取';

  @override
  String get aiChatOnceTip => '在輸入框上方可以臨時切換模型與思考模式，只影響下一則訊息。';

  @override
  String get aiChatOnceTitle => '僅下一則訊息';

  @override
  String get aiChatOnceNote => '傳送後恢復預設設定，記帳模型保持不變。';

  @override
  String get aiChatOncePrefix => '僅本次 · ';

  @override
  String get aiChatOnceApply => '僅本次使用';

  @override
  String get aiChatOnceReset => '恢復預設';

  @override
  String get aiChatOnceSettingsLabel => '本次設定';

  @override
  String get aiChatSpeedBannerText => '本機回覆可能較慢，可單獨更換聊天模型。';

  @override
  String get aiChatSpeedBannerAction => '去設定';

  @override
  String get aiContextWindowTitle => '帶入的歷史對話';

  @override
  String get aiContextWindowSubtitle => '控制隨問題傳送的歷史訊息';

  @override
  String get aiContextWindowNote => '僅控制對話歷史，不刪除本機訊息。自動模式會壓縮較長的歷史。';

  @override
  String get aiContextWindowOnlyCurrent => '僅本則';

  @override
  String get aiContextWindowLast3 => '最近 3 輪';

  @override
  String get aiContextWindowLast6 => '最近 6 輪';

  @override
  String get aiContextWindowAuto => '自動';

  @override
  String get aiGenOptionsTitle => '生成選項';

  @override
  String get aiGenOptionsSubtitle => '串流輸出、回覆長度與逾時';

  @override
  String get aiGenOptionsNote => '只影響之後的聊天回覆。模型不支援的參數會自動隱藏。';

  @override
  String get aiGenStreamTitle => '串流輸出';

  @override
  String get aiGenStreamSubtitle => '支援時邊生成邊顯示';

  @override
  String get aiGenMaxTokensTitle => '最終回覆上限 · Token';

  @override
  String get aiGenTimeoutTitle => '等待回應逾時';

  @override
  String aiGenTimeoutSeconds(int seconds) {
    return '$seconds 秒';
  }

  @override
  String get aiGenTimeoutNote => '長時間思考與本機推理更適合自動逾時。設定過短可能導致回答中斷。';

  @override
  String get aiChatBookkeepingScopeNote => '聊天中發出的記帳指令也會交給聊天模型。快捷記帳單獨設定。';

  @override
  String get aiChatRunBackgroundHint => '離開聊天後仍會繼續，完成後可回到這裡查看。';

  @override
  String get aiChatRunBackHome => '先返回首頁';

  @override
  String get aiChatRunViewTasks => '查看任務';

  @override
  String get aiChatRunReturnToChat => '回到對話';

  @override
  String get aiChatRunGoConfirm => '去確認';

  @override
  String get aiChatRunViewAnswer => '查看回答';

  @override
  String get aiChatRunStopAction => '停止生成';

  @override
  String get aiChatRunRetryAction => '重新生成';

  @override
  String get aiChatRunStatusRunning => '正在生成回答';

  @override
  String get aiChatRunStatusDone => '回答已完成';

  @override
  String get aiChatRunStatusWait => '有一筆記帳待確認';

  @override
  String get aiChatRunStatusStopped => '已停止回答';

  @override
  String get aiChatRunStatusInterrupted => '回答中斷，可重新生成';

  @override
  String get aiChatRunStatusFailed => '回答失敗，可重新生成';

  @override
  String get aiChatRunStoppedNotice => '已停止，保留了收到的內容。';

  @override
  String get aiChatRunInterruptedNotice => '任務已中斷。已保留問題與部分回答，不會自動重送。';

  @override
  String get aiChatRunWriteWaitNote => '離開後將保留待確認狀態，不會自動入帳。';

  @override
  String get aiChatRunOsKillNote => '若應用程式被系統暫停或終止，未完成的回答會標記為中斷。';

  @override
  String get aiChatRunClearActiveConfirm => '目前對話有正在進行的回答，清空將會停止任務。確定繼續嗎？';

  @override
  String aiChatRunPrivacySummary(String ledger) {
    return 'AI 助手 · $ledger';
  }

  @override
  String get annualSpecialBadge => '跨年特別企劃';

  @override
  String get annualSpecialReplayBadge => '3D 星軌回放';

  @override
  String annualSpecialHeadline(int year) {
    return '開啟 $year 沉浸式三維年度旅程';
  }

  @override
  String get annualSpecialSubtitle => '帶配樂回顧全年星軌，可儲存專屬年度星圖';

  @override
  String get annualSpecialAction => '開啟';

  @override
  String get annualReportPreferences => '年度帳單偏好';

  @override
  String get categoryChildTitle => '新增子分類';

  @override
  String categoryAddUnder(String name) {
    return '為「$name」新增子分類';
  }

  @override
  String categoryChildCount(int count) {
    return '$count 個子分類';
  }

  @override
  String categoryQuickExisting(String path) {
    return '已有分類  $path';
  }

  @override
  String get categoryQuickChanged => '分類或使用情況已變更，請重新檢查。';

  @override
  String get categoryMoveExisting => '移入已有分類';

  @override
  String get categoryMoveOut => '移出，獨立使用';

  @override
  String get categoryMoveTitle => '調整分類歸屬';

  @override
  String get categoryMoveHint => '帳單仍關聯原分類。歷史分組和預算用量可能改變。';

  @override
  String get categoryMoveBlocked => '請先處理子分類、預算、週期帳單或待確認草稿。';

  @override
  String get categoryActionScope => '所有個人帳本 · 僅直屬帳單，不含子分類';

  @override
  String get categoryHistoryPick => '在目前帳本中選擇帳單';

  @override
  String get categoryHistoryAll => '移轉全部直屬帳單';

  @override
  String get categoryClearScope => '僅目前收支類型，已檢查所有個人帳本。勾選父分類會同時勾選其子分類。';

  @override
  String get categoryProtected => '受保護 · 預算、週期帳單或待確認草稿';

  @override
  String get categoryPendingDraft => '待確認草稿';

  @override
  String get categoryImportPreview => '確認分類變更';

  @override
  String get categoryPreviewSkip => '保留已有';

  @override
  String get categoryPreviewAdd => '將新增';

  @override
  String categoryChildSortTitle(String name) {
    return '$name · 子分類排序';
  }

  @override
  String categorySortHint(String mode) {
    return '記帳頁使用「$mode」，切換到「自訂」後生效。';
  }

  @override
  String get categoryOrderSaveError => '儲存失敗，已保留本次調整。請重試。';

  @override
  String get categoryOrderRetry => '重新儲存';

  @override
  String get categorySortUp => '上移';

  @override
  String get categorySortDown => '下移';

  @override
  String get tagSearchHint => '搜尋標籤';

  @override
  String tagRuleCount(int count) {
    return '$count 個週期';
  }

  @override
  String get tagPinned => '置頂';

  @override
  String get tagPin => '置頂標籤';

  @override
  String get tagUnpin => '取消置頂';

  @override
  String get tagClearSearch => '清除搜尋';

  @override
  String get tagMatchAny => '任一';

  @override
  String get tagMatchAll => '全部符合';

  @override
  String get tagUntagged => '無標籤';

  @override
  String get tagAppend => '新增標籤';

  @override
  String get tagRemove => '移除';

  @override
  String get tagReplace => '全部取代';

  @override
  String get tagClearAll => '清空標籤';

  @override
  String get tagChanged => '標籤或關聯已變更，請重新核對。';

  @override
  String get tagUpgrade => '請先升級 BeeCount Cloud 並完成同步。';

  @override
  String get tagMerge => '合併標籤';

  @override
  String get tagRules => '週期使用中';

  @override
  String get tagUnused => '本機未用';

  @override
  String get tagSortTitle => '標籤排序';

  @override
  String get tagSortAndPin => '排序與置頂';

  @override
  String get tagSortCustom => '自訂';

  @override
  String get tagSortName => '依名稱';

  @override
  String get tagSortCustomHint => '置頂優先，其餘使用自訂順序';

  @override
  String get tagSortFrequentHint => '使用次數多的排在前面';

  @override
  String get tagSortRecentHint => '目前帳本優先';

  @override
  String get tagSortNameHint => '依名稱排序';

  @override
  String get tagAdjustOrder => '調整標籤順序';

  @override
  String get tagManagePins => '管理置頂';

  @override
  String get tagMergeInto => '合併到其他標籤';

  @override
  String get tagCustom => '自訂順序';

  @override
  String get tagFrequent => '使用次數';

  @override
  String get tagRecent => '最近使用';

  @override
  String get tagImpact => '涉及帳本與週期規則';

  @override
  String get tagDuplicates => '重複關聯';

  @override
  String get tagPending => '待核對';

  @override
  String get tagRetryOnline => '無法核對雲端範圍，已保留操作。連線後請重新核對並確認。';

  @override
  String get tagKeep => '保留現有';

  @override
  String get tagPreview => '核對變更';

  @override
  String get tagPaused => '已暫停';

  @override
  String get tagActive => '執行中';

  @override
  String get tagLocalData => '本機';

  @override
  String get tagRemoveLinks => '將一併移除帳單和週期規則中的標籤，保留帳單和規則。';

  @override
  String get tagSwitch => '切換帳本將移除這些標籤';

  @override
  String get tagPickLedger => '請先切換到你管理的帳本';

  @override
  String get tagNoMatch => '沒有符合的標籤';

  @override
  String get tagServerData => '雲端';

  @override
  String get tagKeepCloud => '使用雲端版本';

  @override
  String get tagPendingOrder => '順序已在本機儲存，稍後同步。';
}
