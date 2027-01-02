import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get galleryBatchTitle => 'Multi-image billing';

  @override
  String gallerySelected(int total) {
    return 'Selected $total images';
  }

  @override
  String get galleryComplete => 'Bills saved';

  @override
  String get galleryResult => 'Batch results';

  @override
  String galleryRetryOne(int index) {
    return 'Retry image $index';
  }

  @override
  String get galleryRetrying => 'Retrying recognition';

  @override
  String galleryRetryDetail(int index) {
    return 'Image $index · Saved bills will not be duplicated';
  }

  @override
  String galleryProgress(int done, int total) {
    return 'Processed $done of $total images';
  }

  @override
  String gallerySummary(int success, int total, int bills) {
    return 'Recorded bills from $success of $total images. Saved $bills bills.';
  }

  @override
  String galleryImageIssue(int index, String issue) {
    return 'Image $index: $issue';
  }

  @override
  String get galleryRecognitionFailed => 'Recognition failed.';

  @override
  String get galleryAttachmentFailed => 'Bill saved, but the attachment could not be saved.';

  @override
  String get galleryRetry => 'Retry failed recognition';

  @override
  String agentQueryFlowCount(int count, String flow) {
    return '$flow · $count transactions';
  }

  @override
  String agentQueryOpenBills(String countLabel) {
    return 'View $countLabel';
  }

  @override
  String get agentQueryIncomeAndExpense => 'Income and expenses';

  @override
  String agentQueryTotalByDate(String date, String flow) {
    return '$flow this month through $date';
  }

  @override
  String get agentQueryBasis => 'Query details';

  @override
  String agentQueryReading(String scope) {
    return 'Checking $scope…';
  }

  @override
  String agentQueryThisMonthFlow(String flow) {
    return 'this month’s $flow';
  }

  @override
  String agentQueryReady(String countLabel) {
    return 'Checked $countLabel. Preparing your answer…';
  }

  @override
  String get agentQueryReadyPrivate => 'Results ready. Preparing your answer…';

  @override
  String agentQueryBasisRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get agentQueryStatsExcluded => 'Excludes internal transfers and bills excluded from statistics';

  @override
  String get agentQueryStatsIncluded => 'Includes bills marked as excluded from statistics. Internal transfers are excluded.';

  @override
  String get agentQueryRetained => 'The explanation was interrupted. Your checked results are available.';

  @override
  String get agentQueryResume => 'Continue explanation';

  @override
  String get agentQueryRetry => 'Retry query';

  @override
  String get agentQueryReadFailed => 'The ledger query did not finish';

  @override
  String get agentEvidenceScope => 'Query scope';

  @override
  String get agentEvidenceNextPage => 'Next page';

  @override
  String get agentEvidenceLedgerChanged => 'The active ledger has changed';

  @override
  String get agentEvidenceBills => 'View related bills';

  @override
  String agentEvidenceCount(int count) {
    return '$count matching transactions';
  }

  @override
  String get agentEvidenceFirstPage => 'Back to first page';

  @override
  String get agentEvidenceExcluded => 'What-if exclusions applied';

  @override
  String get agentDepthAuto => 'Automatic';

  @override
  String get agentDepthAutoDescription => 'Adjusts to your question. Multi-step reviews can use up to 8 rounds.';

  @override
  String get agentReceiptUnavailable => 'Some bills on this receipt have been removed from this ledger.';

  @override
  String get agentReceiptInterrupted => 'Your bills were saved. The rest of the reply was interrupted.';

  @override
  String get agentReceiptPartlySaved => 'Some entries could not be saved. Only the saved entries are shown.';

  @override
  String get agentQueryPartial => 'Some requested checks are still pending. You can continue from here.';

  @override
  String get agentMonthlyReview => 'Review this period';

  @override
  String get agentMonthlyReviewPrompt => 'Review the period shown in Insights. Compare income, expenses and categories with the previous comparable period, and explain the largest changes.';

  @override
  String get agentActivityPreparing => 'Preparing your answer…';

  @override
  String get agentActivityAwaitingModel => 'Waiting for the model…';

  @override
  String get agentActivityThinking => 'Model is thinking…';

  @override
  String get agentActivityGenerating => 'Composing the answer…';

  @override
  String agentExecutionCompletedSummary(int count) {
    return 'Completed $count operations';
  }

  @override
  String get agentExecutionFailedSummary => 'Some operations did not complete';

  @override
  String get agentActivityUnknownTool => 'Local operation';

  @override
  String get agentActivityOverview => 'Income and expense overview';

  @override
  String get agentActivityTrend => 'Spending trend';

  @override
  String get agentActivityCategories => 'Spending categories';

  @override
  String get agentActivityLeafCategories => 'Detailed categories';

  @override
  String agentActivityCategoryScope(String categories) {
    return 'Categories: $categories';
  }

  @override
  String agentActivityReturnedRows(int count) {
    return 'Returned $count transactions';
  }

  @override
  String agentActivityReturnedGroups(int count) {
    return 'Returned $count groups';
  }

  @override
  String get agentActivityTruncated => 'Only part of the results was returned';

  @override
  String get agentFollowUpRotate => 'Another set';

  @override
  String get agentScrollToLatest => 'Back to the latest message';

  @override
  String get agentSuggestionHealthTitle => 'Financial health';

  @override
  String get agentSuggestionHealthPrompt => 'Analyze this month\'s income, expenses, balance and savings rate, and list monthly spending for the last six months. Give financial health observations and suggestions based on tool results; explain any data limitations.';

  @override
  String get agentSuggestionSummaryTitle => 'Monthly spending summary';

  @override
  String get agentSuggestionSummaryPrompt => 'Summarize this month\'s spending, analyze the main top-level categories and their shares, and suggest ways to save. Use actual tool results and explain any data limitations.';

  @override
  String get agentSuggestionAnalysisTitle => 'Category analysis';

  @override
  String get agentSuggestionAnalysisPrompt => 'Analyze this month\'s top-level spending categories and shares, and suggest improvements. Do not judge spending as unreasonable from its share alone; explain any data limitations.';

  @override
  String get agentSuggestionBudgetTitle => 'Budget planning';

  @override
  String get agentSuggestionBudgetPrompt => 'Use this month\'s income, expenses and balance, top-level category spending shares, and monthly spending trend for the last six months to suggest next month\'s category budgets. Give advice only; do not create or modify budgets. Explain any data limitations.';

  @override
  String get agentSuggestionAnomalyTitle => 'Spending check';

  @override
  String get agentSuggestionAnomalyPrompt => 'Review transaction details and the income and expense overview for the last thirty days. Flag large or repeated transactions worth reviewing and explain the evidence. This is only a preliminary check of returned details, not a scan of all transactions; do not label normal purchases as abnormal.';

  @override
  String get agentSuggestionSavingTitle => 'Saving tips';

  @override
  String get agentSuggestionSavingPrompt => 'Analyze this month\'s top-level spending categories and shares and the monthly spending trend for the last six months. Offer three to five practical saving tips based on tool results, without inferring personal circumstances. Explain any data limitations.';

  @override
  String get agentFollowUpTitle => 'Explore further';

  @override
  String agentFollowUpRange(String start, String end) {
    return '$start to $end (end exclusive)';
  }

  @override
  String get agentFollowUpAllCategories => 'all spending categories';

  @override
  String get agentFollowUpCategoryTitle => 'View category shares';

  @override
  String agentFollowUpCategoryPrompt(String range) {
    return 'Show top-level spending category shares for $range.';
  }

  @override
  String get agentFollowUpTrendTitle => 'View spending trend';

  @override
  String agentFollowUpTrendPrompt(String category, String range) {
    return 'List monthly spending for $category during $range, without month-over-month or year-over-year comparison.';
  }

  @override
  String get agentFollowUpCompareTitle => 'Compare adjacent months';

  @override
  String agentFollowUpComparePrompt(String category, String range) {
    return 'List monthly spending for $category during $range, with month-over-month changes between adjacent months.';
  }

  @override
  String agentFollowUpLeafTitle(String category) {
    return 'Explore $category';
  }

  @override
  String agentFollowUpLeafPrompt(String category, String range) {
    return 'Show subcategory spending shares within the category “$category” for $range.';
  }

  @override
  String get agentFollowUpOverviewTitle => 'View income and expenses';

  @override
  String agentFollowUpOverviewPrompt(String range) {
    return 'Show total income, expenses and balance for $range.';
  }

  @override
  String get aiConsentTitle => 'Before using cloud AI';

  @override
  String get aiConsentBody => 'Cloud AI features need to send related data to the third-party AI provider you configure:\n\n• Who it goes to: by default Zhipu GLM (open.bigmodel.cn, operated by Zhipu); if you configure another third-party AI service, it goes to the provider you entered.\n• What is sent: the content you actively use for recognition/chat — receipt images, voice recordings, text you type, plus the category names, account names and relevant transaction records needed to complete recognition/analysis.\n• Purpose: only for bill recognition, bookkeeping and chats you initiate; BeeCount itself does not collect or store this data.\n\nThe data is processed by that third-party provider under its own privacy policy. By agreeing, you consent to the data sharing above.';

  @override
  String get aiConsentAgree => 'Agree';

  @override
  String get aboutPrivacyPolicy => 'Privacy Policy';

  @override
  String get aboutChangelog => 'Changelog';

  @override
  String get appTitle => 'Bee Accounting';

  @override
  String get tabHome => 'Home';

  @override
  String get tabInsights => 'Stats';

  @override
  String get tabAssets => 'Assets';

  @override
  String get tabRecord => 'Record';

  @override
  String get tabMine => 'Mine';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonSave => 'Save';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonMore => 'More';

  @override
  String get commonOk => 'OK';

  @override
  String get commonKnow => 'Got it';

  @override
  String get commonNo => 'No';

  @override
  String get commonEmpty => 'No data';

  @override
  String get commonError => 'Error';

  @override
  String get commonSuccess => 'Success';

  @override
  String get commonFailed => 'Failed';

  @override
  String get commonBack => 'Back';

  @override
  String get commonNext => 'Next';

  @override
  String get fabActionCamera => 'Camera';

  @override
  String get fabActionGallery => 'Gallery';

  @override
  String get fabActionVoice => 'Voice';

  @override
  String get fabActionVoiceDisabled => 'AI enabled & API Key required';

  @override
  String get voiceRecordingTitle => 'Voice Billing';

  @override
  String get voiceRecordingPreparing => 'Preparing...';

  @override
  String get voiceRecordingInProgress => 'Recording...';

  @override
  String get voiceRecordingPreview => 'Cloud transcription preview';

  @override
  String get voiceRecordingReleaseButton => 'Release';

  @override
  String get voiceRecordingHoldWaiting => 'Hold the button below to start recording';

  @override
  String get voiceRecordingHoldHint => 'Release to recognize speech';

  @override
  String get voiceRecordingProcessing => 'Recognizing...';

  @override
  String voiceRecordingDuration(int duration) {
    return 'Duration: ${duration}s';
  }

  @override
  String get voiceRecordingSuccess => 'Voice billing successful';

  @override
  String get voiceMicPermissionRestricted => 'Microphone access is restricted by device management policy';

  @override
  String get voiceRecordingNoLedger => 'No ledger found';

  @override
  String get voiceRecordingNoInfo => 'No billing information recognized';

  @override
  String get voiceRecordingPermissionDenied => 'Microphone permission required';

  @override
  String get voiceRecordingPermissionDeniedTitle => 'Microphone Permission Required';

  @override
  String get voiceRecordingPermissionDeniedMessage => 'Voice billing requires microphone permission. Please allow BeeCount to access the microphone in System Settings.';

  @override
  String voiceRecordingStartFailed(String error) {
    return 'Failed to start recording: $error';
  }

  @override
  String voiceRecordingFailed(String error) {
    return 'Recording failed: $error';
  }

  @override
  String voiceRecordingRecognizeFailed(String error) {
    return 'Recognition failed: $error';
  }

  @override
  String voiceRecordingNoInfoDetected(String text) {
    return 'Unable to extract bill info: $text';
  }

  @override
  String get voiceRecordingNoSpeech => 'No speech detected';

  @override
  String get voiceRecordingHoldToTalk => 'Hold to talk';

  @override
  String get voiceRecordingReleaseToFinish => 'Release to finish';

  @override
  String get voiceRecordingTooShort => 'Recording too short';

  @override
  String get voiceRecordingResultLabel => 'Recognition result:';

  @override
  String get voiceRecordingAutoHintSpoken => 'Pause when done to auto-recognize';

  @override
  String get voiceRecordingAutoHintWaiting => 'Please start speaking...';

  @override
  String get smartBillingVoiceTrigger => 'Voice trigger mode';

  @override
  String get voiceTriggerModeAuto => 'Auto-detect pause';

  @override
  String get voiceTriggerModeAutoDesc => 'Stops automatically after a pause; best for short entries';

  @override
  String get voiceTriggerModeHold => 'Hold to talk';

  @override
  String get voiceTriggerModeHoldDesc => 'Hold to record, release to stop; best for longer input';

  @override
  String get smartBillingVoiceSilenceTimeout => 'Pause to finish';

  @override
  String smartBillingVoiceSilenceTimeoutValue(String seconds) {
    return 'Auto-finish after a ${seconds}s pause';
  }

  @override
  String get commonPrevious => 'Previous';

  @override
  String get commonFinish => 'Finish';

  @override
  String get commonClose => 'Close';

  @override
  String get commonOther => 'Other';

  @override
  String get commonYesterday => 'Yesterday';

  @override
  String get commonSearch => 'Search';

  @override
  String get commonNoteHint => 'Note...';

  @override
  String get commonSettings => 'Settings';

  @override
  String get commonGoSettings => 'Go to Settings';

  @override
  String get commonLanguage => 'Language';

  @override
  String get commonCurrent => 'Current';

  @override
  String get commonTutorial => 'Tutorial';

  @override
  String get commonConfigure => 'Configure';

  @override
  String get commonPressAgainToExit => 'Press again to exit';

  @override
  String get commonWeekdayMonday => 'Monday';

  @override
  String get commonWeekdayTuesday => 'Tuesday';

  @override
  String get commonWeekdayWednesday => 'Wednesday';

  @override
  String get commonWeekdayThursday => 'Thursday';

  @override
  String get commonWeekdayFriday => 'Friday';

  @override
  String get commonWeekdaySaturday => 'Saturday';

  @override
  String get commonWeekdaySunday => 'Sunday';

  @override
  String get homeIncome => 'Income';

  @override
  String get homeExpense => 'Expense';

  @override
  String get homeBalance => 'Balance';

  @override
  String get homeNoRecords => 'No records yet';

  @override
  String get homeSelectDate => 'Select date';

  @override
  String get homeAppTitle => 'Bee Accounting';

  @override
  String get homeSearch => 'Search';

  @override
  String homeYear(int year) {
    return '$year';
  }

  @override
  String homeMonth(String month) {
    return '${month}M';
  }

  @override
  String get homeNoRecordsSubtext => 'Tap the plus button at the bottom to add a record';

  @override
  String get homeLastMonthReportSubtitle => 'View and share last month\'s report';

  @override
  String get homeLastMonthReportView => 'View';

  @override
  String homeAnnualReportReminder(int year) {
    return 'Your $year Annual Report is ready';
  }

  @override
  String get homeAnnualReportView => 'View';

  @override
  String get widgetTodayExpense => 'Today\'s Expense';

  @override
  String get widgetConsumptionRhythmTitle => 'Spending Rhythm';

  @override
  String get widgetConsumptionRhythmRange => 'Last 30 days';

  @override
  String get widgetConsumptionRhythmStable => 'Spending is steady';

  @override
  String get widgetConsumptionRhythmIncrease => 'Faster than last week';

  @override
  String get widgetConsumptionRhythmDecrease => 'Steadier than last week';

  @override
  String get widgetConsumptionRhythmEmpty => 'No spending in the last 30 days';

  @override
  String get widgetBeeTrailTitle => 'Record Bee Trail';

  @override
  String get widgetBeeTrailStreakSuffix => 'days';

  @override
  String get widgetBeeTrailCompletion => '28-day completion';

  @override
  String get widgetBeeTrailEmpty => 'Add a record to light the first cell';

  @override
  String get widgetTodayIncome => 'Today\'s Income';

  @override
  String get widgetMonthExpense => 'Month\'s Expense';

  @override
  String get widgetMonthIncome => 'Month\'s Income';

  @override
  String get widgetMonthSuffix => '';

  @override
  String get widgetToday => 'Today';

  @override
  String get widgetFrequentCategories => 'Frequent categories';

  @override
  String get widgetNoFrequentCategories => 'No frequent categories';

  @override
  String get widgetAccountBalances => 'Account balances';

  @override
  String get widgetSpendingShare => 'Share of spending';

  @override
  String get widgetAddExpense => 'Add expense';

  @override
  String get widgetQuickAddLabel => 'Add';

  @override
  String get widgetBudgetTotal => 'Total';

  @override
  String get widgetBudgetRemaining => 'Left';

  @override
  String get widgetNoBudget => 'No Budget';

  @override
  String get widgetNoTransactions => 'No Transactions';

  @override
  String get widgetRecentTransactions => 'Recent Transactions';

  @override
  String get widgetNoAccounts => 'No Accounts';

  @override
  String get searchTitle => 'Search';

  @override
  String get searchHint => 'Search notes, categories or amounts...';

  @override
  String get searchCategoryHint => 'Search category name...';

  @override
  String get searchCategoryFilter => 'Category Filter';

  @override
  String get searchMinAmount => 'Min amount';

  @override
  String get searchMaxAmount => 'Max amount';

  @override
  String get searchNoInput => 'Enter keywords to start searching';

  @override
  String get searchNoResults => 'No matching results found';

  @override
  String get searchBatchMode => 'Batch Operations';

  @override
  String searchBatchModeWithCount(Object selected, Object total) {
    return 'Batch Operations ($selected/$total)';
  }

  @override
  String get searchExitBatchMode => 'Exit Batch Mode';

  @override
  String get searchSelectAll => 'Select All';

  @override
  String get searchDeselectAll => 'Deselect All';

  @override
  String searchSelectedCount(Object count) {
    return '$count selected';
  }

  @override
  String get searchBatchSetNote => 'Set Note';

  @override
  String get searchBatchChangeCategory => 'Change Category';

  @override
  String get searchBatchDeleteConfirmTitle => 'Confirm Delete';

  @override
  String searchBatchDeleteConfirmMessage(int count) {
    return 'Are you sure you want to delete the selected $count transactions?\nThis action cannot be undone.';
  }

  @override
  String get searchBatchSetNoteTitle => 'Batch Set Note';

  @override
  String searchBatchSetNoteMessage(Object count) {
    return 'Set the same note for the selected $count transactions';
  }

  @override
  String get searchBatchSetNoteHint => 'Enter note content (leave empty to clear notes)';

  @override
  String searchBatchDeleteSuccess(int count) {
    return 'Successfully deleted $count transactions';
  }

  @override
  String searchBatchDeleteFailed(Object error) {
    return 'Delete failed: $error';
  }

  @override
  String searchBatchSetNoteSuccess(Object count) {
    return 'Successfully set note for $count transactions';
  }

  @override
  String searchBatchSetNoteFailed(Object error) {
    return 'Set note failed: $error';
  }

  @override
  String searchBatchChangeCategorySuccess(Object count) {
    return 'Successfully changed category for $count transactions';
  }

  @override
  String searchBatchChangeCategoryFailed(Object error) {
    return 'Change category failed: $error';
  }

  @override
  String searchResultsCount(int count) {
    return '$count results';
  }

  @override
  String get searchSummaryIncome => 'Income total';

  @override
  String get searchSummaryExpense => 'Expense total';

  @override
  String get searchFilterTitle => 'Filter';

  @override
  String get searchAmountFilter => 'Amount Filter';

  @override
  String get searchDateFilter => 'Date Filter';

  @override
  String get searchStartDate => 'Start Date';

  @override
  String get searchEndDate => 'End Date';

  @override
  String get searchNotSet => 'Not Set';

  @override
  String get searchClearFilter => 'Clear Filter';

  @override
  String get searchBatchCategoryTransferError => 'Selected transactions contain transfers, cannot change category';

  @override
  String get searchBatchCategoryTypeError => 'Selected transactions have different types, please select all income or all expense';

  @override
  String get searchDateStart => 'Start';

  @override
  String get searchDateEnd => 'End';

  @override
  String get analyticsMonth => 'Month';

  @override
  String get analyticsYear => 'Year';

  @override
  String get analyticsAll => 'All';

  @override
  String get analyticsCategoryRanking => 'Category Ranking';

  @override
  String get analyticsTotalAmount => 'Total';

  @override
  String get analyticsNoDataSubtext => 'Swipe left/right to switch periods, or tap button to toggle income/expense';

  @override
  String get analyticsSwipeHint => 'Swipe left/right to change period';

  @override
  String analyticsSwitchTo(String type) {
    return 'Switch to $type';
  }

  @override
  String get analyticsTipHeader => 'Tip: Top capsule can switch Month/Year/All';

  @override
  String get analyticsSwipeToSwitch => 'Swipe to switch';

  @override
  String get analyticsAllYears => 'All Years';

  @override
  String get analyticsToday => 'Today';

  @override
  String get splashAppName => 'Bee Accounting';

  @override
  String get splashSlogan => 'Record Every Drop';

  @override
  String get splashSecurityTitle => 'Open Source Data Security';

  @override
  String get splashSecurityFeature1 => '• Local data storage, complete privacy control';

  @override
  String get splashSecurityFeature2 => '• Open source code transparency, trustworthy security';

  @override
  String get splashSecurityFeature3 => '• Optional cloud sync, consistent data across devices';

  @override
  String get splashPreparingRecords => 'Getting your records ready';

  @override
  String get splashSecuritySummary => 'Local data · Open source';

  @override
  String get splashSecurityCaption => 'Optional cloud sync. Your data, your choice.';

  @override
  String get splashSecurityLocalTitle => 'Local storage';

  @override
  String get splashSecurityOpenTitle => 'Open source';

  @override
  String get splashSecuritySyncTitle => 'Optional cloud sync';

  @override
  String get splashSecurityFootnote => 'Start without an account. Cloud sync is optional.';

  @override
  String get splashInitializing => 'Initializing data...';

  @override
  String get ledgersTitle => 'Ledger Management';

  @override
  String get ledgersNew => 'New Ledger';

  @override
  String get ledgersClear => 'Clear Ledger';

  @override
  String ledgersClearMessage(Object name) {
    return 'Are you sure to clear all transactions in ledger \"$name\"? This action cannot be undone.\\nThe ledger will be kept, only transaction data will be deleted.';
  }

  @override
  String get ledgerDefaultName => 'Default Ledger';

  @override
  String get ledgersEdit => 'Edit Ledger';

  @override
  String get ledgersDelete => 'Delete Ledger';

  @override
  String get ledgersDeleteConfirm => 'Delete Ledger';

  @override
  String get ledgersDeleteMessage => 'Are you sure you want to delete this ledger and all its records? This action cannot be undone.\\nIf there is a backup in the cloud, it will also be deleted.';

  @override
  String get ledgersDeleted => 'Deleted';

  @override
  String get ledgersDeleteFailed => 'Delete Failed';

  @override
  String get ledgersClearTitle => 'Clear Ledger';

  @override
  String get ledgersClearSuccess => 'Ledger cleared';

  @override
  String get ledgersDeleteLocal => 'Delete Local Ledger Only';

  @override
  String get ledgersDeleteLocalTitle => 'Delete Local Ledger';

  @override
  String ledgersDeleteLocalMessage(Object name) {
    return 'Are you sure to delete local ledger \"$name\"?\\nCloud backup will be kept and you can restore it anytime.';
  }

  @override
  String get ledgersDeleteLocalSuccess => 'Local ledger deleted';

  @override
  String get ledgersName => 'Name';

  @override
  String get ledgersDefaultLedgerName => 'Default Ledger';

  @override
  String get ledgersCurrency => 'Currency';

  @override
  String get ledgersMonthStartDay => 'Month start day';

  @override
  String get ledgersMonthStartDayHint => 'Statistics and budgets use this day (1-28) as the start of each monthly period';

  @override
  String get ledgersMonthStartDayNatural => '1st (calendar month)';

  @override
  String ledgersMonthStartDayValue(int day) {
    return 'Day $day of each month';
  }

  @override
  String get ledgersSelectCurrency => 'Select Currency';

  @override
  String get ledgersSearchCurrency => 'Search: Chinese or code';

  @override
  String get ledgersCreate => 'Create';

  @override
  String get ledgersActions => 'Actions';

  @override
  String ledgersRecords(String count) {
    return 'Records: $count';
  }

  @override
  String ledgersBalance(String balance) {
    return 'Balance: $balance';
  }

  @override
  String get ledgerCardDownloadCloud => 'Download from Cloud';

  @override
  String get ledgersLocal => 'Local Ledgers';

  @override
  String get ledgersRemote => 'Cloud Ledgers';

  @override
  String get ledgersEmpty => 'No ledgers';

  @override
  String get ledgersRestoreAll => 'Restore All';

  @override
  String ledgersSwitched(String name) {
    return 'Switched to ledger \"$name\"';
  }

  @override
  String get ledgersDownloadTitle => 'Download Ledger';

  @override
  String ledgersDownloadMessage(String name) {
    return 'Confirm download ledger \"$name\" to local?';
  }

  @override
  String get ledgersDownloading => 'Downloading...';

  @override
  String ledgersDownloadSuccess(String name) {
    return 'Ledger \"$name\" downloaded successfully';
  }

  @override
  String get ledgersDownload => 'Download';

  @override
  String get ledgersDeleteRemote => 'Delete Cloud Ledger';

  @override
  String get ledgersDeleteRemoteConfirm => 'Delete Cloud Ledger';

  @override
  String ledgersDeleteRemoteMessage(String name) {
    return 'Confirm delete cloud ledger \"$name\"? This action cannot be undone.';
  }

  @override
  String get ledgersDeleting => 'Deleting...';

  @override
  String get ledgersDeleteRemoteSuccess => 'Cloud ledger deleted';

  @override
  String get ledgersCannotDeleteLastOne => 'Cannot delete the last ledger';

  @override
  String get ledgersRestoreAllTitle => 'Batch Restore';

  @override
  String ledgersRestoreAllMessage(int count) {
    return 'Confirm restore all cloud ledgers? Total $count.';
  }

  @override
  String get ledgersRestoring => 'Restoring...';

  @override
  String get ledgersRestoreComplete => 'Restore Complete';

  @override
  String ledgersRestoreResult(int success, int failed) {
    return 'Success: $success, Failed: $failed';
  }

  @override
  String get categoryTitle => 'Category Management';

  @override
  String get categoryIconGroupBasic => 'Basics';

  @override
  String get categoryIconGroupFoodDining => 'Food & Dining';

  @override
  String get categoryIconGroupTransportation => 'Transportation';

  @override
  String get categoryIconGroupShopping => 'Shopping';

  @override
  String get categoryIconGroupHomeLiving => 'Home & Living';

  @override
  String get categoryIconGroupCommunicationDevices => 'Communication & Devices';

  @override
  String get categoryIconGroupEntertainmentLeisure => 'Entertainment & Leisure';

  @override
  String get categoryIconGroupHealthMedical => 'Health & Medicine';

  @override
  String get categoryIconGroupEducationLearning => 'Education & Learning';

  @override
  String get categoryIconGroupPetsAnimals => 'Pets & Animals';

  @override
  String get categoryIconGroupClothingBeauty => 'Clothing & Beauty';

  @override
  String get categoryIconGroupOtherMiscellaneous => 'Other';

  @override
  String get categoryIconGroupWorkCareer => 'Work & Career';

  @override
  String get categoryIconGroupFinance => 'Finance';

  @override
  String get categoryIconGroupRewardsGifts => 'Rewards & Gifts';

  @override
  String get categoryIconGroupInvestmentReturns => 'Investment Returns';

  @override
  String get categoryIconGroupOtherIncome => 'Other Income';

  @override
  String get categoryGenerateDefault => 'Add missing defaults';

  @override
  String get categoryGenerateDefaultFlat => 'Level 1 categories';

  @override
  String get categoryGenerateDefaultHierarchical => 'Level 2 categories';

  @override
  String get categoryGenerateDefaultHint => 'Existing categories are kept. Default categories with matching names are skipped.';

  @override
  String categoryGenerateDefaultSuccess(int count) {
    return 'Generated $count default categories';
  }

  @override
  String get categoryGenerateDefaultNoChanges => 'Default categories already exist';

  @override
  String get categoryGenerateDefaultFailed => 'Could not generate default categories. Try again.';

  @override
  String get categoryNew => 'New Category';

  @override
  String get categoryExpense => 'Expense';

  @override
  String get categoryIncome => 'Income';

  @override
  String get categoryEmpty => 'No categories';

  @override
  String get categoryDefault => 'Default Category';

  @override
  String get categoryReorderTip => 'Drag the handle on the right to reorder categories';

  @override
  String categoryLoadFailed(String error) {
    return 'Load failed: $error';
  }

  @override
  String get iconPickerTitle => 'Select Icon';

  @override
  String get iconCategoryTransport => 'Transport';

  @override
  String get iconCategoryShopping => 'Shopping';

  @override
  String get iconCategoryEntertainment => 'Entertainment';

  @override
  String get iconCategoryLife => 'Life';

  @override
  String get iconCategoryHealth => 'Health';

  @override
  String get iconCategoryEducation => 'Education';

  @override
  String get iconCategoryWork => 'Work';

  @override
  String get iconCategoryFinance => 'Finance';

  @override
  String get iconCategoryReward => 'Reward';

  @override
  String get iconCategoryOther => 'Other';

  @override
  String get iconCategoryDining => 'Dining';

  @override
  String get importTitle => 'Import Bills';

  @override
  String get importBillType => 'Bill Type';

  @override
  String get importBillTypeGeneric => 'Generic CSV';

  @override
  String get importBillTypeAlipay => 'Alipay';

  @override
  String get importBillTypeWechat => 'WeChat';

  @override
  String get importChooseFile => 'Choose File';

  @override
  String get importNoFileSelected => 'No file selected';

  @override
  String get importHint => 'Tip: Please select a file to start importing (CSV/TSV/XLSX)';

  @override
  String get importReading => 'Reading file…';

  @override
  String get importPreparing => 'Preparing…';

  @override
  String importColumnNumber(Object number) {
    return 'Column $number';
  }

  @override
  String get importConfirmMapping => 'Confirm Mapping';

  @override
  String get importCategoryMapping => 'Category Mapping';

  @override
  String get importNoDataParsed => 'No data parsed. Please return to previous page to check CSV content or separator.';

  @override
  String get importFieldDate => 'Date';

  @override
  String get importFieldType => 'Type';

  @override
  String get importFieldAmount => 'Amount';

  @override
  String get importFieldCategory => 'Category';

  @override
  String get importFieldAccount => 'Account';

  @override
  String get importFieldNote => 'Note';

  @override
  String get importPreview => 'Data Preview';

  @override
  String importPreviewLimit(Object shown, Object total) {
    return 'Showing first $shown of $total records';
  }

  @override
  String get importCategoryNotSelected => 'Category not selected';

  @override
  String get importCategoryMappingDescription => 'Please select corresponding local categories for each category name:';

  @override
  String get importKeepOriginalName => 'Keep original name';

  @override
  String importProgress(Object fail, Object ok) {
    return 'Importing, success: $ok, failed: $fail';
  }

  @override
  String get importCancelImport => 'Cancel Import';

  @override
  String get importCompleteTitle => 'Import Complete';

  @override
  String get importSelectCategoryFirst => 'Please select category mapping first';

  @override
  String get importNextStep => 'Next Step';

  @override
  String get importPreviousStep => 'Previous Step';

  @override
  String get importStartImport => 'Start Import';

  @override
  String get importAutoDetect => 'Auto Detect';

  @override
  String get importInProgress => 'Import in Progress';

  @override
  String importProgressDetail(Object done, Object fail, Object ok, Object total) {
    return 'Imported $done / $total records, success $ok, failed $fail';
  }

  @override
  String get importBackgroundImport => 'Background Import';

  @override
  String get importCancelled => 'Import Cancelled';

  @override
  String importCompleted(Object cancelled, Object fail, Object ok) {
    return 'Import Completed$cancelled, success $ok, failed $fail';
  }

  @override
  String importSkippedNonTransactionTypes(int count) {
    return 'Skipped $count non-transaction records (debts, etc.)';
  }

  @override
  String importTransactionFailed(Object error) {
    return 'Import failed, all changes have been rolled back: $error';
  }

  @override
  String importFileOpenError(String error) {
    return 'Unable to open file picker: $error';
  }

  @override
  String get mineTitle => 'Mine';

  @override
  String get mineReminder => 'Reminder Settings';

  @override
  String get mineImport => 'Import Data';

  @override
  String get mineExport => 'Export Data';

  @override
  String get mineCloud => 'Cloud Service';

  @override
  String get mineUpdate => 'Check for Updates';

  @override
  String get mineLanguageSettings => 'Language';

  @override
  String get languageTitle => 'Language Settings';

  @override
  String get languageChinese => '中文';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSystemDefault => 'Follow System';

  @override
  String get deleteConfirmTitle => 'Delete Confirmation';

  @override
  String get deleteConfirmMessage => 'Are you sure you want to delete this record?';

  @override
  String get mineSlogan => 'Bee Accounting, Every Penny Counts';

  @override
  String get mineDisplayNameEditTitle => 'Set nickname';

  @override
  String get mineDisplayNameHint => 'Enter a nickname';

  @override
  String get mineDisplayNameSaved => 'Nickname updated';

  @override
  String get mineGreetingMorning => 'Good morning';

  @override
  String get mineGreetingNoon => 'Good noon';

  @override
  String get mineGreetingAfternoon => 'Good afternoon';

  @override
  String get mineGreetingEvening => 'Good evening';

  @override
  String get mineGreetingNight => 'Good night';

  @override
  String mineGreetingNamed(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get mineProfileEditTitle => 'Edit profile';

  @override
  String get headerSkinTitle => 'Skin';

  @override
  String get headerSkinSubtitle => 'Follows your theme color, layered over the header';

  @override
  String get headerSkinGroupBasic => 'Basic';

  @override
  String get headerSkinGroupAnniversary => 'Anniversary';

  @override
  String get headerSkinGroupGradient => 'Gradient';

  @override
  String get headerSkinGroupScene => 'Scenery';

  @override
  String get headerSkinGroupPattern => 'Patterns';

  @override
  String get headerSkinGroupGeometric => 'Geometric';

  @override
  String get headerSkinNone => 'Solid';

  @override
  String get headerSkinAnniversary => 'Constellation No.1';

  @override
  String get headerSkinAnnivCake => 'Birthday Cake';

  @override
  String get headerSkinTabAll => 'All';

  @override
  String get headerSkinTabAnimated => 'Animated';

  @override
  String get headerSkinTabStatic => 'Static';

  @override
  String get headerSkinAnimatedBadge => 'LIVE';

  @override
  String get headerSkinFixedPalette => 'Own palette';

  @override
  String personalizeLockedBySkin(String skin) {
    return 'The skin \"$skin\" comes with its own palette, so the theme color is set by the skin and can\'t be changed. Switch to another skin to get your color back.';
  }

  @override
  String get personalizeFixedSkinAction => 'Change skin';

  @override
  String get headerSkinAurora => 'Aurora';

  @override
  String get headerSkinMountains => 'Mountains';

  @override
  String get headerSkinBokeh => 'Bokeh';

  @override
  String get headerSkinWaves => 'Waves';

  @override
  String get headerSkinSunset => 'Sunset';

  @override
  String get headerSkinClouds => 'Clouds';

  @override
  String get headerSkinExample => 'Example';

  @override
  String get headerSkinHoneycomb => 'Honeycomb';

  @override
  String get headerSkinStarry => 'Starry';

  @override
  String get headerSkinStripes => 'Stripes';

  @override
  String get headerSkinSkyline => 'Skyline';

  @override
  String get headerSkinSakura => 'Sakura';

  @override
  String get headerSkinMeteor => 'Meteor';

  @override
  String get headerSkinMemphis => 'Memphis';

  @override
  String get headerSkinSilk => 'Silk';

  @override
  String get headerSkinBubbles => 'Bubbles';

  @override
  String get headerSkinGalaxy => 'Galaxy';

  @override
  String get headerSkinLowPoly => 'Low-poly';

  @override
  String get headerSkinPrism => 'Prism';

  @override
  String get headerSkinTerrazzo => 'Terrazzo';

  @override
  String get mineAvatarTitle => 'Avatar Settings';

  @override
  String get mineAvatarFromGallery => 'Choose from Gallery';

  @override
  String get mineAvatarFromCamera => 'Take Photo';

  @override
  String get mineAvatarDelete => 'Delete Avatar';

  @override
  String get annualInviteName => 'A Year in Orbit';

  @override
  String get annualInviteDay => 'You lit up 1 day';

  @override
  String annualInviteYear(String year) {
    return '$year in review';
  }

  @override
  String annualInviteDays(String days) {
    return 'You lit up $days days';
  }

  @override
  String annualInviteEntries(String entries) {
    return 'Your $entries entries became a sky full of stars.';
  }

  @override
  String get annualInviteShort => 'Every entry is a star';

  @override
  String get annualInviteOne => 'One entry worth remembering';

  @override
  String get annualInviteQuiet => 'Your star map is ready';

  @override
  String get annualInvitePrivacy => 'Amounts are hidden by default.';

  @override
  String annualInviteStart(String year) {
    return 'Explore my $year';
  }

  @override
  String get annualInviteMute => 'Turn off yearly reminders';

  @override
  String get annualInviteMuted => 'Yearly reminders are off';

  @override
  String get annualInviteSetting => 'Remind me when my yearly recap is ready';

  @override
  String get annualInviteUndo => 'Undo';

  @override
  String get annualInviteOpen => 'View';

  @override
  String get annualInviteClose => 'Dismiss this year’s reminder';

  @override
  String get annualInviteFailed => 'Couldn’t open your recap';

  @override
  String get annualInviteRetry => 'Try again';

  @override
  String get annualInviteReturn => 'Back';

  @override
  String get annualInviteWait => 'Lighting up your star map…';

  @override
  String get annualStoryTitle => '3D story';

  @override
  String get annualStoryFailed => 'Could not open the 3D story. Please try again.';

  @override
  String get annualReportTitle => 'Annual Report';

  @override
  String annualReportSubtitle(int year) {
    return 'Review your $year financial journey';
  }

  @override
  String get annualReportEntrySubtitle => 'Create your personalized annual report to share';

  @override
  String annualReportNoData(int year) {
    return 'No data for $year';
  }

  @override
  String get annualReportPage1Title => 'Annual Overview';

  @override
  String annualReportPage1Subtitle(int year) {
    return 'Your $year bookkeeping journey';
  }

  @override
  String get annualReportTotalDays => 'Days Tracked';

  @override
  String get annualReportTotalRecords => 'Total Records';

  @override
  String get annualReportTotalIncome => 'Total Income';

  @override
  String get annualReportTotalExpense => 'Total Expense';

  @override
  String get annualReportNetSavings => 'Net Savings';

  @override
  String get annualReportPage2Title => 'Expense Analysis';

  @override
  String get annualReportPage2Subtitle => 'Where your money went';

  @override
  String get annualReportPage3Title => 'Monthly Trends';

  @override
  String get annualReportPage3Subtitle => '12 months of income & expense';

  @override
  String get annualReportHighestMonth => 'Highest Spending Month';

  @override
  String get annualReportLowestMonth => 'Lowest Spending Month';

  @override
  String get annualReportPage4Title => 'Special Moments';

  @override
  String get annualReportPage4Subtitle => 'Memorable transactions';

  @override
  String get annualReportLargestExpense => 'Largest Expense';

  @override
  String get annualReportLargestIncome => 'Largest Income';

  @override
  String get annualReportFirstRecord => 'First Record';

  @override
  String get annualReportPage5Title => 'Achievements';

  @override
  String get annualReportPage5Subtitle => 'Your bookkeeping badges';

  @override
  String get annualReportAchievementConsistent => 'Consistent';

  @override
  String annualReportAchievementConsistentDesc(int days) {
    return 'Tracked for over $days days straight';
  }

  @override
  String get annualReportAchievementSaver => 'Saver';

  @override
  String get annualReportAchievementSaverDesc => 'Positive net savings this year';

  @override
  String get annualReportAchievementDetail => 'Detail-Oriented';

  @override
  String annualReportAchievementDetailDesc(int count) {
    return 'Over $count records tracked';
  }

  @override
  String get annualReportShareButton => 'Generate Share Poster';

  @override
  String get annualReportGenerating => 'Generating annual report...';

  @override
  String get annualReportSaveSuccess => 'Annual report poster saved';

  @override
  String get mineShareApp => 'Share App';

  @override
  String get mineShareWithFriends => 'Share BeeCount with friends';

  @override
  String get mineCopyPromoText => 'Copy Promo Text';

  @override
  String get mineCopyPromoSubtitle => 'Copy and share with friends';

  @override
  String get mineShareGenerating => 'Generating share poster...';

  @override
  String get sharePosterAppName => 'BeeCount';

  @override
  String get sharePosterSlogan => 'Smart Accounting, Beautiful Life';

  @override
  String get sharePosterFeature1 => 'Data Security·You Control';

  @override
  String get sharePosterFeature2 => 'Open Source·Auditable';

  @override
  String get sharePosterFeature3 => 'AI Smart·Photo & Voice';

  @override
  String get sharePosterFeature4 => 'Photo Accounting·Auto Recognition';

  @override
  String get sharePosterFeature5 => 'Multi Ledger·Dark Mode';

  @override
  String get sharePosterFeature6 => 'Self-Hosted Cloud·Free Forever';

  @override
  String get sharePosterScanText => 'Scan to visit open source project';

  @override
  String get appPromoTagOpenSource => 'Open Source';

  @override
  String get appPromoTagFree => 'Free';

  @override
  String get appPromoFooterText => 'Track every penny, trace every moment';

  @override
  String userProfileJourneyYears(int years) {
    return 'Bookkeeping Pro $years Years';
  }

  @override
  String get userProfileJourneyOneYear => 'One Year of Bookkeeping';

  @override
  String get userProfileJourneyHalfYear => 'Six Months Strong';

  @override
  String get userProfileJourneyThreeMonths => 'Three Months In';

  @override
  String get userProfileJourneyOneMonth => 'One Month Milestone';

  @override
  String get userProfileJourneyOneWeek => 'First Week Done';

  @override
  String get userProfileJourneyStart => 'Starting the Journey';

  @override
  String get userProfileDailyAverage => 'Daily Average';

  @override
  String get sharePosterSave => 'Save to Gallery';

  @override
  String get sharePosterShare => 'Share';

  @override
  String get sharePosterHideIncome => 'Hide Income';

  @override
  String get sharePosterShowIncome => 'Show Income';

  @override
  String get sharePosterSaveSuccess => 'Saved to gallery';

  @override
  String get shareGuidanceCopyText => 'Track my expenses with BeeCount - open source, free & ad-free! 🐝 Download: https://github.com/TNT-Likely/BeeCount';

  @override
  String get shareGuidanceCopied => 'Text copied';

  @override
  String get sharePosterSaveFailed => 'Failed to save';

  @override
  String get sharePosterPermissionDenied => 'Gallery permission denied, please enable in settings';

  @override
  String get sharePosterGenerating => 'Generating...';

  @override
  String get sharePosterGenerateFailed => 'Failed to generate poster, please try again';

  @override
  String get sharePosterNoLedger => 'Please select a ledger first';

  @override
  String get sharePosterYearTitle => 'My Annual Bookkeeping Report';

  @override
  String get sharePosterYearSubtitle => 'Record life with data, plan future with reason';

  @override
  String get sharePosterMonthTitle => 'Monthly Bill Report';

  @override
  String get sharePosterMonthSubtitle => 'Budget Wisely, Spend Rationally';

  @override
  String get sharePosterLedgerTitle => 'Ledger Statistics Report';

  @override
  String get sharePosterRecordDays => 'Record Days';

  @override
  String get sharePosterRecordCount => 'Record Count';

  @override
  String get sharePosterTotalExpense => 'Total Expense';

  @override
  String get sharePosterTotalIncome => 'Total Income';

  @override
  String get sharePosterYearBalance => 'Annual Balance';

  @override
  String get sharePosterYearDeficit => 'Annual Deficit';

  @override
  String get sharePosterMonthBalance => 'Monthly Balance';

  @override
  String get sharePosterBalance => 'Total Balance';

  @override
  String get sharePosterAvgMonthlyExpense => 'Avg. Monthly Expense';

  @override
  String get sharePosterAvgMonthlyIncome => 'Avg. Monthly Income';

  @override
  String get sharePosterAvgDailyExpense => 'Avg. Daily Expense';

  @override
  String get sharePosterMaxExpenseMonth => 'Highest Expense Month';

  @override
  String get sharePosterTopExpense => 'TOP 3 Expenses';

  @override
  String get sharePosterCompareLastMonth => 'vs Last Month';

  @override
  String get sharePosterIncreaseRate => 'Increase';

  @override
  String get sharePosterDecreaseRate => 'Decrease';

  @override
  String get sharePosterSavedMoneyTitle => 'Congrats! You saved this month';

  @override
  String get sharePosterLedgerName => 'Ledger Name';

  @override
  String get sharePosterUnitDay => 'days';

  @override
  String get sharePosterUnitCount => '';

  @override
  String get sharePosterUnitYuan => '';

  @override
  String userProfilePosterStartDate(String date) {
    return 'Bookkeeping since $date';
  }

  @override
  String get userProfilePosterRecordDays => 'Days';

  @override
  String get userProfilePosterDaysUnit => 'days';

  @override
  String get userProfilePosterRecordCount => 'Records';

  @override
  String get userProfilePosterCountUnit => '';

  @override
  String get userProfilePosterLedgerCount => 'Ledgers';

  @override
  String get userProfilePosterLedgerUnit => '';

  @override
  String get mineDaysCount => 'Days';

  @override
  String get mineTotalRecords => 'Records';

  @override
  String get mineCurrentBalance => 'Ledger balance';

  @override
  String get mineCloudService => 'Cloud Service';

  @override
  String get mineCloudServiceLoading => 'Loading...';

  @override
  String get mineCloudServiceOffline => 'Default Mode (Offline)';

  @override
  String get mineCloudServiceCustom => 'Custom Supabase';

  @override
  String get mineCloudServiceWebDAV => 'Custom Cloud Service (WebDAV)';

  @override
  String get mineSyncTitle => 'Sync';

  @override
  String get mineSyncNotLoggedIn => 'Not logged in';

  @override
  String get mineSyncNotConfigured => 'Cloud not configured';

  @override
  String get mineSyncNoRemote => 'No cloud data';

  @override
  String mineSyncInSync(Object count) {
    return 'Synced (local $count records)';
  }

  @override
  String get mineSyncInSyncSimple => 'Synced';

  @override
  String mineSyncLocalNewer(Object count) {
    return 'Local updated ($count records, upload recommended)';
  }

  @override
  String get mineSyncLocalNewerSimple => 'Local updated';

  @override
  String get mineSyncCloudNewer => 'Cloud updated (download to sync)';

  @override
  String get mineSyncCloudNewerSimple => 'Cloud updated';

  @override
  String get mineSyncDifferent => 'Local and cloud differ, download to compare';

  @override
  String get mineSyncError => 'Failed to get status';

  @override
  String get mineSyncDetailTitle => 'Sync Status Details';

  @override
  String mineSyncLocalRecords(Object count) {
    return 'Local records: $count';
  }

  @override
  String mineSyncCloudRecords(Object count) {
    return 'Cloud records: $count';
  }

  @override
  String mineSyncCloudLatest(Object time) {
    return 'Cloud latest record time: $time';
  }

  @override
  String mineSyncLocalFingerprint(Object fingerprint) {
    return 'Local fingerprint: $fingerprint';
  }

  @override
  String mineSyncCloudFingerprint(Object fingerprint) {
    return 'Cloud fingerprint: $fingerprint';
  }

  @override
  String mineSyncMessage(Object message) {
    return 'Message: $message';
  }

  @override
  String get mineUploadTitle => 'Upload';

  @override
  String get mineUploadNeedLogin => 'Login required';

  @override
  String get mineUploadNeedCloudService => 'Available in cloud service mode only';

  @override
  String get mineUploadInProgress => 'Uploading...';

  @override
  String get mineUploadRefreshing => 'Refreshing...';

  @override
  String get mineUploadSynced => 'Synced';

  @override
  String get mineUploadSuccess => 'Uploaded';

  @override
  String get mineUploadSuccessMessage => 'Current ledger synced to cloud';

  @override
  String get mineDownloadTitle => 'Download & Sync';

  @override
  String get mineDownloadNeedCloudService => 'Available in cloud service mode only';

  @override
  String get mineDownloadComplete => 'Sync Complete';

  @override
  String mineDownloadResult(Object inserted) {
    return 'New transactions: $inserted';
  }

  @override
  String get mineLoginTitle => 'Login';

  @override
  String get mineLoginSubtitle => 'Only needed for sync';

  @override
  String get cloudReloginTitle => 'Re-login';

  @override
  String get cloudReloginSuccess => 'Re-logged in';

  @override
  String get cloudReloginFailed => 'Re-login failed';

  @override
  String get mineLoggedInEmail => 'Logged in';

  @override
  String get mineLogoutSubtitle => 'Tap to logout';

  @override
  String get mineLogoutConfirmTitle => 'Logout';

  @override
  String get mineLogoutConfirmMessage => 'Are you sure you want to logout?\nYou won\'t be able to use cloud sync after logout.';

  @override
  String get mineLogoutButton => 'Logout';

  @override
  String get mineAutoSyncTitle => 'Auto sync ledger';

  @override
  String get mineAutoSyncSubtitle => 'Auto upload to cloud after recording';

  @override
  String get mineAutoSyncNeedLogin => 'Login required to enable';

  @override
  String get mineImportProgressTitle => 'Importing in background...';

  @override
  String mineImportProgressSubtitle(Object done, Object fail, Object ok, Object total) {
    return 'Progress: $done/$total, Success $ok, Failed $fail';
  }

  @override
  String get mineImportCompleteTitle => 'Import complete';

  @override
  String get mineCategoryManagement => 'Category Management';

  @override
  String get mineCategoryManagementSubtitle => 'Edit custom categories';

  @override
  String get mineCategoryMigration => 'Category Migration';

  @override
  String get mineCategoryMigrationSubtitle => 'Migrate category data to other categories';

  @override
  String get mineRecurringTransactions => 'Recurring Bills';

  @override
  String get mineRecurringTransactionsSubtitle => 'Manage recurring bills';

  @override
  String get mineReminderSettings => 'Reminder Settings';

  @override
  String get mineReminderSettingsSubtitle => 'Set daily recording reminders';

  @override
  String get minePersonalize => 'Personalization';

  @override
  String get mineDisplayScale => 'Display Scale';

  @override
  String get mineDisplayScaleSubtitle => 'Adjust text and UI element sizes';

  @override
  String get mineCheckUpdate => 'Check Update';

  @override
  String get mineCheckUpdateSubtitle => 'Checking for latest version';

  @override
  String get mineUpdateDownload => 'Download Update';

  @override
  String get mineFeedback => 'Feedback';

  @override
  String get mineFeedbackSubtitle => 'Report issues or suggestions';

  @override
  String get feedbackChooseType => 'Choose a feedback type';

  @override
  String get feedbackBug => 'Bug report';

  @override
  String get feedbackQuestion => 'Usage question';

  @override
  String get feedbackFeature => 'Feature request';

  @override
  String get feedbackBugHint => 'Report a crash, error, or unexpected result';

  @override
  String get feedbackQuestionHint => 'Ask how to use an existing feature';

  @override
  String get feedbackFeatureHint => 'Suggest a new feature or an improvement';

  @override
  String get mineHelp => 'Help';

  @override
  String get helpCenterOpenInBrowser => 'Open in browser';

  @override
  String get helpCenterLoadFailed => 'Failed to load. Please check your network.';

  @override
  String get helpCenterRetry => 'Retry';

  @override
  String get mineHelpSubtitle => 'View documentation and FAQ';

  @override
  String get mineSupportAuthor => 'Star the Project ⭐️';

  @override
  String mineSupportAuthorSubtitle(String count) {
    return 'Open source, $count stars';
  }

  @override
  String get githubStarGuideTitle => 'How to Star the Project';

  @override
  String get githubStarGuideContent => 'After tapping the button below to open GitHub, tap the area marked in the image to complete the Star';

  @override
  String get githubStarGuideButton => 'Go to GitHub';

  @override
  String get categoryEditTitle => 'Edit Category';

  @override
  String get categoryNewTitle => 'New Category';

  @override
  String get categoryDetailTooltip => 'Category Details';

  @override
  String get categoryMigrationTooltip => 'Category Migration';

  @override
  String get categoryMigrationTitle => 'Category Migration';

  @override
  String get categoryMigrationDescription => 'Category Migration Instructions';

  @override
  String get categoryMigrationDescriptionContent => '• Move direct entries from all personal ledgers.\n• Subcategories and their entries stay in place.\n• Review the counts by ledger. This cannot be undone.';

  @override
  String get categoryMigrationTypeLabel => 'Select Type';

  @override
  String get categoryMigrationFromLabel => 'From Category';

  @override
  String get categoryMigrationFromHint => 'Select category to migrate from';

  @override
  String get categoryMigrationToLabel => 'To Category';

  @override
  String get categoryMigrationToHint => 'Select target category';

  @override
  String get categoryMigrationToHintFirst => 'Please select source category first';

  @override
  String get categoryMigrationStartButton => 'Start Migration';

  @override
  String get categoryMigrationCannotTitle => 'Cannot Migrate';

  @override
  String get categoryMigrationCannotMessage => 'Selected categories cannot be migrated, please check category status.';

  @override
  String get categoryExpenseType => 'Expense Category';

  @override
  String get categoryIncomeType => 'Income Category';

  @override
  String get categoryDefaultTitle => 'Default Category';

  @override
  String get categoryNameLabel => 'Category Name';

  @override
  String get categoryNameHint => 'Enter category name';

  @override
  String get categoryNameRequired => 'Please enter category name';

  @override
  String get categoryNameTooLong => 'Category name cannot exceed 10 characters';

  @override
  String get categoryNameDuplicate => 'Category name already exists';

  @override
  String get categoryIconLabel => 'Category Icon';

  @override
  String get categoryCustomIconTitle => 'Custom Icon';

  @override
  String get categoryCustomIconTapToSelect => 'Tap to select image';

  @override
  String get categoryCustomIconTapToChange => 'Tap to change image';

  @override
  String get categoryCustomIconError => 'Error selecting image';

  @override
  String get categoryCustomIconRequired => 'Please select a custom icon image';

  @override
  String get categoryCustomIconCrop => 'Crop Icon';

  @override
  String get categoryDangerousOperations => 'Dangerous Operations';

  @override
  String get categoryDeleteTitle => 'Delete Category';

  @override
  String get categoryDeleteSubtitle => 'Cannot be recovered after deletion';

  @override
  String get categorySaveError => 'Save failed';

  @override
  String categoryUpdated(Object name) {
    return 'Category \"$name\" updated';
  }

  @override
  String categoryCreated(Object name) {
    return 'Category \"$name\" created';
  }

  @override
  String get categoryCannotDelete => 'Cannot delete';

  @override
  String categoryCannotDeleteMessage(int count) {
    return 'This category has $count transaction records. Please handle them first.';
  }

  @override
  String get categoryShare => 'Share Categories';

  @override
  String get categoryImport => 'Import Categories';

  @override
  String get categoryClearUnused => 'Review unused categories';

  @override
  String get categoryClearUnusedTitle => 'Review unused categories';

  @override
  String categoryClearUnusedMessage(int count) {
    return 'Are you sure you want to delete $count unused categories? This action cannot be undone.';
  }

  @override
  String get categoryClearUnusedListTitle => 'Categories to be deleted:';

  @override
  String get categoryClearUnusedEmpty => 'No unused categories';

  @override
  String categoryClearUnusedSuccess(int count) {
    return 'Deleted $count categories';
  }

  @override
  String get categoryClearUnusedFailed => 'Clear failed';

  @override
  String get categoryShareScopeTitle => 'Select Scope';

  @override
  String get categoryShareScopeExpense => 'Expense categories only';

  @override
  String get categoryShareScopeIncome => 'Income categories only';

  @override
  String get categoryShareScopeAll => 'All categories';

  @override
  String categoryShareSuccess(Object path) {
    return 'Saved to $path';
  }

  @override
  String get categoryShareSubject => 'BeeCount Category Configuration';

  @override
  String get categoryShareFailed => 'Share failed';

  @override
  String get categoryImportInvalidFile => 'Please select a category package file (.zip)';

  @override
  String get categoryImportModeTitle => 'Select Import Mode';

  @override
  String get categoryImportModeMerge => 'Merge';

  @override
  String get categoryImportModeMergeDesc => 'Keep existing, add new ones';

  @override
  String get categoryImportModeOverwrite => 'Overwrite';

  @override
  String get categoryImportModeOverwriteDesc => 'Review and remove unused categories for the types in this file';

  @override
  String get categoryImportSuccess => 'Import successful';

  @override
  String categoryImportSuccessDetail(int imported, int skipped, int icons) {
    return 'Imported $imported categories, skipped $skipped, imported $icons icons';
  }

  @override
  String get categoryImportFailed => 'Import failed';

  @override
  String get categoryDeleteConfirmTitle => 'Delete Category';

  @override
  String categoryDeleteConfirmMessage(Object name) {
    return 'Are you sure you want to delete category \"$name\"? This action cannot be undone.';
  }

  @override
  String get categoryDeleteError => 'Delete failed';

  @override
  String categoryDeleted(Object name) {
    return 'Category \"$name\" deleted';
  }

  @override
  String get categoryManageChildren => 'Manage';

  @override
  String get categorySubCategoryTitle => 'Subcategory';

  @override
  String get categorySubCategoryDescriptionEnabled => 'This category belongs to a parent category';

  @override
  String get categorySubCategoryDescriptionDisabled => 'This is an independent top-level category';

  @override
  String get categoryParentCategoryTitle => 'Parent Category';

  @override
  String get categoryParentCategoryHint => 'Please select parent category';

  @override
  String get categorySelectParentTitle => 'Select Parent Category';

  @override
  String categorySubCategoryCreated(Object name) {
    return 'Subcategory added: $name';
  }

  @override
  String get categoryParentRequired => 'Please select parent category';

  @override
  String get categoryParentRequiredTitle => 'Error';

  @override
  String get categoryExpenseList => 'Dining-Transport-Shopping-Entertainment-Home-Family-Communication-Utilities-Housing-Medical-Education-Pets-Sports-Digital-Travel-Alcohol & Tobacco-Baby Care-Beauty-Repair-Social-Learning-Car-Taxi-Subway-Delivery-Property-Parking-Donation-Give Gift-Tax-Beverage-Clothing-Snacks-Send Red Packet-Fruit-Game-Book-Lover-Decoration-Daily Goods-Lottery-Stock-Social Security-Express-Work';

  @override
  String get categoryIncomeList => 'Salary-Investment-Receive Red Packet-Bonus-Reimbursement-Part time-Receive Gift-Interest-Refund-Investment Income-Second hand-Social Benefit-Tax Refund-Provident Fund';

  @override
  String get categoryExpenseDining => 'Dining-Breakfast-Lunch-Dinner-Meituan Delivery-Ele.me Delivery-JD Delivery-Restaurant-Food';

  @override
  String get categoryExpenseSnacks => 'Snacks-Cookies-Chips-Candy-Chocolate-Nuts';

  @override
  String get categoryExpenseFruit => 'Fruit-Apple-Banana-Orange-Grape-Watermelon-Other Fruits';

  @override
  String get categoryExpenseBeverage => 'Beverage-Milk Tea-Coffee-Juice-Soda-Mineral Water';

  @override
  String get categoryExpensePastry => 'Pastry-Cake-Bread-Dessert-Baked Goods';

  @override
  String get categoryExpenseCooking => 'Cooking Ingredients-Vegetables-Meat-Seafood-Seasoning-Grain & Oil';

  @override
  String get categoryExpenseShopping => 'Shopping-Clothing-Shoes & Hats-Bags-Accessories-Daily Necessities';

  @override
  String get categoryExpensePets => 'Pets-Pet Food-Pet Supplies-Pet Medical-Pet Grooming';

  @override
  String get categoryExpenseTransport => 'Transport-Subway-Bus-Taxi-Ride hailing-Parking Fee-Fuel';

  @override
  String get categoryExpenseCar => 'Car-Car Maintenance-Car Repair-Car Insurance-Car Wash-Traffic Fine';

  @override
  String get categoryExpenseClothing => 'Apparel-Top-Pants-Dress-Shoes-Apparel Accessories';

  @override
  String get categoryExpenseDailyGoods => 'Daily Goods-Personal Care-Paper Products-Cleaning Supplies-Kitchen Supplies';

  @override
  String get categoryExpenseEducation => 'Education-Tuition-Training Fee-Books-Stationery-Office Supplies';

  @override
  String get categoryExpenseInvestLoss => 'Investment Loss-Stock Loss-Fund Loss-Other Investment Loss';

  @override
  String get categoryExpenseEntertainment => 'Entertainment-Movie-KTV-Amusement Park-Bar-Other Entertainment';

  @override
  String get categoryExpenseGame => 'Game-Game Top up-Game Equipment-Game Membership';

  @override
  String get categoryExpenseHealthProducts => 'Health Products-Vitamins-Health Food-Nutritional Supplements';

  @override
  String get categoryExpenseSubscription => 'Subscription-Video Membership-Music Membership-Cloud Storage-Other Subscription';

  @override
  String get categoryExpenseSports => 'Sports-Gym-Sports Equipment-Sports Course-Outdoor Activity';

  @override
  String get categoryExpenseHousing => 'Housing-Rent-Property Fee-Mortgage-Renovation';

  @override
  String get categoryExpenseHome => 'Home-Furniture-Appliances-Decorations-Bedding';

  @override
  String get categoryExpenseBeauty => 'Beauty-Skincare-Cosmetics-Beauty Salon-Nail Care';

  @override
  String get categoryIncomeSalary => 'Salary-Base Salary-Performance Bonus-Year end Bonus-Overtime Pay';

  @override
  String get categoryIncomeInvestment => 'Investment-Fund Earnings-Stock Dividend-Wealth Management-Other Wealth Management';

  @override
  String get categoryIncomeRedPacket => 'Red Packet-Holiday Red Packet-Birthday Red Packet-Return Gift';

  @override
  String get categoryIncomeBonus => 'Bonus-Annual Bonus-Quarterly Bonus-Project Bonus-Other Bonus';

  @override
  String get categoryIncomeReimbursement => 'Reimbursement-Travel Reimbursement-Meal Reimbursement-Other Reimbursement';

  @override
  String get categoryIncomePartTime => 'Part time-Part time Income-Side Income';

  @override
  String get categoryIncomeGift => 'Gift-Wedding Gift-Birthday Gift-Other Gift';

  @override
  String get categoryIncomeInterest => 'Interest-Bank Interest-Other Interest';

  @override
  String get categoryIncomeRefund => 'Refund-Shopping Refund-Service Refund-Other Refund';

  @override
  String get categoryIncomeInvestIncome => 'Investment Income-Stock Earnings-Fund Investment-Other Investment Income';

  @override
  String get categoryIncomeSecondHand => 'Second hand-Idle Items-Second hand Goods';

  @override
  String get categoryIncomeSocialBenefit => 'Social Benefit-Unemployment Insurance-Maternity Subsidy-Other Subsidy';

  @override
  String get categoryIncomeTaxRefund => 'Tax Refund-Individual Tax Refund-Other Tax Refund';

  @override
  String get categoryIncomeProvidentFund => 'Provident Fund-Provident Fund Withdrawal-Provident Fund Interest';

  @override
  String get personalizeTitle => 'Theme color';

  @override
  String get personalizeSubtitle => 'Pick or customize the app accent color';

  @override
  String get personalizeCustomColor => 'Choose custom color';

  @override
  String get personalizeCustomTitle => 'Custom';

  @override
  String personalizeHue(Object value) {
    return 'Hue ($value°)';
  }

  @override
  String personalizeSaturation(Object value) {
    return 'Saturation ($value%)';
  }

  @override
  String personalizeBrightness(Object value) {
    return 'Brightness ($value%)';
  }

  @override
  String get personalizeSelectColor => 'Select this color';

  @override
  String get appearanceThemeMode => 'Appearance';

  @override
  String get appearanceThemeModeSystem => 'Follow System';

  @override
  String get appearanceThemeModeLight => 'Light Mode';

  @override
  String get appearanceThemeModeDark => 'Dark Mode';

  @override
  String get appearanceDarkModePattern => 'Dark Mode Header Pattern';

  @override
  String get appearancePatternNone => 'None';

  @override
  String get appearancePatternIcons => 'Icon Tiling';

  @override
  String get appearancePatternParticles => 'Particles';

  @override
  String get appearancePatternHoneycomb => 'Honeycomb';

  @override
  String get appearanceAmountFormat => 'Balance Display Format';

  @override
  String get appearanceAmountFormatFull => 'Full Amount';

  @override
  String get appearanceAmountFormatFullDesc => 'Show full amount, e.g. 123,456.78';

  @override
  String get appearanceAmountFormatCompact => 'Compact';

  @override
  String get appearanceAmountFormatCompactDesc => 'Abbreviate large amounts, e.g. 12.3K (only affects account balance)';

  @override
  String get appearanceSkinAnimation => 'Skin Animation';

  @override
  String get appearanceSkinAnimationDesc => 'Turn off to freeze animated skins on a still frame and save power';

  @override
  String get appearanceShowTransactionTime => 'Show Transaction Time';

  @override
  String get appearanceShowTransactionTimeDesc => 'Display time in transaction list, allow time selection when editing';

  @override
  String get appearanceNoteDisplay => 'Note display';

  @override
  String get appearanceNoteDisplayCategory => 'Category first';

  @override
  String get appearanceNoteDisplayCategoryDesc => 'Show category, note in parentheses';

  @override
  String get appearanceNoteDisplayNote => 'Note first';

  @override
  String get appearanceNoteDisplayNoteDesc => 'Show note when present, else category';

  @override
  String get appearanceNoteHistory => 'Note history';

  @override
  String get appearanceNoteHistoryScope => 'Show';

  @override
  String get appearanceNoteHistoryScopeAllCategories => 'All categories';

  @override
  String get appearanceNoteHistoryScopeCurrentCategory => 'Current category';

  @override
  String get appearanceNoteHistorySort => 'Sort by';

  @override
  String get appearanceNoteHistorySortFrequency => 'Usage frequency';

  @override
  String get appearanceNoteHistorySortRecent => 'Most recent';

  @override
  String get appearanceNoteHistoryLimit => 'Display limit';

  @override
  String get appearanceNoteHistoryLimitHint => 'Enter a value from 1 to 100';

  @override
  String get appearanceNoteHistoryLimitInvalid => 'Enter an integer from 1 to 100';

  @override
  String get appearanceColorScheme => 'Income/Expense Color Scheme';

  @override
  String get appearanceColorSchemeOn => 'Red for income · Green for expense';

  @override
  String get appearanceColorSchemeOff => 'Red for expense · Green for income';

  @override
  String get appearanceColorSchemeOnDesc => 'Red represents income, green represents expense';

  @override
  String get appearanceColorSchemeOffDesc => 'Red represents expense, green represents income';

  @override
  String fontSettingsCurrentScale(Object scale) {
    return 'Current scale: x$scale';
  }

  @override
  String get fontSettingsPreview => 'Live Preview';

  @override
  String get fontSettingsPreviewText => 'Spent 23.50 on lunch today, record it;\nRecorded for 45 days this month, 320 entries;\nPersistence is victory!';

  @override
  String fontSettingsCurrentLevel(Object level, Object scale) {
    return 'Current level: $level (scale x$scale)';
  }

  @override
  String get fontSettingsQuickLevel => 'Quick Levels';

  @override
  String get fontSettingsCustomAdjust => 'Custom Adjustment';

  @override
  String get fontSettingsDescription => 'Note: This setting ensures consistent display at 1.0x across all devices, with device differences auto-compensated; adjust values for personalized scaling on this consistent base.';

  @override
  String get fontSettingsExtraSmall => 'Extra Small';

  @override
  String get fontSettingsVerySmall => 'Very Small';

  @override
  String get fontSettingsSmall => 'Small';

  @override
  String get fontSettingsStandard => 'Standard';

  @override
  String get fontSettingsLarge => 'Large';

  @override
  String get fontSettingsBig => 'Big';

  @override
  String get fontSettingsVeryBig => 'Very Big';

  @override
  String get fontSettingsExtraBig => 'Extra Big';

  @override
  String get fontSettingsMoreStyles => 'More Styles';

  @override
  String get fontSettingsPageTitle => 'Page Title';

  @override
  String get fontSettingsBlockTitle => 'Block Title';

  @override
  String get fontSettingsBodyExample => 'Body Text';

  @override
  String get fontSettingsLabelExample => 'Label Text';

  @override
  String get fontSettingsStrongNumber => 'Strong Number';

  @override
  String get fontSettingsListTitle => 'List Item Title';

  @override
  String get fontSettingsListSubtitle => 'Helper Text';

  @override
  String get fontSettingsScreenInfo => 'Screen Adaptation Info';

  @override
  String get fontSettingsScreenDensity => 'Screen Density';

  @override
  String get fontSettingsScreenWidth => 'Screen Width';

  @override
  String get fontSettingsDeviceScale => 'Device Scale';

  @override
  String get fontSettingsUserScale => 'User Scale';

  @override
  String get fontSettingsFinalScale => 'Final Scale';

  @override
  String get fontSettingsBaseDevice => 'Base Device';

  @override
  String get fontSettingsRecommendedScale => 'Recommended Scale';

  @override
  String get fontSettingsYes => 'Yes';

  @override
  String get fontSettingsNo => 'No';

  @override
  String get fontSettingsScaleExample => 'This box and spacing auto-scale based on device';

  @override
  String get fontSettingsPreciseAdjust => 'Precise Adjustment';

  @override
  String get fontSettingsResetTo1x => 'Reset to 1.0x';

  @override
  String get fontSettingsAdaptBase => 'Adapt to Base';

  @override
  String get reminderTitle => 'Recording Reminder';

  @override
  String get reminderSubtitle => 'Set daily recording reminder time';

  @override
  String get reminderDailyTitle => 'Daily Recording Reminder';

  @override
  String get reminderDailySubtitle => 'When enabled, will remind you to record at specified time';

  @override
  String get reminderDailyBody => 'Don\'t forget to record today\'s income and expenses 💰';

  @override
  String get reminderTimeTitle => 'Reminder Time';

  @override
  String get commonSelectTime => 'Select Time';

  @override
  String get reminderTestNotification => 'Send Test Notification';

  @override
  String get reminderTestSent => 'Test notification sent';

  @override
  String get reminderTestTitle => 'Test Notification';

  @override
  String get reminderTestBody => 'This is a test notification, tap to see the effect';

  @override
  String get reminderCheckBattery => 'Check Battery Optimization Status';

  @override
  String get reminderBatteryStatus => 'Battery Optimization Status';

  @override
  String reminderManufacturer(Object value) {
    return 'Manufacturer: $value';
  }

  @override
  String reminderModel(Object value) {
    return 'Model: $value';
  }

  @override
  String reminderAndroidVersion(Object value) {
    return 'Android Version: $value';
  }

  @override
  String get reminderBatteryIgnored => 'Battery optimization: Ignored ✅';

  @override
  String get reminderBatteryNotIgnored => 'Battery optimization: Not ignored ⚠️';

  @override
  String get reminderBatteryAdvice => 'Recommend disabling battery optimization for proper notifications';

  @override
  String get reminderCheckChannel => 'Check Notification Channel Settings';

  @override
  String get reminderChannelStatus => 'Notification Channel Status';

  @override
  String get reminderChannelEnabled => 'Channel enabled: Yes ✅';

  @override
  String get reminderChannelDisabled => 'Channel enabled: No ❌';

  @override
  String reminderChannelImportance(Object value) {
    return 'Importance: $value';
  }

  @override
  String get reminderChannelSoundOn => 'Sound: On 🔊';

  @override
  String get reminderChannelSoundOff => 'Sound: Off 🔇';

  @override
  String get reminderChannelVibrationOn => 'Vibration: On 📳';

  @override
  String get reminderChannelVibrationOff => 'Vibration: Off';

  @override
  String get reminderChannelDndBypass => 'Do Not Disturb: Can bypass';

  @override
  String get reminderChannelDndNoBypass => 'Do Not Disturb: Cannot bypass';

  @override
  String get reminderChannelAdvice => '⚠️ Recommended settings:';

  @override
  String get reminderChannelAdviceImportance => '• Importance: Urgent or High';

  @override
  String get reminderChannelAdviceSound => '• Enable sound and vibration';

  @override
  String get reminderChannelAdviceBanner => '• Allow banner notifications';

  @override
  String get reminderChannelAdviceXiaomi => '• Xiaomi phones need individual channel setup';

  @override
  String get reminderChannelGood => '✅ Notification channel well configured';

  @override
  String get reminderOpenAppSettings => 'Open App Settings';

  @override
  String get reminderAppSettingsMessage => 'Please allow notifications and disable battery optimization in settings';

  @override
  String get reminderDescription => 'Tip: When recording reminder is enabled, the system will send notifications at the specified time daily to remind you to record income and expenses.';

  @override
  String get reminderIOSInstructions => '🍎 iOS notification settings:\n• Settings > Notifications > Bee Accounting\n• Enable \"Allow Notifications\"\n• Set notification style: Banner or Alert\n• Enable sound and vibration\n\n⚠️ Important Note:\n• iOS local notifications depend on app process\n• Do not force quit app from task manager\n• Notifications work when app is in background or foreground\n• Force quitting will disable notifications\n\n💡 Usage Tips:\n• Simply press Home button to exit app\n• iOS will manage background apps automatically\n• Keep app in background to receive reminders';

  @override
  String get reminderAndroidInstructions => 'If notifications don\'t work properly, check:\n• App is allowed to send notifications\n• Disable battery optimization/power saving for app\n• Allow app to run in background and auto-start\n• Android 12+ needs exact alarm permission\n\n📱 Xiaomi phone special settings:\n• Settings > App Management > Bee Accounting > Notification Management\n• Tap \"Recording Reminder\" channel\n• Set importance to \"Urgent\" or \"High\"\n• Enable \"Banner notifications\", \"Sound\", \"Vibration\"\n• Security Center > App Management > Permissions > Auto-start\n\n🔒 Lock background methods:\n• Find Bee Accounting in recent tasks\n• Pull down app card to show lock icon\n• Tap lock icon to prevent cleanup';

  @override
  String get categoryDetailLoadFailed => 'Load failed';

  @override
  String get categoryDetailSummaryTitle => 'Category Summary';

  @override
  String get categoryDetailTotalCount => 'Total Count';

  @override
  String get categoryDetailTotalAmount => 'Total Amount';

  @override
  String get categoryDetailAverageAmount => 'Average Amount';

  @override
  String get categoryDetailSortTitle => 'Sort';

  @override
  String get categoryDetailSortTimeDesc => 'Time ↓';

  @override
  String get categoryDetailSortTimeAsc => 'Time ↑';

  @override
  String get categoryDetailSortAmountDesc => 'Amount ↓';

  @override
  String get categoryDetailSortAmountAsc => 'Amount ↑';

  @override
  String get categoryDetailNoTransactions => 'No transactions';

  @override
  String get categoryDetailNoTransactionsSubtext => 'No transactions in this category yet';

  @override
  String get categoryDetailDeleteFailed => 'Delete failed';

  @override
  String get categoryMigrationConfirmTitle => 'Confirm Migration';

  @override
  String categoryMigrationConfirmMessage(Object count, Object fromName, Object toName) {
    return 'Migrate $count transactions from \"$fromName\" to \"$toName\"?\n\nThis operation cannot be undone!';
  }

  @override
  String get categoryMigrationConfirmOk => 'Confirm Migration';

  @override
  String get categoryMigrationCompleteTitle => 'Migration Complete';

  @override
  String categoryMigrationCompleteMessage(Object count, Object fromName, Object toName) {
    return 'Successfully migrated $count transactions from \"$fromName\" to \"$toName\".';
  }

  @override
  String get categoryMigrationFailedTitle => 'Migration Failed';

  @override
  String categoryMigrationFailedMessage(Object error) {
    return 'Migration error: $error';
  }

  @override
  String categoryMigrationTransactionLabel(int count) {
    return '$count records';
  }

  @override
  String get mineImportCompleteAllSuccess => 'All Success';

  @override
  String get mineCheckUpdateDetecting => 'Checking update...';

  @override
  String get mineCheckUpdateSubtitleDetecting => 'Checking for latest version';

  @override
  String get mineUpdateDownloadTitle => 'Download Update';

  @override
  String get cloudTest => 'Test';

  @override
  String get cloudSwitched => 'Switched';

  @override
  String get cloudSwitchFailed => 'Switch failed';

  @override
  String get cloudSupabaseUrlLabel => 'Supabase URL';

  @override
  String get cloudSupabaseUrlHint => 'https://xxx.supabase.co';

  @override
  String get cloudAnonKeyLabel => 'Anon Key';

  @override
  String get cloudSelectServiceType => 'Select Cloud Service Type';

  @override
  String get cloudMultiDeviceWarningTitle => 'Multi-Device Tips';

  @override
  String get cloudMultiDeviceWarningMessage => 'Upload before switching devices, download on the new device before editing. Don\'t edit the same ledger on two devices at once. Tap for details →';

  @override
  String get cloudWebdavUrlLabel => 'WebDAV Server URL';

  @override
  String get cloudWebdavUrlHint => 'https://dav.jianguoyun.com/dav/';

  @override
  String get cloudWebdavUsernameLabel => 'Username';

  @override
  String get cloudWebdavPasswordLabel => 'Password';

  @override
  String get cloudWebdavPathHint => '/BeeCount';

  @override
  String get cloudS3EndpointLabel => 'Endpoint';

  @override
  String get cloudS3EndpointHint => 's3.amazonaws.com or custom endpoint';

  @override
  String get cloudS3RegionLabel => 'Region';

  @override
  String get cloudS3RegionHint => 'us-east-1 (leave blank for auto)';

  @override
  String get cloudS3AccessKeyLabel => 'Access Key';

  @override
  String get cloudS3AccessKeyHint => 'Your Access Key ID';

  @override
  String get cloudS3SecretKeyLabel => 'Secret Key';

  @override
  String get cloudS3SecretKeyHint => 'Your Secret Access Key';

  @override
  String get cloudS3BucketLabel => 'Bucket Name';

  @override
  String get cloudS3BucketHint => 'beecount-data';

  @override
  String get cloudS3UseSSLLabel => 'Use HTTPS';

  @override
  String get cloudS3PortLabel => 'Port (optional)';

  @override
  String get cloudS3PortHint => 'Leave blank for default';

  @override
  String get cloudSupabaseBucketLabel => 'Storage Bucket Name';

  @override
  String get cloudSupabaseBucketHint => 'Leave blank for default: beecount-backups';

  @override
  String get authRememberAccount => 'Remember account';

  @override
  String get authRememberAccountHint => 'Auto-fill on next login (Supabase only)';

  @override
  String get cloudConfigSaved => 'Configuration saved';

  @override
  String get cloudTestSuccess => 'Connection test successful!';

  @override
  String get cloudTestFailed => 'Connection test failed, please check if the configuration is correct.';

  @override
  String get cloudTestError => 'Test failed';

  @override
  String get authLogin => 'Login';

  @override
  String get authEmail => 'Email';

  @override
  String get authPassword => 'Password';

  @override
  String get authInvalidEmail => 'Please enter a valid email address';

  @override
  String get authNoAccountYet => 'No account yet? ';

  @override
  String get authViewRegisterGuide => 'See how to register';

  @override
  String get authErrorInvalidCredentials => 'Email or password is incorrect.';

  @override
  String get authErrorEmailNotConfirmed => 'Email not verified, please complete verification in your email before logging in.';

  @override
  String get authErrorRateLimit => 'Too many attempts, please try again later.';

  @override
  String get authErrorNetworkIssue => 'Network error, please check your connection and try again.';

  @override
  String get authErrorLoginFailed => 'Login failed, please try again later.';

  @override
  String get authErrorEmailInvalid => 'Email address is invalid, please check for spelling errors.';

  @override
  String get authErrorWeakPassword => 'Password is too simple, please include letters and numbers, at least 6 characters.';

  @override
  String get importSelectCsvFile => 'Please select a file to import (CSV/TSV/XLSX supported)';

  @override
  String get exportTitle => 'Export';

  @override
  String get exportDescription => 'Export transactions from the selected ledger to CSV.';

  @override
  String get exportDateRange => 'Time range';

  @override
  String get exportAllDates => 'All time';

  @override
  String get exportThisMonth => 'This month';

  @override
  String get exportLastMonth => 'Last month';

  @override
  String get exportCustomDates => 'Custom';

  @override
  String get exportCustomDateRangeTitle => 'Custom time range';

  @override
  String get exportCountingTransactions => 'Counting transactions…';

  @override
  String get exportRetryCount => 'Retry';

  @override
  String get exportCountFailed => 'Couldn’t count the transactions.';

  @override
  String get exportEmptyRange => 'There are no transactions in this period. The CSV will contain the header row.';

  @override
  String exportCountedButton(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Export $countString transactions',
      one: 'Export 1 transaction',
    );
    return '$_temp0';
  }

  @override
  String exportCountedShareButton(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Export & share $countString transactions',
      one: 'Export & share 1 transaction',
    );
    return '$_temp0';
  }

  @override
  String get exportButtonIOS => 'Export and Share';

  @override
  String get exportButtonAndroid => 'Export Data';

  @override
  String exportSavedTo(String path) {
    return 'Saved to: $path';
  }

  @override
  String get exportCsvHeaderType => 'Type';

  @override
  String get exportCsvHeaderCategory => 'Category';

  @override
  String get exportCsvHeaderSubCategory => 'Subcategory';

  @override
  String get exportCsvHeaderAmount => 'Amount';

  @override
  String get exportCsvHeaderAccount => 'Account';

  @override
  String get exportCsvHeaderFromAccount => 'From Account';

  @override
  String get exportCsvHeaderToAccount => 'To Account';

  @override
  String get exportCsvHeaderNote => 'Note';

  @override
  String get exportCsvHeaderTime => 'Time';

  @override
  String get exportCsvHeaderTags => 'Tags';

  @override
  String get exportCsvHeaderAttachments => 'Attachments';

  @override
  String get exportShareText => 'BeeCount Export File';

  @override
  String get exportSuccessTitle => 'Export Successful';

  @override
  String exportSuccessMessageIOS(String path) {
    return 'Saved and available in share history:\n$path';
  }

  @override
  String exportSuccessMessageAndroid(String path) {
    return 'Saved to:\n$path';
  }

  @override
  String get exportFailedTitle => 'Export Failed';

  @override
  String get exportTypeIncome => 'Income';

  @override
  String get exportTypeExpense => 'Expense';

  @override
  String get exportTypeTransfer => 'Transfer';

  @override
  String get personalizeThemeHoney => 'Bee Yellow';

  @override
  String get personalizeThemeOrange => 'Flame Orange';

  @override
  String get personalizeThemeGreen => 'Emerald Green';

  @override
  String get personalizeThemePurple => 'Purple Lotus';

  @override
  String get personalizeThemePink => 'Cherry Pink';

  @override
  String get personalizeThemeBlue => 'Sky Blue';

  @override
  String get personalizeThemeMint => 'Forest Moon';

  @override
  String get personalizeThemeSand => 'Sunset Dune';

  @override
  String get personalizeThemeLavender => 'Snow & Pine';

  @override
  String get personalizeThemeSky => 'Misty Wonderland';

  @override
  String get personalizeThemeWarmOrange => 'Warm Orange';

  @override
  String get personalizeThemeMintGreen => 'Mint Green';

  @override
  String get personalizeThemeRoseGold => 'Rose Gold';

  @override
  String get personalizeThemeDeepBlue => 'Deep Blue';

  @override
  String get personalizeThemeMapleRed => 'Maple Red';

  @override
  String get personalizeThemeEmerald => 'Emerald';

  @override
  String get personalizeThemeLavenderPurple => 'Lavender';

  @override
  String get personalizeThemeAmber => 'Amber';

  @override
  String get personalizeThemeRouge => 'Rouge Red';

  @override
  String get personalizeThemeIndigo => 'Indigo Blue';

  @override
  String get personalizeThemeOlive => 'Olive Green';

  @override
  String get personalizeThemeCoral => 'Coral Pink';

  @override
  String get personalizeThemeDarkGreen => 'Dark Green';

  @override
  String get personalizeThemeViolet => 'Violet';

  @override
  String get personalizeThemeSunset => 'Sunset Orange';

  @override
  String get personalizeThemePeacock => 'Peacock Blue';

  @override
  String get personalizeThemeLime => 'Lime Green';

  @override
  String get analyticsMonthlyAvg => 'Monthly Avg';

  @override
  String get analyticsDailyAvg => 'Daily Avg';

  @override
  String get analyticsOverallAvg => 'Overall Avg';

  @override
  String get analyticsTotalIncome => 'Total Income: ';

  @override
  String get analyticsTotalExpense => 'Total Expense: ';

  @override
  String get analyticsBalance => 'Balance: ';

  @override
  String analyticsAvgIncome(String avgLabel) {
    return '$avgLabel Income: ';
  }

  @override
  String analyticsAvgExpense(String avgLabel) {
    return '$avgLabel Expense: ';
  }

  @override
  String get analyticsExpense => 'Expense';

  @override
  String get analyticsIncome => 'Income';

  @override
  String analyticsTotal(String type) {
    return 'Total $type: ';
  }

  @override
  String analyticsAverage(String avgLabel) {
    return '$avgLabel: ';
  }

  @override
  String get updateCheckTitle => 'Check Update';

  @override
  String updateNewVersionTitle(String version) {
    return 'New Version $version Found';
  }

  @override
  String get updateNoApkFound => 'APK download link not found';

  @override
  String get updateAlreadyLatest => 'Already latest version';

  @override
  String get updateCheckFailed => 'Update check failed';

  @override
  String get updatePermissionDenied => 'Permission denied';

  @override
  String get updateUserCancelled => 'User cancelled';

  @override
  String get updateDownloadTitle => 'Download Update';

  @override
  String updateDownloading(String percent) {
    return 'Downloading: $percent%';
  }

  @override
  String get updateDownloadBackgroundHint => 'You can switch the app to background, download will continue';

  @override
  String get updateCancelButton => 'Cancel';

  @override
  String get updateBackgroundDownload => 'Background Download';

  @override
  String get updateLaterButton => 'Later';

  @override
  String get updateDownloadButton => 'Download';

  @override
  String get updateInstallingCachedApk => 'Installing cached APK';

  @override
  String get updateDownloadComplete => 'Download complete';

  @override
  String get updateInstallStarted => 'Download complete, installer started';

  @override
  String get updateInstallFailed => 'Installation failed';

  @override
  String get updateDownloadFailed => 'Download failed';

  @override
  String get updateInstallNow => 'Install Now';

  @override
  String get updateNotificationPermissionTitle => 'Notification Permission Denied';

  @override
  String get updateCheckFailedTitle => 'Update Check Failed';

  @override
  String get updateDownloadFailedTitle => 'Download Failed';

  @override
  String get updateGoToGitHub => 'Go to GitHub';

  @override
  String get updateCannotOpenLink => 'Cannot open link';

  @override
  String get updateManualVisit => 'Please manually visit in browser:\\nhttps://github.com/TNT-Likely/BeeCount/releases';

  @override
  String get updateNoLocalApkTitle => 'No Update Package Found';

  @override
  String get updateInstallPackageTitle => 'Install Update Package';

  @override
  String get updateMultiplePackagesTitle => 'Found Multiple Update Packages';

  @override
  String get updateSearchFailedTitle => 'Search Failed';

  @override
  String get updateFoundCachedPackageTitle => 'Found Downloaded Update Package';

  @override
  String get updateIgnoreButton => 'Ignore';

  @override
  String get updateInstallFailedTitle => 'Installation Failed';

  @override
  String get updateInstallFailedMessage => 'Cannot start APK installer, please check file permissions.';

  @override
  String get updateErrorTitle => 'Error';

  @override
  String get updateCheckingPermissions => 'Checking permissions...';

  @override
  String get updateCheckingCache => 'Checking local cache...';

  @override
  String get updatePreparingDownload => 'Preparing download...';

  @override
  String get updateUserCancelledDownload => 'User cancelled download';

  @override
  String get updateStartingInstaller => 'Starting installer...';

  @override
  String get updateInstallerStarted => 'Installer started';

  @override
  String get updateInstallationFailed => 'Installation failed';

  @override
  String get updateDownloadCompleted => 'Download completed';

  @override
  String get updateDownloadCompletedManual => 'Download completed, can install manually';

  @override
  String get updateDownloadCompletedDialog => 'Download completed, please install manually (dialog exception)';

  @override
  String get updateDownloadCompletedContext => 'Download completed, please install manually';

  @override
  String get updateDownloadFailedGeneric => 'Download failed';

  @override
  String get updateCheckingUpdate => 'Checking for updates...';

  @override
  String get updateCurrentLatestVersion => 'Already latest version';

  @override
  String get updateCheckFailedGeneric => 'Update check failed';

  @override
  String updateDownloadProgress(String percent) {
    return 'Downloading: $percent%';
  }

  @override
  String updateCheckingUpdateError(String error) {
    return 'Update check failed: $error';
  }

  @override
  String get updateNoLocalApkFoundMessage => 'No downloaded update package file found.\\n\\nPlease first download new version through \"Check Update\".';

  @override
  String updateInstallPackageFoundMessage(String fileName, String fileSize, String time) {
    return 'Found update package:\\n\\nFile name: $fileName\\nSize: ${fileSize}MB\\nDownload time: $time\\n\\nInstall immediately?';
  }

  @override
  String updateMultiplePackagesFoundMessage(int count, String path) {
    return 'Found $count update package files.\\n\\nRecommend using the latest downloaded version, or manually install in file manager.\\n\\nFile location: $path';
  }

  @override
  String updateSearchLocalApkError(String error) {
    return 'Error occurred while searching for local update packages: $error';
  }

  @override
  String updateCachedPackageFoundMessage(String fileName, String fileSize) {
    return 'Detected previously downloaded update package:\\n\\nFile name: $fileName\\nSize: ${fileSize}MB\\n\\nInstall immediately?';
  }

  @override
  String updateReadCachedPackageError(String error) {
    return 'Failed to read cached update package: $error';
  }

  @override
  String get updateOk => 'OK';

  @override
  String get updateCannotOpenLinkTitle => 'Cannot Open Link';

  @override
  String get updateCachedVersionTitle => 'Found Downloaded Version';

  @override
  String get updateCachedVersionMessage => 'Found previously downloaded installation package... Click \\\"OK\\\" to install immediately, click \\\"Cancel\\\" to close...';

  @override
  String get updateConfirmDownload => 'Download and Install Now';

  @override
  String get updateDownloadCompleteTitle => 'Download Complete';

  @override
  String get updateInstallConfirmMessage => 'New version has been downloaded. Install now?';

  @override
  String get updateMirrorSelectTitle => 'Select Download Accelerator';

  @override
  String get updateMirrorSelectHint => 'If download is slow, select an accelerated mirror. Click \"Test\" to check latency.';

  @override
  String get updateMirrorTestButton => 'Test';

  @override
  String updateMirrorTesting(int completed, int total) {
    return 'Testing $completed/$total...';
  }

  @override
  String get updateMirrorDirectHint => 'For users with good network';

  @override
  String updateDownloadMirror(String mirror) {
    return 'Source: $mirror';
  }

  @override
  String get updateMirrorSettingTitle => 'Download Accelerator';

  @override
  String get updateNotificationPermissionGuideText => 'Download progress notifications are disabled, but this doesn\'t affect download functionality. To view progress:';

  @override
  String get updateNotificationGuideStep1 => 'Go to System Settings > App Management';

  @override
  String get updateNotificationGuideStep2 => 'Find \\\"BeeCount\\\" app';

  @override
  String get updateNotificationGuideStep3 => 'Enable notification permissions';

  @override
  String get updateNotificationGuideInfo => 'Downloads will continue normally in the background even without notifications';

  @override
  String get currencyCNY => 'Chinese Yuan';

  @override
  String get currencyUSD => 'US Dollar';

  @override
  String get currencyEUR => 'Euro';

  @override
  String get currencyJPY => 'Japanese Yen';

  @override
  String get currencyHKD => 'Hong Kong Dollar';

  @override
  String get currencyTWD => 'New Taiwan Dollar';

  @override
  String get currencyGBP => 'British Pound';

  @override
  String get currencyAUD => 'Australian Dollar';

  @override
  String get currencyCAD => 'Canadian Dollar';

  @override
  String get currencyKRW => 'South Korean Won';

  @override
  String get currencySGD => 'Singapore Dollar';

  @override
  String get currencyMYR => 'Malaysian Ringgit';

  @override
  String get currencyTHB => 'Thai Baht';

  @override
  String get currencyIDR => 'Indonesian Rupiah';

  @override
  String get currencyPHP => 'Philippine Peso';

  @override
  String get currencyVND => 'Vietnamese Dong';

  @override
  String get currencyINR => 'Indian Rupee';

  @override
  String get currencyRUB => 'Russian Ruble';

  @override
  String get currencyBYN => 'Belarusian Ruble';

  @override
  String get currencyNZD => 'New Zealand Dollar';

  @override
  String get currencyCHF => 'Swiss Franc';

  @override
  String get currencySEK => 'Swedish Krona';

  @override
  String get currencyNOK => 'Norwegian Krone';

  @override
  String get currencyDKK => 'Danish Krone';

  @override
  String get currencyBRL => 'Brazilian Real';

  @override
  String get currencyMXN => 'Mexican Peso';

  @override
  String get currencyTRY => 'Turkish Lira';

  @override
  String get currencyZAR => 'South African Rand';

  @override
  String get currencyAED => 'UAE Dirham';

  @override
  String get currencySAR => 'Saudi Riyal';

  @override
  String get currencyPLN => 'Polish Zloty';

  @override
  String get currencyCZK => 'Czech Koruna';

  @override
  String get currencyHUF => 'Hungarian Forint';

  @override
  String get currencyARS => 'Argentine Peso';

  @override
  String get currencyCLP => 'Chilean Peso';

  @override
  String get currencyCOP => 'Colombian Peso';

  @override
  String get currencyPEN => 'Peruvian Sol';

  @override
  String get currencyEGP => 'Egyptian Pound';

  @override
  String get currencyNGN => 'Nigerian Naira';

  @override
  String get currencyKZT => 'Kazakhstani Tenge';

  @override
  String get currencyUAH => 'Ukrainian Hryvnia';

  @override
  String get currencyILS => 'Israeli New Shekel';

  @override
  String get currencyPKR => 'Pakistani Rupee';

  @override
  String get currencyBDT => 'Bangladeshi Taka';

  @override
  String get currencyLKR => 'Sri Lankan Rupee';

  @override
  String get currencyMMK => 'Myanmar Kyat';

  @override
  String get webdavConfiguredTitle => 'WebDAV Cloud Service Configured';

  @override
  String get webdavConfiguredMessage => 'WebDAV cloud service uses the credentials provided during configuration, no additional login required.';

  @override
  String get recurringTransactionTitle => 'Recurring Bills';

  @override
  String get recurringTransactionAdd => 'Add Recurring Bill';

  @override
  String get recurringTransactionEdit => 'Edit Recurring Bill';

  @override
  String get recurringTransactionFrequency => 'Frequency';

  @override
  String get recurringTransactionDaily => 'Daily';

  @override
  String get recurringTransactionWeekly => 'Weekly';

  @override
  String get recurringTransactionMonthly => 'Monthly';

  @override
  String get recurringTransactionYearly => 'Yearly';

  @override
  String get recurringTransactionInterval => 'Interval';

  @override
  String get recurringTransactionDayOfMonth => 'Day of Month';

  @override
  String get recurringTransactionStartDate => 'Start Date';

  @override
  String get recurringTransactionEndDate => 'End Date';

  @override
  String get recurringTransactionNoEndDate => 'Perpetual';

  @override
  String get recurringTransactionDeleteConfirm => 'Are you sure you want to delete this recurring bill?';

  @override
  String get recurringTransactionEmpty => 'No Recurring Bills';

  @override
  String get recurringTransactionEmptyHint => 'Tap the + button in the top right corner to add';

  @override
  String recurringTransactionEveryNDays(int n) {
    return 'Every $n day(s)';
  }

  @override
  String recurringTransactionEveryNWeeks(int n) {
    return 'Every $n week(s)';
  }

  @override
  String recurringTransactionEveryNMonths(int n) {
    return 'Every $n month(s)';
  }

  @override
  String recurringTransactionEveryNYears(int n) {
    return 'Every $n year(s)';
  }

  @override
  String get recurringTransactionUsageTitle => 'Usage Guide';

  @override
  String get recurringTransactionUsageContent => 'Due recurring bills are automatically checked and recorded when opening or resuming the app, or upon saving a rule. Tap a card to edit and preview the next 3 scheduled dates.';

  @override
  String get ledgerSelectTitle => 'Select Ledger';

  @override
  String get ledgerSelect => 'Select Ledger';

  @override
  String get syncNotConfiguredMessage => 'Cloud not configured';

  @override
  String get syncNotLoggedInMessage => 'Not logged in';

  @override
  String get syncCloudBackupCorruptedMessage => 'Cloud backup content is corrupted, possibly due to encoding issues from earlier versions. Please click \'Upload Current Ledger to Cloud\' to overwrite and fix.';

  @override
  String get syncNoCloudBackupMessage => 'No cloud backup';

  @override
  String get syncAccessDeniedMessage => '403 Access denied (check storage RLS policy and path)';

  @override
  String get cloudTestConnection => 'Test Connection';

  @override
  String get cloudLocalStorageTitle => 'Local Storage';

  @override
  String get cloudLocalStorageSubtitle => 'Data is only saved on local device';

  @override
  String get cloudCustomSupabaseTitle => 'Custom Supabase';

  @override
  String get cloudCustomSupabaseSubtitle => 'Click to configure self-hosted Supabase';

  @override
  String get cloudCustomWebdavTitle => 'Custom WebDAV';

  @override
  String get cloudCustomWebdavSubtitle => 'Click to configure Nutstore/Nextcloud etc.';

  @override
  String get cloudCustomS3Title => 'S3 Protocol Storage';

  @override
  String get cloudCustomS3Subtitle => 'AWS S3 / Cloudflare R2 / MinIO';

  @override
  String get cloudBeeCountCloudTitle => 'BeeCount Cloud';

  @override
  String get cloudBeeCountCloudSubtitle => 'Self-hosted · Incremental sync · Multi-device';

  @override
  String get cloudConfigureBeeCountCloudTitle => 'Configure BeeCount Cloud';

  @override
  String get cloudBeeCountCloudUrlLabel => 'Server URL';

  @override
  String get cloudBeeCountCloudUrlHint => 'https://your-server.com';

  @override
  String get cloudBeeCountCloudApiPrefixLabel => 'API Prefix';

  @override
  String get cloudBeeCountCloudApiPrefixHint => '/api/v1';

  @override
  String get cloudBeeCountCloudEmailLabel => 'Email';

  @override
  String get cloudBeeCountCloudEmailHint => 'your@email.com';

  @override
  String get cloudBeeCountCloudPasswordLabel => 'Password';

  @override
  String get cloudBeeCountCloudPasswordHint => 'Enter password';

  @override
  String get cloudBeeCountCloudLoginSuccess => 'Login successful';

  @override
  String get cloudBeeCountCloudLoginFailed => 'Login failed';

  @override
  String get cloudBeeCountCloudSyncSubtitle => 'Incremental sync · Multi-device';

  @override
  String get cloudBeeCountCloudConnected => 'Connected';

  @override
  String get cloudBeeCountCloudNotConnected => 'Not connected';

  @override
  String get cloudBeeCountCloudNotConnectedHint => 'Configure and login in cloud service settings';

  @override
  String get cloudBeeCountCloudAutoSync => 'Incremental Sync';

  @override
  String get cloudBeeCountCloudAutoSyncHint => 'Changes sync to cloud automatically';

  @override
  String get cloudBeeCountCloudMultiDevice => 'Multi-device Sync';

  @override
  String get cloudBeeCountCloudMultiDeviceHint => 'Keep data consistent across devices';

  @override
  String get cloudBeeCountCloudAttachment => 'Attachment Sync';

  @override
  String get cloudBeeCountCloudAttachmentHint => 'Receipt images backed up to cloud automatically';

  @override
  String get cloudTabOffline => 'Offline';

  @override
  String get cloudTabBackup => 'Backup';

  @override
  String get cloudTabCloudSync => 'Cloud Sync';

  @override
  String get cloudIcloudSubtitle => 'Auto sync with Apple ID';

  @override
  String get cloudIcloudNotAvailableTitle => 'iCloud Not Available';

  @override
  String get cloudIcloudNotAvailableMessage => 'Please sign in to iCloud in Settings and try again';

  @override
  String get cloudIcloudHelpTitle => 'iCloud Instructions';

  @override
  String get cloudIcloudHelpPrerequisites => 'Prerequisites';

  @override
  String get cloudIcloudHelpPrereq1 => '1. Device is signed in with Apple ID';

  @override
  String get cloudIcloudHelpPrereq2 => '2. iCloud Drive is enabled';

  @override
  String get cloudIcloudHelpPrereq3 => '3. Device is connected to internet';

  @override
  String get cloudIcloudHelpCheckTitle => 'How to Check iCloud Drive';

  @override
  String get cloudIcloudHelpCheck1 => '1. Open Settings';

  @override
  String get cloudIcloudHelpCheck2 => '2. Tap your Apple ID at the top';

  @override
  String get cloudIcloudHelpCheck3 => '3. Tap iCloud';

  @override
  String get cloudIcloudHelpCheck4 => '4. Make sure iCloud Drive is enabled';

  @override
  String get cloudIcloudHelpFaqTitle => 'FAQ';

  @override
  String get cloudIcloudHelpFaq1 => 'If not available, check if iCloud Drive is enabled';

  @override
  String get cloudIcloudHelpFaq2 => 'First time use may take a few seconds to initialize';

  @override
  String get cloudIcloudHelpFaq3 => 'Data is stored in your private iCloud space';

  @override
  String get cloudIcloudHelpFaq4 => 'Devices with same Apple ID sync automatically';

  @override
  String get cloudIcloudHelpNote => 'iCloud sync uses your Apple ID, no extra configuration needed';

  @override
  String get cloudSupabaseHelpTitle => 'Supabase Setup Guide';

  @override
  String get cloudSupabaseHelpIntro => 'What is Supabase';

  @override
  String get cloudSupabaseHelpIntro1 => 'Supabase is an open-source backend-as-a-service platform';

  @override
  String get cloudSupabaseHelpIntro2 => 'Offers a free tier, sufficient for personal use';

  @override
  String get cloudSupabaseHelpIntro3 => 'You have full control over your data';

  @override
  String get cloudSupabaseHelpSteps => 'Setup Steps';

  @override
  String get cloudSupabaseHelpStep1 => '1. Visit supabase.com to create an account';

  @override
  String get cloudSupabaseHelpStep2 => '2. Create a new project (select free tier)';

  @override
  String get cloudSupabaseHelpStep3 => '3. Go to Project Settings > API';

  @override
  String get cloudSupabaseHelpStep4 => '4. Copy Project URL and anon key';

  @override
  String get cloudSupabaseHelpStep5 => '5. Paste them into the app configuration';

  @override
  String get cloudSupabaseHelpFaq => 'FAQ';

  @override
  String get cloudSupabaseHelpFaq1 => 'Free tier includes 500MB storage';

  @override
  String get cloudSupabaseHelpFaq2 => 'Data is encrypted and secure';

  @override
  String get cloudSupabaseHelpFaq3 => 'Supports multi-device sync';

  @override
  String get cloudSupabaseHelpNote => 'After configuration, you need to register/login to use sync';

  @override
  String get cloudDetailedTutorial => 'Detailed Tutorial';

  @override
  String get cloudWebdavHelpTitle => 'WebDAV Setup Guide';

  @override
  String get cloudWebdavHelpIntro => 'What is WebDAV';

  @override
  String get cloudWebdavHelpIntro1 => 'WebDAV is a network file protocol';

  @override
  String get cloudWebdavHelpIntro2 => 'Supported by many cloud storage and NAS devices';

  @override
  String get cloudWebdavHelpIntro3 => 'Data is stored on your own server';

  @override
  String get cloudWebdavHelpProviders => 'Supported Providers';

  @override
  String get cloudWebdavHelpProvider1 => '- Nutstore (recommended for China users)';

  @override
  String get cloudWebdavHelpProvider2 => '- Nextcloud / ownCloud';

  @override
  String get cloudWebdavHelpProvider3 => '- Synology / QNAP NAS';

  @override
  String get cloudWebdavHelpProvider4 => '- Other WebDAV-compatible services';

  @override
  String get cloudWebdavHelpSteps => 'Setup Steps (Nutstore example)';

  @override
  String get cloudWebdavHelpStep1 => '1. Login to Nutstore web version';

  @override
  String get cloudWebdavHelpStep2 => '2. Click account name > Account Info';

  @override
  String get cloudWebdavHelpStep3 => '3. Select Security Options tab';

  @override
  String get cloudWebdavHelpStep4 => '4. Add application password (for third-party apps)';

  @override
  String get cloudWebdavHelpStep5 => '5. Copy server address, account, and app password';

  @override
  String get cloudWebdavHelpNote => 'Use an app-specific password instead of your account password';

  @override
  String get cloudS3HelpTitle => 'S3 Storage Setup Guide';

  @override
  String get cloudS3HelpIntro => 'What is S3';

  @override
  String get cloudS3HelpIntro1 => 'S3 is a standard object storage protocol';

  @override
  String get cloudS3HelpIntro2 => 'Supported by many cloud providers';

  @override
  String get cloudS3HelpIntro3 => 'Data is stored on your chosen cloud service';

  @override
  String get cloudS3HelpProviders => 'Supported Providers';

  @override
  String get cloudS3HelpProvider1 => '- AWS S3 (Amazon Web Services)';

  @override
  String get cloudS3HelpProvider2 => '- Cloudflare R2 (free 10GB/month)';

  @override
  String get cloudS3HelpProvider3 => '- Backblaze B2 (free 10GB)';

  @override
  String get cloudS3HelpProvider4 => '- MinIO (self-hosted)';

  @override
  String get cloudS3HelpProvider5 => '- Alibaba Cloud OSS';

  @override
  String get cloudS3HelpProvider6 => '- Tencent Cloud COS';

  @override
  String get cloudS3HelpProvider7 => '- Qiniu Kodo';

  @override
  String get cloudS3HelpSteps => 'Setup Steps (Cloudflare R2 example)';

  @override
  String get cloudS3HelpStep1 => '1. Login to Cloudflare Dashboard';

  @override
  String get cloudS3HelpStep2 => '2. Go to R2 > Create Bucket';

  @override
  String get cloudS3HelpStep3 => '3. Go to R2 > Manage R2 API Tokens';

  @override
  String get cloudS3HelpStep4 => '4. Create API Token and copy credentials';

  @override
  String get cloudS3HelpStep5 => '5. Paste endpoint, access key, secret key, and bucket name';

  @override
  String get cloudS3HelpNote => 'Recommended: Cloudflare R2 offers 10GB free storage without egress fees';

  @override
  String get cloudStatusNotTested => 'Not tested';

  @override
  String get cloudStatusNormal => 'Connection normal';

  @override
  String get cloudStatusFailed => 'Connection failed';

  @override
  String get cloudCannotOpenLink => 'Cannot open link';

  @override
  String get cloudErrorAuthFailed => 'Authentication failed: Invalid API Key';

  @override
  String cloudErrorServerStatus(String code) {
    return 'Server returned status code $code';
  }

  @override
  String get cloudErrorWebdavNotSupported => 'Server does not support WebDAV protocol';

  @override
  String get cloudErrorAuthFailedCredentials => 'Authentication failed: Incorrect username or password';

  @override
  String get cloudErrorAccessDenied => 'Access denied: Please check permissions';

  @override
  String cloudErrorPathNotFound(String path) {
    return 'Server path not found: $path';
  }

  @override
  String cloudErrorNetwork(String message) {
    return 'Network error: $message';
  }

  @override
  String get cloudTestSuccessTitle => 'Test Successful';

  @override
  String get cloudTestSuccessMessage => 'Connection normal, configuration valid';

  @override
  String get cloudTestFailedTitle => 'Test Failed';

  @override
  String get cloudTestFailedMessage => 'Connection failed';

  @override
  String get cloudTestErrorTitle => 'Test Error';

  @override
  String get cloudSwitchConfirmTitle => 'Switch Cloud Service';

  @override
  String get cloudSwitchConfirmMessage => 'Switching cloud service will log out current account. Confirm switch?';

  @override
  String get cloudSwitchFailedTitle => 'Switch Failed';

  @override
  String get cloudSwitchFailedConfigMissing => 'Please configure this cloud service first';

  @override
  String get cloudConfigInvalidTitle => 'Invalid Configuration';

  @override
  String get cloudConfigInvalidMessage => 'Please fill in complete information';

  @override
  String get cloudSaveFailed => 'Save Failed';

  @override
  String cloudSwitchedTo(String type) {
    return 'Switched to $type';
  }

  @override
  String get cloudConfigureSupabaseTitle => 'Configure Supabase';

  @override
  String get cloudConfigureWebdavTitle => 'Configure WebDAV';

  @override
  String get cloudConfigureS3Title => 'Configure S3';

  @override
  String get cloudSupabaseAnonKeyHintLong => 'Paste complete anon key';

  @override
  String get cloudWebdavRemotePathHelp => 'Remote directory path for data storage';

  @override
  String get cloudWebdavRemotePathLabel => 'Remote Path';

  @override
  String get cloudWebdavRemotePathHelperText => 'Remote directory path for data storage';

  @override
  String get accountsTitle => 'Asset Management';

  @override
  String get accountsEmptyMessage => 'No accounts yet, tap the top right to add';

  @override
  String get accountAddTooltip => 'Add Account';

  @override
  String get accountAddButton => 'Add Account';

  @override
  String get accountBalance => 'Balance';

  @override
  String get accountUpdateBalance => 'Update Balance';

  @override
  String get accountBalanceAdjustmentTitle => 'Confirm balance change';

  @override
  String get accountBalanceAdjustmentChooseAction => 'Choose how to save this balance change';

  @override
  String get accountBalanceAdjustmentOnly => 'Balance only';

  @override
  String get accountBalanceAdjustmentOnlyMessage => 'No transaction will be created. Historical balance trends will use the new balance as their baseline.';

  @override
  String get accountBalanceAdjustmentCreate => 'Create transaction';

  @override
  String get accountBalanceAdjustmentCreateMessage => 'Also add a regular income or expense under the Balance category, included in income, expense, and budget statistics.';

  @override
  String get accountBalanceAdjustmentConfirmOnly => 'Confirm balance only';

  @override
  String get accountBalanceAdjustmentConfirmCreate => 'Confirm and create transaction';

  @override
  String get accountBalanceCurrent => 'Current balance';

  @override
  String get accountBalanceAfterAdjustment => 'Adjusted balance';

  @override
  String get accountBalanceDifference => 'Difference';

  @override
  String get accountBalanceUnchanged => 'The balance has not changed';

  @override
  String get accountEditTitle => 'Edit Account';

  @override
  String get accountNewTitle => 'New Account';

  @override
  String get accountNameLabel => 'Account Name';

  @override
  String get accountNameHint => 'e.g.: ICBC, Alipay, etc.';

  @override
  String get accountNameRequired => 'Please enter account name';

  @override
  String get accountNameDuplicate => 'Account name already exists, please use a different name';

  @override
  String get accountTypeLabel => 'Account Type';

  @override
  String get accountTypeCash => 'Cash';

  @override
  String get accountTypeBankCard => 'Bank Card';

  @override
  String get accountTypeCreditCard => 'Credit Card';

  @override
  String get accountTypeAlipay => 'Alipay';

  @override
  String get accountTypeWechat => 'WeChat';

  @override
  String get accountTypeOther => 'Other';

  @override
  String get accountInitialBalance => 'Initial Balance';

  @override
  String get accountInitialBalanceHint => 'Enter initial balance (optional)';

  @override
  String get accountDeleteWarningTitle => 'Confirm Delete';

  @override
  String accountDeleteWarningMessage(int count) {
    return 'This account has $count related transactions. After deletion, account information in transaction records will be cleared. Confirm deletion?';
  }

  @override
  String get accountDeleteConfirm => 'Confirm to delete this account?';

  @override
  String get accountSelectTitle => 'Select Account';

  @override
  String get accountNone => 'No Account';

  @override
  String get accountsEnableFeature => 'Enable Account Feature';

  @override
  String get accountHide => 'Hide account';

  @override
  String get accountUnhide => 'Restore account';

  @override
  String get accountRestore => 'Restore';

  @override
  String get accountHiddenTag => 'Hidden';

  @override
  String get accountHiddenSection => 'Hidden';

  @override
  String accountHiddenSectionSummary(int count, String total) {
    return '$count hidden · $total';
  }

  @override
  String get accountHideConfirmTitle => 'Hide this account?';

  @override
  String get accountHideConfirmBody => 'It won\'t be selectable for new records; history and balance are kept and you can restore it anytime.';

  @override
  String accountHideRecurringWarn(int count) {
    return '$count recurring bills use this account; they\'ll be skipped while hidden.';
  }

  @override
  String get accountHideClearedDefault => 'Cleared its default-account setting';

  @override
  String get accountHiddenToast => 'Hidden';

  @override
  String get accountRestoredToast => 'Restored';

  @override
  String get privacyOpenSourceUrlError => 'Cannot open link';

  @override
  String get updateCorruptedFileTitle => 'Corrupted Installation Package';

  @override
  String get updateCorruptedFileMessage => 'The previously downloaded installation package is incomplete or corrupted. Delete and re-download?';

  @override
  String get welcomeTitle => 'Welcome to BeeCount';

  @override
  String get welcomeDescription => 'An accounting app that truly respects your privacy';

  @override
  String get welcomeCurrencyDescription => 'Choose your preferred currency, you can change it anytime in settings';

  @override
  String get welcomeCreateDefaultLedger => 'Create a default ledger';

  @override
  String get welcomePrivacyTitle => 'Open Source · Community Driven';

  @override
  String get welcomePrivacyFeature1 => '100% open source code, supervised by community';

  @override
  String get welcomePrivacyFeature2 => 'No privacy concerns, data stored locally';

  @override
  String get welcomeOpenSourceFeature1 => 'Active developer community, continuous improvement';

  @override
  String get welcomeViewGitHub => 'Visit GitHub Repository';

  @override
  String get welcomeCloudSyncTitle => 'Optional Cloud Sync';

  @override
  String get welcomeCloudSyncDescription => 'BeeCount supports multiple sync methods - your data, your control';

  @override
  String get welcomeCloudSyncFeature1 => 'Completely offline usage, no cloud needed';

  @override
  String get welcomeCloudSyncFeature2 => 'BeeCount Cloud self-hosted (real-time multi-device + Web UI)';

  @override
  String get welcomeCloudSyncFeature3 => 'Or pick iCloud / WebDAV / Supabase / S3';

  @override
  String get widgetManagement => 'Home Screen Widget';

  @override
  String get widgetManagementDesc => 'Quick view of income and expenses on home screen';

  @override
  String get widgetPreview => 'Widget Preview';

  @override
  String get widgetPreviewDesc => 'Widget automatically displays actual data from current ledger, theme color follows app settings';

  @override
  String get widgetGalleryTitle => 'Widget Gallery';

  @override
  String get widgetGalleryDesc => 'Previews use sample data — the real widget shows your current ledger and follows your theme color.';

  @override
  String get widgetGalleryGlanceTitle => 'Overview';

  @override
  String get widgetGalleryGlanceDesc => 'Today\'s and this month\'s income and expenses at a glance';

  @override
  String get widgetGalleryNetWorthDesc => 'Total assets, liabilities and net worth trend';

  @override
  String get widgetGalleryQuickAddTitle => 'Quick Add';

  @override
  String get widgetGalleryQuickAddDesc => 'See your frequent categories and tap to add an expense.';

  @override
  String get widgetGalleryBudgetDesc => 'Track your budget progress at a glance';

  @override
  String get widgetGalleryRecentDesc => 'See your latest transactions';

  @override
  String get widgetGalleryDashboardTitle => 'Dashboard';

  @override
  String get widgetDashboardTitle => 'This Month';

  @override
  String get widgetGalleryDashboardDesc => 'Income, trend and recent transactions in one view';

  @override
  String get widgetGalleryConsumptionRhythmDesc => 'See your spending pace across the last 30 days';

  @override
  String get widgetGalleryBeeTrailDesc => 'Build a gentle daily recording habit';

  @override
  String get widgetSizeSmall => 'Small';

  @override
  String get widgetSizeMedium => 'Medium';

  @override
  String get widgetSizeLarge => 'Large';

  @override
  String get howToAddWidget => 'How to Add Widget';

  @override
  String get iosWidgetStep1 => 'Long press on home screen blank area to enter edit mode';

  @override
  String get iosWidgetStep2 => 'Tap the \"+\" button in upper left corner';

  @override
  String get iosWidgetStep3 => 'Search and select \"BeeCount\"';

  @override
  String get iosWidgetStep4 => 'Choose a size and add the widget to your Home Screen';

  @override
  String get androidWidgetStep1 => 'Long press on home screen blank area';

  @override
  String get androidWidgetStep2 => 'Select \"Widgets\"';

  @override
  String get androidWidgetStep3 => 'Find and long press \"BeeCount\" widget';

  @override
  String get androidWidgetStep4 => 'Drag to suitable position on home screen';

  @override
  String get aboutWidget => 'About Widget';

  @override
  String get widgetDescription => 'Widgets show your latest ledger snapshot. When BeeCount follows the system, the widget can switch its language and appearance on the Home Screen.';

  @override
  String get widgetQuickEntryTitle => 'Quick Entry';

  @override
  String get widgetQuickEntryDesc => 'On the medium Overview widget, tap the left side to add an expense or the right side to add income. Tap Quick Add to enter an expense. For a transfer, use beecount://new?type=transfer in Shortcuts.';

  @override
  String get appName => 'BeeCount';

  @override
  String get monthSuffix => '';

  @override
  String get todayExpense => 'Today\'s Expense';

  @override
  String get todayIncome => 'Today\'s Income';

  @override
  String get monthExpense => 'Month\'s Expense';

  @override
  String get monthIncome => 'Month\'s Income';

  @override
  String get autoScreenshotBilling => 'Auto Screenshot Billing';

  @override
  String get autoScreenshotBillingDesc => 'Auto-recognize payment info from screenshots';

  @override
  String get autoScreenshotBillingTitle => 'Auto Screenshot Billing';

  @override
  String get featureDescription => 'Feature Description';

  @override
  String get featureDescriptionContent => 'After taking a screenshot of payment page, the system will automatically recognize amount and merchant info, and create expense record.\n\n⚡ Recognition speed: 2-3 seconds (may be longer on some devices)\n🤖 Smart category matching\n📝 Auto-fill notes\n\n⚠️ Note:\n• Different devices have different screenshot save speeds, delay may be 5-10 seconds\n• May not work on some devices, depending on system implementation\n• Recognized screenshots will be skipped automatically\n• Due to Android Scoped Storage restrictions (Android 10+), apps cannot delete system screenshots. Manual cleanup required';

  @override
  String get autoBilling => 'Auto Billing';

  @override
  String get enabled => 'Enabled';

  @override
  String get disabled => 'Disabled';

  @override
  String get photosPermissionRequired => 'Photos permission required for screenshot monitoring';

  @override
  String get enableSuccess => 'Auto billing enabled';

  @override
  String get disableSuccess => 'Auto billing disabled';

  @override
  String get autoBillingBatteryTitle => 'Keep Running in Background';

  @override
  String get autoBillingBatteryGuideTitle => 'Battery Optimization Settings';

  @override
  String get autoBillingBatteryDesc => 'Auto billing requires the app to keep running in the background. Some phones automatically clean background apps when locked, which may cause auto billing to fail. It is recommended to disable battery optimization to ensure proper functionality.';

  @override
  String get autoBillingCheckBattery => 'Check Battery Optimization';

  @override
  String get autoBillingBatteryWarning => '⚠️ Battery optimization is not disabled. The app may be automatically cleaned by the system, causing auto billing to fail. Please tap the \"Settings\" button above to disable battery optimization.';

  @override
  String get enableFailed => 'Enable failed';

  @override
  String get disableFailed => 'Disable failed';

  @override
  String get iosAutoFeatureDesc => 'Use iOS \"Shortcuts\" app to automatically identify payment information from screenshots and create transactions. Once set up, it will automatically trigger on every screenshot.';

  @override
  String get iosAutoShortcutConfigTitle => 'Configuration Steps:';

  @override
  String get iosAutoShortcutStep1 => 'Open \"Shortcuts\" app, tap \"+\" in top right to create new shortcut';

  @override
  String get iosAutoShortcutStep2 => 'Add \"Take Screenshot\" action';

  @override
  String get iosAutoShortcutStep3 => 'Search and add \"BeeCount - Auto Billing\" action';

  @override
  String get iosAutoShortcutStep4 => 'Set the screenshot parameter of \"BeeCount\" to the previous \"Screenshot\"';

  @override
  String get iosAutoShortcutStep5 => '(Optional) Go to Settings > Accessibility > Touch > Back Tap, bind this shortcut';

  @override
  String get iosAutoShortcutStep6 => 'Done! Double tap phone back during payment for quick billing';

  @override
  String get iosAutoShortcutRecommendedTip => '✅ Recommended: After binding the shortcut to \"Back Tap\", double tap phone back during payment to auto-screenshot and recognize billing, no manual screenshot needed.';

  @override
  String get iosAutoBackTapTitle => '💡 Double Tap Back to Trigger (Recommended)';

  @override
  String get iosAutoBackTapDesc => 'Settings > Accessibility > Touch > Back Tap\n• Select \"Double Tap\" or \"Triple Tap\"\n• Choose the shortcut you just created\n• After setup, double tap phone back during payment to auto-record, no screenshot needed';

  @override
  String get iosAutoTutorialTitle => 'Video Tutorial';

  @override
  String get iosAutoTutorialDesc => 'Watch detailed setup video tutorial';

  @override
  String get iosAutoImportTitle => 'Get Shortcut in One Tap';

  @override
  String get iosAutoImportDesc => 'Tap the button below to import the ready-made \"Screenshot → Auto Billing\" shortcut — no need to add the \"Take Screenshot\" action or connect parameters manually. After importing, binding it to \"Back Tap\" is recommended.';

  @override
  String get iosAutoImportButton => 'Get Shortcut';

  @override
  String get iosAutoImportFailed => 'Couldn\'t open the shortcut link. Check your connection and try again.';

  @override
  String get iosAutoManualConfigTitle => 'Manual Setup (Advanced)';

  @override
  String get iosAutoManualConfigDesc => 'If one-tap import isn\'t available, follow these steps to create the shortcut manually.';

  @override
  String get aiSettingsTitle => 'AI Assistant';

  @override
  String get aiSettingsSubtitle => 'Manage AI providers and capability bindings';

  @override
  String get aiEnableTitle => 'Enable AI Assistant';

  @override
  String get aiEnableSubtitle => 'Use AI vision to recognize bill screenshots, extract amount, merchant, time, and support natural language conversation';

  @override
  String get aiEnableToastOn => 'AI Assistant enabled';

  @override
  String get aiEnableToastOff => 'AI Assistant disabled';

  @override
  String get aiStrategyTitle => 'Execution Strategy';

  @override
  String get aiStrategyLocalFirst => 'Local First (Recommended)';

  @override
  String get aiStrategyCloudFirst => 'Cloud First';

  @override
  String get aiStrategyCloudFirstDesc => 'Use cloud API first, downgrade to local if failed';

  @override
  String get aiStrategyLocalOnly => 'Local Only';

  @override
  String get aiStrategyCloudOnly => 'Cloud Only';

  @override
  String get aiStrategyCloudOnlyDesc => 'Use cloud API only, no model download';

  @override
  String get aiStrategyUnavailable => 'Local model in training, coming soon';

  @override
  String aiStrategySwitched(String strategy) {
    return 'Switched to: $strategy';
  }

  @override
  String get aiCloudApiKeyHint => 'Enter your Zhipu AI API Key';

  @override
  String get aiCloudApiKeyHintCustom => 'Enter API Key';

  @override
  String get aiCloudApiKeyHelper => 'Get an API Key from your chosen provider; pricing and quotas are set by the provider';

  @override
  String get aiCloudApiGetKey => 'Get API Key';

  @override
  String get aiCloudApiTutorial => 'Tutorial';

  @override
  String get aiCloudApiTestKey => 'Test Connection';

  @override
  String get aiChatConfigWarning => 'AI provider not configured. Please add and bind one in Settings';

  @override
  String get aiChatGoToSettings => 'Go to Settings';

  @override
  String get aiOcrRecognizing => 'Recognizing bill...';

  @override
  String get aiOcrNoAmount => 'No valid amount recognized, please add manually';

  @override
  String get aiNotConfiguredHint => 'AI service not configured. Go to \"Me → AI Settings\" to set up.';

  @override
  String get aiOcrCheckLog => 'Recognition failed. Check logs for details.';

  @override
  String get aiOcrNoBill => 'No bill recognized. Make sure the image is a bill, then try again.';

  @override
  String get aiNotConfiguredNotificationTitle => '❌ Cannot recognize screenshot';

  @override
  String get aiNotConfiguredNotificationBody => 'AI service not configured. Tap to set up.';

  @override
  String get autoBillingNotifyDetectedTitle => '✅ Screenshot detected';

  @override
  String get autoBillingNotifyWaitingFileBody => 'Waiting for file to be written...';

  @override
  String get autoBillingNotifyRecognizingScreenshotTitle => 'Recognizing screenshot...';

  @override
  String get autoBillingNotifyVisionAnalyzingBody => 'Calling AI vision to analyze payment info, please wait';

  @override
  String get autoBillingNotifyRecognizingTextTitle => '⏳ Recognizing';

  @override
  String get autoBillingNotifyTextAnalyzingBody => 'Calling AI to parse payment info...';

  @override
  String get autoBillingNotifyRecognizeFailedTitle => '❌ Recognition failed';

  @override
  String get autoBillingNotifyRecognizeFailedBody => 'Could not extract billing info from screenshot. Check AI config or the image.';

  @override
  String get autoBillingNotifyNoBillTitle => 'No bill found';

  @override
  String get autoBillingNotifyNoBillBody => 'No billing info found in this screenshot — it may not be a bill.';

  @override
  String get autoBillingNotifyFileUnavailableTitle => 'Recognition failed';

  @override
  String get autoBillingNotifyFileUnavailableBody => 'Screenshot file is not available';

  @override
  String get autoBillingNotifyNoLedgerTitle => '❌ Auto billing failed';

  @override
  String get autoBillingNotifyNoLedgerBody => 'No ledger available. Please create one first.';

  @override
  String get autoBillingNotifyNoAmountBody => 'Could not recognize the amount';

  @override
  String get autoBillingNotifyCreateFailedTitle => '❌ Failed to create';

  @override
  String get autoBillingNotifyCreateFailedBody => 'Could not create transaction record';

  @override
  String get autoBillingNotifyProcessFailedTitle => '❌ Processing failed';

  @override
  String autoBillingNotifyProcessFailedBody(String error) {
    return 'Error: $error';
  }

  @override
  String autoBillingNotifySuccessSingleTitle(String amount) {
    return '✅ Auto billing succeeded ¥$amount';
  }

  @override
  String autoBillingNotifySuccessMultiTitle(int count) {
    return '✅ Auto billing succeeded ($count entries)';
  }

  @override
  String autoBillingNotifySuccessMultiBody(String amount) {
    return 'Total ¥$amount';
  }

  @override
  String autoBillingNotifySuccessSingleBodyNote(String note) {
    return 'Note: $note';
  }

  @override
  String get autoBillingNotifySuccessSingleBodyDefault => 'Record created automatically';

  @override
  String get aiOcrNoLedger => 'Ledger not found';

  @override
  String aiBillingRateMissingHint(String currency) {
    return '⚠️ No $currency rate available — recorded 1:1 for now; use “Reconvert” on the stats page to fix.';
  }

  @override
  String get aiPromptVarCurrencies => 'Ledger base currency + foreign-currency accounts in use';

  @override
  String get aiPromptVarBillGuard => 'Non-bill filter (injected for screenshot / auto bookkeeping only)';

  @override
  String aiPromptMissingVarsHint(String vars) {
    return 'Your custom template is missing these variables, so the matching features stop working: $vars';
  }

  @override
  String aiPromptInsertVarSection(String name) {
    return 'Insert $name section';
  }

  @override
  String aiPromptVarSectionInserted(String name) {
    return '$name section appended — review, then save';
  }

  @override
  String aiOcrSuccess(String type, String amount) {
    return '✅ $type bill created ¥$amount';
  }

  @override
  String aiOcrFailed(String error) {
    return 'Recognition failed: $error';
  }

  @override
  String get aiOcrCreateFailed => 'Failed to create bill';

  @override
  String get aiTypeIncome => 'Income';

  @override
  String get aiTypeExpense => 'Expense';

  @override
  String get cloudSyncPageTitle => 'Cloud Sync';

  @override
  String get cloudSyncPageSubtitle => 'Manual upload and download ledger data';

  @override
  String get cloudTutorialTitle => 'Getting Started';

  @override
  String get cloudTutorialIntro => 'BeeCount Cloud is a self-hosted sync server that supports real-time multi-device collaboration. The flow is simple:';

  @override
  String get cloudTutorialStep1Title => 'Step 1: Deploy or join a server';

  @override
  String get cloudTutorialStep1Desc => 'Self-host with one Docker command (see the Docker guide in GitHub README). Or join an existing BeeCount Cloud server run by a friend / team.';

  @override
  String get cloudTutorialStep2Title => 'Step 2: Get an account';

  @override
  String get cloudTutorialStep2Desc => 'BeeCount Cloud does NOT offer self-registration (to prevent abuse on public servers). If you self-host: the first Docker boot prints a random admin email + password to the logs — use that. Joining someone else\'s server: ask the admin to create an account for you in Web → Users.';

  @override
  String get cloudTutorialStep3Title => 'Step 3: Login + enable sync';

  @override
  String get cloudTutorialStep3Desc => 'In the app, pick BeeCount Cloud, enter the server URL and the account you got in step 2. First login uploads your entire local ledger; every subsequent edit is pushed in real time.';

  @override
  String get cloudTutorialStep4Title => 'Step 4: Login from other devices';

  @override
  String get cloudTutorialStep4Desc => 'Phone / tablet / Web — same account, instant shared state. Edits propagate within seconds.';

  @override
  String get cloudTutorialTipTitle => 'Tip';

  @override
  String get cloudTutorialTipDesc => 'The Web UI lives at the server URL. Open it in a browser to manage ledgers, members, and view logs.';

  @override
  String get cloudTutorialFeaturesTitle => 'Features';

  @override
  String get cloudTutorialFeature1 => '📱 Real-time multi-device: phone A + phone B + Web on one account, sub-second sync';

  @override
  String get cloudTutorialFeature2 => '🌐 Web UI included: one Docker image ships server + Web, browser ready';

  @override
  String get cloudTutorialFeature3 => '👥 Multi-user isolation: multiple users on one server, data fully separated';

  @override
  String get cloudTutorialFeature4 => '🤝 Shared ledgers: invite family / team into one book with seconds-level sync';

  @override
  String get cloudTutorialGotIt => 'Got it';

  @override
  String get cloudSyncHint => 'Downloads automatically compare differences for selective preview. Not real-time — avoid editing the same ledger on multiple devices simultaneously. Sync scope covers ledger data (including associated accounts, categories, and tags), excluding attachments.';

  @override
  String get cloudSyncNow => 'Sync Now';

  @override
  String get cloudSyncNowHint => 'Push local changes and pull remote updates';

  @override
  String get cloudSyncInProgress => 'Syncing...';

  @override
  String cloudSyncComplete(int pushed, int pulled) {
    return 'Sync complete: pushed $pushed, pulled $pulled';
  }

  @override
  String get cloudAutoSyncHint => 'Auto-sync to cloud after data changes';

  @override
  String get dataManagement => 'Data Management';

  @override
  String get dataManagementDesc => 'Import, export, categories and accounts';

  @override
  String get dataManagementPageTitle => 'Data Management';

  @override
  String get dataManagementPageSubtitle => 'Manage transaction data and categories';

  @override
  String get dataManagementAttachmentHint => 'When restoring data, please import the attachment package first, then import ledger data (CSV or cloud sync) to ensure attachments are correctly associated.';

  @override
  String get smartBilling => 'Smart Billing';

  @override
  String get smartBillingDesc => 'AI Assistant, smart recognition, auto billing';

  @override
  String get smartBillingPageTitle => 'Smart Billing';

  @override
  String get smartBillingPageSubtitle => 'AI and automation billing features';

  @override
  String get smartBillingGuideHint => 'Long press the + button at the bottom center of the home page to quickly access these features';

  @override
  String get smartBillingImageBilling => 'Image Billing';

  @override
  String get smartBillingImageBillingDesc => 'Select payment screenshots from gallery for recognition';

  @override
  String get smartBillingImageBillingGuide => 'Long press the + button at the bottom center of the home page and select \'Gallery\' to use image billing. Requires AI service configured under \"Me → AI Settings\"; the vision model will extract amount, merchant, time, etc. from the screenshot.';

  @override
  String get smartBillingVisionAIRequired => 'Image recognition requires an AI vision service. Set it up in \"Me → AI Settings\" first.';

  @override
  String get smartBillingCameraBilling => 'Camera Billing';

  @override
  String get smartBillingCameraBillingDesc => 'Capture payment screenshots for recognition';

  @override
  String get smartBillingCameraBillingGuide => 'Long press the + button at the bottom center of the home page and select \'Camera\' to use camera billing. Requires AI service configured under \"Me → AI Settings\"; the vision model will extract amount, merchant, time, etc. from the photo.';

  @override
  String get smartBillingVoiceBilling => 'Voice Billing';

  @override
  String get smartBillingVoiceBillingDesc => 'Quick billing through voice input';

  @override
  String get smartBillingVoiceBillingGuide => 'Long press the + button at the bottom center of the home page and select \'Voice\' to use voice billing. Voice billing requires AI to convert speech to text and extract bill information.';

  @override
  String get smartBillingAIRequired => 'Voice billing requires an AI speech service. Set it up in \"Me → AI Settings\" first.';

  @override
  String get smartBillingAutoTags => 'Add entry method tags';

  @override
  String get smartBillingAutoTagsDesc => 'Add tags such as “AI” and “Image”. Turning this off keeps tags recognized by AI.';

  @override
  String get smartBillingAutoAttachment => 'Auto-add Attachment';

  @override
  String get smartBillingAutoAttachmentDesc => 'Automatically add original image as attachment for photo billing';

  @override
  String get autoScreenshotBillingIosTitle => 'Auto Billing';

  @override
  String get autoScreenshotBillingIosDesc => 'Auto-recognize payments via Shortcuts';

  @override
  String get shareBilling => 'Share to Bill';

  @override
  String get shareBillingDesc => 'Share a payment screenshot from Alipay/WeChat to bill it';

  @override
  String get shareBillingGuide => 'When you see a payment screenshot in Alipay, WeChat, Photos, etc., tap \"Share\" and choose \"BeeCount\" to auto-recognize the amount, merchant, and time and create a transaction — no need to save the screenshot first.';

  @override
  String get shareBillingActionHint => 'Recognized automatically in the background after sharing — no need to open BeeCount';

  @override
  String get automation => 'Automation';

  @override
  String get automationDesc => 'Recurring transactions and reminders';

  @override
  String get automationPageTitle => 'Automation';

  @override
  String get automationPageSubtitle => 'Recurring transactions and reminder settings';

  @override
  String get appearanceSettings => 'Personalization';

  @override
  String get appearanceSettingsDesc => 'Theme, text size, language, app lock, etc.';

  @override
  String get appearanceSettingsPageTitle => 'Personalization';

  @override
  String get appearanceSettingsPageSubtitle => 'Appearance, display, security and other app preferences';

  @override
  String get about => 'About';

  @override
  String get aboutDesc => 'Version info, help and feedback';

  @override
  String get mineRateApp => 'Rate the App';

  @override
  String get mineRateAppSubtitle => 'Rate us on the App Store';

  @override
  String get aboutPageTitle => 'About';

  @override
  String get aboutPageSubtitle => 'App information and help';

  @override
  String get aboutPageLoadingVersion => 'Loading version...';

  @override
  String get aboutWebsite => 'Official Website';

  @override
  String get aboutGitHubRepo => 'GitHub Repository';

  @override
  String get aboutXiaohongshu => 'Xiaohongshu';

  @override
  String get aboutDouyin => 'Douyin';

  @override
  String get aboutTelegram => 'Telegram';

  @override
  String get aboutSupportDevelopment => 'Support Development';

  @override
  String get aboutSupportDevelopmentSubtitle => 'Buy me a coffee';

  @override
  String get aboutDeveloperStoryTitle => 'From the Developer';

  @override
  String get aboutDeveloperStory => 'I started tracking my expenses in 2015 as an intern, and I\'ve kept the habit for over a decade. Concerned about ads, paywalls, privacy risks, and apps shutting down, I decided to build my own — first as a small tool for myself and my family.\n\nIn September 2025, BeeCount launched its first version. Honestly, I had no idea if anyone would use it. But gradually, feedback started coming in — someone said they finally found a clean budgeting app, others offered great suggestions, and some quietly left five-star reviews. Every single message reminded me this was worth continuing.\n\nBeeCount is ad-free, subscription-free, and fully open source. All your data stays on your device and is never uploaded to any third-party server. But publishing and maintaining an app isn\'t free — developer accounts, servers, and other costs are currently covered by community donations, and every system update, bug fix, and new feature is built outside of my day job.\n\nIf BeeCount has been helpful to you, a rating, a share, or a donation would help this little project go further. Thank you for your trust.';

  @override
  String get aboutRelatedProducts => 'More Products';

  @override
  String get aboutBeeAssets => 'BeeAssets';

  @override
  String get aboutBeeAssetsSubtitle => 'Visualize your full asset portfolio';

  @override
  String get aboutBeeAssetsIntro => 'BeeCount focuses on daily cash flow; BeeAssets is its open-source sibling product, focused on asset portfolio visualization: net worth trends across accounts, property / investment / crypto classification, returns, holding period, and allocation breakdown. Free and open source, encrypted on your device, with no personal data uploaded.';

  @override
  String get aboutBeeDNS => 'BeeDNS';

  @override
  String get aboutBeeDNSSubtitle => 'Simple and efficient DNS management tool';

  @override
  String get aboutBeeDNSIntro => 'Got domains across Cloudflare and Aliyun? BeeDNS unifies them in one place: batch edit records, A/AAAA toggles, resolution migration, subdomain bulk management — no more switching between provider consoles.';

  @override
  String get aboutSunkept => 'Sunkept';

  @override
  String get aboutSunkeptSubtitle => 'Countdowns and anniversaries';

  @override
  String get aboutSunkeptIntro => 'Add widgets to your Home Screen. On iPhone, you can also use Live Activities.';

  @override
  String get aboutSunkeptAndroidBetaGuide => '1. Tap Send Email, add your Google Play email address, and send.\n2. Once approved, open the test page with that account and select Become a tester.\n3. Install Sunkept from Google Play.';

  @override
  String get aboutSunkeptJoinAndroidBeta => 'Open Google Play test page';

  @override
  String get productPromoAndroidTitle => 'Request Beta Access';

  @override
  String get productPromoAndroidMessage => 'This app is still in closed testing on Google Play — invitation only.\n\nHow to apply: email us with your Google account address (required) and a brief use case (optional). We\'ll reply within 1-3 days and add you to the beta whitelist.';

  @override
  String get productPromoOpenStore => 'Open in App Store';

  @override
  String get productPromoTestFlight => 'TestFlight beta';

  @override
  String get productPromoLearnMore => 'Pro';

  @override
  String get productPromoEmailLabel => 'Application Email (tap to copy)';

  @override
  String get productPromoCopiedToast => 'Email copied to clipboard';

  @override
  String get productPromoMailUnavailable => 'No email app detected. The address has been copied — paste it into any mail app to send.';

  @override
  String get productPromoEmailButton => 'Send Email';

  @override
  String get productPromoWebsiteButton => 'Visit Website';

  @override
  String productPromoEmailSubject(String productName) {
    return 'Beta access request - $productName';
  }

  @override
  String productPromoEmailBody(String productName) {
    return 'Hi,\n\nI\'d like to join the closed beta for $productName on Google Play. My Google account email is:\n\n(please fill in your Gmail / Google account email)\n\nThanks!';
  }

  @override
  String get logCenterTitle => 'Log Center';

  @override
  String get logCenterSubtitle => 'View app runtime logs';

  @override
  String get logCenterSearchHint => 'Search log content or tags...';

  @override
  String get logCenterFilterLevel => 'Log Level';

  @override
  String get logCenterFilterPlatform => 'Platform';

  @override
  String get logCenterTotal => 'Total';

  @override
  String get logCenterFiltered => 'Filtered';

  @override
  String get logCenterEmpty => 'No logs';

  @override
  String get logCenterExport => 'Export';

  @override
  String get logCenterClear => 'Clear';

  @override
  String get logCenterExportFailed => 'Export failed';

  @override
  String get logCenterClearConfirmTitle => 'Clear Logs';

  @override
  String get logCenterClearConfirmMessage => 'Are you sure you want to clear all logs? This action cannot be undone.';

  @override
  String get logCenterCleared => 'Logs cleared';

  @override
  String get logCenterCopied => 'Copied to clipboard';

  @override
  String get logCenterErrors => 'Errors';

  @override
  String get logCenterNoErrors => 'No error logs';

  @override
  String logCenterOtherLogs(int count) {
    return 'Other log entries: $count';
  }

  @override
  String get logCenterNoMatches => 'No logs match these filters';

  @override
  String get logCenterViewAll => 'View all logs';

  @override
  String logCenterSearchAll(int count) {
    return 'Search all logs ($count)';
  }

  @override
  String get logCenterResetFilters => 'Reset filters and view all';

  @override
  String get logShareTitle => 'Share logs';

  @override
  String logShareScope(int count) {
    return 'All $count log entries will be shared as recorded.';
  }

  @override
  String get logShareOriginalHint => 'Original logs may include email addresses, transaction details or server addresses.';

  @override
  String get logSharePreview => 'File preview';

  @override
  String get logShareFullscreen => 'Full screen';

  @override
  String get logShareSend => 'Share TXT file';

  @override
  String get logSharePreparing => 'Preparing file…';

  @override
  String get logShareLoadFailed => 'Couldn’t prepare the log file.';

  @override
  String get logShareFailed => 'Couldn’t open the share sheet. Retry or save this file.';

  @override
  String get logShareSaveFile => 'Save file';

  @override
  String get logShareSaveFailed => 'Couldn’t save the file. You can try again.';

  @override
  String get logShareSubject => 'BeeCount logs';

  @override
  String get configImportExportTitle => 'Config Import/Export';

  @override
  String get configImportExportSubtitle => 'Backup and restore app configurations';

  @override
  String get configImportExportInfoTitle => 'Feature Description';

  @override
  String get configImportExportInfoMessage => 'This feature is used to export and import app configurations, including cloud service settings, AI settings, etc. The config file uses YAML format for easy viewing and editing.\n\n⚠️ Config files contain sensitive information (such as API keys, passwords, etc.), please keep them safe.';

  @override
  String get configExportTitle => 'Export Config';

  @override
  String get configExportSubtitle => 'Export current config to YAML file';

  @override
  String get configExportShareSubject => 'BeeCount Config File';

  @override
  String get configExportSuccess => 'Config exported successfully';

  @override
  String get configExportFailed => 'Config export failed';

  @override
  String get configImportTitle => 'Import Config';

  @override
  String get configImportSubtitle => 'Restore config from YAML file';

  @override
  String get configImportNoFilePath => 'No file selected';

  @override
  String get configImportConfirmTitle => 'Confirm Import';

  @override
  String get configImportSuccess => 'Config imported successfully';

  @override
  String get configImportFailed => 'Config import failed';

  @override
  String get configImportRestartTitle => 'Restart Required';

  @override
  String get configImportRestartMessage => 'Config has been imported. Some settings will take effect after restarting the app.';

  @override
  String get configImportExportIncludesTitle => 'Included Configurations';

  @override
  String configExportSavedTo(String path) {
    return 'Saved to: $path';
  }

  @override
  String get configExportViewContent => 'View Content';

  @override
  String get configExportCopyContent => 'Copy Content';

  @override
  String get configExportContentCopied => 'Copied to clipboard';

  @override
  String get configExportReadFileFailed => 'Failed to read file';

  @override
  String get configIncludeLedgers => 'Ledgers';

  @override
  String get configIncludeSupabase => 'Supabase cloud service config';

  @override
  String get configIncludeWebdav => 'WebDAV cloud service config';

  @override
  String get configIncludeS3 => 'S3 cloud service config';

  @override
  String get configIncludeAI => 'AI smart recognition config';

  @override
  String get configIncludeAISubtitle => 'Providers, capability binding, model settings, etc.';

  @override
  String get configIncludeAppSettings => 'App settings (language, appearance, reminder, default account, etc.)';

  @override
  String get configIncludeRecurringTransactions => 'Recurring transactions';

  @override
  String get configIncludeAccounts => 'Accounts';

  @override
  String get configIncludeCategories => 'Categories';

  @override
  String get configIncludeTags => 'Tags';

  @override
  String get configIncludeBudgets => 'Budgets';

  @override
  String get configIncludeOtherSettings => 'Other Settings';

  @override
  String get configIncludeOtherSettingsSubtitle => 'Including cloud service, AI config, app settings, etc.';

  @override
  String get configExportSelectTitle => 'Select Export Content';

  @override
  String get configExportPreviewTitle => 'Export Preview';

  @override
  String get configExportConfirmTitle => 'Confirm Export';

  @override
  String get configImportSelectTitle => 'Select Import Content';

  @override
  String get configImportPreviewTitle => 'Import Preview';

  @override
  String get ledgersConflictTitle => 'Sync Conflict';

  @override
  String get ledgersConflictMessage => 'Local and cloud ledger data are inconsistent, please choose an action:';

  @override
  String ledgersConflictLocalInfo(int count) {
    return 'Local: $count transactions';
  }

  @override
  String ledgersConflictRemoteInfo(int count) {
    return 'Cloud: $count transactions';
  }

  @override
  String ledgersConflictRemoteUpdated(String time) {
    return 'Cloud updated: $time';
  }

  @override
  String ledgersConflictLocalFingerprint(String fp) {
    return 'Local fingerprint: $fp';
  }

  @override
  String ledgersConflictRemoteFingerprint(String fp) {
    return 'Cloud fingerprint: $fp';
  }

  @override
  String get ledgersConflictUpload => 'Upload to Cloud';

  @override
  String get ledgersConflictDownload => 'Download to Local';

  @override
  String get ledgersConflictUploading => 'Uploading...';

  @override
  String get ledgersConflictDownloading => 'Downloading...';

  @override
  String get ledgersConflictUploadSuccess => 'Upload successful';

  @override
  String ledgersConflictDownloadSuccess(int inserted) {
    return 'Download complete. New transactions: $inserted';
  }

  @override
  String get storageManagementTitle => 'Storage Management';

  @override
  String get storageManagementSubtitle => 'Clear cache to free up space';

  @override
  String get storageAIModels => 'AI Models';

  @override
  String get storageAPKFiles => 'Installation Packages';

  @override
  String get storageNoData => 'No Data';

  @override
  String get storageFiles => 'files';

  @override
  String get storageHint => 'Tap items to clear corresponding cache files';

  @override
  String get storageClearConfirmTitle => 'Confirm Clear';

  @override
  String storageClearAIModelsMessage(String size) {
    return 'Are you sure you want to clear all AI models? Size: $size';
  }

  @override
  String storageClearAPKMessage(String size) {
    return 'Are you sure you want to clear all installation packages? Size: $size';
  }

  @override
  String get storageClearSuccess => 'Cleared successfully';

  @override
  String get accountNoTransactions => 'No transactions';

  @override
  String get accountTransactionHistory => 'Transaction History';

  @override
  String get accountTotalBalance => 'Net Assets';

  @override
  String get accountCurrencyLocked => 'This account has transactions and cannot change currency';

  @override
  String get accountDefaultIncomeTitle => 'Default Income Account';

  @override
  String get accountDefaultExpenseTitle => 'Default Expense Account';

  @override
  String get accountDefaultNone => 'Not Set';

  @override
  String get commonNotice => 'Notice';

  @override
  String get transferTitle => 'Transfer';

  @override
  String get transferIconSettings => 'Transfer Icon Settings';

  @override
  String get transferIconSettingsDesc => 'Customize the display icon for transfer records';

  @override
  String get transferFromAccount => 'From Account';

  @override
  String get transferToAccount => 'To Account';

  @override
  String get transferSelectAccount => 'Select Account';

  @override
  String get transferCreateSuccess => 'Transfer created successfully';

  @override
  String get transferUpdateSuccess => 'Transfer updated successfully';

  @override
  String get transferDifferentCurrencyError => 'Transfer only supports accounts with the same currency';

  @override
  String get transferToPrefix => 'To';

  @override
  String get transferFromPrefix => 'From';

  @override
  String get welcomeCategoryModeTitle => 'Choose Category Mode';

  @override
  String get welcomeCategoryModeDescription => 'Select the category structure that suits your needs';

  @override
  String get welcomeCategoryModeFlatTitle => 'Flat Categories';

  @override
  String get welcomeCategoryModeFlatDescription => 'Simple and fast';

  @override
  String get welcomeCategoryModeFlatFeature1 => 'Flat structure, easy to use';

  @override
  String get welcomeCategoryModeFlatFeature2 => 'Perfect for simple categorization';

  @override
  String get welcomeCategoryModeFlatFeature3 => 'Quick selection, efficient tracking';

  @override
  String get welcomeCategoryModeHierarchicalTitle => 'Hierarchical Categories';

  @override
  String get welcomeCategoryModeHierarchicalDescription => 'Detailed management';

  @override
  String get welcomeCategoryModeHierarchicalFeature1 => 'Support parent-child category levels';

  @override
  String get welcomeCategoryModeHierarchicalFeature2 => 'More detailed transaction classification';

  @override
  String get welcomeCategoryModeHierarchicalFeature3 => 'Perfect for detailed management';

  @override
  String get welcomeCategoryModeNoneTitle => 'No Categories';

  @override
  String get welcomeCategoryModeNoneDescription => 'Fully customizable, add as needed';

  @override
  String get welcomeCategoryModeNoneFeature1 => 'No preset categories';

  @override
  String get welcomeCategoryModeNoneFeature2 => 'Create categories based on your needs';

  @override
  String get welcomeCategoryModeNoneFeature3 => 'Perfect for custom classification needs';

  @override
  String get welcomeExistingUserTitle => 'Existing User?';

  @override
  String get welcomeExistingUserButton => 'Import Config';

  @override
  String get welcomeImportingConfig => 'Importing configuration...';

  @override
  String get welcomeImportSuccess => 'Configuration imported successfully';

  @override
  String welcomeImportFailed(String error) {
    return 'Import failed: $error';
  }

  @override
  String get welcomeImportNoFile => 'No file selected';

  @override
  String get welcomeImportAttachmentTitle => 'Import Attachments';

  @override
  String get welcomeImportAttachmentDesc => 'Would you like to import attachment files as well?';

  @override
  String get welcomeImportAttachmentButton => 'Select Attachment File';

  @override
  String get welcomeImportAttachmentSkip => 'Skip';

  @override
  String welcomeImportAttachmentSuccess(int imported) {
    return 'Attachments imported: $imported';
  }

  @override
  String welcomeImportAttachmentFailed(String error) {
    return 'Attachment import failed: $error';
  }

  @override
  String get welcomeImportingAttachment => 'Importing attachments...';

  @override
  String get iosVersionWarningTitle => 'Requires iOS 16.0 or later';

  @override
  String get iosVersionWarningDesc => 'Screenshot auto-billing feature uses the App Intents framework introduced in iOS 16. Your device is running an older version and does not support this feature.\n\nPlease upgrade to iOS 16 or later to use this feature.';

  @override
  String get aiChatTitle => 'AI Assistant';

  @override
  String get aiChatClearHistory => 'Clear History';

  @override
  String get aiChatClearHistoryDialogTitle => 'Clear Conversation History';

  @override
  String get aiChatClearHistoryDialogContent => 'Clear the messages in this conversation? Entries you have saved will stay in your ledger.';

  @override
  String get aiChatInputHint => 'e.g.: Bought a coffee for \$35';

  @override
  String get aiQuickCommandsTitle => 'Try a task';

  @override
  String get agentSuggestionOverviewTitle => 'This month\'s totals';

  @override
  String get agentSuggestionOverviewPrompt => 'Summarize this month\'s income, expenses and balance.';

  @override
  String get agentSuggestionCategoryTitle => 'Category shares';

  @override
  String get agentSuggestionCategoryPrompt => 'What are this month\'s spending shares by top-level category?';

  @override
  String get aiQuickCommandsOpen => 'Open suggestions';

  @override
  String get aiChatEmptyMessages => 'No messages yet';

  @override
  String get aiChatEmptyCurrentLedger => 'Current ledger';

  @override
  String get aiChatEmptyStartTitle => 'Start with a transaction or a question';

  @override
  String get aiChatEmptyStartDescription => 'I\'ll answer from this ledger and ask for permission when needed.';

  @override
  String get aiChatEmptyMonthExpense => 'This month\'s spending';

  @override
  String get aiChatEmptyRecordedTransactions => 'Recorded transactions';

  @override
  String aiChatEmptyTransactionCount(int count) {
    return '$count recorded';
  }

  @override
  String get aiChatEmptyQuestionExample => 'Try asking: What did I spend the most on this month?';

  @override
  String get aiChatEmptyFirstTransactionTitle => 'Start with today\'s first transaction';

  @override
  String get aiChatEmptyFirstTransactionDescription => 'Tell me the amount and purpose, and I\'ll help record it.';

  @override
  String get aiChatEmptyFirstTransactionExample => 'For example: Lunch cost 28';

  @override
  String aiChatMessagesLoadFailed(String error) {
    return 'Failed to load messages: $error';
  }

  @override
  String get aiChatThinking => 'Thinking...';

  @override
  String get aiChatHistoryCleared => 'Conversation history cleared';

  @override
  String get aiChatCopy => 'Copy';

  @override
  String get aiChatCopied => 'Copied to clipboard';

  @override
  String get aiChatDeleteMessageConfirm => 'Are you sure you want to delete this message?';

  @override
  String get aiChatMessageDeleted => 'Message deleted';

  @override
  String get aiChatUndone => 'Undone';

  @override
  String get aiChatUndoFailed => 'Undo failed';

  @override
  String get aiChatTransactionNotFound => 'Transaction not found';

  @override
  String get aiChatOpenEditorFailed => 'Failed to open editor';

  @override
  String get aiChatSendFailed => 'Failed to send';

  @override
  String get agentRunFailed => 'AI service is temporarily unavailable. Please try again later.';

  @override
  String get agentNativeToolsUnsupported => 'This model can chat normally, but it does not support the native tool calls required to read or change ledger data. Open Settings > AI Settings > Provider Management to test or switch models.';

  @override
  String get agentTurnTimedOut => 'The AI response timed out. Please try again shortly.';

  @override
  String get agentRecordIncomplete => 'The transaction details are incomplete. Please include an amount and purpose, then try again.';

  @override
  String agentRecordCreated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions',
      one: '1 transaction',
    );
    return 'Created $_temp0.';
  }

  @override
  String get agentStepsExceeded => 'This request took too many steps. Please simplify it and try again.';

  @override
  String agentExecutingTool(Object tool) {
    return 'Working: $tool';
  }

  @override
  String agentToolCompleted(Object tool) {
    return 'Done: $tool';
  }

  @override
  String agentToolFailed(Object tool) {
    return 'Could not complete: $tool';
  }

  @override
  String get agentToolQueryTransactions => 'query transactions';

  @override
  String get agentToolSpendingSummary => 'summarize spending';

  @override
  String get agentToolTransactionSummary => 'summarize transactions';

  @override
  String get agentToolBudgetStatus => 'check budget';

  @override
  String get agentToolRecurringTransactions => 'view recurring transactions';

  @override
  String get agentToolRecordTransaction => 'record transaction';

  @override
  String get agentToolSaveMemory => 'save memory';

  @override
  String get agentToolForgetMemory => 'forget memory';

  @override
  String get agentPermissionsTitle => 'AI Assistant permissions';

  @override
  String get agentPermissionsIntro => 'Choose what AI Assistant can do here. Read-only tools only view data; tools that change data ask for authorization before running.';

  @override
  String get agentPermissionsReadOnlySection => 'Read-only tools';

  @override
  String get agentPermissionsReadOnlySectionDescription => 'View ledger information without changing anything.';

  @override
  String get agentPermissionsWriteSection => 'Data-changing tools';

  @override
  String get agentPermissionsWriteSectionDescription => 'These can change your ledger or local memories; asking every time is recommended.';

  @override
  String get agentPermissionsDefaultsActive => 'All tools are using their default policies';

  @override
  String agentPermissionsModifiedCount(int count) {
    return '$count custom settings';
  }

  @override
  String get agentPermissionsRestoreDefaults => 'Restore defaults';

  @override
  String get agentPermissionsRestoreTitle => 'Restore default permissions?';

  @override
  String get agentPermissionsRestoreDescription => 'This clears every Always allow setting and restores each tool\'s default permission.';

  @override
  String get agentPermissionsRestoreConfirm => 'Restore';

  @override
  String get agentPermissionAsk => 'Ask every time';

  @override
  String get agentPermissionAlwaysAllow => 'Always allow';

  @override
  String get agentPermissionWaiting => 'Waiting for your authorization';

  @override
  String get agentPermissionWriteFailed => 'Could not save permission settings. Please try again.';

  @override
  String get agentAuthorizationPersistenceFailed => 'Permission could not be saved; this operation still follows your choice.';

  @override
  String get agentToolQueryTransactionsDescription => 'View transactions in the current ledger for a selected time range.';

  @override
  String get agentToolSpendingSummaryDescription => 'Summarize spending in the current ledger for a selected time range.';

  @override
  String get agentToolTransactionSummaryDescription => 'Aggregate transactions in the current ledger by type, category, tag, account, or time period.';

  @override
  String get agentToolBudgetStatusDescription => 'View the budget status for the current ledger.';

  @override
  String get agentToolRecurringTransactionsDescription => 'View enabled recurring transactions in the current ledger.';

  @override
  String get agentToolRecordTransactionDescription => 'Record a transaction from the original text you sent.';

  @override
  String get agentToolSaveMemoryDescription => 'Save something you explicitly asked the assistant to remember.';

  @override
  String get agentToolForgetMemoryDescription => 'Delete a saved local memory.';

  @override
  String get agentToolUnknownDescription => 'Run a local Agent tool.';

  @override
  String get agentAuthorizationTitle => 'Allow Agent action?';

  @override
  String agentAuthorizationCurrentLedger(int ledgerId) {
    return 'Ledger: current ledger (ID $ledgerId)';
  }

  @override
  String get agentAuthorizationAllLedgers => 'Ledger: all accessible ledgers';

  @override
  String get agentAuthorizationParameters => 'Information used this time';

  @override
  String get agentAuthorizationNoParameters => 'No parameters need to be shown.';

  @override
  String get agentAuthorizationSourceText => 'Original transaction text';

  @override
  String get agentAuthorizationTimeRange => 'Query time range';

  @override
  String get agentAuthorizationSummaryTypes => 'Transaction types';

  @override
  String get agentAuthorizationSummaryGroupBy => 'Group by';

  @override
  String get agentAuthorizationCategoryIds => 'Category IDs';

  @override
  String get agentAuthorizationTagIds => 'Tag IDs';

  @override
  String get agentAuthorizationAccountIds => 'Account IDs';

  @override
  String get agentAuthorizationMemoryContent => 'Memory content';

  @override
  String get agentAuthorizationMemoryId => 'Memory ID';

  @override
  String get agentAuthorizationDeny => 'Deny';

  @override
  String get agentAuthorizationAllowOnce => 'Allow once';

  @override
  String get agentAuthorizationAlwaysAllow => 'Always allow';

  @override
  String get billCardSuccess => 'Booking Successful';

  @override
  String get billCardUndone => 'Undone';

  @override
  String get billCardAmount => '💰 Amount';

  @override
  String get billCardCategory => '🏷️ Category';

  @override
  String get billCardTime => '📅 Time';

  @override
  String get billCardNote => '📝 Note';

  @override
  String get billCardAccount => '💳 Account';

  @override
  String get billCardTransferAccounts => '🔁 Transfer accounts';

  @override
  String get billCardType => '↕️ Type';

  @override
  String get billCardExpense => 'Expense';

  @override
  String get billCardIncome => 'Income';

  @override
  String get billCardTransfer => 'Transfer';

  @override
  String get billCardCurrency => '💱 Currency';

  @override
  String get billCardTags => '🏷️ Tags';

  @override
  String get billCardUndo => 'Undo';

  @override
  String get billCardEdit => 'Edit';

  @override
  String get donationTitle => 'Donate';

  @override
  String get donationSubtitle => 'Buy me a coffee';

  @override
  String get donationEntrySubtitle => 'Support continued development';

  @override
  String get donationDescription => 'Description';

  @override
  String get donationDescriptionDetail => 'Thank you for using BeeCount! If this app helps you, feel free to buy the developer a coffee as encouragement. Your support is my motivation to keep improving.';

  @override
  String get donationNoFeatures => 'Note: Donations will not unlock any features. All features remain completely free.';

  @override
  String get donationNoProducts => 'No products available';

  @override
  String get donationThankYouTitle => 'Thank You!';

  @override
  String donationThankYouMessage(String productName) {
    return 'Thank you for purchasing $productName! Your support means a lot to me. I will continue to improve BeeCount to make it even better!';
  }

  @override
  String get aiQuickCommandFinancialHealthTitle => 'Financial Health Analysis';

  @override
  String get aiQuickCommandFinancialHealthDesc => 'Analyze income-expense balance and savings rate';

  @override
  String get aiQuickCommandFinancialHealthPrompt => 'Please analyze my financial health based on the following data:\n\n[monthlyStats]\n\n[recentTrends]\n\nPlease provide professional analysis and suggestions from the perspectives of income-expense balance, savings rate, and spending trends. Please respond in English.';

  @override
  String get aiQuickCommandMonthlyExpenseTitle => 'Monthly Expense Summary';

  @override
  String get aiQuickCommandMonthlyExpenseDesc => 'Monthly expense analysis and recommendations';

  @override
  String get aiQuickCommandMonthlyExpensePrompt => 'Please summarize my monthly expenses based on the following data:\n\n[monthlyStats]\n\n[categoryStats]\n\nPlease analyze which categories account for the highest proportion and provide optimization suggestions. Please respond in English.';

  @override
  String get aiQuickCommandCategoryAnalysisTitle => 'Category Analysis';

  @override
  String get aiQuickCommandCategoryAnalysisDesc => 'Analyze spending distribution by category';

  @override
  String get aiQuickCommandCategoryAnalysisPrompt => 'Please analyze my spending by category based on the following data:\n\n[categoryStats]\n\nPlease point out whether there are unreasonable spending ratios and provide optimization suggestions. Please respond in English.';

  @override
  String get aiQuickCommandBudgetPlanningTitle => 'Budget Planning';

  @override
  String get aiQuickCommandBudgetPlanningDesc => 'Smart budget recommendations';

  @override
  String get aiQuickCommandBudgetPlanningPrompt => 'Please help me plan a reasonable budget based on the following data:\n\n[monthlyStats]\n\n[recentTrends]\n\nPlease provide specific budget amounts and execution suggestions for each category. Please respond in English.';

  @override
  String get aiQuickCommandAbnormalExpenseTitle => 'Abnormal Expense Alert';

  @override
  String get aiQuickCommandAbnormalExpenseDesc => 'Identify unusual spending';

  @override
  String get aiQuickCommandAbnormalExpensePrompt => 'Please check if there are any abnormal expenses based on the following data:\n\n[recentTransactions]\n\n[monthlyStats]\n\nPlease identify significantly higher expenses than usual and provide analysis. Please respond in English.';

  @override
  String get aiQuickCommandSavingTipsTitle => 'Saving Tips';

  @override
  String get aiQuickCommandSavingTipsDesc => 'Personalized money-saving suggestions';

  @override
  String get aiQuickCommandSavingTipsPrompt => 'Please provide practical money-saving suggestions based on the following data:\n\n[categoryStats]\n\n[recentTrends]\n\nPlease give 3-5 specific and actionable suggestions. Please respond in English.';

  @override
  String get billCardUnknownLedger => 'Unknown Ledger';

  @override
  String get aiPromptEditTitle => 'Prompt Editor';

  @override
  String get aiPromptEditSubtitle => 'Customize AI bill recognition prompt';

  @override
  String get aiPromptAdvancedSettings => 'Advanced Settings';

  @override
  String get aiAdvancedSettingsDesc => 'Customize the bill recognition prompt';

  @override
  String get aiPromptEditEntry => 'Prompt Editor';

  @override
  String get aiPromptEditEntryDesc => 'Customize AI bill recognition prompt, shareable with others';

  @override
  String get aiPromptVariables => 'Variables';

  @override
  String get aiPromptVariablesHint => 'Tap to view available variables';

  @override
  String get aiPromptContent => 'Prompt Content';

  @override
  String get aiPromptUnsaved => 'Unsaved';

  @override
  String get aiPromptInputHint => 'Enter prompt...';

  @override
  String get aiPromptPreview => 'Preview';

  @override
  String get aiPromptSave => 'Save';

  @override
  String get aiPromptSaved => 'Prompt saved';

  @override
  String get aiPromptResetDefault => 'Reset to Default';

  @override
  String get aiPromptResetConfirmTitle => 'Reset to Default';

  @override
  String get aiPromptResetConfirmMessage => 'Are you sure you want to reset to default prompt? Your custom content will be lost.';

  @override
  String get aiPromptPasted => 'Pasted';

  @override
  String get aiPromptPreviewTitle => 'Prompt Preview';

  @override
  String get aiPromptPreviewNote => 'Preview uses sample data for variables. Real data will be used at runtime.';

  @override
  String get aiPromptVarInputSource => 'Input source description, e.g. \"From the following payment bill text\"';

  @override
  String get aiPromptVarCurrentTime => 'Current date and time, e.g. \"2025-01-15 14:30\"';

  @override
  String get aiPromptVarCurrentDate => 'Current date, e.g. \"2025-01-15\"';

  @override
  String get aiPromptVarOcrText => 'User input text content';

  @override
  String get aiPromptVarCategories => 'Expense and income category list';

  @override
  String get aiPromptVarAccounts => 'User\'s account list (may be empty)';

  @override
  String get aiModelTitle => 'Text Reasoning Model';

  @override
  String get aiVisionModelTitle => 'Vision Model';

  @override
  String get aiModelFast => 'Faster';

  @override
  String get aiModelAccurate => 'Accurate';

  @override
  String aiModelSwitched(String modelName) {
    return 'Switched to $modelName';
  }

  @override
  String get aiCustomBaseUrlHelper => 'Standard chat API or self-hosted service URL, e.g. https://api.example.com/v1';

  @override
  String get aiTextModelTitle => 'Text Model';

  @override
  String get aiAudioModelTitle => 'Audio Model';

  @override
  String get tagManageTitle => 'Tags';

  @override
  String get tagManageSubtitle => 'Manage transaction tags';

  @override
  String get tagManageEmpty => 'No tags yet';

  @override
  String get tagManageEmptyHint => 'Tap + to add a tag';

  @override
  String get tagManageGenerateDefault => 'Generate Default Tags';

  @override
  String get tagManageGenerateDefaultConfirm => 'Generate default tags? Existing tags with the same name will not be overwritten.';

  @override
  String get tagManageGenerateDefaultSuccess => 'Default tags generated';

  @override
  String get tagEditTitle => 'Edit Tag';

  @override
  String get tagAddTitle => 'Add Tag';

  @override
  String get tagNameLabel => 'Tag Name';

  @override
  String get tagNameHint => 'Enter tag name';

  @override
  String get tagNameRequired => 'Tag name is required';

  @override
  String get tagNameDuplicate => 'Tag name already exists';

  @override
  String get tagColorLabel => 'Tag Color';

  @override
  String get tagCreateSuccess => 'Tag created';

  @override
  String get tagUpdateSuccess => 'Tag updated';

  @override
  String get tagDeleteConfirmTitle => 'Delete Tag';

  @override
  String tagDeleteConfirmMessage(String name) {
    return 'Delete tag \"$name\"? This will not affect associated transactions.';
  }

  @override
  String get tagDeleteSuccess => 'Tag deleted';

  @override
  String get tagSelectTitle => 'Select Tags';

  @override
  String get tagSelectHint => 'Multiple selection';

  @override
  String get tagSelectCreateNew => 'Create New Tag';

  @override
  String get tagSelectOwnerManaged => 'Shared ledger tags are managed by the owner';

  @override
  String get tagSelectRecentlyUsed => 'Recently Used';

  @override
  String get tagSelectAllTags => 'All Tags';

  @override
  String tagTransactionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions',
      one: '1 transaction',
    );
    return '$_temp0';
  }

  @override
  String get tagDetailTitle => 'Tag Details';

  @override
  String get tagDetailTotalCount => 'Transactions';

  @override
  String get tagDetailTotalExpense => 'Total Expense';

  @override
  String get tagDetailTotalIncome => 'Total Income';

  @override
  String get tagDetailTransactionList => 'Related Transactions';

  @override
  String get tagDetailNoTransactions => 'No related transactions';

  @override
  String get tagDetailNoTransactionsHint => 'Transactions with this tag will appear here';

  @override
  String get tagNotFound => 'Tag not found';

  @override
  String get tagDefaultMeituan => 'Meituan';

  @override
  String get tagDefaultEleme => 'Eleme';

  @override
  String get tagDefaultTaobao => 'Taobao';

  @override
  String get tagDefaultJD => 'JD.com';

  @override
  String get tagDefaultPDD => 'Pinduoduo';

  @override
  String get tagDefaultStarbucks => 'Starbucks';

  @override
  String get tagDefaultLuckin => 'Luckin Coffee';

  @override
  String get tagDefaultMcDonalds => 'McDonald\'s';

  @override
  String get tagDefaultKFC => 'KFC';

  @override
  String get tagDefaultHema => 'Hema';

  @override
  String get tagDefaultSams => 'Sam\'s Club';

  @override
  String get tagDefaultCostco => 'Costco';

  @override
  String get tagDefaultBusinessTrip => 'Business Trip';

  @override
  String get tagDefaultTravel => 'Travel';

  @override
  String get tagDefaultDining => 'Dining Out';

  @override
  String get tagDefaultOnlineShopping => 'Online Shopping';

  @override
  String get tagDefaultDaily => 'Daily';

  @override
  String get tagDefaultReimbursement => 'Reimbursable';

  @override
  String get tagDefaultRefundable => 'Refundable';

  @override
  String get tagDefaultRefunded => 'Refunded';

  @override
  String get tagDefaultVoiceBilling => 'Voice';

  @override
  String get tagDefaultImageBilling => 'Image';

  @override
  String get tagDefaultCameraBilling => 'Camera';

  @override
  String get tagDefaultAiBilling => 'AI';

  @override
  String get tagShare => 'Share Tags';

  @override
  String get tagImport => 'Import Tags';

  @override
  String get tagClearUnused => 'Clear Unused';

  @override
  String tagShareSuccess(String path) {
    return 'Saved to $path';
  }

  @override
  String get tagShareSubject => 'BeeCount Tags Configuration';

  @override
  String get tagShareFailed => 'Share failed';

  @override
  String get tagImportInvalidFile => 'Please select a YAML file';

  @override
  String get tagImportNoTags => 'No tags found in file';

  @override
  String get tagImportModeTitle => 'Select Import Mode';

  @override
  String get tagImportModeMerge => 'Merge';

  @override
  String get tagImportModeMergeDesc => 'Keep existing tags, add new ones';

  @override
  String get tagImportModeOverwrite => 'Overwrite';

  @override
  String get tagImportModeOverwriteDesc => 'Clear unused tags before import';

  @override
  String get tagImportSuccess => 'Import successful';

  @override
  String get tagImportFailed => 'Import failed';

  @override
  String get tagClearUnusedEmpty => 'No unused tags';

  @override
  String get tagClearUnusedTitle => 'Clear Unused Tags';

  @override
  String tagClearUnusedMessage(int count) {
    return 'Delete $count unused tags?';
  }

  @override
  String tagClearUnusedSuccess(int count) {
    return 'Deleted $count tags';
  }

  @override
  String get tagClearUnusedFailed => 'Clear failed';

  @override
  String get homeSwitchLedger => 'Select Ledger';

  @override
  String get homeManageLedgers => 'Manage Ledgers';

  @override
  String get budgetTitle => 'Budget';

  @override
  String get budgetShowOnHome => 'Show budget on home';

  @override
  String get budgetEmptyHint => 'No budget set yet';

  @override
  String get budgetAddTotal => 'Add Total Budget';

  @override
  String get budgetMonthlyBudget => 'Monthly Budget';

  @override
  String get budgetUsed => 'Used';

  @override
  String get budgetRemaining => 'Remaining';

  @override
  String get budgetReserveToggle => 'Reserve recurring expenses for this period';

  @override
  String get budgetReserved => 'Reserved for recurring expenses';

  @override
  String get budgetDisposable => 'Available to spend';

  @override
  String get budgetReserveUnavailable => 'Recurring expenses cannot be estimated right now';

  @override
  String get budgetReserveDetails => 'Details';

  @override
  String get budgetReserveTitle => 'Reserved expenses';

  @override
  String get budgetReservePending => 'Not yet posted';

  @override
  String budgetReserveCount(int count) {
    return '$count scheduled · Total';
  }

  @override
  String get budgetReserveTotal => 'Total';

  @override
  String get budgetReserveEmpty => 'No pending recurring expenses this period';

  @override
  String get budgetReserveNoItems => 'Only the reserved total is available from this server.';

  @override
  String budgetReserveDays(int days) {
    return '$days days left, including today';
  }

  @override
  String budgetDaysRemaining(int days) {
    return '$days days remaining';
  }

  @override
  String budgetDailyAvailable(String amount) {
    return 'Daily available $amount';
  }

  @override
  String get budgetCategoryBudgets => 'Category Budgets';

  @override
  String get budgetEditTitle => 'Edit Budget';

  @override
  String get budgetAddTitle => 'Add Budget';

  @override
  String get budgetTypeTotalLabel => 'Total Budget';

  @override
  String get budgetTypeCategoryLabel => 'Category Budget';

  @override
  String get budgetAmountLabel => 'Budget Amount';

  @override
  String get budgetAmountHint => 'Enter budget amount';

  @override
  String get budgetCategoryLabel => 'Select Category';

  @override
  String get budgetCategoryHint => 'Select budget category';

  @override
  String get budgetCategoryAlreadySet => 'This category already has a budget. Choose another category.';

  @override
  String get budgetNoAvailableCategory => 'No budget categories available';

  @override
  String get budgetStartDayLabel => 'Start Day';

  @override
  String get budgetPeriodLabel => 'Period';

  @override
  String get budgetSaveSuccess => 'Budget saved';

  @override
  String get budgetDeleteConfirm => 'Delete this budget?';

  @override
  String get budgetDeleteSuccess => 'Budget deleted';

  @override
  String get attachmentAdd => 'Add Image';

  @override
  String get attachmentTakePhoto => 'Take Photo';

  @override
  String get attachmentChooseFromGallery => 'Choose from Gallery';

  @override
  String get attachmentMaxReached => 'Maximum attachments reached';

  @override
  String get attachmentDeleteConfirm => 'Delete this attachment?';

  @override
  String attachmentCount(int count) {
    return '$count images';
  }

  @override
  String get commonDeleted => 'Deleted';

  @override
  String get attachmentExportTitle => 'Export Attachments';

  @override
  String get attachmentExportSubtitle => 'Export all attachments as a compressed file';

  @override
  String get attachmentImportTitle => 'Import Attachments';

  @override
  String get attachmentImportSubtitle => 'Import attachments from a compressed file';

  @override
  String get attachmentExportEmpty => 'No attachments to export';

  @override
  String attachmentExportProgress(int current, int total) {
    return 'Exporting attachments ($current/$total)';
  }

  @override
  String attachmentExportProgressDetail(int attachmentCount, int iconCount, int current, int total) {
    return 'Exporting $attachmentCount attachment(s) + $iconCount icon(s) ($current/$total)';
  }

  @override
  String get attachmentExportSuccess => 'Attachments exported successfully';

  @override
  String attachmentExportSavedTo(String path) {
    return 'Saved to: $path';
  }

  @override
  String get attachmentImportConflictStrategy => 'Conflict Strategy';

  @override
  String get attachmentImportConflictSkip => 'Skip existing attachments';

  @override
  String get attachmentImportConflictOverwrite => 'Overwrite existing attachments';

  @override
  String attachmentImportProgress(int current, int total) {
    return 'Importing attachments ($current/$total)';
  }

  @override
  String attachmentImportResult(int imported, int skipped, int overwritten, int failed) {
    return 'Imported $imported, Skipped $skipped, Overwritten $overwritten, Failed $failed';
  }

  @override
  String get attachmentImportFailed => 'Failed to import attachments';

  @override
  String attachmentArchiveInfo(int count, String date) {
    return '$count attachments, exported on $date';
  }

  @override
  String get attachmentStartImport => 'Start Import';

  @override
  String get attachmentPreview => 'Preview Attachments';

  @override
  String attachmentPreviewSubtitle(int count) {
    return '$count images in total';
  }

  @override
  String get attachmentPreviewEmpty => 'No attachments';

  @override
  String get attachmentExportPreviewTitle => 'Export Preview';

  @override
  String get attachmentImportPreviewTitle => 'Import Preview';

  @override
  String get shortcutsGuide => 'Shortcuts';

  @override
  String get shortcutsGuideDesc => 'Quick access to voice, camera billing, etc.';

  @override
  String get shortcutsIntroTitle => 'Quick Billing';

  @override
  String get shortcutsIntroDesc => 'Use shortcuts to directly open voice billing, camera billing, and other features from your home screen without opening the app first.';

  @override
  String get availableShortcuts => 'Available Shortcuts';

  @override
  String get shortcutVoice => 'Voice Billing';

  @override
  String get shortcutVoiceDesc => 'Quickly record bills by voice';

  @override
  String get shortcutImage => 'Image Billing';

  @override
  String get shortcutImageDesc => 'Recognize bills from gallery images';

  @override
  String get shortcutCamera => 'Camera Billing';

  @override
  String get shortcutCameraDesc => 'Take photos to recognize bills';

  @override
  String get shortcutNewExpense => 'Quick Expense';

  @override
  String get shortcutNewExpenseDesc => 'Open expense entry page directly';

  @override
  String get shortcutNewIncome => 'Quick Income';

  @override
  String get shortcutNewIncomeDesc => 'Open income entry page directly';

  @override
  String get shortcutNewTransfer => 'Quick Transfer';

  @override
  String get shortcutNewTransferDesc => 'Open transfer entry page directly';

  @override
  String get shortcutUrlCopied => 'URL copied to clipboard';

  @override
  String get howToAddShortcut => 'How to Add Shortcuts';

  @override
  String get iosShortcutStep1 => 'Open the Shortcuts app';

  @override
  String get iosShortcutStep2 => 'Tap + in the upper right to create a new shortcut';

  @override
  String get iosShortcutStep3 => 'Add \'Open URL\' action';

  @override
  String get iosShortcutStep4 => 'Paste the copied URL (e.g., beecount://voice)';

  @override
  String get iosShortcutStep5 => 'Save and add to home screen';

  @override
  String get androidShortcutStep1 => 'Download a shortcut creator app (e.g., Shortcut Maker)';

  @override
  String get androidShortcutStep2 => 'Select \'URL Shortcut\'';

  @override
  String get androidShortcutStep3 => 'Paste the copied URL (e.g., beecount://voice)';

  @override
  String get androidShortcutStep4 => 'Set icon and name, then add to home screen';

  @override
  String get shortcutsTip => 'Tips';

  @override
  String get shortcutsTipDesc => 'Shortcuts require AI features. Make sure AI is enabled and API Key is configured.';

  @override
  String get shortcutOpenShortcutsApp => 'Open Shortcuts App';

  @override
  String get shortcutAutoAdd => 'Auto Billing API';

  @override
  String get shortcutAutoAddDesc => 'Automatically create bills via URL parameters. Works great with Shortcuts and automation tools.';

  @override
  String get shortcutAutoAddExample => 'Example URL:';

  @override
  String get shortcutAutoAddParams => 'Supported parameters:';

  @override
  String get shortcutParamAmount => 'Amount (required)';

  @override
  String get shortcutParamType => 'Type: expense / income / transfer';

  @override
  String get shortcutParamCategory => 'Category name (must match existing category)';

  @override
  String get shortcutParamNote => 'Note';

  @override
  String get shortcutParamAccount => 'Account name (must match existing account)';

  @override
  String get shortcutParamTags => 'Tags (comma separated)';

  @override
  String get shortcutParamDate => 'Date (ISO format, e.g., 2024-01-15)';

  @override
  String get quickActionImage => 'Photo Billing';

  @override
  String get quickActionCamera => 'Camera Billing';

  @override
  String get quickActionVoice => 'Voice Billing';

  @override
  String get quickActionAiChat => 'AI Assistant';

  @override
  String get calendarTitle => 'Calendar';

  @override
  String get calendarToday => 'Today';

  @override
  String get calendarNoTransactions => 'No transactions';

  @override
  String get calendarAddTransaction => 'Add entry on this day';

  @override
  String get calendarAddTransactionTooltip => 'Add a record on the selected day';

  @override
  String get commonUncategorized => 'Uncategorized';

  @override
  String get commonSaved => 'Saved';

  @override
  String get aiProviderManageTitle => 'Provider Management';

  @override
  String get aiProviderManageSubtitle => 'Manage AI service providers';

  @override
  String get aiProviderAdd => 'Add Provider';

  @override
  String get aiProviderBuiltIn => 'Built-in';

  @override
  String get aiProviderEmpty => 'No providers configured';

  @override
  String get aiProviderNoApiKey => 'API Key not configured';

  @override
  String get aiProviderTapToEdit => 'Tap to edit';

  @override
  String get aiProviderDeleteTitle => 'Delete Provider';

  @override
  String aiProviderDeleteConfirm(String name) {
    return 'Delete provider \"$name\"? Capabilities using this provider will switch to default.';
  }

  @override
  String get aiProviderDeleted => 'Provider deleted';

  @override
  String get aiProviderEditTitle => 'Edit Provider';

  @override
  String get aiProviderAddTitle => 'Add Provider';

  @override
  String get aiProviderBasicInfo => 'Basic Info';

  @override
  String get aiProviderName => 'Provider Name';

  @override
  String get aiProviderNameHint => 'e.g., SiliconFlow, DeepSeek';

  @override
  String get aiProviderNameRequired => 'Please enter provider name';

  @override
  String get aiProviderBaseUrlRequired => 'Please enter Base URL';

  @override
  String get aiProviderModels => 'Model Configuration';

  @override
  String get aiProviderModelsHint => 'Empty capabilities cannot use this provider';

  @override
  String get aiCapabilityText => 'Text';

  @override
  String get aiCapabilityVision => 'Vision';

  @override
  String get aiCapabilitySpeech => 'Speech';

  @override
  String get aiCapabilitySelectTitle => 'Capability Binding';

  @override
  String get aiCapabilitySelectSubtitle => 'Select provider for each AI capability';

  @override
  String get aiCapabilityTextChat => 'Text Chat';

  @override
  String get aiCapabilityTextChatDesc => 'For AI chat and text bill extraction';

  @override
  String get aiCapabilityImageUnderstand => 'Image Understanding';

  @override
  String get aiCapabilityImageUnderstandDesc => 'For image bill recognition';

  @override
  String get aiCapabilitySpeechToText => 'Speech to Text';

  @override
  String get aiCapabilitySpeechToTextDesc => 'For voice billing';

  @override
  String get aiProviderTestRun => 'Tap to test';

  @override
  String get aiProviderTestRunning => 'Testing...';

  @override
  String get aiProviderTestSuccess => 'Test passed';

  @override
  String get aiProviderTestFailed => 'Test failed';

  @override
  String get aiProviderTestAll => 'Test All';

  @override
  String get aiProviderTestAllRetry => 'Retry Test';

  @override
  String get aiModelInputHelper => 'Leave empty to use default model';

  @override
  String get syncPreviewTitle => 'Sync Preview';

  @override
  String get syncPreviewSelectAll => 'Select All';

  @override
  String get syncPreviewDeselectAll => 'Deselect All';

  @override
  String get syncPreviewAdded => 'Added';

  @override
  String get syncPreviewModified => 'Modified';

  @override
  String get syncPreviewDeleted => 'Deleted';

  @override
  String syncPreviewAddedCount(int count) {
    return '$count added';
  }

  @override
  String syncPreviewModifiedCount(int count) {
    return '$count modified';
  }

  @override
  String syncPreviewDeletedCount(int count) {
    return '$count deleted';
  }

  @override
  String syncPreviewApply(int count) {
    return 'Apply $count items';
  }

  @override
  String get syncPreviewEmpty => 'Cloud data matches local, no sync needed';

  @override
  String get syncPreviewOldFormat => 'Old cloud format, full replace required';

  @override
  String get syncPreviewOldFormatMessage => 'Cloud data does not contain sync IDs. Local data will be cleared and re-imported from cloud.';

  @override
  String syncPreviewApplied(int count) {
    return 'Applied $count changes';
  }

  @override
  String get cloudSyncGuideTitle => 'Cloud Sync Guide';

  @override
  String get cloudSyncGuideGotIt => 'Got it';

  @override
  String get cloudSyncGuideHowItWorks => 'How it works';

  @override
  String get cloudSyncGuideHowItem1 => 'Upload: packages all current ledger data and uploads to cloud, replacing old cloud data';

  @override
  String get cloudSyncGuideHowItem2 => 'Download: fetches cloud data and compares with local records one by one — you choose which changes to apply';

  @override
  String get cloudSyncGuideHowItem3 => 'The cloud always stores only the last uploaded snapshot, no version history';

  @override
  String get cloudSyncGuideCorrect => 'Correct usage';

  @override
  String get cloudSyncGuideCorrectItem1 => 'Edit on one device at a time, upload when done';

  @override
  String get cloudSyncGuideCorrectItem2 => 'Download on the new device before starting to edit';

  @override
  String get cloudSyncGuideCorrectItem3 => 'Review the preview carefully before applying changes';

  @override
  String get cloudSyncGuideCorrectItem4 => 'Follow the pattern: edit → upload → switch device → download → edit';

  @override
  String get cloudSyncGuideWrong => 'What to avoid';

  @override
  String get cloudSyncGuideWrongItem1 => 'Editing the same ledger on two devices simultaneously — the later upload overwrites the earlier one';

  @override
  String get cloudSyncGuideWrongItem2 => 'Downloading immediately after upload — cloud services may have seconds to minutes of sync delay, wait a moment';

  @override
  String get cloudSyncGuideWrongItem3 => 'Going long periods without syncing then downloading many changes at once — easy to miss important differences';

  @override
  String get cloudSyncGuideLimitations => 'Known limitations';

  @override
  String get cloudSyncGuideLimitItem1 => 'Not real-time: requires manually tapping upload and download';

  @override
  String get cloudSyncGuideLimitItem2 => 'No conflict merging: does not auto-merge edits from both sides — last upload wins';

  @override
  String get cloudSyncGuideLimitItem3 => 'Cloud service delay: uploaded files may take seconds to minutes before other devices can read them, depending on your cloud provider';

  @override
  String get cloudSyncGuideLimitItem4 => 'Excludes attachments: transaction image attachments are not synced — export separately via Data Management';

  @override
  String get mineMultiDeviceSyncTitle => 'Multi-device Sync';

  @override
  String get mineMultiDeviceSyncSubtitle => 'Auto-check cloud changes when entering page';

  @override
  String get appLockTitle => 'App Lock';

  @override
  String get appLockDesc => 'PIN & biometric to protect privacy';

  @override
  String get appLockEnable => 'Enable App Lock';

  @override
  String get appLockEnableDesc => 'Require authentication on launch and resume';

  @override
  String get appLockSetPin => 'Set PIN';

  @override
  String get appLockChangePin => 'Change PIN';

  @override
  String get appLockVerifyPin => 'Verify PIN';

  @override
  String get appLockVerifyCurrentPin => 'Enter current PIN';

  @override
  String get appLockSetNewPin => 'Set new PIN';

  @override
  String get appLockConfirmPin => 'Confirm PIN';

  @override
  String get appLockEnterPin => 'Enter PIN';

  @override
  String get appLockPinSetSuccess => 'PIN set successfully';

  @override
  String get appLockDisabled => 'App Lock disabled';

  @override
  String get appLockBiometric => 'Biometric Unlock';

  @override
  String get appLockBiometricDesc => 'Use Face ID or fingerprint to unlock';

  @override
  String get appLockBiometricReason => 'Verify identity to unlock Bee Accounting';

  @override
  String get appLockTimeout => 'Auto-lock Timeout';

  @override
  String get appLockTimeoutImmediate => 'Immediately';

  @override
  String get appLockTimeout1Min => 'After 1 minute';

  @override
  String get appLockTimeout5Min => 'After 5 minutes';

  @override
  String get appLockTimeout15Min => 'After 15 minutes';

  @override
  String get creditCardSettings => 'Credit Card Settings';

  @override
  String get accountTabValuation => 'Valuation';

  @override
  String get creditCardDaysRequired => 'Please select billing & due dates';

  @override
  String get creditLimit => 'Credit Limit';

  @override
  String get creditLimitHint => 'Enter credit limit';

  @override
  String get billingDay => 'Billing Day';

  @override
  String get paymentDueDay => 'Payment Due Day';

  @override
  String get creditUsed => 'Used';

  @override
  String get creditAvailable => 'Est. available';

  @override
  String get creditCardOwed => 'Current debt';

  @override
  String dayOfMonth(int day) {
    return '${day}th of each month';
  }

  @override
  String get creditCardReminderTitle => 'Payment Reminder';

  @override
  String get creditCardReminderDesc => 'Remind before payment due date';

  @override
  String creditCardReminderDaysBefore(int days) {
    return '$days days before';
  }

  @override
  String get creditCardInitialBalanceHint => 'Current debt (negative number)';

  @override
  String get selectDay => 'Select Day';

  @override
  String get accountBankName => 'Bank';

  @override
  String get accountBankNameHint => 'e.g. ICBC';

  @override
  String get accountCardLastFour => 'Last 4 Digits';

  @override
  String get accountCardLastFourHint => 'e.g. 1234';

  @override
  String get accountNote => 'Note';

  @override
  String get accountNoteHint => 'Add a note';

  @override
  String get accountMetaInfo => 'Account Info';

  @override
  String get accountBalanceTrend => 'Balance Trend';

  @override
  String get accountCategoryBreakdown => 'Category Breakdown';

  @override
  String get accountCategoryExpense => 'Expense';

  @override
  String get accountCategoryIncome => 'Income';

  @override
  String get accountNoMoreData => 'No more data';

  @override
  String get totalAssets => 'Total Assets';

  @override
  String get totalLiabilities => 'Total Liabilities';

  @override
  String get assetAccounts => 'Asset Accounts';

  @override
  String get liabilityAccounts => 'Liability Accounts';

  @override
  String get assetComposition => 'Asset Composition';

  @override
  String get accountTypeInvestment => 'Investment';

  @override
  String get accountTypeLoan => 'Loan';

  @override
  String get accountTypeReceivable => 'Receivable';

  @override
  String get accountTypeRealEstate => 'Real Estate';

  @override
  String get accountTypeVehicle => 'Vehicle';

  @override
  String get accountTypeInsurance => 'Insurance';

  @override
  String get accountTypeSocialFund => 'Social Fund';

  @override
  String get valuationCurrentValue => 'Current Valuation';

  @override
  String get valuationCurrentDebt => 'Current Debt';

  @override
  String get valuationUpdateValue => 'Update Valuation';

  @override
  String get valuationUpdateDebt => 'Update Debt';

  @override
  String valuationLastUpdated(String date) {
    return 'Last updated: $date';
  }

  @override
  String get valuationAccountHint => 'Enter current valuation';

  @override
  String get valuationDebtHint => 'Enter current debt amount';

  @override
  String get accountGroupTradable => 'Daily Accounts';

  @override
  String get accountGroupValuation => 'Assets/Liabilities';

  @override
  String creditCardBillingInfo(int billingDay, int paymentDueDay) {
    return 'Bills on ${billingDay}th · Due on ${paymentDueDay}th';
  }

  @override
  String creditCardDaysUntilPayment(int days) {
    return '$days days until payment due';
  }

  @override
  String get creditCardPaymentDueToday => 'Payment due today';

  @override
  String get creditCardQuickRepay => 'Record Repayment';

  @override
  String get budgetManagement => 'Budget';

  @override
  String get budgetManagementDesc => 'Set monthly budget and control spending';

  @override
  String get budgetSetupHint => 'Set a budget to control monthly spending';

  @override
  String get budgetSetupAction => 'Set up';

  @override
  String cloudSyncPushConflicts(int count) {
    return 'Cloud retained its version for $count conflicting edit(s).';
  }

  @override
  String cloudSyncPushUnconfirmed(int count) {
    return '$count change(s) have not been confirmed and remain queued.';
  }

  @override
  String get syncPullBlocked => 'Cloud updates blocked';

  @override
  String syncPullInvalidField(String field) {
    return 'Couldn’t read the $field for this transaction';
  }

  @override
  String syncPullAmbiguousName(String field) {
    return 'Several $field have the same name. We can’t tell which one this transaction uses.';
  }

  @override
  String get syncPullInvalidFormat => 'This device couldn’t read part of the cloud update';

  @override
  String get syncPullMultipleMatches => 'Several records match. We can’t tell which one to use.';

  @override
  String get syncPullUnknownError => 'This device couldn’t save the cloud update. The cause is unknown.';

  @override
  String get syncPullTransaction => 'Transaction';

  @override
  String syncPullTransactionTime(String time) {
    return 'Transaction time $time';
  }

  @override
  String get syncPullImpact => 'Incoming updates are paused for all ledgers. You can still record transactions on this device.';

  @override
  String get syncHealthTitle => 'Sync status';

  @override
  String get cloudSyncHelpTitle => 'How sync works · Why it sometimes stalls';

  @override
  String get cloudSyncHelpModesTitle => 'Three sync modes';

  @override
  String get cloudSyncHelpModesBody => '• Incremental (automatic, everyday): after you add or edit an entry, only that change is uploaded/downloaded automatically — fast, no manual action. This is what runs all the time.\n• Full upload: the first time you enable cloud sync, or when the cloud has no data for this ledger yet, all local data is pushed to the cloud at once.\n• Full download: on a new device, after a reinstall, or when local is empty, all data is pulled down from the cloud.';

  @override
  String get cloudSyncHelpWhenFullTitle => 'When does a full sync happen?';

  @override
  String get cloudSyncHelpWhenFullBody => 'A full sync only triggers automatically when one side is empty (first enabling cloud sync / new device / reinstall / after clearing local or cloud data). As long as both sides have data, sync stays incremental and never restarts on its own. To force a full re-sync, you must first clear the data on the corresponding side.';

  @override
  String get cloudSyncHelpStuckTitle => 'Why sync sometimes stalls';

  @override
  String get cloudSyncHelpStuckBody => '• Full upload/download does NOT support resume: if the network drops or the app is killed in the background, it starts over from scratch instead of continuing. For large data, use a stable network (Wi-Fi recommended) and let it finish without switching away.\n• Incremental sync is resume-safe and unaffected in everyday use.';

  @override
  String get cloudSyncHelpTroubleshootTitle => 'Troubleshooting';

  @override
  String get cloudSyncHelpTroubleshootBody => '• First, pull down on this page to run a Deep Check and compare local vs cloud.\n• Still stuck? Open the Log Center to view sync logs (including failure reasons) for reporting.';

  @override
  String get cloudSyncHelpOpenLogCenter => 'Open Log Center';

  @override
  String syncHealthCheckFailed(String msg) {
    return 'Check failed: $msg';
  }

  @override
  String get syncHealthHasDiff => 'Diff detected; auto-synced';

  @override
  String get syncHealthInSync => 'Local matches cloud';

  @override
  String get syncHealthGroupCurrentLedger => 'Current ledger';

  @override
  String get syncHealthGroupAll => 'All ledgers';

  @override
  String get syncHealthRowTx => 'Transactions';

  @override
  String get syncHealthRowAttachment => 'Attachments';

  @override
  String get syncHealthRowCategoryIcon => 'Category icons';

  @override
  String get syncHealthRowBudget => 'Budgets';

  @override
  String get syncHealthRowAccount => 'Accounts';

  @override
  String get syncHealthRowCategory => 'Categories';

  @override
  String get syncHealthRowTag => 'Tags';

  @override
  String get syncHealthRowUnpushed => 'Pending pushes';

  @override
  String syncHealthRecentConflicts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In the past 7 days, Cloud could not accept $count local edits because of version conflicts.',
      one: 'In the past 7 days, Cloud could not accept 1 local edit because of a version conflict.',
    );
    return '$_temp0';
  }

  @override
  String syncHealthValue(int local, int remote) {
    return 'Local $local · Cloud $remote';
  }

  @override
  String syncHealthValueRemoteMissing(int local) {
    return 'Local $local · Cloud —';
  }

  @override
  String get twofaChallengeTitle => 'Two-factor authentication';

  @override
  String get twofaMethodTotp => 'Code';

  @override
  String get twofaMethodRecovery => 'Recovery code';

  @override
  String get twofaTotpHint => 'Enter the 6-digit code from your authenticator app (Google Authenticator / 1Password / Authy / etc).';

  @override
  String get twofaRecoveryHint => 'Enter a recovery code saved when you enabled 2FA (e.g. abcd-efgh). Each code works once.';

  @override
  String get twofaTotpInputPlaceholder => '6-digit code';

  @override
  String get twofaRecoveryInputPlaceholder => 'Recovery code';

  @override
  String twofaCountdown(String time) {
    return 'Time remaining $time';
  }

  @override
  String get twofaVerifyButton => 'Verify';

  @override
  String get twofaStatusTitle => 'Two-factor authentication';

  @override
  String get twofaStatusEnabled => 'Enabled ✓';

  @override
  String get twofaStatusDisabled => 'Not enabled';

  @override
  String twofaStatusEnabledAt(String date) {
    return 'Enabled on $date';
  }

  @override
  String get twofaStatusManageHint => 'Manage from the Web app (enable / disable / regenerate recovery codes)';

  @override
  String get twofaStatusOpenWeb => 'Enable on the Web app →';

  @override
  String get sharedRoleOwner => 'Owner';

  @override
  String get sharedRoleEditor => 'Editor';

  @override
  String get sharedRoleViewer => 'Viewer';

  @override
  String get commonCopied => 'Copied';

  @override
  String get commonRemove => 'Remove';

  @override
  String get sharedJoinPageTitle => 'Join shared ledger';

  @override
  String get sharedJoinPageSubtitle => 'Enter an invite code or tap a shared link';

  @override
  String get sharedJoinEnterCode => 'Enter invite code';

  @override
  String get sharedJoinEnterCodeHint => '6 uppercase letters / digits. You can also tap a share link to skip this step.';

  @override
  String get sharedJoinPreviewButton => 'Verify code';

  @override
  String get sharedJoinAcceptButton => 'Join';

  @override
  String sharedJoinInvitedBy(String name) {
    return '$name invited you to join';
  }

  @override
  String sharedJoinRoleLine(String role) {
    return 'Role: $role';
  }

  @override
  String sharedJoinExpiresInMinutes(int n) {
    return 'Expires in $n min';
  }

  @override
  String sharedJoinExpiresInHours(int n) {
    return 'Expires in ${n}h';
  }

  @override
  String sharedJoinExpiresInDays(int n) {
    return 'Expires in ${n}d';
  }

  @override
  String sharedJoinSuccess(String name) {
    return 'Joined \"$name\"';
  }

  @override
  String get sharedJoinCodeFormatError => 'Invite code must be 6 letters/digits.';

  @override
  String get sharedJoinInvalidOrExpired => 'Invite code is invalid or expired. Ask the inviter for a new one.';

  @override
  String get sharedJoinAlreadyMember => 'You are already a member of this ledger.';

  @override
  String get sharedJoinMemberLimit => 'This ledger has reached its member limit. Ask the owner.';

  @override
  String get sharedInvitePageTitle => 'Invite new member';

  @override
  String get sharedInviteFormRole => 'Role';

  @override
  String get sharedInviteFormExpiry => 'Valid for';

  @override
  String sharedInviteExpiryHours(int n) {
    return '$n h';
  }

  @override
  String sharedInviteExpiryDays(int n) {
    return '$n day';
  }

  @override
  String get sharedInviteGenerate => 'Generate invite code';

  @override
  String get sharedInviteGenerateAnother => 'Generate another code';

  @override
  String get sharedInviteCopyCode => 'Copy code';

  @override
  String get sharedInviteCopyLink => 'Copy link';

  @override
  String get sharedInviteShareLink => 'Share link';

  @override
  String sharedInviteExpiresAt(String dt) {
    return 'Expires at $dt';
  }

  @override
  String get sharedInviteWarning => '⚠️ Don\'t post invite codes to public groups / social. Anyone with the code can join. Revoke and regenerate from Members if leaked.';

  @override
  String get sharedInviteInstruction => 'Send the code or short link to the other person. After they install BeeCount, they can tap the link or enter the code from \"Me → Join shared ledger\".';

  @override
  String sharedInviteShareText(String ledger, String code, String url) {
    return 'I\'m inviting you to BeeCount shared ledger \"$ledger\".\n\nCode: $code\nLink: $url\n\nTap the link, or open BeeCount → Me → Join shared ledger and enter this code.';
  }

  @override
  String get sharedMembersPageTitle => 'Members';

  @override
  String get sharedMembersYou => 'you';

  @override
  String get sharedMembersInviteCta => 'Invite new member';

  @override
  String get sharedMembersLeaveCta => 'Leave ledger';

  @override
  String get sharedMembersLeaveTitle => 'Leave ledger';

  @override
  String sharedMembersLeaveConfirm(String name) {
    return 'After leaving \"$name\" you won\'t be able to access its transactions. Continue?';
  }

  @override
  String get sharedMembersLeaveDone => 'Left the ledger';

  @override
  String get sharedMembersRemoveTitle => 'Remove member';

  @override
  String get sharedMembersRemoveCta => 'Remove this member';

  @override
  String sharedMembersRemoveConfirm(String name) {
    return 'Remove $name? They will immediately lose access to this ledger.';
  }

  @override
  String get sharedMembersRemoved => 'Member removed';

  @override
  String get sharedMembersTransferTitle => 'Transfer ownership';

  @override
  String get sharedMembersTransferTo => 'Transfer to this member';

  @override
  String sharedMembersTransferConfirm(String name) {
    return 'Transfer ownership to $name? You will become an editor and can no longer invite, rename, or delete the ledger.';
  }

  @override
  String get sharedMembersTransferConfirmCta => 'Transfer';

  @override
  String get sharedMembersTransferDone => 'Ownership transferred';

  @override
  String sharedTxRecordedBy(String name) {
    return 'recorded by $name';
  }

  @override
  String sharedTxCreatedBy(String name) {
    return 'Created by $name';
  }

  @override
  String sharedTxEditedBy(String name) {
    return 'Last edited by $name';
  }

  @override
  String sharedTxCreatedAndEditedBy(String name) {
    return 'Created and edited by $name';
  }

  @override
  String get sharedRequiresCloudSync => 'Please enable cloud sync first';

  @override
  String get sharedMembersStatsTitle => 'Member balances';

  @override
  String get sharedMembersStatsEmpty => 'No transactions yet';

  @override
  String get sharedMembersStatsLoading => 'Loading…';

  @override
  String get sharedMembersStatsIncome => 'Income';

  @override
  String get sharedMembersStatsExpense => 'Expense';

  @override
  String sharedMembersStatsTxCount(int count) {
    return '$count tx';
  }

  @override
  String get maintenanceOrphanCleanupTitle => 'Data Cleanup';

  @override
  String get maintenanceOrphanCleanupSubtitle => 'Detect and clean local orphan data';

  @override
  String get maintenanceOrphanRescan => 'Rescan';

  @override
  String get maintenanceOrphanEmpty => 'Local data is clean, no orphan data found';

  @override
  String get maintenanceOrphanGroupDb => 'Database orphans';

  @override
  String get maintenanceOrphanGroupFile => 'File orphans';

  @override
  String get maintenanceOrphanGroupSync => 'Sync state orphans';

  @override
  String maintenanceOrphanSummary(int count) {
    return 'Found $count issue(s)';
  }

  @override
  String maintenanceOrphanSummarySize(String size) {
    return 'Reclaimable space ~ $size';
  }

  @override
  String get maintenanceOrphanSelectAll => 'Select all';

  @override
  String get maintenanceOrphanDeselectAll => 'Deselect all';

  @override
  String get maintenanceOrphanDeleteOne => 'Delete this';

  @override
  String maintenanceOrphanSelectedHint(int count) {
    return '$count selected';
  }

  @override
  String get maintenanceOrphanCleanSelected => 'Clean selected';

  @override
  String get maintenanceOrphanConfirmTitle => 'Confirm cleanup';

  @override
  String maintenanceOrphanConfirmDeleteOne(String title) {
    return 'Delete \"$title\"? This cannot be undone.';
  }

  @override
  String maintenanceOrphanConfirmDeleteBatch(int count) {
    return 'Delete the $count selected item(s)? This cannot be undone.';
  }

  @override
  String maintenanceOrphanCleanSuccess(int count) {
    return 'Cleaned $count item(s)';
  }

  @override
  String maintenanceOrphanCleanPartial(int ok, int fail) {
    return 'Cleaned $ok item(s), $fail failed';
  }

  @override
  String get syncProgressTitle => 'Syncing';

  @override
  String syncProgressCount(int applied, int total) {
    return '$applied / $total';
  }

  @override
  String get exchangeRatePageTitle => 'Exchange Rates';

  @override
  String get exchangeRateEntrySubtitle => 'Auto-fetched rates with manual override';

  @override
  String get baseCurrencyLabel => 'Primary Currency';

  @override
  String get rateSourceAuto => 'Auto';

  @override
  String get rateSourceManual => 'Manual';

  @override
  String rateUpdatedAt(String date) {
    return 'Updated $date';
  }

  @override
  String get rateNotFetched => 'Not fetched';

  @override
  String get rateTapToSet => 'Tap to set manually';

  @override
  String get rateEditTitle => 'Edit Rate';

  @override
  String rateInverseHint(String base, String rate, String quote) {
    return 'Inverse: 1 $base ≈ $rate $quote';
  }

  @override
  String get rateResetToAuto => 'Reset to auto';

  @override
  String get rateRefreshSuccess => 'Rates updated';

  @override
  String get rateRefreshFailed => 'Fetch failed, you can set rates manually';

  @override
  String get ratesEmptyHint => 'Rates appear here once your accounts use different currencies';

  @override
  String get rateDisclaimer => 'Source: open exchange-rate data, updated daily. Conversion is for reference only and may differ from bank rates.';

  @override
  String convertedNetWorth(String currency) {
    return 'Net worth (in $currency)';
  }

  @override
  String convertedFootnote(String date) {
    return 'Converted at $date rates, tap to manage';
  }

  @override
  String convertedPartialWarning(String currencies) {
    return '$currencies not converted, tap to set rates';
  }

  @override
  String get unconvertedBadge => 'Not converted';

  @override
  String get commonDetail => 'Detail';

  @override
  String get conversionDetailTitle => 'Conversion Details';

  @override
  String get assetConversionToggle => 'Convert to primary currency';

  @override
  String rateManualApplied(int count) {
    return 'Applied $count manual rates';
  }

  @override
  String get netWorthTrendTitle => 'Net Worth Trend';

  @override
  String get netWorthTrend3M => '3M';

  @override
  String get netWorthTrend6M => '6M';

  @override
  String get netWorthTrend12M => '12M';

  @override
  String get netWorthTrendAll => 'All';

  @override
  String get netWorthTrendLineNet => 'Net Worth';

  @override
  String get netWorthTrendLineAssets => 'Total Assets';

  @override
  String get netWorthTrendLineLiabilities => 'Total Liabilities';

  @override
  String get netWorthTrendMultiCurrencyNote => 'Converted to the base currency at current rates. Accounts without a rate are excluded.';

  @override
  String get txFlagExcludeFromStats => 'Exclude from income/expense';

  @override
  String get txFlagExcludeFromBudget => 'Exclude from budget';

  @override
  String get txFlagMoreOptions => 'More options';

  @override
  String get txFlagDialogTitle => 'Transaction flags';

  @override
  String get txFlagExcludeFromStatsHint => 'Excluded from stats, still counts toward balance';

  @override
  String get txFlagExcludeFromBudgetHint => 'Doesn\'t count against your budget';

  @override
  String get txFlagExcludedTag => 'Excluded';

  @override
  String get txFlagBudgetExcludedTag => 'No budget';

  @override
  String get txCurrencyLabel => 'Currency';

  @override
  String get txRateLabel => 'Rate';

  @override
  String get transactionDoubleTapHint => 'Double tap';

  @override
  String get transactionSavedNextCategory => 'Saved. Choose another category.';

  @override
  String txConvertedPreview(Object amount, Object currency) {
    return '≈ $amount $currency';
  }

  @override
  String get txRateMissingHint => 'Please enter the rate for this entry before saving';

  @override
  String get txCrossCurrencyTransferBlocked => 'Cross-currency transfers are not supported yet. Record two entries or use same-currency accounts.';

  @override
  String get ledgerBaseCurrencyLabel => 'Primary currency';

  @override
  String statsConvertedFootnote(Object currency) {
    return 'Includes foreign currency, converted to $currency at entry-time rates';
  }

  @override
  String get ledgerCurrencyChangeRecalcHint => 'Changing the base currency will reconvert all history at current rates';

  @override
  String get recalcForeignTxBanner => 'Unconverted foreign-currency transactions detected in this ledger';

  @override
  String get recalcForeignTxAction => 'Reconvert at current rates';

  @override
  String recalcForeignTxDone(int count) {
    return 'Reconverted $count foreign-currency transactions';
  }

  @override
  String get txCurrencyPickerTitle => 'Select currency';

  @override
  String recalcSyncCountHint(int count) {
    return '$count transactions will be reconverted and synced';
  }

  @override
  String get exportCsvHeaderCurrency => 'Currency';

  @override
  String get importFieldCurrency => 'Currency';

  @override
  String get currencyMOP => 'Macau Pataca';

  @override
  String get currencyMNT => 'Mongolian Tughrik';

  @override
  String get currencyKPW => 'North Korean Won';

  @override
  String get currencyKHR => 'Cambodian Riel';

  @override
  String get currencyLAK => 'Lao Kip';

  @override
  String get currencyBND => 'Bruneian Dollar';

  @override
  String get currencyNPR => 'Nepalese Rupee';

  @override
  String get currencyBTN => 'Bhutanese Ngultrum';

  @override
  String get currencyMVR => 'Maldivian Rufiyaa';

  @override
  String get currencyAFN => 'Afghan Afghani';

  @override
  String get currencyUZS => 'Uzbekistani Som';

  @override
  String get currencyTJS => 'Tajikistani Somoni';

  @override
  String get currencyTMT => 'Turkmenistani Manat';

  @override
  String get currencyKGS => 'Kyrgyzstani Som';

  @override
  String get currencyQAR => 'Qatari Riyal';

  @override
  String get currencyKWD => 'Kuwaiti Dinar';

  @override
  String get currencyBHD => 'Bahraini Dinar';

  @override
  String get currencyOMR => 'Omani Rial';

  @override
  String get currencyJOD => 'Jordanian Dinar';

  @override
  String get currencyLBP => 'Lebanese Pound';

  @override
  String get currencyIQD => 'Iraqi Dinar';

  @override
  String get currencyIRR => 'Iranian Rial';

  @override
  String get currencyYER => 'Yemeni Rial';

  @override
  String get currencySYP => 'Syrian Pound';

  @override
  String get currencyGEL => 'Georgian Lari';

  @override
  String get currencyAMD => 'Armenian Dram';

  @override
  String get currencyAZN => 'Azerbaijan Manat';

  @override
  String get currencyRON => 'Romanian Leu';

  @override
  String get currencyBGN => 'Bulgarian Lev';

  @override
  String get currencyRSD => 'Serbian Dinar';

  @override
  String get currencyISK => 'Icelandic Krona';

  @override
  String get currencyMDL => 'Moldovan Leu';

  @override
  String get currencyALL => 'Albanian Lek';

  @override
  String get currencyMKD => 'Macedonian Denar';

  @override
  String get currencyBAM => 'Bosnian Convertible Mark';

  @override
  String get currencyGIP => 'Gibraltar Pound';

  @override
  String get currencyGTQ => 'Guatemalan Quetzal';

  @override
  String get currencyHNL => 'Honduran Lempira';

  @override
  String get currencyNIO => 'Nicaraguan Cordoba';

  @override
  String get currencyCRC => 'Costa Rican Colon';

  @override
  String get currencyPAB => 'Panamanian Balboa';

  @override
  String get currencyDOP => 'Dominican Peso';

  @override
  String get currencyCUP => 'Cuban Peso';

  @override
  String get currencyJMD => 'Jamaican Dollar';

  @override
  String get currencyTTD => 'Trinidadian Dollar';

  @override
  String get currencyBSD => 'Bahamian Dollar';

  @override
  String get currencyBBD => 'Barbadian or Bajan Dollar';

  @override
  String get currencyBZD => 'Belizean Dollar';

  @override
  String get currencyHTG => 'Haitian Gourde';

  @override
  String get currencyXCD => 'East Caribbean Dollar';

  @override
  String get currencyKYD => 'Caymanian Dollar';

  @override
  String get currencyAWG => 'Aruban or Dutch Guilder';

  @override
  String get currencyANG => 'Dutch Guilder';

  @override
  String get currencyBMD => 'Bermudian Dollar';

  @override
  String get currencyUYU => 'Uruguayan Peso';

  @override
  String get currencyPYG => 'Paraguayan Guarani';

  @override
  String get currencyBOB => 'Bolivian Bolíviano';

  @override
  String get currencyVES => 'Venezuelan Bolívar';

  @override
  String get currencyGYD => 'Guyanese Dollar';

  @override
  String get currencySRD => 'Surinamese Dollar';

  @override
  String get currencyFJD => 'Fijian Dollar';

  @override
  String get currencyPGK => 'Papua New Guinean Kina';

  @override
  String get currencySBD => 'Solomon Islander Dollar';

  @override
  String get currencyTOP => 'Tongan Pa\'anga';

  @override
  String get currencyVUV => 'Ni-Vanuatu Vatu';

  @override
  String get currencyWST => 'Samoan Tala';

  @override
  String get currencyXPF => 'CFP Franc';

  @override
  String get currencyKES => 'Kenyan Shilling';

  @override
  String get currencyGHS => 'Ghanaian Cedi';

  @override
  String get currencyMAD => 'Moroccan Dirham';

  @override
  String get currencyDZD => 'Algerian Dinar';

  @override
  String get currencyTND => 'Tunisian Dinar';

  @override
  String get currencyLYD => 'Libyan Dinar';

  @override
  String get currencyETB => 'Ethiopian Birr';

  @override
  String get currencyUGX => 'Ugandan Shilling';

  @override
  String get currencyTZS => 'Tanzanian Shilling';

  @override
  String get currencyRWF => 'Rwandan Franc';

  @override
  String get currencyXAF => 'Central African CFA Franc';

  @override
  String get currencyXOF => 'West African CFA Franc';

  @override
  String get currencyMUR => 'Mauritian Rupee';

  @override
  String get currencyBWP => 'Botswana Pula';

  @override
  String get currencyNAD => 'Namibian Dollar';

  @override
  String get currencyZMW => 'Zambian Kwacha';

  @override
  String get currencyMWK => 'Malawian Kwacha';

  @override
  String get currencyMZN => 'Mozambican Metical';

  @override
  String get currencyAOA => 'Angolan Kwanza';

  @override
  String get currencyCDF => 'Congolese Franc';

  @override
  String get currencyGMD => 'Gambian Dalasi';

  @override
  String get currencyGNF => 'Guinean Franc';

  @override
  String get currencyLRD => 'Liberian Dollar';

  @override
  String get currencySLE => 'Sierra Leonean Leone';

  @override
  String get currencySDG => 'Sudanese Pound';

  @override
  String get currencySSP => 'South Sudanese Pound';

  @override
  String get currencySOS => 'Somali Shilling';

  @override
  String get currencyDJF => 'Djiboutian Franc';

  @override
  String get currencyERN => 'Eritrean Nakfa';

  @override
  String get currencyBIF => 'Burundian Franc';

  @override
  String get currencyCVE => 'Cape Verdean Escudo';

  @override
  String get currencySTN => 'Sao Tomean Dobra';

  @override
  String get currencySCR => 'Seychellois Rupee';

  @override
  String get currencyKMF => 'Comorian Franc';

  @override
  String get currencyLSL => 'Basotho Loti';

  @override
  String get currencySZL => 'Swazi Lilangeni';

  @override
  String get currencyMGA => 'Malagasy Ariary';

  @override
  String get currencyMRU => 'Mauritanian Ouguiya';

  @override
  String get agentAssistantSettingsTitle => 'AI Assistant';

  @override
  String get agentAssistantSettingsSubtitle => 'Manage how the assistant uses local data and tools.';

  @override
  String get agentAssistantPermissionsEntry => 'Permissions';

  @override
  String get agentAssistantPermissionsEntryDescription => 'Choose when data-changing tools need your approval.';

  @override
  String get agentAssistantMemoryEntry => 'Local memory';

  @override
  String get agentAssistantMemoryEntryDescription => 'View and remove memories kept only on this device.';

  @override
  String get agentAssistantActivityEntry => 'Recent activity';

  @override
  String get agentAssistantActivityEntryDescription => 'Review local tool calls and their outcomes.';

  @override
  String get agentExecutionDepthEntry => 'Execution depth';

  @override
  String get agentExecutionDepthEntryDescription => 'Higher limits can handle more steps but may take longer.';

  @override
  String agentExecutionDepthSelected(int turns) {
    return 'Up to $turns model turns';
  }

  @override
  String get agentExecutionDepthChooseTitle => 'Execution depth';

  @override
  String get agentExecutionDepthQuick => 'Quick';

  @override
  String get agentExecutionDepthStandard => 'Standard';

  @override
  String get agentExecutionDepthDeep => 'Deep';

  @override
  String get agentExecutionDepthCustom => 'Custom';

  @override
  String get agentMemoryTitle => 'Local memory';

  @override
  String get agentMemoryIntro => 'These memories stay on this device and apply only to the current ledger.';

  @override
  String get agentMemoryEmpty => 'No local memories yet.';

  @override
  String get agentMemoryDeleteTitle => 'Delete this memory?';

  @override
  String get agentMemoryDeleteDescription => 'The assistant will no longer use this memory.';

  @override
  String get agentMemoryClear => 'Clear current ledger memories';

  @override
  String get agentMemoryClearTitle => 'Clear all current ledger memories?';

  @override
  String get agentMemoryClearDescription => 'This removes every local memory for this ledger and cannot be undone.';

  @override
  String get agentActivityTitle => 'Recent activity';

  @override
  String get agentActivityIntro => 'This activity history is stored locally and is never synced.';

  @override
  String get agentActivityEmpty => 'No assistant activity yet.';

  @override
  String get agentActivityCompleted => 'Completed';

  @override
  String get agentActivityFailed => 'Failed';

  @override
  String get agentActivityRunning => 'Running';

  @override
  String get agentActivityCancelled => 'Cancelled';

  @override
  String get agentActivityTools => 'Tools';

  @override
  String get agentActivityToolCompleted => 'Completed';

  @override
  String get agentActivityToolDenied => 'Denied';

  @override
  String get agentActivityToolFailed => 'Failed';

  @override
  String get agentRunCancelled => 'This run was stopped.';

  @override
  String get agentRunStop => 'Stop';

  @override
  String get agentQueryValidationFailed => 'The query parameters could not be corrected, so a reliable result is unavailable. Please try again.';

  @override
  String get annualReportInsightsTitle => 'Annual Insights';

  @override
  String get annualReportInsightsSubtitle => 'Discover your spending habits through data';

  @override
  String get annualReportAveragePerRecord => 'Average Spending per Record';

  @override
  String get annualReportAveragePerRecordDesc => 'Average amount per bookkeeping record';

  @override
  String get annualReportDailyAverage => 'Daily Average Spending';

  @override
  String get annualReportDailyAverageDesc => 'Average amount spent each day';

  @override
  String get annualReportMonthlyAverage => 'Monthly Average Spending';

  @override
  String get annualReportMonthlyAverageDesc => 'Average amount spent each month';

  @override
  String get annualReportBusiestMonth => 'Most Active Month';

  @override
  String get annualReportBusiestMonthDesc => 'Month with the most bookkeeping activity';

  @override
  String get annualReportCategoryCount => 'Spending Categories';

  @override
  String get annualReportCategoryCountDesc => 'Number of spending categories used';

  @override
  String annualReportCategoryCountValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categories',
      one: '1 category',
    );
    return '$_temp0';
  }

  @override
  String get annualReportSavingsRate => 'Savings Rate';

  @override
  String get annualReportSavingsRatePositive => 'The share of your income saved this year';

  @override
  String get annualReportSavingsRateNegative => 'Spending exceeded income this year';

  @override
  String get annualReportComparisonTitle => 'Income vs. Expense';

  @override
  String get annualReportComparisonSubtitle => 'Compare monthly income and expenses';

  @override
  String get annualReportHighestIncome => 'Highest Income';

  @override
  String get annualReportHighestExpense => 'Highest Expense';

  @override
  String get annualReportConsistency => 'Bookkeeping Streak';

  @override
  String annualReportDaysValue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get annualReportSavingsPositive => 'Congratulations on your savings';

  @override
  String get annualReportSavingsNegative => 'Spending exceeded income this year';

  @override
  String get annualReportMonthlyExpenseTrend => 'Monthly Spending Trend';

  @override
  String get annualReportAchieved => 'Achieved';

  @override
  String get annualReportNotAchieved => 'Not Achieved';

  @override
  String get annualReportDownloadHint => 'Scan to download BeeCount and start bookkeeping';

  @override
  String get attachmentKeepOriginal => 'Keep Original Attachments';

  @override
  String get attachmentKeepOriginalDesc => 'Uses more storage and sync data';

  @override
  String get transactionCopyAction => 'Copy as new transaction';

  @override
  String get transactionCopyUnavailable => 'This transaction cannot be copied. Check the ledger and your access.';

  @override
  String get aiChatGenericFailure => 'Sorry, something went wrong. Please try again.';

  @override
  String get aiChatRecordSuccessOne => '✅ Transaction recorded';

  @override
  String aiChatRecordSuccessMany(int count) {
    return '✅ Recorded $count transactions';
  }

  @override
  String get agentEmptyFinalReply => 'Done.';

  @override
  String creditCardReminderDueSoonTitle(String accountName) {
    return '$accountName payment due soon';
  }

  @override
  String creditCardReminderDueBody(int paymentDueDay) {
    return 'Payment due on day $paymentDueDay of each month, please repay on time';
  }

  @override
  String get reminderBackupChannelName => 'Recording reminder (backup)';

  @override
  String get reminderBackupChannelDescription => 'Backup channel for recording reminders';

  @override
  String get autoBillingChannelName => 'Screenshot recognition';

  @override
  String get autoBillingChannelDescription => 'Notifications for automatic screenshot recognition';

  @override
  String get appLinkOpenVoiceBilling => 'Open voice billing';

  @override
  String get appLinkOpenImageBilling => 'Open image billing';

  @override
  String get appLinkOpenCameraBilling => 'Open camera billing';

  @override
  String get appLinkOpenAiAssistant => 'Launch AI assistant';

  @override
  String get appLinkOpenManualBilling => 'Open manual billing';

  @override
  String get appLinkNoTargetPage => 'No target page provided';

  @override
  String appLinkOpenPage(String page) {
    return 'Open page: $page';
  }

  @override
  String appLinkUnknownAction(String action) {
    return 'Unknown action: $action';
  }

  @override
  String get appLinkNoLedger => 'Select a ledger first';

  @override
  String get appLinkMissingAmount => 'Not recorded: enter a valid amount';

  @override
  String get appLinkMissingCategory => 'Not recorded: specify a category';

  @override
  String appLinkCategoryNotFound(String name) {
    return 'Not recorded: category \"$name\" does not exist';
  }

  @override
  String get appLinkTypeIncome => 'Income';

  @override
  String get appLinkTypeExpense => 'Expense';

  @override
  String get appLinkTypeTransfer => 'Transfer';

  @override
  String appLinkRecorded(String type, String amount) {
    return 'Recorded $type $amount';
  }

  @override
  String get appLinkRecordSuccess => 'Transaction recorded';

  @override
  String appLinkParamError(String message) {
    return 'Invalid parameters: $message';
  }

  @override
  String appLinkRecordFailed(String error) {
    return 'Recording failed: $error';
  }

  @override
  String get appLinkTextDone => 'Text processing done';

  @override
  String appLinkTextFailed(String error) {
    return 'Text billing failed: $error';
  }

  @override
  String get appLinkNoText => 'No text content provided';

  @override
  String orphanBudgetTitle(String id) {
    return 'Budget #$id';
  }

  @override
  String orphanBudgetNoLedger(String type, String amount, String id) {
    return '$type · ¥$amount · ledger deleted (id=$id)';
  }

  @override
  String orphanAttachmentRowTitle(String id) {
    return 'Attachment row #$id';
  }

  @override
  String orphanAttachmentNoTx(String fileName, String id) {
    return '$fileName · transaction deleted (txId=$id)';
  }

  @override
  String orphanTagLinkTitle(String id) {
    return 'Tag link #$id';
  }

  @override
  String orphanTagLinkNoTx(String txId, String tagId) {
    return 'transaction deleted (txId=$txId, tagId=$tagId)';
  }

  @override
  String orphanTagLinkNoTag(String txId, String tagId) {
    return 'tag deleted (txId=$txId, tagId=$tagId)';
  }

  @override
  String orphanTxTitle(String id) {
    return 'Transaction #$id';
  }

  @override
  String orphanTxNoMissing(String type, String amount, String missing) {
    return '$type · ¥$amount · $missing deleted';
  }

  @override
  String orphanTxNoCategory(String type, String amount, String id) {
    return '$type · ¥$amount · category deleted (categoryId=$id)';
  }

  @override
  String orphanSubcategoryTitle(String name, String id) {
    return 'Subcategory \"$name\" #$id';
  }

  @override
  String orphanSubcategoryNoParent(String kind, String id) {
    return '$kind · parent category deleted (parentId=$id)';
  }

  @override
  String orphanBudgetNoCategory(String type, String amount, String id) {
    return '$type · ¥$amount · category deleted (categoryId=$id)';
  }

  @override
  String orphanSharedSubcategoryTitle(String name) {
    return 'Shared subcategory \"$name\"';
  }

  @override
  String orphanSharedSubcategoryNoParent(String id) {
    return 'parent category deleted (parentSyncId=$id)';
  }

  @override
  String get orphanSharedTagOverrideTitle => 'Shared tag override';

  @override
  String orphanSharedTagNoTx(String txId, String tagId) {
    return 'transaction deleted (txSyncId=$txId, tagSyncId=$tagId)';
  }

  @override
  String get orphanFileNoRef => 'Attachment file has no DB reference';

  @override
  String get orphanCustomIconNoRef => 'Category custom icon has no DB reference';

  @override
  String get orphanSharedIconNoRef => 'Shared category icon cache has no DB reference';

  @override
  String orphanSyncChangeTitle(String id) {
    return 'Sync change #$id';
  }

  @override
  String orphanSyncChangeNoEntity(String entityType, String action, String id) {
    return '$entityType · $action · entity deleted (syncId=$id)';
  }

  @override
  String get customIconFileMissing => 'Image file does not exist';

  @override
  String get customIconFileTooLarge => 'Image file is too large (max 5MB)';

  @override
  String get customIconUnsupportedFormat => 'Unsupported image format';

  @override
  String get customIconCompressFailed => 'Image compression failed';

  @override
  String customIconSaveFailed(String error) {
    return 'Failed to save icon: $error';
  }

  @override
  String get sharePosterAppText => 'BeeCount - Simple Ledger';

  @override
  String get sharePosterDefaultLedgerName => 'Default Ledger';

  @override
  String get aiProviderNotConfiguredText => 'No text chat provider configured';

  @override
  String aiProviderMissingTextModelFor(String name) {
    return 'Provider $name has no text model configured';
  }

  @override
  String get aiProviderNotConfiguredTextUsable => 'No usable text chat provider configured';

  @override
  String get aiProviderNotConfiguredVision => 'No vision provider configured';

  @override
  String get aiProviderNotConfiguredSpeech => 'No speech-to-text provider configured';

  @override
  String get aiProviderNoVisionModel => 'No vision model configured';

  @override
  String get aiProviderNoSpeechModel => 'No speech model configured';

  @override
  String get aiProviderEmptyResponse => 'API returned an empty response';

  @override
  String get xlsxEmptyFile => 'The Excel file is empty or unreadable';

  @override
  String get xlsxEmptySheet => 'The worksheet is empty';

  @override
  String xlsxParseFailed(String error) {
    return 'Failed to parse Excel file: $error';
  }

  @override
  String rateFetchAllSourcesFailed(String errors) {
    return 'All sources failed: $errors';
  }

  @override
  String rateFetchSourcePayloadInvalid(String source) {
    return 'Unexpected payload from exchange rate source $source';
  }

  @override
  String donationPurchaseFailedWith(String error) {
    return 'Purchase failed: $error';
  }

  @override
  String get donationPurchaseRequestFailed => 'Purchase request failed';

  @override
  String get donationUnknownError => 'Unknown error';

  @override
  String get donationVerificationFailed => 'Purchase verification failed';

  @override
  String donationRestoreFailed(String error) {
    return 'Restore purchases failed: $error';
  }

  @override
  String get updateDownloadDone => 'Done';

  @override
  String get attachmentArchiveMissing => 'The archive file does not exist';

  @override
  String get attachmentArchiveInvalidFormat => 'Invalid archive format: metadata.json is missing';

  @override
  String get categoryPackageCompressFailed => 'Compression failed';

  @override
  String get categoryPackageFileMissing => 'The file does not exist';

  @override
  String get categoryPackageMissingYaml => 'Invalid category package: categories.yaml is missing';

  @override
  String get categoryPackageInvalidFormat => 'Invalid configuration file format';

  @override
  String get configExportInvalidYaml => 'Invalid YAML format';

  @override
  String get configExportTransferCategoryMissing => 'The transfer category does not exist';

  @override
  String configExportFileMissing(String path) {
    return 'The file does not exist: $path';
  }

  @override
  String ledgerTargetIdExists(String id) {
    return 'Target ledger ID already exists: $id';
  }

  @override
  String get ledgerMissing => 'The ledger does not exist';

  @override
  String get sharedLedgerBalanceRestricted => 'Shared-ledger members cannot update account balances';

  @override
  String get accountMissing => 'The account does not exist';

  @override
  String get syncCloudUnavailable => 'Cloud service unavailable. Check your configuration or sign-in';

  @override
  String syncHealthLedgerMissing(String id) {
    return 'Ledger $id not found locally';
  }

  @override
  String get logExportTitle => '=== BeeCount log export ===';

  @override
  String logExportTime(String time) {
    return 'Exported at: $time';
  }

  @override
  String logExportCount(int count) {
    return 'Log entries: $count';
  }

  @override
  String get creditCardOverpayment => 'Overpayment';

  @override
  String get creditCardDebtHint => 'Enter your total outstanding debt as a positive amount; enter 0 if none.';

  @override
  String get creditCardOverpaymentHint => 'Enter the positive amount remaining on the card after overpaying.';

  @override
  String get creditCardAmountInvalid => 'Enter a valid amount; credit-card debt or overpayment must be non-negative.';

  @override
  String get creditCardReminderDueRequired => 'Set a payment due day before enabling reminders.';

  @override
  String get creditCardEstimateHint => 'Estimated from recorded transactions; check your bank for the actual available amount.';

  @override
  String get accountAllFlows => 'All transactions';

  @override
  String get accountOutflows => 'Expenses & transfers out';

  @override
  String get accountInflows => 'Income & transfers in';

  @override
  String get positiveAssetBalance => 'Positive asset balances';

  @override
  String get negativeAssetBalanceHint => 'Negative account balances are deducted from total assets.';

  @override
  String get importAccountCurrencyPreview => 'Confirm account currencies';

  @override
  String get importAccountCurrencyPreviewHint => 'Accounts use statement currencies. Conflicting currencies are split without changing existing accounts. Missing currencies follow an existing account, an unambiguous account currency, or the ledger currency.';

  @override
  String get importCurrencyInvalid => 'Invalid currency; correct this row:';

  @override
  String get transactionReceiptAction => 'Generate receipt';

  @override
  String get transactionReceiptTitle => 'Transaction receipt';

  @override
  String get transactionReceiptFields => 'Choose what appears on your receipt';

  @override
  String get transactionReceiptLedger => 'Ledger';

  @override
  String get transactionReceiptTags => 'Tags';

  @override
  String get transactionReceiptFooter => 'Little moments, thoughtfully recorded';

  @override
  String get transactionReceiptUnavailable => 'Unable to generate a receipt. Check that this transaction still exists.';

  @override
  String get transactionReceiptShareFailed => 'Unable to share. Please try again.';

  @override
  String get v4RecordingMoreCategories => 'More categories';

  @override
  String get v4RecordingCategoryColumns => 'Quick categories per row';

  @override
  String get v4RecordingCategoryColumnsFour => '4 (default)';

  @override
  String get v4RecordingCategoryColumnsFive => '5';

  @override
  String get v4RecordingCategoryColumnsScope => 'Applies to income and expense entry on this device';

  @override
  String get v4RecordingCategorySort => 'Category order';

  @override
  String get v4RecordingCategorySortCustom => 'Custom';

  @override
  String get v4RecordingCategorySortCount => 'By count';

  @override
  String get v4RecordingCategorySortRecent => 'Recent';

  @override
  String get v4RecordingCategorySortHint => 'Recent uses transaction dates in the current ledger';

  @override
  String get v4RecordingCalculationHint => 'Calculate with + − × ÷';

  @override
  String v4RecordingActualAmount(String amount) {
    return 'Recorded amount: $amount';
  }

  @override
  String get v4RecordingSaveNext => 'Save & add another';

  @override
  String get v4RecordingClearAmount => 'Clear amount';

  @override
  String get v4RecordingSelectCategory => 'Choose a category';

  @override
  String get v4RecordingSaveFailed => 'Could not save. Please try again.';

  @override
  String get v4RecordingCategoriesFailed => 'Could not load categories';

  @override
  String get v4RecordingRetry => 'Retry';

  @override
  String get v4RecordingDiscardTitle => 'Discard this entry?';

  @override
  String get v4RecordingDiscardMessage => 'Your unsaved amount, note and selections will be cleared.';

  @override
  String get v4RateInvalid => 'Enter a valid exchange rate greater than 0';

  @override
  String v4RecordingConvertedLabel(String currency) {
    return 'In $currency';
  }

  @override
  String get v4CategoryToolsTitle => 'Category tools';

  @override
  String get v4CategoryToolsHint => 'Sort, import, share and default categories';

  @override
  String get v4AttachmentPending => 'Pending save';

  @override
  String get v4ClearSelection => 'Clear selection';

  @override
  String get v4HomeAllTransactions => 'All transactions';

  @override
  String get v4HomeBatch => 'Batch';

  @override
  String get v4HomeMonthShare => 'Share monthly summary';

  @override
  String get v4HomeBrandShow => 'Show BeeCount branding';

  @override
  String get v4HomeBrandHide => 'Hide BeeCount branding';

  @override
  String get v4HomeMonthExpense => 'Monthly expenses';

  @override
  String get v4HomeMonthIncome => 'Monthly income';

  @override
  String get v4HomeMonthBalance => 'Monthly balance';

  @override
  String get v4AmountsShow => 'Show amounts';

  @override
  String get v4AmountsHide => 'Hide amounts';

  @override
  String get v4SearchTitle => 'Search transactions';

  @override
  String get v4SearchRecent => 'Recent searches';

  @override
  String get v4SearchClearHistory => 'Clear search history';

  @override
  String get v4SearchInvert => 'Invert selection';

  @override
  String get v4SearchScope => 'Change scope';

  @override
  String get v4SearchOriginalAmount => 'Original amount';

  @override
  String get v4SearchLedgerAmount => 'Converted amount';

  @override
  String get v4SearchInvalidRange => 'Enter valid nonnegative amounts and check the range';

  @override
  String get v4SearchSetTags => 'Set tags';

  @override
  String get v4SearchTagsSaved => 'Tags updated for selected transactions';

  @override
  String get v4SearchAll => 'All';

  @override
  String get v4SearchHint => 'Search notes, categories, amounts or tags';

  @override
  String get v4SearchFilterActive => 'Filters applied';

  @override
  String v4SearchSelected(int count) {
    return '$count selected transactions';
  }

  @override
  String get v4DetailMonth => 'Month';

  @override
  String get v4DetailYear => 'Year';

  @override
  String get v4DetailCumulative => 'All time';

  @override
  String get v4DetailCustom => 'Custom range';

  @override
  String get v4DetailTrend => 'Cumulative amount';

  @override
  String get v4DetailShare => 'Share';

  @override
  String get v4DetailMissingCategory => 'This category no longer exists';

  @override
  String get v4DetailRecent => 'Recent transactions';

  @override
  String get v4DetailCollapse => 'Show fewer';

  @override
  String v4DetailCategoryChildren(int count) {
    return 'Parent category · $count subcategories';
  }

  @override
  String v4DetailAmountLabel(String period, String kind) {
    return '$kind · $period';
  }

  @override
  String v4DetailAllTransactions(int count) {
    return 'View all $count transactions';
  }

  @override
  String v4DetailRecord(String name) {
    return 'Record in $name';
  }

  @override
  String get v4MineCloudGroup => 'Cloud and sync';

  @override
  String get v4MineFeaturesGroup => 'Features';

  @override
  String get v4MineHelpGroup => 'Help and information';

  @override
  String get v4MineSupportGroup => 'Support us';

  @override
  String get v4ConfigImportWarning => 'Import replaces existing configuration. Back up your current configuration first.';

  @override
  String get v4CategoryPresetIcons => 'Preset icons';

  @override
  String get v4CategoryCommonIcons => 'Common';

  @override
  String get v4CategoryImageHint => 'Keep original colors and transparency. Crop to a square after choosing.';

  @override
  String get welcomePreferencesLater => 'You can change these preferences later.';

  @override
  String get welcomeRestoreTitle => 'Welcome back.';

  @override
  String get welcomeRestoreDescription => 'Restore your familiar ledgers and keep recording your days.';

  @override
  String get welcomeReadyDescription => 'Record your days with confidence. Your data stays in your control.';

  @override
  String get welcomeCloudLater => 'No setup is needed now. Enable it later in Me > Cloud services.';

  @override
  String get welcomeSelectBackup => 'Choose backup file';

  @override
  String get welcomeRestoreContinue => 'Import and continue';

  @override
  String get welcomeRestoreLedgersAccounts => 'Ledgers and accounts';

  @override
  String get welcomeRestoreCategoriesTags => 'Categories and tags';

  @override
  String get welcomeRestoreSettings => 'App settings and preferences';

  @override
  String get welcomeAttachmentRestoreTitle => 'Bring your memories back, too.';

  @override
  String get welcomeAttachmentRestoreDescription => 'Restore the attachment files. Import your ledger CSV or sync from the cloud to link them to their transactions.';

  @override
  String get welcomeAttachmentBackupDescription => 'TAR.GZ · Receipts, screenshots and attachments';

  @override
  String get welcomeImportAttachmentsContinue => 'Import attachments and finish';

  @override
  String get v4QuickAddSlideHint => 'Hold, slide to an action, and release';

  @override
  String get v4AccountDetailTitle => 'Account details';

  @override
  String get v4AmountInvalid => 'Enter a valid amount';

  @override
  String get v4TagCategories => 'Linked categories';

  @override
  String get v4TagRecord => 'Record with this tag';

  @override
  String get v4TagDistribution => 'Category distribution';

  @override
  String get v4TagOriginalLedgerTotals => 'Totals use each ledger’s original amounts';

  @override
  String get v4TagToolsTitle => 'Tag tools';

  @override
  String get v4TagToolsHint => 'Add, import, generate defaults and clean up';

  @override
  String get v4TrendClosing => 'Closing balance';

  @override
  String get v4TrendOpening => 'Opening balance';

  @override
  String get v4TrendChange => 'Period change';

  @override
  String get v4TrendChangeRate => 'Change rate';

  @override
  String get v4DataBills => 'Transactions';

  @override
  String get v4DataCategories => 'Categories and tags';

  @override
  String get v4DataConfiguration => 'Configuration and storage';

  @override
  String get v4DataAttachments => 'Attachments';

  @override
  String get v4CustomIcons => 'Custom icons';

  @override
  String get v4AnalyticsTrend => 'Income and expense trend';

  @override
  String get v4AnalyticsShowRanking => 'Show category ranking';

  @override
  String get v4AnalyticsShowPie => 'Show category chart';

  @override
  String get v4AnalyticsView => 'Statistics view';

  @override
  String get v4AnalyticsRecalculate => 'Convert now';

  @override
  String get aiProviderShowKey => 'Show API key';

  @override
  String get aiProviderHideKey => 'Hide API key';

  @override
  String get aiPromptShare => 'Share prompt';

  @override
  String get aiPromptPaste => 'Paste prompt';

  @override
  String get v4AIChatSend => 'Send message';

  @override
  String get v4RecurringLastGeneratedLabel => 'Last generated';

  @override
  String get v4TransactionDetailTitle => 'Bill details';

  @override
  String get v4TransactionDetailSnapshot => 'Historical conversion';

  @override
  String get v4TransactionDetailSnapshotRate => 'Rate at entry';

  @override
  String v4DetailConvertedScope(String currency) {
    return 'Totals converted to current ledger currency $currency';
  }

  @override
  String v4DetailMissingConversion(int count, String currencies) {
    return '$count records not converted · $currencies. Summary amounts unavailable.';
  }

  @override
  String v4DetailRateDate(String date) {
    return 'Rate date $date';
  }

  @override
  String v4DetailRatesStale(String date) {
    return 'Rate is more than 7 days old · $date';
  }

  @override
  String get v4ShareCardTitle => 'Share card';

  @override
  String get v4ShareCardProfile => 'My profile';

  @override
  String get v4InsightsCategoryShare => 'Category share';

  @override
  String get v4InsightsShareHint => 'Tap a category to view its share of the total';

  @override
  String get v4InsightsTapBar => 'Tap a column to see its amount';

  @override
  String get v4InsightsAverageTitle => 'How the average is calculated';

  @override
  String get v4InsightsAverageDays => 'Uses elapsed days in this period, including days without entries. Future dates are excluded.';

  @override
  String get v4InsightsAverageMonths => 'Uses elapsed months in this year, including months without entries. Future months are excluded.';

  @override
  String get v4InsightsAverageYears => 'Uses the years spanned by the ledger, including years without entries. Future years are excluded.';

  @override
  String get v4InsightsDaysUnit => 'days';

  @override
  String get v4InsightsMonthsUnit => 'months';

  @override
  String get v4InsightsYearsUnit => 'years';

  @override
  String get v4InsightsBalanceComposition => 'Income and expenses';

  @override
  String get v4InsightsBalanceEquation => 'Balance = income − expenses';

  @override
  String get v4InsightsPreviousPeriod => 'Previous period';

  @override
  String get v4InsightsNextPeriod => 'Next period';

  @override
  String get v4InsightsOtherCategories => 'Other categories';

  @override
  String get v4InsightsSortedByAmount => 'Sorted by amount';

  @override
  String get v4InsightsNoData => 'Choose another period or use the tabs above to switch between expenses, income and balance.';

  @override
  String v4InsightsTrendTitle(String type) {
    return '$type trend';
  }

  @override
  String v4InsightsAmountUnit(String currency) {
    return 'Unit: $currency';
  }

  @override
  String get v4InsightsCollapseCategories => 'Collapse categories';

  @override
  String v4InsightsAllCategories(int count) {
    return 'All $count categories';
  }

  @override
  String get v4AssetsAllAccounts => 'All accounts';

  @override
  String get v4AssetsByCurrency => 'By currency';

  @override
  String get v4AssetsUnifiedConversion => 'Converted total';

  @override
  String get v4AssetsCurrencyView => 'Amount display';

  @override
  String get v4AssetsHiddenIncluded => 'Hidden accounts remain included in net worth.';

  @override
  String v4AssetsIncludesHidden(int count) {
    return 'Includes $count hidden accounts';
  }

  @override
  String get v4AssetsOrder => 'Account order';

  @override
  String get v4AssetsOrderHint => 'Reorder within an account type. Balances stay unchanged.';

  @override
  String get v4AssetsSeparateCurrencyHint => 'View each currency separately; currencies are not added together.';

  @override
  String get v4AssetsOriginal => 'Original';

  @override
  String get v4AssetsDefaultExpense => 'Default expense';

  @override
  String get v4AssetsDefaultIncome => 'Default income';

  @override
  String get v4AssetsTrend => 'Trend';

  @override
  String get v4AssetsComposition => 'Mix';

  @override
  String get v4TransactionRowFieldsTitle => 'Transaction fields';

  @override
  String v4TransactionRowMoreFields(int count) {
    return '$count more fields';
  }

  @override
  String get v4TransactionRowReadOnly => 'Read only';

  @override
  String get v4TransactionRowAccess => 'Access';

  @override
  String get v4SharePosterProfileEyebrow => 'My everyday records';

  @override
  String get v4SharePosterDayCaption => 'days of thoughtful records.';

  @override
  String get v4SharePosterProfileJourney => 'A small habit, a lasting story.';

  @override
  String get v4SharePosterPromoInvite => 'Make a record of your days.';

  @override
  String get v4SharePosterOpenSourceBody => 'Your data stays yours. Our code stays open.\nKeep bookkeeping simple, together.';

  @override
  String get v4SharePosterOpenSourceAction => 'Explore the source';

  @override
  String get v4SharePosterRecommend => 'Recommend to a friend';

  @override
  String get v4SharePosterTopIncome => 'TOP 3 income';

  @override
  String get v4SharePosterAverageRecords => 'Daily records';

  @override
  String get v4ResourceParent => 'Parent';

  @override
  String get v4AccountNetWorthLabel => 'Net worth';

  @override
  String get v4AccountIncluded => 'Included';

  @override
  String get v4AccountLinkedBooks => 'Related ledgers';

  @override
  String get v4AccountCashflow => 'Account cash flow';

  @override
  String get v4AccountNetIncome => 'Net income';

  @override
  String get v4AccountStatsExcludeTransfers => 'Transfers are excluded from income and expenses';

  @override
  String get v4AccountBalanceRangeNote => 'Current balance is unaffected by the selected range.';

  @override
  String get v4AccountNoTrend => 'No historical records in this range';

  @override
  String get v4AccountNoPeer => 'Add another account in this currency before transferring.';

  @override
  String get v4AccountActions => 'Account actions';

  @override
  String get v4DetailAllTime => 'All time';

  @override
  String v4AccountLedgerCount(int count) {
    return '$count ledgers';
  }

  @override
  String get appearanceCardMaterial => 'Skin card material';

  @override
  String get appearanceCardMaterialDescription => 'Adjust cards over a skin. List rows share their outer card; the bottom navigation stays opaque.';

  @override
  String get appearanceCardTransparency => 'Card transparency';

  @override
  String get appearanceCardOpaque => 'Opaque';

  @override
  String get appearanceCardTransparent => 'More transparent';

  @override
  String get appearanceCardBlur => 'Blur strength';

  @override
  String get appearanceCardBlurOff => 'Off';

  @override
  String get appearanceCardBlurStrong => 'Stronger';

  @override
  String get appearanceCardMaterialReset => 'Restore default material';

  @override
  String get appearanceCardMaterialPreview => 'Live preview';

  @override
  String get appearanceCardMaterialPreviewBody => 'Text and icons stay clear';

  @override
  String appearanceCardMaterialSummary(int transparency, int blur) {
    return 'Transparency $transparency% · Blur $blur';
  }

  @override
  String get aboutBrandStatement => 'Record life. Keep your data yours.';

  @override
  String get aboutHelpSupport => 'Help & support';

  @override
  String get aboutProductDetails => 'Explore this product';

  @override
  String get v4HomeBudgetAvailable => 'Budget left';

  @override
  String get v4HomeUseCompactSummary => 'Use compact summary';

  @override
  String get v4HomeUseStandardSummary => 'Use full summary';

  @override
  String get v4HomeSummaryStyle => 'Summary style';

  @override
  String get v4HomeSummaryFull => 'Full';

  @override
  String get v4HomeSummaryCompact => 'Compact';

  @override
  String get v4HomeSummarySliding => 'Sliding';

  @override
  String v4HomeSummaryStyleOption(String style) {
    return '$style summary';
  }

  @override
  String get v4HomeSummaryFullDescription => 'Emphasizes spending above income, balance, and budget';

  @override
  String get v4HomeSummaryCompactDescription => 'Shows the budget ring with spending, income, and balance';

  @override
  String get v4HomeSummarySlidingDescription => 'Keeps the budget ring in place while you swipe between totals';

  @override
  String get v4HomeBudgetExceeded => 'Over';

  @override
  String get recordingProgressSaving => 'Recording your entries';

  @override
  String get recordingProgressRecognizing => 'Reading your bill';

  @override
  String get recordingProgressRecognizingDetail => 'Organizing amounts, categories and notes';

  @override
  String get recordingProgressSavingDetail => 'Saving the entries from this recognition';

  @override
  String get recordingProgressSlow => 'This is taking a little longer. Processing is continuing.';

  @override
  String get v4RecurringNotGeneratedYet => 'Not generated yet';

  @override
  String v4RecurringNextToday(String date) {
    return 'Next $date · Today';
  }

  @override
  String v4RecurringNextTomorrow(String date) {
    return 'Next $date · Tomorrow';
  }

  @override
  String v4RecurringNextInDays(String date, int days) {
    return 'Next $date · in ${days}d';
  }

  @override
  String get v4RecurringStatusPaused => 'Paused';

  @override
  String get v4RecurringStatusCompleted => 'Ended';

  @override
  String get v4RecurringStatusBlocked => 'Account unavailable';

  @override
  String v4RecurringAccountHiddenWarning(String account) {
    return 'Account \"$account\" is hidden; auto-recording is paused';
  }

  @override
  String v4RecurringToAccountHiddenWarning(String account) {
    return 'Target account \"$account\" is hidden; auto-recording is paused';
  }

  @override
  String get v4RecurringAccountMissingWarning => 'Linked account is missing; please reselect';

  @override
  String v4RecurringMonthlyOnDay(String freq, int day) {
    return '$freq · Day $day';
  }

  @override
  String v4RecurringWithAnchor(String freq, String anchor) {
    return '$freq · $anchor';
  }

  @override
  String get v4RecurringPreviewTitle => 'Upcoming dates';

  @override
  String v4RecurringPreviewCount(int count) {
    return 'Next $count';
  }

  @override
  String get v4RecurringPreviewEmptyEnded => 'Past the end date; no further bills will be scheduled.';

  @override
  String get v4RecurringPreviewPausedHint => 'This rule is paused; enable it to resume automatic recording.';

  @override
  String get v4RecurringPreviewDueToday => 'Today · Generates on save';

  @override
  String get v4RecurringPreviewPendingCatchUp => 'Overdue · Generates on save';

  @override
  String get v4RecurringPreviewTomorrow => 'Tomorrow';

  @override
  String v4RecurringPreviewInDays(int days) {
    return 'in ${days}d';
  }

  @override
  String v4RecurringPreviewMonthEndTag(String when) {
    return '$when · Month-end';
  }

  @override
  String v4RecurringPreviewPreservedNote(String date) {
    return 'Progress ($date) is preserved; editing amount or note will not duplicate the current period.';
  }

  @override
  String v4RecurringPreviewMonthEndNote(int day) {
    return 'Month-end alignment: shorter months record on their last day, then resume on day $day.';
  }

  @override
  String get v4RecurringAccountHiddenBadge => '(Hidden)';

  @override
  String get v4RecurringAmountExpense => 'Per expense';

  @override
  String get v4RecurringAmountIncome => 'Per income';

  @override
  String get v4RecurringAmountTransfer => 'Per transfer';

  @override
  String get v4RecurringAutomatic => 'Auto-recording';

  @override
  String v4RecurringNextCaption(String when) {
    return 'Next bill · $when';
  }

  @override
  String get v4RecurringUsageSummary => 'Due bills are recorded when you open or return to the app. Tap a rule to edit its schedule.';

  @override
  String get fullDataExportTitle => 'Export all data';

  @override
  String get fullDataExportSubtitle => 'All ledgers, image attachments, and settings · ZIP';

  @override
  String get fullDataExportDescription => 'Package all ledgers on this device into one ZIP. Open it to browse CSV records and image attachments by ledger name.';

  @override
  String get fullDataExportLedgers => 'All ledgers and records';

  @override
  String get fullDataExportAttachments => 'Image attachments';

  @override
  String get fullDataExportConfiguration => 'Accounts, categories, tags, and other settings';

  @override
  String get fullDataExportPrivacy => 'The ZIP contains personal bookkeeping data. Keep it somewhere safe.';

  @override
  String get fullDataExportGenerate => 'Generate ZIP';

  @override
  String get fullDataExportGenerating => 'Generating ZIP…';

  @override
  String fullDataExportReady(int ledgers, int attachments) {
    String _temp0 = intl.Intl.pluralLogic(
      ledgers,
      locale: localeName,
      other: '$ledgers ledgers',
      one: '1 ledger',
    );
    String _temp1 = intl.Intl.pluralLogic(
      attachments,
      locale: localeName,
      other: '$attachments image files',
      one: '1 image file',
    );
    return 'ZIP ready · $_temp0 · $_temp1';
  }

  @override
  String fullDataExportMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files are unavailable.',
      one: 'One file is unavailable.',
    );
    return '$_temp0 See missing_files.csv for details.';
  }

  @override
  String get fullDataExportShare => 'Save or share ZIP';

  @override
  String get fullDataExportAgain => 'Generate again';

  @override
  String get fullDataExportError => 'Could not generate the ZIP. Check available storage and try again.';

  @override
  String get fullDataExportShareError => 'Could not open the share sheet. Try again.';

  @override
  String get transactionMoveAction => 'Move to ledger';

  @override
  String get transactionMoveChooseLedger => 'Choose a destination ledger';

  @override
  String get transactionMoveNoTarget => 'Choose another personal ledger with the same base currency.';

  @override
  String get transactionMoveConfirmTitle => 'Confirm move';

  @override
  String transactionMoveConfirmMessage(int count, String source, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Move $count transactions from “$source” to “$target”.',
      one: 'Move one transaction from “$source” to “$target”.',
    );
    return '$_temp0';
  }

  @override
  String get transactionMoveCommit => 'Move';

  @override
  String get transactionMoveWorking => 'Moving transactions';

  @override
  String transactionMoveDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Moved $count transactions',
      one: 'Moved one transaction',
    );
    return '$_temp0';
  }

  @override
  String get transactionMoveChanged => 'The ledger or selected transactions changed. Refresh and select again.';

  @override
  String get transactionMoveUnsynced => 'Sync both ledgers and their attachments before moving.';

  @override
  String get transactionMovePending => 'Waiting for cloud confirmation. The app will retry when it reconnects.';

  @override
  String get transactionMoveFailed => 'Could not move the transactions. Check your connection and try again.';

  @override
  String get cloudRecurringOwner => 'Posted by Cloud';

  @override
  String get cloudRecurringPausedService => 'Automatic posting is disabled on this server.';

  @override
  String get cloudRecurringPending => 'Local recurring bills';

  @override
  String get cloudRecurringWaiting => 'Waiting for sync';

  @override
  String get cloudRecurringReview => 'Review';

  @override
  String get cloudRecurringSimilar => 'A similar Cloud rule exists. Link it or keep both.';

  @override
  String get cloudRecurringInvalid => 'Check the linked category, account and schedule.';

  @override
  String get cloudRecurringAdopt => 'Transfer to Cloud';

  @override
  String get cloudRecurringCreateSeparate => 'Create a separate Cloud rule';

  @override
  String get cloudRecurringLink => 'Select the matching Cloud rule, or create a separate one.';

  @override
  String get cloudRecurringConflict => 'This rule has changed or is being posted. Review the latest version.';

  @override
  String get cloudRecurringUpgrade => 'Cannot load recurring rules for this ledger. Sync the ledger and check that the server supports recurring rules.';

  @override
  String get cloudRecurringCached => 'Offline · Showing cached rules. Cloud continues using the last confirmed schedule.';

  @override
  String get cloudRecurringDraft => 'Local draft awaiting submission';

  @override
  String get cloudRecurringSaveDraft => 'Save draft';

  @override
  String get cloudRecurringName => 'Rule name';

  @override
  String get cloudRecurringZone => 'Rule time zone';

  @override
  String get cloudRecurringConfirm => 'Confirm the posting dates to save this rule to Cloud.';

  @override
  String get cloudRecurringDistinct => 'Confirm this is a separate recurring bill';

  @override
  String get cloudRecurringConflictDraft => 'Edit the latest rule';

  @override
  String get cloudRecurringManualReview => 'This local copy has edits or attachments. Review both entries before removing the duplicate.';

  @override
  String get cloudRecurringDeletedHistory => 'A cloud transaction was deleted in the following history. Confirm to remove its local copy as well.';

  @override
  String get cloudRecurringKeepCloud => 'These periods already have a transaction. Keep the confirmed one and remove its unsubmitted local copy.';

  @override
  String get cloudRecurringDraftChanges => 'Changes in your draft';

  @override
  String get cloudRecurringWeekDay => 'Day of week';

  @override
  String get cloudRecurringYearMonth => 'Month';

  @override
  String get cloudRecurringSyncFirst => 'Sync this ledger before transferring its rules.';

  @override
  String get aiChatNavigation => 'Conversation options';

  @override
  String get aiChatNew => 'New conversation';

  @override
  String get aiChatHistory => 'Past conversations';

  @override
  String get aiChatNoHistory => 'No earlier conversations in this ledger yet.';

  @override
  String get aiChatPermissionsDepth => 'Permissions and execution depth';

  @override
  String get aiChatClearCurrent => 'Clear this conversation';

  @override
  String get aiChatAnswerActions => 'Answer options';

  @override
  String get aiChatCopyAnswer => 'Copy answer';

  @override
  String get aiChatAskAgain => 'Ask again';

  @override
  String get aiChatRepeatQuery => 'Run with the same filters';

  @override
  String aiChatCheckedCount(int count) {
    return 'Checked $count ledger queries';
  }

  @override
  String get aiChatQueryProcess => 'Execution details';

  @override
  String get aiChatWriteAccess => 'Bookkeeping permission';

  @override
  String get aiChatWriteQuestion => 'Save this entry to your ledger?';

  @override
  String get aiChatConfirmWrite => 'Confirm entry';

  @override
  String get aiChatWriteCancelled => 'Cancelled. No entry was saved.';

  @override
  String get aiChatInterrupted => 'Answer interrupted';

  @override
  String get aiChatStopped => 'Answer stopped';

  @override
  String get aiChatHiddenMessage => 'Message hidden in privacy mode';

  @override
  String get aiChatReceiptView => 'View this entry';

  @override
  String get aiChatReplyDetails => 'Read the full answer';

  @override
  String get agentAnswerIncomeExpense => 'Income and expenses';

  @override
  String agentAnswerMonthBalance(String month) {
    return '$month balance';
  }

  @override
  String get agentAnswerAccountBreakdown => 'Spending by account';

  @override
  String get agentAnswerLowerExpense => 'Spent less than the previous period';

  @override
  String get agentAnswerHigherExpense => 'Spent more than the previous period';

  @override
  String get agentAnswerEqualExpense => 'Spending matched the previous period';

  @override
  String get agentAnswerUnassignedAccount => 'No account assigned';

  @override
  String agentAnswerTransferNote(int count) {
    return '$count internal transfers excluded from income and expenses.';
  }

  @override
  String get agentAnswerFrozenBill => 'Bill at the time of the answer';

  @override
  String get agentAnswerCurrentBill => 'View current bill';

  @override
  String get agentAnswerBillChanged => 'The bill has changed since this answer.';

  @override
  String get agentAnswerBillGone => 'The original bill is no longer in this ledger. Its recorded values are shown here.';

  @override
  String get agentAnswerCurrentAmount => 'Current amount';

  @override
  String get agentAnswerCurrentAccount => 'Current account';

  @override
  String get agentAnswerLegacyEvidence => 'This older answer saved its filters only. You can use them to look up the current bills.';

  @override
  String get agentAnswerLookupCurrent => 'Look up current bills';

  @override
  String get agentAnswerCurrentResults => 'Current bills matching the original filters';

  @override
  String get agentAnswerSnapshotUnavailable => 'The saved evidence could not be read.';

  @override
  String get aiChatStartTitle => 'What would you like to explore?';

  @override
  String get aiChatStartExpense => 'Spending this period';

  @override
  String aiChatStartExpenseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count expenses',
      one: '1 expense',
    );
    return '$_temp0';
  }

  @override
  String get aiChatStartTrend => 'Spending trend';

  @override
  String get aiChatStartReview => 'Review this period';

  @override
  String aiChatStartReviewPrompt(String start, String end) {
    return 'Review the income and spending in this ledger from $start through $end.';
  }

  @override
  String get aiChatStartTopics => 'You could also ask';

  @override
  String get aiChatStartFood => 'Which accounts paid for dining?';

  @override
  String aiChatStartFoodPrompt(String start, String end) {
    return 'Which accounts paid for dining in this ledger from $start through $end, and how much did each spend?';
  }

  @override
  String get aiChatStartCompare => 'How did spending change from the previous period?';

  @override
  String aiChatStartComparePrompt(String start, String end) {
    return 'Compare spending in this ledger from $start through $end with the corresponding dates in the previous period.';
  }

  @override
  String get aiChatStartShopping => 'How much went to shopping?';

  @override
  String aiChatStartShoppingPrompt(String start, String end) {
    return 'How much did this ledger spend on shopping from $start through $end?';
  }

  @override
  String get aiChatStartRecord => 'Record a lunch expense';

  @override
  String get aiChatStartRecordDraft => 'Record a lunch expense of ';

  @override
  String get aiChatStartNoBills => 'Start with your first transaction';

  @override
  String get aiChatStartNoBillsDetail => 'This ledger has no transactions yet. Enter an amount and what it was for to record your first expense.';

  @override
  String get aiChatStartNoModel => 'Select a text model first';

  @override
  String get aiChatStartNoModelDetail => 'Connect a text service so the assistant can understand your questions and use ledger tools.';

  @override
  String get aiChatStartModelSettings => 'Go to AI service settings';

  @override
  String get aiChatStartLoadError => 'The ledger overview could not load';

  @override
  String get aiChatStartLoading => 'Loading your ledger…';

  @override
  String get aiChatStartQuickActions => 'Quick actions';

  @override
  String get aiChatComposerHint => 'Ask about your ledger…';

  @override
  String get aiChatRetryAnswer => 'Retry';

  @override
  String get aiChatPreviousPeriod => 'What about last month?';

  @override
  String get aiChatDiningAccounts => 'Dining by account';

  @override
  String agentAnswerSnapshotLimit(int saved, int total) {
    return 'Saved the latest $saved of $total matching bills at the time of the answer.';
  }

  @override
  String get aiChatComposerUnconfigured => 'Set up a text model to ask…';

  @override
  String get aiChatAssistantName => 'AI Assistant';

  @override
  String skinCollectionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-skin collection',
      one: '1-skin collection',
    );
    return '$_temp0';
  }

  @override
  String skinOwnedCollectionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count skins',
      one: '1 skin',
    );
    return 'Owned · $_temp0';
  }

  @override
  String skinUnlockPack(int count, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count skins',
      one: '1 skin',
    );
    return 'Unlock $_temp0 · $price';
  }

  @override
  String skinRestoreOwned(String names) {
    return 'Purchases restored for $names.';
  }

  @override
  String skinRestoreMissingPack(String name) {
    return 'No purchase was found for $name. Check with the Apple Account used to buy it.';
  }

  @override
  String get skinRedeemDetails => 'Enter an offer code in the App Store sheet to unlock the collection it covers.';

  @override
  String get skinPreviewExpand => 'Full-screen preview';

  @override
  String get skinPreviewLedger => 'Sample ledger';

  @override
  String get skinPreviewLight => 'Light';

  @override
  String get skinPreviewDark => 'Dark';

  @override
  String get skinPreviewLunch => 'Lunch';

  @override
  String get skinPreviewMetro => 'Subway';

  @override
  String get skinPreviewCoffee => 'Coffee';

  @override
  String get skinPreviewIncome => 'Freelance income';

  @override
  String get cloudVersionRecommendCloudTitle => 'Upgrade BeeCount Cloud';

  @override
  String get cloudVersionRequireCloudTitle => 'BeeCount Cloud Upgrade Required';

  @override
  String get cloudVersionRecommendAppTitle => 'Update BeeCount App';

  @override
  String get cloudVersionRequireAppTitle => 'BeeCount App Update Required';

  @override
  String get cloudVersionHomePauseCloudTitle => 'Sync Paused · Upgrade Cloud';

  @override
  String get cloudVersionHomePauseAppTitle => 'Sync Paused · Update App';

  @override
  String cloudVersionRecommendCloudDesc(String target) {
    return 'Your Cloud server is below the recommended v$target+ for this App. Some new features or sync improvements may not work as expected.';
  }

  @override
  String cloudVersionRequireCloudDesc(String target) {
    return 'Your Cloud server is below the minimum required v$target+. Cloud sync is paused to avoid sync errors, while local bookkeeping continues normally.';
  }

  @override
  String cloudVersionRecommendAppDesc(String target) {
    return 'Your Cloud server is running a newer version. Update BeeCount App to v$target+ for the best matched experience.';
  }

  @override
  String cloudVersionRequireAppDesc(String server, String target) {
    return 'Cloud v$server requires BeeCount App v$target+. Cloud sync is paused while local bookkeeping continues normally.';
  }

  @override
  String cloudVersionHomeRecommendCloudDesc(String server, String target) {
    return 'Connected to Cloud v$server. Upgrade to v$target+ to match this App version.';
  }

  @override
  String cloudVersionHomePauseCloudDesc(String server, String target) {
    return 'Cloud v$server is below minimum v$target. Local bookkeeping still works and will sync after upgrading.';
  }

  @override
  String cloudVersionHomeRecommendAppDesc(String server, String target) {
    return 'Cloud is now v$server. Update BeeCount App to v$target+ to stay matched.';
  }

  @override
  String cloudVersionHomePauseAppDesc(String server, String target) {
    return 'Cloud v$server requires App v$target+. Local bookkeeping still works and will resume after updating.';
  }

  @override
  String cloudVersionChipMinCloud(String version) {
    return 'Min Cloud v$version+';
  }

  @override
  String cloudVersionChipRecCloud(String version) {
    return 'Rec Cloud v$version+';
  }

  @override
  String cloudVersionChipMinApp(String version) {
    return 'Min App v$version+';
  }

  @override
  String cloudVersionChipRecApp(String version) {
    return 'Rec App v$version+';
  }

  @override
  String get cloudVersionRecheckAction => 'Re-check';

  @override
  String get cloudVersionUpgradeGuideAction => 'Upgrade guide';

  @override
  String get cloudVersionGoUpdateAction => 'Update app';

  @override
  String get cloudVersionViewAction => 'Details';

  @override
  String get cloudVersionDismissAction => 'Got it';

  @override
  String get cloudVersionUseOfflineAction => 'Use offline';

  @override
  String get cloudVersionBadgeRecommend => 'Upgrade advised';

  @override
  String get cloudVersionBadgeOutdated => 'Outdated';

  @override
  String get cloudVersionBadgeUpdateApp => 'Update app';

  @override
  String get cloudVersionSyncPausedCloud => 'Sync paused · Upgrade Cloud';

  @override
  String get cloudVersionSyncPausedApp => 'Sync paused · Update App';

  @override
  String get cloudVersionMatchedShort => 'Matched';

  @override
  String cloudVersionRecheckMatched(String version) {
    return 'Connected to Cloud v$version, versions matched';
  }

  @override
  String get cloudVersionRecheckStillMismatch => 'Versions still mismatch. Please upgrade and try again.';

  @override
  String get cloudVersionRecheckFailed => 'Unable to reach server. Check your network and try again.';

  @override
  String cloudTestSuccessVersionMatched(String version) {
    return 'Connected · BeeCount Cloud v$version (matched with current App)';
  }

  @override
  String cloudTestVersionRecommendCloud(String version, String target) {
    return 'Connected to BeeCount Cloud v$version, below recommended v$target. Upgrading the server is advised, though you can still save and use it.';
  }

  @override
  String cloudTestVersionRequireCloud(String version, String target) {
    return 'Reached BeeCount Cloud v$version, below minimum required v$target. Please upgrade the server before syncing.';
  }

  @override
  String cloudTestVersionRecommendApp(String version, String target) {
    return 'Connected to BeeCount Cloud v$version. This server recommends BeeCount App v$target+.';
  }

  @override
  String cloudTestVersionRequireApp(String version, String target) {
    return 'Reached BeeCount Cloud v$version, which requires BeeCount App v$target+. Please update the app before syncing.';
  }

  @override
  String get accountsEmptyTitle => 'Track your assets & liabilities';

  @override
  String get accountsEmptyDescription => 'Add your everyday accounts to see net worth, balance trends, and multi-currency breakdown.';

  @override
  String get accountsEmptyAction => 'Add your first account';

  @override
  String get headerSkinGroupCommunity => 'Community Collection';

  @override
  String get headerSkinCommunityWoodblockLamp => 'Celadon Lamp';

  @override
  String get headerSkinCommunityHoneyJar => 'Sunlit Honey';

  @override
  String get headerSkinCommunityStarlitHive => 'Starlit Pavilion';

  @override
  String get githubCommunityTitle => 'GitHub Community';

  @override
  String get githubRateLimitUpdateHint => 'Anonymous GitHub API requests hit the 60/hr rate limit. Add a read-only GitHub token to raise it to 5,000/hr.';

  @override
  String get githubConfigureTokenAction => 'Set Token';

  @override
  String get githubAboutEntrySubtitleWithUpdate => 'Add a read-only token to lift update rate limits and unlock honors';

  @override
  String get githubAboutEntrySubtitleCommunityOnly => 'Link a read-only token to view ecosystem contributions & honors';

  @override
  String get githubAboutEntryExpired => 'Token expired — tap to update';

  @override
  String get githubUpdateBoostedSubtitle => 'GitHub Token active (5,000 req/hr)';

  @override
  String get githubTokenSetupTitle => 'Personal Access Token (PAT)';

  @override
  String get githubTokenExpiredTitle => 'Token Expired';

  @override
  String get githubTokenExpiredTag => 'Needs update';

  @override
  String get githubQuotaAnonTag => 'Anon 60/h';

  @override
  String get githubTokenSetupDescWithUpdate => 'Enter a zero-scope (public read-only) GitHub token to avoid 403 update rate limits and verify your contributions & donations across all BeeCount repos.';

  @override
  String get githubTokenSetupDescCommunityOnly => 'Enter a zero-scope (public read-only) GitHub token to verify your contributions across BeeCount repositories and unlock community honors.';

  @override
  String githubTokenExpiredDesc(String token) {
    return 'The saved token $token has expired or been revoked. Replace or clear it below.';
  }

  @override
  String get githubTokenInputLabel => 'GitHub Personal Access Token';

  @override
  String get githubTokenVerifyAndSave => 'Verify & Save';

  @override
  String get githubTokenVerifying => 'Verifying...';

  @override
  String get githubTokenVerifySuccess => 'GitHub account verified';

  @override
  String get githubTokenCreateAction => 'Create';

  @override
  String get githubTokenSecurityNote => 'Read-only token with zero write scopes. Stored locally and synced with your account when BeeCount Cloud is enabled. Never exported or logged.';

  @override
  String get githubTokenInvalidError => 'Invalid or expired token (HTTP 401/403). Please check and try again.';

  @override
  String get githubRateLimitedError => 'GitHub API rate limit reached. Please try again later.';

  @override
  String get githubNetworkError => 'Unable to reach GitHub. Please check your network and try again.';

  @override
  String get githubRefreshAction => 'Refresh';

  @override
  String get githubRefreshSuccess => 'Community stats & quota refreshed';

  @override
  String get githubBenefitsTitle => 'What You Unlock';

  @override
  String get githubBenefitQuotaTitle => 'Update check API quota';

  @override
  String get githubBenefitReposTitle => 'Core repo contributions';

  @override
  String get githubBenefitReposValue => '3 core repos';

  @override
  String get githubBenefitDonationTitle => 'Donation recognition';

  @override
  String get githubBenefitDonationValue => 'Matched via supporters list';

  @override
  String get githubBenefitRewardsTitle => 'Community honors & skins';

  @override
  String get githubBenefitRewardsValue => 'Halo · Skins · Poster seal';

  @override
  String get githubStarredMain => 'Starred BeeCount';

  @override
  String get githubNotStarredMain => 'Not starred yet';

  @override
  String get githubApiQuotaLabel => 'API Rate Limit (resets hourly)';

  @override
  String get githubContributionsTitle => 'Core Repository Contributions';

  @override
  String githubReposCoverage(int active, int total) {
    return '$active / $total repos';
  }

  @override
  String get githubStatCommits => 'Commits';

  @override
  String get githubStatMergedPrs => 'Merged PRs';

  @override
  String get githubStatIssues => 'Issues';

  @override
  String get githubContributionsEmpty => 'No commits, PRs, or issues found yet across the 3 core BeeCount repositories.';

  @override
  String get githubDonationTitle => 'Project Support';

  @override
  String get githubDonationVerified => 'Verified';

  @override
  String get githubDonationThanks => 'Thank you for supporting BeeCount — every contribution helps the project grow steadily.';

  @override
  String get githubMaintainerHonorNote => 'Project maintainer privilege: full Hive Co-Creator honors and all community skins unlocked.';

  @override
  String githubDonationNotFound(String login) {
    return '@$login was not found in the supporters list yet.';
  }

  @override
  String get githubDonationRegisterAction => 'Donated? Register on GitHub';

  @override
  String get githubRewardsTitle => 'Community Rewards';

  @override
  String githubRewardsOpenSkins(int count) {
    return 'View skins ($count)';
  }

  @override
  String get githubRewardHaloTitle => 'Profile Avatar Halo & Badge';

  @override
  String get githubRewardHaloDesc => 'Display your honor ring and pill badge on the Mine screen';

  @override
  String get githubRewardGreetingTitle => 'Community Greeting Subtitle';

  @override
  String get githubRewardGreetingDesc => 'Replace the default Mine slogan with a personal thank-you line';

  @override
  String get githubRewardPosterChopTitle => 'Share Poster Ink Seal';

  @override
  String get githubRewardPosterChopDesc => 'Stamp your minimalist woodblock seal onto exported share cards & annual reports';

  @override
  String get githubRewardPosterChopPreview => 'Preview on exported posters';

  @override
  String get githubCurrentTokenLabel => 'Saved Read-Only Token (Cloud Sync)';

  @override
  String get githubUnbindAction => 'Unlink';

  @override
  String get githubUnbindTitle => 'Unlink GitHub Token';

  @override
  String get githubUnbindMessage => 'This removes the saved token from this device and BeeCount Cloud, and resets any active community skins or honor decorations.';

  @override
  String get githubUnbindConfirm => 'Unlink';

  @override
  String get githubUnboundToast => 'GitHub token cleared';

  @override
  String get githubSkinLockedHintIOS => 'Community Honor Exclusive';

  @override
  String get githubSkinUnlockAction => 'Unlock in Community';

  @override
  String get githubTierCoCreator => 'Hive Co-Creator';

  @override
  String get githubTierCoreContributor => 'Core Bee';

  @override
  String get githubTierBuilder => 'Hive Builder';

  @override
  String get githubTierHiveGuardian => 'Hive Guardian';

  @override
  String get githubTierGoldPatron => 'Gold Patron';

  @override
  String get githubTierSupporter => 'Supporter';

  @override
  String get githubTierStargazer => 'Stargazer';

  @override
  String githubGreetingMaintainer(String login) {
    return 'Creator of BeeCount · @$login';
  }

  @override
  String githubGreetingCoCreator(int commits, String amount) {
    return 'Co-creating BeeCount · $commits commits · ¥$amount supported';
  }

  @override
  String githubGreetingContributor(int commits, int prs) {
    return 'Thank you for contributing · $commits commits · $prs PRs';
  }

  @override
  String githubGreetingSupporter(String tier) {
    return 'Thank you for your warm support · $tier';
  }

  @override
  String get githubGreetingStargazer => 'Thanks for starring BeeCount';

  @override
  String get mineProfileBindGitHub => 'Link GitHub';

  @override
  String get mineProfileBindGitHubSubtitle => 'Unlock open-source badges, halos & skins';

  @override
  String get githubHonorTiersAction => 'Honor Tiers';

  @override
  String get githubHonorTiersTitle => 'Community Honor Tiers';

  @override
  String get githubHonorTiersSubtitle => 'Earned through code contributions and project support; unlocks matching halos, badges, poster chops, and skins.';

  @override
  String get githubHonorTierCurrentHighest => 'Current · Highest Tier';

  @override
  String get githubHonorTierCurrent => 'Current Tier';

  @override
  String get githubHonorTierUnlocked => 'Unlocked';

  @override
  String get githubHonorRuleStargazer => 'Star the main repo TNT-Likely/BeeCount';

  @override
  String get githubHonorRuleBuilder => '≥1 commit or ≥1 merged PR across the 3 core repos (Issues excluded)';

  @override
  String get githubHonorRuleCoreContributor => '≥5 merged PRs, ≥20 commits, or code across ≥2 core repos';

  @override
  String get githubHonorRuleSupporter => 'Total support > ¥0 (matched in supporters registry)';

  @override
  String get githubHonorRuleGoldPatron => 'Total support ≥ ¥50';

  @override
  String get githubHonorRuleHiveGuardian => 'Total support ≥ ¥150';

  @override
  String get githubHonorRuleCoCreator => 'Both code contribution & support, or project maintainer (highest tier)';

  @override
  String get githubHonorRewardStargazer => 'Dotted star ring · Stargazer badge';

  @override
  String get githubHonorRewardCode => 'Celadon/Indigo halo · Woodblock Lamp skin · Contributor chop';

  @override
  String get githubHonorRewardDonation => 'Amber gold halo · Honey Jar skin · Supporter chop';

  @override
  String get githubHonorRewardCoCreator => 'Double crown halo · All 3 collector skins · Vermilion Co-Creator chop';

  @override
  String get v4InsightsCustomRangeTitle => 'Custom range';

  @override
  String get v4InsightsCustomPresets => 'Quick presets';

  @override
  String get v4InsightsCustomDates => 'Start & end date';

  @override
  String get v4InsightsCustomStartDate => 'Start date';

  @override
  String get v4InsightsCustomEndDate => 'End date';

  @override
  String get v4InsightsCustomApply => 'Apply';

  @override
  String get v4InsightsPresetLast7Days => 'Last 7d';

  @override
  String get v4InsightsPresetLast30Days => 'Last 30d';

  @override
  String get v4InsightsPresetThisQuarter => 'This quarter';

  @override
  String get v4InsightsPresetLastQuarter => 'Last quarter';

  @override
  String get v4InsightsPresetLast6Months => 'Last 6m';

  @override
  String get v4InsightsPresetLastYear => 'Last 1y';

  @override
  String v4InsightsCustomSpanDays(int count) {
    return '$count days';
  }

  @override
  String v4InsightsCustomHintDay(int count) {
    return '$count days · Daily trend';
  }

  @override
  String v4InsightsCustomHintMonth(int count) {
    return '$count days · Monthly trend';
  }

  @override
  String v4InsightsCustomHintYear(int count) {
    return '$count days · Yearly trend';
  }

  @override
  String get v4InsightsCustomInvalidOrder => 'Start date cannot be after end date';

  @override
  String get v4InsightsCustomFutureDate => 'End date cannot be after today';

  @override
  String get v4InsightsBucketDay => 'Daily';

  @override
  String get v4InsightsBucketMonth => 'Monthly';

  @override
  String get v4InsightsBucketYear => 'Yearly';

  @override
  String get v4InsightsAverageCustomDays => 'Uses elapsed days in the custom range up to today, including days without entries. Future dates are excluded.';

  @override
  String get v4InsightsCustomPosterSubtitle => 'Custom range summary';

  @override
  String get pollEntryTitle => 'Product Polls';

  @override
  String pollEntryPendingMulti(int count) {
    return '$count active surveys · Share your thoughts';
  }

  @override
  String get pollEntryAllCompleted => 'All surveys completed · View anytime';

  @override
  String get pollBadgeOngoing => 'Active';

  @override
  String pollBadgePendingCount(int count) {
    return '$count to vote';
  }

  @override
  String get pollBadgePending => 'Open';

  @override
  String get pollBadgeVoted => 'Voted';

  @override
  String get pollBannerAction => 'Vote';

  @override
  String pollBannerMetaMulti(int count) {
    return 'Official poll · $count active';
  }

  @override
  String get pollBannerMetaLongTerm => 'Official poll · Always open';

  @override
  String pollBannerMetaDeadline(String date) {
    return 'Official poll · Closes $date';
  }

  @override
  String pollSheetTitle(int count) {
    return 'Active polls ($count)';
  }

  @override
  String get pollMetaLongTerm => 'Always open';

  @override
  String pollMetaDeadline(String date) {
    return 'Closes $date';
  }

  @override
  String get pollLoadFailed => 'Unable to load the poll. Check your network or open it in your browser.';

  @override
  String get creditStatementDueTitle => 'Statement due';

  @override
  String creditStatementBilledRange(String range) {
    return '$range · Billed';
  }

  @override
  String creditStatementDatesShort(String billingDate, String dueDate) {
    return 'Bill $billingDate · Due $dueDate';
  }

  @override
  String creditStatementBillDateOnly(String billingDate) {
    return 'Bill $billingDate';
  }

  @override
  String creditStatementDatesMonthly(int billingDay, int dueDay) {
    return 'Statement day $billingDay · Due day $dueDay';
  }

  @override
  String creditStatementBillingDayOnly(int billingDay) {
    return 'Statement day $billingDay';
  }

  @override
  String creditStatementDaysLeft(int days) {
    return '${days}d left';
  }

  @override
  String get creditStatementDueTodayShort => 'Due today';

  @override
  String get creditStatementPaidOff => 'Paid off';

  @override
  String get creditStatementDetailsShort => 'Details';

  @override
  String creditStatementUnbilledHint(String amount) {
    return 'Unbilled spending $amount (next cycle)';
  }

  @override
  String get creditStatementNoUnbilledHint => 'No new unbilled spending since statement date';

  @override
  String get creditStatementRuleButton => 'Rule';

  @override
  String get creditStatementExpandBreakdown => 'Show statement breakdown';

  @override
  String get creditStatementCollapseBreakdown => 'Hide statement breakdown';

  @override
  String get creditStatementCarryover => 'Previous carryover';

  @override
  String get creditStatementOpeningOverpayment => 'Opening credit';

  @override
  String get creditStatementCycleExpense => 'Cycle spending';

  @override
  String get creditStatementCashOutSublabel => 'Includes cash advance / transfer out';

  @override
  String get creditStatementCashOutBadge => 'Noted';

  @override
  String get creditStatementCycleRefund => 'Cycle refunds';

  @override
  String get creditStatementCycleRepayment => 'Cycle repayments';

  @override
  String get creditStatementTotalDue => 'Total statement due';

  @override
  String get creditStatementRuleSummaryPrefix => 'Rule: ';

  @override
  String get creditStatementRuleModify => 'Edit';

  @override
  String get creditStatementDisclaimer => 'Estimated from recorded transactions and statement day. Post-statement spending and repayments roll into the next cycle; refer to your bank statement.';

  @override
  String get creditStatementLoadFailed => 'Failed to load statement';

  @override
  String get creditStatementLoadFailedDetail => 'Total debt is unaffected. Retry to recalculate the local billing cycle.';

  @override
  String get creditBillingDayRuleTitle => 'Statement-day transactions';

  @override
  String get creditBillingDayRuleNextCycle => 'Next cycle (default)';

  @override
  String get creditBillingDayRuleCurrentCycle => 'Current cycle';

  @override
  String get creditBillingDayRuleNextCycleShort => 'Statement day counts toward next cycle';

  @override
  String get creditBillingDayRuleCurrentCycleShort => 'Statement day counts toward current cycle';

  @override
  String get creditBillingDayRuleNeedDay => 'Select a statement day first to configure same-day attribution.';

  @override
  String creditBillingDayRuleNextCycleDesc(int day) {
    return 'Transactions on day $day are counted in the next billing cycle (standard for most banks).';
  }

  @override
  String creditBillingDayRuleCurrentCycleDesc(int day) {
    return 'Transactions on day $day are counted in the current billing cycle.';
  }

  @override
  String get creditDetailLimitAndAccount => 'Credit & Account';

  @override
  String get creditDetailAccountInfo => 'Account Info';

  @override
  String creditDetailUsedPercent(String percent) {
    return '$percent used';
  }

  @override
  String get creditDetailTotalDebtNetWorth => 'Total Debt (in Net Worth)';

  @override
  String get creditDetailOverpaymentNetWorth => 'Overpayment (in Net Worth)';

  @override
  String get creditDetailUnbilledNextCycle => 'Unbilled (Next Cycle)';

  @override
  String get creditDetailUnbilledLabel => 'Unbilled';

  @override
  String get creditDetailUnbilledNone => 'None';

  @override
  String get creditDetailTotalDebtLabel => 'Total Debt';

  @override
  String get creditDetailCardNoteLabel => 'Note';

  @override
  String get creditDetailPaymentDueLabel => 'Payment Due';

  @override
  String get creditDetailSetBillingDayPrompt => 'Set a billing day to calculate statement due';

  @override
  String get creditDetailSetBillingDayAction => 'Set up';

  @override
  String get creditDetailEstimateFootnote => 'Available credit and statement due are estimated from recorded transactions; refer to your bank statement.';

  @override
  String get creditDetailStatementFootnote => 'Estimated from recorded transactions; refer to your bank statement.';

  @override
  String get creditDetailStatementFallbackError => 'Failed to load statement; showing total debt instead';

  @override
  String creditDetailDatesCompact(int billingDay, int dueDay) {
    return 'Bills day $billingDay · Due day $dueDay';
  }

  @override
  String creditDetailBillingDayCompact(int billingDay) {
    return 'Bills day $billingDay';
  }

  @override
  String get creditDetailRuleCurrentPill => 'Billing day in current';

  @override
  String creditDetailPaymentDayCountdown(int day, String countdown) {
    return 'Day $day · $countdown';
  }

  @override
  String get creditCardBillingDayRequired => 'Please select a billing day';

  @override
  String get creditCardPaymentDueDayRequired => 'Please select a payment due day';

  @override
  String get creditCardDaysSoftHint => 'Add billing and payment due days to enable current statement and payment reminders';

  @override
  String get creditDetailBillingDayMissingTitle => 'Billing day not set · Statement disabled';

  @override
  String get creditDetailBillingDayMissingBody => 'Only total debt is shown. Add billing and payment due days to calculate statement due and enable reminders.';

  @override
  String get creditDetailPaymentDueMissingTitle => 'Payment due day not set · Reminders disabled';

  @override
  String get creditDetailPaymentDueMissingBody => 'Add a payment due day to show due countdown and enable payment reminders.';

  @override
  String get creditListBillingDayMissingTag => 'Set billing day ›';

  @override
  String get creditListPaymentDueMissingTag => 'Set due day ›';

  @override
  String categoryPickerUseParent(String name) {
    return 'Use \"$name\"';
  }

  @override
  String get analyticsCategoryUnspecified => 'Unspecified';

  @override
  String get categoryDetailBackToFamily => 'View all';

  @override
  String get categoryDetailDirectOnlyHint => 'Direct transactions only';

  @override
  String get updateBannerAction => 'Update';

  @override
  String updateAvailablePill(String version) {
    return 'New $version';
  }

  @override
  String get agentRecordNotSaved => 'This transaction was not saved. Please try again.';

  @override
  String get aiCloudConsentRequired => 'Choose a cloud provider in AI Settings and consent to data sharing.';

  @override
  String get aiOnDeviceProvider => 'On-device';

  @override
  String aiOnDeviceModelSize(String size) {
    return 'Text model · about $size';
  }

  @override
  String aiOnDeviceBaseSize(String size) {
    return 'Base model · about $size';
  }

  @override
  String get aiOnDeviceBaseRemoveConfirm => 'Removing the base model pauses on-device text and image understanding. Download it again to resume.';

  @override
  String get aiOnDeviceVisionTitle => 'Vision extension';

  @override
  String aiOnDeviceVisionSize(String size) {
    return 'About $size · requires the base model';
  }

  @override
  String get aiOnDeviceVisionNeedsBase => 'Download the base model first.';

  @override
  String get aiOnDeviceVisionDownload => 'Download vision extension';

  @override
  String get aiOnDeviceVisionTest => 'Test image understanding';

  @override
  String get aiOnDeviceVisionTestPassed => 'Test passed. The on-device model recognized the sample image.';

  @override
  String get aiOnDeviceVisionRemove => 'Remove vision extension';

  @override
  String get aiOnDeviceVisionRemoveConfirm => 'Removing the vision extension pauses on-device image understanding. Download it again to resume.';

  @override
  String get aiOnDeviceVisionChooseHint => 'Choose On device under Image understanding to recognize bills offline.';

  @override
  String get aiOnDeviceVisionRecovery => 'On-device image understanding is unavailable. Check the base model and vision extension in AI Settings, or choose another image provider.';

  @override
  String get aiOnDeviceInvalidImage => 'Couldn\'t read this image. Choose another image and try again.';

  @override
  String aiOnDeviceSpeechSize(String size) {
    return 'Speech model · about $size';
  }

  @override
  String get aiOnDeviceSpeechDownload => 'Download speech model';

  @override
  String get aiOnDeviceSpeechTest => 'Test speech to text';

  @override
  String aiOnDeviceSpeechTestPassed(String transcript) {
    return 'Sample transcript: $transcript';
  }

  @override
  String get aiOnDeviceSpeechRemove => 'Remove speech model';

  @override
  String get aiOnDeviceSpeechRemoveConfirm => 'Removing the speech model pauses on-device transcription. Download it again to resume.';

  @override
  String get aiOnDeviceSpeechChooseHint => 'Select On-device under Capability Binding → Speech to Text. Select On-device for Text Chat as well to record expenses entirely offline.';

  @override
  String get aiOnDeviceSpeechRecovery => 'On-device transcription is unavailable. Check the speech model in AI Settings or select another speech provider.';

  @override
  String get aiOnDeviceInvalidAudio => 'Couldn\'t read the recording. Please record a new clip.';

  @override
  String get aiOnDevicePending => 'Download required';

  @override
  String get aiOnDeviceDownloading => 'Downloading model';

  @override
  String get aiOnDevicePaused => 'Download paused';

  @override
  String get aiOnDeviceVerifying => 'Verifying model file';

  @override
  String get aiOnDeviceReady => 'Ready';

  @override
  String get aiOnDeviceDownloadFailed => 'Download interrupted. Check your connection and try again.';

  @override
  String get aiOnDeviceIntegrityFailed => 'Model verification failed. Download the model again.';

  @override
  String get aiOnDeviceStorageFailed => 'Couldn\'t access the model. Check available storage and try again.';

  @override
  String get aiOnDeviceDownload => 'Download model';

  @override
  String get aiOnDeviceResume => 'Resume download';

  @override
  String get aiOnDevicePause => 'Pause';

  @override
  String get aiOnDeviceRemove => 'Remove model';

  @override
  String get aiOnDeviceRemoveConfirm => 'Removing the model frees storage. If you selected on-device, download it again to continue or choose another provider.';

  @override
  String get aiOnDeviceTest => 'Test model';

  @override
  String get aiOnDeviceTestPassed => 'Test passed. The on-device model completed the sample tool call.';

  @override
  String get aiOnDeviceDownloadHint => 'Once installed, the model can run text chat offline.';

  @override
  String get aiOnDeviceChooseHint => 'Select On-device under Capability Binding → Text Chat to use this model in the AI assistant.';

  @override
  String get aiOnDeviceUnsupported => 'On-device models are unavailable on this device or app build.';

  @override
  String get aiOnDeviceRecovery => 'The on-device model is unavailable. Check the model in AI Settings or select another text provider.';

  @override
  String get aiOnDeviceContextTooLong => 'This conversation is too long for the on-device model. Shorten your request or start a new chat.';

  @override
  String get aiOnDeviceTimedOut => 'The on-device model timed out. Try again.';

  @override
  String get aiOnDeviceFailed => 'The on-device model couldn\'t complete the request. Try again.';

  @override
  String get aiOnDeviceSourceTitle => 'Download Source';

  @override
  String aiOnDeviceSourceRow(String source) {
    return '$source · switches to the next site if one is unreachable';
  }

  @override
  String get aiOnDeviceSourceAutomatic => 'Automatic';

  @override
  String get aiOnDeviceSourceAutomaticHint => 'Uses the site that worked last time';

  @override
  String get aiOnDeviceSourceModelScope => 'ModelScope';

  @override
  String get aiOnDeviceSourceModelScopeHint => 'Reachable from mainland China without a proxy';

  @override
  String get aiOnDeviceSourceHuggingFace => 'Hugging Face';

  @override
  String get aiOnDeviceSourceHuggingFaceHint => 'Where the model authors publish the files';

  @override
  String aiOnDeviceConnectingSource(String source) {
    return 'Connecting to $source…';
  }

  @override
  String aiOnDeviceDownloadSource(String source) {
    return 'Source: $source';
  }

  @override
  String get smartBillingGroupAiAndTasks => 'AI & Tasks';

  @override
  String get smartBillingGroupExecution => 'Recognition & Saving';

  @override
  String get smartBillingGroupAutomation => 'System Automation';

  @override
  String get smartBillingGroupPreferences => 'Bookkeeping Preferences';

  @override
  String get smartBillingGroupGuide => 'Usage Guide';

  @override
  String get smartBillingGuideAccordionTitle => 'How to Trigger';

  @override
  String get smartBillingGuideAccordionSubtitle => 'Long-press the bottom \"Add\" button for camera, gallery, or voice';

  @override
  String get smartBillingBackgroundModeTitle => 'Run silently in background';

  @override
  String get smartBillingBackgroundModeDesc => 'Return immediately after picking media or speaking; get notified when done';

  @override
  String get smartBillingReviewModeTitle => 'Review before saving';

  @override
  String get smartBillingReviewModeDesc => 'Auto-save is on by default; enable to hold AI results in the Task Center for review';

  @override
  String get smartBillingModeSummaryDefault => 'Active: Foreground · Auto-save (default)\nWaits in a dialog and saves automatically; tap \"Background\" if it takes long.';

  @override
  String get smartBillingModeSummaryBgAuto => 'Active: Background · Auto-save\nReturns immediately and saves in the background with a notification; errors stay retryable in Task Center.';

  @override
  String get smartBillingModeSummaryFgReview => 'Active: Foreground · Review before saving\nHolds recognized entries in the AI Task Center for review before writing to the ledger.';

  @override
  String get smartBillingModeSummaryBgReview => 'Active: Background · Review before saving\nNever blocks the UI; notifies you when ready to review receipts/transcripts and confirm in Task Center.';

  @override
  String get smartBillingAiStatusEnabled => 'Enabled';

  @override
  String get smartBillingAiStatusDisabled => 'Disabled';

  @override
  String get smartBillingAutoStatusOn => 'On';

  @override
  String get smartBillingAutoStatusOff => 'Off';

  @override
  String get aiTaskCenterTitle => 'AI Task Center';

  @override
  String get aiTaskCenterSubtitle => 'Background progress, pending confirmations, and 7-day history';

  @override
  String aiTaskBadgePending(int count) {
    return '$count to review';
  }

  @override
  String aiTaskBadgeRunning(int count) {
    return '$count running';
  }

  @override
  String aiTaskBadgeFailed(int count) {
    return '$count failed';
  }

  @override
  String get aiTaskBadgeHistory => '7-day history';

  @override
  String get aiTaskTabPending => 'Review';

  @override
  String get aiTaskTabRunning => 'Running';

  @override
  String get aiTaskTabAnomaly => 'Issues';

  @override
  String get aiTaskTabDone => 'Done';

  @override
  String aiTaskHomeBannerPendingTitle(int count) {
    return '$count AI bill(s) to confirm';
  }

  @override
  String get aiTaskHomeBannerPendingDetail => 'Tap to check receipt or transcript and save';

  @override
  String aiTaskHomeBannerPendingWithRunning(int runningCount) {
    return '$runningCount more running in background';
  }

  @override
  String aiTaskHomeBannerRunningTitle(int count) {
    return 'AI recognizing in background ($count)';
  }

  @override
  String aiTaskHomeBannerRunningDetail(String source) {
    return '$source · You can keep using the app';
  }

  @override
  String aiTaskHomeBannerFailedTitle(int count) {
    return '$count AI task(s) need attention';
  }

  @override
  String get aiTaskHomeBannerFailedDetail => 'Retry or record manually with the original receipt';

  @override
  String get aiTaskHomeBannerGoReview => 'Review';

  @override
  String get aiTaskHomeBannerView => 'View';

  @override
  String get aiTaskSourceImage => 'Gallery';

  @override
  String get aiTaskSourceCamera => 'Camera';

  @override
  String get aiTaskSourceVoice => 'Voice';

  @override
  String get aiTaskSourceScreenshot => 'Screenshot';

  @override
  String get aiTaskSourceShare => 'Shared Image';

  @override
  String get aiTaskSourceShortcut => 'Shortcut';

  @override
  String aiTaskStageQueued(int ahead) {
    return 'Queued ($ahead ahead)';
  }

  @override
  String get aiTaskStagePreparing => 'Preparing input…';

  @override
  String get aiTaskStageTranscribing => 'Transcribing audio…';

  @override
  String get aiTaskStageInferring => 'Extracting bill details…';

  @override
  String get aiTaskStageMatching => 'Matching category & account…';

  @override
  String get aiTaskRunningHintReview => 'Results will wait in Review; you can leave this page';

  @override
  String get aiTaskRunningHintAuto => 'Will auto-save and notify you; you can leave this page';

  @override
  String get aiTaskQueueSerialHint => 'Runs serially to keep device memory safe';

  @override
  String get aiTaskEvidenceImageTitle => 'Original receipt saved locally';

  @override
  String get aiTaskEvidenceImageSubtitle => 'Tap to inspect · Attached automatically on save';

  @override
  String get aiTaskEvidenceImageNoAttach => 'Tap to inspect original image';

  @override
  String get aiTaskEvidenceVoiceSubtitle => 'Voice transcript · Verify before saving';

  @override
  String get aiTaskEvidenceTextSubtitle => 'Original shortcut text';

  @override
  String get aiTaskWarningFallbackCategory => 'Fallback category';

  @override
  String get aiTaskWarningMissingAccount => 'No account matched';

  @override
  String get aiTaskWarningMissingRate => 'No local FX rate (1:1)';

  @override
  String get aiTaskWarningPossibleDuplicate => 'Possible duplicate';

  @override
  String get aiTaskWarningLedgerMissing => 'Target ledger removed — please edit';

  @override
  String get aiTaskActionConfirm => 'Confirm';

  @override
  String aiTaskActionConfirmSelected(int count) {
    return 'Confirm ($count)';
  }

  @override
  String get aiTaskActionConfirmAll => 'Confirm All';

  @override
  String get aiTaskActionEdit => 'Edit';

  @override
  String get aiTaskActionDiscard => 'Ignore';

  @override
  String get aiTaskActionDiscardGroup => 'Ignore All';

  @override
  String get aiTaskActionCancel => 'Cancel';

  @override
  String get aiTaskActionRetry => 'Retry';

  @override
  String get aiTaskActionManualBook => 'Record Manually';

  @override
  String get aiTaskActionDelete => 'Delete';

  @override
  String get aiTaskActionClearDone => 'Clear History';

  @override
  String get aiTaskActionMoveToBackground => 'Run in Background';

  @override
  String get aiTaskActionViewOriginal => 'View Image';

  @override
  String aiTaskBatchSummary(int count) {
    return '$count selected to confirm';
  }

  @override
  String get aiTaskBatchSub => 'Saves to ledger and syncs immediately';

  @override
  String get aiTaskConfirmAllDialogTitle => 'Confirm all pending bills?';

  @override
  String aiTaskConfirmAllDialogBody(int count) {
    return '$count pending draft(s) will be written to your ledger and synced.';
  }

  @override
  String get aiTaskStatusFailedBadge => 'Failed';

  @override
  String get aiTaskStatusNoBillBadge => 'No bill detected';

  @override
  String get aiTaskStatusConfirmedBadge => 'Confirmed';

  @override
  String get aiTaskStatusAutoBookedBadge => 'Auto-saved';

  @override
  String get aiTaskStatusDiscardedBadge => 'Ignored';

  @override
  String get aiTaskStatusCancelledBadge => 'Cancelled';

  @override
  String get aiTaskNoBillReason => 'No valid payment bill was detected in this input';

  @override
  String get aiTaskDoneRetentionHint => 'Kept locally for 7 days, then cleaned automatically';

  @override
  String aiTaskBookedBills(int count) {
    return 'Transactions saved · $count';
  }

  @override
  String get aiTaskEmptyPendingTitle => 'Nothing to review';

  @override
  String get aiTaskEmptyPendingDescReview => 'Recognized AI drafts will appear here for quick confirmation or editing.';

  @override
  String get aiTaskEmptyPendingDescAuto => 'Auto-save mode is active. Enable \"Review before saving\" in Smart Billing to hold results here.';

  @override
  String get aiTaskEmptyRunningTitle => 'No active recognition tasks';

  @override
  String get aiTaskEmptyRunningDesc => 'Enable \"Run silently in background\" to queue image or voice recognition without blocking the UI.';

  @override
  String get aiTaskEmptyAnomalyTitle => 'No issues';

  @override
  String get aiTaskEmptyAnomalyDesc => 'Timed-out, failed, or unrecognized items stay here so you can retry or record manually.';

  @override
  String get aiTaskEmptyDoneTitle => 'No history in the last 7 days';

  @override
  String get aiTaskEmptyDoneDesc => 'Confirmed, auto-saved, and ignored tasks are kept locally for 7 days.';

  @override
  String get aiTaskToastQueuedReview => 'Queued in background; results will wait for review';

  @override
  String get aiTaskToastQueuedAuto => 'Queued in background; will auto-save and notify you';

  @override
  String aiTaskToastConfirmedCount(int count) {
    return 'Saved $count bill(s)';
  }

  @override
  String aiTaskToastConfirmedPartial(int confirmed, int skipped) {
    return 'Saved $confirmed, skipped $skipped needing attention';
  }

  @override
  String get aiTaskToastDiscarded => 'Ignored and cleaned staged media';

  @override
  String get aiTaskToastRetried => 'Re-queued for recognition';

  @override
  String get aiTaskToastRetryMediaMissing => 'Original media is no longer available';

  @override
  String get aiTaskToastCancelled => 'Recognition task cancelled';

  @override
  String get aiTaskToastDoneCleared => 'History cleared';

  @override
  String aiTaskToastPendingReady(int count) {
    return 'AI finished: $count bill(s) ready to review';
  }

  @override
  String aiTaskToastAutoBooked(String amount) {
    return 'Auto-saved in background: $amount';
  }

  @override
  String get aiTaskToastFailed => 'Background recognition failed; retry in Task Center';

  @override
  String aiTaskEditorBannerVoice(String text) {
    return 'Transcript: $text';
  }

  @override
  String aiTaskEditorBannerImage(String source) {
    return '$source receipt attached automatically on save';
  }

  @override
  String aiTaskEditorBannerText(String text) {
    return 'Source text: $text';
  }

  @override
  String get aiTaskNotifyChannelName => 'AI Recognition Tasks';

  @override
  String get aiTaskNotifyChannelDesc => 'Background AI progress, pending reviews, and auto-book results';

  @override
  String get aiTaskBgServiceTitle => 'BeeCount is recognizing bills';

  @override
  String aiTaskBgServiceBody(int count) {
    return '$count task(s) remaining in background queue';
  }

  @override
  String aiTaskNotifyPendingTitle(int count) {
    return '$count AI bill(s) to confirm';
  }

  @override
  String aiTaskNotifyPendingBody(String amount, String note) {
    return '$amount · $note. Tap to review in Task Center';
  }

  @override
  String get aiTaskNotifyTapToReview => 'Tap to review in AI Task Center';

  @override
  String get aiTaskNotifyIosPausedTitle => 'Background recognition paused';

  @override
  String get aiTaskNotifyIosPausedBody => 'Open BeeCount to automatically resume remaining AI tasks';

  @override
  String get aiTaskErrorInterrupted => 'Interrupted while the app was closed. Tap Retry to run again.';

  @override
  String get aiTaskErrorMediaMissing => 'Original image or audio file is missing';

  @override
  String get aiTaskAccountUnmatched => 'No account';

  @override
  String get storageAiTaskCache => 'AI task cache';

  @override
  String storageClearAiTaskCacheMessage(String size) {
    return 'Clears finished or expired AI task files ($size). Active and pending tasks are kept safe.';
  }

  @override
  String get accountTypeDeposit => 'Fixed Deposit';

  @override
  String get loanOverpayment => 'Loan Overpayment';

  @override
  String get accountGroupDaily => 'Daily Funds';

  @override
  String get accountGroupLiability => 'Credit & Debt';

  @override
  String get accountGroupInvestment => 'Investments & Savings';

  @override
  String get accountGroupFixedReceivable => 'Fixed & Receivable';

  @override
  String get accountExcludeFromTotal => 'Exclude from total assets';

  @override
  String get accountExcludeFromTotalDesc => 'Excluded from net worth, total assets/liabilities, composition, and trends. Recording and transfers still work.';

  @override
  String get accountExcludedTag => 'Excluded';

  @override
  String accountExcludedSummaryCount(int count) {
    return '$count account(s) excluded from net worth';
  }

  @override
  String get accountGroupHasExcluded => 'Contains excluded';

  @override
  String accountMoreAccountsCount(int count) {
    return 'More +$count';
  }

  @override
  String get accountGroupCollapsedHint => 'Collapsed by default';

  @override
  String get accountReconcileUpdateMarketValue => 'Update Value';

  @override
  String get accountReconcileUpdateValuation => 'Update Valuation';

  @override
  String get accountReconcileUpdateDebt => 'Update Debt';

  @override
  String get accountReconcileAdjustBalance => 'Reconcile';

  @override
  String get accountReconcileActionRepay => 'Repay / Transfer';

  @override
  String get accountReconcileActionCollect => 'Collect / Lend';

  @override
  String accountReconcileTargetLedger(String name) {
    return 'Ledger: $name';
  }

  @override
  String get accountReconcileSelectLedger => 'Record adjustment in ledger';

  @override
  String accountReconcileCategoryChip(String name) {
    return 'Category: $name';
  }

  @override
  String get accountReconcileExcludeStats => 'Exclude from income/expense';

  @override
  String get accountReconcileExcludeBudget => 'Exclude from budget';

  @override
  String get accountReconcileLoanInputHint => 'Enter remaining debt as a positive amount (stored internally as a liability).';

  @override
  String accountReconcileLoanOverpayNotice(String amount) {
    return 'This loan now has a positive balance ($amount), counted as an asset without offsetting other liabilities.';
  }

  @override
  String accountBalanceAdjustmentNote(String oldBalance, String newBalance) {
    return 'Balance adjustment: $oldBalance → $newBalance';
  }

  @override
  String get accountTypeSwitchAssetOnlyHint => 'Asset types can be freely switched; cross-switching with liability types is disabled.';

  @override
  String get accountTypeSwitchLiabilityOnlyHint => 'Liability types cannot switch directly to asset types.';

  @override
  String accountLegacyFlowBannerTitle(int count, String delta) {
    return 'Upgrade check: $count historical transaction(s) detected ($delta)';
  }

  @override
  String get accountLegacyFlowBannerBody => 'Cloud sync is active, so opening balance was not modified silently. Choose how to reconcile this former valuation account:';

  @override
  String accountLegacyFlowKeepOld(String amount) {
    return 'Keep $amount';
  }

  @override
  String accountLegacyFlowRecalc(String amount) {
    return 'Use flows ($amount)';
  }

  @override
  String get accountSharedBalanceHidden => 'Shared account';

  @override
  String accountReconcileCreateDescExcludeBoth(String category) {
    return 'Also records a \"$category\" transaction for audit history, excluded from income/expense and budget statistics.';
  }

  @override
  String accountReconcileCreateDescExcludeStats(String category) {
    return 'Also records a \"$category\" transaction, excluded from income/expense statistics but included in budgets.';
  }

  @override
  String accountReconcileCreateDescExcludeBudget(String category) {
    return 'Also records a \"$category\" transaction, included in income/expense statistics but excluded from budgets.';
  }

  @override
  String accountReconcileCreateDescIncludeBoth(String category) {
    return 'Also records a \"$category\" transaction, included in income/expense and budget statistics.';
  }

  @override
  String get accountReconcileNoWritableLedgerHint => 'No owned ledger available. Only balance-only updates are supported until you create a personal ledger.';

  @override
  String get accountDetailNoOwnedLedgerHint => 'No owned ledger available. Please create a personal ledger before recording transactions for this account.';

  @override
  String get accountIncludedInNetWorth => 'Included in net worth, total assets/liabilities, composition, and net worth trends.';

  @override
  String get v4AssetsHiddenAllExcluded => 'All hidden accounts below are excluded from net worth.';

  @override
  String get v4AssetsHiddenPartialIncluded => 'Hidden accounts not marked as excluded remain included in net worth.';

  @override
  String get widgetGuideExpand => 'Show steps';

  @override
  String get widgetGuideCollapse => 'Hide';

  @override
  String get widgetAndroidRomTip => 'Xiaomi HyperOS / MIUI tip: if BeeCount is not on the first tab, tap \"All\" at top-right and scroll to \"Android widgets\".';

  @override
  String get widgetCategoryAll => 'All';

  @override
  String get widgetCategoryFlow => 'Cash Flow';

  @override
  String get widgetCategoryAsset => 'Assets & Budget';

  @override
  String get widgetCategoryHabit => 'Quick & Habits';

  @override
  String get widgetHotzoneGlance => 'Tap left for expense · right for income';

  @override
  String get widgetHotzoneQuickAdd => 'Tap card to add an expense';

  @override
  String get widgetHotzoneDashboard => 'Tap top for details · bottom button to add';

  @override
  String get widgetHotzoneNetWorth => 'Tap to open assets overview';

  @override
  String get widgetHotzoneBudget => 'Tap to open budget details';

  @override
  String get widgetHotzoneRecent => 'Tap to view transactions';

  @override
  String get widgetHotzoneRhythm => 'Tap to view insights';

  @override
  String get widgetHotzoneBeeTrail => 'Tap to record and light today\'s hex';

  @override
  String get widgetStageWallpaper => 'Wallpaper';

  @override
  String get widgetStageWhite => 'White';

  @override
  String widgetGridLabel(String grid) {
    return 'Grid $grid';
  }

  @override
  String get widgetRhythmLess => 'Less';

  @override
  String get widgetRhythmMore => 'More';

  @override
  String get widgetBeeTrailActive => 'Active';

  @override
  String widgetRecentCount(int count) {
    return 'Last $count';
  }

  @override
  String widgetBudgetDaysLeft(int days) {
    return '${days}d left';
  }

  @override
  String get assetCompositionByType => 'By type';

  @override
  String get assetCompositionByGroup => 'By group';

  @override
  String assetCompositionOtherCount(int count) {
    return 'Other ($count)';
  }

  @override
  String assetCompositionGroupCount(int count) {
    return '$count groups';
  }

  @override
  String aiTaskHomeBannerPendingWithAnomaly(int anomalyCount) {
    return '$anomalyCount issue(s) also need attention · Tap to review';
  }

  @override
  String aiTaskBadgePendingAndAnomaly(int pendingCount, int anomalyCount) {
    return '$pendingCount pending · $anomalyCount issue(s)';
  }

  @override
  String get aiOnDeviceTestStatusPassed => 'Passed';

  @override
  String get aiOnDeviceTestStatusFailed => 'Failed';

  @override
  String get aiOnDeviceTestInputLabel => 'Test Input';

  @override
  String get aiOnDeviceTestOutputLabel => 'Model Output';

  @override
  String aiOnDeviceTestExpectedHint(String expected) {
    return 'Expected: $expected';
  }

  @override
  String aiOnDeviceSpeechTestInput(String sample) {
    return 'Built-in Chinese sample audio ($sample)';
  }

  @override
  String get aiOnDeviceVisionTestImageLabel => '224×224 solid color test image';

  @override
  String get accountReconcileLedgerLabel => 'Target Ledger';

  @override
  String get accountReconcileCategoryLabel => 'Adjustment Category';

  @override
  String get accountReconcileSelectCategory => 'Select Adjustment Category';

  @override
  String get aiSceneSectionTitle => 'Models by Scenario';

  @override
  String get aiSceneChat => 'AI Chat';

  @override
  String get aiSceneTextBookkeeping => 'Text Bookkeeping';

  @override
  String get aiSceneImageBookkeeping => 'Image Bookkeeping';

  @override
  String get aiSceneSpeechToText => 'Speech to Text';

  @override
  String get aiRouteLocalTag => 'On-Device';

  @override
  String get aiRouteCloudTag => 'Cloud';

  @override
  String get aiSpeechPipelineAllLocalNote => 'Speech is transcribed and then parsed by the text bookkeeping model—both steps run on-device.';

  @override
  String aiSpeechPipelineMixedNote(String speechTarget, String textTarget) {
    return 'Speech is transcribed via $speechTarget, then bills are extracted via $textTarget.';
  }

  @override
  String get aiSettingsTaskCenterTitle => 'AI Task Center';

  @override
  String get aiSettingsTaskCenterSubtitle => 'View bookkeeping tasks and chat progress';

  @override
  String aiSettingsTaskCenterActiveCount(int count) {
    return '$count conversation(s) need attention';
  }

  @override
  String get aiSettingsProviderManageSubtitle => 'Discover models and test connections';

  @override
  String aiSettingsProviderConfiguredCount(int count) {
    return '$count configured';
  }

  @override
  String get aiScenePickerChatNote => 'Ledger queries require tool calling. On-device models may respond more slowly.';

  @override
  String get aiScenePickerTextNote => 'Used for quick text bookkeeping, notifications, and bill extraction after transcription.';

  @override
  String get aiScenePickerVisionNote => 'Used for gallery, camera, and screenshot recognition.';

  @override
  String get aiScenePickerSpeechNote => 'Transcribed text is then passed to Text Bookkeeping for bill extraction.';

  @override
  String get aiSceneManageProvidersAction => 'Manage Providers & Models';

  @override
  String get aiSceneModelCapLedgerTools => 'Ledger Tools';

  @override
  String get aiSceneModelCapThinking => 'Adjustable Thinking';

  @override
  String get aiSceneModelCapUnverified => 'Capabilities Unverified';

  @override
  String get aiSceneModelCapChatOnly => 'Chat only, no ledger queries';

  @override
  String aiSceneModelSelectedToast(String scene, String model) {
    return '$scene set to $model';
  }

  @override
  String aiSceneConsentTitle(String provider, String scene) {
    return 'Use $provider for $scene?';
  }

  @override
  String get aiSceneConsentChatBody => 'Your questions and the ledger data needed to answer them will be sent to this provider. Data is processed by this provider and may incur charges.';

  @override
  String get aiSceneConsentTextBody => 'Text to be extracted—including transcribed speech—will be sent to this provider. Data is processed by this provider and may incur charges.';

  @override
  String get aiSceneConsentVisionBody => 'Images selected for recognition will be sent and may contain personal information. Data is processed by this provider and may incur charges.';

  @override
  String get aiSceneConsentSpeechBody => 'Audio recordings for transcription will be sent to this provider. Data is processed by this provider and may incur charges.';

  @override
  String get aiSceneConsentIncludeHistoryTitle => 'Include existing conversation';

  @override
  String get aiSceneConsentIncludeHistorySubtitle => 'When off, starts a fresh context from this message';

  @override
  String get aiSceneConsentNoFallbackNote => 'Will not automatically fall back to another provider. Declining keeps your current setting.';

  @override
  String get aiSceneConsentAgreeUse => 'Agree & Use';

  @override
  String get aiSceneConsentAllowOnce => 'Allow Once';

  @override
  String get aiProviderManageIntro => 'Save multiple models under one provider and assign them by scenario.';

  @override
  String aiProviderConfiguredSection(int count) {
    return 'Configured · $count';
  }

  @override
  String get aiProviderBuiltInSection => 'Built-in';

  @override
  String aiProviderModelsCount(int count) {
    return '$count model(s)';
  }

  @override
  String get aiProviderUnassigned => 'Not assigned';

  @override
  String get aiProviderGoConfigure => 'Configure';

  @override
  String get aiProviderAddAction => 'Add Provider';

  @override
  String get aiProviderPostAddNote => 'After adding a provider, assign a scenario before it is used for chat or bookkeeping.';

  @override
  String get aiProviderHelpAction => 'How to configure a provider';

  @override
  String get aiProviderHelpTitle => 'How to Configure a Provider';

  @override
  String get aiProviderHelpStep1Title => 'Choose a Provider';

  @override
  String get aiProviderHelpStep1Body => 'Pick a built-in template or enter the endpoint URL of your self-hosted service.';

  @override
  String get aiProviderHelpStep2Title => 'Enter API Key';

  @override
  String get aiProviderHelpStep2Body => 'Get an API Key from your chosen platform, verify the URL, and test the connection.';

  @override
  String get aiProviderHelpStep3Title => 'Discover & Test Models';

  @override
  String get aiProviderHelpStep3Body => 'Filter by capability. For ledger queries, pick a model that supports tool calling.';

  @override
  String get aiProviderHelpStep4Title => 'Assign Scenarios';

  @override
  String get aiProviderHelpStep4Body => 'After saving, assign models separately for chat and the three bookkeeping scenarios.';

  @override
  String get aiProviderHelpPrivacyNote => 'Connection tests never send ledger data. Review what will be shared before using a cloud model.';

  @override
  String get aiProviderLegacyBannerTitle => 'A legacy configuration is unavailable';

  @override
  String get aiProviderLegacyBannerSubtitle => 'Original settings kept; no requests were sent';

  @override
  String get aiProviderLegacyDialogTitle => 'Legacy Configuration Unavailable';

  @override
  String get aiProviderLegacyDialogBody => 'This service is unavailable in the current version. Your original configuration and chat history are preserved, no requests were made, and no provider was switched automatically.';

  @override
  String get aiProviderLegacyChooseOther => 'Choose Another Model';

  @override
  String get aiProviderLibraryTitle => 'Add Provider';

  @override
  String get aiProviderLibrarySearchHint => 'Search by name, e.g. Qwen, Kimi';

  @override
  String get aiProviderCustomName => 'Custom Provider';

  @override
  String get aiProviderCustomSubtitle => 'Standard chat API or self-hosted service';

  @override
  String aiProviderPresetSection(int count) {
    return 'Built-in Templates · $count';
  }

  @override
  String get aiProviderSectionDomestic => 'Domestic Providers';

  @override
  String get aiProviderSectionInternational => 'International Providers';

  @override
  String get aiProviderAlreadyAdded => 'Added';

  @override
  String get aiProviderNoMatchTitle => 'No matching templates';

  @override
  String get aiProviderNoMatchSubtitle => 'Use Custom Provider below instead';

  @override
  String get aiProviderTemplateNote => 'Templates prefill endpoint URLs only and do not include API keys or free quotas.';

  @override
  String get aiProviderTextModelHint => 'Enter text model ID';

  @override
  String get aiProviderVisionModelHint => 'Enter image model ID';

  @override
  String get aiProviderSpeechModelHint => 'Enter speech model ID';

  @override
  String get aiProviderTestConnection => 'Test Connection';

  @override
  String get aiProviderTestingConnection => 'Testing…';

  @override
  String get aiProviderConnectSuccess => 'Connected. You can now discover and test models.';

  @override
  String get aiProviderConnectFailed => 'Connection failed. Check the endpoint URL, API key, or network.';

  @override
  String get aiProviderSyntheticTestNote => 'Connection tests send a synthetic request (small usage fee may apply) and never send ledger data.';

  @override
  String get aiProviderSavedTitle => 'Saved to Provider Management';

  @override
  String aiProviderSavedSummary(int count) {
    return 'Saved $count model(s). Scenario assignments are unchanged.';
  }

  @override
  String get aiProviderAssignLater => 'Assign Later';

  @override
  String get aiProviderChooseUsage => 'Choose Scenarios';

  @override
  String get aiProviderInUseTitle => 'Model In Use';

  @override
  String get aiProviderInUseBody => 'Reassign the scenario in AI Assistant first. Removing a model will never automatically redirect data to another provider.';

  @override
  String aiProviderDeleteConfirmTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get aiProviderDeleteConfirmBody => 'This provider and its saved models will be removed. Existing chat history will be kept.';

  @override
  String get aiModelDiscoveryTitle => 'Discover Models';

  @override
  String get aiModelDiscoveryEntrySubtitle => 'Fetch model list or enter an ID manually';

  @override
  String aiModelDiscoverySelectedCount(int count) {
    return '$count selected';
  }

  @override
  String get aiModelDiscoverySearchHint => 'Search by name or model ID';

  @override
  String get aiModelFilterAll => 'All';

  @override
  String get aiModelFilterTools => 'Ledger Tools';

  @override
  String get aiModelFilterThinking => 'Thinking';

  @override
  String get aiModelFilterVision => 'Image';

  @override
  String get aiModelFilterSpeech => 'Speech';

  @override
  String get aiModelDiscoveryFetching => 'Fetching models…';

  @override
  String get aiModelDiscoveryFresh => 'Updated just now';

  @override
  String aiModelDiscoveryLastUpdated(String time) {
    return 'Updated $time';
  }

  @override
  String get aiModelDiscoveryEndpointHint => 'You can enter an endpoint ID manually';

  @override
  String get aiModelDiscoveryCachedFallback => 'Using cached list';

  @override
  String get aiModelDiscoveryRefresh => 'Refresh';

  @override
  String get aiModelDiscoveryUnavailableNotice => 'Model list is temporarily unavailable. Retry or tap the top-right button to add a model manually.';

  @override
  String get aiModelDiscoveryEmptyTitle => 'No matching models';

  @override
  String get aiModelDiscoveryNote => 'Ledger queries require tool calling. A listed model may not be enabled for your key—test it before assigning.';

  @override
  String get aiModelDiscoveryDone => 'Done';

  @override
  String aiModelDiscoveryDoneCount(int count) {
    return 'Done · $count';
  }

  @override
  String get aiModelManualAddTitle => 'Add Model Manually';

  @override
  String get aiModelManualAddAction => 'Enter Model ID Manually';

  @override
  String get aiModelManualIdLabel => 'Model or Endpoint ID';

  @override
  String get aiModelManualIdHint => 'Enter full ID, e.g. ep-…';

  @override
  String get aiModelManualTypeLabel => 'Model Type';

  @override
  String get aiModelManualTypeText => 'Text Chat';

  @override
  String get aiModelManualTypeVision => 'Image Recognition';

  @override
  String get aiModelManualTypeSpeech => 'Speech Transcription';

  @override
  String get aiModelManualNote => 'For unlisted or private models. Test capabilities after adding—tests never access real ledger data.';

  @override
  String get aiModelManualSubmit => 'Add to Selected';

  @override
  String get aiModelManualInvalidId => 'Please enter a valid model ID';

  @override
  String get aiModelDiagTitle => 'Model Diagnostics';

  @override
  String get aiModelDiagRunning => 'Sending synthetic test request…';

  @override
  String get aiModelDiagText => 'Text Request';

  @override
  String get aiModelDiagStream => 'Streaming Reply';

  @override
  String get aiModelDiagTools => 'Ledger Tool Calling';

  @override
  String get aiModelDiagThinking => 'Model Thinking';

  @override
  String get aiModelDiagVision => 'Image Recognition';

  @override
  String get aiModelDiagSpeech => 'Speech Recognition';

  @override
  String get aiModelDiagPass => 'Passed';

  @override
  String get aiModelDiagUnverified => 'Unverified';

  @override
  String get aiModelDiagUnavailable => 'Unavailable';

  @override
  String aiModelDiagLatency(String seconds) {
    return 'First token received in $seconds s';
  }

  @override
  String get aiModelDiagNoToolsNotice => 'Tool calling unverified. Plain chat works; verify before running ledger queries.';

  @override
  String get aiModelDiagNote => 'Tests only use synthetic data. Actual response speed depends on your network and model.';

  @override
  String get aiModelDiagRetest => 'Test Again';

  @override
  String get aiModelTagChatOnly => 'Text Only';

  @override
  String get aiModelTagPending => 'Pending';

  @override
  String get aiModelTagInUseTest => 'In Use · Tap to test';

  @override
  String get aiModelTagClickTest => 'Tap to test capabilities';

  @override
  String get aiChatSettingsTitle => 'Chat Settings';

  @override
  String get aiChatDefaultModelSection => 'Default Chat Model';

  @override
  String get aiChatLocalSlowSubtitle => 'Runs on-device; responses may be slower';

  @override
  String get aiChatCanCallTools => 'Supports ledger tools';

  @override
  String get aiChatOnlyPlainChat => 'Plain chat only';

  @override
  String get aiThinkingTitle => 'Model Thinking';

  @override
  String get aiThinkingOff => 'Off';

  @override
  String get aiThinkingFollowModel => 'Follow Model';

  @override
  String get aiThinkingOn => 'On';

  @override
  String get aiThinkingFastLabel => 'Fast';

  @override
  String get aiThinkingModelDefaultLabel => 'Model Default';

  @override
  String get aiThinkingActiveLabel => 'Thinking';

  @override
  String get aiThinkingNotAdjustable => 'Not Adjustable';

  @override
  String get aiThinkingUnsupportedSubtitle => 'Not adjustable on this model';

  @override
  String get aiThinkingFixedOnSubtitle => 'Thinking is always enabled on this model';

  @override
  String get aiThinkingOffSubtitle => 'Prioritize speed for everyday queries';

  @override
  String get aiThinkingOnSubtitle => 'Complex questions may take longer';

  @override
  String get aiThinkingOffDesc => 'Disables extra reasoning. Best for everyday bookkeeping and quick lookups.';

  @override
  String get aiThinkingFollowDesc => 'Uses the provider\'s default behavior, which may enable thinking.';

  @override
  String get aiThinkingOnDesc => 'Better for complex financial reviews; may increase wait time and cost.';

  @override
  String get aiThinkingDepthNote => 'Only adjusts model reasoning. The number of ledger query rounds is controlled by Execution Depth.';

  @override
  String get aiThinkingEffortTitle => 'Thinking Effort';

  @override
  String get aiThinkingEffortSubtitle => 'Applies only when thinking is enabled';

  @override
  String get aiThinkingEffortLow => 'Low';

  @override
  String get aiThinkingEffortHigh => 'High';

  @override
  String get aiThinkingEffortMax => 'Max';

  @override
  String get aiThinkingBookkeepingTitle => 'Text Bookkeeping Thinking Mode';

  @override
  String get aiThinkingBookkeepingSubtitle => 'For quick text, notifications, and post-transcription extraction';

  @override
  String get aiChatOnceTip => 'Temporarily switch model or thinking mode above the input bar—affects only your next message.';

  @override
  String get aiChatOnceTitle => 'Next Message Only';

  @override
  String get aiChatOnceNote => 'Reverts to your defaults after sending. Bookkeeping models stay unchanged.';

  @override
  String get aiChatOncePrefix => 'Once · ';

  @override
  String get aiChatOnceApply => 'Use Once';

  @override
  String get aiChatOnceReset => 'Reset to Default';

  @override
  String get aiChatOnceSettingsLabel => 'This Message';

  @override
  String get aiChatSpeedBannerText => 'On-device replies may be slow. You can choose a separate chat model.';

  @override
  String get aiChatSpeedBannerAction => 'Settings';

  @override
  String get aiContextWindowTitle => 'Conversation History';

  @override
  String get aiContextWindowSubtitle => 'Controls how much past chat is sent with each question';

  @override
  String get aiContextWindowNote => 'Only controls sent context; local messages are never deleted. Auto mode compresses longer chats.';

  @override
  String get aiContextWindowOnlyCurrent => 'Current Only';

  @override
  String get aiContextWindowLast3 => 'Last 3 Turns';

  @override
  String get aiContextWindowLast6 => 'Last 6 Turns';

  @override
  String get aiContextWindowAuto => 'Auto';

  @override
  String get aiGenOptionsTitle => 'Generation Options';

  @override
  String get aiGenOptionsSubtitle => 'Streaming, reply length, and timeout';

  @override
  String get aiGenOptionsNote => 'Applies only to future chat replies. Unsupported options are hidden automatically.';

  @override
  String get aiGenStreamTitle => 'Streaming Output';

  @override
  String get aiGenStreamSubtitle => 'Display text incrementally as it generates when supported';

  @override
  String get aiGenMaxTokensTitle => 'Max Final Reply · Tokens';

  @override
  String get aiGenTimeoutTitle => 'Response Timeout';

  @override
  String aiGenTimeoutSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String get aiGenTimeoutNote => 'Auto timeout is recommended for extended thinking and on-device inference. Too short a limit may cut replies off.';

  @override
  String get aiChatBookkeepingScopeNote => 'Bookkeeping requests made in chat use the chat model. Quick bookkeeping is configured separately.';

  @override
  String get aiChatRunBackgroundHint => 'Continues if you leave this chat; come back anytime to view the result.';

  @override
  String get aiChatRunBackHome => 'Back to Home';

  @override
  String get aiChatRunViewTasks => 'View Tasks';

  @override
  String get aiChatRunReturnToChat => 'Return to Chat';

  @override
  String get aiChatRunGoConfirm => 'Review';

  @override
  String get aiChatRunViewAnswer => 'View Answer';

  @override
  String get aiChatRunStopAction => 'Stop';

  @override
  String get aiChatRunRetryAction => 'Regenerate';

  @override
  String get aiChatRunStatusRunning => 'Generating answer';

  @override
  String get aiChatRunStatusDone => 'Answer ready';

  @override
  String get aiChatRunStatusWait => '1 bookkeeping entry to confirm';

  @override
  String get aiChatRunStatusStopped => 'Answer stopped';

  @override
  String get aiChatRunStatusInterrupted => 'Interrupted · tap to regenerate';

  @override
  String get aiChatRunStatusFailed => 'Failed · tap to regenerate';

  @override
  String get aiChatRunStoppedNotice => 'Stopped. Content received so far has been kept.';

  @override
  String get aiChatRunInterruptedNotice => 'Task interrupted. Your question and partial answer were kept and will not be resent automatically.';

  @override
  String get aiChatRunWriteWaitNote => 'Stays pending if you leave and will never be saved automatically.';

  @override
  String get aiChatRunOsKillNote => 'If the system suspends or terminates the app, unfinished answers will be marked interrupted.';

  @override
  String get aiChatRunClearActiveConfirm => 'An answer is currently generating in this conversation. Clearing will stop the task. Continue?';

  @override
  String aiChatRunPrivacySummary(String ledger) {
    return 'AI Assistant · $ledger';
  }

  @override
  String get annualSpecialBadge => 'New Year Special';

  @override
  String get annualSpecialReplayBadge => '3D Replay';

  @override
  String annualSpecialHeadline(int year) {
    return 'Launch $year 3D orbit journey';
  }

  @override
  String get annualSpecialSubtitle => 'Revisit your year in 3D with music and a star map';

  @override
  String get annualSpecialAction => 'Explore';

  @override
  String get annualReportPreferences => 'Annual report preferences';

  @override
  String get categoryChildTitle => 'Add subcategory';

  @override
  String categoryAddUnder(String name) {
    return 'Add a subcategory to $name';
  }

  @override
  String categoryChildCount(int count) {
    return 'Subcategories · $count';
  }

  @override
  String categoryQuickExisting(String path) {
    return 'Already exists in $path';
  }

  @override
  String get categoryQuickChanged => 'Categories or usage changed. Check your selection again.';

  @override
  String get categoryMoveExisting => 'Move existing category here';

  @override
  String get categoryMoveOut => 'Make independent';

  @override
  String get categoryMoveTitle => 'Move category';

  @override
  String get categoryMoveHint => 'Entries stay linked. Past totals and budget usage may change.';

  @override
  String get categoryMoveBlocked => 'Check subcategories, budgets, recurring entries or pending drafts first.';

  @override
  String get categoryActionScope => 'All personal ledgers · direct entries only, excluding subcategories';

  @override
  String get categoryHistoryPick => 'Select entries in this ledger';

  @override
  String get categoryHistoryAll => 'Move all direct entries';

  @override
  String get categoryClearScope => 'This type only, across all personal ledgers. Selecting a parent also selects its children.';

  @override
  String get categoryProtected => 'Protected by budgets, recurring entries or pending drafts';

  @override
  String get categoryPendingDraft => 'Pending drafts';

  @override
  String get categoryImportPreview => 'Review category changes';

  @override
  String get categoryPreviewSkip => 'Keep existing';

  @override
  String get categoryPreviewAdd => 'Add';

  @override
  String categoryChildSortTitle(String name) {
    return '$name · Sort subcategories';
  }

  @override
  String categorySortHint(String mode) {
    return 'Recording uses “$mode”. Switch to “Custom” to use this order.';
  }

  @override
  String get categoryOrderSaveError => 'Couldn’t save. Your changes are still here. Please try again.';

  @override
  String get categoryOrderRetry => 'Retry save';

  @override
  String get categorySortUp => 'Move up';

  @override
  String get categorySortDown => 'Move down';

  @override
  String get tagSearchHint => 'Search tags';

  @override
  String tagRuleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rules',
      one: '1 rule',
    );
    return '$_temp0';
  }

  @override
  String get tagPinned => 'Pinned';

  @override
  String get tagPin => 'Pin tag';

  @override
  String get tagUnpin => 'Unpin';

  @override
  String get tagClearSearch => 'Clear search';

  @override
  String get tagMatchAny => 'Any';

  @override
  String get tagMatchAll => 'All';

  @override
  String get tagUntagged => 'Untagged';

  @override
  String get tagAppend => 'Append';

  @override
  String get tagRemove => 'Remove';

  @override
  String get tagReplace => 'Replace all';

  @override
  String get tagClearAll => 'Clear tags';

  @override
  String get tagChanged => 'Tags or links changed. Review again.';

  @override
  String get tagUpgrade => 'Update BeeCount Cloud and sync first.';

  @override
  String get tagMerge => 'Merge tags';

  @override
  String get tagRules => 'Recurring';

  @override
  String get tagUnused => 'Unused locally';

  @override
  String get tagSortTitle => 'Sort tags';

  @override
  String get tagSortAndPin => 'Sort and pin';

  @override
  String get tagSortCustom => 'Custom';

  @override
  String get tagSortName => 'Name';

  @override
  String get tagSortCustomHint => 'Pinned tags first, then your custom order';

  @override
  String get tagSortFrequentHint => 'Most used tags first';

  @override
  String get tagSortRecentHint => 'Recent tags from this ledger first';

  @override
  String get tagSortNameHint => 'Sort alphabetically';

  @override
  String get tagAdjustOrder => 'Reorder tags';

  @override
  String get tagManagePins => 'Manage pinned tags';

  @override
  String get tagMergeInto => 'Merge into another tag';

  @override
  String get tagCustom => 'Custom order';

  @override
  String get tagFrequent => 'Usage count';

  @override
  String get tagRecent => 'Recent';

  @override
  String get tagImpact => 'Affected ledgers and rules';

  @override
  String get tagDuplicates => 'Duplicate links';

  @override
  String get tagPending => 'Review pending';

  @override
  String get tagRetryOnline => 'Could not verify all links. Review the saved request when online.';

  @override
  String get tagKeep => 'Keep existing';

  @override
  String get tagPreview => 'Review changes';

  @override
  String get tagPaused => 'Paused';

  @override
  String get tagActive => 'Active';

  @override
  String get tagLocalData => 'On device';

  @override
  String get tagRemoveLinks => 'This removes tag links from transactions and rules. The transactions and rules remain.';

  @override
  String get tagSwitch => 'Switching ledgers removes these tags';

  @override
  String get tagPickLedger => 'Switch to a ledger you own';

  @override
  String get tagNoMatch => 'No matching tags';

  @override
  String get tagServerData => 'Cloud';

  @override
  String get tagKeepCloud => 'Use cloud version';

  @override
  String get tagPendingOrder => 'Order saved locally. Sync pending.';
}
