import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('it'),
    Locale('ko'),
    Locale('ru'),
    Locale('zh'),
    Locale('zh', 'TW')
  ];

  /// No description provided for @galleryBatchTitle.
  ///
  /// In en, this message translates to:
  /// **'Multi-image billing'**
  String get galleryBatchTitle;

  /// No description provided for @gallerySelected.
  ///
  /// In en, this message translates to:
  /// **'Selected {total} images'**
  String gallerySelected(int total);

  /// No description provided for @galleryComplete.
  ///
  /// In en, this message translates to:
  /// **'Bills saved'**
  String get galleryComplete;

  /// No description provided for @galleryResult.
  ///
  /// In en, this message translates to:
  /// **'Batch results'**
  String get galleryResult;

  /// No description provided for @galleryRetryOne.
  ///
  /// In en, this message translates to:
  /// **'Retry image {index}'**
  String galleryRetryOne(int index);

  /// No description provided for @galleryRetrying.
  ///
  /// In en, this message translates to:
  /// **'Retrying recognition'**
  String get galleryRetrying;

  /// No description provided for @galleryRetryDetail.
  ///
  /// In en, this message translates to:
  /// **'Image {index} · Saved bills will not be duplicated'**
  String galleryRetryDetail(int index);

  /// No description provided for @galleryProgress.
  ///
  /// In en, this message translates to:
  /// **'Processed {done} of {total} images'**
  String galleryProgress(int done, int total);

  /// No description provided for @gallerySummary.
  ///
  /// In en, this message translates to:
  /// **'Recorded bills from {success} of {total} images. Saved {bills} bills.'**
  String gallerySummary(int success, int total, int bills);

  /// No description provided for @galleryImageIssue.
  ///
  /// In en, this message translates to:
  /// **'Image {index}: {issue}'**
  String galleryImageIssue(int index, String issue);

  /// No description provided for @galleryRecognitionFailed.
  ///
  /// In en, this message translates to:
  /// **'Recognition failed.'**
  String get galleryRecognitionFailed;

  /// No description provided for @galleryAttachmentFailed.
  ///
  /// In en, this message translates to:
  /// **'Bill saved, but the attachment could not be saved.'**
  String get galleryAttachmentFailed;

  /// No description provided for @galleryRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry failed recognition'**
  String get galleryRetry;

  /// No description provided for @agentQueryFlowCount.
  ///
  /// In en, this message translates to:
  /// **'{flow} · {count} transactions'**
  String agentQueryFlowCount(int count, String flow);

  /// No description provided for @agentQueryOpenBills.
  ///
  /// In en, this message translates to:
  /// **'View {countLabel}'**
  String agentQueryOpenBills(String countLabel);

  /// No description provided for @agentQueryIncomeAndExpense.
  ///
  /// In en, this message translates to:
  /// **'Income and expenses'**
  String get agentQueryIncomeAndExpense;

  /// No description provided for @agentQueryTotalByDate.
  ///
  /// In en, this message translates to:
  /// **'{flow} this month through {date}'**
  String agentQueryTotalByDate(String date, String flow);

  /// No description provided for @agentQueryBasis.
  ///
  /// In en, this message translates to:
  /// **'Query details'**
  String get agentQueryBasis;

  /// No description provided for @agentQueryReading.
  ///
  /// In en, this message translates to:
  /// **'Checking {scope}…'**
  String agentQueryReading(String scope);

  /// No description provided for @agentQueryThisMonthFlow.
  ///
  /// In en, this message translates to:
  /// **'this month’s {flow}'**
  String agentQueryThisMonthFlow(String flow);

  /// No description provided for @agentQueryReady.
  ///
  /// In en, this message translates to:
  /// **'Checked {countLabel}. Preparing your answer…'**
  String agentQueryReady(String countLabel);

  /// No description provided for @agentQueryReadyPrivate.
  ///
  /// In en, this message translates to:
  /// **'Results ready. Preparing your answer…'**
  String get agentQueryReadyPrivate;

  /// No description provided for @agentQueryBasisRange.
  ///
  /// In en, this message translates to:
  /// **'{start} – {end}'**
  String agentQueryBasisRange(String start, String end);

  /// No description provided for @agentQueryStatsExcluded.
  ///
  /// In en, this message translates to:
  /// **'Excludes internal transfers and bills excluded from statistics'**
  String get agentQueryStatsExcluded;

  /// No description provided for @agentQueryStatsIncluded.
  ///
  /// In en, this message translates to:
  /// **'Includes bills marked as excluded from statistics. Internal transfers are excluded.'**
  String get agentQueryStatsIncluded;

  /// No description provided for @agentQueryRetained.
  ///
  /// In en, this message translates to:
  /// **'The explanation was interrupted. Your checked results are available.'**
  String get agentQueryRetained;

  /// No description provided for @agentQueryResume.
  ///
  /// In en, this message translates to:
  /// **'Continue explanation'**
  String get agentQueryResume;

  /// No description provided for @agentQueryRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry query'**
  String get agentQueryRetry;

  /// No description provided for @agentQueryReadFailed.
  ///
  /// In en, this message translates to:
  /// **'The ledger query did not finish'**
  String get agentQueryReadFailed;

  /// No description provided for @agentEvidenceScope.
  ///
  /// In en, this message translates to:
  /// **'Query scope'**
  String get agentEvidenceScope;

  /// No description provided for @agentEvidenceNextPage.
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get agentEvidenceNextPage;

  /// No description provided for @agentEvidenceLedgerChanged.
  ///
  /// In en, this message translates to:
  /// **'The active ledger has changed'**
  String get agentEvidenceLedgerChanged;

  /// No description provided for @agentEvidenceBills.
  ///
  /// In en, this message translates to:
  /// **'View related bills'**
  String get agentEvidenceBills;

  /// No description provided for @agentEvidenceCount.
  ///
  /// In en, this message translates to:
  /// **'{count} matching transactions'**
  String agentEvidenceCount(int count);

  /// No description provided for @agentEvidenceFirstPage.
  ///
  /// In en, this message translates to:
  /// **'Back to first page'**
  String get agentEvidenceFirstPage;

  /// No description provided for @agentEvidenceExcluded.
  ///
  /// In en, this message translates to:
  /// **'What-if exclusions applied'**
  String get agentEvidenceExcluded;

  /// No description provided for @agentDepthAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get agentDepthAuto;

  /// No description provided for @agentDepthAutoDescription.
  ///
  /// In en, this message translates to:
  /// **'Adjusts to your question. Multi-step reviews can use up to 8 rounds.'**
  String get agentDepthAutoDescription;

  /// No description provided for @agentReceiptUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Some bills on this receipt have been removed from this ledger.'**
  String get agentReceiptUnavailable;

  /// No description provided for @agentReceiptInterrupted.
  ///
  /// In en, this message translates to:
  /// **'Your bills were saved. The rest of the reply was interrupted.'**
  String get agentReceiptInterrupted;

  /// No description provided for @agentReceiptPartlySaved.
  ///
  /// In en, this message translates to:
  /// **'Some entries could not be saved. Only the saved entries are shown.'**
  String get agentReceiptPartlySaved;

  /// No description provided for @agentQueryPartial.
  ///
  /// In en, this message translates to:
  /// **'Some requested checks are still pending. You can continue from here.'**
  String get agentQueryPartial;

  /// No description provided for @agentMonthlyReview.
  ///
  /// In en, this message translates to:
  /// **'Review this period'**
  String get agentMonthlyReview;

  /// No description provided for @agentMonthlyReviewPrompt.
  ///
  /// In en, this message translates to:
  /// **'Review the period shown in Insights. Compare income, expenses and categories with the previous comparable period, and explain the largest changes.'**
  String get agentMonthlyReviewPrompt;

  /// No description provided for @agentActivityPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing your answer…'**
  String get agentActivityPreparing;

  /// No description provided for @agentActivityAwaitingModel.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the model…'**
  String get agentActivityAwaitingModel;

  /// No description provided for @agentActivityThinking.
  ///
  /// In en, this message translates to:
  /// **'Model is thinking…'**
  String get agentActivityThinking;

  /// No description provided for @agentActivityGenerating.
  ///
  /// In en, this message translates to:
  /// **'Composing the answer…'**
  String get agentActivityGenerating;

  /// No description provided for @agentExecutionCompletedSummary.
  ///
  /// In en, this message translates to:
  /// **'Completed {count} operations'**
  String agentExecutionCompletedSummary(int count);

  /// No description provided for @agentExecutionFailedSummary.
  ///
  /// In en, this message translates to:
  /// **'Some operations did not complete'**
  String get agentExecutionFailedSummary;

  /// No description provided for @agentActivityUnknownTool.
  ///
  /// In en, this message translates to:
  /// **'Local operation'**
  String get agentActivityUnknownTool;

  /// No description provided for @agentActivityOverview.
  ///
  /// In en, this message translates to:
  /// **'Income and expense overview'**
  String get agentActivityOverview;

  /// No description provided for @agentActivityTrend.
  ///
  /// In en, this message translates to:
  /// **'Spending trend'**
  String get agentActivityTrend;

  /// No description provided for @agentActivityCategories.
  ///
  /// In en, this message translates to:
  /// **'Spending categories'**
  String get agentActivityCategories;

  /// No description provided for @agentActivityLeafCategories.
  ///
  /// In en, this message translates to:
  /// **'Detailed categories'**
  String get agentActivityLeafCategories;

  /// No description provided for @agentActivityCategoryScope.
  ///
  /// In en, this message translates to:
  /// **'Categories: {categories}'**
  String agentActivityCategoryScope(String categories);

  /// No description provided for @agentActivityReturnedRows.
  ///
  /// In en, this message translates to:
  /// **'Returned {count} transactions'**
  String agentActivityReturnedRows(int count);

  /// No description provided for @agentActivityReturnedGroups.
  ///
  /// In en, this message translates to:
  /// **'Returned {count} groups'**
  String agentActivityReturnedGroups(int count);

  /// No description provided for @agentActivityTruncated.
  ///
  /// In en, this message translates to:
  /// **'Only part of the results was returned'**
  String get agentActivityTruncated;

  /// No description provided for @agentFollowUpRotate.
  ///
  /// In en, this message translates to:
  /// **'Another set'**
  String get agentFollowUpRotate;

  /// No description provided for @agentScrollToLatest.
  ///
  /// In en, this message translates to:
  /// **'Back to the latest message'**
  String get agentScrollToLatest;

  /// No description provided for @agentSuggestionHealthTitle.
  ///
  /// In en, this message translates to:
  /// **'Financial health'**
  String get agentSuggestionHealthTitle;

  /// No description provided for @agentSuggestionHealthPrompt.
  ///
  /// In en, this message translates to:
  /// **'Analyze this month\'s income, expenses, balance and savings rate, and list monthly spending for the last six months. Give financial health observations and suggestions based on tool results; explain any data limitations.'**
  String get agentSuggestionHealthPrompt;

  /// No description provided for @agentSuggestionSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly spending summary'**
  String get agentSuggestionSummaryTitle;

  /// No description provided for @agentSuggestionSummaryPrompt.
  ///
  /// In en, this message translates to:
  /// **'Summarize this month\'s spending, analyze the main top-level categories and their shares, and suggest ways to save. Use actual tool results and explain any data limitations.'**
  String get agentSuggestionSummaryPrompt;

  /// No description provided for @agentSuggestionAnalysisTitle.
  ///
  /// In en, this message translates to:
  /// **'Category analysis'**
  String get agentSuggestionAnalysisTitle;

  /// No description provided for @agentSuggestionAnalysisPrompt.
  ///
  /// In en, this message translates to:
  /// **'Analyze this month\'s top-level spending categories and shares, and suggest improvements. Do not judge spending as unreasonable from its share alone; explain any data limitations.'**
  String get agentSuggestionAnalysisPrompt;

  /// No description provided for @agentSuggestionBudgetTitle.
  ///
  /// In en, this message translates to:
  /// **'Budget planning'**
  String get agentSuggestionBudgetTitle;

  /// No description provided for @agentSuggestionBudgetPrompt.
  ///
  /// In en, this message translates to:
  /// **'Use this month\'s income, expenses and balance, top-level category spending shares, and monthly spending trend for the last six months to suggest next month\'s category budgets. Give advice only; do not create or modify budgets. Explain any data limitations.'**
  String get agentSuggestionBudgetPrompt;

  /// No description provided for @agentSuggestionAnomalyTitle.
  ///
  /// In en, this message translates to:
  /// **'Spending check'**
  String get agentSuggestionAnomalyTitle;

  /// No description provided for @agentSuggestionAnomalyPrompt.
  ///
  /// In en, this message translates to:
  /// **'Review transaction details and the income and expense overview for the last thirty days. Flag large or repeated transactions worth reviewing and explain the evidence. This is only a preliminary check of returned details, not a scan of all transactions; do not label normal purchases as abnormal.'**
  String get agentSuggestionAnomalyPrompt;

  /// No description provided for @agentSuggestionSavingTitle.
  ///
  /// In en, this message translates to:
  /// **'Saving tips'**
  String get agentSuggestionSavingTitle;

  /// No description provided for @agentSuggestionSavingPrompt.
  ///
  /// In en, this message translates to:
  /// **'Analyze this month\'s top-level spending categories and shares and the monthly spending trend for the last six months. Offer three to five practical saving tips based on tool results, without inferring personal circumstances. Explain any data limitations.'**
  String get agentSuggestionSavingPrompt;

  /// No description provided for @agentFollowUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore further'**
  String get agentFollowUpTitle;

  /// No description provided for @agentFollowUpRange.
  ///
  /// In en, this message translates to:
  /// **'{start} to {end} (end exclusive)'**
  String agentFollowUpRange(String start, String end);

  /// No description provided for @agentFollowUpAllCategories.
  ///
  /// In en, this message translates to:
  /// **'all spending categories'**
  String get agentFollowUpAllCategories;

  /// No description provided for @agentFollowUpCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'View category shares'**
  String get agentFollowUpCategoryTitle;

  /// No description provided for @agentFollowUpCategoryPrompt.
  ///
  /// In en, this message translates to:
  /// **'Show top-level spending category shares for {range}.'**
  String agentFollowUpCategoryPrompt(String range);

  /// No description provided for @agentFollowUpTrendTitle.
  ///
  /// In en, this message translates to:
  /// **'View spending trend'**
  String get agentFollowUpTrendTitle;

  /// No description provided for @agentFollowUpTrendPrompt.
  ///
  /// In en, this message translates to:
  /// **'List monthly spending for {category} during {range}, without month-over-month or year-over-year comparison.'**
  String agentFollowUpTrendPrompt(String category, String range);

  /// No description provided for @agentFollowUpCompareTitle.
  ///
  /// In en, this message translates to:
  /// **'Compare adjacent months'**
  String get agentFollowUpCompareTitle;

  /// No description provided for @agentFollowUpComparePrompt.
  ///
  /// In en, this message translates to:
  /// **'List monthly spending for {category} during {range}, with month-over-month changes between adjacent months.'**
  String agentFollowUpComparePrompt(String category, String range);

  /// No description provided for @agentFollowUpLeafTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore {category}'**
  String agentFollowUpLeafTitle(String category);

  /// No description provided for @agentFollowUpLeafPrompt.
  ///
  /// In en, this message translates to:
  /// **'Show subcategory spending shares within the category “{category}” for {range}.'**
  String agentFollowUpLeafPrompt(String category, String range);

  /// No description provided for @agentFollowUpOverviewTitle.
  ///
  /// In en, this message translates to:
  /// **'View income and expenses'**
  String get agentFollowUpOverviewTitle;

  /// No description provided for @agentFollowUpOverviewPrompt.
  ///
  /// In en, this message translates to:
  /// **'Show total income, expenses and balance for {range}.'**
  String agentFollowUpOverviewPrompt(String range);

  /// No description provided for @aiConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Before using cloud AI'**
  String get aiConsentTitle;

  /// No description provided for @aiConsentBody.
  ///
  /// In en, this message translates to:
  /// **'Cloud AI features need to send related data to the third-party AI provider you configure:\n\n• Who it goes to: by default Zhipu GLM (open.bigmodel.cn, operated by Zhipu); if you configure another third-party AI service, it goes to the provider you entered.\n• What is sent: the content you actively use for recognition/chat — receipt images, voice recordings, text you type, plus the category names, account names and relevant transaction records needed to complete recognition/analysis.\n• Purpose: only for bill recognition, bookkeeping and chats you initiate; BeeCount itself does not collect or store this data.\n\nThe data is processed by that third-party provider under its own privacy policy. By agreeing, you consent to the data sharing above.'**
  String get aiConsentBody;

  /// No description provided for @aiConsentAgree.
  ///
  /// In en, this message translates to:
  /// **'Agree'**
  String get aiConsentAgree;

  /// No description provided for @aboutPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get aboutPrivacyPolicy;

  /// No description provided for @aboutChangelog.
  ///
  /// In en, this message translates to:
  /// **'Changelog'**
  String get aboutChangelog;

  /// The application title
  ///
  /// In en, this message translates to:
  /// **'Bee Accounting'**
  String get appTitle;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabInsights.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get tabInsights;

  /// No description provided for @tabAssets.
  ///
  /// In en, this message translates to:
  /// **'Assets'**
  String get tabAssets;

  /// No description provided for @tabRecord.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get tabRecord;

  /// No description provided for @tabMine.
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get tabMine;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get commonMore;

  /// No description provided for @commonOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// No description provided for @commonKnow.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get commonKnow;

  /// No description provided for @commonNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get commonNo;

  /// No description provided for @commonEmpty.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get commonEmpty;

  /// No description provided for @commonError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get commonError;

  /// No description provided for @commonSuccess.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get commonSuccess;

  /// No description provided for @commonFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get commonFailed;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get commonNext;

  /// No description provided for @fabActionCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get fabActionCamera;

  /// No description provided for @fabActionGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get fabActionGallery;

  /// No description provided for @fabActionVoice.
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get fabActionVoice;

  /// No description provided for @fabActionVoiceDisabled.
  ///
  /// In en, this message translates to:
  /// **'AI enabled & API Key required'**
  String get fabActionVoiceDisabled;

  /// No description provided for @voiceRecordingTitle.
  ///
  /// In en, this message translates to:
  /// **'Voice Billing'**
  String get voiceRecordingTitle;

  /// No description provided for @voiceRecordingPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing...'**
  String get voiceRecordingPreparing;

  /// No description provided for @voiceRecordingInProgress.
  ///
  /// In en, this message translates to:
  /// **'Recording...'**
  String get voiceRecordingInProgress;

  /// No description provided for @voiceRecordingPreview.
  ///
  /// In en, this message translates to:
  /// **'Cloud transcription preview'**
  String get voiceRecordingPreview;

  /// No description provided for @voiceRecordingReleaseButton.
  ///
  /// In en, this message translates to:
  /// **'Release'**
  String get voiceRecordingReleaseButton;

  /// No description provided for @voiceRecordingHoldWaiting.
  ///
  /// In en, this message translates to:
  /// **'Hold the button below to start recording'**
  String get voiceRecordingHoldWaiting;

  /// No description provided for @voiceRecordingHoldHint.
  ///
  /// In en, this message translates to:
  /// **'Release to recognize speech'**
  String get voiceRecordingHoldHint;

  /// No description provided for @voiceRecordingProcessing.
  ///
  /// In en, this message translates to:
  /// **'Recognizing...'**
  String get voiceRecordingProcessing;

  /// No description provided for @voiceRecordingDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration: {duration}s'**
  String voiceRecordingDuration(int duration);

  /// No description provided for @voiceRecordingSuccess.
  ///
  /// In en, this message translates to:
  /// **'Voice billing successful'**
  String get voiceRecordingSuccess;

  /// No description provided for @voiceMicPermissionRestricted.
  ///
  /// In en, this message translates to:
  /// **'Microphone access is restricted by device management policy'**
  String get voiceMicPermissionRestricted;

  /// No description provided for @voiceRecordingNoLedger.
  ///
  /// In en, this message translates to:
  /// **'No ledger found'**
  String get voiceRecordingNoLedger;

  /// No description provided for @voiceRecordingNoInfo.
  ///
  /// In en, this message translates to:
  /// **'No billing information recognized'**
  String get voiceRecordingNoInfo;

  /// No description provided for @voiceRecordingPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Microphone permission required'**
  String get voiceRecordingPermissionDenied;

  /// No description provided for @voiceRecordingPermissionDeniedTitle.
  ///
  /// In en, this message translates to:
  /// **'Microphone Permission Required'**
  String get voiceRecordingPermissionDeniedTitle;

  /// No description provided for @voiceRecordingPermissionDeniedMessage.
  ///
  /// In en, this message translates to:
  /// **'Voice billing requires microphone permission. Please allow BeeCount to access the microphone in System Settings.'**
  String get voiceRecordingPermissionDeniedMessage;

  /// No description provided for @voiceRecordingStartFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to start recording: {error}'**
  String voiceRecordingStartFailed(String error);

  /// No description provided for @voiceRecordingFailed.
  ///
  /// In en, this message translates to:
  /// **'Recording failed: {error}'**
  String voiceRecordingFailed(String error);

  /// No description provided for @voiceRecordingRecognizeFailed.
  ///
  /// In en, this message translates to:
  /// **'Recognition failed: {error}'**
  String voiceRecordingRecognizeFailed(String error);

  /// No description provided for @voiceRecordingNoInfoDetected.
  ///
  /// In en, this message translates to:
  /// **'Unable to extract bill info: {text}'**
  String voiceRecordingNoInfoDetected(String text);

  /// No description provided for @voiceRecordingNoSpeech.
  ///
  /// In en, this message translates to:
  /// **'No speech detected'**
  String get voiceRecordingNoSpeech;

  /// No description provided for @voiceRecordingHoldToTalk.
  ///
  /// In en, this message translates to:
  /// **'Hold to talk'**
  String get voiceRecordingHoldToTalk;

  /// No description provided for @voiceRecordingReleaseToFinish.
  ///
  /// In en, this message translates to:
  /// **'Release to finish'**
  String get voiceRecordingReleaseToFinish;

  /// No description provided for @voiceRecordingTooShort.
  ///
  /// In en, this message translates to:
  /// **'Recording too short'**
  String get voiceRecordingTooShort;

  /// No description provided for @voiceRecordingResultLabel.
  ///
  /// In en, this message translates to:
  /// **'Recognition result:'**
  String get voiceRecordingResultLabel;

  /// No description provided for @voiceRecordingAutoHintSpoken.
  ///
  /// In en, this message translates to:
  /// **'Pause when done to auto-recognize'**
  String get voiceRecordingAutoHintSpoken;

  /// No description provided for @voiceRecordingAutoHintWaiting.
  ///
  /// In en, this message translates to:
  /// **'Please start speaking...'**
  String get voiceRecordingAutoHintWaiting;

  /// No description provided for @smartBillingVoiceTrigger.
  ///
  /// In en, this message translates to:
  /// **'Voice trigger mode'**
  String get smartBillingVoiceTrigger;

  /// No description provided for @voiceTriggerModeAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto-detect pause'**
  String get voiceTriggerModeAuto;

  /// No description provided for @voiceTriggerModeAutoDesc.
  ///
  /// In en, this message translates to:
  /// **'Stops automatically after a pause; best for short entries'**
  String get voiceTriggerModeAutoDesc;

  /// No description provided for @voiceTriggerModeHold.
  ///
  /// In en, this message translates to:
  /// **'Hold to talk'**
  String get voiceTriggerModeHold;

  /// No description provided for @voiceTriggerModeHoldDesc.
  ///
  /// In en, this message translates to:
  /// **'Hold to record, release to stop; best for longer input'**
  String get voiceTriggerModeHoldDesc;

  /// No description provided for @smartBillingVoiceSilenceTimeout.
  ///
  /// In en, this message translates to:
  /// **'Pause to finish'**
  String get smartBillingVoiceSilenceTimeout;

  /// No description provided for @smartBillingVoiceSilenceTimeoutValue.
  ///
  /// In en, this message translates to:
  /// **'Auto-finish after a {seconds}s pause'**
  String smartBillingVoiceSilenceTimeoutValue(String seconds);

  /// No description provided for @commonPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get commonPrevious;

  /// No description provided for @commonFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get commonFinish;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get commonOther;

  /// No description provided for @commonYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get commonYesterday;

  /// No description provided for @commonSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get commonSearch;

  /// No description provided for @commonNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Note...'**
  String get commonNoteHint;

  /// No description provided for @commonSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get commonSettings;

  /// No description provided for @commonGoSettings.
  ///
  /// In en, this message translates to:
  /// **'Go to Settings'**
  String get commonGoSettings;

  /// No description provided for @commonLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get commonLanguage;

  /// No description provided for @commonCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get commonCurrent;

  /// No description provided for @commonTutorial.
  ///
  /// In en, this message translates to:
  /// **'Tutorial'**
  String get commonTutorial;

  /// No description provided for @commonConfigure.
  ///
  /// In en, this message translates to:
  /// **'Configure'**
  String get commonConfigure;

  /// No description provided for @commonPressAgainToExit.
  ///
  /// In en, this message translates to:
  /// **'Press again to exit'**
  String get commonPressAgainToExit;

  /// No description provided for @commonWeekdayMonday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get commonWeekdayMonday;

  /// No description provided for @commonWeekdayTuesday.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get commonWeekdayTuesday;

  /// No description provided for @commonWeekdayWednesday.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get commonWeekdayWednesday;

  /// No description provided for @commonWeekdayThursday.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get commonWeekdayThursday;

  /// No description provided for @commonWeekdayFriday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get commonWeekdayFriday;

  /// No description provided for @commonWeekdaySaturday.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get commonWeekdaySaturday;

  /// No description provided for @commonWeekdaySunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get commonWeekdaySunday;

  /// No description provided for @homeIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get homeIncome;

  /// No description provided for @homeExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get homeExpense;

  /// No description provided for @homeBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get homeBalance;

  /// No description provided for @homeNoRecords.
  ///
  /// In en, this message translates to:
  /// **'No records yet'**
  String get homeNoRecords;

  /// No description provided for @homeSelectDate.
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get homeSelectDate;

  /// No description provided for @homeAppTitle.
  ///
  /// In en, this message translates to:
  /// **'Bee Accounting'**
  String get homeAppTitle;

  /// No description provided for @homeSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get homeSearch;

  /// No description provided for @homeYear.
  ///
  /// In en, this message translates to:
  /// **'{year}'**
  String homeYear(int year);

  /// No description provided for @homeMonth.
  ///
  /// In en, this message translates to:
  /// **'{month}M'**
  String homeMonth(String month);

  /// No description provided for @homeNoRecordsSubtext.
  ///
  /// In en, this message translates to:
  /// **'Tap the plus button at the bottom to add a record'**
  String get homeNoRecordsSubtext;

  /// No description provided for @homeLastMonthReportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View and share last month\'s report'**
  String get homeLastMonthReportSubtitle;

  /// No description provided for @homeLastMonthReportView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get homeLastMonthReportView;

  /// No description provided for @homeAnnualReportReminder.
  ///
  /// In en, this message translates to:
  /// **'Your {year} Annual Report is ready'**
  String homeAnnualReportReminder(int year);

  /// No description provided for @homeAnnualReportView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get homeAnnualReportView;

  /// No description provided for @widgetTodayExpense.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Expense'**
  String get widgetTodayExpense;

  /// No description provided for @widgetConsumptionRhythmTitle.
  ///
  /// In en, this message translates to:
  /// **'Spending Rhythm'**
  String get widgetConsumptionRhythmTitle;

  /// No description provided for @widgetConsumptionRhythmRange.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get widgetConsumptionRhythmRange;

  /// No description provided for @widgetConsumptionRhythmStable.
  ///
  /// In en, this message translates to:
  /// **'Spending is steady'**
  String get widgetConsumptionRhythmStable;

  /// No description provided for @widgetConsumptionRhythmIncrease.
  ///
  /// In en, this message translates to:
  /// **'Faster than last week'**
  String get widgetConsumptionRhythmIncrease;

  /// No description provided for @widgetConsumptionRhythmDecrease.
  ///
  /// In en, this message translates to:
  /// **'Steadier than last week'**
  String get widgetConsumptionRhythmDecrease;

  /// No description provided for @widgetConsumptionRhythmEmpty.
  ///
  /// In en, this message translates to:
  /// **'No spending in the last 30 days'**
  String get widgetConsumptionRhythmEmpty;

  /// No description provided for @widgetBeeTrailTitle.
  ///
  /// In en, this message translates to:
  /// **'Record Bee Trail'**
  String get widgetBeeTrailTitle;

  /// No description provided for @widgetBeeTrailStreakSuffix.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get widgetBeeTrailStreakSuffix;

  /// No description provided for @widgetBeeTrailCompletion.
  ///
  /// In en, this message translates to:
  /// **'28-day completion'**
  String get widgetBeeTrailCompletion;

  /// No description provided for @widgetBeeTrailEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add a record to light the first cell'**
  String get widgetBeeTrailEmpty;

  /// No description provided for @widgetTodayIncome.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Income'**
  String get widgetTodayIncome;

  /// No description provided for @widgetMonthExpense.
  ///
  /// In en, this message translates to:
  /// **'Month\'s Expense'**
  String get widgetMonthExpense;

  /// No description provided for @widgetMonthIncome.
  ///
  /// In en, this message translates to:
  /// **'Month\'s Income'**
  String get widgetMonthIncome;

  /// No description provided for @widgetMonthSuffix.
  ///
  /// In en, this message translates to:
  /// **''**
  String get widgetMonthSuffix;

  /// No description provided for @widgetToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get widgetToday;

  /// No description provided for @widgetFrequentCategories.
  ///
  /// In en, this message translates to:
  /// **'Frequent categories'**
  String get widgetFrequentCategories;

  /// No description provided for @widgetNoFrequentCategories.
  ///
  /// In en, this message translates to:
  /// **'No frequent categories'**
  String get widgetNoFrequentCategories;

  /// No description provided for @widgetAccountBalances.
  ///
  /// In en, this message translates to:
  /// **'Account balances'**
  String get widgetAccountBalances;

  /// No description provided for @widgetSpendingShare.
  ///
  /// In en, this message translates to:
  /// **'Share of spending'**
  String get widgetSpendingShare;

  /// No description provided for @widgetAddExpense.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get widgetAddExpense;

  /// No description provided for @widgetQuickAddLabel.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get widgetQuickAddLabel;

  /// No description provided for @widgetBudgetTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get widgetBudgetTotal;

  /// No description provided for @widgetBudgetRemaining.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get widgetBudgetRemaining;

  /// No description provided for @widgetNoBudget.
  ///
  /// In en, this message translates to:
  /// **'No Budget'**
  String get widgetNoBudget;

  /// No description provided for @widgetNoTransactions.
  ///
  /// In en, this message translates to:
  /// **'No Transactions'**
  String get widgetNoTransactions;

  /// No description provided for @widgetRecentTransactions.
  ///
  /// In en, this message translates to:
  /// **'Recent Transactions'**
  String get widgetRecentTransactions;

  /// No description provided for @widgetNoAccounts.
  ///
  /// In en, this message translates to:
  /// **'No Accounts'**
  String get widgetNoAccounts;

  /// No description provided for @searchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchTitle;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search notes, categories or amounts...'**
  String get searchHint;

  /// No description provided for @searchCategoryHint.
  ///
  /// In en, this message translates to:
  /// **'Search category name...'**
  String get searchCategoryHint;

  /// No description provided for @searchCategoryFilter.
  ///
  /// In en, this message translates to:
  /// **'Category Filter'**
  String get searchCategoryFilter;

  /// No description provided for @searchMinAmount.
  ///
  /// In en, this message translates to:
  /// **'Min amount'**
  String get searchMinAmount;

  /// No description provided for @searchMaxAmount.
  ///
  /// In en, this message translates to:
  /// **'Max amount'**
  String get searchMaxAmount;

  /// No description provided for @searchNoInput.
  ///
  /// In en, this message translates to:
  /// **'Enter keywords to start searching'**
  String get searchNoInput;

  /// No description provided for @searchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No matching results found'**
  String get searchNoResults;

  /// No description provided for @searchBatchMode.
  ///
  /// In en, this message translates to:
  /// **'Batch Operations'**
  String get searchBatchMode;

  /// No description provided for @searchBatchModeWithCount.
  ///
  /// In en, this message translates to:
  /// **'Batch Operations ({selected}/{total})'**
  String searchBatchModeWithCount(Object selected, Object total);

  /// No description provided for @searchExitBatchMode.
  ///
  /// In en, this message translates to:
  /// **'Exit Batch Mode'**
  String get searchExitBatchMode;

  /// No description provided for @searchSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select All'**
  String get searchSelectAll;

  /// No description provided for @searchDeselectAll.
  ///
  /// In en, this message translates to:
  /// **'Deselect All'**
  String get searchDeselectAll;

  /// No description provided for @searchSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String searchSelectedCount(Object count);

  /// No description provided for @searchBatchSetNote.
  ///
  /// In en, this message translates to:
  /// **'Set Note'**
  String get searchBatchSetNote;

  /// No description provided for @searchBatchChangeCategory.
  ///
  /// In en, this message translates to:
  /// **'Change Category'**
  String get searchBatchChangeCategory;

  /// No description provided for @searchBatchDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Delete'**
  String get searchBatchDeleteConfirmTitle;

  /// No description provided for @searchBatchDeleteConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete the selected {count} transactions?\nThis action cannot be undone.'**
  String searchBatchDeleteConfirmMessage(int count);

  /// No description provided for @searchBatchSetNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Batch Set Note'**
  String get searchBatchSetNoteTitle;

  /// No description provided for @searchBatchSetNoteMessage.
  ///
  /// In en, this message translates to:
  /// **'Set the same note for the selected {count} transactions'**
  String searchBatchSetNoteMessage(Object count);

  /// No description provided for @searchBatchSetNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Enter note content (leave empty to clear notes)'**
  String get searchBatchSetNoteHint;

  /// No description provided for @searchBatchDeleteSuccess.
  ///
  /// In en, this message translates to:
  /// **'Successfully deleted {count} transactions'**
  String searchBatchDeleteSuccess(int count);

  /// No description provided for @searchBatchDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Delete failed: {error}'**
  String searchBatchDeleteFailed(Object error);

  /// No description provided for @searchBatchSetNoteSuccess.
  ///
  /// In en, this message translates to:
  /// **'Successfully set note for {count} transactions'**
  String searchBatchSetNoteSuccess(Object count);

  /// No description provided for @searchBatchSetNoteFailed.
  ///
  /// In en, this message translates to:
  /// **'Set note failed: {error}'**
  String searchBatchSetNoteFailed(Object error);

  /// No description provided for @searchBatchChangeCategorySuccess.
  ///
  /// In en, this message translates to:
  /// **'Successfully changed category for {count} transactions'**
  String searchBatchChangeCategorySuccess(Object count);

  /// No description provided for @searchBatchChangeCategoryFailed.
  ///
  /// In en, this message translates to:
  /// **'Change category failed: {error}'**
  String searchBatchChangeCategoryFailed(Object error);

  /// No description provided for @searchResultsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} results'**
  String searchResultsCount(int count);

  /// No description provided for @searchSummaryIncome.
  ///
  /// In en, this message translates to:
  /// **'Income total'**
  String get searchSummaryIncome;

  /// No description provided for @searchSummaryExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense total'**
  String get searchSummaryExpense;

  /// No description provided for @searchFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get searchFilterTitle;

  /// No description provided for @searchAmountFilter.
  ///
  /// In en, this message translates to:
  /// **'Amount Filter'**
  String get searchAmountFilter;

  /// No description provided for @searchDateFilter.
  ///
  /// In en, this message translates to:
  /// **'Date Filter'**
  String get searchDateFilter;

  /// No description provided for @searchStartDate.
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get searchStartDate;

  /// No description provided for @searchEndDate.
  ///
  /// In en, this message translates to:
  /// **'End Date'**
  String get searchEndDate;

  /// No description provided for @searchNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not Set'**
  String get searchNotSet;

  /// No description provided for @searchClearFilter.
  ///
  /// In en, this message translates to:
  /// **'Clear Filter'**
  String get searchClearFilter;

  /// No description provided for @searchBatchCategoryTransferError.
  ///
  /// In en, this message translates to:
  /// **'Selected transactions contain transfers, cannot change category'**
  String get searchBatchCategoryTransferError;

  /// No description provided for @searchBatchCategoryTypeError.
  ///
  /// In en, this message translates to:
  /// **'Selected transactions have different types, please select all income or all expense'**
  String get searchBatchCategoryTypeError;

  /// No description provided for @searchDateStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get searchDateStart;

  /// No description provided for @searchDateEnd.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get searchDateEnd;

  /// No description provided for @analyticsMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get analyticsMonth;

  /// No description provided for @analyticsYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get analyticsYear;

  /// No description provided for @analyticsAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get analyticsAll;

  /// No description provided for @analyticsCategoryRanking.
  ///
  /// In en, this message translates to:
  /// **'Category Ranking'**
  String get analyticsCategoryRanking;

  /// No description provided for @analyticsTotalAmount.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get analyticsTotalAmount;

  /// No description provided for @analyticsNoDataSubtext.
  ///
  /// In en, this message translates to:
  /// **'Swipe left/right to switch periods, or tap button to toggle income/expense'**
  String get analyticsNoDataSubtext;

  /// No description provided for @analyticsSwipeHint.
  ///
  /// In en, this message translates to:
  /// **'Swipe left/right to change period'**
  String get analyticsSwipeHint;

  /// No description provided for @analyticsSwitchTo.
  ///
  /// In en, this message translates to:
  /// **'Switch to {type}'**
  String analyticsSwitchTo(String type);

  /// No description provided for @analyticsTipHeader.
  ///
  /// In en, this message translates to:
  /// **'Tip: Top capsule can switch Month/Year/All'**
  String get analyticsTipHeader;

  /// No description provided for @analyticsSwipeToSwitch.
  ///
  /// In en, this message translates to:
  /// **'Swipe to switch'**
  String get analyticsSwipeToSwitch;

  /// No description provided for @analyticsAllYears.
  ///
  /// In en, this message translates to:
  /// **'All Years'**
  String get analyticsAllYears;

  /// No description provided for @analyticsToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get analyticsToday;

  /// No description provided for @splashAppName.
  ///
  /// In en, this message translates to:
  /// **'Bee Accounting'**
  String get splashAppName;

  /// No description provided for @splashSlogan.
  ///
  /// In en, this message translates to:
  /// **'Record Every Drop'**
  String get splashSlogan;

  /// No description provided for @splashSecurityTitle.
  ///
  /// In en, this message translates to:
  /// **'Open Source Data Security'**
  String get splashSecurityTitle;

  /// No description provided for @splashSecurityFeature1.
  ///
  /// In en, this message translates to:
  /// **'• Local data storage, complete privacy control'**
  String get splashSecurityFeature1;

  /// No description provided for @splashSecurityFeature2.
  ///
  /// In en, this message translates to:
  /// **'• Open source code transparency, trustworthy security'**
  String get splashSecurityFeature2;

  /// No description provided for @splashSecurityFeature3.
  ///
  /// In en, this message translates to:
  /// **'• Optional cloud sync, consistent data across devices'**
  String get splashSecurityFeature3;

  /// No description provided for @splashPreparingRecords.
  ///
  /// In en, this message translates to:
  /// **'Getting your records ready'**
  String get splashPreparingRecords;

  /// No description provided for @splashSecuritySummary.
  ///
  /// In en, this message translates to:
  /// **'Local data · Open source'**
  String get splashSecuritySummary;

  /// No description provided for @splashSecurityCaption.
  ///
  /// In en, this message translates to:
  /// **'Optional cloud sync. Your data, your choice.'**
  String get splashSecurityCaption;

  /// No description provided for @splashSecurityLocalTitle.
  ///
  /// In en, this message translates to:
  /// **'Local storage'**
  String get splashSecurityLocalTitle;

  /// No description provided for @splashSecurityOpenTitle.
  ///
  /// In en, this message translates to:
  /// **'Open source'**
  String get splashSecurityOpenTitle;

  /// No description provided for @splashSecuritySyncTitle.
  ///
  /// In en, this message translates to:
  /// **'Optional cloud sync'**
  String get splashSecuritySyncTitle;

  /// No description provided for @splashSecurityFootnote.
  ///
  /// In en, this message translates to:
  /// **'Start without an account. Cloud sync is optional.'**
  String get splashSecurityFootnote;

  /// No description provided for @splashInitializing.
  ///
  /// In en, this message translates to:
  /// **'Initializing data...'**
  String get splashInitializing;

  /// No description provided for @ledgersTitle.
  ///
  /// In en, this message translates to:
  /// **'Ledger Management'**
  String get ledgersTitle;

  /// No description provided for @ledgersNew.
  ///
  /// In en, this message translates to:
  /// **'New Ledger'**
  String get ledgersNew;

  /// No description provided for @ledgersClear.
  ///
  /// In en, this message translates to:
  /// **'Clear Ledger'**
  String get ledgersClear;

  /// No description provided for @ledgersClearMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure to clear all transactions in ledger \"{name}\"? This action cannot be undone.\\nThe ledger will be kept, only transaction data will be deleted.'**
  String ledgersClearMessage(Object name);

  /// No description provided for @ledgerDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Default Ledger'**
  String get ledgerDefaultName;

  /// No description provided for @ledgersEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit Ledger'**
  String get ledgersEdit;

  /// No description provided for @ledgersDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete Ledger'**
  String get ledgersDelete;

  /// No description provided for @ledgersDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete Ledger'**
  String get ledgersDeleteConfirm;

  /// No description provided for @ledgersDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this ledger and all its records? This action cannot be undone.\\nIf there is a backup in the cloud, it will also be deleted.'**
  String get ledgersDeleteMessage;

  /// No description provided for @ledgersDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get ledgersDeleted;

  /// No description provided for @ledgersDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Delete Failed'**
  String get ledgersDeleteFailed;

  /// No description provided for @ledgersClearTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear Ledger'**
  String get ledgersClearTitle;

  /// No description provided for @ledgersClearSuccess.
  ///
  /// In en, this message translates to:
  /// **'Ledger cleared'**
  String get ledgersClearSuccess;

  /// No description provided for @ledgersDeleteLocal.
  ///
  /// In en, this message translates to:
  /// **'Delete Local Ledger Only'**
  String get ledgersDeleteLocal;

  /// No description provided for @ledgersDeleteLocalTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Local Ledger'**
  String get ledgersDeleteLocalTitle;

  /// No description provided for @ledgersDeleteLocalMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure to delete local ledger \"{name}\"?\\nCloud backup will be kept and you can restore it anytime.'**
  String ledgersDeleteLocalMessage(Object name);

  /// No description provided for @ledgersDeleteLocalSuccess.
  ///
  /// In en, this message translates to:
  /// **'Local ledger deleted'**
  String get ledgersDeleteLocalSuccess;

  /// No description provided for @ledgersName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get ledgersName;

  /// No description provided for @ledgersDefaultLedgerName.
  ///
  /// In en, this message translates to:
  /// **'Default Ledger'**
  String get ledgersDefaultLedgerName;

  /// No description provided for @ledgersCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get ledgersCurrency;

  /// No description provided for @ledgersMonthStartDay.
  ///
  /// In en, this message translates to:
  /// **'Month start day'**
  String get ledgersMonthStartDay;

  /// No description provided for @ledgersMonthStartDayHint.
  ///
  /// In en, this message translates to:
  /// **'Statistics and budgets use this day (1-28) as the start of each monthly period'**
  String get ledgersMonthStartDayHint;

  /// No description provided for @ledgersMonthStartDayNatural.
  ///
  /// In en, this message translates to:
  /// **'1st (calendar month)'**
  String get ledgersMonthStartDayNatural;

  /// No description provided for @ledgersMonthStartDayValue.
  ///
  /// In en, this message translates to:
  /// **'Day {day} of each month'**
  String ledgersMonthStartDayValue(int day);

  /// No description provided for @ledgersSelectCurrency.
  ///
  /// In en, this message translates to:
  /// **'Select Currency'**
  String get ledgersSelectCurrency;

  /// No description provided for @ledgersSearchCurrency.
  ///
  /// In en, this message translates to:
  /// **'Search: Chinese or code'**
  String get ledgersSearchCurrency;

  /// No description provided for @ledgersCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get ledgersCreate;

  /// No description provided for @ledgersActions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get ledgersActions;

  /// No description provided for @ledgersRecords.
  ///
  /// In en, this message translates to:
  /// **'Records: {count}'**
  String ledgersRecords(String count);

  /// No description provided for @ledgersBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance: {balance}'**
  String ledgersBalance(String balance);

  /// No description provided for @ledgerCardDownloadCloud.
  ///
  /// In en, this message translates to:
  /// **'Download from Cloud'**
  String get ledgerCardDownloadCloud;

  /// No description provided for @ledgersLocal.
  ///
  /// In en, this message translates to:
  /// **'Local Ledgers'**
  String get ledgersLocal;

  /// No description provided for @ledgersRemote.
  ///
  /// In en, this message translates to:
  /// **'Cloud Ledgers'**
  String get ledgersRemote;

  /// No description provided for @ledgersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No ledgers'**
  String get ledgersEmpty;

  /// No description provided for @ledgersRestoreAll.
  ///
  /// In en, this message translates to:
  /// **'Restore All'**
  String get ledgersRestoreAll;

  /// No description provided for @ledgersSwitched.
  ///
  /// In en, this message translates to:
  /// **'Switched to ledger \"{name}\"'**
  String ledgersSwitched(String name);

  /// No description provided for @ledgersDownloadTitle.
  ///
  /// In en, this message translates to:
  /// **'Download Ledger'**
  String get ledgersDownloadTitle;

  /// No description provided for @ledgersDownloadMessage.
  ///
  /// In en, this message translates to:
  /// **'Confirm download ledger \"{name}\" to local?'**
  String ledgersDownloadMessage(String name);

  /// No description provided for @ledgersDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading...'**
  String get ledgersDownloading;

  /// No description provided for @ledgersDownloadSuccess.
  ///
  /// In en, this message translates to:
  /// **'Ledger \"{name}\" downloaded successfully'**
  String ledgersDownloadSuccess(String name);

  /// No description provided for @ledgersDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get ledgersDownload;

  /// No description provided for @ledgersDeleteRemote.
  ///
  /// In en, this message translates to:
  /// **'Delete Cloud Ledger'**
  String get ledgersDeleteRemote;

  /// No description provided for @ledgersDeleteRemoteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete Cloud Ledger'**
  String get ledgersDeleteRemoteConfirm;

  /// No description provided for @ledgersDeleteRemoteMessage.
  ///
  /// In en, this message translates to:
  /// **'Confirm delete cloud ledger \"{name}\"? This action cannot be undone.'**
  String ledgersDeleteRemoteMessage(String name);

  /// No description provided for @ledgersDeleting.
  ///
  /// In en, this message translates to:
  /// **'Deleting...'**
  String get ledgersDeleting;

  /// No description provided for @ledgersDeleteRemoteSuccess.
  ///
  /// In en, this message translates to:
  /// **'Cloud ledger deleted'**
  String get ledgersDeleteRemoteSuccess;

  /// No description provided for @ledgersCannotDeleteLastOne.
  ///
  /// In en, this message translates to:
  /// **'Cannot delete the last ledger'**
  String get ledgersCannotDeleteLastOne;

  /// No description provided for @ledgersRestoreAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Batch Restore'**
  String get ledgersRestoreAllTitle;

  /// No description provided for @ledgersRestoreAllMessage.
  ///
  /// In en, this message translates to:
  /// **'Confirm restore all cloud ledgers? Total {count}.'**
  String ledgersRestoreAllMessage(int count);

  /// No description provided for @ledgersRestoring.
  ///
  /// In en, this message translates to:
  /// **'Restoring...'**
  String get ledgersRestoring;

  /// No description provided for @ledgersRestoreComplete.
  ///
  /// In en, this message translates to:
  /// **'Restore Complete'**
  String get ledgersRestoreComplete;

  /// No description provided for @ledgersRestoreResult.
  ///
  /// In en, this message translates to:
  /// **'Success: {success}, Failed: {failed}'**
  String ledgersRestoreResult(int success, int failed);

  /// No description provided for @categoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Category Management'**
  String get categoryTitle;

  /// No description provided for @categoryIconGroupBasic.
  ///
  /// In en, this message translates to:
  /// **'Basics'**
  String get categoryIconGroupBasic;

  /// No description provided for @categoryIconGroupFoodDining.
  ///
  /// In en, this message translates to:
  /// **'Food & Dining'**
  String get categoryIconGroupFoodDining;

  /// No description provided for @categoryIconGroupTransportation.
  ///
  /// In en, this message translates to:
  /// **'Transportation'**
  String get categoryIconGroupTransportation;

  /// No description provided for @categoryIconGroupShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get categoryIconGroupShopping;

  /// No description provided for @categoryIconGroupHomeLiving.
  ///
  /// In en, this message translates to:
  /// **'Home & Living'**
  String get categoryIconGroupHomeLiving;

  /// No description provided for @categoryIconGroupCommunicationDevices.
  ///
  /// In en, this message translates to:
  /// **'Communication & Devices'**
  String get categoryIconGroupCommunicationDevices;

  /// No description provided for @categoryIconGroupEntertainmentLeisure.
  ///
  /// In en, this message translates to:
  /// **'Entertainment & Leisure'**
  String get categoryIconGroupEntertainmentLeisure;

  /// No description provided for @categoryIconGroupHealthMedical.
  ///
  /// In en, this message translates to:
  /// **'Health & Medicine'**
  String get categoryIconGroupHealthMedical;

  /// No description provided for @categoryIconGroupEducationLearning.
  ///
  /// In en, this message translates to:
  /// **'Education & Learning'**
  String get categoryIconGroupEducationLearning;

  /// No description provided for @categoryIconGroupPetsAnimals.
  ///
  /// In en, this message translates to:
  /// **'Pets & Animals'**
  String get categoryIconGroupPetsAnimals;

  /// No description provided for @categoryIconGroupClothingBeauty.
  ///
  /// In en, this message translates to:
  /// **'Clothing & Beauty'**
  String get categoryIconGroupClothingBeauty;

  /// No description provided for @categoryIconGroupOtherMiscellaneous.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get categoryIconGroupOtherMiscellaneous;

  /// No description provided for @categoryIconGroupWorkCareer.
  ///
  /// In en, this message translates to:
  /// **'Work & Career'**
  String get categoryIconGroupWorkCareer;

  /// No description provided for @categoryIconGroupFinance.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get categoryIconGroupFinance;

  /// No description provided for @categoryIconGroupRewardsGifts.
  ///
  /// In en, this message translates to:
  /// **'Rewards & Gifts'**
  String get categoryIconGroupRewardsGifts;

  /// No description provided for @categoryIconGroupInvestmentReturns.
  ///
  /// In en, this message translates to:
  /// **'Investment Returns'**
  String get categoryIconGroupInvestmentReturns;

  /// No description provided for @categoryIconGroupOtherIncome.
  ///
  /// In en, this message translates to:
  /// **'Other Income'**
  String get categoryIconGroupOtherIncome;

  /// No description provided for @categoryGenerateDefault.
  ///
  /// In en, this message translates to:
  /// **'Add missing defaults'**
  String get categoryGenerateDefault;

  /// No description provided for @categoryGenerateDefaultFlat.
  ///
  /// In en, this message translates to:
  /// **'Level 1 categories'**
  String get categoryGenerateDefaultFlat;

  /// No description provided for @categoryGenerateDefaultHierarchical.
  ///
  /// In en, this message translates to:
  /// **'Level 2 categories'**
  String get categoryGenerateDefaultHierarchical;

  /// No description provided for @categoryGenerateDefaultHint.
  ///
  /// In en, this message translates to:
  /// **'Existing categories are kept. Default categories with matching names are skipped.'**
  String get categoryGenerateDefaultHint;

  /// No description provided for @categoryGenerateDefaultSuccess.
  ///
  /// In en, this message translates to:
  /// **'Generated {count} default categories'**
  String categoryGenerateDefaultSuccess(int count);

  /// No description provided for @categoryGenerateDefaultNoChanges.
  ///
  /// In en, this message translates to:
  /// **'Default categories already exist'**
  String get categoryGenerateDefaultNoChanges;

  /// No description provided for @categoryGenerateDefaultFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not generate default categories. Try again.'**
  String get categoryGenerateDefaultFailed;

  /// No description provided for @categoryNew.
  ///
  /// In en, this message translates to:
  /// **'New Category'**
  String get categoryNew;

  /// No description provided for @categoryExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get categoryExpense;

  /// No description provided for @categoryIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get categoryIncome;

  /// No description provided for @categoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No categories'**
  String get categoryEmpty;

  /// No description provided for @categoryDefault.
  ///
  /// In en, this message translates to:
  /// **'Default Category'**
  String get categoryDefault;

  /// No description provided for @categoryReorderTip.
  ///
  /// In en, this message translates to:
  /// **'Drag the handle on the right to reorder categories'**
  String get categoryReorderTip;

  /// No description provided for @categoryLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Load failed: {error}'**
  String categoryLoadFailed(String error);

  /// No description provided for @iconPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Icon'**
  String get iconPickerTitle;

  /// No description provided for @iconCategoryTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get iconCategoryTransport;

  /// No description provided for @iconCategoryShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get iconCategoryShopping;

  /// No description provided for @iconCategoryEntertainment.
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get iconCategoryEntertainment;

  /// No description provided for @iconCategoryLife.
  ///
  /// In en, this message translates to:
  /// **'Life'**
  String get iconCategoryLife;

  /// No description provided for @iconCategoryHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get iconCategoryHealth;

  /// No description provided for @iconCategoryEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get iconCategoryEducation;

  /// No description provided for @iconCategoryWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get iconCategoryWork;

  /// No description provided for @iconCategoryFinance.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get iconCategoryFinance;

  /// No description provided for @iconCategoryReward.
  ///
  /// In en, this message translates to:
  /// **'Reward'**
  String get iconCategoryReward;

  /// No description provided for @iconCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get iconCategoryOther;

  /// No description provided for @iconCategoryDining.
  ///
  /// In en, this message translates to:
  /// **'Dining'**
  String get iconCategoryDining;

  /// No description provided for @importTitle.
  ///
  /// In en, this message translates to:
  /// **'Import Bills'**
  String get importTitle;

  /// No description provided for @importBillType.
  ///
  /// In en, this message translates to:
  /// **'Bill Type'**
  String get importBillType;

  /// No description provided for @importBillTypeGeneric.
  ///
  /// In en, this message translates to:
  /// **'Generic CSV'**
  String get importBillTypeGeneric;

  /// No description provided for @importBillTypeAlipay.
  ///
  /// In en, this message translates to:
  /// **'Alipay'**
  String get importBillTypeAlipay;

  /// No description provided for @importBillTypeWechat.
  ///
  /// In en, this message translates to:
  /// **'WeChat'**
  String get importBillTypeWechat;

  /// No description provided for @importChooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose File'**
  String get importChooseFile;

  /// No description provided for @importNoFileSelected.
  ///
  /// In en, this message translates to:
  /// **'No file selected'**
  String get importNoFileSelected;

  /// No description provided for @importHint.
  ///
  /// In en, this message translates to:
  /// **'Tip: Please select a file to start importing (CSV/TSV/XLSX)'**
  String get importHint;

  /// No description provided for @importReading.
  ///
  /// In en, this message translates to:
  /// **'Reading file…'**
  String get importReading;

  /// No description provided for @importPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing…'**
  String get importPreparing;

  /// No description provided for @importColumnNumber.
  ///
  /// In en, this message translates to:
  /// **'Column {number}'**
  String importColumnNumber(Object number);

  /// No description provided for @importConfirmMapping.
  ///
  /// In en, this message translates to:
  /// **'Confirm Mapping'**
  String get importConfirmMapping;

  /// No description provided for @importCategoryMapping.
  ///
  /// In en, this message translates to:
  /// **'Category Mapping'**
  String get importCategoryMapping;

  /// No description provided for @importNoDataParsed.
  ///
  /// In en, this message translates to:
  /// **'No data parsed. Please return to previous page to check CSV content or separator.'**
  String get importNoDataParsed;

  /// No description provided for @importFieldDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get importFieldDate;

  /// No description provided for @importFieldType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get importFieldType;

  /// No description provided for @importFieldAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get importFieldAmount;

  /// No description provided for @importFieldCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get importFieldCategory;

  /// No description provided for @importFieldAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get importFieldAccount;

  /// No description provided for @importFieldNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get importFieldNote;

  /// No description provided for @importPreview.
  ///
  /// In en, this message translates to:
  /// **'Data Preview'**
  String get importPreview;

  /// No description provided for @importPreviewLimit.
  ///
  /// In en, this message translates to:
  /// **'Showing first {shown} of {total} records'**
  String importPreviewLimit(Object shown, Object total);

  /// No description provided for @importCategoryNotSelected.
  ///
  /// In en, this message translates to:
  /// **'Category not selected'**
  String get importCategoryNotSelected;

  /// No description provided for @importCategoryMappingDescription.
  ///
  /// In en, this message translates to:
  /// **'Please select corresponding local categories for each category name:'**
  String get importCategoryMappingDescription;

  /// No description provided for @importKeepOriginalName.
  ///
  /// In en, this message translates to:
  /// **'Keep original name'**
  String get importKeepOriginalName;

  /// No description provided for @importProgress.
  ///
  /// In en, this message translates to:
  /// **'Importing, success: {ok}, failed: {fail}'**
  String importProgress(Object fail, Object ok);

  /// No description provided for @importCancelImport.
  ///
  /// In en, this message translates to:
  /// **'Cancel Import'**
  String get importCancelImport;

  /// No description provided for @importCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Import Complete'**
  String get importCompleteTitle;

  /// No description provided for @importSelectCategoryFirst.
  ///
  /// In en, this message translates to:
  /// **'Please select category mapping first'**
  String get importSelectCategoryFirst;

  /// No description provided for @importNextStep.
  ///
  /// In en, this message translates to:
  /// **'Next Step'**
  String get importNextStep;

  /// No description provided for @importPreviousStep.
  ///
  /// In en, this message translates to:
  /// **'Previous Step'**
  String get importPreviousStep;

  /// No description provided for @importStartImport.
  ///
  /// In en, this message translates to:
  /// **'Start Import'**
  String get importStartImport;

  /// No description provided for @importAutoDetect.
  ///
  /// In en, this message translates to:
  /// **'Auto Detect'**
  String get importAutoDetect;

  /// No description provided for @importInProgress.
  ///
  /// In en, this message translates to:
  /// **'Import in Progress'**
  String get importInProgress;

  /// No description provided for @importProgressDetail.
  ///
  /// In en, this message translates to:
  /// **'Imported {done} / {total} records, success {ok}, failed {fail}'**
  String importProgressDetail(Object done, Object fail, Object ok, Object total);

  /// No description provided for @importBackgroundImport.
  ///
  /// In en, this message translates to:
  /// **'Background Import'**
  String get importBackgroundImport;

  /// No description provided for @importCancelled.
  ///
  /// In en, this message translates to:
  /// **'Import Cancelled'**
  String get importCancelled;

  /// No description provided for @importCompleted.
  ///
  /// In en, this message translates to:
  /// **'Import Completed{cancelled}, success {ok}, failed {fail}'**
  String importCompleted(Object cancelled, Object fail, Object ok);

  /// No description provided for @importSkippedNonTransactionTypes.
  ///
  /// In en, this message translates to:
  /// **'Skipped {count} non-transaction records (debts, etc.)'**
  String importSkippedNonTransactionTypes(int count);

  /// No description provided for @importTransactionFailed.
  ///
  /// In en, this message translates to:
  /// **'Import failed, all changes have been rolled back: {error}'**
  String importTransactionFailed(Object error);

  /// No description provided for @importFileOpenError.
  ///
  /// In en, this message translates to:
  /// **'Unable to open file picker: {error}'**
  String importFileOpenError(String error);

  /// No description provided for @mineTitle.
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get mineTitle;

  /// No description provided for @mineReminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder Settings'**
  String get mineReminder;

  /// No description provided for @mineImport.
  ///
  /// In en, this message translates to:
  /// **'Import Data'**
  String get mineImport;

  /// No description provided for @mineExport.
  ///
  /// In en, this message translates to:
  /// **'Export Data'**
  String get mineExport;

  /// No description provided for @mineCloud.
  ///
  /// In en, this message translates to:
  /// **'Cloud Service'**
  String get mineCloud;

  /// No description provided for @mineUpdate.
  ///
  /// In en, this message translates to:
  /// **'Check for Updates'**
  String get mineUpdate;

  /// No description provided for @mineLanguageSettings.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get mineLanguageSettings;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language Settings'**
  String get languageTitle;

  /// No description provided for @languageChinese.
  ///
  /// In en, this message translates to:
  /// **'中文'**
  String get languageChinese;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageSystemDefault.
  ///
  /// In en, this message translates to:
  /// **'Follow System'**
  String get languageSystemDefault;

  /// No description provided for @deleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Confirmation'**
  String get deleteConfirmTitle;

  /// No description provided for @deleteConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this record?'**
  String get deleteConfirmMessage;

  /// No description provided for @mineSlogan.
  ///
  /// In en, this message translates to:
  /// **'Bee Accounting, Every Penny Counts'**
  String get mineSlogan;

  /// No description provided for @mineDisplayNameEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Set nickname'**
  String get mineDisplayNameEditTitle;

  /// No description provided for @mineDisplayNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a nickname'**
  String get mineDisplayNameHint;

  /// No description provided for @mineDisplayNameSaved.
  ///
  /// In en, this message translates to:
  /// **'Nickname updated'**
  String get mineDisplayNameSaved;

  /// No description provided for @mineGreetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get mineGreetingMorning;

  /// No description provided for @mineGreetingNoon.
  ///
  /// In en, this message translates to:
  /// **'Good noon'**
  String get mineGreetingNoon;

  /// No description provided for @mineGreetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get mineGreetingAfternoon;

  /// No description provided for @mineGreetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get mineGreetingEvening;

  /// No description provided for @mineGreetingNight.
  ///
  /// In en, this message translates to:
  /// **'Good night'**
  String get mineGreetingNight;

  /// No description provided for @mineGreetingNamed.
  ///
  /// In en, this message translates to:
  /// **'{greeting}, {name}'**
  String mineGreetingNamed(String greeting, String name);

  /// No description provided for @mineProfileEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get mineProfileEditTitle;

  /// No description provided for @headerSkinTitle.
  ///
  /// In en, this message translates to:
  /// **'Skin'**
  String get headerSkinTitle;

  /// No description provided for @headerSkinSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Follows your theme color, layered over the header'**
  String get headerSkinSubtitle;

  /// No description provided for @headerSkinGroupBasic.
  ///
  /// In en, this message translates to:
  /// **'Basic'**
  String get headerSkinGroupBasic;

  /// No description provided for @headerSkinGroupAnniversary.
  ///
  /// In en, this message translates to:
  /// **'Anniversary'**
  String get headerSkinGroupAnniversary;

  /// No description provided for @headerSkinGroupGradient.
  ///
  /// In en, this message translates to:
  /// **'Gradient'**
  String get headerSkinGroupGradient;

  /// No description provided for @headerSkinGroupScene.
  ///
  /// In en, this message translates to:
  /// **'Scenery'**
  String get headerSkinGroupScene;

  /// No description provided for @headerSkinGroupPattern.
  ///
  /// In en, this message translates to:
  /// **'Patterns'**
  String get headerSkinGroupPattern;

  /// No description provided for @headerSkinGroupGeometric.
  ///
  /// In en, this message translates to:
  /// **'Geometric'**
  String get headerSkinGroupGeometric;

  /// No description provided for @headerSkinNone.
  ///
  /// In en, this message translates to:
  /// **'Solid'**
  String get headerSkinNone;

  /// No description provided for @headerSkinAnniversary.
  ///
  /// In en, this message translates to:
  /// **'Constellation No.1'**
  String get headerSkinAnniversary;

  /// No description provided for @headerSkinAnnivCake.
  ///
  /// In en, this message translates to:
  /// **'Birthday Cake'**
  String get headerSkinAnnivCake;

  /// No description provided for @headerSkinTabAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get headerSkinTabAll;

  /// No description provided for @headerSkinTabAnimated.
  ///
  /// In en, this message translates to:
  /// **'Animated'**
  String get headerSkinTabAnimated;

  /// No description provided for @headerSkinTabStatic.
  ///
  /// In en, this message translates to:
  /// **'Static'**
  String get headerSkinTabStatic;

  /// No description provided for @headerSkinAnimatedBadge.
  ///
  /// In en, this message translates to:
  /// **'LIVE'**
  String get headerSkinAnimatedBadge;

  /// No description provided for @headerSkinFixedPalette.
  ///
  /// In en, this message translates to:
  /// **'Own palette'**
  String get headerSkinFixedPalette;

  /// No description provided for @personalizeLockedBySkin.
  ///
  /// In en, this message translates to:
  /// **'The skin \"{skin}\" comes with its own palette, so the theme color is set by the skin and can\'t be changed. Switch to another skin to get your color back.'**
  String personalizeLockedBySkin(String skin);

  /// No description provided for @personalizeFixedSkinAction.
  ///
  /// In en, this message translates to:
  /// **'Change skin'**
  String get personalizeFixedSkinAction;

  /// No description provided for @headerSkinAurora.
  ///
  /// In en, this message translates to:
  /// **'Aurora'**
  String get headerSkinAurora;

  /// No description provided for @headerSkinMountains.
  ///
  /// In en, this message translates to:
  /// **'Mountains'**
  String get headerSkinMountains;

  /// No description provided for @headerSkinBokeh.
  ///
  /// In en, this message translates to:
  /// **'Bokeh'**
  String get headerSkinBokeh;

  /// No description provided for @headerSkinWaves.
  ///
  /// In en, this message translates to:
  /// **'Waves'**
  String get headerSkinWaves;

  /// No description provided for @headerSkinSunset.
  ///
  /// In en, this message translates to:
  /// **'Sunset'**
  String get headerSkinSunset;

  /// No description provided for @headerSkinClouds.
  ///
  /// In en, this message translates to:
  /// **'Clouds'**
  String get headerSkinClouds;

  /// No description provided for @headerSkinExample.
  ///
  /// In en, this message translates to:
  /// **'Example'**
  String get headerSkinExample;

  /// No description provided for @headerSkinHoneycomb.
  ///
  /// In en, this message translates to:
  /// **'Honeycomb'**
  String get headerSkinHoneycomb;

  /// No description provided for @headerSkinStarry.
  ///
  /// In en, this message translates to:
  /// **'Starry'**
  String get headerSkinStarry;

  /// No description provided for @headerSkinStripes.
  ///
  /// In en, this message translates to:
  /// **'Stripes'**
  String get headerSkinStripes;

  /// No description provided for @headerSkinSkyline.
  ///
  /// In en, this message translates to:
  /// **'Skyline'**
  String get headerSkinSkyline;

  /// No description provided for @headerSkinSakura.
  ///
  /// In en, this message translates to:
  /// **'Sakura'**
  String get headerSkinSakura;

  /// No description provided for @headerSkinMeteor.
  ///
  /// In en, this message translates to:
  /// **'Meteor'**
  String get headerSkinMeteor;

  /// No description provided for @headerSkinMemphis.
  ///
  /// In en, this message translates to:
  /// **'Memphis'**
  String get headerSkinMemphis;

  /// No description provided for @headerSkinSilk.
  ///
  /// In en, this message translates to:
  /// **'Silk'**
  String get headerSkinSilk;

  /// No description provided for @headerSkinBubbles.
  ///
  /// In en, this message translates to:
  /// **'Bubbles'**
  String get headerSkinBubbles;

  /// No description provided for @headerSkinGalaxy.
  ///
  /// In en, this message translates to:
  /// **'Galaxy'**
  String get headerSkinGalaxy;

  /// No description provided for @headerSkinLowPoly.
  ///
  /// In en, this message translates to:
  /// **'Low-poly'**
  String get headerSkinLowPoly;

  /// No description provided for @headerSkinPrism.
  ///
  /// In en, this message translates to:
  /// **'Prism'**
  String get headerSkinPrism;

  /// No description provided for @headerSkinTerrazzo.
  ///
  /// In en, this message translates to:
  /// **'Terrazzo'**
  String get headerSkinTerrazzo;

  /// No description provided for @mineAvatarTitle.
  ///
  /// In en, this message translates to:
  /// **'Avatar Settings'**
  String get mineAvatarTitle;

  /// No description provided for @mineAvatarFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get mineAvatarFromGallery;

  /// No description provided for @mineAvatarFromCamera.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get mineAvatarFromCamera;

  /// No description provided for @mineAvatarDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete Avatar'**
  String get mineAvatarDelete;

  /// No description provided for @annualInviteName.
  ///
  /// In en, this message translates to:
  /// **'A Year in Orbit'**
  String get annualInviteName;

  /// No description provided for @annualInviteDay.
  ///
  /// In en, this message translates to:
  /// **'You lit up 1 day'**
  String get annualInviteDay;

  /// No description provided for @annualInviteYear.
  ///
  /// In en, this message translates to:
  /// **'{year} in review'**
  String annualInviteYear(String year);

  /// No description provided for @annualInviteDays.
  ///
  /// In en, this message translates to:
  /// **'You lit up {days} days'**
  String annualInviteDays(String days);

  /// No description provided for @annualInviteEntries.
  ///
  /// In en, this message translates to:
  /// **'Your {entries} entries became a sky full of stars.'**
  String annualInviteEntries(String entries);

  /// No description provided for @annualInviteShort.
  ///
  /// In en, this message translates to:
  /// **'Every entry is a star'**
  String get annualInviteShort;

  /// No description provided for @annualInviteOne.
  ///
  /// In en, this message translates to:
  /// **'One entry worth remembering'**
  String get annualInviteOne;

  /// No description provided for @annualInviteQuiet.
  ///
  /// In en, this message translates to:
  /// **'Your star map is ready'**
  String get annualInviteQuiet;

  /// No description provided for @annualInvitePrivacy.
  ///
  /// In en, this message translates to:
  /// **'Amounts are hidden by default.'**
  String get annualInvitePrivacy;

  /// No description provided for @annualInviteStart.
  ///
  /// In en, this message translates to:
  /// **'Explore my {year}'**
  String annualInviteStart(String year);

  /// No description provided for @annualInviteMute.
  ///
  /// In en, this message translates to:
  /// **'Turn off yearly reminders'**
  String get annualInviteMute;

  /// No description provided for @annualInviteMuted.
  ///
  /// In en, this message translates to:
  /// **'Yearly reminders are off'**
  String get annualInviteMuted;

  /// No description provided for @annualInviteSetting.
  ///
  /// In en, this message translates to:
  /// **'Remind me when my yearly recap is ready'**
  String get annualInviteSetting;

  /// No description provided for @annualInviteUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get annualInviteUndo;

  /// No description provided for @annualInviteOpen.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get annualInviteOpen;

  /// No description provided for @annualInviteClose.
  ///
  /// In en, this message translates to:
  /// **'Dismiss this year’s reminder'**
  String get annualInviteClose;

  /// No description provided for @annualInviteFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open your recap'**
  String get annualInviteFailed;

  /// No description provided for @annualInviteRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get annualInviteRetry;

  /// No description provided for @annualInviteReturn.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get annualInviteReturn;

  /// No description provided for @annualInviteWait.
  ///
  /// In en, this message translates to:
  /// **'Lighting up your star map…'**
  String get annualInviteWait;

  /// No description provided for @annualStoryTitle.
  ///
  /// In en, this message translates to:
  /// **'3D story'**
  String get annualStoryTitle;

  /// No description provided for @annualStoryFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the 3D story. Please try again.'**
  String get annualStoryFailed;

  /// No description provided for @annualReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Annual Report'**
  String get annualReportTitle;

  /// No description provided for @annualReportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review your {year} financial journey'**
  String annualReportSubtitle(int year);

  /// No description provided for @annualReportEntrySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create your personalized annual report to share'**
  String get annualReportEntrySubtitle;

  /// No description provided for @annualReportNoData.
  ///
  /// In en, this message translates to:
  /// **'No data for {year}'**
  String annualReportNoData(int year);

  /// No description provided for @annualReportPage1Title.
  ///
  /// In en, this message translates to:
  /// **'Annual Overview'**
  String get annualReportPage1Title;

  /// No description provided for @annualReportPage1Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Your {year} bookkeeping journey'**
  String annualReportPage1Subtitle(int year);

  /// No description provided for @annualReportTotalDays.
  ///
  /// In en, this message translates to:
  /// **'Days Tracked'**
  String get annualReportTotalDays;

  /// No description provided for @annualReportTotalRecords.
  ///
  /// In en, this message translates to:
  /// **'Total Records'**
  String get annualReportTotalRecords;

  /// No description provided for @annualReportTotalIncome.
  ///
  /// In en, this message translates to:
  /// **'Total Income'**
  String get annualReportTotalIncome;

  /// No description provided for @annualReportTotalExpense.
  ///
  /// In en, this message translates to:
  /// **'Total Expense'**
  String get annualReportTotalExpense;

  /// No description provided for @annualReportNetSavings.
  ///
  /// In en, this message translates to:
  /// **'Net Savings'**
  String get annualReportNetSavings;

  /// No description provided for @annualReportPage2Title.
  ///
  /// In en, this message translates to:
  /// **'Expense Analysis'**
  String get annualReportPage2Title;

  /// No description provided for @annualReportPage2Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Where your money went'**
  String get annualReportPage2Subtitle;

  /// No description provided for @annualReportPage3Title.
  ///
  /// In en, this message translates to:
  /// **'Monthly Trends'**
  String get annualReportPage3Title;

  /// No description provided for @annualReportPage3Subtitle.
  ///
  /// In en, this message translates to:
  /// **'12 months of income & expense'**
  String get annualReportPage3Subtitle;

  /// No description provided for @annualReportHighestMonth.
  ///
  /// In en, this message translates to:
  /// **'Highest Spending Month'**
  String get annualReportHighestMonth;

  /// No description provided for @annualReportLowestMonth.
  ///
  /// In en, this message translates to:
  /// **'Lowest Spending Month'**
  String get annualReportLowestMonth;

  /// No description provided for @annualReportPage4Title.
  ///
  /// In en, this message translates to:
  /// **'Special Moments'**
  String get annualReportPage4Title;

  /// No description provided for @annualReportPage4Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Memorable transactions'**
  String get annualReportPage4Subtitle;

  /// No description provided for @annualReportLargestExpense.
  ///
  /// In en, this message translates to:
  /// **'Largest Expense'**
  String get annualReportLargestExpense;

  /// No description provided for @annualReportLargestIncome.
  ///
  /// In en, this message translates to:
  /// **'Largest Income'**
  String get annualReportLargestIncome;

  /// No description provided for @annualReportFirstRecord.
  ///
  /// In en, this message translates to:
  /// **'First Record'**
  String get annualReportFirstRecord;

  /// No description provided for @annualReportPage5Title.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get annualReportPage5Title;

  /// No description provided for @annualReportPage5Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Your bookkeeping badges'**
  String get annualReportPage5Subtitle;

  /// No description provided for @annualReportAchievementConsistent.
  ///
  /// In en, this message translates to:
  /// **'Consistent'**
  String get annualReportAchievementConsistent;

  /// No description provided for @annualReportAchievementConsistentDesc.
  ///
  /// In en, this message translates to:
  /// **'Tracked for over {days} days straight'**
  String annualReportAchievementConsistentDesc(int days);

  /// No description provided for @annualReportAchievementSaver.
  ///
  /// In en, this message translates to:
  /// **'Saver'**
  String get annualReportAchievementSaver;

  /// No description provided for @annualReportAchievementSaverDesc.
  ///
  /// In en, this message translates to:
  /// **'Positive net savings this year'**
  String get annualReportAchievementSaverDesc;

  /// No description provided for @annualReportAchievementDetail.
  ///
  /// In en, this message translates to:
  /// **'Detail-Oriented'**
  String get annualReportAchievementDetail;

  /// No description provided for @annualReportAchievementDetailDesc.
  ///
  /// In en, this message translates to:
  /// **'Over {count} records tracked'**
  String annualReportAchievementDetailDesc(int count);

  /// No description provided for @annualReportShareButton.
  ///
  /// In en, this message translates to:
  /// **'Generate Share Poster'**
  String get annualReportShareButton;

  /// No description provided for @annualReportGenerating.
  ///
  /// In en, this message translates to:
  /// **'Generating annual report...'**
  String get annualReportGenerating;

  /// No description provided for @annualReportSaveSuccess.
  ///
  /// In en, this message translates to:
  /// **'Annual report poster saved'**
  String get annualReportSaveSuccess;

  /// No description provided for @mineShareApp.
  ///
  /// In en, this message translates to:
  /// **'Share App'**
  String get mineShareApp;

  /// No description provided for @mineShareWithFriends.
  ///
  /// In en, this message translates to:
  /// **'Share BeeCount with friends'**
  String get mineShareWithFriends;

  /// No description provided for @mineCopyPromoText.
  ///
  /// In en, this message translates to:
  /// **'Copy Promo Text'**
  String get mineCopyPromoText;

  /// No description provided for @mineCopyPromoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Copy and share with friends'**
  String get mineCopyPromoSubtitle;

  /// No description provided for @mineShareGenerating.
  ///
  /// In en, this message translates to:
  /// **'Generating share poster...'**
  String get mineShareGenerating;

  /// No description provided for @sharePosterAppName.
  ///
  /// In en, this message translates to:
  /// **'BeeCount'**
  String get sharePosterAppName;

  /// No description provided for @sharePosterSlogan.
  ///
  /// In en, this message translates to:
  /// **'Smart Accounting, Beautiful Life'**
  String get sharePosterSlogan;

  /// No description provided for @sharePosterFeature1.
  ///
  /// In en, this message translates to:
  /// **'Data Security·You Control'**
  String get sharePosterFeature1;

  /// No description provided for @sharePosterFeature2.
  ///
  /// In en, this message translates to:
  /// **'Open Source·Auditable'**
  String get sharePosterFeature2;

  /// No description provided for @sharePosterFeature3.
  ///
  /// In en, this message translates to:
  /// **'AI Smart·Photo & Voice'**
  String get sharePosterFeature3;

  /// No description provided for @sharePosterFeature4.
  ///
  /// In en, this message translates to:
  /// **'Photo Accounting·Auto Recognition'**
  String get sharePosterFeature4;

  /// No description provided for @sharePosterFeature5.
  ///
  /// In en, this message translates to:
  /// **'Multi Ledger·Dark Mode'**
  String get sharePosterFeature5;

  /// No description provided for @sharePosterFeature6.
  ///
  /// In en, this message translates to:
  /// **'Self-Hosted Cloud·Free Forever'**
  String get sharePosterFeature6;

  /// No description provided for @sharePosterScanText.
  ///
  /// In en, this message translates to:
  /// **'Scan to visit open source project'**
  String get sharePosterScanText;

  /// No description provided for @appPromoTagOpenSource.
  ///
  /// In en, this message translates to:
  /// **'Open Source'**
  String get appPromoTagOpenSource;

  /// No description provided for @appPromoTagFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get appPromoTagFree;

  /// No description provided for @appPromoFooterText.
  ///
  /// In en, this message translates to:
  /// **'Track every penny, trace every moment'**
  String get appPromoFooterText;

  /// No description provided for @userProfileJourneyYears.
  ///
  /// In en, this message translates to:
  /// **'Bookkeeping Pro {years} Years'**
  String userProfileJourneyYears(int years);

  /// No description provided for @userProfileJourneyOneYear.
  ///
  /// In en, this message translates to:
  /// **'One Year of Bookkeeping'**
  String get userProfileJourneyOneYear;

  /// No description provided for @userProfileJourneyHalfYear.
  ///
  /// In en, this message translates to:
  /// **'Six Months Strong'**
  String get userProfileJourneyHalfYear;

  /// No description provided for @userProfileJourneyThreeMonths.
  ///
  /// In en, this message translates to:
  /// **'Three Months In'**
  String get userProfileJourneyThreeMonths;

  /// No description provided for @userProfileJourneyOneMonth.
  ///
  /// In en, this message translates to:
  /// **'One Month Milestone'**
  String get userProfileJourneyOneMonth;

  /// No description provided for @userProfileJourneyOneWeek.
  ///
  /// In en, this message translates to:
  /// **'First Week Done'**
  String get userProfileJourneyOneWeek;

  /// No description provided for @userProfileJourneyStart.
  ///
  /// In en, this message translates to:
  /// **'Starting the Journey'**
  String get userProfileJourneyStart;

  /// No description provided for @userProfileDailyAverage.
  ///
  /// In en, this message translates to:
  /// **'Daily Average'**
  String get userProfileDailyAverage;

  /// No description provided for @sharePosterSave.
  ///
  /// In en, this message translates to:
  /// **'Save to Gallery'**
  String get sharePosterSave;

  /// No description provided for @sharePosterShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get sharePosterShare;

  /// No description provided for @sharePosterHideIncome.
  ///
  /// In en, this message translates to:
  /// **'Hide Income'**
  String get sharePosterHideIncome;

  /// No description provided for @sharePosterShowIncome.
  ///
  /// In en, this message translates to:
  /// **'Show Income'**
  String get sharePosterShowIncome;

  /// No description provided for @sharePosterSaveSuccess.
  ///
  /// In en, this message translates to:
  /// **'Saved to gallery'**
  String get sharePosterSaveSuccess;

  /// No description provided for @shareGuidanceCopyText.
  ///
  /// In en, this message translates to:
  /// **'Track my expenses with BeeCount - open source, free & ad-free! 🐝 Download: https://github.com/TNT-Likely/BeeCount'**
  String get shareGuidanceCopyText;

  /// No description provided for @shareGuidanceCopied.
  ///
  /// In en, this message translates to:
  /// **'Text copied'**
  String get shareGuidanceCopied;

  /// No description provided for @sharePosterSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save'**
  String get sharePosterSaveFailed;

  /// No description provided for @sharePosterPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Gallery permission denied, please enable in settings'**
  String get sharePosterPermissionDenied;

  /// No description provided for @sharePosterGenerating.
  ///
  /// In en, this message translates to:
  /// **'Generating...'**
  String get sharePosterGenerating;

  /// No description provided for @sharePosterGenerateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to generate poster, please try again'**
  String get sharePosterGenerateFailed;

  /// No description provided for @sharePosterNoLedger.
  ///
  /// In en, this message translates to:
  /// **'Please select a ledger first'**
  String get sharePosterNoLedger;

  /// No description provided for @sharePosterYearTitle.
  ///
  /// In en, this message translates to:
  /// **'My Annual Bookkeeping Report'**
  String get sharePosterYearTitle;

  /// No description provided for @sharePosterYearSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Record life with data, plan future with reason'**
  String get sharePosterYearSubtitle;

  /// No description provided for @sharePosterMonthTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly Bill Report'**
  String get sharePosterMonthTitle;

  /// No description provided for @sharePosterMonthSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Budget Wisely, Spend Rationally'**
  String get sharePosterMonthSubtitle;

  /// No description provided for @sharePosterLedgerTitle.
  ///
  /// In en, this message translates to:
  /// **'Ledger Statistics Report'**
  String get sharePosterLedgerTitle;

  /// No description provided for @sharePosterRecordDays.
  ///
  /// In en, this message translates to:
  /// **'Record Days'**
  String get sharePosterRecordDays;

  /// No description provided for @sharePosterRecordCount.
  ///
  /// In en, this message translates to:
  /// **'Record Count'**
  String get sharePosterRecordCount;

  /// No description provided for @sharePosterTotalExpense.
  ///
  /// In en, this message translates to:
  /// **'Total Expense'**
  String get sharePosterTotalExpense;

  /// No description provided for @sharePosterTotalIncome.
  ///
  /// In en, this message translates to:
  /// **'Total Income'**
  String get sharePosterTotalIncome;

  /// No description provided for @sharePosterYearBalance.
  ///
  /// In en, this message translates to:
  /// **'Annual Balance'**
  String get sharePosterYearBalance;

  /// No description provided for @sharePosterYearDeficit.
  ///
  /// In en, this message translates to:
  /// **'Annual Deficit'**
  String get sharePosterYearDeficit;

  /// No description provided for @sharePosterMonthBalance.
  ///
  /// In en, this message translates to:
  /// **'Monthly Balance'**
  String get sharePosterMonthBalance;

  /// No description provided for @sharePosterBalance.
  ///
  /// In en, this message translates to:
  /// **'Total Balance'**
  String get sharePosterBalance;

  /// No description provided for @sharePosterAvgMonthlyExpense.
  ///
  /// In en, this message translates to:
  /// **'Avg. Monthly Expense'**
  String get sharePosterAvgMonthlyExpense;

  /// No description provided for @sharePosterAvgMonthlyIncome.
  ///
  /// In en, this message translates to:
  /// **'Avg. Monthly Income'**
  String get sharePosterAvgMonthlyIncome;

  /// No description provided for @sharePosterAvgDailyExpense.
  ///
  /// In en, this message translates to:
  /// **'Avg. Daily Expense'**
  String get sharePosterAvgDailyExpense;

  /// No description provided for @sharePosterMaxExpenseMonth.
  ///
  /// In en, this message translates to:
  /// **'Highest Expense Month'**
  String get sharePosterMaxExpenseMonth;

  /// No description provided for @sharePosterTopExpense.
  ///
  /// In en, this message translates to:
  /// **'TOP 3 Expenses'**
  String get sharePosterTopExpense;

  /// No description provided for @sharePosterCompareLastMonth.
  ///
  /// In en, this message translates to:
  /// **'vs Last Month'**
  String get sharePosterCompareLastMonth;

  /// No description provided for @sharePosterIncreaseRate.
  ///
  /// In en, this message translates to:
  /// **'Increase'**
  String get sharePosterIncreaseRate;

  /// No description provided for @sharePosterDecreaseRate.
  ///
  /// In en, this message translates to:
  /// **'Decrease'**
  String get sharePosterDecreaseRate;

  /// No description provided for @sharePosterSavedMoneyTitle.
  ///
  /// In en, this message translates to:
  /// **'Congrats! You saved this month'**
  String get sharePosterSavedMoneyTitle;

  /// No description provided for @sharePosterLedgerName.
  ///
  /// In en, this message translates to:
  /// **'Ledger Name'**
  String get sharePosterLedgerName;

  /// No description provided for @sharePosterUnitDay.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get sharePosterUnitDay;

  /// No description provided for @sharePosterUnitCount.
  ///
  /// In en, this message translates to:
  /// **''**
  String get sharePosterUnitCount;

  /// No description provided for @sharePosterUnitYuan.
  ///
  /// In en, this message translates to:
  /// **''**
  String get sharePosterUnitYuan;

  /// No description provided for @userProfilePosterStartDate.
  ///
  /// In en, this message translates to:
  /// **'Bookkeeping since {date}'**
  String userProfilePosterStartDate(String date);

  /// No description provided for @userProfilePosterRecordDays.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get userProfilePosterRecordDays;

  /// No description provided for @userProfilePosterDaysUnit.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get userProfilePosterDaysUnit;

  /// No description provided for @userProfilePosterRecordCount.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get userProfilePosterRecordCount;

  /// No description provided for @userProfilePosterCountUnit.
  ///
  /// In en, this message translates to:
  /// **''**
  String get userProfilePosterCountUnit;

  /// No description provided for @userProfilePosterLedgerCount.
  ///
  /// In en, this message translates to:
  /// **'Ledgers'**
  String get userProfilePosterLedgerCount;

  /// No description provided for @userProfilePosterLedgerUnit.
  ///
  /// In en, this message translates to:
  /// **''**
  String get userProfilePosterLedgerUnit;

  /// No description provided for @mineDaysCount.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get mineDaysCount;

  /// No description provided for @mineTotalRecords.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get mineTotalRecords;

  /// No description provided for @mineCurrentBalance.
  ///
  /// In en, this message translates to:
  /// **'Ledger balance'**
  String get mineCurrentBalance;

  /// No description provided for @mineCloudService.
  ///
  /// In en, this message translates to:
  /// **'Cloud Service'**
  String get mineCloudService;

  /// No description provided for @mineCloudServiceLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get mineCloudServiceLoading;

  /// No description provided for @mineCloudServiceOffline.
  ///
  /// In en, this message translates to:
  /// **'Default Mode (Offline)'**
  String get mineCloudServiceOffline;

  /// No description provided for @mineCloudServiceCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom Supabase'**
  String get mineCloudServiceCustom;

  /// No description provided for @mineCloudServiceWebDAV.
  ///
  /// In en, this message translates to:
  /// **'Custom Cloud Service (WebDAV)'**
  String get mineCloudServiceWebDAV;

  /// No description provided for @mineSyncTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get mineSyncTitle;

  /// No description provided for @mineSyncNotLoggedIn.
  ///
  /// In en, this message translates to:
  /// **'Not logged in'**
  String get mineSyncNotLoggedIn;

  /// No description provided for @mineSyncNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Cloud not configured'**
  String get mineSyncNotConfigured;

  /// No description provided for @mineSyncNoRemote.
  ///
  /// In en, this message translates to:
  /// **'No cloud data'**
  String get mineSyncNoRemote;

  /// No description provided for @mineSyncInSync.
  ///
  /// In en, this message translates to:
  /// **'Synced (local {count} records)'**
  String mineSyncInSync(Object count);

  /// No description provided for @mineSyncInSyncSimple.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get mineSyncInSyncSimple;

  /// No description provided for @mineSyncLocalNewer.
  ///
  /// In en, this message translates to:
  /// **'Local updated ({count} records, upload recommended)'**
  String mineSyncLocalNewer(Object count);

  /// No description provided for @mineSyncLocalNewerSimple.
  ///
  /// In en, this message translates to:
  /// **'Local updated'**
  String get mineSyncLocalNewerSimple;

  /// No description provided for @mineSyncCloudNewer.
  ///
  /// In en, this message translates to:
  /// **'Cloud updated (download to sync)'**
  String get mineSyncCloudNewer;

  /// No description provided for @mineSyncCloudNewerSimple.
  ///
  /// In en, this message translates to:
  /// **'Cloud updated'**
  String get mineSyncCloudNewerSimple;

  /// No description provided for @mineSyncDifferent.
  ///
  /// In en, this message translates to:
  /// **'Local and cloud differ, download to compare'**
  String get mineSyncDifferent;

  /// No description provided for @mineSyncError.
  ///
  /// In en, this message translates to:
  /// **'Failed to get status'**
  String get mineSyncError;

  /// No description provided for @mineSyncDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync Status Details'**
  String get mineSyncDetailTitle;

  /// No description provided for @mineSyncLocalRecords.
  ///
  /// In en, this message translates to:
  /// **'Local records: {count}'**
  String mineSyncLocalRecords(Object count);

  /// No description provided for @mineSyncCloudRecords.
  ///
  /// In en, this message translates to:
  /// **'Cloud records: {count}'**
  String mineSyncCloudRecords(Object count);

  /// No description provided for @mineSyncCloudLatest.
  ///
  /// In en, this message translates to:
  /// **'Cloud latest record time: {time}'**
  String mineSyncCloudLatest(Object time);

  /// No description provided for @mineSyncLocalFingerprint.
  ///
  /// In en, this message translates to:
  /// **'Local fingerprint: {fingerprint}'**
  String mineSyncLocalFingerprint(Object fingerprint);

  /// No description provided for @mineSyncCloudFingerprint.
  ///
  /// In en, this message translates to:
  /// **'Cloud fingerprint: {fingerprint}'**
  String mineSyncCloudFingerprint(Object fingerprint);

  /// No description provided for @mineSyncMessage.
  ///
  /// In en, this message translates to:
  /// **'Message: {message}'**
  String mineSyncMessage(Object message);

  /// No description provided for @mineUploadTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get mineUploadTitle;

  /// No description provided for @mineUploadNeedLogin.
  ///
  /// In en, this message translates to:
  /// **'Login required'**
  String get mineUploadNeedLogin;

  /// No description provided for @mineUploadNeedCloudService.
  ///
  /// In en, this message translates to:
  /// **'Available in cloud service mode only'**
  String get mineUploadNeedCloudService;

  /// No description provided for @mineUploadInProgress.
  ///
  /// In en, this message translates to:
  /// **'Uploading...'**
  String get mineUploadInProgress;

  /// No description provided for @mineUploadRefreshing.
  ///
  /// In en, this message translates to:
  /// **'Refreshing...'**
  String get mineUploadRefreshing;

  /// No description provided for @mineUploadSynced.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get mineUploadSynced;

  /// No description provided for @mineUploadSuccess.
  ///
  /// In en, this message translates to:
  /// **'Uploaded'**
  String get mineUploadSuccess;

  /// No description provided for @mineUploadSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Current ledger synced to cloud'**
  String get mineUploadSuccessMessage;

  /// No description provided for @mineDownloadTitle.
  ///
  /// In en, this message translates to:
  /// **'Download & Sync'**
  String get mineDownloadTitle;

  /// No description provided for @mineDownloadNeedCloudService.
  ///
  /// In en, this message translates to:
  /// **'Available in cloud service mode only'**
  String get mineDownloadNeedCloudService;

  /// No description provided for @mineDownloadComplete.
  ///
  /// In en, this message translates to:
  /// **'Sync Complete'**
  String get mineDownloadComplete;

  /// No description provided for @mineDownloadResult.
  ///
  /// In en, this message translates to:
  /// **'New transactions: {inserted}'**
  String mineDownloadResult(Object inserted);

  /// No description provided for @mineLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get mineLoginTitle;

  /// No description provided for @mineLoginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Only needed for sync'**
  String get mineLoginSubtitle;

  /// No description provided for @cloudReloginTitle.
  ///
  /// In en, this message translates to:
  /// **'Re-login'**
  String get cloudReloginTitle;

  /// No description provided for @cloudReloginSuccess.
  ///
  /// In en, this message translates to:
  /// **'Re-logged in'**
  String get cloudReloginSuccess;

  /// No description provided for @cloudReloginFailed.
  ///
  /// In en, this message translates to:
  /// **'Re-login failed'**
  String get cloudReloginFailed;

  /// No description provided for @mineLoggedInEmail.
  ///
  /// In en, this message translates to:
  /// **'Logged in'**
  String get mineLoggedInEmail;

  /// No description provided for @mineLogoutSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap to logout'**
  String get mineLogoutSubtitle;

  /// No description provided for @mineLogoutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get mineLogoutConfirmTitle;

  /// No description provided for @mineLogoutConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout?\nYou won\'t be able to use cloud sync after logout.'**
  String get mineLogoutConfirmMessage;

  /// No description provided for @mineLogoutButton.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get mineLogoutButton;

  /// No description provided for @mineAutoSyncTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto sync ledger'**
  String get mineAutoSyncTitle;

  /// No description provided for @mineAutoSyncSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Auto upload to cloud after recording'**
  String get mineAutoSyncSubtitle;

  /// No description provided for @mineAutoSyncNeedLogin.
  ///
  /// In en, this message translates to:
  /// **'Login required to enable'**
  String get mineAutoSyncNeedLogin;

  /// No description provided for @mineImportProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Importing in background...'**
  String get mineImportProgressTitle;

  /// No description provided for @mineImportProgressSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Progress: {done}/{total}, Success {ok}, Failed {fail}'**
  String mineImportProgressSubtitle(Object done, Object fail, Object ok, Object total);

  /// No description provided for @mineImportCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Import complete'**
  String get mineImportCompleteTitle;

  /// No description provided for @mineCategoryManagement.
  ///
  /// In en, this message translates to:
  /// **'Category Management'**
  String get mineCategoryManagement;

  /// No description provided for @mineCategoryManagementSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Edit custom categories'**
  String get mineCategoryManagementSubtitle;

  /// No description provided for @mineCategoryMigration.
  ///
  /// In en, this message translates to:
  /// **'Category Migration'**
  String get mineCategoryMigration;

  /// No description provided for @mineCategoryMigrationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Migrate category data to other categories'**
  String get mineCategoryMigrationSubtitle;

  /// No description provided for @mineRecurringTransactions.
  ///
  /// In en, this message translates to:
  /// **'Recurring Bills'**
  String get mineRecurringTransactions;

  /// No description provided for @mineRecurringTransactionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage recurring bills'**
  String get mineRecurringTransactionsSubtitle;

  /// No description provided for @mineReminderSettings.
  ///
  /// In en, this message translates to:
  /// **'Reminder Settings'**
  String get mineReminderSettings;

  /// No description provided for @mineReminderSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Set daily recording reminders'**
  String get mineReminderSettingsSubtitle;

  /// No description provided for @minePersonalize.
  ///
  /// In en, this message translates to:
  /// **'Personalization'**
  String get minePersonalize;

  /// No description provided for @mineDisplayScale.
  ///
  /// In en, this message translates to:
  /// **'Display Scale'**
  String get mineDisplayScale;

  /// No description provided for @mineDisplayScaleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Adjust text and UI element sizes'**
  String get mineDisplayScaleSubtitle;

  /// No description provided for @mineCheckUpdate.
  ///
  /// In en, this message translates to:
  /// **'Check Update'**
  String get mineCheckUpdate;

  /// No description provided for @mineCheckUpdateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Checking for latest version'**
  String get mineCheckUpdateSubtitle;

  /// No description provided for @mineUpdateDownload.
  ///
  /// In en, this message translates to:
  /// **'Download Update'**
  String get mineUpdateDownload;

  /// No description provided for @mineFeedback.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get mineFeedback;

  /// No description provided for @mineFeedbackSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Report issues or suggestions'**
  String get mineFeedbackSubtitle;

  /// No description provided for @feedbackChooseType.
  ///
  /// In en, this message translates to:
  /// **'Choose a feedback type'**
  String get feedbackChooseType;

  /// No description provided for @feedbackBug.
  ///
  /// In en, this message translates to:
  /// **'Bug report'**
  String get feedbackBug;

  /// No description provided for @feedbackQuestion.
  ///
  /// In en, this message translates to:
  /// **'Usage question'**
  String get feedbackQuestion;

  /// No description provided for @feedbackFeature.
  ///
  /// In en, this message translates to:
  /// **'Feature request'**
  String get feedbackFeature;

  /// No description provided for @feedbackBugHint.
  ///
  /// In en, this message translates to:
  /// **'Report a crash, error, or unexpected result'**
  String get feedbackBugHint;

  /// No description provided for @feedbackQuestionHint.
  ///
  /// In en, this message translates to:
  /// **'Ask how to use an existing feature'**
  String get feedbackQuestionHint;

  /// No description provided for @feedbackFeatureHint.
  ///
  /// In en, this message translates to:
  /// **'Suggest a new feature or an improvement'**
  String get feedbackFeatureHint;

  /// No description provided for @mineHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get mineHelp;

  /// No description provided for @helpCenterOpenInBrowser.
  ///
  /// In en, this message translates to:
  /// **'Open in browser'**
  String get helpCenterOpenInBrowser;

  /// No description provided for @helpCenterLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load. Please check your network.'**
  String get helpCenterLoadFailed;

  /// No description provided for @helpCenterRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get helpCenterRetry;

  /// No description provided for @mineHelpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View documentation and FAQ'**
  String get mineHelpSubtitle;

  /// No description provided for @mineSupportAuthor.
  ///
  /// In en, this message translates to:
  /// **'Star the Project ⭐️'**
  String get mineSupportAuthor;

  /// No description provided for @mineSupportAuthorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Open source, {count} stars'**
  String mineSupportAuthorSubtitle(String count);

  /// No description provided for @githubStarGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'How to Star the Project'**
  String get githubStarGuideTitle;

  /// No description provided for @githubStarGuideContent.
  ///
  /// In en, this message translates to:
  /// **'After tapping the button below to open GitHub, tap the area marked in the image to complete the Star'**
  String get githubStarGuideContent;

  /// No description provided for @githubStarGuideButton.
  ///
  /// In en, this message translates to:
  /// **'Go to GitHub'**
  String get githubStarGuideButton;

  /// No description provided for @categoryEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Category'**
  String get categoryEditTitle;

  /// No description provided for @categoryNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New Category'**
  String get categoryNewTitle;

  /// No description provided for @categoryDetailTooltip.
  ///
  /// In en, this message translates to:
  /// **'Category Details'**
  String get categoryDetailTooltip;

  /// No description provided for @categoryMigrationTooltip.
  ///
  /// In en, this message translates to:
  /// **'Category Migration'**
  String get categoryMigrationTooltip;

  /// No description provided for @categoryMigrationTitle.
  ///
  /// In en, this message translates to:
  /// **'Category Migration'**
  String get categoryMigrationTitle;

  /// No description provided for @categoryMigrationDescription.
  ///
  /// In en, this message translates to:
  /// **'Category Migration Instructions'**
  String get categoryMigrationDescription;

  /// No description provided for @categoryMigrationDescriptionContent.
  ///
  /// In en, this message translates to:
  /// **'• Move direct entries from all personal ledgers.\n• Subcategories and their entries stay in place.\n• Review the counts by ledger. This cannot be undone.'**
  String get categoryMigrationDescriptionContent;

  /// No description provided for @categoryMigrationTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Select Type'**
  String get categoryMigrationTypeLabel;

  /// No description provided for @categoryMigrationFromLabel.
  ///
  /// In en, this message translates to:
  /// **'From Category'**
  String get categoryMigrationFromLabel;

  /// No description provided for @categoryMigrationFromHint.
  ///
  /// In en, this message translates to:
  /// **'Select category to migrate from'**
  String get categoryMigrationFromHint;

  /// No description provided for @categoryMigrationToLabel.
  ///
  /// In en, this message translates to:
  /// **'To Category'**
  String get categoryMigrationToLabel;

  /// No description provided for @categoryMigrationToHint.
  ///
  /// In en, this message translates to:
  /// **'Select target category'**
  String get categoryMigrationToHint;

  /// No description provided for @categoryMigrationToHintFirst.
  ///
  /// In en, this message translates to:
  /// **'Please select source category first'**
  String get categoryMigrationToHintFirst;

  /// No description provided for @categoryMigrationStartButton.
  ///
  /// In en, this message translates to:
  /// **'Start Migration'**
  String get categoryMigrationStartButton;

  /// No description provided for @categoryMigrationCannotTitle.
  ///
  /// In en, this message translates to:
  /// **'Cannot Migrate'**
  String get categoryMigrationCannotTitle;

  /// No description provided for @categoryMigrationCannotMessage.
  ///
  /// In en, this message translates to:
  /// **'Selected categories cannot be migrated, please check category status.'**
  String get categoryMigrationCannotMessage;

  /// No description provided for @categoryExpenseType.
  ///
  /// In en, this message translates to:
  /// **'Expense Category'**
  String get categoryExpenseType;

  /// No description provided for @categoryIncomeType.
  ///
  /// In en, this message translates to:
  /// **'Income Category'**
  String get categoryIncomeType;

  /// No description provided for @categoryDefaultTitle.
  ///
  /// In en, this message translates to:
  /// **'Default Category'**
  String get categoryDefaultTitle;

  /// No description provided for @categoryNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Category Name'**
  String get categoryNameLabel;

  /// No description provided for @categoryNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter category name'**
  String get categoryNameHint;

  /// No description provided for @categoryNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter category name'**
  String get categoryNameRequired;

  /// No description provided for @categoryNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Category name cannot exceed 10 characters'**
  String get categoryNameTooLong;

  /// No description provided for @categoryNameDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Category name already exists'**
  String get categoryNameDuplicate;

  /// No description provided for @categoryIconLabel.
  ///
  /// In en, this message translates to:
  /// **'Category Icon'**
  String get categoryIconLabel;

  /// No description provided for @categoryCustomIconTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom Icon'**
  String get categoryCustomIconTitle;

  /// No description provided for @categoryCustomIconTapToSelect.
  ///
  /// In en, this message translates to:
  /// **'Tap to select image'**
  String get categoryCustomIconTapToSelect;

  /// No description provided for @categoryCustomIconTapToChange.
  ///
  /// In en, this message translates to:
  /// **'Tap to change image'**
  String get categoryCustomIconTapToChange;

  /// No description provided for @categoryCustomIconError.
  ///
  /// In en, this message translates to:
  /// **'Error selecting image'**
  String get categoryCustomIconError;

  /// No description provided for @categoryCustomIconRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select a custom icon image'**
  String get categoryCustomIconRequired;

  /// No description provided for @categoryCustomIconCrop.
  ///
  /// In en, this message translates to:
  /// **'Crop Icon'**
  String get categoryCustomIconCrop;

  /// No description provided for @categoryDangerousOperations.
  ///
  /// In en, this message translates to:
  /// **'Dangerous Operations'**
  String get categoryDangerousOperations;

  /// No description provided for @categoryDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Category'**
  String get categoryDeleteTitle;

  /// No description provided for @categoryDeleteSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Cannot be recovered after deletion'**
  String get categoryDeleteSubtitle;

  /// No description provided for @categorySaveError.
  ///
  /// In en, this message translates to:
  /// **'Save failed'**
  String get categorySaveError;

  /// No description provided for @categoryUpdated.
  ///
  /// In en, this message translates to:
  /// **'Category \"{name}\" updated'**
  String categoryUpdated(Object name);

  /// No description provided for @categoryCreated.
  ///
  /// In en, this message translates to:
  /// **'Category \"{name}\" created'**
  String categoryCreated(Object name);

  /// No description provided for @categoryCannotDelete.
  ///
  /// In en, this message translates to:
  /// **'Cannot delete'**
  String get categoryCannotDelete;

  /// No description provided for @categoryCannotDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'This category has {count} transaction records. Please handle them first.'**
  String categoryCannotDeleteMessage(int count);

  /// No description provided for @categoryShare.
  ///
  /// In en, this message translates to:
  /// **'Share Categories'**
  String get categoryShare;

  /// No description provided for @categoryImport.
  ///
  /// In en, this message translates to:
  /// **'Import Categories'**
  String get categoryImport;

  /// No description provided for @categoryClearUnused.
  ///
  /// In en, this message translates to:
  /// **'Review unused categories'**
  String get categoryClearUnused;

  /// No description provided for @categoryClearUnusedTitle.
  ///
  /// In en, this message translates to:
  /// **'Review unused categories'**
  String get categoryClearUnusedTitle;

  /// No description provided for @categoryClearUnusedMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete {count} unused categories? This action cannot be undone.'**
  String categoryClearUnusedMessage(int count);

  /// No description provided for @categoryClearUnusedListTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories to be deleted:'**
  String get categoryClearUnusedListTitle;

  /// No description provided for @categoryClearUnusedEmpty.
  ///
  /// In en, this message translates to:
  /// **'No unused categories'**
  String get categoryClearUnusedEmpty;

  /// No description provided for @categoryClearUnusedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Deleted {count} categories'**
  String categoryClearUnusedSuccess(int count);

  /// No description provided for @categoryClearUnusedFailed.
  ///
  /// In en, this message translates to:
  /// **'Clear failed'**
  String get categoryClearUnusedFailed;

  /// No description provided for @categoryShareScopeTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Scope'**
  String get categoryShareScopeTitle;

  /// No description provided for @categoryShareScopeExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense categories only'**
  String get categoryShareScopeExpense;

  /// No description provided for @categoryShareScopeIncome.
  ///
  /// In en, this message translates to:
  /// **'Income categories only'**
  String get categoryShareScopeIncome;

  /// No description provided for @categoryShareScopeAll.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get categoryShareScopeAll;

  /// No description provided for @categoryShareSuccess.
  ///
  /// In en, this message translates to:
  /// **'Saved to {path}'**
  String categoryShareSuccess(Object path);

  /// No description provided for @categoryShareSubject.
  ///
  /// In en, this message translates to:
  /// **'BeeCount Category Configuration'**
  String get categoryShareSubject;

  /// No description provided for @categoryShareFailed.
  ///
  /// In en, this message translates to:
  /// **'Share failed'**
  String get categoryShareFailed;

  /// No description provided for @categoryImportInvalidFile.
  ///
  /// In en, this message translates to:
  /// **'Please select a category package file (.zip)'**
  String get categoryImportInvalidFile;

  /// No description provided for @categoryImportModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Import Mode'**
  String get categoryImportModeTitle;

  /// No description provided for @categoryImportModeMerge.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get categoryImportModeMerge;

  /// No description provided for @categoryImportModeMergeDesc.
  ///
  /// In en, this message translates to:
  /// **'Keep existing, add new ones'**
  String get categoryImportModeMergeDesc;

  /// No description provided for @categoryImportModeOverwrite.
  ///
  /// In en, this message translates to:
  /// **'Overwrite'**
  String get categoryImportModeOverwrite;

  /// No description provided for @categoryImportModeOverwriteDesc.
  ///
  /// In en, this message translates to:
  /// **'Review and remove unused categories for the types in this file'**
  String get categoryImportModeOverwriteDesc;

  /// No description provided for @categoryImportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Import successful'**
  String get categoryImportSuccess;

  /// No description provided for @categoryImportSuccessDetail.
  ///
  /// In en, this message translates to:
  /// **'Imported {imported} categories, skipped {skipped}, imported {icons} icons'**
  String categoryImportSuccessDetail(int imported, int skipped, int icons);

  /// No description provided for @categoryImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Import failed'**
  String get categoryImportFailed;

  /// No description provided for @categoryDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Category'**
  String get categoryDeleteConfirmTitle;

  /// No description provided for @categoryDeleteConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete category \"{name}\"? This action cannot be undone.'**
  String categoryDeleteConfirmMessage(Object name);

  /// No description provided for @categoryDeleteError.
  ///
  /// In en, this message translates to:
  /// **'Delete failed'**
  String get categoryDeleteError;

  /// No description provided for @categoryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Category \"{name}\" deleted'**
  String categoryDeleted(Object name);

  /// No description provided for @categoryManageChildren.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get categoryManageChildren;

  /// No description provided for @categorySubCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Subcategory'**
  String get categorySubCategoryTitle;

  /// No description provided for @categorySubCategoryDescriptionEnabled.
  ///
  /// In en, this message translates to:
  /// **'This category belongs to a parent category'**
  String get categorySubCategoryDescriptionEnabled;

  /// No description provided for @categorySubCategoryDescriptionDisabled.
  ///
  /// In en, this message translates to:
  /// **'This is an independent top-level category'**
  String get categorySubCategoryDescriptionDisabled;

  /// No description provided for @categoryParentCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Parent Category'**
  String get categoryParentCategoryTitle;

  /// No description provided for @categoryParentCategoryHint.
  ///
  /// In en, this message translates to:
  /// **'Please select parent category'**
  String get categoryParentCategoryHint;

  /// No description provided for @categorySelectParentTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Parent Category'**
  String get categorySelectParentTitle;

  /// No description provided for @categorySubCategoryCreated.
  ///
  /// In en, this message translates to:
  /// **'Subcategory added: {name}'**
  String categorySubCategoryCreated(Object name);

  /// No description provided for @categoryParentRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select parent category'**
  String get categoryParentRequired;

  /// No description provided for @categoryParentRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get categoryParentRequiredTitle;

  /// No description provided for @categoryExpenseList.
  ///
  /// In en, this message translates to:
  /// **'Dining-Transport-Shopping-Entertainment-Home-Family-Communication-Utilities-Housing-Medical-Education-Pets-Sports-Digital-Travel-Alcohol & Tobacco-Baby Care-Beauty-Repair-Social-Learning-Car-Taxi-Subway-Delivery-Property-Parking-Donation-Give Gift-Tax-Beverage-Clothing-Snacks-Send Red Packet-Fruit-Game-Book-Lover-Decoration-Daily Goods-Lottery-Stock-Social Security-Express-Work'**
  String get categoryExpenseList;

  /// No description provided for @categoryIncomeList.
  ///
  /// In en, this message translates to:
  /// **'Salary-Investment-Receive Red Packet-Bonus-Reimbursement-Part time-Receive Gift-Interest-Refund-Investment Income-Second hand-Social Benefit-Tax Refund-Provident Fund'**
  String get categoryIncomeList;

  /// No description provided for @categoryExpenseDining.
  ///
  /// In en, this message translates to:
  /// **'Dining-Breakfast-Lunch-Dinner-Meituan Delivery-Ele.me Delivery-JD Delivery-Restaurant-Food'**
  String get categoryExpenseDining;

  /// No description provided for @categoryExpenseSnacks.
  ///
  /// In en, this message translates to:
  /// **'Snacks-Cookies-Chips-Candy-Chocolate-Nuts'**
  String get categoryExpenseSnacks;

  /// No description provided for @categoryExpenseFruit.
  ///
  /// In en, this message translates to:
  /// **'Fruit-Apple-Banana-Orange-Grape-Watermelon-Other Fruits'**
  String get categoryExpenseFruit;

  /// No description provided for @categoryExpenseBeverage.
  ///
  /// In en, this message translates to:
  /// **'Beverage-Milk Tea-Coffee-Juice-Soda-Mineral Water'**
  String get categoryExpenseBeverage;

  /// No description provided for @categoryExpensePastry.
  ///
  /// In en, this message translates to:
  /// **'Pastry-Cake-Bread-Dessert-Baked Goods'**
  String get categoryExpensePastry;

  /// No description provided for @categoryExpenseCooking.
  ///
  /// In en, this message translates to:
  /// **'Cooking Ingredients-Vegetables-Meat-Seafood-Seasoning-Grain & Oil'**
  String get categoryExpenseCooking;

  /// No description provided for @categoryExpenseShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping-Clothing-Shoes & Hats-Bags-Accessories-Daily Necessities'**
  String get categoryExpenseShopping;

  /// No description provided for @categoryExpensePets.
  ///
  /// In en, this message translates to:
  /// **'Pets-Pet Food-Pet Supplies-Pet Medical-Pet Grooming'**
  String get categoryExpensePets;

  /// No description provided for @categoryExpenseTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport-Subway-Bus-Taxi-Ride hailing-Parking Fee-Fuel'**
  String get categoryExpenseTransport;

  /// No description provided for @categoryExpenseCar.
  ///
  /// In en, this message translates to:
  /// **'Car-Car Maintenance-Car Repair-Car Insurance-Car Wash-Traffic Fine'**
  String get categoryExpenseCar;

  /// No description provided for @categoryExpenseClothing.
  ///
  /// In en, this message translates to:
  /// **'Apparel-Top-Pants-Dress-Shoes-Apparel Accessories'**
  String get categoryExpenseClothing;

  /// No description provided for @categoryExpenseDailyGoods.
  ///
  /// In en, this message translates to:
  /// **'Daily Goods-Personal Care-Paper Products-Cleaning Supplies-Kitchen Supplies'**
  String get categoryExpenseDailyGoods;

  /// No description provided for @categoryExpenseEducation.
  ///
  /// In en, this message translates to:
  /// **'Education-Tuition-Training Fee-Books-Stationery-Office Supplies'**
  String get categoryExpenseEducation;

  /// No description provided for @categoryExpenseInvestLoss.
  ///
  /// In en, this message translates to:
  /// **'Investment Loss-Stock Loss-Fund Loss-Other Investment Loss'**
  String get categoryExpenseInvestLoss;

  /// No description provided for @categoryExpenseEntertainment.
  ///
  /// In en, this message translates to:
  /// **'Entertainment-Movie-KTV-Amusement Park-Bar-Other Entertainment'**
  String get categoryExpenseEntertainment;

  /// No description provided for @categoryExpenseGame.
  ///
  /// In en, this message translates to:
  /// **'Game-Game Top up-Game Equipment-Game Membership'**
  String get categoryExpenseGame;

  /// No description provided for @categoryExpenseHealthProducts.
  ///
  /// In en, this message translates to:
  /// **'Health Products-Vitamins-Health Food-Nutritional Supplements'**
  String get categoryExpenseHealthProducts;

  /// No description provided for @categoryExpenseSubscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription-Video Membership-Music Membership-Cloud Storage-Other Subscription'**
  String get categoryExpenseSubscription;

  /// No description provided for @categoryExpenseSports.
  ///
  /// In en, this message translates to:
  /// **'Sports-Gym-Sports Equipment-Sports Course-Outdoor Activity'**
  String get categoryExpenseSports;

  /// No description provided for @categoryExpenseHousing.
  ///
  /// In en, this message translates to:
  /// **'Housing-Rent-Property Fee-Mortgage-Renovation'**
  String get categoryExpenseHousing;

  /// No description provided for @categoryExpenseHome.
  ///
  /// In en, this message translates to:
  /// **'Home-Furniture-Appliances-Decorations-Bedding'**
  String get categoryExpenseHome;

  /// No description provided for @categoryExpenseBeauty.
  ///
  /// In en, this message translates to:
  /// **'Beauty-Skincare-Cosmetics-Beauty Salon-Nail Care'**
  String get categoryExpenseBeauty;

  /// No description provided for @categoryIncomeSalary.
  ///
  /// In en, this message translates to:
  /// **'Salary-Base Salary-Performance Bonus-Year end Bonus-Overtime Pay'**
  String get categoryIncomeSalary;

  /// No description provided for @categoryIncomeInvestment.
  ///
  /// In en, this message translates to:
  /// **'Investment-Fund Earnings-Stock Dividend-Wealth Management-Other Wealth Management'**
  String get categoryIncomeInvestment;

  /// No description provided for @categoryIncomeRedPacket.
  ///
  /// In en, this message translates to:
  /// **'Red Packet-Holiday Red Packet-Birthday Red Packet-Return Gift'**
  String get categoryIncomeRedPacket;

  /// No description provided for @categoryIncomeBonus.
  ///
  /// In en, this message translates to:
  /// **'Bonus-Annual Bonus-Quarterly Bonus-Project Bonus-Other Bonus'**
  String get categoryIncomeBonus;

  /// No description provided for @categoryIncomeReimbursement.
  ///
  /// In en, this message translates to:
  /// **'Reimbursement-Travel Reimbursement-Meal Reimbursement-Other Reimbursement'**
  String get categoryIncomeReimbursement;

  /// No description provided for @categoryIncomePartTime.
  ///
  /// In en, this message translates to:
  /// **'Part time-Part time Income-Side Income'**
  String get categoryIncomePartTime;

  /// No description provided for @categoryIncomeGift.
  ///
  /// In en, this message translates to:
  /// **'Gift-Wedding Gift-Birthday Gift-Other Gift'**
  String get categoryIncomeGift;

  /// No description provided for @categoryIncomeInterest.
  ///
  /// In en, this message translates to:
  /// **'Interest-Bank Interest-Other Interest'**
  String get categoryIncomeInterest;

  /// No description provided for @categoryIncomeRefund.
  ///
  /// In en, this message translates to:
  /// **'Refund-Shopping Refund-Service Refund-Other Refund'**
  String get categoryIncomeRefund;

  /// No description provided for @categoryIncomeInvestIncome.
  ///
  /// In en, this message translates to:
  /// **'Investment Income-Stock Earnings-Fund Investment-Other Investment Income'**
  String get categoryIncomeInvestIncome;

  /// No description provided for @categoryIncomeSecondHand.
  ///
  /// In en, this message translates to:
  /// **'Second hand-Idle Items-Second hand Goods'**
  String get categoryIncomeSecondHand;

  /// No description provided for @categoryIncomeSocialBenefit.
  ///
  /// In en, this message translates to:
  /// **'Social Benefit-Unemployment Insurance-Maternity Subsidy-Other Subsidy'**
  String get categoryIncomeSocialBenefit;

  /// No description provided for @categoryIncomeTaxRefund.
  ///
  /// In en, this message translates to:
  /// **'Tax Refund-Individual Tax Refund-Other Tax Refund'**
  String get categoryIncomeTaxRefund;

  /// No description provided for @categoryIncomeProvidentFund.
  ///
  /// In en, this message translates to:
  /// **'Provident Fund-Provident Fund Withdrawal-Provident Fund Interest'**
  String get categoryIncomeProvidentFund;

  /// No description provided for @personalizeTitle.
  ///
  /// In en, this message translates to:
  /// **'Theme color'**
  String get personalizeTitle;

  /// No description provided for @personalizeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick or customize the app accent color'**
  String get personalizeSubtitle;

  /// No description provided for @personalizeCustomColor.
  ///
  /// In en, this message translates to:
  /// **'Choose custom color'**
  String get personalizeCustomColor;

  /// No description provided for @personalizeCustomTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get personalizeCustomTitle;

  /// No description provided for @personalizeHue.
  ///
  /// In en, this message translates to:
  /// **'Hue ({value}°)'**
  String personalizeHue(Object value);

  /// No description provided for @personalizeSaturation.
  ///
  /// In en, this message translates to:
  /// **'Saturation ({value}%)'**
  String personalizeSaturation(Object value);

  /// No description provided for @personalizeBrightness.
  ///
  /// In en, this message translates to:
  /// **'Brightness ({value}%)'**
  String personalizeBrightness(Object value);

  /// No description provided for @personalizeSelectColor.
  ///
  /// In en, this message translates to:
  /// **'Select this color'**
  String get personalizeSelectColor;

  /// No description provided for @appearanceThemeMode.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceThemeMode;

  /// No description provided for @appearanceThemeModeSystem.
  ///
  /// In en, this message translates to:
  /// **'Follow System'**
  String get appearanceThemeModeSystem;

  /// No description provided for @appearanceThemeModeLight.
  ///
  /// In en, this message translates to:
  /// **'Light Mode'**
  String get appearanceThemeModeLight;

  /// No description provided for @appearanceThemeModeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get appearanceThemeModeDark;

  /// No description provided for @appearanceDarkModePattern.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode Header Pattern'**
  String get appearanceDarkModePattern;

  /// No description provided for @appearancePatternNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get appearancePatternNone;

  /// No description provided for @appearancePatternIcons.
  ///
  /// In en, this message translates to:
  /// **'Icon Tiling'**
  String get appearancePatternIcons;

  /// No description provided for @appearancePatternParticles.
  ///
  /// In en, this message translates to:
  /// **'Particles'**
  String get appearancePatternParticles;

  /// No description provided for @appearancePatternHoneycomb.
  ///
  /// In en, this message translates to:
  /// **'Honeycomb'**
  String get appearancePatternHoneycomb;

  /// No description provided for @appearanceAmountFormat.
  ///
  /// In en, this message translates to:
  /// **'Balance Display Format'**
  String get appearanceAmountFormat;

  /// No description provided for @appearanceAmountFormatFull.
  ///
  /// In en, this message translates to:
  /// **'Full Amount'**
  String get appearanceAmountFormatFull;

  /// No description provided for @appearanceAmountFormatFullDesc.
  ///
  /// In en, this message translates to:
  /// **'Show full amount, e.g. 123,456.78'**
  String get appearanceAmountFormatFullDesc;

  /// No description provided for @appearanceAmountFormatCompact.
  ///
  /// In en, this message translates to:
  /// **'Compact'**
  String get appearanceAmountFormatCompact;

  /// No description provided for @appearanceAmountFormatCompactDesc.
  ///
  /// In en, this message translates to:
  /// **'Abbreviate large amounts, e.g. 12.3K (only affects account balance)'**
  String get appearanceAmountFormatCompactDesc;

  /// No description provided for @appearanceSkinAnimation.
  ///
  /// In en, this message translates to:
  /// **'Skin Animation'**
  String get appearanceSkinAnimation;

  /// No description provided for @appearanceSkinAnimationDesc.
  ///
  /// In en, this message translates to:
  /// **'Turn off to freeze animated skins on a still frame and save power'**
  String get appearanceSkinAnimationDesc;

  /// No description provided for @appearanceShowTransactionTime.
  ///
  /// In en, this message translates to:
  /// **'Show Transaction Time'**
  String get appearanceShowTransactionTime;

  /// No description provided for @appearanceShowTransactionTimeDesc.
  ///
  /// In en, this message translates to:
  /// **'Display time in transaction list, allow time selection when editing'**
  String get appearanceShowTransactionTimeDesc;

  /// No description provided for @appearanceNoteDisplay.
  ///
  /// In en, this message translates to:
  /// **'Note display'**
  String get appearanceNoteDisplay;

  /// No description provided for @appearanceNoteDisplayCategory.
  ///
  /// In en, this message translates to:
  /// **'Category first'**
  String get appearanceNoteDisplayCategory;

  /// No description provided for @appearanceNoteDisplayCategoryDesc.
  ///
  /// In en, this message translates to:
  /// **'Show category, note in parentheses'**
  String get appearanceNoteDisplayCategoryDesc;

  /// No description provided for @appearanceNoteDisplayNote.
  ///
  /// In en, this message translates to:
  /// **'Note first'**
  String get appearanceNoteDisplayNote;

  /// No description provided for @appearanceNoteDisplayNoteDesc.
  ///
  /// In en, this message translates to:
  /// **'Show note when present, else category'**
  String get appearanceNoteDisplayNoteDesc;

  /// No description provided for @appearanceNoteHistory.
  ///
  /// In en, this message translates to:
  /// **'Note history'**
  String get appearanceNoteHistory;

  /// No description provided for @appearanceNoteHistoryScope.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get appearanceNoteHistoryScope;

  /// No description provided for @appearanceNoteHistoryScopeAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get appearanceNoteHistoryScopeAllCategories;

  /// No description provided for @appearanceNoteHistoryScopeCurrentCategory.
  ///
  /// In en, this message translates to:
  /// **'Current category'**
  String get appearanceNoteHistoryScopeCurrentCategory;

  /// No description provided for @appearanceNoteHistorySort.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get appearanceNoteHistorySort;

  /// No description provided for @appearanceNoteHistorySortFrequency.
  ///
  /// In en, this message translates to:
  /// **'Usage frequency'**
  String get appearanceNoteHistorySortFrequency;

  /// No description provided for @appearanceNoteHistorySortRecent.
  ///
  /// In en, this message translates to:
  /// **'Most recent'**
  String get appearanceNoteHistorySortRecent;

  /// No description provided for @appearanceNoteHistoryLimit.
  ///
  /// In en, this message translates to:
  /// **'Display limit'**
  String get appearanceNoteHistoryLimit;

  /// No description provided for @appearanceNoteHistoryLimitHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a value from 1 to 100'**
  String get appearanceNoteHistoryLimitHint;

  /// No description provided for @appearanceNoteHistoryLimitInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an integer from 1 to 100'**
  String get appearanceNoteHistoryLimitInvalid;

  /// No description provided for @appearanceColorScheme.
  ///
  /// In en, this message translates to:
  /// **'Income/Expense Color Scheme'**
  String get appearanceColorScheme;

  /// No description provided for @appearanceColorSchemeOn.
  ///
  /// In en, this message translates to:
  /// **'Red for income · Green for expense'**
  String get appearanceColorSchemeOn;

  /// No description provided for @appearanceColorSchemeOff.
  ///
  /// In en, this message translates to:
  /// **'Red for expense · Green for income'**
  String get appearanceColorSchemeOff;

  /// No description provided for @appearanceColorSchemeOnDesc.
  ///
  /// In en, this message translates to:
  /// **'Red represents income, green represents expense'**
  String get appearanceColorSchemeOnDesc;

  /// No description provided for @appearanceColorSchemeOffDesc.
  ///
  /// In en, this message translates to:
  /// **'Red represents expense, green represents income'**
  String get appearanceColorSchemeOffDesc;

  /// No description provided for @fontSettingsCurrentScale.
  ///
  /// In en, this message translates to:
  /// **'Current scale: x{scale}'**
  String fontSettingsCurrentScale(Object scale);

  /// No description provided for @fontSettingsPreview.
  ///
  /// In en, this message translates to:
  /// **'Live Preview'**
  String get fontSettingsPreview;

  /// No description provided for @fontSettingsPreviewText.
  ///
  /// In en, this message translates to:
  /// **'Spent 23.50 on lunch today, record it;\nRecorded for 45 days this month, 320 entries;\nPersistence is victory!'**
  String get fontSettingsPreviewText;

  /// No description provided for @fontSettingsCurrentLevel.
  ///
  /// In en, this message translates to:
  /// **'Current level: {level} (scale x{scale})'**
  String fontSettingsCurrentLevel(Object level, Object scale);

  /// No description provided for @fontSettingsQuickLevel.
  ///
  /// In en, this message translates to:
  /// **'Quick Levels'**
  String get fontSettingsQuickLevel;

  /// No description provided for @fontSettingsCustomAdjust.
  ///
  /// In en, this message translates to:
  /// **'Custom Adjustment'**
  String get fontSettingsCustomAdjust;

  /// No description provided for @fontSettingsDescription.
  ///
  /// In en, this message translates to:
  /// **'Note: This setting ensures consistent display at 1.0x across all devices, with device differences auto-compensated; adjust values for personalized scaling on this consistent base.'**
  String get fontSettingsDescription;

  /// No description provided for @fontSettingsExtraSmall.
  ///
  /// In en, this message translates to:
  /// **'Extra Small'**
  String get fontSettingsExtraSmall;

  /// No description provided for @fontSettingsVerySmall.
  ///
  /// In en, this message translates to:
  /// **'Very Small'**
  String get fontSettingsVerySmall;

  /// No description provided for @fontSettingsSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get fontSettingsSmall;

  /// No description provided for @fontSettingsStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get fontSettingsStandard;

  /// No description provided for @fontSettingsLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get fontSettingsLarge;

  /// No description provided for @fontSettingsBig.
  ///
  /// In en, this message translates to:
  /// **'Big'**
  String get fontSettingsBig;

  /// No description provided for @fontSettingsVeryBig.
  ///
  /// In en, this message translates to:
  /// **'Very Big'**
  String get fontSettingsVeryBig;

  /// No description provided for @fontSettingsExtraBig.
  ///
  /// In en, this message translates to:
  /// **'Extra Big'**
  String get fontSettingsExtraBig;

  /// No description provided for @fontSettingsMoreStyles.
  ///
  /// In en, this message translates to:
  /// **'More Styles'**
  String get fontSettingsMoreStyles;

  /// No description provided for @fontSettingsPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Page Title'**
  String get fontSettingsPageTitle;

  /// No description provided for @fontSettingsBlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Block Title'**
  String get fontSettingsBlockTitle;

  /// No description provided for @fontSettingsBodyExample.
  ///
  /// In en, this message translates to:
  /// **'Body Text'**
  String get fontSettingsBodyExample;

  /// No description provided for @fontSettingsLabelExample.
  ///
  /// In en, this message translates to:
  /// **'Label Text'**
  String get fontSettingsLabelExample;

  /// No description provided for @fontSettingsStrongNumber.
  ///
  /// In en, this message translates to:
  /// **'Strong Number'**
  String get fontSettingsStrongNumber;

  /// No description provided for @fontSettingsListTitle.
  ///
  /// In en, this message translates to:
  /// **'List Item Title'**
  String get fontSettingsListTitle;

  /// No description provided for @fontSettingsListSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Helper Text'**
  String get fontSettingsListSubtitle;

  /// No description provided for @fontSettingsScreenInfo.
  ///
  /// In en, this message translates to:
  /// **'Screen Adaptation Info'**
  String get fontSettingsScreenInfo;

  /// No description provided for @fontSettingsScreenDensity.
  ///
  /// In en, this message translates to:
  /// **'Screen Density'**
  String get fontSettingsScreenDensity;

  /// No description provided for @fontSettingsScreenWidth.
  ///
  /// In en, this message translates to:
  /// **'Screen Width'**
  String get fontSettingsScreenWidth;

  /// No description provided for @fontSettingsDeviceScale.
  ///
  /// In en, this message translates to:
  /// **'Device Scale'**
  String get fontSettingsDeviceScale;

  /// No description provided for @fontSettingsUserScale.
  ///
  /// In en, this message translates to:
  /// **'User Scale'**
  String get fontSettingsUserScale;

  /// No description provided for @fontSettingsFinalScale.
  ///
  /// In en, this message translates to:
  /// **'Final Scale'**
  String get fontSettingsFinalScale;

  /// No description provided for @fontSettingsBaseDevice.
  ///
  /// In en, this message translates to:
  /// **'Base Device'**
  String get fontSettingsBaseDevice;

  /// No description provided for @fontSettingsRecommendedScale.
  ///
  /// In en, this message translates to:
  /// **'Recommended Scale'**
  String get fontSettingsRecommendedScale;

  /// No description provided for @fontSettingsYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get fontSettingsYes;

  /// No description provided for @fontSettingsNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get fontSettingsNo;

  /// No description provided for @fontSettingsScaleExample.
  ///
  /// In en, this message translates to:
  /// **'This box and spacing auto-scale based on device'**
  String get fontSettingsScaleExample;

  /// No description provided for @fontSettingsPreciseAdjust.
  ///
  /// In en, this message translates to:
  /// **'Precise Adjustment'**
  String get fontSettingsPreciseAdjust;

  /// No description provided for @fontSettingsResetTo1x.
  ///
  /// In en, this message translates to:
  /// **'Reset to 1.0x'**
  String get fontSettingsResetTo1x;

  /// No description provided for @fontSettingsAdaptBase.
  ///
  /// In en, this message translates to:
  /// **'Adapt to Base'**
  String get fontSettingsAdaptBase;

  /// No description provided for @reminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Recording Reminder'**
  String get reminderTitle;

  /// No description provided for @reminderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Set daily recording reminder time'**
  String get reminderSubtitle;

  /// No description provided for @reminderDailyTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Recording Reminder'**
  String get reminderDailyTitle;

  /// No description provided for @reminderDailySubtitle.
  ///
  /// In en, this message translates to:
  /// **'When enabled, will remind you to record at specified time'**
  String get reminderDailySubtitle;

  /// No description provided for @reminderDailyBody.
  ///
  /// In en, this message translates to:
  /// **'Don\'t forget to record today\'s income and expenses 💰'**
  String get reminderDailyBody;

  /// No description provided for @reminderTimeTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminder Time'**
  String get reminderTimeTitle;

  /// No description provided for @commonSelectTime.
  ///
  /// In en, this message translates to:
  /// **'Select Time'**
  String get commonSelectTime;

  /// No description provided for @reminderTestNotification.
  ///
  /// In en, this message translates to:
  /// **'Send Test Notification'**
  String get reminderTestNotification;

  /// No description provided for @reminderTestSent.
  ///
  /// In en, this message translates to:
  /// **'Test notification sent'**
  String get reminderTestSent;

  /// No description provided for @reminderTestTitle.
  ///
  /// In en, this message translates to:
  /// **'Test Notification'**
  String get reminderTestTitle;

  /// No description provided for @reminderTestBody.
  ///
  /// In en, this message translates to:
  /// **'This is a test notification, tap to see the effect'**
  String get reminderTestBody;

  /// No description provided for @reminderCheckBattery.
  ///
  /// In en, this message translates to:
  /// **'Check Battery Optimization Status'**
  String get reminderCheckBattery;

  /// No description provided for @reminderBatteryStatus.
  ///
  /// In en, this message translates to:
  /// **'Battery Optimization Status'**
  String get reminderBatteryStatus;

  /// No description provided for @reminderManufacturer.
  ///
  /// In en, this message translates to:
  /// **'Manufacturer: {value}'**
  String reminderManufacturer(Object value);

  /// No description provided for @reminderModel.
  ///
  /// In en, this message translates to:
  /// **'Model: {value}'**
  String reminderModel(Object value);

  /// No description provided for @reminderAndroidVersion.
  ///
  /// In en, this message translates to:
  /// **'Android Version: {value}'**
  String reminderAndroidVersion(Object value);

  /// No description provided for @reminderBatteryIgnored.
  ///
  /// In en, this message translates to:
  /// **'Battery optimization: Ignored ✅'**
  String get reminderBatteryIgnored;

  /// No description provided for @reminderBatteryNotIgnored.
  ///
  /// In en, this message translates to:
  /// **'Battery optimization: Not ignored ⚠️'**
  String get reminderBatteryNotIgnored;

  /// No description provided for @reminderBatteryAdvice.
  ///
  /// In en, this message translates to:
  /// **'Recommend disabling battery optimization for proper notifications'**
  String get reminderBatteryAdvice;

  /// No description provided for @reminderCheckChannel.
  ///
  /// In en, this message translates to:
  /// **'Check Notification Channel Settings'**
  String get reminderCheckChannel;

  /// No description provided for @reminderChannelStatus.
  ///
  /// In en, this message translates to:
  /// **'Notification Channel Status'**
  String get reminderChannelStatus;

  /// No description provided for @reminderChannelEnabled.
  ///
  /// In en, this message translates to:
  /// **'Channel enabled: Yes ✅'**
  String get reminderChannelEnabled;

  /// No description provided for @reminderChannelDisabled.
  ///
  /// In en, this message translates to:
  /// **'Channel enabled: No ❌'**
  String get reminderChannelDisabled;

  /// No description provided for @reminderChannelImportance.
  ///
  /// In en, this message translates to:
  /// **'Importance: {value}'**
  String reminderChannelImportance(Object value);

  /// No description provided for @reminderChannelSoundOn.
  ///
  /// In en, this message translates to:
  /// **'Sound: On 🔊'**
  String get reminderChannelSoundOn;

  /// No description provided for @reminderChannelSoundOff.
  ///
  /// In en, this message translates to:
  /// **'Sound: Off 🔇'**
  String get reminderChannelSoundOff;

  /// No description provided for @reminderChannelVibrationOn.
  ///
  /// In en, this message translates to:
  /// **'Vibration: On 📳'**
  String get reminderChannelVibrationOn;

  /// No description provided for @reminderChannelVibrationOff.
  ///
  /// In en, this message translates to:
  /// **'Vibration: Off'**
  String get reminderChannelVibrationOff;

  /// No description provided for @reminderChannelDndBypass.
  ///
  /// In en, this message translates to:
  /// **'Do Not Disturb: Can bypass'**
  String get reminderChannelDndBypass;

  /// No description provided for @reminderChannelDndNoBypass.
  ///
  /// In en, this message translates to:
  /// **'Do Not Disturb: Cannot bypass'**
  String get reminderChannelDndNoBypass;

  /// No description provided for @reminderChannelAdvice.
  ///
  /// In en, this message translates to:
  /// **'⚠️ Recommended settings:'**
  String get reminderChannelAdvice;

  /// No description provided for @reminderChannelAdviceImportance.
  ///
  /// In en, this message translates to:
  /// **'• Importance: Urgent or High'**
  String get reminderChannelAdviceImportance;

  /// No description provided for @reminderChannelAdviceSound.
  ///
  /// In en, this message translates to:
  /// **'• Enable sound and vibration'**
  String get reminderChannelAdviceSound;

  /// No description provided for @reminderChannelAdviceBanner.
  ///
  /// In en, this message translates to:
  /// **'• Allow banner notifications'**
  String get reminderChannelAdviceBanner;

  /// No description provided for @reminderChannelAdviceXiaomi.
  ///
  /// In en, this message translates to:
  /// **'• Xiaomi phones need individual channel setup'**
  String get reminderChannelAdviceXiaomi;

  /// No description provided for @reminderChannelGood.
  ///
  /// In en, this message translates to:
  /// **'✅ Notification channel well configured'**
  String get reminderChannelGood;

  /// No description provided for @reminderOpenAppSettings.
  ///
  /// In en, this message translates to:
  /// **'Open App Settings'**
  String get reminderOpenAppSettings;

  /// No description provided for @reminderAppSettingsMessage.
  ///
  /// In en, this message translates to:
  /// **'Please allow notifications and disable battery optimization in settings'**
  String get reminderAppSettingsMessage;

  /// No description provided for @reminderDescription.
  ///
  /// In en, this message translates to:
  /// **'Tip: When recording reminder is enabled, the system will send notifications at the specified time daily to remind you to record income and expenses.'**
  String get reminderDescription;

  /// No description provided for @reminderIOSInstructions.
  ///
  /// In en, this message translates to:
  /// **'🍎 iOS notification settings:\n• Settings > Notifications > Bee Accounting\n• Enable \"Allow Notifications\"\n• Set notification style: Banner or Alert\n• Enable sound and vibration\n\n⚠️ Important Note:\n• iOS local notifications depend on app process\n• Do not force quit app from task manager\n• Notifications work when app is in background or foreground\n• Force quitting will disable notifications\n\n💡 Usage Tips:\n• Simply press Home button to exit app\n• iOS will manage background apps automatically\n• Keep app in background to receive reminders'**
  String get reminderIOSInstructions;

  /// No description provided for @reminderAndroidInstructions.
  ///
  /// In en, this message translates to:
  /// **'If notifications don\'t work properly, check:\n• App is allowed to send notifications\n• Disable battery optimization/power saving for app\n• Allow app to run in background and auto-start\n• Android 12+ needs exact alarm permission\n\n📱 Xiaomi phone special settings:\n• Settings > App Management > Bee Accounting > Notification Management\n• Tap \"Recording Reminder\" channel\n• Set importance to \"Urgent\" or \"High\"\n• Enable \"Banner notifications\", \"Sound\", \"Vibration\"\n• Security Center > App Management > Permissions > Auto-start\n\n🔒 Lock background methods:\n• Find Bee Accounting in recent tasks\n• Pull down app card to show lock icon\n• Tap lock icon to prevent cleanup'**
  String get reminderAndroidInstructions;

  /// No description provided for @categoryDetailLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Load failed'**
  String get categoryDetailLoadFailed;

  /// No description provided for @categoryDetailSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Category Summary'**
  String get categoryDetailSummaryTitle;

  /// No description provided for @categoryDetailTotalCount.
  ///
  /// In en, this message translates to:
  /// **'Total Count'**
  String get categoryDetailTotalCount;

  /// No description provided for @categoryDetailTotalAmount.
  ///
  /// In en, this message translates to:
  /// **'Total Amount'**
  String get categoryDetailTotalAmount;

  /// No description provided for @categoryDetailAverageAmount.
  ///
  /// In en, this message translates to:
  /// **'Average Amount'**
  String get categoryDetailAverageAmount;

  /// No description provided for @categoryDetailSortTitle.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get categoryDetailSortTitle;

  /// No description provided for @categoryDetailSortTimeDesc.
  ///
  /// In en, this message translates to:
  /// **'Time ↓'**
  String get categoryDetailSortTimeDesc;

  /// No description provided for @categoryDetailSortTimeAsc.
  ///
  /// In en, this message translates to:
  /// **'Time ↑'**
  String get categoryDetailSortTimeAsc;

  /// No description provided for @categoryDetailSortAmountDesc.
  ///
  /// In en, this message translates to:
  /// **'Amount ↓'**
  String get categoryDetailSortAmountDesc;

  /// No description provided for @categoryDetailSortAmountAsc.
  ///
  /// In en, this message translates to:
  /// **'Amount ↑'**
  String get categoryDetailSortAmountAsc;

  /// No description provided for @categoryDetailNoTransactions.
  ///
  /// In en, this message translates to:
  /// **'No transactions'**
  String get categoryDetailNoTransactions;

  /// No description provided for @categoryDetailNoTransactionsSubtext.
  ///
  /// In en, this message translates to:
  /// **'No transactions in this category yet'**
  String get categoryDetailNoTransactionsSubtext;

  /// No description provided for @categoryDetailDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Delete failed'**
  String get categoryDetailDeleteFailed;

  /// No description provided for @categoryMigrationConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Migration'**
  String get categoryMigrationConfirmTitle;

  /// No description provided for @categoryMigrationConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Migrate {count} transactions from \"{fromName}\" to \"{toName}\"?\n\nThis operation cannot be undone!'**
  String categoryMigrationConfirmMessage(Object count, Object fromName, Object toName);

  /// No description provided for @categoryMigrationConfirmOk.
  ///
  /// In en, this message translates to:
  /// **'Confirm Migration'**
  String get categoryMigrationConfirmOk;

  /// No description provided for @categoryMigrationCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Migration Complete'**
  String get categoryMigrationCompleteTitle;

  /// No description provided for @categoryMigrationCompleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Successfully migrated {count} transactions from \"{fromName}\" to \"{toName}\".'**
  String categoryMigrationCompleteMessage(Object count, Object fromName, Object toName);

  /// No description provided for @categoryMigrationFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Migration Failed'**
  String get categoryMigrationFailedTitle;

  /// No description provided for @categoryMigrationFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Migration error: {error}'**
  String categoryMigrationFailedMessage(Object error);

  /// No description provided for @categoryMigrationTransactionLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} records'**
  String categoryMigrationTransactionLabel(int count);

  /// No description provided for @mineImportCompleteAllSuccess.
  ///
  /// In en, this message translates to:
  /// **'All Success'**
  String get mineImportCompleteAllSuccess;

  /// No description provided for @mineCheckUpdateDetecting.
  ///
  /// In en, this message translates to:
  /// **'Checking update...'**
  String get mineCheckUpdateDetecting;

  /// No description provided for @mineCheckUpdateSubtitleDetecting.
  ///
  /// In en, this message translates to:
  /// **'Checking for latest version'**
  String get mineCheckUpdateSubtitleDetecting;

  /// No description provided for @mineUpdateDownloadTitle.
  ///
  /// In en, this message translates to:
  /// **'Download Update'**
  String get mineUpdateDownloadTitle;

  /// No description provided for @cloudTest.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get cloudTest;

  /// No description provided for @cloudSwitched.
  ///
  /// In en, this message translates to:
  /// **'Switched'**
  String get cloudSwitched;

  /// No description provided for @cloudSwitchFailed.
  ///
  /// In en, this message translates to:
  /// **'Switch failed'**
  String get cloudSwitchFailed;

  /// No description provided for @cloudSupabaseUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Supabase URL'**
  String get cloudSupabaseUrlLabel;

  /// No description provided for @cloudSupabaseUrlHint.
  ///
  /// In en, this message translates to:
  /// **'https://xxx.supabase.co'**
  String get cloudSupabaseUrlHint;

  /// No description provided for @cloudAnonKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'Anon Key'**
  String get cloudAnonKeyLabel;

  /// No description provided for @cloudSelectServiceType.
  ///
  /// In en, this message translates to:
  /// **'Select Cloud Service Type'**
  String get cloudSelectServiceType;

  /// No description provided for @cloudMultiDeviceWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Multi-Device Tips'**
  String get cloudMultiDeviceWarningTitle;

  /// No description provided for @cloudMultiDeviceWarningMessage.
  ///
  /// In en, this message translates to:
  /// **'Upload before switching devices, download on the new device before editing. Don\'t edit the same ledger on two devices at once. Tap for details →'**
  String get cloudMultiDeviceWarningMessage;

  /// No description provided for @cloudWebdavUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'WebDAV Server URL'**
  String get cloudWebdavUrlLabel;

  /// No description provided for @cloudWebdavUrlHint.
  ///
  /// In en, this message translates to:
  /// **'https://dav.jianguoyun.com/dav/'**
  String get cloudWebdavUrlHint;

  /// No description provided for @cloudWebdavUsernameLabel.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get cloudWebdavUsernameLabel;

  /// No description provided for @cloudWebdavPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get cloudWebdavPasswordLabel;

  /// No description provided for @cloudWebdavPathHint.
  ///
  /// In en, this message translates to:
  /// **'/BeeCount'**
  String get cloudWebdavPathHint;

  /// No description provided for @cloudS3EndpointLabel.
  ///
  /// In en, this message translates to:
  /// **'Endpoint'**
  String get cloudS3EndpointLabel;

  /// No description provided for @cloudS3EndpointHint.
  ///
  /// In en, this message translates to:
  /// **'s3.amazonaws.com or custom endpoint'**
  String get cloudS3EndpointHint;

  /// No description provided for @cloudS3RegionLabel.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get cloudS3RegionLabel;

  /// No description provided for @cloudS3RegionHint.
  ///
  /// In en, this message translates to:
  /// **'us-east-1 (leave blank for auto)'**
  String get cloudS3RegionHint;

  /// No description provided for @cloudS3AccessKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'Access Key'**
  String get cloudS3AccessKeyLabel;

  /// No description provided for @cloudS3AccessKeyHint.
  ///
  /// In en, this message translates to:
  /// **'Your Access Key ID'**
  String get cloudS3AccessKeyHint;

  /// No description provided for @cloudS3SecretKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'Secret Key'**
  String get cloudS3SecretKeyLabel;

  /// No description provided for @cloudS3SecretKeyHint.
  ///
  /// In en, this message translates to:
  /// **'Your Secret Access Key'**
  String get cloudS3SecretKeyHint;

  /// No description provided for @cloudS3BucketLabel.
  ///
  /// In en, this message translates to:
  /// **'Bucket Name'**
  String get cloudS3BucketLabel;

  /// No description provided for @cloudS3BucketHint.
  ///
  /// In en, this message translates to:
  /// **'beecount-data'**
  String get cloudS3BucketHint;

  /// No description provided for @cloudS3UseSSLLabel.
  ///
  /// In en, this message translates to:
  /// **'Use HTTPS'**
  String get cloudS3UseSSLLabel;

  /// No description provided for @cloudS3PortLabel.
  ///
  /// In en, this message translates to:
  /// **'Port (optional)'**
  String get cloudS3PortLabel;

  /// No description provided for @cloudS3PortHint.
  ///
  /// In en, this message translates to:
  /// **'Leave blank for default'**
  String get cloudS3PortHint;

  /// No description provided for @cloudSupabaseBucketLabel.
  ///
  /// In en, this message translates to:
  /// **'Storage Bucket Name'**
  String get cloudSupabaseBucketLabel;

  /// No description provided for @cloudSupabaseBucketHint.
  ///
  /// In en, this message translates to:
  /// **'Leave blank for default: beecount-backups'**
  String get cloudSupabaseBucketHint;

  /// No description provided for @authRememberAccount.
  ///
  /// In en, this message translates to:
  /// **'Remember account'**
  String get authRememberAccount;

  /// No description provided for @authRememberAccountHint.
  ///
  /// In en, this message translates to:
  /// **'Auto-fill on next login (Supabase only)'**
  String get authRememberAccountHint;

  /// No description provided for @cloudConfigSaved.
  ///
  /// In en, this message translates to:
  /// **'Configuration saved'**
  String get cloudConfigSaved;

  /// No description provided for @cloudTestSuccess.
  ///
  /// In en, this message translates to:
  /// **'Connection test successful!'**
  String get cloudTestSuccess;

  /// No description provided for @cloudTestFailed.
  ///
  /// In en, this message translates to:
  /// **'Connection test failed, please check if the configuration is correct.'**
  String get cloudTestFailed;

  /// No description provided for @cloudTestError.
  ///
  /// In en, this message translates to:
  /// **'Test failed'**
  String get cloudTestError;

  /// No description provided for @authLogin.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get authLogin;

  /// No description provided for @authEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmail;

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @authInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address'**
  String get authInvalidEmail;

  /// No description provided for @authNoAccountYet.
  ///
  /// In en, this message translates to:
  /// **'No account yet? '**
  String get authNoAccountYet;

  /// No description provided for @authViewRegisterGuide.
  ///
  /// In en, this message translates to:
  /// **'See how to register'**
  String get authViewRegisterGuide;

  /// No description provided for @authErrorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Email or password is incorrect.'**
  String get authErrorInvalidCredentials;

  /// No description provided for @authErrorEmailNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Email not verified, please complete verification in your email before logging in.'**
  String get authErrorEmailNotConfirmed;

  /// No description provided for @authErrorRateLimit.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts, please try again later.'**
  String get authErrorRateLimit;

  /// No description provided for @authErrorNetworkIssue.
  ///
  /// In en, this message translates to:
  /// **'Network error, please check your connection and try again.'**
  String get authErrorNetworkIssue;

  /// No description provided for @authErrorLoginFailed.
  ///
  /// In en, this message translates to:
  /// **'Login failed, please try again later.'**
  String get authErrorLoginFailed;

  /// No description provided for @authErrorEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Email address is invalid, please check for spelling errors.'**
  String get authErrorEmailInvalid;

  /// No description provided for @authErrorWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Password is too simple, please include letters and numbers, at least 6 characters.'**
  String get authErrorWeakPassword;

  /// No description provided for @importSelectCsvFile.
  ///
  /// In en, this message translates to:
  /// **'Please select a file to import (CSV/TSV/XLSX supported)'**
  String get importSelectCsvFile;

  /// No description provided for @exportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportTitle;

  /// No description provided for @exportDescription.
  ///
  /// In en, this message translates to:
  /// **'Export transactions from the selected ledger to CSV.'**
  String get exportDescription;

  /// No description provided for @exportDateRange.
  ///
  /// In en, this message translates to:
  /// **'Time range'**
  String get exportDateRange;

  /// No description provided for @exportAllDates.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get exportAllDates;

  /// No description provided for @exportThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get exportThisMonth;

  /// No description provided for @exportLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get exportLastMonth;

  /// No description provided for @exportCustomDates.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get exportCustomDates;

  /// No description provided for @exportCustomDateRangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom time range'**
  String get exportCustomDateRangeTitle;

  /// No description provided for @exportCountingTransactions.
  ///
  /// In en, this message translates to:
  /// **'Counting transactions…'**
  String get exportCountingTransactions;

  /// No description provided for @exportRetryCount.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get exportRetryCount;

  /// No description provided for @exportCountFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t count the transactions.'**
  String get exportCountFailed;

  /// No description provided for @exportEmptyRange.
  ///
  /// In en, this message translates to:
  /// **'There are no transactions in this period. The CSV will contain the header row.'**
  String get exportEmptyRange;

  /// No description provided for @exportCountedButton.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Export 1 transaction} other{Export {count} transactions}}'**
  String exportCountedButton(int count);

  /// No description provided for @exportCountedShareButton.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Export & share 1 transaction} other{Export & share {count} transactions}}'**
  String exportCountedShareButton(int count);

  /// No description provided for @exportButtonIOS.
  ///
  /// In en, this message translates to:
  /// **'Export and Share'**
  String get exportButtonIOS;

  /// No description provided for @exportButtonAndroid.
  ///
  /// In en, this message translates to:
  /// **'Export Data'**
  String get exportButtonAndroid;

  /// No description provided for @exportSavedTo.
  ///
  /// In en, this message translates to:
  /// **'Saved to: {path}'**
  String exportSavedTo(String path);

  /// No description provided for @exportCsvHeaderType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get exportCsvHeaderType;

  /// No description provided for @exportCsvHeaderCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get exportCsvHeaderCategory;

  /// No description provided for @exportCsvHeaderSubCategory.
  ///
  /// In en, this message translates to:
  /// **'Subcategory'**
  String get exportCsvHeaderSubCategory;

  /// No description provided for @exportCsvHeaderAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get exportCsvHeaderAmount;

  /// No description provided for @exportCsvHeaderAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get exportCsvHeaderAccount;

  /// No description provided for @exportCsvHeaderFromAccount.
  ///
  /// In en, this message translates to:
  /// **'From Account'**
  String get exportCsvHeaderFromAccount;

  /// No description provided for @exportCsvHeaderToAccount.
  ///
  /// In en, this message translates to:
  /// **'To Account'**
  String get exportCsvHeaderToAccount;

  /// No description provided for @exportCsvHeaderNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get exportCsvHeaderNote;

  /// No description provided for @exportCsvHeaderTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get exportCsvHeaderTime;

  /// No description provided for @exportCsvHeaderTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get exportCsvHeaderTags;

  /// No description provided for @exportCsvHeaderAttachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get exportCsvHeaderAttachments;

  /// No description provided for @exportShareText.
  ///
  /// In en, this message translates to:
  /// **'BeeCount Export File'**
  String get exportShareText;

  /// No description provided for @exportSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Export Successful'**
  String get exportSuccessTitle;

  /// No description provided for @exportSuccessMessageIOS.
  ///
  /// In en, this message translates to:
  /// **'Saved and available in share history:\n{path}'**
  String exportSuccessMessageIOS(String path);

  /// No description provided for @exportSuccessMessageAndroid.
  ///
  /// In en, this message translates to:
  /// **'Saved to:\n{path}'**
  String exportSuccessMessageAndroid(String path);

  /// No description provided for @exportFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Export Failed'**
  String get exportFailedTitle;

  /// No description provided for @exportTypeIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get exportTypeIncome;

  /// No description provided for @exportTypeExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get exportTypeExpense;

  /// No description provided for @exportTypeTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get exportTypeTransfer;

  /// No description provided for @personalizeThemeHoney.
  ///
  /// In en, this message translates to:
  /// **'Bee Yellow'**
  String get personalizeThemeHoney;

  /// No description provided for @personalizeThemeOrange.
  ///
  /// In en, this message translates to:
  /// **'Flame Orange'**
  String get personalizeThemeOrange;

  /// No description provided for @personalizeThemeGreen.
  ///
  /// In en, this message translates to:
  /// **'Emerald Green'**
  String get personalizeThemeGreen;

  /// No description provided for @personalizeThemePurple.
  ///
  /// In en, this message translates to:
  /// **'Purple Lotus'**
  String get personalizeThemePurple;

  /// No description provided for @personalizeThemePink.
  ///
  /// In en, this message translates to:
  /// **'Cherry Pink'**
  String get personalizeThemePink;

  /// No description provided for @personalizeThemeBlue.
  ///
  /// In en, this message translates to:
  /// **'Sky Blue'**
  String get personalizeThemeBlue;

  /// No description provided for @personalizeThemeMint.
  ///
  /// In en, this message translates to:
  /// **'Forest Moon'**
  String get personalizeThemeMint;

  /// No description provided for @personalizeThemeSand.
  ///
  /// In en, this message translates to:
  /// **'Sunset Dune'**
  String get personalizeThemeSand;

  /// No description provided for @personalizeThemeLavender.
  ///
  /// In en, this message translates to:
  /// **'Snow & Pine'**
  String get personalizeThemeLavender;

  /// No description provided for @personalizeThemeSky.
  ///
  /// In en, this message translates to:
  /// **'Misty Wonderland'**
  String get personalizeThemeSky;

  /// No description provided for @personalizeThemeWarmOrange.
  ///
  /// In en, this message translates to:
  /// **'Warm Orange'**
  String get personalizeThemeWarmOrange;

  /// No description provided for @personalizeThemeMintGreen.
  ///
  /// In en, this message translates to:
  /// **'Mint Green'**
  String get personalizeThemeMintGreen;

  /// No description provided for @personalizeThemeRoseGold.
  ///
  /// In en, this message translates to:
  /// **'Rose Gold'**
  String get personalizeThemeRoseGold;

  /// No description provided for @personalizeThemeDeepBlue.
  ///
  /// In en, this message translates to:
  /// **'Deep Blue'**
  String get personalizeThemeDeepBlue;

  /// No description provided for @personalizeThemeMapleRed.
  ///
  /// In en, this message translates to:
  /// **'Maple Red'**
  String get personalizeThemeMapleRed;

  /// No description provided for @personalizeThemeEmerald.
  ///
  /// In en, this message translates to:
  /// **'Emerald'**
  String get personalizeThemeEmerald;

  /// No description provided for @personalizeThemeLavenderPurple.
  ///
  /// In en, this message translates to:
  /// **'Lavender'**
  String get personalizeThemeLavenderPurple;

  /// No description provided for @personalizeThemeAmber.
  ///
  /// In en, this message translates to:
  /// **'Amber'**
  String get personalizeThemeAmber;

  /// No description provided for @personalizeThemeRouge.
  ///
  /// In en, this message translates to:
  /// **'Rouge Red'**
  String get personalizeThemeRouge;

  /// No description provided for @personalizeThemeIndigo.
  ///
  /// In en, this message translates to:
  /// **'Indigo Blue'**
  String get personalizeThemeIndigo;

  /// No description provided for @personalizeThemeOlive.
  ///
  /// In en, this message translates to:
  /// **'Olive Green'**
  String get personalizeThemeOlive;

  /// No description provided for @personalizeThemeCoral.
  ///
  /// In en, this message translates to:
  /// **'Coral Pink'**
  String get personalizeThemeCoral;

  /// No description provided for @personalizeThemeDarkGreen.
  ///
  /// In en, this message translates to:
  /// **'Dark Green'**
  String get personalizeThemeDarkGreen;

  /// No description provided for @personalizeThemeViolet.
  ///
  /// In en, this message translates to:
  /// **'Violet'**
  String get personalizeThemeViolet;

  /// No description provided for @personalizeThemeSunset.
  ///
  /// In en, this message translates to:
  /// **'Sunset Orange'**
  String get personalizeThemeSunset;

  /// No description provided for @personalizeThemePeacock.
  ///
  /// In en, this message translates to:
  /// **'Peacock Blue'**
  String get personalizeThemePeacock;

  /// No description provided for @personalizeThemeLime.
  ///
  /// In en, this message translates to:
  /// **'Lime Green'**
  String get personalizeThemeLime;

  /// No description provided for @analyticsMonthlyAvg.
  ///
  /// In en, this message translates to:
  /// **'Monthly Avg'**
  String get analyticsMonthlyAvg;

  /// No description provided for @analyticsDailyAvg.
  ///
  /// In en, this message translates to:
  /// **'Daily Avg'**
  String get analyticsDailyAvg;

  /// No description provided for @analyticsOverallAvg.
  ///
  /// In en, this message translates to:
  /// **'Overall Avg'**
  String get analyticsOverallAvg;

  /// No description provided for @analyticsTotalIncome.
  ///
  /// In en, this message translates to:
  /// **'Total Income: '**
  String get analyticsTotalIncome;

  /// No description provided for @analyticsTotalExpense.
  ///
  /// In en, this message translates to:
  /// **'Total Expense: '**
  String get analyticsTotalExpense;

  /// No description provided for @analyticsBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance: '**
  String get analyticsBalance;

  /// No description provided for @analyticsAvgIncome.
  ///
  /// In en, this message translates to:
  /// **'{avgLabel} Income: '**
  String analyticsAvgIncome(String avgLabel);

  /// No description provided for @analyticsAvgExpense.
  ///
  /// In en, this message translates to:
  /// **'{avgLabel} Expense: '**
  String analyticsAvgExpense(String avgLabel);

  /// No description provided for @analyticsExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get analyticsExpense;

  /// No description provided for @analyticsIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get analyticsIncome;

  /// No description provided for @analyticsTotal.
  ///
  /// In en, this message translates to:
  /// **'Total {type}: '**
  String analyticsTotal(String type);

  /// No description provided for @analyticsAverage.
  ///
  /// In en, this message translates to:
  /// **'{avgLabel}: '**
  String analyticsAverage(String avgLabel);

  /// No description provided for @updateCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Check Update'**
  String get updateCheckTitle;

  /// No description provided for @updateNewVersionTitle.
  ///
  /// In en, this message translates to:
  /// **'New Version {version} Found'**
  String updateNewVersionTitle(String version);

  /// No description provided for @updateNoApkFound.
  ///
  /// In en, this message translates to:
  /// **'APK download link not found'**
  String get updateNoApkFound;

  /// No description provided for @updateAlreadyLatest.
  ///
  /// In en, this message translates to:
  /// **'Already latest version'**
  String get updateAlreadyLatest;

  /// No description provided for @updateCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Update check failed'**
  String get updateCheckFailed;

  /// No description provided for @updatePermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Permission denied'**
  String get updatePermissionDenied;

  /// No description provided for @updateUserCancelled.
  ///
  /// In en, this message translates to:
  /// **'User cancelled'**
  String get updateUserCancelled;

  /// No description provided for @updateDownloadTitle.
  ///
  /// In en, this message translates to:
  /// **'Download Update'**
  String get updateDownloadTitle;

  /// No description provided for @updateDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading: {percent}%'**
  String updateDownloading(String percent);

  /// No description provided for @updateDownloadBackgroundHint.
  ///
  /// In en, this message translates to:
  /// **'You can switch the app to background, download will continue'**
  String get updateDownloadBackgroundHint;

  /// No description provided for @updateCancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get updateCancelButton;

  /// No description provided for @updateBackgroundDownload.
  ///
  /// In en, this message translates to:
  /// **'Background Download'**
  String get updateBackgroundDownload;

  /// No description provided for @updateLaterButton.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get updateLaterButton;

  /// No description provided for @updateDownloadButton.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get updateDownloadButton;

  /// No description provided for @updateInstallingCachedApk.
  ///
  /// In en, this message translates to:
  /// **'Installing cached APK'**
  String get updateInstallingCachedApk;

  /// No description provided for @updateDownloadComplete.
  ///
  /// In en, this message translates to:
  /// **'Download complete'**
  String get updateDownloadComplete;

  /// No description provided for @updateInstallStarted.
  ///
  /// In en, this message translates to:
  /// **'Download complete, installer started'**
  String get updateInstallStarted;

  /// No description provided for @updateInstallFailed.
  ///
  /// In en, this message translates to:
  /// **'Installation failed'**
  String get updateInstallFailed;

  /// No description provided for @updateDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed'**
  String get updateDownloadFailed;

  /// No description provided for @updateInstallNow.
  ///
  /// In en, this message translates to:
  /// **'Install Now'**
  String get updateInstallNow;

  /// No description provided for @updateNotificationPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Notification Permission Denied'**
  String get updateNotificationPermissionTitle;

  /// No description provided for @updateCheckFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Update Check Failed'**
  String get updateCheckFailedTitle;

  /// No description provided for @updateDownloadFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Download Failed'**
  String get updateDownloadFailedTitle;

  /// No description provided for @updateGoToGitHub.
  ///
  /// In en, this message translates to:
  /// **'Go to GitHub'**
  String get updateGoToGitHub;

  /// No description provided for @updateCannotOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Cannot open link'**
  String get updateCannotOpenLink;

  /// No description provided for @updateManualVisit.
  ///
  /// In en, this message translates to:
  /// **'Please manually visit in browser:\\nhttps://github.com/TNT-Likely/BeeCount/releases'**
  String get updateManualVisit;

  /// No description provided for @updateNoLocalApkTitle.
  ///
  /// In en, this message translates to:
  /// **'No Update Package Found'**
  String get updateNoLocalApkTitle;

  /// No description provided for @updateInstallPackageTitle.
  ///
  /// In en, this message translates to:
  /// **'Install Update Package'**
  String get updateInstallPackageTitle;

  /// No description provided for @updateMultiplePackagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Found Multiple Update Packages'**
  String get updateMultiplePackagesTitle;

  /// No description provided for @updateSearchFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Search Failed'**
  String get updateSearchFailedTitle;

  /// No description provided for @updateFoundCachedPackageTitle.
  ///
  /// In en, this message translates to:
  /// **'Found Downloaded Update Package'**
  String get updateFoundCachedPackageTitle;

  /// No description provided for @updateIgnoreButton.
  ///
  /// In en, this message translates to:
  /// **'Ignore'**
  String get updateIgnoreButton;

  /// No description provided for @updateInstallFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Installation Failed'**
  String get updateInstallFailedTitle;

  /// No description provided for @updateInstallFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Cannot start APK installer, please check file permissions.'**
  String get updateInstallFailedMessage;

  /// No description provided for @updateErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get updateErrorTitle;

  /// No description provided for @updateCheckingPermissions.
  ///
  /// In en, this message translates to:
  /// **'Checking permissions...'**
  String get updateCheckingPermissions;

  /// No description provided for @updateCheckingCache.
  ///
  /// In en, this message translates to:
  /// **'Checking local cache...'**
  String get updateCheckingCache;

  /// No description provided for @updatePreparingDownload.
  ///
  /// In en, this message translates to:
  /// **'Preparing download...'**
  String get updatePreparingDownload;

  /// No description provided for @updateUserCancelledDownload.
  ///
  /// In en, this message translates to:
  /// **'User cancelled download'**
  String get updateUserCancelledDownload;

  /// No description provided for @updateStartingInstaller.
  ///
  /// In en, this message translates to:
  /// **'Starting installer...'**
  String get updateStartingInstaller;

  /// No description provided for @updateInstallerStarted.
  ///
  /// In en, this message translates to:
  /// **'Installer started'**
  String get updateInstallerStarted;

  /// No description provided for @updateInstallationFailed.
  ///
  /// In en, this message translates to:
  /// **'Installation failed'**
  String get updateInstallationFailed;

  /// No description provided for @updateDownloadCompleted.
  ///
  /// In en, this message translates to:
  /// **'Download completed'**
  String get updateDownloadCompleted;

  /// No description provided for @updateDownloadCompletedManual.
  ///
  /// In en, this message translates to:
  /// **'Download completed, can install manually'**
  String get updateDownloadCompletedManual;

  /// No description provided for @updateDownloadCompletedDialog.
  ///
  /// In en, this message translates to:
  /// **'Download completed, please install manually (dialog exception)'**
  String get updateDownloadCompletedDialog;

  /// No description provided for @updateDownloadCompletedContext.
  ///
  /// In en, this message translates to:
  /// **'Download completed, please install manually'**
  String get updateDownloadCompletedContext;

  /// No description provided for @updateDownloadFailedGeneric.
  ///
  /// In en, this message translates to:
  /// **'Download failed'**
  String get updateDownloadFailedGeneric;

  /// No description provided for @updateCheckingUpdate.
  ///
  /// In en, this message translates to:
  /// **'Checking for updates...'**
  String get updateCheckingUpdate;

  /// No description provided for @updateCurrentLatestVersion.
  ///
  /// In en, this message translates to:
  /// **'Already latest version'**
  String get updateCurrentLatestVersion;

  /// No description provided for @updateCheckFailedGeneric.
  ///
  /// In en, this message translates to:
  /// **'Update check failed'**
  String get updateCheckFailedGeneric;

  /// No description provided for @updateDownloadProgress.
  ///
  /// In en, this message translates to:
  /// **'Downloading: {percent}%'**
  String updateDownloadProgress(String percent);

  /// No description provided for @updateCheckingUpdateError.
  ///
  /// In en, this message translates to:
  /// **'Update check failed: {error}'**
  String updateCheckingUpdateError(String error);

  /// No description provided for @updateNoLocalApkFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'No downloaded update package file found.\\n\\nPlease first download new version through \"Check Update\".'**
  String get updateNoLocalApkFoundMessage;

  /// No description provided for @updateInstallPackageFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'Found update package:\\n\\nFile name: {fileName}\\nSize: {fileSize}MB\\nDownload time: {time}\\n\\nInstall immediately?'**
  String updateInstallPackageFoundMessage(String fileName, String fileSize, String time);

  /// No description provided for @updateMultiplePackagesFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'Found {count} update package files.\\n\\nRecommend using the latest downloaded version, or manually install in file manager.\\n\\nFile location: {path}'**
  String updateMultiplePackagesFoundMessage(int count, String path);

  /// No description provided for @updateSearchLocalApkError.
  ///
  /// In en, this message translates to:
  /// **'Error occurred while searching for local update packages: {error}'**
  String updateSearchLocalApkError(String error);

  /// No description provided for @updateCachedPackageFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'Detected previously downloaded update package:\\n\\nFile name: {fileName}\\nSize: {fileSize}MB\\n\\nInstall immediately?'**
  String updateCachedPackageFoundMessage(String fileName, String fileSize);

  /// No description provided for @updateReadCachedPackageError.
  ///
  /// In en, this message translates to:
  /// **'Failed to read cached update package: {error}'**
  String updateReadCachedPackageError(String error);

  /// No description provided for @updateOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get updateOk;

  /// No description provided for @updateCannotOpenLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Cannot Open Link'**
  String get updateCannotOpenLinkTitle;

  /// No description provided for @updateCachedVersionTitle.
  ///
  /// In en, this message translates to:
  /// **'Found Downloaded Version'**
  String get updateCachedVersionTitle;

  /// No description provided for @updateCachedVersionMessage.
  ///
  /// In en, this message translates to:
  /// **'Found previously downloaded installation package... Click \\\"OK\\\" to install immediately, click \\\"Cancel\\\" to close...'**
  String get updateCachedVersionMessage;

  /// No description provided for @updateConfirmDownload.
  ///
  /// In en, this message translates to:
  /// **'Download and Install Now'**
  String get updateConfirmDownload;

  /// No description provided for @updateDownloadCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Download Complete'**
  String get updateDownloadCompleteTitle;

  /// No description provided for @updateInstallConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'New version has been downloaded. Install now?'**
  String get updateInstallConfirmMessage;

  /// No description provided for @updateMirrorSelectTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Download Accelerator'**
  String get updateMirrorSelectTitle;

  /// No description provided for @updateMirrorSelectHint.
  ///
  /// In en, this message translates to:
  /// **'If download is slow, select an accelerated mirror. Click \"Test\" to check latency.'**
  String get updateMirrorSelectHint;

  /// No description provided for @updateMirrorTestButton.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get updateMirrorTestButton;

  /// No description provided for @updateMirrorTesting.
  ///
  /// In en, this message translates to:
  /// **'Testing {completed}/{total}...'**
  String updateMirrorTesting(int completed, int total);

  /// No description provided for @updateMirrorDirectHint.
  ///
  /// In en, this message translates to:
  /// **'For users with good network'**
  String get updateMirrorDirectHint;

  /// No description provided for @updateDownloadMirror.
  ///
  /// In en, this message translates to:
  /// **'Source: {mirror}'**
  String updateDownloadMirror(String mirror);

  /// No description provided for @updateMirrorSettingTitle.
  ///
  /// In en, this message translates to:
  /// **'Download Accelerator'**
  String get updateMirrorSettingTitle;

  /// No description provided for @updateNotificationPermissionGuideText.
  ///
  /// In en, this message translates to:
  /// **'Download progress notifications are disabled, but this doesn\'t affect download functionality. To view progress:'**
  String get updateNotificationPermissionGuideText;

  /// No description provided for @updateNotificationGuideStep1.
  ///
  /// In en, this message translates to:
  /// **'Go to System Settings > App Management'**
  String get updateNotificationGuideStep1;

  /// No description provided for @updateNotificationGuideStep2.
  ///
  /// In en, this message translates to:
  /// **'Find \\\"BeeCount\\\" app'**
  String get updateNotificationGuideStep2;

  /// No description provided for @updateNotificationGuideStep3.
  ///
  /// In en, this message translates to:
  /// **'Enable notification permissions'**
  String get updateNotificationGuideStep3;

  /// No description provided for @updateNotificationGuideInfo.
  ///
  /// In en, this message translates to:
  /// **'Downloads will continue normally in the background even without notifications'**
  String get updateNotificationGuideInfo;

  /// No description provided for @currencyCNY.
  ///
  /// In en, this message translates to:
  /// **'Chinese Yuan'**
  String get currencyCNY;

  /// No description provided for @currencyUSD.
  ///
  /// In en, this message translates to:
  /// **'US Dollar'**
  String get currencyUSD;

  /// No description provided for @currencyEUR.
  ///
  /// In en, this message translates to:
  /// **'Euro'**
  String get currencyEUR;

  /// No description provided for @currencyJPY.
  ///
  /// In en, this message translates to:
  /// **'Japanese Yen'**
  String get currencyJPY;

  /// No description provided for @currencyHKD.
  ///
  /// In en, this message translates to:
  /// **'Hong Kong Dollar'**
  String get currencyHKD;

  /// No description provided for @currencyTWD.
  ///
  /// In en, this message translates to:
  /// **'New Taiwan Dollar'**
  String get currencyTWD;

  /// No description provided for @currencyGBP.
  ///
  /// In en, this message translates to:
  /// **'British Pound'**
  String get currencyGBP;

  /// No description provided for @currencyAUD.
  ///
  /// In en, this message translates to:
  /// **'Australian Dollar'**
  String get currencyAUD;

  /// No description provided for @currencyCAD.
  ///
  /// In en, this message translates to:
  /// **'Canadian Dollar'**
  String get currencyCAD;

  /// No description provided for @currencyKRW.
  ///
  /// In en, this message translates to:
  /// **'South Korean Won'**
  String get currencyKRW;

  /// No description provided for @currencySGD.
  ///
  /// In en, this message translates to:
  /// **'Singapore Dollar'**
  String get currencySGD;

  /// No description provided for @currencyMYR.
  ///
  /// In en, this message translates to:
  /// **'Malaysian Ringgit'**
  String get currencyMYR;

  /// No description provided for @currencyTHB.
  ///
  /// In en, this message translates to:
  /// **'Thai Baht'**
  String get currencyTHB;

  /// No description provided for @currencyIDR.
  ///
  /// In en, this message translates to:
  /// **'Indonesian Rupiah'**
  String get currencyIDR;

  /// No description provided for @currencyPHP.
  ///
  /// In en, this message translates to:
  /// **'Philippine Peso'**
  String get currencyPHP;

  /// No description provided for @currencyVND.
  ///
  /// In en, this message translates to:
  /// **'Vietnamese Dong'**
  String get currencyVND;

  /// No description provided for @currencyINR.
  ///
  /// In en, this message translates to:
  /// **'Indian Rupee'**
  String get currencyINR;

  /// No description provided for @currencyRUB.
  ///
  /// In en, this message translates to:
  /// **'Russian Ruble'**
  String get currencyRUB;

  /// No description provided for @currencyBYN.
  ///
  /// In en, this message translates to:
  /// **'Belarusian Ruble'**
  String get currencyBYN;

  /// No description provided for @currencyNZD.
  ///
  /// In en, this message translates to:
  /// **'New Zealand Dollar'**
  String get currencyNZD;

  /// No description provided for @currencyCHF.
  ///
  /// In en, this message translates to:
  /// **'Swiss Franc'**
  String get currencyCHF;

  /// No description provided for @currencySEK.
  ///
  /// In en, this message translates to:
  /// **'Swedish Krona'**
  String get currencySEK;

  /// No description provided for @currencyNOK.
  ///
  /// In en, this message translates to:
  /// **'Norwegian Krone'**
  String get currencyNOK;

  /// No description provided for @currencyDKK.
  ///
  /// In en, this message translates to:
  /// **'Danish Krone'**
  String get currencyDKK;

  /// No description provided for @currencyBRL.
  ///
  /// In en, this message translates to:
  /// **'Brazilian Real'**
  String get currencyBRL;

  /// No description provided for @currencyMXN.
  ///
  /// In en, this message translates to:
  /// **'Mexican Peso'**
  String get currencyMXN;

  /// No description provided for @currencyTRY.
  ///
  /// In en, this message translates to:
  /// **'Turkish Lira'**
  String get currencyTRY;

  /// No description provided for @currencyZAR.
  ///
  /// In en, this message translates to:
  /// **'South African Rand'**
  String get currencyZAR;

  /// No description provided for @currencyAED.
  ///
  /// In en, this message translates to:
  /// **'UAE Dirham'**
  String get currencyAED;

  /// No description provided for @currencySAR.
  ///
  /// In en, this message translates to:
  /// **'Saudi Riyal'**
  String get currencySAR;

  /// No description provided for @currencyPLN.
  ///
  /// In en, this message translates to:
  /// **'Polish Zloty'**
  String get currencyPLN;

  /// No description provided for @currencyCZK.
  ///
  /// In en, this message translates to:
  /// **'Czech Koruna'**
  String get currencyCZK;

  /// No description provided for @currencyHUF.
  ///
  /// In en, this message translates to:
  /// **'Hungarian Forint'**
  String get currencyHUF;

  /// No description provided for @currencyARS.
  ///
  /// In en, this message translates to:
  /// **'Argentine Peso'**
  String get currencyARS;

  /// No description provided for @currencyCLP.
  ///
  /// In en, this message translates to:
  /// **'Chilean Peso'**
  String get currencyCLP;

  /// No description provided for @currencyCOP.
  ///
  /// In en, this message translates to:
  /// **'Colombian Peso'**
  String get currencyCOP;

  /// No description provided for @currencyPEN.
  ///
  /// In en, this message translates to:
  /// **'Peruvian Sol'**
  String get currencyPEN;

  /// No description provided for @currencyEGP.
  ///
  /// In en, this message translates to:
  /// **'Egyptian Pound'**
  String get currencyEGP;

  /// No description provided for @currencyNGN.
  ///
  /// In en, this message translates to:
  /// **'Nigerian Naira'**
  String get currencyNGN;

  /// No description provided for @currencyKZT.
  ///
  /// In en, this message translates to:
  /// **'Kazakhstani Tenge'**
  String get currencyKZT;

  /// No description provided for @currencyUAH.
  ///
  /// In en, this message translates to:
  /// **'Ukrainian Hryvnia'**
  String get currencyUAH;

  /// No description provided for @currencyILS.
  ///
  /// In en, this message translates to:
  /// **'Israeli New Shekel'**
  String get currencyILS;

  /// No description provided for @currencyPKR.
  ///
  /// In en, this message translates to:
  /// **'Pakistani Rupee'**
  String get currencyPKR;

  /// No description provided for @currencyBDT.
  ///
  /// In en, this message translates to:
  /// **'Bangladeshi Taka'**
  String get currencyBDT;

  /// No description provided for @currencyLKR.
  ///
  /// In en, this message translates to:
  /// **'Sri Lankan Rupee'**
  String get currencyLKR;

  /// No description provided for @currencyMMK.
  ///
  /// In en, this message translates to:
  /// **'Myanmar Kyat'**
  String get currencyMMK;

  /// No description provided for @webdavConfiguredTitle.
  ///
  /// In en, this message translates to:
  /// **'WebDAV Cloud Service Configured'**
  String get webdavConfiguredTitle;

  /// No description provided for @webdavConfiguredMessage.
  ///
  /// In en, this message translates to:
  /// **'WebDAV cloud service uses the credentials provided during configuration, no additional login required.'**
  String get webdavConfiguredMessage;

  /// No description provided for @recurringTransactionTitle.
  ///
  /// In en, this message translates to:
  /// **'Recurring Bills'**
  String get recurringTransactionTitle;

  /// No description provided for @recurringTransactionAdd.
  ///
  /// In en, this message translates to:
  /// **'Add Recurring Bill'**
  String get recurringTransactionAdd;

  /// No description provided for @recurringTransactionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit Recurring Bill'**
  String get recurringTransactionEdit;

  /// No description provided for @recurringTransactionFrequency.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get recurringTransactionFrequency;

  /// No description provided for @recurringTransactionDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get recurringTransactionDaily;

  /// No description provided for @recurringTransactionWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get recurringTransactionWeekly;

  /// No description provided for @recurringTransactionMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get recurringTransactionMonthly;

  /// No description provided for @recurringTransactionYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get recurringTransactionYearly;

  /// No description provided for @recurringTransactionInterval.
  ///
  /// In en, this message translates to:
  /// **'Interval'**
  String get recurringTransactionInterval;

  /// No description provided for @recurringTransactionDayOfMonth.
  ///
  /// In en, this message translates to:
  /// **'Day of Month'**
  String get recurringTransactionDayOfMonth;

  /// No description provided for @recurringTransactionStartDate.
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get recurringTransactionStartDate;

  /// No description provided for @recurringTransactionEndDate.
  ///
  /// In en, this message translates to:
  /// **'End Date'**
  String get recurringTransactionEndDate;

  /// No description provided for @recurringTransactionNoEndDate.
  ///
  /// In en, this message translates to:
  /// **'Perpetual'**
  String get recurringTransactionNoEndDate;

  /// No description provided for @recurringTransactionDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this recurring bill?'**
  String get recurringTransactionDeleteConfirm;

  /// No description provided for @recurringTransactionEmpty.
  ///
  /// In en, this message translates to:
  /// **'No Recurring Bills'**
  String get recurringTransactionEmpty;

  /// No description provided for @recurringTransactionEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the + button in the top right corner to add'**
  String get recurringTransactionEmptyHint;

  /// No description provided for @recurringTransactionEveryNDays.
  ///
  /// In en, this message translates to:
  /// **'Every {n} day(s)'**
  String recurringTransactionEveryNDays(int n);

  /// No description provided for @recurringTransactionEveryNWeeks.
  ///
  /// In en, this message translates to:
  /// **'Every {n} week(s)'**
  String recurringTransactionEveryNWeeks(int n);

  /// No description provided for @recurringTransactionEveryNMonths.
  ///
  /// In en, this message translates to:
  /// **'Every {n} month(s)'**
  String recurringTransactionEveryNMonths(int n);

  /// No description provided for @recurringTransactionEveryNYears.
  ///
  /// In en, this message translates to:
  /// **'Every {n} year(s)'**
  String recurringTransactionEveryNYears(int n);

  /// No description provided for @recurringTransactionUsageTitle.
  ///
  /// In en, this message translates to:
  /// **'Usage Guide'**
  String get recurringTransactionUsageTitle;

  /// No description provided for @recurringTransactionUsageContent.
  ///
  /// In en, this message translates to:
  /// **'Due recurring bills are automatically checked and recorded when opening or resuming the app, or upon saving a rule. Tap a card to edit and preview the next 3 scheduled dates.'**
  String get recurringTransactionUsageContent;

  /// No description provided for @ledgerSelectTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Ledger'**
  String get ledgerSelectTitle;

  /// No description provided for @ledgerSelect.
  ///
  /// In en, this message translates to:
  /// **'Select Ledger'**
  String get ledgerSelect;

  /// No description provided for @syncNotConfiguredMessage.
  ///
  /// In en, this message translates to:
  /// **'Cloud not configured'**
  String get syncNotConfiguredMessage;

  /// No description provided for @syncNotLoggedInMessage.
  ///
  /// In en, this message translates to:
  /// **'Not logged in'**
  String get syncNotLoggedInMessage;

  /// No description provided for @syncCloudBackupCorruptedMessage.
  ///
  /// In en, this message translates to:
  /// **'Cloud backup content is corrupted, possibly due to encoding issues from earlier versions. Please click \'Upload Current Ledger to Cloud\' to overwrite and fix.'**
  String get syncCloudBackupCorruptedMessage;

  /// No description provided for @syncNoCloudBackupMessage.
  ///
  /// In en, this message translates to:
  /// **'No cloud backup'**
  String get syncNoCloudBackupMessage;

  /// No description provided for @syncAccessDeniedMessage.
  ///
  /// In en, this message translates to:
  /// **'403 Access denied (check storage RLS policy and path)'**
  String get syncAccessDeniedMessage;

  /// No description provided for @cloudTestConnection.
  ///
  /// In en, this message translates to:
  /// **'Test Connection'**
  String get cloudTestConnection;

  /// No description provided for @cloudLocalStorageTitle.
  ///
  /// In en, this message translates to:
  /// **'Local Storage'**
  String get cloudLocalStorageTitle;

  /// No description provided for @cloudLocalStorageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Data is only saved on local device'**
  String get cloudLocalStorageSubtitle;

  /// No description provided for @cloudCustomSupabaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom Supabase'**
  String get cloudCustomSupabaseTitle;

  /// No description provided for @cloudCustomSupabaseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Click to configure self-hosted Supabase'**
  String get cloudCustomSupabaseSubtitle;

  /// No description provided for @cloudCustomWebdavTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom WebDAV'**
  String get cloudCustomWebdavTitle;

  /// No description provided for @cloudCustomWebdavSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Click to configure Nutstore/Nextcloud etc.'**
  String get cloudCustomWebdavSubtitle;

  /// No description provided for @cloudCustomS3Title.
  ///
  /// In en, this message translates to:
  /// **'S3 Protocol Storage'**
  String get cloudCustomS3Title;

  /// No description provided for @cloudCustomS3Subtitle.
  ///
  /// In en, this message translates to:
  /// **'AWS S3 / Cloudflare R2 / MinIO'**
  String get cloudCustomS3Subtitle;

  /// No description provided for @cloudBeeCountCloudTitle.
  ///
  /// In en, this message translates to:
  /// **'BeeCount Cloud'**
  String get cloudBeeCountCloudTitle;

  /// No description provided for @cloudBeeCountCloudSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Self-hosted · Incremental sync · Multi-device'**
  String get cloudBeeCountCloudSubtitle;

  /// No description provided for @cloudConfigureBeeCountCloudTitle.
  ///
  /// In en, this message translates to:
  /// **'Configure BeeCount Cloud'**
  String get cloudConfigureBeeCountCloudTitle;

  /// No description provided for @cloudBeeCountCloudUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Server URL'**
  String get cloudBeeCountCloudUrlLabel;

  /// No description provided for @cloudBeeCountCloudUrlHint.
  ///
  /// In en, this message translates to:
  /// **'https://your-server.com'**
  String get cloudBeeCountCloudUrlHint;

  /// No description provided for @cloudBeeCountCloudApiPrefixLabel.
  ///
  /// In en, this message translates to:
  /// **'API Prefix'**
  String get cloudBeeCountCloudApiPrefixLabel;

  /// No description provided for @cloudBeeCountCloudApiPrefixHint.
  ///
  /// In en, this message translates to:
  /// **'/api/v1'**
  String get cloudBeeCountCloudApiPrefixHint;

  /// No description provided for @cloudBeeCountCloudEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get cloudBeeCountCloudEmailLabel;

  /// No description provided for @cloudBeeCountCloudEmailHint.
  ///
  /// In en, this message translates to:
  /// **'your@email.com'**
  String get cloudBeeCountCloudEmailHint;

  /// No description provided for @cloudBeeCountCloudPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get cloudBeeCountCloudPasswordLabel;

  /// No description provided for @cloudBeeCountCloudPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter password'**
  String get cloudBeeCountCloudPasswordHint;

  /// No description provided for @cloudBeeCountCloudLoginSuccess.
  ///
  /// In en, this message translates to:
  /// **'Login successful'**
  String get cloudBeeCountCloudLoginSuccess;

  /// No description provided for @cloudBeeCountCloudLoginFailed.
  ///
  /// In en, this message translates to:
  /// **'Login failed'**
  String get cloudBeeCountCloudLoginFailed;

  /// No description provided for @cloudBeeCountCloudSyncSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Incremental sync · Multi-device'**
  String get cloudBeeCountCloudSyncSubtitle;

  /// No description provided for @cloudBeeCountCloudConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get cloudBeeCountCloudConnected;

  /// No description provided for @cloudBeeCountCloudNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get cloudBeeCountCloudNotConnected;

  /// No description provided for @cloudBeeCountCloudNotConnectedHint.
  ///
  /// In en, this message translates to:
  /// **'Configure and login in cloud service settings'**
  String get cloudBeeCountCloudNotConnectedHint;

  /// No description provided for @cloudBeeCountCloudAutoSync.
  ///
  /// In en, this message translates to:
  /// **'Incremental Sync'**
  String get cloudBeeCountCloudAutoSync;

  /// No description provided for @cloudBeeCountCloudAutoSyncHint.
  ///
  /// In en, this message translates to:
  /// **'Changes sync to cloud automatically'**
  String get cloudBeeCountCloudAutoSyncHint;

  /// No description provided for @cloudBeeCountCloudMultiDevice.
  ///
  /// In en, this message translates to:
  /// **'Multi-device Sync'**
  String get cloudBeeCountCloudMultiDevice;

  /// No description provided for @cloudBeeCountCloudMultiDeviceHint.
  ///
  /// In en, this message translates to:
  /// **'Keep data consistent across devices'**
  String get cloudBeeCountCloudMultiDeviceHint;

  /// No description provided for @cloudBeeCountCloudAttachment.
  ///
  /// In en, this message translates to:
  /// **'Attachment Sync'**
  String get cloudBeeCountCloudAttachment;

  /// No description provided for @cloudBeeCountCloudAttachmentHint.
  ///
  /// In en, this message translates to:
  /// **'Receipt images backed up to cloud automatically'**
  String get cloudBeeCountCloudAttachmentHint;

  /// No description provided for @cloudTabOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get cloudTabOffline;

  /// No description provided for @cloudTabBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get cloudTabBackup;

  /// No description provided for @cloudTabCloudSync.
  ///
  /// In en, this message translates to:
  /// **'Cloud Sync'**
  String get cloudTabCloudSync;

  /// No description provided for @cloudIcloudSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Auto sync with Apple ID'**
  String get cloudIcloudSubtitle;

  /// No description provided for @cloudIcloudNotAvailableTitle.
  ///
  /// In en, this message translates to:
  /// **'iCloud Not Available'**
  String get cloudIcloudNotAvailableTitle;

  /// No description provided for @cloudIcloudNotAvailableMessage.
  ///
  /// In en, this message translates to:
  /// **'Please sign in to iCloud in Settings and try again'**
  String get cloudIcloudNotAvailableMessage;

  /// No description provided for @cloudIcloudHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'iCloud Instructions'**
  String get cloudIcloudHelpTitle;

  /// No description provided for @cloudIcloudHelpPrerequisites.
  ///
  /// In en, this message translates to:
  /// **'Prerequisites'**
  String get cloudIcloudHelpPrerequisites;

  /// No description provided for @cloudIcloudHelpPrereq1.
  ///
  /// In en, this message translates to:
  /// **'1. Device is signed in with Apple ID'**
  String get cloudIcloudHelpPrereq1;

  /// No description provided for @cloudIcloudHelpPrereq2.
  ///
  /// In en, this message translates to:
  /// **'2. iCloud Drive is enabled'**
  String get cloudIcloudHelpPrereq2;

  /// No description provided for @cloudIcloudHelpPrereq3.
  ///
  /// In en, this message translates to:
  /// **'3. Device is connected to internet'**
  String get cloudIcloudHelpPrereq3;

  /// No description provided for @cloudIcloudHelpCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'How to Check iCloud Drive'**
  String get cloudIcloudHelpCheckTitle;

  /// No description provided for @cloudIcloudHelpCheck1.
  ///
  /// In en, this message translates to:
  /// **'1. Open Settings'**
  String get cloudIcloudHelpCheck1;

  /// No description provided for @cloudIcloudHelpCheck2.
  ///
  /// In en, this message translates to:
  /// **'2. Tap your Apple ID at the top'**
  String get cloudIcloudHelpCheck2;

  /// No description provided for @cloudIcloudHelpCheck3.
  ///
  /// In en, this message translates to:
  /// **'3. Tap iCloud'**
  String get cloudIcloudHelpCheck3;

  /// No description provided for @cloudIcloudHelpCheck4.
  ///
  /// In en, this message translates to:
  /// **'4. Make sure iCloud Drive is enabled'**
  String get cloudIcloudHelpCheck4;

  /// No description provided for @cloudIcloudHelpFaqTitle.
  ///
  /// In en, this message translates to:
  /// **'FAQ'**
  String get cloudIcloudHelpFaqTitle;

  /// No description provided for @cloudIcloudHelpFaq1.
  ///
  /// In en, this message translates to:
  /// **'If not available, check if iCloud Drive is enabled'**
  String get cloudIcloudHelpFaq1;

  /// No description provided for @cloudIcloudHelpFaq2.
  ///
  /// In en, this message translates to:
  /// **'First time use may take a few seconds to initialize'**
  String get cloudIcloudHelpFaq2;

  /// No description provided for @cloudIcloudHelpFaq3.
  ///
  /// In en, this message translates to:
  /// **'Data is stored in your private iCloud space'**
  String get cloudIcloudHelpFaq3;

  /// No description provided for @cloudIcloudHelpFaq4.
  ///
  /// In en, this message translates to:
  /// **'Devices with same Apple ID sync automatically'**
  String get cloudIcloudHelpFaq4;

  /// No description provided for @cloudIcloudHelpNote.
  ///
  /// In en, this message translates to:
  /// **'iCloud sync uses your Apple ID, no extra configuration needed'**
  String get cloudIcloudHelpNote;

  /// No description provided for @cloudSupabaseHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Supabase Setup Guide'**
  String get cloudSupabaseHelpTitle;

  /// No description provided for @cloudSupabaseHelpIntro.
  ///
  /// In en, this message translates to:
  /// **'What is Supabase'**
  String get cloudSupabaseHelpIntro;

  /// No description provided for @cloudSupabaseHelpIntro1.
  ///
  /// In en, this message translates to:
  /// **'Supabase is an open-source backend-as-a-service platform'**
  String get cloudSupabaseHelpIntro1;

  /// No description provided for @cloudSupabaseHelpIntro2.
  ///
  /// In en, this message translates to:
  /// **'Offers a free tier, sufficient for personal use'**
  String get cloudSupabaseHelpIntro2;

  /// No description provided for @cloudSupabaseHelpIntro3.
  ///
  /// In en, this message translates to:
  /// **'You have full control over your data'**
  String get cloudSupabaseHelpIntro3;

  /// No description provided for @cloudSupabaseHelpSteps.
  ///
  /// In en, this message translates to:
  /// **'Setup Steps'**
  String get cloudSupabaseHelpSteps;

  /// No description provided for @cloudSupabaseHelpStep1.
  ///
  /// In en, this message translates to:
  /// **'1. Visit supabase.com to create an account'**
  String get cloudSupabaseHelpStep1;

  /// No description provided for @cloudSupabaseHelpStep2.
  ///
  /// In en, this message translates to:
  /// **'2. Create a new project (select free tier)'**
  String get cloudSupabaseHelpStep2;

  /// No description provided for @cloudSupabaseHelpStep3.
  ///
  /// In en, this message translates to:
  /// **'3. Go to Project Settings > API'**
  String get cloudSupabaseHelpStep3;

  /// No description provided for @cloudSupabaseHelpStep4.
  ///
  /// In en, this message translates to:
  /// **'4. Copy Project URL and anon key'**
  String get cloudSupabaseHelpStep4;

  /// No description provided for @cloudSupabaseHelpStep5.
  ///
  /// In en, this message translates to:
  /// **'5. Paste them into the app configuration'**
  String get cloudSupabaseHelpStep5;

  /// No description provided for @cloudSupabaseHelpFaq.
  ///
  /// In en, this message translates to:
  /// **'FAQ'**
  String get cloudSupabaseHelpFaq;

  /// No description provided for @cloudSupabaseHelpFaq1.
  ///
  /// In en, this message translates to:
  /// **'Free tier includes 500MB storage'**
  String get cloudSupabaseHelpFaq1;

  /// No description provided for @cloudSupabaseHelpFaq2.
  ///
  /// In en, this message translates to:
  /// **'Data is encrypted and secure'**
  String get cloudSupabaseHelpFaq2;

  /// No description provided for @cloudSupabaseHelpFaq3.
  ///
  /// In en, this message translates to:
  /// **'Supports multi-device sync'**
  String get cloudSupabaseHelpFaq3;

  /// No description provided for @cloudSupabaseHelpNote.
  ///
  /// In en, this message translates to:
  /// **'After configuration, you need to register/login to use sync'**
  String get cloudSupabaseHelpNote;

  /// No description provided for @cloudDetailedTutorial.
  ///
  /// In en, this message translates to:
  /// **'Detailed Tutorial'**
  String get cloudDetailedTutorial;

  /// No description provided for @cloudWebdavHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'WebDAV Setup Guide'**
  String get cloudWebdavHelpTitle;

  /// No description provided for @cloudWebdavHelpIntro.
  ///
  /// In en, this message translates to:
  /// **'What is WebDAV'**
  String get cloudWebdavHelpIntro;

  /// No description provided for @cloudWebdavHelpIntro1.
  ///
  /// In en, this message translates to:
  /// **'WebDAV is a network file protocol'**
  String get cloudWebdavHelpIntro1;

  /// No description provided for @cloudWebdavHelpIntro2.
  ///
  /// In en, this message translates to:
  /// **'Supported by many cloud storage and NAS devices'**
  String get cloudWebdavHelpIntro2;

  /// No description provided for @cloudWebdavHelpIntro3.
  ///
  /// In en, this message translates to:
  /// **'Data is stored on your own server'**
  String get cloudWebdavHelpIntro3;

  /// No description provided for @cloudWebdavHelpProviders.
  ///
  /// In en, this message translates to:
  /// **'Supported Providers'**
  String get cloudWebdavHelpProviders;

  /// No description provided for @cloudWebdavHelpProvider1.
  ///
  /// In en, this message translates to:
  /// **'- Nutstore (recommended for China users)'**
  String get cloudWebdavHelpProvider1;

  /// No description provided for @cloudWebdavHelpProvider2.
  ///
  /// In en, this message translates to:
  /// **'- Nextcloud / ownCloud'**
  String get cloudWebdavHelpProvider2;

  /// No description provided for @cloudWebdavHelpProvider3.
  ///
  /// In en, this message translates to:
  /// **'- Synology / QNAP NAS'**
  String get cloudWebdavHelpProvider3;

  /// No description provided for @cloudWebdavHelpProvider4.
  ///
  /// In en, this message translates to:
  /// **'- Other WebDAV-compatible services'**
  String get cloudWebdavHelpProvider4;

  /// No description provided for @cloudWebdavHelpSteps.
  ///
  /// In en, this message translates to:
  /// **'Setup Steps (Nutstore example)'**
  String get cloudWebdavHelpSteps;

  /// No description provided for @cloudWebdavHelpStep1.
  ///
  /// In en, this message translates to:
  /// **'1. Login to Nutstore web version'**
  String get cloudWebdavHelpStep1;

  /// No description provided for @cloudWebdavHelpStep2.
  ///
  /// In en, this message translates to:
  /// **'2. Click account name > Account Info'**
  String get cloudWebdavHelpStep2;

  /// No description provided for @cloudWebdavHelpStep3.
  ///
  /// In en, this message translates to:
  /// **'3. Select Security Options tab'**
  String get cloudWebdavHelpStep3;

  /// No description provided for @cloudWebdavHelpStep4.
  ///
  /// In en, this message translates to:
  /// **'4. Add application password (for third-party apps)'**
  String get cloudWebdavHelpStep4;

  /// No description provided for @cloudWebdavHelpStep5.
  ///
  /// In en, this message translates to:
  /// **'5. Copy server address, account, and app password'**
  String get cloudWebdavHelpStep5;

  /// No description provided for @cloudWebdavHelpNote.
  ///
  /// In en, this message translates to:
  /// **'Use an app-specific password instead of your account password'**
  String get cloudWebdavHelpNote;

  /// No description provided for @cloudS3HelpTitle.
  ///
  /// In en, this message translates to:
  /// **'S3 Storage Setup Guide'**
  String get cloudS3HelpTitle;

  /// No description provided for @cloudS3HelpIntro.
  ///
  /// In en, this message translates to:
  /// **'What is S3'**
  String get cloudS3HelpIntro;

  /// No description provided for @cloudS3HelpIntro1.
  ///
  /// In en, this message translates to:
  /// **'S3 is a standard object storage protocol'**
  String get cloudS3HelpIntro1;

  /// No description provided for @cloudS3HelpIntro2.
  ///
  /// In en, this message translates to:
  /// **'Supported by many cloud providers'**
  String get cloudS3HelpIntro2;

  /// No description provided for @cloudS3HelpIntro3.
  ///
  /// In en, this message translates to:
  /// **'Data is stored on your chosen cloud service'**
  String get cloudS3HelpIntro3;

  /// No description provided for @cloudS3HelpProviders.
  ///
  /// In en, this message translates to:
  /// **'Supported Providers'**
  String get cloudS3HelpProviders;

  /// No description provided for @cloudS3HelpProvider1.
  ///
  /// In en, this message translates to:
  /// **'- AWS S3 (Amazon Web Services)'**
  String get cloudS3HelpProvider1;

  /// No description provided for @cloudS3HelpProvider2.
  ///
  /// In en, this message translates to:
  /// **'- Cloudflare R2 (free 10GB/month)'**
  String get cloudS3HelpProvider2;

  /// No description provided for @cloudS3HelpProvider3.
  ///
  /// In en, this message translates to:
  /// **'- Backblaze B2 (free 10GB)'**
  String get cloudS3HelpProvider3;

  /// No description provided for @cloudS3HelpProvider4.
  ///
  /// In en, this message translates to:
  /// **'- MinIO (self-hosted)'**
  String get cloudS3HelpProvider4;

  /// No description provided for @cloudS3HelpProvider5.
  ///
  /// In en, this message translates to:
  /// **'- Alibaba Cloud OSS'**
  String get cloudS3HelpProvider5;

  /// No description provided for @cloudS3HelpProvider6.
  ///
  /// In en, this message translates to:
  /// **'- Tencent Cloud COS'**
  String get cloudS3HelpProvider6;

  /// No description provided for @cloudS3HelpProvider7.
  ///
  /// In en, this message translates to:
  /// **'- Qiniu Kodo'**
  String get cloudS3HelpProvider7;

  /// No description provided for @cloudS3HelpSteps.
  ///
  /// In en, this message translates to:
  /// **'Setup Steps (Cloudflare R2 example)'**
  String get cloudS3HelpSteps;

  /// No description provided for @cloudS3HelpStep1.
  ///
  /// In en, this message translates to:
  /// **'1. Login to Cloudflare Dashboard'**
  String get cloudS3HelpStep1;

  /// No description provided for @cloudS3HelpStep2.
  ///
  /// In en, this message translates to:
  /// **'2. Go to R2 > Create Bucket'**
  String get cloudS3HelpStep2;

  /// No description provided for @cloudS3HelpStep3.
  ///
  /// In en, this message translates to:
  /// **'3. Go to R2 > Manage R2 API Tokens'**
  String get cloudS3HelpStep3;

  /// No description provided for @cloudS3HelpStep4.
  ///
  /// In en, this message translates to:
  /// **'4. Create API Token and copy credentials'**
  String get cloudS3HelpStep4;

  /// No description provided for @cloudS3HelpStep5.
  ///
  /// In en, this message translates to:
  /// **'5. Paste endpoint, access key, secret key, and bucket name'**
  String get cloudS3HelpStep5;

  /// No description provided for @cloudS3HelpNote.
  ///
  /// In en, this message translates to:
  /// **'Recommended: Cloudflare R2 offers 10GB free storage without egress fees'**
  String get cloudS3HelpNote;

  /// No description provided for @cloudStatusNotTested.
  ///
  /// In en, this message translates to:
  /// **'Not tested'**
  String get cloudStatusNotTested;

  /// No description provided for @cloudStatusNormal.
  ///
  /// In en, this message translates to:
  /// **'Connection normal'**
  String get cloudStatusNormal;

  /// No description provided for @cloudStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Connection failed'**
  String get cloudStatusFailed;

  /// No description provided for @cloudCannotOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Cannot open link'**
  String get cloudCannotOpenLink;

  /// No description provided for @cloudErrorAuthFailed.
  ///
  /// In en, this message translates to:
  /// **'Authentication failed: Invalid API Key'**
  String get cloudErrorAuthFailed;

  /// No description provided for @cloudErrorServerStatus.
  ///
  /// In en, this message translates to:
  /// **'Server returned status code {code}'**
  String cloudErrorServerStatus(String code);

  /// No description provided for @cloudErrorWebdavNotSupported.
  ///
  /// In en, this message translates to:
  /// **'Server does not support WebDAV protocol'**
  String get cloudErrorWebdavNotSupported;

  /// No description provided for @cloudErrorAuthFailedCredentials.
  ///
  /// In en, this message translates to:
  /// **'Authentication failed: Incorrect username or password'**
  String get cloudErrorAuthFailedCredentials;

  /// No description provided for @cloudErrorAccessDenied.
  ///
  /// In en, this message translates to:
  /// **'Access denied: Please check permissions'**
  String get cloudErrorAccessDenied;

  /// No description provided for @cloudErrorPathNotFound.
  ///
  /// In en, this message translates to:
  /// **'Server path not found: {path}'**
  String cloudErrorPathNotFound(String path);

  /// No description provided for @cloudErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network error: {message}'**
  String cloudErrorNetwork(String message);

  /// No description provided for @cloudTestSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Test Successful'**
  String get cloudTestSuccessTitle;

  /// No description provided for @cloudTestSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Connection normal, configuration valid'**
  String get cloudTestSuccessMessage;

  /// No description provided for @cloudTestFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Test Failed'**
  String get cloudTestFailedTitle;

  /// No description provided for @cloudTestFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Connection failed'**
  String get cloudTestFailedMessage;

  /// No description provided for @cloudTestErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Test Error'**
  String get cloudTestErrorTitle;

  /// No description provided for @cloudSwitchConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch Cloud Service'**
  String get cloudSwitchConfirmTitle;

  /// No description provided for @cloudSwitchConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Switching cloud service will log out current account. Confirm switch?'**
  String get cloudSwitchConfirmMessage;

  /// No description provided for @cloudSwitchFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch Failed'**
  String get cloudSwitchFailedTitle;

  /// No description provided for @cloudSwitchFailedConfigMissing.
  ///
  /// In en, this message translates to:
  /// **'Please configure this cloud service first'**
  String get cloudSwitchFailedConfigMissing;

  /// No description provided for @cloudConfigInvalidTitle.
  ///
  /// In en, this message translates to:
  /// **'Invalid Configuration'**
  String get cloudConfigInvalidTitle;

  /// No description provided for @cloudConfigInvalidMessage.
  ///
  /// In en, this message translates to:
  /// **'Please fill in complete information'**
  String get cloudConfigInvalidMessage;

  /// No description provided for @cloudSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Save Failed'**
  String get cloudSaveFailed;

  /// No description provided for @cloudSwitchedTo.
  ///
  /// In en, this message translates to:
  /// **'Switched to {type}'**
  String cloudSwitchedTo(String type);

  /// No description provided for @cloudConfigureSupabaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Configure Supabase'**
  String get cloudConfigureSupabaseTitle;

  /// No description provided for @cloudConfigureWebdavTitle.
  ///
  /// In en, this message translates to:
  /// **'Configure WebDAV'**
  String get cloudConfigureWebdavTitle;

  /// No description provided for @cloudConfigureS3Title.
  ///
  /// In en, this message translates to:
  /// **'Configure S3'**
  String get cloudConfigureS3Title;

  /// No description provided for @cloudSupabaseAnonKeyHintLong.
  ///
  /// In en, this message translates to:
  /// **'Paste complete anon key'**
  String get cloudSupabaseAnonKeyHintLong;

  /// No description provided for @cloudWebdavRemotePathHelp.
  ///
  /// In en, this message translates to:
  /// **'Remote directory path for data storage'**
  String get cloudWebdavRemotePathHelp;

  /// No description provided for @cloudWebdavRemotePathLabel.
  ///
  /// In en, this message translates to:
  /// **'Remote Path'**
  String get cloudWebdavRemotePathLabel;

  /// No description provided for @cloudWebdavRemotePathHelperText.
  ///
  /// In en, this message translates to:
  /// **'Remote directory path for data storage'**
  String get cloudWebdavRemotePathHelperText;

  /// No description provided for @accountsTitle.
  ///
  /// In en, this message translates to:
  /// **'Asset Management'**
  String get accountsTitle;

  /// No description provided for @accountsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No accounts yet, tap the top right to add'**
  String get accountsEmptyMessage;

  /// No description provided for @accountAddTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add Account'**
  String get accountAddTooltip;

  /// No description provided for @accountAddButton.
  ///
  /// In en, this message translates to:
  /// **'Add Account'**
  String get accountAddButton;

  /// No description provided for @accountBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get accountBalance;

  /// No description provided for @accountUpdateBalance.
  ///
  /// In en, this message translates to:
  /// **'Update Balance'**
  String get accountUpdateBalance;

  /// No description provided for @accountBalanceAdjustmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm balance change'**
  String get accountBalanceAdjustmentTitle;

  /// No description provided for @accountBalanceAdjustmentChooseAction.
  ///
  /// In en, this message translates to:
  /// **'Choose how to save this balance change'**
  String get accountBalanceAdjustmentChooseAction;

  /// No description provided for @accountBalanceAdjustmentOnly.
  ///
  /// In en, this message translates to:
  /// **'Balance only'**
  String get accountBalanceAdjustmentOnly;

  /// No description provided for @accountBalanceAdjustmentOnlyMessage.
  ///
  /// In en, this message translates to:
  /// **'No transaction will be created. Historical balance trends will use the new balance as their baseline.'**
  String get accountBalanceAdjustmentOnlyMessage;

  /// No description provided for @accountBalanceAdjustmentCreate.
  ///
  /// In en, this message translates to:
  /// **'Create transaction'**
  String get accountBalanceAdjustmentCreate;

  /// No description provided for @accountBalanceAdjustmentCreateMessage.
  ///
  /// In en, this message translates to:
  /// **'Also add a regular income or expense under the Balance category, included in income, expense, and budget statistics.'**
  String get accountBalanceAdjustmentCreateMessage;

  /// No description provided for @accountBalanceAdjustmentConfirmOnly.
  ///
  /// In en, this message translates to:
  /// **'Confirm balance only'**
  String get accountBalanceAdjustmentConfirmOnly;

  /// No description provided for @accountBalanceAdjustmentConfirmCreate.
  ///
  /// In en, this message translates to:
  /// **'Confirm and create transaction'**
  String get accountBalanceAdjustmentConfirmCreate;

  /// No description provided for @accountBalanceCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current balance'**
  String get accountBalanceCurrent;

  /// No description provided for @accountBalanceAfterAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Adjusted balance'**
  String get accountBalanceAfterAdjustment;

  /// No description provided for @accountBalanceDifference.
  ///
  /// In en, this message translates to:
  /// **'Difference'**
  String get accountBalanceDifference;

  /// No description provided for @accountBalanceUnchanged.
  ///
  /// In en, this message translates to:
  /// **'The balance has not changed'**
  String get accountBalanceUnchanged;

  /// No description provided for @accountEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Account'**
  String get accountEditTitle;

  /// No description provided for @accountNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New Account'**
  String get accountNewTitle;

  /// No description provided for @accountNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Account Name'**
  String get accountNameLabel;

  /// No description provided for @accountNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g.: ICBC, Alipay, etc.'**
  String get accountNameHint;

  /// No description provided for @accountNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter account name'**
  String get accountNameRequired;

  /// No description provided for @accountNameDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Account name already exists, please use a different name'**
  String get accountNameDuplicate;

  /// No description provided for @accountTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Account Type'**
  String get accountTypeLabel;

  /// No description provided for @accountTypeCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get accountTypeCash;

  /// No description provided for @accountTypeBankCard.
  ///
  /// In en, this message translates to:
  /// **'Bank Card'**
  String get accountTypeBankCard;

  /// No description provided for @accountTypeCreditCard.
  ///
  /// In en, this message translates to:
  /// **'Credit Card'**
  String get accountTypeCreditCard;

  /// No description provided for @accountTypeAlipay.
  ///
  /// In en, this message translates to:
  /// **'Alipay'**
  String get accountTypeAlipay;

  /// No description provided for @accountTypeWechat.
  ///
  /// In en, this message translates to:
  /// **'WeChat'**
  String get accountTypeWechat;

  /// No description provided for @accountTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get accountTypeOther;

  /// No description provided for @accountInitialBalance.
  ///
  /// In en, this message translates to:
  /// **'Initial Balance'**
  String get accountInitialBalance;

  /// No description provided for @accountInitialBalanceHint.
  ///
  /// In en, this message translates to:
  /// **'Enter initial balance (optional)'**
  String get accountInitialBalanceHint;

  /// No description provided for @accountDeleteWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Delete'**
  String get accountDeleteWarningTitle;

  /// No description provided for @accountDeleteWarningMessage.
  ///
  /// In en, this message translates to:
  /// **'This account has {count} related transactions. After deletion, account information in transaction records will be cleared. Confirm deletion?'**
  String accountDeleteWarningMessage(int count);

  /// No description provided for @accountDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm to delete this account?'**
  String get accountDeleteConfirm;

  /// No description provided for @accountSelectTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Account'**
  String get accountSelectTitle;

  /// No description provided for @accountNone.
  ///
  /// In en, this message translates to:
  /// **'No Account'**
  String get accountNone;

  /// No description provided for @accountsEnableFeature.
  ///
  /// In en, this message translates to:
  /// **'Enable Account Feature'**
  String get accountsEnableFeature;

  /// No description provided for @accountHide.
  ///
  /// In en, this message translates to:
  /// **'Hide account'**
  String get accountHide;

  /// No description provided for @accountUnhide.
  ///
  /// In en, this message translates to:
  /// **'Restore account'**
  String get accountUnhide;

  /// No description provided for @accountRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get accountRestore;

  /// No description provided for @accountHiddenTag.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get accountHiddenTag;

  /// No description provided for @accountHiddenSection.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get accountHiddenSection;

  /// No description provided for @accountHiddenSectionSummary.
  ///
  /// In en, this message translates to:
  /// **'{count} hidden · {total}'**
  String accountHiddenSectionSummary(int count, String total);

  /// No description provided for @accountHideConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Hide this account?'**
  String get accountHideConfirmTitle;

  /// No description provided for @accountHideConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'It won\'t be selectable for new records; history and balance are kept and you can restore it anytime.'**
  String get accountHideConfirmBody;

  /// No description provided for @accountHideRecurringWarn.
  ///
  /// In en, this message translates to:
  /// **'{count} recurring bills use this account; they\'ll be skipped while hidden.'**
  String accountHideRecurringWarn(int count);

  /// No description provided for @accountHideClearedDefault.
  ///
  /// In en, this message translates to:
  /// **'Cleared its default-account setting'**
  String get accountHideClearedDefault;

  /// No description provided for @accountHiddenToast.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get accountHiddenToast;

  /// No description provided for @accountRestoredToast.
  ///
  /// In en, this message translates to:
  /// **'Restored'**
  String get accountRestoredToast;

  /// No description provided for @privacyOpenSourceUrlError.
  ///
  /// In en, this message translates to:
  /// **'Cannot open link'**
  String get privacyOpenSourceUrlError;

  /// No description provided for @updateCorruptedFileTitle.
  ///
  /// In en, this message translates to:
  /// **'Corrupted Installation Package'**
  String get updateCorruptedFileTitle;

  /// No description provided for @updateCorruptedFileMessage.
  ///
  /// In en, this message translates to:
  /// **'The previously downloaded installation package is incomplete or corrupted. Delete and re-download?'**
  String get updateCorruptedFileMessage;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to BeeCount'**
  String get welcomeTitle;

  /// No description provided for @welcomeDescription.
  ///
  /// In en, this message translates to:
  /// **'An accounting app that truly respects your privacy'**
  String get welcomeDescription;

  /// No description provided for @welcomeCurrencyDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose your preferred currency, you can change it anytime in settings'**
  String get welcomeCurrencyDescription;

  /// No description provided for @welcomeCreateDefaultLedger.
  ///
  /// In en, this message translates to:
  /// **'Create a default ledger'**
  String get welcomeCreateDefaultLedger;

  /// No description provided for @welcomePrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Open Source · Community Driven'**
  String get welcomePrivacyTitle;

  /// No description provided for @welcomePrivacyFeature1.
  ///
  /// In en, this message translates to:
  /// **'100% open source code, supervised by community'**
  String get welcomePrivacyFeature1;

  /// No description provided for @welcomePrivacyFeature2.
  ///
  /// In en, this message translates to:
  /// **'No privacy concerns, data stored locally'**
  String get welcomePrivacyFeature2;

  /// No description provided for @welcomeOpenSourceFeature1.
  ///
  /// In en, this message translates to:
  /// **'Active developer community, continuous improvement'**
  String get welcomeOpenSourceFeature1;

  /// No description provided for @welcomeViewGitHub.
  ///
  /// In en, this message translates to:
  /// **'Visit GitHub Repository'**
  String get welcomeViewGitHub;

  /// No description provided for @welcomeCloudSyncTitle.
  ///
  /// In en, this message translates to:
  /// **'Optional Cloud Sync'**
  String get welcomeCloudSyncTitle;

  /// No description provided for @welcomeCloudSyncDescription.
  ///
  /// In en, this message translates to:
  /// **'BeeCount supports multiple sync methods - your data, your control'**
  String get welcomeCloudSyncDescription;

  /// No description provided for @welcomeCloudSyncFeature1.
  ///
  /// In en, this message translates to:
  /// **'Completely offline usage, no cloud needed'**
  String get welcomeCloudSyncFeature1;

  /// No description provided for @welcomeCloudSyncFeature2.
  ///
  /// In en, this message translates to:
  /// **'BeeCount Cloud self-hosted (real-time multi-device + Web UI)'**
  String get welcomeCloudSyncFeature2;

  /// No description provided for @welcomeCloudSyncFeature3.
  ///
  /// In en, this message translates to:
  /// **'Or pick iCloud / WebDAV / Supabase / S3'**
  String get welcomeCloudSyncFeature3;

  /// No description provided for @widgetManagement.
  ///
  /// In en, this message translates to:
  /// **'Home Screen Widget'**
  String get widgetManagement;

  /// No description provided for @widgetManagementDesc.
  ///
  /// In en, this message translates to:
  /// **'Quick view of income and expenses on home screen'**
  String get widgetManagementDesc;

  /// No description provided for @widgetPreview.
  ///
  /// In en, this message translates to:
  /// **'Widget Preview'**
  String get widgetPreview;

  /// No description provided for @widgetPreviewDesc.
  ///
  /// In en, this message translates to:
  /// **'Widget automatically displays actual data from current ledger, theme color follows app settings'**
  String get widgetPreviewDesc;

  /// No description provided for @widgetGalleryTitle.
  ///
  /// In en, this message translates to:
  /// **'Widget Gallery'**
  String get widgetGalleryTitle;

  /// No description provided for @widgetGalleryDesc.
  ///
  /// In en, this message translates to:
  /// **'Previews use sample data — the real widget shows your current ledger and follows your theme color.'**
  String get widgetGalleryDesc;

  /// No description provided for @widgetGalleryGlanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get widgetGalleryGlanceTitle;

  /// No description provided for @widgetGalleryGlanceDesc.
  ///
  /// In en, this message translates to:
  /// **'Today\'s and this month\'s income and expenses at a glance'**
  String get widgetGalleryGlanceDesc;

  /// No description provided for @widgetGalleryNetWorthDesc.
  ///
  /// In en, this message translates to:
  /// **'Total assets, liabilities and net worth trend'**
  String get widgetGalleryNetWorthDesc;

  /// No description provided for @widgetGalleryQuickAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick Add'**
  String get widgetGalleryQuickAddTitle;

  /// No description provided for @widgetGalleryQuickAddDesc.
  ///
  /// In en, this message translates to:
  /// **'See your frequent categories and tap to add an expense.'**
  String get widgetGalleryQuickAddDesc;

  /// No description provided for @widgetGalleryBudgetDesc.
  ///
  /// In en, this message translates to:
  /// **'Track your budget progress at a glance'**
  String get widgetGalleryBudgetDesc;

  /// No description provided for @widgetGalleryRecentDesc.
  ///
  /// In en, this message translates to:
  /// **'See your latest transactions'**
  String get widgetGalleryRecentDesc;

  /// No description provided for @widgetGalleryDashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get widgetGalleryDashboardTitle;

  /// No description provided for @widgetDashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get widgetDashboardTitle;

  /// No description provided for @widgetGalleryDashboardDesc.
  ///
  /// In en, this message translates to:
  /// **'Income, trend and recent transactions in one view'**
  String get widgetGalleryDashboardDesc;

  /// No description provided for @widgetGalleryConsumptionRhythmDesc.
  ///
  /// In en, this message translates to:
  /// **'See your spending pace across the last 30 days'**
  String get widgetGalleryConsumptionRhythmDesc;

  /// No description provided for @widgetGalleryBeeTrailDesc.
  ///
  /// In en, this message translates to:
  /// **'Build a gentle daily recording habit'**
  String get widgetGalleryBeeTrailDesc;

  /// No description provided for @widgetSizeSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get widgetSizeSmall;

  /// No description provided for @widgetSizeMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get widgetSizeMedium;

  /// No description provided for @widgetSizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get widgetSizeLarge;

  /// No description provided for @howToAddWidget.
  ///
  /// In en, this message translates to:
  /// **'How to Add Widget'**
  String get howToAddWidget;

  /// No description provided for @iosWidgetStep1.
  ///
  /// In en, this message translates to:
  /// **'Long press on home screen blank area to enter edit mode'**
  String get iosWidgetStep1;

  /// No description provided for @iosWidgetStep2.
  ///
  /// In en, this message translates to:
  /// **'Tap the \"+\" button in upper left corner'**
  String get iosWidgetStep2;

  /// No description provided for @iosWidgetStep3.
  ///
  /// In en, this message translates to:
  /// **'Search and select \"BeeCount\"'**
  String get iosWidgetStep3;

  /// No description provided for @iosWidgetStep4.
  ///
  /// In en, this message translates to:
  /// **'Choose a size and add the widget to your Home Screen'**
  String get iosWidgetStep4;

  /// No description provided for @androidWidgetStep1.
  ///
  /// In en, this message translates to:
  /// **'Long press on home screen blank area'**
  String get androidWidgetStep1;

  /// No description provided for @androidWidgetStep2.
  ///
  /// In en, this message translates to:
  /// **'Select \"Widgets\"'**
  String get androidWidgetStep2;

  /// No description provided for @androidWidgetStep3.
  ///
  /// In en, this message translates to:
  /// **'Find and long press \"BeeCount\" widget'**
  String get androidWidgetStep3;

  /// No description provided for @androidWidgetStep4.
  ///
  /// In en, this message translates to:
  /// **'Drag to suitable position on home screen'**
  String get androidWidgetStep4;

  /// No description provided for @aboutWidget.
  ///
  /// In en, this message translates to:
  /// **'About Widget'**
  String get aboutWidget;

  /// No description provided for @widgetDescription.
  ///
  /// In en, this message translates to:
  /// **'Widgets show your latest ledger snapshot. When BeeCount follows the system, the widget can switch its language and appearance on the Home Screen.'**
  String get widgetDescription;

  /// No description provided for @widgetQuickEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick Entry'**
  String get widgetQuickEntryTitle;

  /// No description provided for @widgetQuickEntryDesc.
  ///
  /// In en, this message translates to:
  /// **'On the medium Overview widget, tap the left side to add an expense or the right side to add income. Tap Quick Add to enter an expense. For a transfer, use beecount://new?type=transfer in Shortcuts.'**
  String get widgetQuickEntryDesc;

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'BeeCount'**
  String get appName;

  /// No description provided for @monthSuffix.
  ///
  /// In en, this message translates to:
  /// **''**
  String get monthSuffix;

  /// No description provided for @todayExpense.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Expense'**
  String get todayExpense;

  /// No description provided for @todayIncome.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Income'**
  String get todayIncome;

  /// No description provided for @monthExpense.
  ///
  /// In en, this message translates to:
  /// **'Month\'s Expense'**
  String get monthExpense;

  /// No description provided for @monthIncome.
  ///
  /// In en, this message translates to:
  /// **'Month\'s Income'**
  String get monthIncome;

  /// No description provided for @autoScreenshotBilling.
  ///
  /// In en, this message translates to:
  /// **'Auto Screenshot Billing'**
  String get autoScreenshotBilling;

  /// No description provided for @autoScreenshotBillingDesc.
  ///
  /// In en, this message translates to:
  /// **'Auto-recognize payment info from screenshots'**
  String get autoScreenshotBillingDesc;

  /// No description provided for @autoScreenshotBillingTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto Screenshot Billing'**
  String get autoScreenshotBillingTitle;

  /// No description provided for @featureDescription.
  ///
  /// In en, this message translates to:
  /// **'Feature Description'**
  String get featureDescription;

  /// No description provided for @featureDescriptionContent.
  ///
  /// In en, this message translates to:
  /// **'After taking a screenshot of payment page, the system will automatically recognize amount and merchant info, and create expense record.\n\n⚡ Recognition speed: 2-3 seconds (may be longer on some devices)\n🤖 Smart category matching\n📝 Auto-fill notes\n\n⚠️ Note:\n• Different devices have different screenshot save speeds, delay may be 5-10 seconds\n• May not work on some devices, depending on system implementation\n• Recognized screenshots will be skipped automatically\n• Due to Android Scoped Storage restrictions (Android 10+), apps cannot delete system screenshots. Manual cleanup required'**
  String get featureDescriptionContent;

  /// No description provided for @autoBilling.
  ///
  /// In en, this message translates to:
  /// **'Auto Billing'**
  String get autoBilling;

  /// No description provided for @enabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get enabled;

  /// No description provided for @disabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get disabled;

  /// No description provided for @photosPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Photos permission required for screenshot monitoring'**
  String get photosPermissionRequired;

  /// No description provided for @enableSuccess.
  ///
  /// In en, this message translates to:
  /// **'Auto billing enabled'**
  String get enableSuccess;

  /// No description provided for @disableSuccess.
  ///
  /// In en, this message translates to:
  /// **'Auto billing disabled'**
  String get disableSuccess;

  /// No description provided for @autoBillingBatteryTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep Running in Background'**
  String get autoBillingBatteryTitle;

  /// No description provided for @autoBillingBatteryGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'Battery Optimization Settings'**
  String get autoBillingBatteryGuideTitle;

  /// No description provided for @autoBillingBatteryDesc.
  ///
  /// In en, this message translates to:
  /// **'Auto billing requires the app to keep running in the background. Some phones automatically clean background apps when locked, which may cause auto billing to fail. It is recommended to disable battery optimization to ensure proper functionality.'**
  String get autoBillingBatteryDesc;

  /// No description provided for @autoBillingCheckBattery.
  ///
  /// In en, this message translates to:
  /// **'Check Battery Optimization'**
  String get autoBillingCheckBattery;

  /// No description provided for @autoBillingBatteryWarning.
  ///
  /// In en, this message translates to:
  /// **'⚠️ Battery optimization is not disabled. The app may be automatically cleaned by the system, causing auto billing to fail. Please tap the \"Settings\" button above to disable battery optimization.'**
  String get autoBillingBatteryWarning;

  /// No description provided for @enableFailed.
  ///
  /// In en, this message translates to:
  /// **'Enable failed'**
  String get enableFailed;

  /// No description provided for @disableFailed.
  ///
  /// In en, this message translates to:
  /// **'Disable failed'**
  String get disableFailed;

  /// No description provided for @iosAutoFeatureDesc.
  ///
  /// In en, this message translates to:
  /// **'Use iOS \"Shortcuts\" app to automatically identify payment information from screenshots and create transactions. Once set up, it will automatically trigger on every screenshot.'**
  String get iosAutoFeatureDesc;

  /// No description provided for @iosAutoShortcutConfigTitle.
  ///
  /// In en, this message translates to:
  /// **'Configuration Steps:'**
  String get iosAutoShortcutConfigTitle;

  /// No description provided for @iosAutoShortcutStep1.
  ///
  /// In en, this message translates to:
  /// **'Open \"Shortcuts\" app, tap \"+\" in top right to create new shortcut'**
  String get iosAutoShortcutStep1;

  /// No description provided for @iosAutoShortcutStep2.
  ///
  /// In en, this message translates to:
  /// **'Add \"Take Screenshot\" action'**
  String get iosAutoShortcutStep2;

  /// No description provided for @iosAutoShortcutStep3.
  ///
  /// In en, this message translates to:
  /// **'Search and add \"BeeCount - Auto Billing\" action'**
  String get iosAutoShortcutStep3;

  /// No description provided for @iosAutoShortcutStep4.
  ///
  /// In en, this message translates to:
  /// **'Set the screenshot parameter of \"BeeCount\" to the previous \"Screenshot\"'**
  String get iosAutoShortcutStep4;

  /// No description provided for @iosAutoShortcutStep5.
  ///
  /// In en, this message translates to:
  /// **'(Optional) Go to Settings > Accessibility > Touch > Back Tap, bind this shortcut'**
  String get iosAutoShortcutStep5;

  /// No description provided for @iosAutoShortcutStep6.
  ///
  /// In en, this message translates to:
  /// **'Done! Double tap phone back during payment for quick billing'**
  String get iosAutoShortcutStep6;

  /// No description provided for @iosAutoShortcutRecommendedTip.
  ///
  /// In en, this message translates to:
  /// **'✅ Recommended: After binding the shortcut to \"Back Tap\", double tap phone back during payment to auto-screenshot and recognize billing, no manual screenshot needed.'**
  String get iosAutoShortcutRecommendedTip;

  /// No description provided for @iosAutoBackTapTitle.
  ///
  /// In en, this message translates to:
  /// **'💡 Double Tap Back to Trigger (Recommended)'**
  String get iosAutoBackTapTitle;

  /// No description provided for @iosAutoBackTapDesc.
  ///
  /// In en, this message translates to:
  /// **'Settings > Accessibility > Touch > Back Tap\n• Select \"Double Tap\" or \"Triple Tap\"\n• Choose the shortcut you just created\n• After setup, double tap phone back during payment to auto-record, no screenshot needed'**
  String get iosAutoBackTapDesc;

  /// No description provided for @iosAutoTutorialTitle.
  ///
  /// In en, this message translates to:
  /// **'Video Tutorial'**
  String get iosAutoTutorialTitle;

  /// No description provided for @iosAutoTutorialDesc.
  ///
  /// In en, this message translates to:
  /// **'Watch detailed setup video tutorial'**
  String get iosAutoTutorialDesc;

  /// No description provided for @iosAutoImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Get Shortcut in One Tap'**
  String get iosAutoImportTitle;

  /// No description provided for @iosAutoImportDesc.
  ///
  /// In en, this message translates to:
  /// **'Tap the button below to import the ready-made \"Screenshot → Auto Billing\" shortcut — no need to add the \"Take Screenshot\" action or connect parameters manually. After importing, binding it to \"Back Tap\" is recommended.'**
  String get iosAutoImportDesc;

  /// No description provided for @iosAutoImportButton.
  ///
  /// In en, this message translates to:
  /// **'Get Shortcut'**
  String get iosAutoImportButton;

  /// No description provided for @iosAutoImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the shortcut link. Check your connection and try again.'**
  String get iosAutoImportFailed;

  /// No description provided for @iosAutoManualConfigTitle.
  ///
  /// In en, this message translates to:
  /// **'Manual Setup (Advanced)'**
  String get iosAutoManualConfigTitle;

  /// No description provided for @iosAutoManualConfigDesc.
  ///
  /// In en, this message translates to:
  /// **'If one-tap import isn\'t available, follow these steps to create the shortcut manually.'**
  String get iosAutoManualConfigDesc;

  /// No description provided for @aiSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Assistant'**
  String get aiSettingsTitle;

  /// No description provided for @aiSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage AI providers and capability bindings'**
  String get aiSettingsSubtitle;

  /// No description provided for @aiEnableTitle.
  ///
  /// In en, this message translates to:
  /// **'Enable AI Assistant'**
  String get aiEnableTitle;

  /// No description provided for @aiEnableSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use AI vision to recognize bill screenshots, extract amount, merchant, time, and support natural language conversation'**
  String get aiEnableSubtitle;

  /// No description provided for @aiEnableToastOn.
  ///
  /// In en, this message translates to:
  /// **'AI Assistant enabled'**
  String get aiEnableToastOn;

  /// No description provided for @aiEnableToastOff.
  ///
  /// In en, this message translates to:
  /// **'AI Assistant disabled'**
  String get aiEnableToastOff;

  /// No description provided for @aiStrategyTitle.
  ///
  /// In en, this message translates to:
  /// **'Execution Strategy'**
  String get aiStrategyTitle;

  /// No description provided for @aiStrategyLocalFirst.
  ///
  /// In en, this message translates to:
  /// **'Local First (Recommended)'**
  String get aiStrategyLocalFirst;

  /// No description provided for @aiStrategyCloudFirst.
  ///
  /// In en, this message translates to:
  /// **'Cloud First'**
  String get aiStrategyCloudFirst;

  /// No description provided for @aiStrategyCloudFirstDesc.
  ///
  /// In en, this message translates to:
  /// **'Use cloud API first, downgrade to local if failed'**
  String get aiStrategyCloudFirstDesc;

  /// No description provided for @aiStrategyLocalOnly.
  ///
  /// In en, this message translates to:
  /// **'Local Only'**
  String get aiStrategyLocalOnly;

  /// No description provided for @aiStrategyCloudOnly.
  ///
  /// In en, this message translates to:
  /// **'Cloud Only'**
  String get aiStrategyCloudOnly;

  /// No description provided for @aiStrategyCloudOnlyDesc.
  ///
  /// In en, this message translates to:
  /// **'Use cloud API only, no model download'**
  String get aiStrategyCloudOnlyDesc;

  /// No description provided for @aiStrategyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Local model in training, coming soon'**
  String get aiStrategyUnavailable;

  /// No description provided for @aiStrategySwitched.
  ///
  /// In en, this message translates to:
  /// **'Switched to: {strategy}'**
  String aiStrategySwitched(String strategy);

  /// No description provided for @aiCloudApiKeyHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your Zhipu AI API Key'**
  String get aiCloudApiKeyHint;

  /// No description provided for @aiCloudApiKeyHintCustom.
  ///
  /// In en, this message translates to:
  /// **'Enter API Key'**
  String get aiCloudApiKeyHintCustom;

  /// No description provided for @aiCloudApiKeyHelper.
  ///
  /// In en, this message translates to:
  /// **'Get an API Key from your chosen provider; pricing and quotas are set by the provider'**
  String get aiCloudApiKeyHelper;

  /// No description provided for @aiCloudApiGetKey.
  ///
  /// In en, this message translates to:
  /// **'Get API Key'**
  String get aiCloudApiGetKey;

  /// No description provided for @aiCloudApiTutorial.
  ///
  /// In en, this message translates to:
  /// **'Tutorial'**
  String get aiCloudApiTutorial;

  /// No description provided for @aiCloudApiTestKey.
  ///
  /// In en, this message translates to:
  /// **'Test Connection'**
  String get aiCloudApiTestKey;

  /// No description provided for @aiChatConfigWarning.
  ///
  /// In en, this message translates to:
  /// **'AI provider not configured. Please add and bind one in Settings'**
  String get aiChatConfigWarning;

  /// No description provided for @aiChatGoToSettings.
  ///
  /// In en, this message translates to:
  /// **'Go to Settings'**
  String get aiChatGoToSettings;

  /// No description provided for @aiOcrRecognizing.
  ///
  /// In en, this message translates to:
  /// **'Recognizing bill...'**
  String get aiOcrRecognizing;

  /// No description provided for @aiOcrNoAmount.
  ///
  /// In en, this message translates to:
  /// **'No valid amount recognized, please add manually'**
  String get aiOcrNoAmount;

  /// No description provided for @aiNotConfiguredHint.
  ///
  /// In en, this message translates to:
  /// **'AI service not configured. Go to \"Me → AI Settings\" to set up.'**
  String get aiNotConfiguredHint;

  /// No description provided for @aiOcrCheckLog.
  ///
  /// In en, this message translates to:
  /// **'Recognition failed. Check logs for details.'**
  String get aiOcrCheckLog;

  /// No description provided for @aiOcrNoBill.
  ///
  /// In en, this message translates to:
  /// **'No bill recognized. Make sure the image is a bill, then try again.'**
  String get aiOcrNoBill;

  /// No description provided for @aiNotConfiguredNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'❌ Cannot recognize screenshot'**
  String get aiNotConfiguredNotificationTitle;

  /// No description provided for @aiNotConfiguredNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'AI service not configured. Tap to set up.'**
  String get aiNotConfiguredNotificationBody;

  /// No description provided for @autoBillingNotifyDetectedTitle.
  ///
  /// In en, this message translates to:
  /// **'✅ Screenshot detected'**
  String get autoBillingNotifyDetectedTitle;

  /// No description provided for @autoBillingNotifyWaitingFileBody.
  ///
  /// In en, this message translates to:
  /// **'Waiting for file to be written...'**
  String get autoBillingNotifyWaitingFileBody;

  /// No description provided for @autoBillingNotifyRecognizingScreenshotTitle.
  ///
  /// In en, this message translates to:
  /// **'Recognizing screenshot...'**
  String get autoBillingNotifyRecognizingScreenshotTitle;

  /// No description provided for @autoBillingNotifyVisionAnalyzingBody.
  ///
  /// In en, this message translates to:
  /// **'Calling AI vision to analyze payment info, please wait'**
  String get autoBillingNotifyVisionAnalyzingBody;

  /// No description provided for @autoBillingNotifyRecognizingTextTitle.
  ///
  /// In en, this message translates to:
  /// **'⏳ Recognizing'**
  String get autoBillingNotifyRecognizingTextTitle;

  /// No description provided for @autoBillingNotifyTextAnalyzingBody.
  ///
  /// In en, this message translates to:
  /// **'Calling AI to parse payment info...'**
  String get autoBillingNotifyTextAnalyzingBody;

  /// No description provided for @autoBillingNotifyRecognizeFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'❌ Recognition failed'**
  String get autoBillingNotifyRecognizeFailedTitle;

  /// No description provided for @autoBillingNotifyRecognizeFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Could not extract billing info from screenshot. Check AI config or the image.'**
  String get autoBillingNotifyRecognizeFailedBody;

  /// No description provided for @autoBillingNotifyNoBillTitle.
  ///
  /// In en, this message translates to:
  /// **'No bill found'**
  String get autoBillingNotifyNoBillTitle;

  /// No description provided for @autoBillingNotifyNoBillBody.
  ///
  /// In en, this message translates to:
  /// **'No billing info found in this screenshot — it may not be a bill.'**
  String get autoBillingNotifyNoBillBody;

  /// No description provided for @autoBillingNotifyFileUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Recognition failed'**
  String get autoBillingNotifyFileUnavailableTitle;

  /// No description provided for @autoBillingNotifyFileUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'Screenshot file is not available'**
  String get autoBillingNotifyFileUnavailableBody;

  /// No description provided for @autoBillingNotifyNoLedgerTitle.
  ///
  /// In en, this message translates to:
  /// **'❌ Auto billing failed'**
  String get autoBillingNotifyNoLedgerTitle;

  /// No description provided for @autoBillingNotifyNoLedgerBody.
  ///
  /// In en, this message translates to:
  /// **'No ledger available. Please create one first.'**
  String get autoBillingNotifyNoLedgerBody;

  /// No description provided for @autoBillingNotifyNoAmountBody.
  ///
  /// In en, this message translates to:
  /// **'Could not recognize the amount'**
  String get autoBillingNotifyNoAmountBody;

  /// No description provided for @autoBillingNotifyCreateFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'❌ Failed to create'**
  String get autoBillingNotifyCreateFailedTitle;

  /// No description provided for @autoBillingNotifyCreateFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Could not create transaction record'**
  String get autoBillingNotifyCreateFailedBody;

  /// No description provided for @autoBillingNotifyProcessFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'❌ Processing failed'**
  String get autoBillingNotifyProcessFailedTitle;

  /// No description provided for @autoBillingNotifyProcessFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String autoBillingNotifyProcessFailedBody(String error);

  /// No description provided for @autoBillingNotifySuccessSingleTitle.
  ///
  /// In en, this message translates to:
  /// **'✅ Auto billing succeeded ¥{amount}'**
  String autoBillingNotifySuccessSingleTitle(String amount);

  /// No description provided for @autoBillingNotifySuccessMultiTitle.
  ///
  /// In en, this message translates to:
  /// **'✅ Auto billing succeeded ({count} entries)'**
  String autoBillingNotifySuccessMultiTitle(int count);

  /// No description provided for @autoBillingNotifySuccessMultiBody.
  ///
  /// In en, this message translates to:
  /// **'Total ¥{amount}'**
  String autoBillingNotifySuccessMultiBody(String amount);

  /// No description provided for @autoBillingNotifySuccessSingleBodyNote.
  ///
  /// In en, this message translates to:
  /// **'Note: {note}'**
  String autoBillingNotifySuccessSingleBodyNote(String note);

  /// No description provided for @autoBillingNotifySuccessSingleBodyDefault.
  ///
  /// In en, this message translates to:
  /// **'Record created automatically'**
  String get autoBillingNotifySuccessSingleBodyDefault;

  /// No description provided for @aiOcrNoLedger.
  ///
  /// In en, this message translates to:
  /// **'Ledger not found'**
  String get aiOcrNoLedger;

  /// No description provided for @aiBillingRateMissingHint.
  ///
  /// In en, this message translates to:
  /// **'⚠️ No {currency} rate available — recorded 1:1 for now; use “Reconvert” on the stats page to fix.'**
  String aiBillingRateMissingHint(String currency);

  /// No description provided for @aiPromptVarCurrencies.
  ///
  /// In en, this message translates to:
  /// **'Ledger base currency + foreign-currency accounts in use'**
  String get aiPromptVarCurrencies;

  /// No description provided for @aiPromptVarBillGuard.
  ///
  /// In en, this message translates to:
  /// **'Non-bill filter (injected for screenshot / auto bookkeeping only)'**
  String get aiPromptVarBillGuard;

  /// No description provided for @aiPromptMissingVarsHint.
  ///
  /// In en, this message translates to:
  /// **'Your custom template is missing these variables, so the matching features stop working: {vars}'**
  String aiPromptMissingVarsHint(String vars);

  /// No description provided for @aiPromptInsertVarSection.
  ///
  /// In en, this message translates to:
  /// **'Insert {name} section'**
  String aiPromptInsertVarSection(String name);

  /// No description provided for @aiPromptVarSectionInserted.
  ///
  /// In en, this message translates to:
  /// **'{name} section appended — review, then save'**
  String aiPromptVarSectionInserted(String name);

  /// No description provided for @aiOcrSuccess.
  ///
  /// In en, this message translates to:
  /// **'✅ {type} bill created ¥{amount}'**
  String aiOcrSuccess(String type, String amount);

  /// No description provided for @aiOcrFailed.
  ///
  /// In en, this message translates to:
  /// **'Recognition failed: {error}'**
  String aiOcrFailed(String error);

  /// No description provided for @aiOcrCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to create bill'**
  String get aiOcrCreateFailed;

  /// No description provided for @aiTypeIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get aiTypeIncome;

  /// No description provided for @aiTypeExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get aiTypeExpense;

  /// No description provided for @cloudSyncPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Cloud Sync'**
  String get cloudSyncPageTitle;

  /// No description provided for @cloudSyncPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manual upload and download ledger data'**
  String get cloudSyncPageSubtitle;

  /// No description provided for @cloudTutorialTitle.
  ///
  /// In en, this message translates to:
  /// **'Getting Started'**
  String get cloudTutorialTitle;

  /// No description provided for @cloudTutorialIntro.
  ///
  /// In en, this message translates to:
  /// **'BeeCount Cloud is a self-hosted sync server that supports real-time multi-device collaboration. The flow is simple:'**
  String get cloudTutorialIntro;

  /// No description provided for @cloudTutorialStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Step 1: Deploy or join a server'**
  String get cloudTutorialStep1Title;

  /// No description provided for @cloudTutorialStep1Desc.
  ///
  /// In en, this message translates to:
  /// **'Self-host with one Docker command (see the Docker guide in GitHub README). Or join an existing BeeCount Cloud server run by a friend / team.'**
  String get cloudTutorialStep1Desc;

  /// No description provided for @cloudTutorialStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Step 2: Get an account'**
  String get cloudTutorialStep2Title;

  /// No description provided for @cloudTutorialStep2Desc.
  ///
  /// In en, this message translates to:
  /// **'BeeCount Cloud does NOT offer self-registration (to prevent abuse on public servers). If you self-host: the first Docker boot prints a random admin email + password to the logs — use that. Joining someone else\'s server: ask the admin to create an account for you in Web → Users.'**
  String get cloudTutorialStep2Desc;

  /// No description provided for @cloudTutorialStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Step 3: Login + enable sync'**
  String get cloudTutorialStep3Title;

  /// No description provided for @cloudTutorialStep3Desc.
  ///
  /// In en, this message translates to:
  /// **'In the app, pick BeeCount Cloud, enter the server URL and the account you got in step 2. First login uploads your entire local ledger; every subsequent edit is pushed in real time.'**
  String get cloudTutorialStep3Desc;

  /// No description provided for @cloudTutorialStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Step 4: Login from other devices'**
  String get cloudTutorialStep4Title;

  /// No description provided for @cloudTutorialStep4Desc.
  ///
  /// In en, this message translates to:
  /// **'Phone / tablet / Web — same account, instant shared state. Edits propagate within seconds.'**
  String get cloudTutorialStep4Desc;

  /// No description provided for @cloudTutorialTipTitle.
  ///
  /// In en, this message translates to:
  /// **'Tip'**
  String get cloudTutorialTipTitle;

  /// No description provided for @cloudTutorialTipDesc.
  ///
  /// In en, this message translates to:
  /// **'The Web UI lives at the server URL. Open it in a browser to manage ledgers, members, and view logs.'**
  String get cloudTutorialTipDesc;

  /// No description provided for @cloudTutorialFeaturesTitle.
  ///
  /// In en, this message translates to:
  /// **'Features'**
  String get cloudTutorialFeaturesTitle;

  /// No description provided for @cloudTutorialFeature1.
  ///
  /// In en, this message translates to:
  /// **'📱 Real-time multi-device: phone A + phone B + Web on one account, sub-second sync'**
  String get cloudTutorialFeature1;

  /// No description provided for @cloudTutorialFeature2.
  ///
  /// In en, this message translates to:
  /// **'🌐 Web UI included: one Docker image ships server + Web, browser ready'**
  String get cloudTutorialFeature2;

  /// No description provided for @cloudTutorialFeature3.
  ///
  /// In en, this message translates to:
  /// **'👥 Multi-user isolation: multiple users on one server, data fully separated'**
  String get cloudTutorialFeature3;

  /// No description provided for @cloudTutorialFeature4.
  ///
  /// In en, this message translates to:
  /// **'🤝 Shared ledgers: invite family / team into one book with seconds-level sync'**
  String get cloudTutorialFeature4;

  /// No description provided for @cloudTutorialGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get cloudTutorialGotIt;

  /// No description provided for @cloudSyncHint.
  ///
  /// In en, this message translates to:
  /// **'Downloads automatically compare differences for selective preview. Not real-time — avoid editing the same ledger on multiple devices simultaneously. Sync scope covers ledger data (including associated accounts, categories, and tags), excluding attachments.'**
  String get cloudSyncHint;

  /// No description provided for @cloudSyncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync Now'**
  String get cloudSyncNow;

  /// No description provided for @cloudSyncNowHint.
  ///
  /// In en, this message translates to:
  /// **'Push local changes and pull remote updates'**
  String get cloudSyncNowHint;

  /// No description provided for @cloudSyncInProgress.
  ///
  /// In en, this message translates to:
  /// **'Syncing...'**
  String get cloudSyncInProgress;

  /// No description provided for @cloudSyncComplete.
  ///
  /// In en, this message translates to:
  /// **'Sync complete: pushed {pushed}, pulled {pulled}'**
  String cloudSyncComplete(int pushed, int pulled);

  /// No description provided for @cloudAutoSyncHint.
  ///
  /// In en, this message translates to:
  /// **'Auto-sync to cloud after data changes'**
  String get cloudAutoSyncHint;

  /// No description provided for @dataManagement.
  ///
  /// In en, this message translates to:
  /// **'Data Management'**
  String get dataManagement;

  /// No description provided for @dataManagementDesc.
  ///
  /// In en, this message translates to:
  /// **'Import, export, categories and accounts'**
  String get dataManagementDesc;

  /// No description provided for @dataManagementPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Data Management'**
  String get dataManagementPageTitle;

  /// No description provided for @dataManagementPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage transaction data and categories'**
  String get dataManagementPageSubtitle;

  /// No description provided for @dataManagementAttachmentHint.
  ///
  /// In en, this message translates to:
  /// **'When restoring data, please import the attachment package first, then import ledger data (CSV or cloud sync) to ensure attachments are correctly associated.'**
  String get dataManagementAttachmentHint;

  /// No description provided for @smartBilling.
  ///
  /// In en, this message translates to:
  /// **'Smart Billing'**
  String get smartBilling;

  /// No description provided for @smartBillingDesc.
  ///
  /// In en, this message translates to:
  /// **'AI Assistant, smart recognition, auto billing'**
  String get smartBillingDesc;

  /// No description provided for @smartBillingPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Smart Billing'**
  String get smartBillingPageTitle;

  /// No description provided for @smartBillingPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'AI and automation billing features'**
  String get smartBillingPageSubtitle;

  /// No description provided for @smartBillingGuideHint.
  ///
  /// In en, this message translates to:
  /// **'Long press the + button at the bottom center of the home page to quickly access these features'**
  String get smartBillingGuideHint;

  /// No description provided for @smartBillingImageBilling.
  ///
  /// In en, this message translates to:
  /// **'Image Billing'**
  String get smartBillingImageBilling;

  /// No description provided for @smartBillingImageBillingDesc.
  ///
  /// In en, this message translates to:
  /// **'Select payment screenshots from gallery for recognition'**
  String get smartBillingImageBillingDesc;

  /// No description provided for @smartBillingImageBillingGuide.
  ///
  /// In en, this message translates to:
  /// **'Long press the + button at the bottom center of the home page and select \'Gallery\' to use image billing. Requires AI service configured under \"Me → AI Settings\"; the vision model will extract amount, merchant, time, etc. from the screenshot.'**
  String get smartBillingImageBillingGuide;

  /// No description provided for @smartBillingVisionAIRequired.
  ///
  /// In en, this message translates to:
  /// **'Image recognition requires an AI vision service. Set it up in \"Me → AI Settings\" first.'**
  String get smartBillingVisionAIRequired;

  /// No description provided for @smartBillingCameraBilling.
  ///
  /// In en, this message translates to:
  /// **'Camera Billing'**
  String get smartBillingCameraBilling;

  /// No description provided for @smartBillingCameraBillingDesc.
  ///
  /// In en, this message translates to:
  /// **'Capture payment screenshots for recognition'**
  String get smartBillingCameraBillingDesc;

  /// No description provided for @smartBillingCameraBillingGuide.
  ///
  /// In en, this message translates to:
  /// **'Long press the + button at the bottom center of the home page and select \'Camera\' to use camera billing. Requires AI service configured under \"Me → AI Settings\"; the vision model will extract amount, merchant, time, etc. from the photo.'**
  String get smartBillingCameraBillingGuide;

  /// No description provided for @smartBillingVoiceBilling.
  ///
  /// In en, this message translates to:
  /// **'Voice Billing'**
  String get smartBillingVoiceBilling;

  /// No description provided for @smartBillingVoiceBillingDesc.
  ///
  /// In en, this message translates to:
  /// **'Quick billing through voice input'**
  String get smartBillingVoiceBillingDesc;

  /// No description provided for @smartBillingVoiceBillingGuide.
  ///
  /// In en, this message translates to:
  /// **'Long press the + button at the bottom center of the home page and select \'Voice\' to use voice billing. Voice billing requires AI to convert speech to text and extract bill information.'**
  String get smartBillingVoiceBillingGuide;

  /// No description provided for @smartBillingAIRequired.
  ///
  /// In en, this message translates to:
  /// **'Voice billing requires an AI speech service. Set it up in \"Me → AI Settings\" first.'**
  String get smartBillingAIRequired;

  /// No description provided for @smartBillingAutoTags.
  ///
  /// In en, this message translates to:
  /// **'Add entry method tags'**
  String get smartBillingAutoTags;

  /// No description provided for @smartBillingAutoTagsDesc.
  ///
  /// In en, this message translates to:
  /// **'Add tags such as “AI” and “Image”. Turning this off keeps tags recognized by AI.'**
  String get smartBillingAutoTagsDesc;

  /// No description provided for @smartBillingAutoAttachment.
  ///
  /// In en, this message translates to:
  /// **'Auto-add Attachment'**
  String get smartBillingAutoAttachment;

  /// No description provided for @smartBillingAutoAttachmentDesc.
  ///
  /// In en, this message translates to:
  /// **'Automatically add original image as attachment for photo billing'**
  String get smartBillingAutoAttachmentDesc;

  /// No description provided for @autoScreenshotBillingIosTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto Billing'**
  String get autoScreenshotBillingIosTitle;

  /// No description provided for @autoScreenshotBillingIosDesc.
  ///
  /// In en, this message translates to:
  /// **'Auto-recognize payments via Shortcuts'**
  String get autoScreenshotBillingIosDesc;

  /// No description provided for @shareBilling.
  ///
  /// In en, this message translates to:
  /// **'Share to Bill'**
  String get shareBilling;

  /// No description provided for @shareBillingDesc.
  ///
  /// In en, this message translates to:
  /// **'Share a payment screenshot from Alipay/WeChat to bill it'**
  String get shareBillingDesc;

  /// No description provided for @shareBillingGuide.
  ///
  /// In en, this message translates to:
  /// **'When you see a payment screenshot in Alipay, WeChat, Photos, etc., tap \"Share\" and choose \"BeeCount\" to auto-recognize the amount, merchant, and time and create a transaction — no need to save the screenshot first.'**
  String get shareBillingGuide;

  /// No description provided for @shareBillingActionHint.
  ///
  /// In en, this message translates to:
  /// **'Recognized automatically in the background after sharing — no need to open BeeCount'**
  String get shareBillingActionHint;

  /// No description provided for @automation.
  ///
  /// In en, this message translates to:
  /// **'Automation'**
  String get automation;

  /// No description provided for @automationDesc.
  ///
  /// In en, this message translates to:
  /// **'Recurring transactions and reminders'**
  String get automationDesc;

  /// No description provided for @automationPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Automation'**
  String get automationPageTitle;

  /// No description provided for @automationPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Recurring transactions and reminder settings'**
  String get automationPageSubtitle;

  /// No description provided for @appearanceSettings.
  ///
  /// In en, this message translates to:
  /// **'Personalization'**
  String get appearanceSettings;

  /// No description provided for @appearanceSettingsDesc.
  ///
  /// In en, this message translates to:
  /// **'Theme, text size, language, app lock, etc.'**
  String get appearanceSettingsDesc;

  /// No description provided for @appearanceSettingsPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Personalization'**
  String get appearanceSettingsPageTitle;

  /// No description provided for @appearanceSettingsPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance, display, security and other app preferences'**
  String get appearanceSettingsPageSubtitle;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @aboutDesc.
  ///
  /// In en, this message translates to:
  /// **'Version info, help and feedback'**
  String get aboutDesc;

  /// No description provided for @mineRateApp.
  ///
  /// In en, this message translates to:
  /// **'Rate the App'**
  String get mineRateApp;

  /// No description provided for @mineRateAppSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Rate us on the App Store'**
  String get mineRateAppSubtitle;

  /// No description provided for @aboutPageTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutPageTitle;

  /// No description provided for @aboutPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'App information and help'**
  String get aboutPageSubtitle;

  /// No description provided for @aboutPageLoadingVersion.
  ///
  /// In en, this message translates to:
  /// **'Loading version...'**
  String get aboutPageLoadingVersion;

  /// No description provided for @aboutWebsite.
  ///
  /// In en, this message translates to:
  /// **'Official Website'**
  String get aboutWebsite;

  /// No description provided for @aboutGitHubRepo.
  ///
  /// In en, this message translates to:
  /// **'GitHub Repository'**
  String get aboutGitHubRepo;

  /// No description provided for @aboutXiaohongshu.
  ///
  /// In en, this message translates to:
  /// **'Xiaohongshu'**
  String get aboutXiaohongshu;

  /// No description provided for @aboutDouyin.
  ///
  /// In en, this message translates to:
  /// **'Douyin'**
  String get aboutDouyin;

  /// No description provided for @aboutTelegram.
  ///
  /// In en, this message translates to:
  /// **'Telegram'**
  String get aboutTelegram;

  /// No description provided for @aboutSupportDevelopment.
  ///
  /// In en, this message translates to:
  /// **'Support Development'**
  String get aboutSupportDevelopment;

  /// No description provided for @aboutSupportDevelopmentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Buy me a coffee'**
  String get aboutSupportDevelopmentSubtitle;

  /// No description provided for @aboutDeveloperStoryTitle.
  ///
  /// In en, this message translates to:
  /// **'From the Developer'**
  String get aboutDeveloperStoryTitle;

  /// No description provided for @aboutDeveloperStory.
  ///
  /// In en, this message translates to:
  /// **'I started tracking my expenses in 2015 as an intern, and I\'ve kept the habit for over a decade. Concerned about ads, paywalls, privacy risks, and apps shutting down, I decided to build my own — first as a small tool for myself and my family.\n\nIn September 2025, BeeCount launched its first version. Honestly, I had no idea if anyone would use it. But gradually, feedback started coming in — someone said they finally found a clean budgeting app, others offered great suggestions, and some quietly left five-star reviews. Every single message reminded me this was worth continuing.\n\nBeeCount is ad-free, subscription-free, and fully open source. All your data stays on your device and is never uploaded to any third-party server. But publishing and maintaining an app isn\'t free — developer accounts, servers, and other costs are currently covered by community donations, and every system update, bug fix, and new feature is built outside of my day job.\n\nIf BeeCount has been helpful to you, a rating, a share, or a donation would help this little project go further. Thank you for your trust.'**
  String get aboutDeveloperStory;

  /// No description provided for @aboutRelatedProducts.
  ///
  /// In en, this message translates to:
  /// **'More Products'**
  String get aboutRelatedProducts;

  /// No description provided for @aboutBeeAssets.
  ///
  /// In en, this message translates to:
  /// **'BeeAssets'**
  String get aboutBeeAssets;

  /// No description provided for @aboutBeeAssetsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Visualize your full asset portfolio'**
  String get aboutBeeAssetsSubtitle;

  /// No description provided for @aboutBeeAssetsIntro.
  ///
  /// In en, this message translates to:
  /// **'BeeCount focuses on daily cash flow; BeeAssets is its open-source sibling product, focused on asset portfolio visualization: net worth trends across accounts, property / investment / crypto classification, returns, holding period, and allocation breakdown. Free and open source, encrypted on your device, with no personal data uploaded.'**
  String get aboutBeeAssetsIntro;

  /// No description provided for @aboutBeeDNS.
  ///
  /// In en, this message translates to:
  /// **'BeeDNS'**
  String get aboutBeeDNS;

  /// No description provided for @aboutBeeDNSSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Simple and efficient DNS management tool'**
  String get aboutBeeDNSSubtitle;

  /// No description provided for @aboutBeeDNSIntro.
  ///
  /// In en, this message translates to:
  /// **'Got domains across Cloudflare and Aliyun? BeeDNS unifies them in one place: batch edit records, A/AAAA toggles, resolution migration, subdomain bulk management — no more switching between provider consoles.'**
  String get aboutBeeDNSIntro;

  /// No description provided for @aboutSunkept.
  ///
  /// In en, this message translates to:
  /// **'Sunkept'**
  String get aboutSunkept;

  /// No description provided for @aboutSunkeptSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Countdowns and anniversaries'**
  String get aboutSunkeptSubtitle;

  /// No description provided for @aboutSunkeptIntro.
  ///
  /// In en, this message translates to:
  /// **'Add widgets to your Home Screen. On iPhone, you can also use Live Activities.'**
  String get aboutSunkeptIntro;

  /// No description provided for @aboutSunkeptAndroidBetaGuide.
  ///
  /// In en, this message translates to:
  /// **'1. Tap Send Email, add your Google Play email address, and send.\n2. Once approved, open the test page with that account and select Become a tester.\n3. Install Sunkept from Google Play.'**
  String get aboutSunkeptAndroidBetaGuide;

  /// No description provided for @aboutSunkeptJoinAndroidBeta.
  ///
  /// In en, this message translates to:
  /// **'Open Google Play test page'**
  String get aboutSunkeptJoinAndroidBeta;

  /// No description provided for @productPromoAndroidTitle.
  ///
  /// In en, this message translates to:
  /// **'Request Beta Access'**
  String get productPromoAndroidTitle;

  /// No description provided for @productPromoAndroidMessage.
  ///
  /// In en, this message translates to:
  /// **'This app is still in closed testing on Google Play — invitation only.\n\nHow to apply: email us with your Google account address (required) and a brief use case (optional). We\'ll reply within 1-3 days and add you to the beta whitelist.'**
  String get productPromoAndroidMessage;

  /// No description provided for @productPromoOpenStore.
  ///
  /// In en, this message translates to:
  /// **'Open in App Store'**
  String get productPromoOpenStore;

  /// No description provided for @productPromoTestFlight.
  ///
  /// In en, this message translates to:
  /// **'TestFlight beta'**
  String get productPromoTestFlight;

  /// No description provided for @productPromoLearnMore.
  ///
  /// In en, this message translates to:
  /// **'Pro'**
  String get productPromoLearnMore;

  /// No description provided for @productPromoEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Application Email (tap to copy)'**
  String get productPromoEmailLabel;

  /// No description provided for @productPromoCopiedToast.
  ///
  /// In en, this message translates to:
  /// **'Email copied to clipboard'**
  String get productPromoCopiedToast;

  /// No description provided for @productPromoMailUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No email app detected. The address has been copied — paste it into any mail app to send.'**
  String get productPromoMailUnavailable;

  /// No description provided for @productPromoEmailButton.
  ///
  /// In en, this message translates to:
  /// **'Send Email'**
  String get productPromoEmailButton;

  /// No description provided for @productPromoWebsiteButton.
  ///
  /// In en, this message translates to:
  /// **'Visit Website'**
  String get productPromoWebsiteButton;

  /// No description provided for @productPromoEmailSubject.
  ///
  /// In en, this message translates to:
  /// **'Beta access request - {productName}'**
  String productPromoEmailSubject(String productName);

  /// No description provided for @productPromoEmailBody.
  ///
  /// In en, this message translates to:
  /// **'Hi,\n\nI\'d like to join the closed beta for {productName} on Google Play. My Google account email is:\n\n(please fill in your Gmail / Google account email)\n\nThanks!'**
  String productPromoEmailBody(String productName);

  /// No description provided for @logCenterTitle.
  ///
  /// In en, this message translates to:
  /// **'Log Center'**
  String get logCenterTitle;

  /// No description provided for @logCenterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View app runtime logs'**
  String get logCenterSubtitle;

  /// No description provided for @logCenterSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search log content or tags...'**
  String get logCenterSearchHint;

  /// No description provided for @logCenterFilterLevel.
  ///
  /// In en, this message translates to:
  /// **'Log Level'**
  String get logCenterFilterLevel;

  /// No description provided for @logCenterFilterPlatform.
  ///
  /// In en, this message translates to:
  /// **'Platform'**
  String get logCenterFilterPlatform;

  /// No description provided for @logCenterTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get logCenterTotal;

  /// No description provided for @logCenterFiltered.
  ///
  /// In en, this message translates to:
  /// **'Filtered'**
  String get logCenterFiltered;

  /// No description provided for @logCenterEmpty.
  ///
  /// In en, this message translates to:
  /// **'No logs'**
  String get logCenterEmpty;

  /// No description provided for @logCenterExport.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get logCenterExport;

  /// No description provided for @logCenterClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get logCenterClear;

  /// No description provided for @logCenterExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed'**
  String get logCenterExportFailed;

  /// No description provided for @logCenterClearConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear Logs'**
  String get logCenterClearConfirmTitle;

  /// No description provided for @logCenterClearConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to clear all logs? This action cannot be undone.'**
  String get logCenterClearConfirmMessage;

  /// No description provided for @logCenterCleared.
  ///
  /// In en, this message translates to:
  /// **'Logs cleared'**
  String get logCenterCleared;

  /// No description provided for @logCenterCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get logCenterCopied;

  /// No description provided for @logCenterErrors.
  ///
  /// In en, this message translates to:
  /// **'Errors'**
  String get logCenterErrors;

  /// No description provided for @logCenterNoErrors.
  ///
  /// In en, this message translates to:
  /// **'No error logs'**
  String get logCenterNoErrors;

  /// No description provided for @logCenterOtherLogs.
  ///
  /// In en, this message translates to:
  /// **'Other log entries: {count}'**
  String logCenterOtherLogs(int count);

  /// No description provided for @logCenterNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No logs match these filters'**
  String get logCenterNoMatches;

  /// No description provided for @logCenterViewAll.
  ///
  /// In en, this message translates to:
  /// **'View all logs'**
  String get logCenterViewAll;

  /// No description provided for @logCenterSearchAll.
  ///
  /// In en, this message translates to:
  /// **'Search all logs ({count})'**
  String logCenterSearchAll(int count);

  /// No description provided for @logCenterResetFilters.
  ///
  /// In en, this message translates to:
  /// **'Reset filters and view all'**
  String get logCenterResetFilters;

  /// No description provided for @logShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Share logs'**
  String get logShareTitle;

  /// No description provided for @logShareScope.
  ///
  /// In en, this message translates to:
  /// **'All {count} log entries will be shared as recorded.'**
  String logShareScope(int count);

  /// No description provided for @logShareOriginalHint.
  ///
  /// In en, this message translates to:
  /// **'Original logs may include email addresses, transaction details or server addresses.'**
  String get logShareOriginalHint;

  /// No description provided for @logSharePreview.
  ///
  /// In en, this message translates to:
  /// **'File preview'**
  String get logSharePreview;

  /// No description provided for @logShareFullscreen.
  ///
  /// In en, this message translates to:
  /// **'Full screen'**
  String get logShareFullscreen;

  /// No description provided for @logShareSend.
  ///
  /// In en, this message translates to:
  /// **'Share TXT file'**
  String get logShareSend;

  /// No description provided for @logSharePreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing file…'**
  String get logSharePreparing;

  /// No description provided for @logShareLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t prepare the log file.'**
  String get logShareLoadFailed;

  /// No description provided for @logShareFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open the share sheet. Retry or save this file.'**
  String get logShareFailed;

  /// No description provided for @logShareSaveFile.
  ///
  /// In en, this message translates to:
  /// **'Save file'**
  String get logShareSaveFile;

  /// No description provided for @logShareSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save the file. You can try again.'**
  String get logShareSaveFailed;

  /// No description provided for @logShareSubject.
  ///
  /// In en, this message translates to:
  /// **'BeeCount logs'**
  String get logShareSubject;

  /// No description provided for @configImportExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Config Import/Export'**
  String get configImportExportTitle;

  /// No description provided for @configImportExportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Backup and restore app configurations'**
  String get configImportExportSubtitle;

  /// No description provided for @configImportExportInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Feature Description'**
  String get configImportExportInfoTitle;

  /// No description provided for @configImportExportInfoMessage.
  ///
  /// In en, this message translates to:
  /// **'This feature is used to export and import app configurations, including cloud service settings, AI settings, etc. The config file uses YAML format for easy viewing and editing.\n\n⚠️ Config files contain sensitive information (such as API keys, passwords, etc.), please keep them safe.'**
  String get configImportExportInfoMessage;

  /// No description provided for @configExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export Config'**
  String get configExportTitle;

  /// No description provided for @configExportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Export current config to YAML file'**
  String get configExportSubtitle;

  /// No description provided for @configExportShareSubject.
  ///
  /// In en, this message translates to:
  /// **'BeeCount Config File'**
  String get configExportShareSubject;

  /// No description provided for @configExportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Config exported successfully'**
  String get configExportSuccess;

  /// No description provided for @configExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Config export failed'**
  String get configExportFailed;

  /// No description provided for @configImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import Config'**
  String get configImportTitle;

  /// No description provided for @configImportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Restore config from YAML file'**
  String get configImportSubtitle;

  /// No description provided for @configImportNoFilePath.
  ///
  /// In en, this message translates to:
  /// **'No file selected'**
  String get configImportNoFilePath;

  /// No description provided for @configImportConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Import'**
  String get configImportConfirmTitle;

  /// No description provided for @configImportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Config imported successfully'**
  String get configImportSuccess;

  /// No description provided for @configImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Config import failed'**
  String get configImportFailed;

  /// No description provided for @configImportRestartTitle.
  ///
  /// In en, this message translates to:
  /// **'Restart Required'**
  String get configImportRestartTitle;

  /// No description provided for @configImportRestartMessage.
  ///
  /// In en, this message translates to:
  /// **'Config has been imported. Some settings will take effect after restarting the app.'**
  String get configImportRestartMessage;

  /// No description provided for @configImportExportIncludesTitle.
  ///
  /// In en, this message translates to:
  /// **'Included Configurations'**
  String get configImportExportIncludesTitle;

  /// No description provided for @configExportSavedTo.
  ///
  /// In en, this message translates to:
  /// **'Saved to: {path}'**
  String configExportSavedTo(String path);

  /// No description provided for @configExportViewContent.
  ///
  /// In en, this message translates to:
  /// **'View Content'**
  String get configExportViewContent;

  /// No description provided for @configExportCopyContent.
  ///
  /// In en, this message translates to:
  /// **'Copy Content'**
  String get configExportCopyContent;

  /// No description provided for @configExportContentCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get configExportContentCopied;

  /// No description provided for @configExportReadFileFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to read file'**
  String get configExportReadFileFailed;

  /// No description provided for @configIncludeLedgers.
  ///
  /// In en, this message translates to:
  /// **'Ledgers'**
  String get configIncludeLedgers;

  /// No description provided for @configIncludeSupabase.
  ///
  /// In en, this message translates to:
  /// **'Supabase cloud service config'**
  String get configIncludeSupabase;

  /// No description provided for @configIncludeWebdav.
  ///
  /// In en, this message translates to:
  /// **'WebDAV cloud service config'**
  String get configIncludeWebdav;

  /// No description provided for @configIncludeS3.
  ///
  /// In en, this message translates to:
  /// **'S3 cloud service config'**
  String get configIncludeS3;

  /// No description provided for @configIncludeAI.
  ///
  /// In en, this message translates to:
  /// **'AI smart recognition config'**
  String get configIncludeAI;

  /// No description provided for @configIncludeAISubtitle.
  ///
  /// In en, this message translates to:
  /// **'Providers, capability binding, model settings, etc.'**
  String get configIncludeAISubtitle;

  /// No description provided for @configIncludeAppSettings.
  ///
  /// In en, this message translates to:
  /// **'App settings (language, appearance, reminder, default account, etc.)'**
  String get configIncludeAppSettings;

  /// No description provided for @configIncludeRecurringTransactions.
  ///
  /// In en, this message translates to:
  /// **'Recurring transactions'**
  String get configIncludeRecurringTransactions;

  /// No description provided for @configIncludeAccounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get configIncludeAccounts;

  /// No description provided for @configIncludeCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get configIncludeCategories;

  /// No description provided for @configIncludeTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get configIncludeTags;

  /// No description provided for @configIncludeBudgets.
  ///
  /// In en, this message translates to:
  /// **'Budgets'**
  String get configIncludeBudgets;

  /// No description provided for @configIncludeOtherSettings.
  ///
  /// In en, this message translates to:
  /// **'Other Settings'**
  String get configIncludeOtherSettings;

  /// No description provided for @configIncludeOtherSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Including cloud service, AI config, app settings, etc.'**
  String get configIncludeOtherSettingsSubtitle;

  /// No description provided for @configExportSelectTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Export Content'**
  String get configExportSelectTitle;

  /// No description provided for @configExportPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Export Preview'**
  String get configExportPreviewTitle;

  /// No description provided for @configExportConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Export'**
  String get configExportConfirmTitle;

  /// No description provided for @configImportSelectTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Import Content'**
  String get configImportSelectTitle;

  /// No description provided for @configImportPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Import Preview'**
  String get configImportPreviewTitle;

  /// No description provided for @ledgersConflictTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync Conflict'**
  String get ledgersConflictTitle;

  /// No description provided for @ledgersConflictMessage.
  ///
  /// In en, this message translates to:
  /// **'Local and cloud ledger data are inconsistent, please choose an action:'**
  String get ledgersConflictMessage;

  /// No description provided for @ledgersConflictLocalInfo.
  ///
  /// In en, this message translates to:
  /// **'Local: {count} transactions'**
  String ledgersConflictLocalInfo(int count);

  /// No description provided for @ledgersConflictRemoteInfo.
  ///
  /// In en, this message translates to:
  /// **'Cloud: {count} transactions'**
  String ledgersConflictRemoteInfo(int count);

  /// No description provided for @ledgersConflictRemoteUpdated.
  ///
  /// In en, this message translates to:
  /// **'Cloud updated: {time}'**
  String ledgersConflictRemoteUpdated(String time);

  /// No description provided for @ledgersConflictLocalFingerprint.
  ///
  /// In en, this message translates to:
  /// **'Local fingerprint: {fp}'**
  String ledgersConflictLocalFingerprint(String fp);

  /// No description provided for @ledgersConflictRemoteFingerprint.
  ///
  /// In en, this message translates to:
  /// **'Cloud fingerprint: {fp}'**
  String ledgersConflictRemoteFingerprint(String fp);

  /// No description provided for @ledgersConflictUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload to Cloud'**
  String get ledgersConflictUpload;

  /// No description provided for @ledgersConflictDownload.
  ///
  /// In en, this message translates to:
  /// **'Download to Local'**
  String get ledgersConflictDownload;

  /// No description provided for @ledgersConflictUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading...'**
  String get ledgersConflictUploading;

  /// No description provided for @ledgersConflictDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading...'**
  String get ledgersConflictDownloading;

  /// No description provided for @ledgersConflictUploadSuccess.
  ///
  /// In en, this message translates to:
  /// **'Upload successful'**
  String get ledgersConflictUploadSuccess;

  /// No description provided for @ledgersConflictDownloadSuccess.
  ///
  /// In en, this message translates to:
  /// **'Download complete. New transactions: {inserted}'**
  String ledgersConflictDownloadSuccess(int inserted);

  /// No description provided for @storageManagementTitle.
  ///
  /// In en, this message translates to:
  /// **'Storage Management'**
  String get storageManagementTitle;

  /// No description provided for @storageManagementSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Clear cache to free up space'**
  String get storageManagementSubtitle;

  /// No description provided for @storageAIModels.
  ///
  /// In en, this message translates to:
  /// **'AI Models'**
  String get storageAIModels;

  /// No description provided for @storageAPKFiles.
  ///
  /// In en, this message translates to:
  /// **'Installation Packages'**
  String get storageAPKFiles;

  /// No description provided for @storageNoData.
  ///
  /// In en, this message translates to:
  /// **'No Data'**
  String get storageNoData;

  /// No description provided for @storageFiles.
  ///
  /// In en, this message translates to:
  /// **'files'**
  String get storageFiles;

  /// No description provided for @storageHint.
  ///
  /// In en, this message translates to:
  /// **'Tap items to clear corresponding cache files'**
  String get storageHint;

  /// No description provided for @storageClearConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Clear'**
  String get storageClearConfirmTitle;

  /// No description provided for @storageClearAIModelsMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to clear all AI models? Size: {size}'**
  String storageClearAIModelsMessage(String size);

  /// No description provided for @storageClearAPKMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to clear all installation packages? Size: {size}'**
  String storageClearAPKMessage(String size);

  /// No description provided for @storageClearSuccess.
  ///
  /// In en, this message translates to:
  /// **'Cleared successfully'**
  String get storageClearSuccess;

  /// No description provided for @accountNoTransactions.
  ///
  /// In en, this message translates to:
  /// **'No transactions'**
  String get accountNoTransactions;

  /// No description provided for @accountTransactionHistory.
  ///
  /// In en, this message translates to:
  /// **'Transaction History'**
  String get accountTransactionHistory;

  /// No description provided for @accountTotalBalance.
  ///
  /// In en, this message translates to:
  /// **'Net Assets'**
  String get accountTotalBalance;

  /// No description provided for @accountCurrencyLocked.
  ///
  /// In en, this message translates to:
  /// **'This account has transactions and cannot change currency'**
  String get accountCurrencyLocked;

  /// No description provided for @accountDefaultIncomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Default Income Account'**
  String get accountDefaultIncomeTitle;

  /// No description provided for @accountDefaultExpenseTitle.
  ///
  /// In en, this message translates to:
  /// **'Default Expense Account'**
  String get accountDefaultExpenseTitle;

  /// No description provided for @accountDefaultNone.
  ///
  /// In en, this message translates to:
  /// **'Not Set'**
  String get accountDefaultNone;

  /// No description provided for @commonNotice.
  ///
  /// In en, this message translates to:
  /// **'Notice'**
  String get commonNotice;

  /// No description provided for @transferTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get transferTitle;

  /// No description provided for @transferIconSettings.
  ///
  /// In en, this message translates to:
  /// **'Transfer Icon Settings'**
  String get transferIconSettings;

  /// No description provided for @transferIconSettingsDesc.
  ///
  /// In en, this message translates to:
  /// **'Customize the display icon for transfer records'**
  String get transferIconSettingsDesc;

  /// No description provided for @transferFromAccount.
  ///
  /// In en, this message translates to:
  /// **'From Account'**
  String get transferFromAccount;

  /// No description provided for @transferToAccount.
  ///
  /// In en, this message translates to:
  /// **'To Account'**
  String get transferToAccount;

  /// No description provided for @transferSelectAccount.
  ///
  /// In en, this message translates to:
  /// **'Select Account'**
  String get transferSelectAccount;

  /// No description provided for @transferCreateSuccess.
  ///
  /// In en, this message translates to:
  /// **'Transfer created successfully'**
  String get transferCreateSuccess;

  /// No description provided for @transferUpdateSuccess.
  ///
  /// In en, this message translates to:
  /// **'Transfer updated successfully'**
  String get transferUpdateSuccess;

  /// No description provided for @transferDifferentCurrencyError.
  ///
  /// In en, this message translates to:
  /// **'Transfer only supports accounts with the same currency'**
  String get transferDifferentCurrencyError;

  /// No description provided for @transferToPrefix.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get transferToPrefix;

  /// No description provided for @transferFromPrefix.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get transferFromPrefix;

  /// No description provided for @welcomeCategoryModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose Category Mode'**
  String get welcomeCategoryModeTitle;

  /// No description provided for @welcomeCategoryModeDescription.
  ///
  /// In en, this message translates to:
  /// **'Select the category structure that suits your needs'**
  String get welcomeCategoryModeDescription;

  /// No description provided for @welcomeCategoryModeFlatTitle.
  ///
  /// In en, this message translates to:
  /// **'Flat Categories'**
  String get welcomeCategoryModeFlatTitle;

  /// No description provided for @welcomeCategoryModeFlatDescription.
  ///
  /// In en, this message translates to:
  /// **'Simple and fast'**
  String get welcomeCategoryModeFlatDescription;

  /// No description provided for @welcomeCategoryModeFlatFeature1.
  ///
  /// In en, this message translates to:
  /// **'Flat structure, easy to use'**
  String get welcomeCategoryModeFlatFeature1;

  /// No description provided for @welcomeCategoryModeFlatFeature2.
  ///
  /// In en, this message translates to:
  /// **'Perfect for simple categorization'**
  String get welcomeCategoryModeFlatFeature2;

  /// No description provided for @welcomeCategoryModeFlatFeature3.
  ///
  /// In en, this message translates to:
  /// **'Quick selection, efficient tracking'**
  String get welcomeCategoryModeFlatFeature3;

  /// No description provided for @welcomeCategoryModeHierarchicalTitle.
  ///
  /// In en, this message translates to:
  /// **'Hierarchical Categories'**
  String get welcomeCategoryModeHierarchicalTitle;

  /// No description provided for @welcomeCategoryModeHierarchicalDescription.
  ///
  /// In en, this message translates to:
  /// **'Detailed management'**
  String get welcomeCategoryModeHierarchicalDescription;

  /// No description provided for @welcomeCategoryModeHierarchicalFeature1.
  ///
  /// In en, this message translates to:
  /// **'Support parent-child category levels'**
  String get welcomeCategoryModeHierarchicalFeature1;

  /// No description provided for @welcomeCategoryModeHierarchicalFeature2.
  ///
  /// In en, this message translates to:
  /// **'More detailed transaction classification'**
  String get welcomeCategoryModeHierarchicalFeature2;

  /// No description provided for @welcomeCategoryModeHierarchicalFeature3.
  ///
  /// In en, this message translates to:
  /// **'Perfect for detailed management'**
  String get welcomeCategoryModeHierarchicalFeature3;

  /// No description provided for @welcomeCategoryModeNoneTitle.
  ///
  /// In en, this message translates to:
  /// **'No Categories'**
  String get welcomeCategoryModeNoneTitle;

  /// No description provided for @welcomeCategoryModeNoneDescription.
  ///
  /// In en, this message translates to:
  /// **'Fully customizable, add as needed'**
  String get welcomeCategoryModeNoneDescription;

  /// No description provided for @welcomeCategoryModeNoneFeature1.
  ///
  /// In en, this message translates to:
  /// **'No preset categories'**
  String get welcomeCategoryModeNoneFeature1;

  /// No description provided for @welcomeCategoryModeNoneFeature2.
  ///
  /// In en, this message translates to:
  /// **'Create categories based on your needs'**
  String get welcomeCategoryModeNoneFeature2;

  /// No description provided for @welcomeCategoryModeNoneFeature3.
  ///
  /// In en, this message translates to:
  /// **'Perfect for custom classification needs'**
  String get welcomeCategoryModeNoneFeature3;

  /// No description provided for @welcomeExistingUserTitle.
  ///
  /// In en, this message translates to:
  /// **'Existing User?'**
  String get welcomeExistingUserTitle;

  /// No description provided for @welcomeExistingUserButton.
  ///
  /// In en, this message translates to:
  /// **'Import Config'**
  String get welcomeExistingUserButton;

  /// No description provided for @welcomeImportingConfig.
  ///
  /// In en, this message translates to:
  /// **'Importing configuration...'**
  String get welcomeImportingConfig;

  /// No description provided for @welcomeImportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Configuration imported successfully'**
  String get welcomeImportSuccess;

  /// No description provided for @welcomeImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Import failed: {error}'**
  String welcomeImportFailed(String error);

  /// No description provided for @welcomeImportNoFile.
  ///
  /// In en, this message translates to:
  /// **'No file selected'**
  String get welcomeImportNoFile;

  /// No description provided for @welcomeImportAttachmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Import Attachments'**
  String get welcomeImportAttachmentTitle;

  /// No description provided for @welcomeImportAttachmentDesc.
  ///
  /// In en, this message translates to:
  /// **'Would you like to import attachment files as well?'**
  String get welcomeImportAttachmentDesc;

  /// No description provided for @welcomeImportAttachmentButton.
  ///
  /// In en, this message translates to:
  /// **'Select Attachment File'**
  String get welcomeImportAttachmentButton;

  /// No description provided for @welcomeImportAttachmentSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get welcomeImportAttachmentSkip;

  /// No description provided for @welcomeImportAttachmentSuccess.
  ///
  /// In en, this message translates to:
  /// **'Attachments imported: {imported}'**
  String welcomeImportAttachmentSuccess(int imported);

  /// No description provided for @welcomeImportAttachmentFailed.
  ///
  /// In en, this message translates to:
  /// **'Attachment import failed: {error}'**
  String welcomeImportAttachmentFailed(String error);

  /// No description provided for @welcomeImportingAttachment.
  ///
  /// In en, this message translates to:
  /// **'Importing attachments...'**
  String get welcomeImportingAttachment;

  /// No description provided for @iosVersionWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Requires iOS 16.0 or later'**
  String get iosVersionWarningTitle;

  /// No description provided for @iosVersionWarningDesc.
  ///
  /// In en, this message translates to:
  /// **'Screenshot auto-billing feature uses the App Intents framework introduced in iOS 16. Your device is running an older version and does not support this feature.\n\nPlease upgrade to iOS 16 or later to use this feature.'**
  String get iosVersionWarningDesc;

  /// No description provided for @aiChatTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Assistant'**
  String get aiChatTitle;

  /// No description provided for @aiChatClearHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear History'**
  String get aiChatClearHistory;

  /// No description provided for @aiChatClearHistoryDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear Conversation History'**
  String get aiChatClearHistoryDialogTitle;

  /// No description provided for @aiChatClearHistoryDialogContent.
  ///
  /// In en, this message translates to:
  /// **'Clear the messages in this conversation? Entries you have saved will stay in your ledger.'**
  String get aiChatClearHistoryDialogContent;

  /// No description provided for @aiChatInputHint.
  ///
  /// In en, this message translates to:
  /// **'e.g.: Bought a coffee for \$35'**
  String get aiChatInputHint;

  /// No description provided for @aiQuickCommandsTitle.
  ///
  /// In en, this message translates to:
  /// **'Try a task'**
  String get aiQuickCommandsTitle;

  /// No description provided for @agentSuggestionOverviewTitle.
  ///
  /// In en, this message translates to:
  /// **'This month\'s totals'**
  String get agentSuggestionOverviewTitle;

  /// No description provided for @agentSuggestionOverviewPrompt.
  ///
  /// In en, this message translates to:
  /// **'Summarize this month\'s income, expenses and balance.'**
  String get agentSuggestionOverviewPrompt;

  /// No description provided for @agentSuggestionCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Category shares'**
  String get agentSuggestionCategoryTitle;

  /// No description provided for @agentSuggestionCategoryPrompt.
  ///
  /// In en, this message translates to:
  /// **'What are this month\'s spending shares by top-level category?'**
  String get agentSuggestionCategoryPrompt;

  /// No description provided for @aiQuickCommandsOpen.
  ///
  /// In en, this message translates to:
  /// **'Open suggestions'**
  String get aiQuickCommandsOpen;

  /// No description provided for @aiChatEmptyMessages.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get aiChatEmptyMessages;

  /// No description provided for @aiChatEmptyCurrentLedger.
  ///
  /// In en, this message translates to:
  /// **'Current ledger'**
  String get aiChatEmptyCurrentLedger;

  /// No description provided for @aiChatEmptyStartTitle.
  ///
  /// In en, this message translates to:
  /// **'Start with a transaction or a question'**
  String get aiChatEmptyStartTitle;

  /// No description provided for @aiChatEmptyStartDescription.
  ///
  /// In en, this message translates to:
  /// **'I\'ll answer from this ledger and ask for permission when needed.'**
  String get aiChatEmptyStartDescription;

  /// No description provided for @aiChatEmptyMonthExpense.
  ///
  /// In en, this message translates to:
  /// **'This month\'s spending'**
  String get aiChatEmptyMonthExpense;

  /// No description provided for @aiChatEmptyRecordedTransactions.
  ///
  /// In en, this message translates to:
  /// **'Recorded transactions'**
  String get aiChatEmptyRecordedTransactions;

  /// No description provided for @aiChatEmptyTransactionCount.
  ///
  /// In en, this message translates to:
  /// **'{count} recorded'**
  String aiChatEmptyTransactionCount(int count);

  /// No description provided for @aiChatEmptyQuestionExample.
  ///
  /// In en, this message translates to:
  /// **'Try asking: What did I spend the most on this month?'**
  String get aiChatEmptyQuestionExample;

  /// No description provided for @aiChatEmptyFirstTransactionTitle.
  ///
  /// In en, this message translates to:
  /// **'Start with today\'s first transaction'**
  String get aiChatEmptyFirstTransactionTitle;

  /// No description provided for @aiChatEmptyFirstTransactionDescription.
  ///
  /// In en, this message translates to:
  /// **'Tell me the amount and purpose, and I\'ll help record it.'**
  String get aiChatEmptyFirstTransactionDescription;

  /// No description provided for @aiChatEmptyFirstTransactionExample.
  ///
  /// In en, this message translates to:
  /// **'For example: Lunch cost 28'**
  String get aiChatEmptyFirstTransactionExample;

  /// No description provided for @aiChatMessagesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load messages: {error}'**
  String aiChatMessagesLoadFailed(String error);

  /// No description provided for @aiChatThinking.
  ///
  /// In en, this message translates to:
  /// **'Thinking...'**
  String get aiChatThinking;

  /// No description provided for @aiChatHistoryCleared.
  ///
  /// In en, this message translates to:
  /// **'Conversation history cleared'**
  String get aiChatHistoryCleared;

  /// No description provided for @aiChatCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get aiChatCopy;

  /// No description provided for @aiChatCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get aiChatCopied;

  /// No description provided for @aiChatDeleteMessageConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this message?'**
  String get aiChatDeleteMessageConfirm;

  /// No description provided for @aiChatMessageDeleted.
  ///
  /// In en, this message translates to:
  /// **'Message deleted'**
  String get aiChatMessageDeleted;

  /// No description provided for @aiChatUndone.
  ///
  /// In en, this message translates to:
  /// **'Undone'**
  String get aiChatUndone;

  /// No description provided for @aiChatUndoFailed.
  ///
  /// In en, this message translates to:
  /// **'Undo failed'**
  String get aiChatUndoFailed;

  /// No description provided for @aiChatTransactionNotFound.
  ///
  /// In en, this message translates to:
  /// **'Transaction not found'**
  String get aiChatTransactionNotFound;

  /// No description provided for @aiChatOpenEditorFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to open editor'**
  String get aiChatOpenEditorFailed;

  /// No description provided for @aiChatSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to send'**
  String get aiChatSendFailed;

  /// No description provided for @agentRunFailed.
  ///
  /// In en, this message translates to:
  /// **'AI service is temporarily unavailable. Please try again later.'**
  String get agentRunFailed;

  /// No description provided for @agentNativeToolsUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This model can chat normally, but it does not support the native tool calls required to read or change ledger data. Open Settings > AI Settings > Provider Management to test or switch models.'**
  String get agentNativeToolsUnsupported;

  /// No description provided for @agentTurnTimedOut.
  ///
  /// In en, this message translates to:
  /// **'The AI response timed out. Please try again shortly.'**
  String get agentTurnTimedOut;

  /// No description provided for @agentRecordIncomplete.
  ///
  /// In en, this message translates to:
  /// **'The transaction details are incomplete. Please include an amount and purpose, then try again.'**
  String get agentRecordIncomplete;

  /// No description provided for @agentRecordCreated.
  ///
  /// In en, this message translates to:
  /// **'Created {count, plural, =1{1 transaction} other{{count} transactions}}.'**
  String agentRecordCreated(int count);

  /// No description provided for @agentStepsExceeded.
  ///
  /// In en, this message translates to:
  /// **'This request took too many steps. Please simplify it and try again.'**
  String get agentStepsExceeded;

  /// No description provided for @agentExecutingTool.
  ///
  /// In en, this message translates to:
  /// **'Working: {tool}'**
  String agentExecutingTool(Object tool);

  /// No description provided for @agentToolCompleted.
  ///
  /// In en, this message translates to:
  /// **'Done: {tool}'**
  String agentToolCompleted(Object tool);

  /// No description provided for @agentToolFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not complete: {tool}'**
  String agentToolFailed(Object tool);

  /// No description provided for @agentToolQueryTransactions.
  ///
  /// In en, this message translates to:
  /// **'query transactions'**
  String get agentToolQueryTransactions;

  /// No description provided for @agentToolSpendingSummary.
  ///
  /// In en, this message translates to:
  /// **'summarize spending'**
  String get agentToolSpendingSummary;

  /// No description provided for @agentToolTransactionSummary.
  ///
  /// In en, this message translates to:
  /// **'summarize transactions'**
  String get agentToolTransactionSummary;

  /// No description provided for @agentToolBudgetStatus.
  ///
  /// In en, this message translates to:
  /// **'check budget'**
  String get agentToolBudgetStatus;

  /// No description provided for @agentToolRecurringTransactions.
  ///
  /// In en, this message translates to:
  /// **'view recurring transactions'**
  String get agentToolRecurringTransactions;

  /// No description provided for @agentToolRecordTransaction.
  ///
  /// In en, this message translates to:
  /// **'record transaction'**
  String get agentToolRecordTransaction;

  /// No description provided for @agentToolSaveMemory.
  ///
  /// In en, this message translates to:
  /// **'save memory'**
  String get agentToolSaveMemory;

  /// No description provided for @agentToolForgetMemory.
  ///
  /// In en, this message translates to:
  /// **'forget memory'**
  String get agentToolForgetMemory;

  /// No description provided for @agentPermissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Assistant permissions'**
  String get agentPermissionsTitle;

  /// No description provided for @agentPermissionsIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose what AI Assistant can do here. Read-only tools only view data; tools that change data ask for authorization before running.'**
  String get agentPermissionsIntro;

  /// No description provided for @agentPermissionsReadOnlySection.
  ///
  /// In en, this message translates to:
  /// **'Read-only tools'**
  String get agentPermissionsReadOnlySection;

  /// No description provided for @agentPermissionsReadOnlySectionDescription.
  ///
  /// In en, this message translates to:
  /// **'View ledger information without changing anything.'**
  String get agentPermissionsReadOnlySectionDescription;

  /// No description provided for @agentPermissionsWriteSection.
  ///
  /// In en, this message translates to:
  /// **'Data-changing tools'**
  String get agentPermissionsWriteSection;

  /// No description provided for @agentPermissionsWriteSectionDescription.
  ///
  /// In en, this message translates to:
  /// **'These can change your ledger or local memories; asking every time is recommended.'**
  String get agentPermissionsWriteSectionDescription;

  /// No description provided for @agentPermissionsDefaultsActive.
  ///
  /// In en, this message translates to:
  /// **'All tools are using their default policies'**
  String get agentPermissionsDefaultsActive;

  /// No description provided for @agentPermissionsModifiedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} custom settings'**
  String agentPermissionsModifiedCount(int count);

  /// No description provided for @agentPermissionsRestoreDefaults.
  ///
  /// In en, this message translates to:
  /// **'Restore defaults'**
  String get agentPermissionsRestoreDefaults;

  /// No description provided for @agentPermissionsRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore default permissions?'**
  String get agentPermissionsRestoreTitle;

  /// No description provided for @agentPermissionsRestoreDescription.
  ///
  /// In en, this message translates to:
  /// **'This clears every Always allow setting and restores each tool\'s default permission.'**
  String get agentPermissionsRestoreDescription;

  /// No description provided for @agentPermissionsRestoreConfirm.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get agentPermissionsRestoreConfirm;

  /// No description provided for @agentPermissionAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask every time'**
  String get agentPermissionAsk;

  /// No description provided for @agentPermissionAlwaysAllow.
  ///
  /// In en, this message translates to:
  /// **'Always allow'**
  String get agentPermissionAlwaysAllow;

  /// No description provided for @agentPermissionWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your authorization'**
  String get agentPermissionWaiting;

  /// No description provided for @agentPermissionWriteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save permission settings. Please try again.'**
  String get agentPermissionWriteFailed;

  /// No description provided for @agentAuthorizationPersistenceFailed.
  ///
  /// In en, this message translates to:
  /// **'Permission could not be saved; this operation still follows your choice.'**
  String get agentAuthorizationPersistenceFailed;

  /// No description provided for @agentToolQueryTransactionsDescription.
  ///
  /// In en, this message translates to:
  /// **'View transactions in the current ledger for a selected time range.'**
  String get agentToolQueryTransactionsDescription;

  /// No description provided for @agentToolSpendingSummaryDescription.
  ///
  /// In en, this message translates to:
  /// **'Summarize spending in the current ledger for a selected time range.'**
  String get agentToolSpendingSummaryDescription;

  /// No description provided for @agentToolTransactionSummaryDescription.
  ///
  /// In en, this message translates to:
  /// **'Aggregate transactions in the current ledger by type, category, tag, account, or time period.'**
  String get agentToolTransactionSummaryDescription;

  /// No description provided for @agentToolBudgetStatusDescription.
  ///
  /// In en, this message translates to:
  /// **'View the budget status for the current ledger.'**
  String get agentToolBudgetStatusDescription;

  /// No description provided for @agentToolRecurringTransactionsDescription.
  ///
  /// In en, this message translates to:
  /// **'View enabled recurring transactions in the current ledger.'**
  String get agentToolRecurringTransactionsDescription;

  /// No description provided for @agentToolRecordTransactionDescription.
  ///
  /// In en, this message translates to:
  /// **'Record a transaction from the original text you sent.'**
  String get agentToolRecordTransactionDescription;

  /// No description provided for @agentToolSaveMemoryDescription.
  ///
  /// In en, this message translates to:
  /// **'Save something you explicitly asked the assistant to remember.'**
  String get agentToolSaveMemoryDescription;

  /// No description provided for @agentToolForgetMemoryDescription.
  ///
  /// In en, this message translates to:
  /// **'Delete a saved local memory.'**
  String get agentToolForgetMemoryDescription;

  /// No description provided for @agentToolUnknownDescription.
  ///
  /// In en, this message translates to:
  /// **'Run a local Agent tool.'**
  String get agentToolUnknownDescription;

  /// No description provided for @agentAuthorizationTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow Agent action?'**
  String get agentAuthorizationTitle;

  /// No description provided for @agentAuthorizationCurrentLedger.
  ///
  /// In en, this message translates to:
  /// **'Ledger: current ledger (ID {ledgerId})'**
  String agentAuthorizationCurrentLedger(int ledgerId);

  /// No description provided for @agentAuthorizationAllLedgers.
  ///
  /// In en, this message translates to:
  /// **'Ledger: all accessible ledgers'**
  String get agentAuthorizationAllLedgers;

  /// No description provided for @agentAuthorizationParameters.
  ///
  /// In en, this message translates to:
  /// **'Information used this time'**
  String get agentAuthorizationParameters;

  /// No description provided for @agentAuthorizationNoParameters.
  ///
  /// In en, this message translates to:
  /// **'No parameters need to be shown.'**
  String get agentAuthorizationNoParameters;

  /// No description provided for @agentAuthorizationSourceText.
  ///
  /// In en, this message translates to:
  /// **'Original transaction text'**
  String get agentAuthorizationSourceText;

  /// No description provided for @agentAuthorizationTimeRange.
  ///
  /// In en, this message translates to:
  /// **'Query time range'**
  String get agentAuthorizationTimeRange;

  /// No description provided for @agentAuthorizationSummaryTypes.
  ///
  /// In en, this message translates to:
  /// **'Transaction types'**
  String get agentAuthorizationSummaryTypes;

  /// No description provided for @agentAuthorizationSummaryGroupBy.
  ///
  /// In en, this message translates to:
  /// **'Group by'**
  String get agentAuthorizationSummaryGroupBy;

  /// No description provided for @agentAuthorizationCategoryIds.
  ///
  /// In en, this message translates to:
  /// **'Category IDs'**
  String get agentAuthorizationCategoryIds;

  /// No description provided for @agentAuthorizationTagIds.
  ///
  /// In en, this message translates to:
  /// **'Tag IDs'**
  String get agentAuthorizationTagIds;

  /// No description provided for @agentAuthorizationAccountIds.
  ///
  /// In en, this message translates to:
  /// **'Account IDs'**
  String get agentAuthorizationAccountIds;

  /// No description provided for @agentAuthorizationMemoryContent.
  ///
  /// In en, this message translates to:
  /// **'Memory content'**
  String get agentAuthorizationMemoryContent;

  /// No description provided for @agentAuthorizationMemoryId.
  ///
  /// In en, this message translates to:
  /// **'Memory ID'**
  String get agentAuthorizationMemoryId;

  /// No description provided for @agentAuthorizationDeny.
  ///
  /// In en, this message translates to:
  /// **'Deny'**
  String get agentAuthorizationDeny;

  /// No description provided for @agentAuthorizationAllowOnce.
  ///
  /// In en, this message translates to:
  /// **'Allow once'**
  String get agentAuthorizationAllowOnce;

  /// No description provided for @agentAuthorizationAlwaysAllow.
  ///
  /// In en, this message translates to:
  /// **'Always allow'**
  String get agentAuthorizationAlwaysAllow;

  /// No description provided for @billCardSuccess.
  ///
  /// In en, this message translates to:
  /// **'Booking Successful'**
  String get billCardSuccess;

  /// No description provided for @billCardUndone.
  ///
  /// In en, this message translates to:
  /// **'Undone'**
  String get billCardUndone;

  /// No description provided for @billCardAmount.
  ///
  /// In en, this message translates to:
  /// **'💰 Amount'**
  String get billCardAmount;

  /// No description provided for @billCardCategory.
  ///
  /// In en, this message translates to:
  /// **'🏷️ Category'**
  String get billCardCategory;

  /// No description provided for @billCardTime.
  ///
  /// In en, this message translates to:
  /// **'📅 Time'**
  String get billCardTime;

  /// No description provided for @billCardNote.
  ///
  /// In en, this message translates to:
  /// **'📝 Note'**
  String get billCardNote;

  /// No description provided for @billCardAccount.
  ///
  /// In en, this message translates to:
  /// **'💳 Account'**
  String get billCardAccount;

  /// No description provided for @billCardTransferAccounts.
  ///
  /// In en, this message translates to:
  /// **'🔁 Transfer accounts'**
  String get billCardTransferAccounts;

  /// No description provided for @billCardType.
  ///
  /// In en, this message translates to:
  /// **'↕️ Type'**
  String get billCardType;

  /// No description provided for @billCardExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get billCardExpense;

  /// No description provided for @billCardIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get billCardIncome;

  /// No description provided for @billCardTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get billCardTransfer;

  /// No description provided for @billCardCurrency.
  ///
  /// In en, this message translates to:
  /// **'💱 Currency'**
  String get billCardCurrency;

  /// No description provided for @billCardTags.
  ///
  /// In en, this message translates to:
  /// **'🏷️ Tags'**
  String get billCardTags;

  /// No description provided for @billCardUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get billCardUndo;

  /// No description provided for @billCardEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get billCardEdit;

  /// No description provided for @donationTitle.
  ///
  /// In en, this message translates to:
  /// **'Donate'**
  String get donationTitle;

  /// No description provided for @donationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Buy me a coffee'**
  String get donationSubtitle;

  /// No description provided for @donationEntrySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Support continued development'**
  String get donationEntrySubtitle;

  /// No description provided for @donationDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get donationDescription;

  /// No description provided for @donationDescriptionDetail.
  ///
  /// In en, this message translates to:
  /// **'Thank you for using BeeCount! If this app helps you, feel free to buy the developer a coffee as encouragement. Your support is my motivation to keep improving.'**
  String get donationDescriptionDetail;

  /// No description provided for @donationNoFeatures.
  ///
  /// In en, this message translates to:
  /// **'Note: Donations will not unlock any features. All features remain completely free.'**
  String get donationNoFeatures;

  /// No description provided for @donationNoProducts.
  ///
  /// In en, this message translates to:
  /// **'No products available'**
  String get donationNoProducts;

  /// No description provided for @donationThankYouTitle.
  ///
  /// In en, this message translates to:
  /// **'Thank You!'**
  String get donationThankYouTitle;

  /// No description provided for @donationThankYouMessage.
  ///
  /// In en, this message translates to:
  /// **'Thank you for purchasing {productName}! Your support means a lot to me. I will continue to improve BeeCount to make it even better!'**
  String donationThankYouMessage(String productName);

  /// No description provided for @aiQuickCommandFinancialHealthTitle.
  ///
  /// In en, this message translates to:
  /// **'Financial Health Analysis'**
  String get aiQuickCommandFinancialHealthTitle;

  /// No description provided for @aiQuickCommandFinancialHealthDesc.
  ///
  /// In en, this message translates to:
  /// **'Analyze income-expense balance and savings rate'**
  String get aiQuickCommandFinancialHealthDesc;

  /// No description provided for @aiQuickCommandFinancialHealthPrompt.
  ///
  /// In en, this message translates to:
  /// **'Please analyze my financial health based on the following data:\n\n[monthlyStats]\n\n[recentTrends]\n\nPlease provide professional analysis and suggestions from the perspectives of income-expense balance, savings rate, and spending trends. Please respond in English.'**
  String get aiQuickCommandFinancialHealthPrompt;

  /// No description provided for @aiQuickCommandMonthlyExpenseTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly Expense Summary'**
  String get aiQuickCommandMonthlyExpenseTitle;

  /// No description provided for @aiQuickCommandMonthlyExpenseDesc.
  ///
  /// In en, this message translates to:
  /// **'Monthly expense analysis and recommendations'**
  String get aiQuickCommandMonthlyExpenseDesc;

  /// No description provided for @aiQuickCommandMonthlyExpensePrompt.
  ///
  /// In en, this message translates to:
  /// **'Please summarize my monthly expenses based on the following data:\n\n[monthlyStats]\n\n[categoryStats]\n\nPlease analyze which categories account for the highest proportion and provide optimization suggestions. Please respond in English.'**
  String get aiQuickCommandMonthlyExpensePrompt;

  /// No description provided for @aiQuickCommandCategoryAnalysisTitle.
  ///
  /// In en, this message translates to:
  /// **'Category Analysis'**
  String get aiQuickCommandCategoryAnalysisTitle;

  /// No description provided for @aiQuickCommandCategoryAnalysisDesc.
  ///
  /// In en, this message translates to:
  /// **'Analyze spending distribution by category'**
  String get aiQuickCommandCategoryAnalysisDesc;

  /// No description provided for @aiQuickCommandCategoryAnalysisPrompt.
  ///
  /// In en, this message translates to:
  /// **'Please analyze my spending by category based on the following data:\n\n[categoryStats]\n\nPlease point out whether there are unreasonable spending ratios and provide optimization suggestions. Please respond in English.'**
  String get aiQuickCommandCategoryAnalysisPrompt;

  /// No description provided for @aiQuickCommandBudgetPlanningTitle.
  ///
  /// In en, this message translates to:
  /// **'Budget Planning'**
  String get aiQuickCommandBudgetPlanningTitle;

  /// No description provided for @aiQuickCommandBudgetPlanningDesc.
  ///
  /// In en, this message translates to:
  /// **'Smart budget recommendations'**
  String get aiQuickCommandBudgetPlanningDesc;

  /// No description provided for @aiQuickCommandBudgetPlanningPrompt.
  ///
  /// In en, this message translates to:
  /// **'Please help me plan a reasonable budget based on the following data:\n\n[monthlyStats]\n\n[recentTrends]\n\nPlease provide specific budget amounts and execution suggestions for each category. Please respond in English.'**
  String get aiQuickCommandBudgetPlanningPrompt;

  /// No description provided for @aiQuickCommandAbnormalExpenseTitle.
  ///
  /// In en, this message translates to:
  /// **'Abnormal Expense Alert'**
  String get aiQuickCommandAbnormalExpenseTitle;

  /// No description provided for @aiQuickCommandAbnormalExpenseDesc.
  ///
  /// In en, this message translates to:
  /// **'Identify unusual spending'**
  String get aiQuickCommandAbnormalExpenseDesc;

  /// No description provided for @aiQuickCommandAbnormalExpensePrompt.
  ///
  /// In en, this message translates to:
  /// **'Please check if there are any abnormal expenses based on the following data:\n\n[recentTransactions]\n\n[monthlyStats]\n\nPlease identify significantly higher expenses than usual and provide analysis. Please respond in English.'**
  String get aiQuickCommandAbnormalExpensePrompt;

  /// No description provided for @aiQuickCommandSavingTipsTitle.
  ///
  /// In en, this message translates to:
  /// **'Saving Tips'**
  String get aiQuickCommandSavingTipsTitle;

  /// No description provided for @aiQuickCommandSavingTipsDesc.
  ///
  /// In en, this message translates to:
  /// **'Personalized money-saving suggestions'**
  String get aiQuickCommandSavingTipsDesc;

  /// No description provided for @aiQuickCommandSavingTipsPrompt.
  ///
  /// In en, this message translates to:
  /// **'Please provide practical money-saving suggestions based on the following data:\n\n[categoryStats]\n\n[recentTrends]\n\nPlease give 3-5 specific and actionable suggestions. Please respond in English.'**
  String get aiQuickCommandSavingTipsPrompt;

  /// No description provided for @billCardUnknownLedger.
  ///
  /// In en, this message translates to:
  /// **'Unknown Ledger'**
  String get billCardUnknownLedger;

  /// No description provided for @aiPromptEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Prompt Editor'**
  String get aiPromptEditTitle;

  /// No description provided for @aiPromptEditSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Customize AI bill recognition prompt'**
  String get aiPromptEditSubtitle;

  /// No description provided for @aiPromptAdvancedSettings.
  ///
  /// In en, this message translates to:
  /// **'Advanced Settings'**
  String get aiPromptAdvancedSettings;

  /// No description provided for @aiAdvancedSettingsDesc.
  ///
  /// In en, this message translates to:
  /// **'Customize the bill recognition prompt'**
  String get aiAdvancedSettingsDesc;

  /// No description provided for @aiPromptEditEntry.
  ///
  /// In en, this message translates to:
  /// **'Prompt Editor'**
  String get aiPromptEditEntry;

  /// No description provided for @aiPromptEditEntryDesc.
  ///
  /// In en, this message translates to:
  /// **'Customize AI bill recognition prompt, shareable with others'**
  String get aiPromptEditEntryDesc;

  /// No description provided for @aiPromptVariables.
  ///
  /// In en, this message translates to:
  /// **'Variables'**
  String get aiPromptVariables;

  /// No description provided for @aiPromptVariablesHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to view available variables'**
  String get aiPromptVariablesHint;

  /// No description provided for @aiPromptContent.
  ///
  /// In en, this message translates to:
  /// **'Prompt Content'**
  String get aiPromptContent;

  /// No description provided for @aiPromptUnsaved.
  ///
  /// In en, this message translates to:
  /// **'Unsaved'**
  String get aiPromptUnsaved;

  /// No description provided for @aiPromptInputHint.
  ///
  /// In en, this message translates to:
  /// **'Enter prompt...'**
  String get aiPromptInputHint;

  /// No description provided for @aiPromptPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get aiPromptPreview;

  /// No description provided for @aiPromptSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get aiPromptSave;

  /// No description provided for @aiPromptSaved.
  ///
  /// In en, this message translates to:
  /// **'Prompt saved'**
  String get aiPromptSaved;

  /// No description provided for @aiPromptResetDefault.
  ///
  /// In en, this message translates to:
  /// **'Reset to Default'**
  String get aiPromptResetDefault;

  /// No description provided for @aiPromptResetConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset to Default'**
  String get aiPromptResetConfirmTitle;

  /// No description provided for @aiPromptResetConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to reset to default prompt? Your custom content will be lost.'**
  String get aiPromptResetConfirmMessage;

  /// No description provided for @aiPromptPasted.
  ///
  /// In en, this message translates to:
  /// **'Pasted'**
  String get aiPromptPasted;

  /// No description provided for @aiPromptPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Prompt Preview'**
  String get aiPromptPreviewTitle;

  /// No description provided for @aiPromptPreviewNote.
  ///
  /// In en, this message translates to:
  /// **'Preview uses sample data for variables. Real data will be used at runtime.'**
  String get aiPromptPreviewNote;

  /// No description provided for @aiPromptVarInputSource.
  ///
  /// In en, this message translates to:
  /// **'Input source description, e.g. \"From the following payment bill text\"'**
  String get aiPromptVarInputSource;

  /// No description provided for @aiPromptVarCurrentTime.
  ///
  /// In en, this message translates to:
  /// **'Current date and time, e.g. \"2025-01-15 14:30\"'**
  String get aiPromptVarCurrentTime;

  /// No description provided for @aiPromptVarCurrentDate.
  ///
  /// In en, this message translates to:
  /// **'Current date, e.g. \"2025-01-15\"'**
  String get aiPromptVarCurrentDate;

  /// No description provided for @aiPromptVarOcrText.
  ///
  /// In en, this message translates to:
  /// **'User input text content'**
  String get aiPromptVarOcrText;

  /// No description provided for @aiPromptVarCategories.
  ///
  /// In en, this message translates to:
  /// **'Expense and income category list'**
  String get aiPromptVarCategories;

  /// No description provided for @aiPromptVarAccounts.
  ///
  /// In en, this message translates to:
  /// **'User\'s account list (may be empty)'**
  String get aiPromptVarAccounts;

  /// No description provided for @aiModelTitle.
  ///
  /// In en, this message translates to:
  /// **'Text Reasoning Model'**
  String get aiModelTitle;

  /// No description provided for @aiVisionModelTitle.
  ///
  /// In en, this message translates to:
  /// **'Vision Model'**
  String get aiVisionModelTitle;

  /// No description provided for @aiModelFast.
  ///
  /// In en, this message translates to:
  /// **'Faster'**
  String get aiModelFast;

  /// No description provided for @aiModelAccurate.
  ///
  /// In en, this message translates to:
  /// **'Accurate'**
  String get aiModelAccurate;

  /// No description provided for @aiModelSwitched.
  ///
  /// In en, this message translates to:
  /// **'Switched to {modelName}'**
  String aiModelSwitched(String modelName);

  /// No description provided for @aiCustomBaseUrlHelper.
  ///
  /// In en, this message translates to:
  /// **'Standard chat API or self-hosted service URL, e.g. https://api.example.com/v1'**
  String get aiCustomBaseUrlHelper;

  /// No description provided for @aiTextModelTitle.
  ///
  /// In en, this message translates to:
  /// **'Text Model'**
  String get aiTextModelTitle;

  /// No description provided for @aiAudioModelTitle.
  ///
  /// In en, this message translates to:
  /// **'Audio Model'**
  String get aiAudioModelTitle;

  /// No description provided for @tagManageTitle.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tagManageTitle;

  /// No description provided for @tagManageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage transaction tags'**
  String get tagManageSubtitle;

  /// No description provided for @tagManageEmpty.
  ///
  /// In en, this message translates to:
  /// **'No tags yet'**
  String get tagManageEmpty;

  /// No description provided for @tagManageEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add a tag'**
  String get tagManageEmptyHint;

  /// No description provided for @tagManageGenerateDefault.
  ///
  /// In en, this message translates to:
  /// **'Generate Default Tags'**
  String get tagManageGenerateDefault;

  /// No description provided for @tagManageGenerateDefaultConfirm.
  ///
  /// In en, this message translates to:
  /// **'Generate default tags? Existing tags with the same name will not be overwritten.'**
  String get tagManageGenerateDefaultConfirm;

  /// No description provided for @tagManageGenerateDefaultSuccess.
  ///
  /// In en, this message translates to:
  /// **'Default tags generated'**
  String get tagManageGenerateDefaultSuccess;

  /// No description provided for @tagEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Tag'**
  String get tagEditTitle;

  /// No description provided for @tagAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Tag'**
  String get tagAddTitle;

  /// No description provided for @tagNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Tag Name'**
  String get tagNameLabel;

  /// No description provided for @tagNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter tag name'**
  String get tagNameHint;

  /// No description provided for @tagNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Tag name is required'**
  String get tagNameRequired;

  /// No description provided for @tagNameDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Tag name already exists'**
  String get tagNameDuplicate;

  /// No description provided for @tagColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Tag Color'**
  String get tagColorLabel;

  /// No description provided for @tagCreateSuccess.
  ///
  /// In en, this message translates to:
  /// **'Tag created'**
  String get tagCreateSuccess;

  /// No description provided for @tagUpdateSuccess.
  ///
  /// In en, this message translates to:
  /// **'Tag updated'**
  String get tagUpdateSuccess;

  /// No description provided for @tagDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Tag'**
  String get tagDeleteConfirmTitle;

  /// No description provided for @tagDeleteConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete tag \"{name}\"? This will not affect associated transactions.'**
  String tagDeleteConfirmMessage(String name);

  /// No description provided for @tagDeleteSuccess.
  ///
  /// In en, this message translates to:
  /// **'Tag deleted'**
  String get tagDeleteSuccess;

  /// No description provided for @tagSelectTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Tags'**
  String get tagSelectTitle;

  /// No description provided for @tagSelectHint.
  ///
  /// In en, this message translates to:
  /// **'Multiple selection'**
  String get tagSelectHint;

  /// No description provided for @tagSelectCreateNew.
  ///
  /// In en, this message translates to:
  /// **'Create New Tag'**
  String get tagSelectCreateNew;

  /// No description provided for @tagSelectOwnerManaged.
  ///
  /// In en, this message translates to:
  /// **'Shared ledger tags are managed by the owner'**
  String get tagSelectOwnerManaged;

  /// No description provided for @tagSelectRecentlyUsed.
  ///
  /// In en, this message translates to:
  /// **'Recently Used'**
  String get tagSelectRecentlyUsed;

  /// No description provided for @tagSelectAllTags.
  ///
  /// In en, this message translates to:
  /// **'All Tags'**
  String get tagSelectAllTags;

  /// No description provided for @tagTransactionCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 transaction} other{{count} transactions}}'**
  String tagTransactionCount(int count);

  /// No description provided for @tagDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Tag Details'**
  String get tagDetailTitle;

  /// No description provided for @tagDetailTotalCount.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get tagDetailTotalCount;

  /// No description provided for @tagDetailTotalExpense.
  ///
  /// In en, this message translates to:
  /// **'Total Expense'**
  String get tagDetailTotalExpense;

  /// No description provided for @tagDetailTotalIncome.
  ///
  /// In en, this message translates to:
  /// **'Total Income'**
  String get tagDetailTotalIncome;

  /// No description provided for @tagDetailTransactionList.
  ///
  /// In en, this message translates to:
  /// **'Related Transactions'**
  String get tagDetailTransactionList;

  /// No description provided for @tagDetailNoTransactions.
  ///
  /// In en, this message translates to:
  /// **'No related transactions'**
  String get tagDetailNoTransactions;

  /// No description provided for @tagDetailNoTransactionsHint.
  ///
  /// In en, this message translates to:
  /// **'Transactions with this tag will appear here'**
  String get tagDetailNoTransactionsHint;

  /// No description provided for @tagNotFound.
  ///
  /// In en, this message translates to:
  /// **'Tag not found'**
  String get tagNotFound;

  /// No description provided for @tagDefaultMeituan.
  ///
  /// In en, this message translates to:
  /// **'Meituan'**
  String get tagDefaultMeituan;

  /// No description provided for @tagDefaultEleme.
  ///
  /// In en, this message translates to:
  /// **'Eleme'**
  String get tagDefaultEleme;

  /// No description provided for @tagDefaultTaobao.
  ///
  /// In en, this message translates to:
  /// **'Taobao'**
  String get tagDefaultTaobao;

  /// No description provided for @tagDefaultJD.
  ///
  /// In en, this message translates to:
  /// **'JD.com'**
  String get tagDefaultJD;

  /// No description provided for @tagDefaultPDD.
  ///
  /// In en, this message translates to:
  /// **'Pinduoduo'**
  String get tagDefaultPDD;

  /// No description provided for @tagDefaultStarbucks.
  ///
  /// In en, this message translates to:
  /// **'Starbucks'**
  String get tagDefaultStarbucks;

  /// No description provided for @tagDefaultLuckin.
  ///
  /// In en, this message translates to:
  /// **'Luckin Coffee'**
  String get tagDefaultLuckin;

  /// No description provided for @tagDefaultMcDonalds.
  ///
  /// In en, this message translates to:
  /// **'McDonald\'s'**
  String get tagDefaultMcDonalds;

  /// No description provided for @tagDefaultKFC.
  ///
  /// In en, this message translates to:
  /// **'KFC'**
  String get tagDefaultKFC;

  /// No description provided for @tagDefaultHema.
  ///
  /// In en, this message translates to:
  /// **'Hema'**
  String get tagDefaultHema;

  /// No description provided for @tagDefaultSams.
  ///
  /// In en, this message translates to:
  /// **'Sam\'s Club'**
  String get tagDefaultSams;

  /// No description provided for @tagDefaultCostco.
  ///
  /// In en, this message translates to:
  /// **'Costco'**
  String get tagDefaultCostco;

  /// No description provided for @tagDefaultBusinessTrip.
  ///
  /// In en, this message translates to:
  /// **'Business Trip'**
  String get tagDefaultBusinessTrip;

  /// No description provided for @tagDefaultTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get tagDefaultTravel;

  /// No description provided for @tagDefaultDining.
  ///
  /// In en, this message translates to:
  /// **'Dining Out'**
  String get tagDefaultDining;

  /// No description provided for @tagDefaultOnlineShopping.
  ///
  /// In en, this message translates to:
  /// **'Online Shopping'**
  String get tagDefaultOnlineShopping;

  /// No description provided for @tagDefaultDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get tagDefaultDaily;

  /// No description provided for @tagDefaultReimbursement.
  ///
  /// In en, this message translates to:
  /// **'Reimbursable'**
  String get tagDefaultReimbursement;

  /// No description provided for @tagDefaultRefundable.
  ///
  /// In en, this message translates to:
  /// **'Refundable'**
  String get tagDefaultRefundable;

  /// No description provided for @tagDefaultRefunded.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get tagDefaultRefunded;

  /// No description provided for @tagDefaultVoiceBilling.
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get tagDefaultVoiceBilling;

  /// No description provided for @tagDefaultImageBilling.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get tagDefaultImageBilling;

  /// No description provided for @tagDefaultCameraBilling.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get tagDefaultCameraBilling;

  /// No description provided for @tagDefaultAiBilling.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get tagDefaultAiBilling;

  /// No description provided for @tagShare.
  ///
  /// In en, this message translates to:
  /// **'Share Tags'**
  String get tagShare;

  /// No description provided for @tagImport.
  ///
  /// In en, this message translates to:
  /// **'Import Tags'**
  String get tagImport;

  /// No description provided for @tagClearUnused.
  ///
  /// In en, this message translates to:
  /// **'Clear Unused'**
  String get tagClearUnused;

  /// No description provided for @tagShareSuccess.
  ///
  /// In en, this message translates to:
  /// **'Saved to {path}'**
  String tagShareSuccess(String path);

  /// No description provided for @tagShareSubject.
  ///
  /// In en, this message translates to:
  /// **'BeeCount Tags Configuration'**
  String get tagShareSubject;

  /// No description provided for @tagShareFailed.
  ///
  /// In en, this message translates to:
  /// **'Share failed'**
  String get tagShareFailed;

  /// No description provided for @tagImportInvalidFile.
  ///
  /// In en, this message translates to:
  /// **'Please select a YAML file'**
  String get tagImportInvalidFile;

  /// No description provided for @tagImportNoTags.
  ///
  /// In en, this message translates to:
  /// **'No tags found in file'**
  String get tagImportNoTags;

  /// No description provided for @tagImportModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Import Mode'**
  String get tagImportModeTitle;

  /// No description provided for @tagImportModeMerge.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get tagImportModeMerge;

  /// No description provided for @tagImportModeMergeDesc.
  ///
  /// In en, this message translates to:
  /// **'Keep existing tags, add new ones'**
  String get tagImportModeMergeDesc;

  /// No description provided for @tagImportModeOverwrite.
  ///
  /// In en, this message translates to:
  /// **'Overwrite'**
  String get tagImportModeOverwrite;

  /// No description provided for @tagImportModeOverwriteDesc.
  ///
  /// In en, this message translates to:
  /// **'Clear unused tags before import'**
  String get tagImportModeOverwriteDesc;

  /// No description provided for @tagImportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Import successful'**
  String get tagImportSuccess;

  /// No description provided for @tagImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Import failed'**
  String get tagImportFailed;

  /// No description provided for @tagClearUnusedEmpty.
  ///
  /// In en, this message translates to:
  /// **'No unused tags'**
  String get tagClearUnusedEmpty;

  /// No description provided for @tagClearUnusedTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear Unused Tags'**
  String get tagClearUnusedTitle;

  /// No description provided for @tagClearUnusedMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete {count} unused tags?'**
  String tagClearUnusedMessage(int count);

  /// No description provided for @tagClearUnusedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Deleted {count} tags'**
  String tagClearUnusedSuccess(int count);

  /// No description provided for @tagClearUnusedFailed.
  ///
  /// In en, this message translates to:
  /// **'Clear failed'**
  String get tagClearUnusedFailed;

  /// No description provided for @homeSwitchLedger.
  ///
  /// In en, this message translates to:
  /// **'Select Ledger'**
  String get homeSwitchLedger;

  /// No description provided for @homeManageLedgers.
  ///
  /// In en, this message translates to:
  /// **'Manage Ledgers'**
  String get homeManageLedgers;

  /// No description provided for @budgetTitle.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get budgetTitle;

  /// No description provided for @budgetShowOnHome.
  ///
  /// In en, this message translates to:
  /// **'Show budget on home'**
  String get budgetShowOnHome;

  /// No description provided for @budgetEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'No budget set yet'**
  String get budgetEmptyHint;

  /// No description provided for @budgetAddTotal.
  ///
  /// In en, this message translates to:
  /// **'Add Total Budget'**
  String get budgetAddTotal;

  /// No description provided for @budgetMonthlyBudget.
  ///
  /// In en, this message translates to:
  /// **'Monthly Budget'**
  String get budgetMonthlyBudget;

  /// No description provided for @budgetUsed.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get budgetUsed;

  /// No description provided for @budgetRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get budgetRemaining;

  /// No description provided for @budgetReserveToggle.
  ///
  /// In en, this message translates to:
  /// **'Reserve recurring expenses for this period'**
  String get budgetReserveToggle;

  /// No description provided for @budgetReserved.
  ///
  /// In en, this message translates to:
  /// **'Reserved for recurring expenses'**
  String get budgetReserved;

  /// No description provided for @budgetDisposable.
  ///
  /// In en, this message translates to:
  /// **'Available to spend'**
  String get budgetDisposable;

  /// No description provided for @budgetReserveUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Recurring expenses cannot be estimated right now'**
  String get budgetReserveUnavailable;

  /// No description provided for @budgetReserveDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get budgetReserveDetails;

  /// No description provided for @budgetReserveTitle.
  ///
  /// In en, this message translates to:
  /// **'Reserved expenses'**
  String get budgetReserveTitle;

  /// No description provided for @budgetReservePending.
  ///
  /// In en, this message translates to:
  /// **'Not yet posted'**
  String get budgetReservePending;

  /// No description provided for @budgetReserveCount.
  ///
  /// In en, this message translates to:
  /// **'{count} scheduled · Total'**
  String budgetReserveCount(int count);

  /// No description provided for @budgetReserveTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get budgetReserveTotal;

  /// No description provided for @budgetReserveEmpty.
  ///
  /// In en, this message translates to:
  /// **'No pending recurring expenses this period'**
  String get budgetReserveEmpty;

  /// No description provided for @budgetReserveNoItems.
  ///
  /// In en, this message translates to:
  /// **'Only the reserved total is available from this server.'**
  String get budgetReserveNoItems;

  /// No description provided for @budgetReserveDays.
  ///
  /// In en, this message translates to:
  /// **'{days} days left, including today'**
  String budgetReserveDays(int days);

  /// No description provided for @budgetDaysRemaining.
  ///
  /// In en, this message translates to:
  /// **'{days} days remaining'**
  String budgetDaysRemaining(int days);

  /// No description provided for @budgetDailyAvailable.
  ///
  /// In en, this message translates to:
  /// **'Daily available {amount}'**
  String budgetDailyAvailable(String amount);

  /// No description provided for @budgetCategoryBudgets.
  ///
  /// In en, this message translates to:
  /// **'Category Budgets'**
  String get budgetCategoryBudgets;

  /// No description provided for @budgetEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Budget'**
  String get budgetEditTitle;

  /// No description provided for @budgetAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Budget'**
  String get budgetAddTitle;

  /// No description provided for @budgetTypeTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Budget'**
  String get budgetTypeTotalLabel;

  /// No description provided for @budgetTypeCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category Budget'**
  String get budgetTypeCategoryLabel;

  /// No description provided for @budgetAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Budget Amount'**
  String get budgetAmountLabel;

  /// No description provided for @budgetAmountHint.
  ///
  /// In en, this message translates to:
  /// **'Enter budget amount'**
  String get budgetAmountHint;

  /// No description provided for @budgetCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Select Category'**
  String get budgetCategoryLabel;

  /// No description provided for @budgetCategoryHint.
  ///
  /// In en, this message translates to:
  /// **'Select budget category'**
  String get budgetCategoryHint;

  /// No description provided for @budgetCategoryAlreadySet.
  ///
  /// In en, this message translates to:
  /// **'This category already has a budget. Choose another category.'**
  String get budgetCategoryAlreadySet;

  /// No description provided for @budgetNoAvailableCategory.
  ///
  /// In en, this message translates to:
  /// **'No budget categories available'**
  String get budgetNoAvailableCategory;

  /// No description provided for @budgetStartDayLabel.
  ///
  /// In en, this message translates to:
  /// **'Start Day'**
  String get budgetStartDayLabel;

  /// No description provided for @budgetPeriodLabel.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get budgetPeriodLabel;

  /// No description provided for @budgetSaveSuccess.
  ///
  /// In en, this message translates to:
  /// **'Budget saved'**
  String get budgetSaveSuccess;

  /// No description provided for @budgetDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this budget?'**
  String get budgetDeleteConfirm;

  /// No description provided for @budgetDeleteSuccess.
  ///
  /// In en, this message translates to:
  /// **'Budget deleted'**
  String get budgetDeleteSuccess;

  /// No description provided for @attachmentAdd.
  ///
  /// In en, this message translates to:
  /// **'Add Image'**
  String get attachmentAdd;

  /// No description provided for @attachmentTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get attachmentTakePhoto;

  /// No description provided for @attachmentChooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get attachmentChooseFromGallery;

  /// No description provided for @attachmentMaxReached.
  ///
  /// In en, this message translates to:
  /// **'Maximum attachments reached'**
  String get attachmentMaxReached;

  /// No description provided for @attachmentDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this attachment?'**
  String get attachmentDeleteConfirm;

  /// No description provided for @attachmentCount.
  ///
  /// In en, this message translates to:
  /// **'{count} images'**
  String attachmentCount(int count);

  /// No description provided for @commonDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get commonDeleted;

  /// No description provided for @attachmentExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export Attachments'**
  String get attachmentExportTitle;

  /// No description provided for @attachmentExportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Export all attachments as a compressed file'**
  String get attachmentExportSubtitle;

  /// No description provided for @attachmentImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import Attachments'**
  String get attachmentImportTitle;

  /// No description provided for @attachmentImportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Import attachments from a compressed file'**
  String get attachmentImportSubtitle;

  /// No description provided for @attachmentExportEmpty.
  ///
  /// In en, this message translates to:
  /// **'No attachments to export'**
  String get attachmentExportEmpty;

  /// No description provided for @attachmentExportProgress.
  ///
  /// In en, this message translates to:
  /// **'Exporting attachments ({current}/{total})'**
  String attachmentExportProgress(int current, int total);

  /// No description provided for @attachmentExportProgressDetail.
  ///
  /// In en, this message translates to:
  /// **'Exporting {attachmentCount} attachment(s) + {iconCount} icon(s) ({current}/{total})'**
  String attachmentExportProgressDetail(int attachmentCount, int iconCount, int current, int total);

  /// No description provided for @attachmentExportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Attachments exported successfully'**
  String get attachmentExportSuccess;

  /// No description provided for @attachmentExportSavedTo.
  ///
  /// In en, this message translates to:
  /// **'Saved to: {path}'**
  String attachmentExportSavedTo(String path);

  /// No description provided for @attachmentImportConflictStrategy.
  ///
  /// In en, this message translates to:
  /// **'Conflict Strategy'**
  String get attachmentImportConflictStrategy;

  /// No description provided for @attachmentImportConflictSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip existing attachments'**
  String get attachmentImportConflictSkip;

  /// No description provided for @attachmentImportConflictOverwrite.
  ///
  /// In en, this message translates to:
  /// **'Overwrite existing attachments'**
  String get attachmentImportConflictOverwrite;

  /// No description provided for @attachmentImportProgress.
  ///
  /// In en, this message translates to:
  /// **'Importing attachments ({current}/{total})'**
  String attachmentImportProgress(int current, int total);

  /// No description provided for @attachmentImportResult.
  ///
  /// In en, this message translates to:
  /// **'Imported {imported}, Skipped {skipped}, Overwritten {overwritten}, Failed {failed}'**
  String attachmentImportResult(int imported, int skipped, int overwritten, int failed);

  /// No description provided for @attachmentImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to import attachments'**
  String get attachmentImportFailed;

  /// No description provided for @attachmentArchiveInfo.
  ///
  /// In en, this message translates to:
  /// **'{count} attachments, exported on {date}'**
  String attachmentArchiveInfo(int count, String date);

  /// No description provided for @attachmentStartImport.
  ///
  /// In en, this message translates to:
  /// **'Start Import'**
  String get attachmentStartImport;

  /// No description provided for @attachmentPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview Attachments'**
  String get attachmentPreview;

  /// No description provided for @attachmentPreviewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count} images in total'**
  String attachmentPreviewSubtitle(int count);

  /// No description provided for @attachmentPreviewEmpty.
  ///
  /// In en, this message translates to:
  /// **'No attachments'**
  String get attachmentPreviewEmpty;

  /// No description provided for @attachmentExportPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Export Preview'**
  String get attachmentExportPreviewTitle;

  /// No description provided for @attachmentImportPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Import Preview'**
  String get attachmentImportPreviewTitle;

  /// No description provided for @shortcutsGuide.
  ///
  /// In en, this message translates to:
  /// **'Shortcuts'**
  String get shortcutsGuide;

  /// No description provided for @shortcutsGuideDesc.
  ///
  /// In en, this message translates to:
  /// **'Quick access to voice, camera billing, etc.'**
  String get shortcutsGuideDesc;

  /// No description provided for @shortcutsIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick Billing'**
  String get shortcutsIntroTitle;

  /// No description provided for @shortcutsIntroDesc.
  ///
  /// In en, this message translates to:
  /// **'Use shortcuts to directly open voice billing, camera billing, and other features from your home screen without opening the app first.'**
  String get shortcutsIntroDesc;

  /// No description provided for @availableShortcuts.
  ///
  /// In en, this message translates to:
  /// **'Available Shortcuts'**
  String get availableShortcuts;

  /// No description provided for @shortcutVoice.
  ///
  /// In en, this message translates to:
  /// **'Voice Billing'**
  String get shortcutVoice;

  /// No description provided for @shortcutVoiceDesc.
  ///
  /// In en, this message translates to:
  /// **'Quickly record bills by voice'**
  String get shortcutVoiceDesc;

  /// No description provided for @shortcutImage.
  ///
  /// In en, this message translates to:
  /// **'Image Billing'**
  String get shortcutImage;

  /// No description provided for @shortcutImageDesc.
  ///
  /// In en, this message translates to:
  /// **'Recognize bills from gallery images'**
  String get shortcutImageDesc;

  /// No description provided for @shortcutCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera Billing'**
  String get shortcutCamera;

  /// No description provided for @shortcutCameraDesc.
  ///
  /// In en, this message translates to:
  /// **'Take photos to recognize bills'**
  String get shortcutCameraDesc;

  /// No description provided for @shortcutNewExpense.
  ///
  /// In en, this message translates to:
  /// **'Quick Expense'**
  String get shortcutNewExpense;

  /// No description provided for @shortcutNewExpenseDesc.
  ///
  /// In en, this message translates to:
  /// **'Open expense entry page directly'**
  String get shortcutNewExpenseDesc;

  /// No description provided for @shortcutNewIncome.
  ///
  /// In en, this message translates to:
  /// **'Quick Income'**
  String get shortcutNewIncome;

  /// No description provided for @shortcutNewIncomeDesc.
  ///
  /// In en, this message translates to:
  /// **'Open income entry page directly'**
  String get shortcutNewIncomeDesc;

  /// No description provided for @shortcutNewTransfer.
  ///
  /// In en, this message translates to:
  /// **'Quick Transfer'**
  String get shortcutNewTransfer;

  /// No description provided for @shortcutNewTransferDesc.
  ///
  /// In en, this message translates to:
  /// **'Open transfer entry page directly'**
  String get shortcutNewTransferDesc;

  /// No description provided for @shortcutUrlCopied.
  ///
  /// In en, this message translates to:
  /// **'URL copied to clipboard'**
  String get shortcutUrlCopied;

  /// No description provided for @howToAddShortcut.
  ///
  /// In en, this message translates to:
  /// **'How to Add Shortcuts'**
  String get howToAddShortcut;

  /// No description provided for @iosShortcutStep1.
  ///
  /// In en, this message translates to:
  /// **'Open the Shortcuts app'**
  String get iosShortcutStep1;

  /// No description provided for @iosShortcutStep2.
  ///
  /// In en, this message translates to:
  /// **'Tap + in the upper right to create a new shortcut'**
  String get iosShortcutStep2;

  /// No description provided for @iosShortcutStep3.
  ///
  /// In en, this message translates to:
  /// **'Add \'Open URL\' action'**
  String get iosShortcutStep3;

  /// No description provided for @iosShortcutStep4.
  ///
  /// In en, this message translates to:
  /// **'Paste the copied URL (e.g., beecount://voice)'**
  String get iosShortcutStep4;

  /// No description provided for @iosShortcutStep5.
  ///
  /// In en, this message translates to:
  /// **'Save and add to home screen'**
  String get iosShortcutStep5;

  /// No description provided for @androidShortcutStep1.
  ///
  /// In en, this message translates to:
  /// **'Download a shortcut creator app (e.g., Shortcut Maker)'**
  String get androidShortcutStep1;

  /// No description provided for @androidShortcutStep2.
  ///
  /// In en, this message translates to:
  /// **'Select \'URL Shortcut\''**
  String get androidShortcutStep2;

  /// No description provided for @androidShortcutStep3.
  ///
  /// In en, this message translates to:
  /// **'Paste the copied URL (e.g., beecount://voice)'**
  String get androidShortcutStep3;

  /// No description provided for @androidShortcutStep4.
  ///
  /// In en, this message translates to:
  /// **'Set icon and name, then add to home screen'**
  String get androidShortcutStep4;

  /// No description provided for @shortcutsTip.
  ///
  /// In en, this message translates to:
  /// **'Tips'**
  String get shortcutsTip;

  /// No description provided for @shortcutsTipDesc.
  ///
  /// In en, this message translates to:
  /// **'Shortcuts require AI features. Make sure AI is enabled and API Key is configured.'**
  String get shortcutsTipDesc;

  /// No description provided for @shortcutOpenShortcutsApp.
  ///
  /// In en, this message translates to:
  /// **'Open Shortcuts App'**
  String get shortcutOpenShortcutsApp;

  /// No description provided for @shortcutAutoAdd.
  ///
  /// In en, this message translates to:
  /// **'Auto Billing API'**
  String get shortcutAutoAdd;

  /// No description provided for @shortcutAutoAddDesc.
  ///
  /// In en, this message translates to:
  /// **'Automatically create bills via URL parameters. Works great with Shortcuts and automation tools.'**
  String get shortcutAutoAddDesc;

  /// No description provided for @shortcutAutoAddExample.
  ///
  /// In en, this message translates to:
  /// **'Example URL:'**
  String get shortcutAutoAddExample;

  /// No description provided for @shortcutAutoAddParams.
  ///
  /// In en, this message translates to:
  /// **'Supported parameters:'**
  String get shortcutAutoAddParams;

  /// No description provided for @shortcutParamAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount (required)'**
  String get shortcutParamAmount;

  /// No description provided for @shortcutParamType.
  ///
  /// In en, this message translates to:
  /// **'Type: expense / income / transfer'**
  String get shortcutParamType;

  /// No description provided for @shortcutParamCategory.
  ///
  /// In en, this message translates to:
  /// **'Category name (must match existing category)'**
  String get shortcutParamCategory;

  /// No description provided for @shortcutParamNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get shortcutParamNote;

  /// No description provided for @shortcutParamAccount.
  ///
  /// In en, this message translates to:
  /// **'Account name (must match existing account)'**
  String get shortcutParamAccount;

  /// No description provided for @shortcutParamTags.
  ///
  /// In en, this message translates to:
  /// **'Tags (comma separated)'**
  String get shortcutParamTags;

  /// No description provided for @shortcutParamDate.
  ///
  /// In en, this message translates to:
  /// **'Date (ISO format, e.g., 2024-01-15)'**
  String get shortcutParamDate;

  /// No description provided for @quickActionImage.
  ///
  /// In en, this message translates to:
  /// **'Photo Billing'**
  String get quickActionImage;

  /// No description provided for @quickActionCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera Billing'**
  String get quickActionCamera;

  /// No description provided for @quickActionVoice.
  ///
  /// In en, this message translates to:
  /// **'Voice Billing'**
  String get quickActionVoice;

  /// No description provided for @quickActionAiChat.
  ///
  /// In en, this message translates to:
  /// **'AI Assistant'**
  String get quickActionAiChat;

  /// No description provided for @calendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendarTitle;

  /// No description provided for @calendarToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get calendarToday;

  /// No description provided for @calendarNoTransactions.
  ///
  /// In en, this message translates to:
  /// **'No transactions'**
  String get calendarNoTransactions;

  /// No description provided for @calendarAddTransaction.
  ///
  /// In en, this message translates to:
  /// **'Add entry on this day'**
  String get calendarAddTransaction;

  /// No description provided for @calendarAddTransactionTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add a record on the selected day'**
  String get calendarAddTransactionTooltip;

  /// No description provided for @commonUncategorized.
  ///
  /// In en, this message translates to:
  /// **'Uncategorized'**
  String get commonUncategorized;

  /// No description provided for @commonSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get commonSaved;

  /// No description provided for @aiProviderManageTitle.
  ///
  /// In en, this message translates to:
  /// **'Provider Management'**
  String get aiProviderManageTitle;

  /// No description provided for @aiProviderManageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage AI service providers'**
  String get aiProviderManageSubtitle;

  /// No description provided for @aiProviderAdd.
  ///
  /// In en, this message translates to:
  /// **'Add Provider'**
  String get aiProviderAdd;

  /// No description provided for @aiProviderBuiltIn.
  ///
  /// In en, this message translates to:
  /// **'Built-in'**
  String get aiProviderBuiltIn;

  /// No description provided for @aiProviderEmpty.
  ///
  /// In en, this message translates to:
  /// **'No providers configured'**
  String get aiProviderEmpty;

  /// No description provided for @aiProviderNoApiKey.
  ///
  /// In en, this message translates to:
  /// **'API Key not configured'**
  String get aiProviderNoApiKey;

  /// No description provided for @aiProviderTapToEdit.
  ///
  /// In en, this message translates to:
  /// **'Tap to edit'**
  String get aiProviderTapToEdit;

  /// No description provided for @aiProviderDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Provider'**
  String get aiProviderDeleteTitle;

  /// No description provided for @aiProviderDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete provider \"{name}\"? Capabilities using this provider will switch to default.'**
  String aiProviderDeleteConfirm(String name);

  /// No description provided for @aiProviderDeleted.
  ///
  /// In en, this message translates to:
  /// **'Provider deleted'**
  String get aiProviderDeleted;

  /// No description provided for @aiProviderEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Provider'**
  String get aiProviderEditTitle;

  /// No description provided for @aiProviderAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Provider'**
  String get aiProviderAddTitle;

  /// No description provided for @aiProviderBasicInfo.
  ///
  /// In en, this message translates to:
  /// **'Basic Info'**
  String get aiProviderBasicInfo;

  /// No description provided for @aiProviderName.
  ///
  /// In en, this message translates to:
  /// **'Provider Name'**
  String get aiProviderName;

  /// No description provided for @aiProviderNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., SiliconFlow, DeepSeek'**
  String get aiProviderNameHint;

  /// No description provided for @aiProviderNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter provider name'**
  String get aiProviderNameRequired;

  /// No description provided for @aiProviderBaseUrlRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter Base URL'**
  String get aiProviderBaseUrlRequired;

  /// No description provided for @aiProviderModels.
  ///
  /// In en, this message translates to:
  /// **'Model Configuration'**
  String get aiProviderModels;

  /// No description provided for @aiProviderModelsHint.
  ///
  /// In en, this message translates to:
  /// **'Empty capabilities cannot use this provider'**
  String get aiProviderModelsHint;

  /// No description provided for @aiCapabilityText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get aiCapabilityText;

  /// No description provided for @aiCapabilityVision.
  ///
  /// In en, this message translates to:
  /// **'Vision'**
  String get aiCapabilityVision;

  /// No description provided for @aiCapabilitySpeech.
  ///
  /// In en, this message translates to:
  /// **'Speech'**
  String get aiCapabilitySpeech;

  /// No description provided for @aiCapabilitySelectTitle.
  ///
  /// In en, this message translates to:
  /// **'Capability Binding'**
  String get aiCapabilitySelectTitle;

  /// No description provided for @aiCapabilitySelectSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select provider for each AI capability'**
  String get aiCapabilitySelectSubtitle;

  /// No description provided for @aiCapabilityTextChat.
  ///
  /// In en, this message translates to:
  /// **'Text Chat'**
  String get aiCapabilityTextChat;

  /// No description provided for @aiCapabilityTextChatDesc.
  ///
  /// In en, this message translates to:
  /// **'For AI chat and text bill extraction'**
  String get aiCapabilityTextChatDesc;

  /// No description provided for @aiCapabilityImageUnderstand.
  ///
  /// In en, this message translates to:
  /// **'Image Understanding'**
  String get aiCapabilityImageUnderstand;

  /// No description provided for @aiCapabilityImageUnderstandDesc.
  ///
  /// In en, this message translates to:
  /// **'For image bill recognition'**
  String get aiCapabilityImageUnderstandDesc;

  /// No description provided for @aiCapabilitySpeechToText.
  ///
  /// In en, this message translates to:
  /// **'Speech to Text'**
  String get aiCapabilitySpeechToText;

  /// No description provided for @aiCapabilitySpeechToTextDesc.
  ///
  /// In en, this message translates to:
  /// **'For voice billing'**
  String get aiCapabilitySpeechToTextDesc;

  /// No description provided for @aiProviderTestRun.
  ///
  /// In en, this message translates to:
  /// **'Tap to test'**
  String get aiProviderTestRun;

  /// No description provided for @aiProviderTestRunning.
  ///
  /// In en, this message translates to:
  /// **'Testing...'**
  String get aiProviderTestRunning;

  /// No description provided for @aiProviderTestSuccess.
  ///
  /// In en, this message translates to:
  /// **'Test passed'**
  String get aiProviderTestSuccess;

  /// No description provided for @aiProviderTestFailed.
  ///
  /// In en, this message translates to:
  /// **'Test failed'**
  String get aiProviderTestFailed;

  /// No description provided for @aiProviderTestAll.
  ///
  /// In en, this message translates to:
  /// **'Test All'**
  String get aiProviderTestAll;

  /// No description provided for @aiProviderTestAllRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry Test'**
  String get aiProviderTestAllRetry;

  /// No description provided for @aiModelInputHelper.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to use default model'**
  String get aiModelInputHelper;

  /// No description provided for @syncPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync Preview'**
  String get syncPreviewTitle;

  /// No description provided for @syncPreviewSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select All'**
  String get syncPreviewSelectAll;

  /// No description provided for @syncPreviewDeselectAll.
  ///
  /// In en, this message translates to:
  /// **'Deselect All'**
  String get syncPreviewDeselectAll;

  /// No description provided for @syncPreviewAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get syncPreviewAdded;

  /// No description provided for @syncPreviewModified.
  ///
  /// In en, this message translates to:
  /// **'Modified'**
  String get syncPreviewModified;

  /// No description provided for @syncPreviewDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get syncPreviewDeleted;

  /// No description provided for @syncPreviewAddedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} added'**
  String syncPreviewAddedCount(int count);

  /// No description provided for @syncPreviewModifiedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} modified'**
  String syncPreviewModifiedCount(int count);

  /// No description provided for @syncPreviewDeletedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} deleted'**
  String syncPreviewDeletedCount(int count);

  /// No description provided for @syncPreviewApply.
  ///
  /// In en, this message translates to:
  /// **'Apply {count} items'**
  String syncPreviewApply(int count);

  /// No description provided for @syncPreviewEmpty.
  ///
  /// In en, this message translates to:
  /// **'Cloud data matches local, no sync needed'**
  String get syncPreviewEmpty;

  /// No description provided for @syncPreviewOldFormat.
  ///
  /// In en, this message translates to:
  /// **'Old cloud format, full replace required'**
  String get syncPreviewOldFormat;

  /// No description provided for @syncPreviewOldFormatMessage.
  ///
  /// In en, this message translates to:
  /// **'Cloud data does not contain sync IDs. Local data will be cleared and re-imported from cloud.'**
  String get syncPreviewOldFormatMessage;

  /// No description provided for @syncPreviewApplied.
  ///
  /// In en, this message translates to:
  /// **'Applied {count} changes'**
  String syncPreviewApplied(int count);

  /// No description provided for @cloudSyncGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'Cloud Sync Guide'**
  String get cloudSyncGuideTitle;

  /// No description provided for @cloudSyncGuideGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get cloudSyncGuideGotIt;

  /// No description provided for @cloudSyncGuideHowItWorks.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get cloudSyncGuideHowItWorks;

  /// No description provided for @cloudSyncGuideHowItem1.
  ///
  /// In en, this message translates to:
  /// **'Upload: packages all current ledger data and uploads to cloud, replacing old cloud data'**
  String get cloudSyncGuideHowItem1;

  /// No description provided for @cloudSyncGuideHowItem2.
  ///
  /// In en, this message translates to:
  /// **'Download: fetches cloud data and compares with local records one by one — you choose which changes to apply'**
  String get cloudSyncGuideHowItem2;

  /// No description provided for @cloudSyncGuideHowItem3.
  ///
  /// In en, this message translates to:
  /// **'The cloud always stores only the last uploaded snapshot, no version history'**
  String get cloudSyncGuideHowItem3;

  /// No description provided for @cloudSyncGuideCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct usage'**
  String get cloudSyncGuideCorrect;

  /// No description provided for @cloudSyncGuideCorrectItem1.
  ///
  /// In en, this message translates to:
  /// **'Edit on one device at a time, upload when done'**
  String get cloudSyncGuideCorrectItem1;

  /// No description provided for @cloudSyncGuideCorrectItem2.
  ///
  /// In en, this message translates to:
  /// **'Download on the new device before starting to edit'**
  String get cloudSyncGuideCorrectItem2;

  /// No description provided for @cloudSyncGuideCorrectItem3.
  ///
  /// In en, this message translates to:
  /// **'Review the preview carefully before applying changes'**
  String get cloudSyncGuideCorrectItem3;

  /// No description provided for @cloudSyncGuideCorrectItem4.
  ///
  /// In en, this message translates to:
  /// **'Follow the pattern: edit → upload → switch device → download → edit'**
  String get cloudSyncGuideCorrectItem4;

  /// No description provided for @cloudSyncGuideWrong.
  ///
  /// In en, this message translates to:
  /// **'What to avoid'**
  String get cloudSyncGuideWrong;

  /// No description provided for @cloudSyncGuideWrongItem1.
  ///
  /// In en, this message translates to:
  /// **'Editing the same ledger on two devices simultaneously — the later upload overwrites the earlier one'**
  String get cloudSyncGuideWrongItem1;

  /// No description provided for @cloudSyncGuideWrongItem2.
  ///
  /// In en, this message translates to:
  /// **'Downloading immediately after upload — cloud services may have seconds to minutes of sync delay, wait a moment'**
  String get cloudSyncGuideWrongItem2;

  /// No description provided for @cloudSyncGuideWrongItem3.
  ///
  /// In en, this message translates to:
  /// **'Going long periods without syncing then downloading many changes at once — easy to miss important differences'**
  String get cloudSyncGuideWrongItem3;

  /// No description provided for @cloudSyncGuideLimitations.
  ///
  /// In en, this message translates to:
  /// **'Known limitations'**
  String get cloudSyncGuideLimitations;

  /// No description provided for @cloudSyncGuideLimitItem1.
  ///
  /// In en, this message translates to:
  /// **'Not real-time: requires manually tapping upload and download'**
  String get cloudSyncGuideLimitItem1;

  /// No description provided for @cloudSyncGuideLimitItem2.
  ///
  /// In en, this message translates to:
  /// **'No conflict merging: does not auto-merge edits from both sides — last upload wins'**
  String get cloudSyncGuideLimitItem2;

  /// No description provided for @cloudSyncGuideLimitItem3.
  ///
  /// In en, this message translates to:
  /// **'Cloud service delay: uploaded files may take seconds to minutes before other devices can read them, depending on your cloud provider'**
  String get cloudSyncGuideLimitItem3;

  /// No description provided for @cloudSyncGuideLimitItem4.
  ///
  /// In en, this message translates to:
  /// **'Excludes attachments: transaction image attachments are not synced — export separately via Data Management'**
  String get cloudSyncGuideLimitItem4;

  /// No description provided for @mineMultiDeviceSyncTitle.
  ///
  /// In en, this message translates to:
  /// **'Multi-device Sync'**
  String get mineMultiDeviceSyncTitle;

  /// No description provided for @mineMultiDeviceSyncSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-check cloud changes when entering page'**
  String get mineMultiDeviceSyncSubtitle;

  /// No description provided for @appLockTitle.
  ///
  /// In en, this message translates to:
  /// **'App Lock'**
  String get appLockTitle;

  /// No description provided for @appLockDesc.
  ///
  /// In en, this message translates to:
  /// **'PIN & biometric to protect privacy'**
  String get appLockDesc;

  /// No description provided for @appLockEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable App Lock'**
  String get appLockEnable;

  /// No description provided for @appLockEnableDesc.
  ///
  /// In en, this message translates to:
  /// **'Require authentication on launch and resume'**
  String get appLockEnableDesc;

  /// No description provided for @appLockSetPin.
  ///
  /// In en, this message translates to:
  /// **'Set PIN'**
  String get appLockSetPin;

  /// No description provided for @appLockChangePin.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get appLockChangePin;

  /// No description provided for @appLockVerifyPin.
  ///
  /// In en, this message translates to:
  /// **'Verify PIN'**
  String get appLockVerifyPin;

  /// No description provided for @appLockVerifyCurrentPin.
  ///
  /// In en, this message translates to:
  /// **'Enter current PIN'**
  String get appLockVerifyCurrentPin;

  /// No description provided for @appLockSetNewPin.
  ///
  /// In en, this message translates to:
  /// **'Set new PIN'**
  String get appLockSetNewPin;

  /// No description provided for @appLockConfirmPin.
  ///
  /// In en, this message translates to:
  /// **'Confirm PIN'**
  String get appLockConfirmPin;

  /// No description provided for @appLockEnterPin.
  ///
  /// In en, this message translates to:
  /// **'Enter PIN'**
  String get appLockEnterPin;

  /// No description provided for @appLockPinSetSuccess.
  ///
  /// In en, this message translates to:
  /// **'PIN set successfully'**
  String get appLockPinSetSuccess;

  /// No description provided for @appLockDisabled.
  ///
  /// In en, this message translates to:
  /// **'App Lock disabled'**
  String get appLockDisabled;

  /// No description provided for @appLockBiometric.
  ///
  /// In en, this message translates to:
  /// **'Biometric Unlock'**
  String get appLockBiometric;

  /// No description provided for @appLockBiometricDesc.
  ///
  /// In en, this message translates to:
  /// **'Use Face ID or fingerprint to unlock'**
  String get appLockBiometricDesc;

  /// No description provided for @appLockBiometricReason.
  ///
  /// In en, this message translates to:
  /// **'Verify identity to unlock Bee Accounting'**
  String get appLockBiometricReason;

  /// No description provided for @appLockTimeout.
  ///
  /// In en, this message translates to:
  /// **'Auto-lock Timeout'**
  String get appLockTimeout;

  /// No description provided for @appLockTimeoutImmediate.
  ///
  /// In en, this message translates to:
  /// **'Immediately'**
  String get appLockTimeoutImmediate;

  /// No description provided for @appLockTimeout1Min.
  ///
  /// In en, this message translates to:
  /// **'After 1 minute'**
  String get appLockTimeout1Min;

  /// No description provided for @appLockTimeout5Min.
  ///
  /// In en, this message translates to:
  /// **'After 5 minutes'**
  String get appLockTimeout5Min;

  /// No description provided for @appLockTimeout15Min.
  ///
  /// In en, this message translates to:
  /// **'After 15 minutes'**
  String get appLockTimeout15Min;

  /// No description provided for @creditCardSettings.
  ///
  /// In en, this message translates to:
  /// **'Credit Card Settings'**
  String get creditCardSettings;

  /// No description provided for @accountTabValuation.
  ///
  /// In en, this message translates to:
  /// **'Valuation'**
  String get accountTabValuation;

  /// No description provided for @creditCardDaysRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select billing & due dates'**
  String get creditCardDaysRequired;

  /// No description provided for @creditLimit.
  ///
  /// In en, this message translates to:
  /// **'Credit Limit'**
  String get creditLimit;

  /// No description provided for @creditLimitHint.
  ///
  /// In en, this message translates to:
  /// **'Enter credit limit'**
  String get creditLimitHint;

  /// No description provided for @billingDay.
  ///
  /// In en, this message translates to:
  /// **'Billing Day'**
  String get billingDay;

  /// No description provided for @paymentDueDay.
  ///
  /// In en, this message translates to:
  /// **'Payment Due Day'**
  String get paymentDueDay;

  /// No description provided for @creditUsed.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get creditUsed;

  /// No description provided for @creditAvailable.
  ///
  /// In en, this message translates to:
  /// **'Est. available'**
  String get creditAvailable;

  /// No description provided for @creditCardOwed.
  ///
  /// In en, this message translates to:
  /// **'Current debt'**
  String get creditCardOwed;

  /// No description provided for @dayOfMonth.
  ///
  /// In en, this message translates to:
  /// **'{day}th of each month'**
  String dayOfMonth(int day);

  /// No description provided for @creditCardReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment Reminder'**
  String get creditCardReminderTitle;

  /// No description provided for @creditCardReminderDesc.
  ///
  /// In en, this message translates to:
  /// **'Remind before payment due date'**
  String get creditCardReminderDesc;

  /// No description provided for @creditCardReminderDaysBefore.
  ///
  /// In en, this message translates to:
  /// **'{days} days before'**
  String creditCardReminderDaysBefore(int days);

  /// No description provided for @creditCardInitialBalanceHint.
  ///
  /// In en, this message translates to:
  /// **'Current debt (negative number)'**
  String get creditCardInitialBalanceHint;

  /// No description provided for @selectDay.
  ///
  /// In en, this message translates to:
  /// **'Select Day'**
  String get selectDay;

  /// No description provided for @accountBankName.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get accountBankName;

  /// No description provided for @accountBankNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. ICBC'**
  String get accountBankNameHint;

  /// No description provided for @accountCardLastFour.
  ///
  /// In en, this message translates to:
  /// **'Last 4 Digits'**
  String get accountCardLastFour;

  /// No description provided for @accountCardLastFourHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 1234'**
  String get accountCardLastFourHint;

  /// No description provided for @accountNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get accountNote;

  /// No description provided for @accountNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Add a note'**
  String get accountNoteHint;

  /// No description provided for @accountMetaInfo.
  ///
  /// In en, this message translates to:
  /// **'Account Info'**
  String get accountMetaInfo;

  /// No description provided for @accountBalanceTrend.
  ///
  /// In en, this message translates to:
  /// **'Balance Trend'**
  String get accountBalanceTrend;

  /// No description provided for @accountCategoryBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Category Breakdown'**
  String get accountCategoryBreakdown;

  /// No description provided for @accountCategoryExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get accountCategoryExpense;

  /// No description provided for @accountCategoryIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get accountCategoryIncome;

  /// No description provided for @accountNoMoreData.
  ///
  /// In en, this message translates to:
  /// **'No more data'**
  String get accountNoMoreData;

  /// No description provided for @totalAssets.
  ///
  /// In en, this message translates to:
  /// **'Total Assets'**
  String get totalAssets;

  /// No description provided for @totalLiabilities.
  ///
  /// In en, this message translates to:
  /// **'Total Liabilities'**
  String get totalLiabilities;

  /// No description provided for @assetAccounts.
  ///
  /// In en, this message translates to:
  /// **'Asset Accounts'**
  String get assetAccounts;

  /// No description provided for @liabilityAccounts.
  ///
  /// In en, this message translates to:
  /// **'Liability Accounts'**
  String get liabilityAccounts;

  /// No description provided for @assetComposition.
  ///
  /// In en, this message translates to:
  /// **'Asset Composition'**
  String get assetComposition;

  /// No description provided for @accountTypeInvestment.
  ///
  /// In en, this message translates to:
  /// **'Investment'**
  String get accountTypeInvestment;

  /// No description provided for @accountTypeLoan.
  ///
  /// In en, this message translates to:
  /// **'Loan'**
  String get accountTypeLoan;

  /// No description provided for @accountTypeReceivable.
  ///
  /// In en, this message translates to:
  /// **'Receivable'**
  String get accountTypeReceivable;

  /// No description provided for @accountTypeRealEstate.
  ///
  /// In en, this message translates to:
  /// **'Real Estate'**
  String get accountTypeRealEstate;

  /// No description provided for @accountTypeVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get accountTypeVehicle;

  /// No description provided for @accountTypeInsurance.
  ///
  /// In en, this message translates to:
  /// **'Insurance'**
  String get accountTypeInsurance;

  /// No description provided for @accountTypeSocialFund.
  ///
  /// In en, this message translates to:
  /// **'Social Fund'**
  String get accountTypeSocialFund;

  /// No description provided for @valuationCurrentValue.
  ///
  /// In en, this message translates to:
  /// **'Current Valuation'**
  String get valuationCurrentValue;

  /// No description provided for @valuationCurrentDebt.
  ///
  /// In en, this message translates to:
  /// **'Current Debt'**
  String get valuationCurrentDebt;

  /// No description provided for @valuationUpdateValue.
  ///
  /// In en, this message translates to:
  /// **'Update Valuation'**
  String get valuationUpdateValue;

  /// No description provided for @valuationUpdateDebt.
  ///
  /// In en, this message translates to:
  /// **'Update Debt'**
  String get valuationUpdateDebt;

  /// No description provided for @valuationLastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated: {date}'**
  String valuationLastUpdated(String date);

  /// No description provided for @valuationAccountHint.
  ///
  /// In en, this message translates to:
  /// **'Enter current valuation'**
  String get valuationAccountHint;

  /// No description provided for @valuationDebtHint.
  ///
  /// In en, this message translates to:
  /// **'Enter current debt amount'**
  String get valuationDebtHint;

  /// No description provided for @accountGroupTradable.
  ///
  /// In en, this message translates to:
  /// **'Daily Accounts'**
  String get accountGroupTradable;

  /// No description provided for @accountGroupValuation.
  ///
  /// In en, this message translates to:
  /// **'Assets/Liabilities'**
  String get accountGroupValuation;

  /// No description provided for @creditCardBillingInfo.
  ///
  /// In en, this message translates to:
  /// **'Bills on {billingDay}th · Due on {paymentDueDay}th'**
  String creditCardBillingInfo(int billingDay, int paymentDueDay);

  /// No description provided for @creditCardDaysUntilPayment.
  ///
  /// In en, this message translates to:
  /// **'{days} days until payment due'**
  String creditCardDaysUntilPayment(int days);

  /// No description provided for @creditCardPaymentDueToday.
  ///
  /// In en, this message translates to:
  /// **'Payment due today'**
  String get creditCardPaymentDueToday;

  /// No description provided for @creditCardQuickRepay.
  ///
  /// In en, this message translates to:
  /// **'Record Repayment'**
  String get creditCardQuickRepay;

  /// No description provided for @budgetManagement.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get budgetManagement;

  /// No description provided for @budgetManagementDesc.
  ///
  /// In en, this message translates to:
  /// **'Set monthly budget and control spending'**
  String get budgetManagementDesc;

  /// No description provided for @budgetSetupHint.
  ///
  /// In en, this message translates to:
  /// **'Set a budget to control monthly spending'**
  String get budgetSetupHint;

  /// No description provided for @budgetSetupAction.
  ///
  /// In en, this message translates to:
  /// **'Set up'**
  String get budgetSetupAction;

  /// No description provided for @cloudSyncPushConflicts.
  ///
  /// In en, this message translates to:
  /// **'Cloud retained its version for {count} conflicting edit(s).'**
  String cloudSyncPushConflicts(int count);

  /// No description provided for @cloudSyncPushUnconfirmed.
  ///
  /// In en, this message translates to:
  /// **'{count} change(s) have not been confirmed and remain queued.'**
  String cloudSyncPushUnconfirmed(int count);

  /// No description provided for @syncPullBlocked.
  ///
  /// In en, this message translates to:
  /// **'Cloud updates blocked'**
  String get syncPullBlocked;

  /// No description provided for @syncPullInvalidField.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t read the {field} for this transaction'**
  String syncPullInvalidField(String field);

  /// No description provided for @syncPullAmbiguousName.
  ///
  /// In en, this message translates to:
  /// **'Several {field} have the same name. We can’t tell which one this transaction uses.'**
  String syncPullAmbiguousName(String field);

  /// No description provided for @syncPullInvalidFormat.
  ///
  /// In en, this message translates to:
  /// **'This device couldn’t read part of the cloud update'**
  String get syncPullInvalidFormat;

  /// No description provided for @syncPullMultipleMatches.
  ///
  /// In en, this message translates to:
  /// **'Several records match. We can’t tell which one to use.'**
  String get syncPullMultipleMatches;

  /// No description provided for @syncPullUnknownError.
  ///
  /// In en, this message translates to:
  /// **'This device couldn’t save the cloud update. The cause is unknown.'**
  String get syncPullUnknownError;

  /// No description provided for @syncPullTransaction.
  ///
  /// In en, this message translates to:
  /// **'Transaction'**
  String get syncPullTransaction;

  /// No description provided for @syncPullTransactionTime.
  ///
  /// In en, this message translates to:
  /// **'Transaction time {time}'**
  String syncPullTransactionTime(String time);

  /// No description provided for @syncPullImpact.
  ///
  /// In en, this message translates to:
  /// **'Incoming updates are paused for all ledgers. You can still record transactions on this device.'**
  String get syncPullImpact;

  /// No description provided for @syncHealthTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync status'**
  String get syncHealthTitle;

  /// No description provided for @cloudSyncHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'How sync works · Why it sometimes stalls'**
  String get cloudSyncHelpTitle;

  /// No description provided for @cloudSyncHelpModesTitle.
  ///
  /// In en, this message translates to:
  /// **'Three sync modes'**
  String get cloudSyncHelpModesTitle;

  /// No description provided for @cloudSyncHelpModesBody.
  ///
  /// In en, this message translates to:
  /// **'• Incremental (automatic, everyday): after you add or edit an entry, only that change is uploaded/downloaded automatically — fast, no manual action. This is what runs all the time.\n• Full upload: the first time you enable cloud sync, or when the cloud has no data for this ledger yet, all local data is pushed to the cloud at once.\n• Full download: on a new device, after a reinstall, or when local is empty, all data is pulled down from the cloud.'**
  String get cloudSyncHelpModesBody;

  /// No description provided for @cloudSyncHelpWhenFullTitle.
  ///
  /// In en, this message translates to:
  /// **'When does a full sync happen?'**
  String get cloudSyncHelpWhenFullTitle;

  /// No description provided for @cloudSyncHelpWhenFullBody.
  ///
  /// In en, this message translates to:
  /// **'A full sync only triggers automatically when one side is empty (first enabling cloud sync / new device / reinstall / after clearing local or cloud data). As long as both sides have data, sync stays incremental and never restarts on its own. To force a full re-sync, you must first clear the data on the corresponding side.'**
  String get cloudSyncHelpWhenFullBody;

  /// No description provided for @cloudSyncHelpStuckTitle.
  ///
  /// In en, this message translates to:
  /// **'Why sync sometimes stalls'**
  String get cloudSyncHelpStuckTitle;

  /// No description provided for @cloudSyncHelpStuckBody.
  ///
  /// In en, this message translates to:
  /// **'• Full upload/download does NOT support resume: if the network drops or the app is killed in the background, it starts over from scratch instead of continuing. For large data, use a stable network (Wi-Fi recommended) and let it finish without switching away.\n• Incremental sync is resume-safe and unaffected in everyday use.'**
  String get cloudSyncHelpStuckBody;

  /// No description provided for @cloudSyncHelpTroubleshootTitle.
  ///
  /// In en, this message translates to:
  /// **'Troubleshooting'**
  String get cloudSyncHelpTroubleshootTitle;

  /// No description provided for @cloudSyncHelpTroubleshootBody.
  ///
  /// In en, this message translates to:
  /// **'• First, pull down on this page to run a Deep Check and compare local vs cloud.\n• Still stuck? Open the Log Center to view sync logs (including failure reasons) for reporting.'**
  String get cloudSyncHelpTroubleshootBody;

  /// No description provided for @cloudSyncHelpOpenLogCenter.
  ///
  /// In en, this message translates to:
  /// **'Open Log Center'**
  String get cloudSyncHelpOpenLogCenter;

  /// No description provided for @syncHealthCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Check failed: {msg}'**
  String syncHealthCheckFailed(String msg);

  /// No description provided for @syncHealthHasDiff.
  ///
  /// In en, this message translates to:
  /// **'Diff detected; auto-synced'**
  String get syncHealthHasDiff;

  /// No description provided for @syncHealthInSync.
  ///
  /// In en, this message translates to:
  /// **'Local matches cloud'**
  String get syncHealthInSync;

  /// No description provided for @syncHealthGroupCurrentLedger.
  ///
  /// In en, this message translates to:
  /// **'Current ledger'**
  String get syncHealthGroupCurrentLedger;

  /// No description provided for @syncHealthGroupAll.
  ///
  /// In en, this message translates to:
  /// **'All ledgers'**
  String get syncHealthGroupAll;

  /// No description provided for @syncHealthRowTx.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get syncHealthRowTx;

  /// No description provided for @syncHealthRowAttachment.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get syncHealthRowAttachment;

  /// No description provided for @syncHealthRowCategoryIcon.
  ///
  /// In en, this message translates to:
  /// **'Category icons'**
  String get syncHealthRowCategoryIcon;

  /// No description provided for @syncHealthRowBudget.
  ///
  /// In en, this message translates to:
  /// **'Budgets'**
  String get syncHealthRowBudget;

  /// No description provided for @syncHealthRowAccount.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get syncHealthRowAccount;

  /// No description provided for @syncHealthRowCategory.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get syncHealthRowCategory;

  /// No description provided for @syncHealthRowTag.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get syncHealthRowTag;

  /// No description provided for @syncHealthRowUnpushed.
  ///
  /// In en, this message translates to:
  /// **'Pending pushes'**
  String get syncHealthRowUnpushed;

  /// No description provided for @syncHealthRecentConflicts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{In the past 7 days, Cloud could not accept 1 local edit because of a version conflict.} other{In the past 7 days, Cloud could not accept {count} local edits because of version conflicts.}}'**
  String syncHealthRecentConflicts(int count);

  /// No description provided for @syncHealthValue.
  ///
  /// In en, this message translates to:
  /// **'Local {local} · Cloud {remote}'**
  String syncHealthValue(int local, int remote);

  /// No description provided for @syncHealthValueRemoteMissing.
  ///
  /// In en, this message translates to:
  /// **'Local {local} · Cloud —'**
  String syncHealthValueRemoteMissing(int local);

  /// No description provided for @twofaChallengeTitle.
  ///
  /// In en, this message translates to:
  /// **'Two-factor authentication'**
  String get twofaChallengeTitle;

  /// No description provided for @twofaMethodTotp.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get twofaMethodTotp;

  /// No description provided for @twofaMethodRecovery.
  ///
  /// In en, this message translates to:
  /// **'Recovery code'**
  String get twofaMethodRecovery;

  /// No description provided for @twofaTotpHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code from your authenticator app (Google Authenticator / 1Password / Authy / etc).'**
  String get twofaTotpHint;

  /// No description provided for @twofaRecoveryHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a recovery code saved when you enabled 2FA (e.g. abcd-efgh). Each code works once.'**
  String get twofaRecoveryHint;

  /// No description provided for @twofaTotpInputPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get twofaTotpInputPlaceholder;

  /// No description provided for @twofaRecoveryInputPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Recovery code'**
  String get twofaRecoveryInputPlaceholder;

  /// No description provided for @twofaCountdown.
  ///
  /// In en, this message translates to:
  /// **'Time remaining {time}'**
  String twofaCountdown(String time);

  /// No description provided for @twofaVerifyButton.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get twofaVerifyButton;

  /// No description provided for @twofaStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Two-factor authentication'**
  String get twofaStatusTitle;

  /// No description provided for @twofaStatusEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled ✓'**
  String get twofaStatusEnabled;

  /// No description provided for @twofaStatusDisabled.
  ///
  /// In en, this message translates to:
  /// **'Not enabled'**
  String get twofaStatusDisabled;

  /// No description provided for @twofaStatusEnabledAt.
  ///
  /// In en, this message translates to:
  /// **'Enabled on {date}'**
  String twofaStatusEnabledAt(String date);

  /// No description provided for @twofaStatusManageHint.
  ///
  /// In en, this message translates to:
  /// **'Manage from the Web app (enable / disable / regenerate recovery codes)'**
  String get twofaStatusManageHint;

  /// No description provided for @twofaStatusOpenWeb.
  ///
  /// In en, this message translates to:
  /// **'Enable on the Web app →'**
  String get twofaStatusOpenWeb;

  /// No description provided for @sharedRoleOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get sharedRoleOwner;

  /// No description provided for @sharedRoleEditor.
  ///
  /// In en, this message translates to:
  /// **'Editor'**
  String get sharedRoleEditor;

  /// No description provided for @sharedRoleViewer.
  ///
  /// In en, this message translates to:
  /// **'Viewer'**
  String get sharedRoleViewer;

  /// No description provided for @commonCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get commonCopied;

  /// No description provided for @commonRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get commonRemove;

  /// No description provided for @sharedJoinPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Join shared ledger'**
  String get sharedJoinPageTitle;

  /// No description provided for @sharedJoinPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter an invite code or tap a shared link'**
  String get sharedJoinPageSubtitle;

  /// No description provided for @sharedJoinEnterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter invite code'**
  String get sharedJoinEnterCode;

  /// No description provided for @sharedJoinEnterCodeHint.
  ///
  /// In en, this message translates to:
  /// **'6 uppercase letters / digits. You can also tap a share link to skip this step.'**
  String get sharedJoinEnterCodeHint;

  /// No description provided for @sharedJoinPreviewButton.
  ///
  /// In en, this message translates to:
  /// **'Verify code'**
  String get sharedJoinPreviewButton;

  /// No description provided for @sharedJoinAcceptButton.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get sharedJoinAcceptButton;

  /// No description provided for @sharedJoinInvitedBy.
  ///
  /// In en, this message translates to:
  /// **'{name} invited you to join'**
  String sharedJoinInvitedBy(String name);

  /// No description provided for @sharedJoinRoleLine.
  ///
  /// In en, this message translates to:
  /// **'Role: {role}'**
  String sharedJoinRoleLine(String role);

  /// No description provided for @sharedJoinExpiresInMinutes.
  ///
  /// In en, this message translates to:
  /// **'Expires in {n} min'**
  String sharedJoinExpiresInMinutes(int n);

  /// No description provided for @sharedJoinExpiresInHours.
  ///
  /// In en, this message translates to:
  /// **'Expires in {n}h'**
  String sharedJoinExpiresInHours(int n);

  /// No description provided for @sharedJoinExpiresInDays.
  ///
  /// In en, this message translates to:
  /// **'Expires in {n}d'**
  String sharedJoinExpiresInDays(int n);

  /// No description provided for @sharedJoinSuccess.
  ///
  /// In en, this message translates to:
  /// **'Joined \"{name}\"'**
  String sharedJoinSuccess(String name);

  /// No description provided for @sharedJoinCodeFormatError.
  ///
  /// In en, this message translates to:
  /// **'Invite code must be 6 letters/digits.'**
  String get sharedJoinCodeFormatError;

  /// No description provided for @sharedJoinInvalidOrExpired.
  ///
  /// In en, this message translates to:
  /// **'Invite code is invalid or expired. Ask the inviter for a new one.'**
  String get sharedJoinInvalidOrExpired;

  /// No description provided for @sharedJoinAlreadyMember.
  ///
  /// In en, this message translates to:
  /// **'You are already a member of this ledger.'**
  String get sharedJoinAlreadyMember;

  /// No description provided for @sharedJoinMemberLimit.
  ///
  /// In en, this message translates to:
  /// **'This ledger has reached its member limit. Ask the owner.'**
  String get sharedJoinMemberLimit;

  /// No description provided for @sharedInvitePageTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite new member'**
  String get sharedInvitePageTitle;

  /// No description provided for @sharedInviteFormRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get sharedInviteFormRole;

  /// No description provided for @sharedInviteFormExpiry.
  ///
  /// In en, this message translates to:
  /// **'Valid for'**
  String get sharedInviteFormExpiry;

  /// No description provided for @sharedInviteExpiryHours.
  ///
  /// In en, this message translates to:
  /// **'{n} h'**
  String sharedInviteExpiryHours(int n);

  /// No description provided for @sharedInviteExpiryDays.
  ///
  /// In en, this message translates to:
  /// **'{n} day'**
  String sharedInviteExpiryDays(int n);

  /// No description provided for @sharedInviteGenerate.
  ///
  /// In en, this message translates to:
  /// **'Generate invite code'**
  String get sharedInviteGenerate;

  /// No description provided for @sharedInviteGenerateAnother.
  ///
  /// In en, this message translates to:
  /// **'Generate another code'**
  String get sharedInviteGenerateAnother;

  /// No description provided for @sharedInviteCopyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get sharedInviteCopyCode;

  /// No description provided for @sharedInviteCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get sharedInviteCopyLink;

  /// No description provided for @sharedInviteShareLink.
  ///
  /// In en, this message translates to:
  /// **'Share link'**
  String get sharedInviteShareLink;

  /// No description provided for @sharedInviteExpiresAt.
  ///
  /// In en, this message translates to:
  /// **'Expires at {dt}'**
  String sharedInviteExpiresAt(String dt);

  /// No description provided for @sharedInviteWarning.
  ///
  /// In en, this message translates to:
  /// **'⚠️ Don\'t post invite codes to public groups / social. Anyone with the code can join. Revoke and regenerate from Members if leaked.'**
  String get sharedInviteWarning;

  /// No description provided for @sharedInviteInstruction.
  ///
  /// In en, this message translates to:
  /// **'Send the code or short link to the other person. After they install BeeCount, they can tap the link or enter the code from \"Me → Join shared ledger\".'**
  String get sharedInviteInstruction;

  /// No description provided for @sharedInviteShareText.
  ///
  /// In en, this message translates to:
  /// **'I\'m inviting you to BeeCount shared ledger \"{ledger}\".\n\nCode: {code}\nLink: {url}\n\nTap the link, or open BeeCount → Me → Join shared ledger and enter this code.'**
  String sharedInviteShareText(String ledger, String code, String url);

  /// No description provided for @sharedMembersPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get sharedMembersPageTitle;

  /// No description provided for @sharedMembersYou.
  ///
  /// In en, this message translates to:
  /// **'you'**
  String get sharedMembersYou;

  /// No description provided for @sharedMembersInviteCta.
  ///
  /// In en, this message translates to:
  /// **'Invite new member'**
  String get sharedMembersInviteCta;

  /// No description provided for @sharedMembersLeaveCta.
  ///
  /// In en, this message translates to:
  /// **'Leave ledger'**
  String get sharedMembersLeaveCta;

  /// No description provided for @sharedMembersLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave ledger'**
  String get sharedMembersLeaveTitle;

  /// No description provided for @sharedMembersLeaveConfirm.
  ///
  /// In en, this message translates to:
  /// **'After leaving \"{name}\" you won\'t be able to access its transactions. Continue?'**
  String sharedMembersLeaveConfirm(String name);

  /// No description provided for @sharedMembersLeaveDone.
  ///
  /// In en, this message translates to:
  /// **'Left the ledger'**
  String get sharedMembersLeaveDone;

  /// No description provided for @sharedMembersRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove member'**
  String get sharedMembersRemoveTitle;

  /// No description provided for @sharedMembersRemoveCta.
  ///
  /// In en, this message translates to:
  /// **'Remove this member'**
  String get sharedMembersRemoveCta;

  /// No description provided for @sharedMembersRemoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}? They will immediately lose access to this ledger.'**
  String sharedMembersRemoveConfirm(String name);

  /// No description provided for @sharedMembersRemoved.
  ///
  /// In en, this message translates to:
  /// **'Member removed'**
  String get sharedMembersRemoved;

  /// No description provided for @sharedMembersTransferTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer ownership'**
  String get sharedMembersTransferTitle;

  /// No description provided for @sharedMembersTransferTo.
  ///
  /// In en, this message translates to:
  /// **'Transfer to this member'**
  String get sharedMembersTransferTo;

  /// No description provided for @sharedMembersTransferConfirm.
  ///
  /// In en, this message translates to:
  /// **'Transfer ownership to {name}? You will become an editor and can no longer invite, rename, or delete the ledger.'**
  String sharedMembersTransferConfirm(String name);

  /// No description provided for @sharedMembersTransferConfirmCta.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get sharedMembersTransferConfirmCta;

  /// No description provided for @sharedMembersTransferDone.
  ///
  /// In en, this message translates to:
  /// **'Ownership transferred'**
  String get sharedMembersTransferDone;

  /// No description provided for @sharedTxRecordedBy.
  ///
  /// In en, this message translates to:
  /// **'recorded by {name}'**
  String sharedTxRecordedBy(String name);

  /// No description provided for @sharedTxCreatedBy.
  ///
  /// In en, this message translates to:
  /// **'Created by {name}'**
  String sharedTxCreatedBy(String name);

  /// No description provided for @sharedTxEditedBy.
  ///
  /// In en, this message translates to:
  /// **'Last edited by {name}'**
  String sharedTxEditedBy(String name);

  /// No description provided for @sharedTxCreatedAndEditedBy.
  ///
  /// In en, this message translates to:
  /// **'Created and edited by {name}'**
  String sharedTxCreatedAndEditedBy(String name);

  /// No description provided for @sharedRequiresCloudSync.
  ///
  /// In en, this message translates to:
  /// **'Please enable cloud sync first'**
  String get sharedRequiresCloudSync;

  /// No description provided for @sharedMembersStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Member balances'**
  String get sharedMembersStatsTitle;

  /// No description provided for @sharedMembersStatsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get sharedMembersStatsEmpty;

  /// No description provided for @sharedMembersStatsLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get sharedMembersStatsLoading;

  /// No description provided for @sharedMembersStatsIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get sharedMembersStatsIncome;

  /// No description provided for @sharedMembersStatsExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get sharedMembersStatsExpense;

  /// No description provided for @sharedMembersStatsTxCount.
  ///
  /// In en, this message translates to:
  /// **'{count} tx'**
  String sharedMembersStatsTxCount(int count);

  /// No description provided for @maintenanceOrphanCleanupTitle.
  ///
  /// In en, this message translates to:
  /// **'Data Cleanup'**
  String get maintenanceOrphanCleanupTitle;

  /// No description provided for @maintenanceOrphanCleanupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Detect and clean local orphan data'**
  String get maintenanceOrphanCleanupSubtitle;

  /// No description provided for @maintenanceOrphanRescan.
  ///
  /// In en, this message translates to:
  /// **'Rescan'**
  String get maintenanceOrphanRescan;

  /// No description provided for @maintenanceOrphanEmpty.
  ///
  /// In en, this message translates to:
  /// **'Local data is clean, no orphan data found'**
  String get maintenanceOrphanEmpty;

  /// No description provided for @maintenanceOrphanGroupDb.
  ///
  /// In en, this message translates to:
  /// **'Database orphans'**
  String get maintenanceOrphanGroupDb;

  /// No description provided for @maintenanceOrphanGroupFile.
  ///
  /// In en, this message translates to:
  /// **'File orphans'**
  String get maintenanceOrphanGroupFile;

  /// No description provided for @maintenanceOrphanGroupSync.
  ///
  /// In en, this message translates to:
  /// **'Sync state orphans'**
  String get maintenanceOrphanGroupSync;

  /// No description provided for @maintenanceOrphanSummary.
  ///
  /// In en, this message translates to:
  /// **'Found {count} issue(s)'**
  String maintenanceOrphanSummary(int count);

  /// No description provided for @maintenanceOrphanSummarySize.
  ///
  /// In en, this message translates to:
  /// **'Reclaimable space ~ {size}'**
  String maintenanceOrphanSummarySize(String size);

  /// No description provided for @maintenanceOrphanSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get maintenanceOrphanSelectAll;

  /// No description provided for @maintenanceOrphanDeselectAll.
  ///
  /// In en, this message translates to:
  /// **'Deselect all'**
  String get maintenanceOrphanDeselectAll;

  /// No description provided for @maintenanceOrphanDeleteOne.
  ///
  /// In en, this message translates to:
  /// **'Delete this'**
  String get maintenanceOrphanDeleteOne;

  /// No description provided for @maintenanceOrphanSelectedHint.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String maintenanceOrphanSelectedHint(int count);

  /// No description provided for @maintenanceOrphanCleanSelected.
  ///
  /// In en, this message translates to:
  /// **'Clean selected'**
  String get maintenanceOrphanCleanSelected;

  /// No description provided for @maintenanceOrphanConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm cleanup'**
  String get maintenanceOrphanConfirmTitle;

  /// No description provided for @maintenanceOrphanConfirmDeleteOne.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{title}\"? This cannot be undone.'**
  String maintenanceOrphanConfirmDeleteOne(String title);

  /// No description provided for @maintenanceOrphanConfirmDeleteBatch.
  ///
  /// In en, this message translates to:
  /// **'Delete the {count} selected item(s)? This cannot be undone.'**
  String maintenanceOrphanConfirmDeleteBatch(int count);

  /// No description provided for @maintenanceOrphanCleanSuccess.
  ///
  /// In en, this message translates to:
  /// **'Cleaned {count} item(s)'**
  String maintenanceOrphanCleanSuccess(int count);

  /// No description provided for @maintenanceOrphanCleanPartial.
  ///
  /// In en, this message translates to:
  /// **'Cleaned {ok} item(s), {fail} failed'**
  String maintenanceOrphanCleanPartial(int ok, int fail);

  /// No description provided for @syncProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Syncing'**
  String get syncProgressTitle;

  /// No description provided for @syncProgressCount.
  ///
  /// In en, this message translates to:
  /// **'{applied} / {total}'**
  String syncProgressCount(int applied, int total);

  /// No description provided for @exchangeRatePageTitle.
  ///
  /// In en, this message translates to:
  /// **'Exchange Rates'**
  String get exchangeRatePageTitle;

  /// No description provided for @exchangeRateEntrySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-fetched rates with manual override'**
  String get exchangeRateEntrySubtitle;

  /// No description provided for @baseCurrencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Primary Currency'**
  String get baseCurrencyLabel;

  /// No description provided for @rateSourceAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get rateSourceAuto;

  /// No description provided for @rateSourceManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get rateSourceManual;

  /// No description provided for @rateUpdatedAt.
  ///
  /// In en, this message translates to:
  /// **'Updated {date}'**
  String rateUpdatedAt(String date);

  /// No description provided for @rateNotFetched.
  ///
  /// In en, this message translates to:
  /// **'Not fetched'**
  String get rateNotFetched;

  /// No description provided for @rateTapToSet.
  ///
  /// In en, this message translates to:
  /// **'Tap to set manually'**
  String get rateTapToSet;

  /// No description provided for @rateEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Rate'**
  String get rateEditTitle;

  /// No description provided for @rateInverseHint.
  ///
  /// In en, this message translates to:
  /// **'Inverse: 1 {base} ≈ {rate} {quote}'**
  String rateInverseHint(String base, String rate, String quote);

  /// No description provided for @rateResetToAuto.
  ///
  /// In en, this message translates to:
  /// **'Reset to auto'**
  String get rateResetToAuto;

  /// No description provided for @rateRefreshSuccess.
  ///
  /// In en, this message translates to:
  /// **'Rates updated'**
  String get rateRefreshSuccess;

  /// No description provided for @rateRefreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Fetch failed, you can set rates manually'**
  String get rateRefreshFailed;

  /// No description provided for @ratesEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Rates appear here once your accounts use different currencies'**
  String get ratesEmptyHint;

  /// No description provided for @rateDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Source: open exchange-rate data, updated daily. Conversion is for reference only and may differ from bank rates.'**
  String get rateDisclaimer;

  /// No description provided for @convertedNetWorth.
  ///
  /// In en, this message translates to:
  /// **'Net worth (in {currency})'**
  String convertedNetWorth(String currency);

  /// No description provided for @convertedFootnote.
  ///
  /// In en, this message translates to:
  /// **'Converted at {date} rates, tap to manage'**
  String convertedFootnote(String date);

  /// No description provided for @convertedPartialWarning.
  ///
  /// In en, this message translates to:
  /// **'{currencies} not converted, tap to set rates'**
  String convertedPartialWarning(String currencies);

  /// No description provided for @unconvertedBadge.
  ///
  /// In en, this message translates to:
  /// **'Not converted'**
  String get unconvertedBadge;

  /// No description provided for @commonDetail.
  ///
  /// In en, this message translates to:
  /// **'Detail'**
  String get commonDetail;

  /// No description provided for @conversionDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Conversion Details'**
  String get conversionDetailTitle;

  /// No description provided for @assetConversionToggle.
  ///
  /// In en, this message translates to:
  /// **'Convert to primary currency'**
  String get assetConversionToggle;

  /// No description provided for @rateManualApplied.
  ///
  /// In en, this message translates to:
  /// **'Applied {count} manual rates'**
  String rateManualApplied(int count);

  /// No description provided for @netWorthTrendTitle.
  ///
  /// In en, this message translates to:
  /// **'Net Worth Trend'**
  String get netWorthTrendTitle;

  /// No description provided for @netWorthTrend3M.
  ///
  /// In en, this message translates to:
  /// **'3M'**
  String get netWorthTrend3M;

  /// No description provided for @netWorthTrend6M.
  ///
  /// In en, this message translates to:
  /// **'6M'**
  String get netWorthTrend6M;

  /// No description provided for @netWorthTrend12M.
  ///
  /// In en, this message translates to:
  /// **'12M'**
  String get netWorthTrend12M;

  /// No description provided for @netWorthTrendAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get netWorthTrendAll;

  /// No description provided for @netWorthTrendLineNet.
  ///
  /// In en, this message translates to:
  /// **'Net Worth'**
  String get netWorthTrendLineNet;

  /// No description provided for @netWorthTrendLineAssets.
  ///
  /// In en, this message translates to:
  /// **'Total Assets'**
  String get netWorthTrendLineAssets;

  /// No description provided for @netWorthTrendLineLiabilities.
  ///
  /// In en, this message translates to:
  /// **'Total Liabilities'**
  String get netWorthTrendLineLiabilities;

  /// No description provided for @netWorthTrendMultiCurrencyNote.
  ///
  /// In en, this message translates to:
  /// **'Converted to the base currency at current rates. Accounts without a rate are excluded.'**
  String get netWorthTrendMultiCurrencyNote;

  /// No description provided for @txFlagExcludeFromStats.
  ///
  /// In en, this message translates to:
  /// **'Exclude from income/expense'**
  String get txFlagExcludeFromStats;

  /// No description provided for @txFlagExcludeFromBudget.
  ///
  /// In en, this message translates to:
  /// **'Exclude from budget'**
  String get txFlagExcludeFromBudget;

  /// No description provided for @txFlagMoreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get txFlagMoreOptions;

  /// No description provided for @txFlagDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Transaction flags'**
  String get txFlagDialogTitle;

  /// No description provided for @txFlagExcludeFromStatsHint.
  ///
  /// In en, this message translates to:
  /// **'Excluded from stats, still counts toward balance'**
  String get txFlagExcludeFromStatsHint;

  /// No description provided for @txFlagExcludeFromBudgetHint.
  ///
  /// In en, this message translates to:
  /// **'Doesn\'t count against your budget'**
  String get txFlagExcludeFromBudgetHint;

  /// No description provided for @txFlagExcludedTag.
  ///
  /// In en, this message translates to:
  /// **'Excluded'**
  String get txFlagExcludedTag;

  /// No description provided for @txFlagBudgetExcludedTag.
  ///
  /// In en, this message translates to:
  /// **'No budget'**
  String get txFlagBudgetExcludedTag;

  /// No description provided for @txCurrencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get txCurrencyLabel;

  /// No description provided for @txRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get txRateLabel;

  /// No description provided for @transactionDoubleTapHint.
  ///
  /// In en, this message translates to:
  /// **'Double tap'**
  String get transactionDoubleTapHint;

  /// No description provided for @transactionSavedNextCategory.
  ///
  /// In en, this message translates to:
  /// **'Saved. Choose another category.'**
  String get transactionSavedNextCategory;

  /// No description provided for @txConvertedPreview.
  ///
  /// In en, this message translates to:
  /// **'≈ {amount} {currency}'**
  String txConvertedPreview(Object amount, Object currency);

  /// No description provided for @txRateMissingHint.
  ///
  /// In en, this message translates to:
  /// **'Please enter the rate for this entry before saving'**
  String get txRateMissingHint;

  /// No description provided for @txCrossCurrencyTransferBlocked.
  ///
  /// In en, this message translates to:
  /// **'Cross-currency transfers are not supported yet. Record two entries or use same-currency accounts.'**
  String get txCrossCurrencyTransferBlocked;

  /// No description provided for @ledgerBaseCurrencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Primary currency'**
  String get ledgerBaseCurrencyLabel;

  /// No description provided for @statsConvertedFootnote.
  ///
  /// In en, this message translates to:
  /// **'Includes foreign currency, converted to {currency} at entry-time rates'**
  String statsConvertedFootnote(Object currency);

  /// No description provided for @ledgerCurrencyChangeRecalcHint.
  ///
  /// In en, this message translates to:
  /// **'Changing the base currency will reconvert all history at current rates'**
  String get ledgerCurrencyChangeRecalcHint;

  /// No description provided for @recalcForeignTxBanner.
  ///
  /// In en, this message translates to:
  /// **'Unconverted foreign-currency transactions detected in this ledger'**
  String get recalcForeignTxBanner;

  /// No description provided for @recalcForeignTxAction.
  ///
  /// In en, this message translates to:
  /// **'Reconvert at current rates'**
  String get recalcForeignTxAction;

  /// No description provided for @recalcForeignTxDone.
  ///
  /// In en, this message translates to:
  /// **'Reconverted {count} foreign-currency transactions'**
  String recalcForeignTxDone(int count);

  /// No description provided for @txCurrencyPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Select currency'**
  String get txCurrencyPickerTitle;

  /// No description provided for @recalcSyncCountHint.
  ///
  /// In en, this message translates to:
  /// **'{count} transactions will be reconverted and synced'**
  String recalcSyncCountHint(int count);

  /// No description provided for @exportCsvHeaderCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get exportCsvHeaderCurrency;

  /// No description provided for @importFieldCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get importFieldCurrency;

  /// No description provided for @currencyMOP.
  ///
  /// In en, this message translates to:
  /// **'Macau Pataca'**
  String get currencyMOP;

  /// No description provided for @currencyMNT.
  ///
  /// In en, this message translates to:
  /// **'Mongolian Tughrik'**
  String get currencyMNT;

  /// No description provided for @currencyKPW.
  ///
  /// In en, this message translates to:
  /// **'North Korean Won'**
  String get currencyKPW;

  /// No description provided for @currencyKHR.
  ///
  /// In en, this message translates to:
  /// **'Cambodian Riel'**
  String get currencyKHR;

  /// No description provided for @currencyLAK.
  ///
  /// In en, this message translates to:
  /// **'Lao Kip'**
  String get currencyLAK;

  /// No description provided for @currencyBND.
  ///
  /// In en, this message translates to:
  /// **'Bruneian Dollar'**
  String get currencyBND;

  /// No description provided for @currencyNPR.
  ///
  /// In en, this message translates to:
  /// **'Nepalese Rupee'**
  String get currencyNPR;

  /// No description provided for @currencyBTN.
  ///
  /// In en, this message translates to:
  /// **'Bhutanese Ngultrum'**
  String get currencyBTN;

  /// No description provided for @currencyMVR.
  ///
  /// In en, this message translates to:
  /// **'Maldivian Rufiyaa'**
  String get currencyMVR;

  /// No description provided for @currencyAFN.
  ///
  /// In en, this message translates to:
  /// **'Afghan Afghani'**
  String get currencyAFN;

  /// No description provided for @currencyUZS.
  ///
  /// In en, this message translates to:
  /// **'Uzbekistani Som'**
  String get currencyUZS;

  /// No description provided for @currencyTJS.
  ///
  /// In en, this message translates to:
  /// **'Tajikistani Somoni'**
  String get currencyTJS;

  /// No description provided for @currencyTMT.
  ///
  /// In en, this message translates to:
  /// **'Turkmenistani Manat'**
  String get currencyTMT;

  /// No description provided for @currencyKGS.
  ///
  /// In en, this message translates to:
  /// **'Kyrgyzstani Som'**
  String get currencyKGS;

  /// No description provided for @currencyQAR.
  ///
  /// In en, this message translates to:
  /// **'Qatari Riyal'**
  String get currencyQAR;

  /// No description provided for @currencyKWD.
  ///
  /// In en, this message translates to:
  /// **'Kuwaiti Dinar'**
  String get currencyKWD;

  /// No description provided for @currencyBHD.
  ///
  /// In en, this message translates to:
  /// **'Bahraini Dinar'**
  String get currencyBHD;

  /// No description provided for @currencyOMR.
  ///
  /// In en, this message translates to:
  /// **'Omani Rial'**
  String get currencyOMR;

  /// No description provided for @currencyJOD.
  ///
  /// In en, this message translates to:
  /// **'Jordanian Dinar'**
  String get currencyJOD;

  /// No description provided for @currencyLBP.
  ///
  /// In en, this message translates to:
  /// **'Lebanese Pound'**
  String get currencyLBP;

  /// No description provided for @currencyIQD.
  ///
  /// In en, this message translates to:
  /// **'Iraqi Dinar'**
  String get currencyIQD;

  /// No description provided for @currencyIRR.
  ///
  /// In en, this message translates to:
  /// **'Iranian Rial'**
  String get currencyIRR;

  /// No description provided for @currencyYER.
  ///
  /// In en, this message translates to:
  /// **'Yemeni Rial'**
  String get currencyYER;

  /// No description provided for @currencySYP.
  ///
  /// In en, this message translates to:
  /// **'Syrian Pound'**
  String get currencySYP;

  /// No description provided for @currencyGEL.
  ///
  /// In en, this message translates to:
  /// **'Georgian Lari'**
  String get currencyGEL;

  /// No description provided for @currencyAMD.
  ///
  /// In en, this message translates to:
  /// **'Armenian Dram'**
  String get currencyAMD;

  /// No description provided for @currencyAZN.
  ///
  /// In en, this message translates to:
  /// **'Azerbaijan Manat'**
  String get currencyAZN;

  /// No description provided for @currencyRON.
  ///
  /// In en, this message translates to:
  /// **'Romanian Leu'**
  String get currencyRON;

  /// No description provided for @currencyBGN.
  ///
  /// In en, this message translates to:
  /// **'Bulgarian Lev'**
  String get currencyBGN;

  /// No description provided for @currencyRSD.
  ///
  /// In en, this message translates to:
  /// **'Serbian Dinar'**
  String get currencyRSD;

  /// No description provided for @currencyISK.
  ///
  /// In en, this message translates to:
  /// **'Icelandic Krona'**
  String get currencyISK;

  /// No description provided for @currencyMDL.
  ///
  /// In en, this message translates to:
  /// **'Moldovan Leu'**
  String get currencyMDL;

  /// No description provided for @currencyALL.
  ///
  /// In en, this message translates to:
  /// **'Albanian Lek'**
  String get currencyALL;

  /// No description provided for @currencyMKD.
  ///
  /// In en, this message translates to:
  /// **'Macedonian Denar'**
  String get currencyMKD;

  /// No description provided for @currencyBAM.
  ///
  /// In en, this message translates to:
  /// **'Bosnian Convertible Mark'**
  String get currencyBAM;

  /// No description provided for @currencyGIP.
  ///
  /// In en, this message translates to:
  /// **'Gibraltar Pound'**
  String get currencyGIP;

  /// No description provided for @currencyGTQ.
  ///
  /// In en, this message translates to:
  /// **'Guatemalan Quetzal'**
  String get currencyGTQ;

  /// No description provided for @currencyHNL.
  ///
  /// In en, this message translates to:
  /// **'Honduran Lempira'**
  String get currencyHNL;

  /// No description provided for @currencyNIO.
  ///
  /// In en, this message translates to:
  /// **'Nicaraguan Cordoba'**
  String get currencyNIO;

  /// No description provided for @currencyCRC.
  ///
  /// In en, this message translates to:
  /// **'Costa Rican Colon'**
  String get currencyCRC;

  /// No description provided for @currencyPAB.
  ///
  /// In en, this message translates to:
  /// **'Panamanian Balboa'**
  String get currencyPAB;

  /// No description provided for @currencyDOP.
  ///
  /// In en, this message translates to:
  /// **'Dominican Peso'**
  String get currencyDOP;

  /// No description provided for @currencyCUP.
  ///
  /// In en, this message translates to:
  /// **'Cuban Peso'**
  String get currencyCUP;

  /// No description provided for @currencyJMD.
  ///
  /// In en, this message translates to:
  /// **'Jamaican Dollar'**
  String get currencyJMD;

  /// No description provided for @currencyTTD.
  ///
  /// In en, this message translates to:
  /// **'Trinidadian Dollar'**
  String get currencyTTD;

  /// No description provided for @currencyBSD.
  ///
  /// In en, this message translates to:
  /// **'Bahamian Dollar'**
  String get currencyBSD;

  /// No description provided for @currencyBBD.
  ///
  /// In en, this message translates to:
  /// **'Barbadian or Bajan Dollar'**
  String get currencyBBD;

  /// No description provided for @currencyBZD.
  ///
  /// In en, this message translates to:
  /// **'Belizean Dollar'**
  String get currencyBZD;

  /// No description provided for @currencyHTG.
  ///
  /// In en, this message translates to:
  /// **'Haitian Gourde'**
  String get currencyHTG;

  /// No description provided for @currencyXCD.
  ///
  /// In en, this message translates to:
  /// **'East Caribbean Dollar'**
  String get currencyXCD;

  /// No description provided for @currencyKYD.
  ///
  /// In en, this message translates to:
  /// **'Caymanian Dollar'**
  String get currencyKYD;

  /// No description provided for @currencyAWG.
  ///
  /// In en, this message translates to:
  /// **'Aruban or Dutch Guilder'**
  String get currencyAWG;

  /// No description provided for @currencyANG.
  ///
  /// In en, this message translates to:
  /// **'Dutch Guilder'**
  String get currencyANG;

  /// No description provided for @currencyBMD.
  ///
  /// In en, this message translates to:
  /// **'Bermudian Dollar'**
  String get currencyBMD;

  /// No description provided for @currencyUYU.
  ///
  /// In en, this message translates to:
  /// **'Uruguayan Peso'**
  String get currencyUYU;

  /// No description provided for @currencyPYG.
  ///
  /// In en, this message translates to:
  /// **'Paraguayan Guarani'**
  String get currencyPYG;

  /// No description provided for @currencyBOB.
  ///
  /// In en, this message translates to:
  /// **'Bolivian Bolíviano'**
  String get currencyBOB;

  /// No description provided for @currencyVES.
  ///
  /// In en, this message translates to:
  /// **'Venezuelan Bolívar'**
  String get currencyVES;

  /// No description provided for @currencyGYD.
  ///
  /// In en, this message translates to:
  /// **'Guyanese Dollar'**
  String get currencyGYD;

  /// No description provided for @currencySRD.
  ///
  /// In en, this message translates to:
  /// **'Surinamese Dollar'**
  String get currencySRD;

  /// No description provided for @currencyFJD.
  ///
  /// In en, this message translates to:
  /// **'Fijian Dollar'**
  String get currencyFJD;

  /// No description provided for @currencyPGK.
  ///
  /// In en, this message translates to:
  /// **'Papua New Guinean Kina'**
  String get currencyPGK;

  /// No description provided for @currencySBD.
  ///
  /// In en, this message translates to:
  /// **'Solomon Islander Dollar'**
  String get currencySBD;

  /// No description provided for @currencyTOP.
  ///
  /// In en, this message translates to:
  /// **'Tongan Pa\'anga'**
  String get currencyTOP;

  /// No description provided for @currencyVUV.
  ///
  /// In en, this message translates to:
  /// **'Ni-Vanuatu Vatu'**
  String get currencyVUV;

  /// No description provided for @currencyWST.
  ///
  /// In en, this message translates to:
  /// **'Samoan Tala'**
  String get currencyWST;

  /// No description provided for @currencyXPF.
  ///
  /// In en, this message translates to:
  /// **'CFP Franc'**
  String get currencyXPF;

  /// No description provided for @currencyKES.
  ///
  /// In en, this message translates to:
  /// **'Kenyan Shilling'**
  String get currencyKES;

  /// No description provided for @currencyGHS.
  ///
  /// In en, this message translates to:
  /// **'Ghanaian Cedi'**
  String get currencyGHS;

  /// No description provided for @currencyMAD.
  ///
  /// In en, this message translates to:
  /// **'Moroccan Dirham'**
  String get currencyMAD;

  /// No description provided for @currencyDZD.
  ///
  /// In en, this message translates to:
  /// **'Algerian Dinar'**
  String get currencyDZD;

  /// No description provided for @currencyTND.
  ///
  /// In en, this message translates to:
  /// **'Tunisian Dinar'**
  String get currencyTND;

  /// No description provided for @currencyLYD.
  ///
  /// In en, this message translates to:
  /// **'Libyan Dinar'**
  String get currencyLYD;

  /// No description provided for @currencyETB.
  ///
  /// In en, this message translates to:
  /// **'Ethiopian Birr'**
  String get currencyETB;

  /// No description provided for @currencyUGX.
  ///
  /// In en, this message translates to:
  /// **'Ugandan Shilling'**
  String get currencyUGX;

  /// No description provided for @currencyTZS.
  ///
  /// In en, this message translates to:
  /// **'Tanzanian Shilling'**
  String get currencyTZS;

  /// No description provided for @currencyRWF.
  ///
  /// In en, this message translates to:
  /// **'Rwandan Franc'**
  String get currencyRWF;

  /// No description provided for @currencyXAF.
  ///
  /// In en, this message translates to:
  /// **'Central African CFA Franc'**
  String get currencyXAF;

  /// No description provided for @currencyXOF.
  ///
  /// In en, this message translates to:
  /// **'West African CFA Franc'**
  String get currencyXOF;

  /// No description provided for @currencyMUR.
  ///
  /// In en, this message translates to:
  /// **'Mauritian Rupee'**
  String get currencyMUR;

  /// No description provided for @currencyBWP.
  ///
  /// In en, this message translates to:
  /// **'Botswana Pula'**
  String get currencyBWP;

  /// No description provided for @currencyNAD.
  ///
  /// In en, this message translates to:
  /// **'Namibian Dollar'**
  String get currencyNAD;

  /// No description provided for @currencyZMW.
  ///
  /// In en, this message translates to:
  /// **'Zambian Kwacha'**
  String get currencyZMW;

  /// No description provided for @currencyMWK.
  ///
  /// In en, this message translates to:
  /// **'Malawian Kwacha'**
  String get currencyMWK;

  /// No description provided for @currencyMZN.
  ///
  /// In en, this message translates to:
  /// **'Mozambican Metical'**
  String get currencyMZN;

  /// No description provided for @currencyAOA.
  ///
  /// In en, this message translates to:
  /// **'Angolan Kwanza'**
  String get currencyAOA;

  /// No description provided for @currencyCDF.
  ///
  /// In en, this message translates to:
  /// **'Congolese Franc'**
  String get currencyCDF;

  /// No description provided for @currencyGMD.
  ///
  /// In en, this message translates to:
  /// **'Gambian Dalasi'**
  String get currencyGMD;

  /// No description provided for @currencyGNF.
  ///
  /// In en, this message translates to:
  /// **'Guinean Franc'**
  String get currencyGNF;

  /// No description provided for @currencyLRD.
  ///
  /// In en, this message translates to:
  /// **'Liberian Dollar'**
  String get currencyLRD;

  /// No description provided for @currencySLE.
  ///
  /// In en, this message translates to:
  /// **'Sierra Leonean Leone'**
  String get currencySLE;

  /// No description provided for @currencySDG.
  ///
  /// In en, this message translates to:
  /// **'Sudanese Pound'**
  String get currencySDG;

  /// No description provided for @currencySSP.
  ///
  /// In en, this message translates to:
  /// **'South Sudanese Pound'**
  String get currencySSP;

  /// No description provided for @currencySOS.
  ///
  /// In en, this message translates to:
  /// **'Somali Shilling'**
  String get currencySOS;

  /// No description provided for @currencyDJF.
  ///
  /// In en, this message translates to:
  /// **'Djiboutian Franc'**
  String get currencyDJF;

  /// No description provided for @currencyERN.
  ///
  /// In en, this message translates to:
  /// **'Eritrean Nakfa'**
  String get currencyERN;

  /// No description provided for @currencyBIF.
  ///
  /// In en, this message translates to:
  /// **'Burundian Franc'**
  String get currencyBIF;

  /// No description provided for @currencyCVE.
  ///
  /// In en, this message translates to:
  /// **'Cape Verdean Escudo'**
  String get currencyCVE;

  /// No description provided for @currencySTN.
  ///
  /// In en, this message translates to:
  /// **'Sao Tomean Dobra'**
  String get currencySTN;

  /// No description provided for @currencySCR.
  ///
  /// In en, this message translates to:
  /// **'Seychellois Rupee'**
  String get currencySCR;

  /// No description provided for @currencyKMF.
  ///
  /// In en, this message translates to:
  /// **'Comorian Franc'**
  String get currencyKMF;

  /// No description provided for @currencyLSL.
  ///
  /// In en, this message translates to:
  /// **'Basotho Loti'**
  String get currencyLSL;

  /// No description provided for @currencySZL.
  ///
  /// In en, this message translates to:
  /// **'Swazi Lilangeni'**
  String get currencySZL;

  /// No description provided for @currencyMGA.
  ///
  /// In en, this message translates to:
  /// **'Malagasy Ariary'**
  String get currencyMGA;

  /// No description provided for @currencyMRU.
  ///
  /// In en, this message translates to:
  /// **'Mauritanian Ouguiya'**
  String get currencyMRU;

  /// No description provided for @agentAssistantSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Assistant'**
  String get agentAssistantSettingsTitle;

  /// No description provided for @agentAssistantSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage how the assistant uses local data and tools.'**
  String get agentAssistantSettingsSubtitle;

  /// No description provided for @agentAssistantPermissionsEntry.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get agentAssistantPermissionsEntry;

  /// No description provided for @agentAssistantPermissionsEntryDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose when data-changing tools need your approval.'**
  String get agentAssistantPermissionsEntryDescription;

  /// No description provided for @agentAssistantMemoryEntry.
  ///
  /// In en, this message translates to:
  /// **'Local memory'**
  String get agentAssistantMemoryEntry;

  /// No description provided for @agentAssistantMemoryEntryDescription.
  ///
  /// In en, this message translates to:
  /// **'View and remove memories kept only on this device.'**
  String get agentAssistantMemoryEntryDescription;

  /// No description provided for @agentAssistantActivityEntry.
  ///
  /// In en, this message translates to:
  /// **'Recent activity'**
  String get agentAssistantActivityEntry;

  /// No description provided for @agentAssistantActivityEntryDescription.
  ///
  /// In en, this message translates to:
  /// **'Review local tool calls and their outcomes.'**
  String get agentAssistantActivityEntryDescription;

  /// No description provided for @agentExecutionDepthEntry.
  ///
  /// In en, this message translates to:
  /// **'Execution depth'**
  String get agentExecutionDepthEntry;

  /// No description provided for @agentExecutionDepthEntryDescription.
  ///
  /// In en, this message translates to:
  /// **'Higher limits can handle more steps but may take longer.'**
  String get agentExecutionDepthEntryDescription;

  /// No description provided for @agentExecutionDepthSelected.
  ///
  /// In en, this message translates to:
  /// **'Up to {turns} model turns'**
  String agentExecutionDepthSelected(int turns);

  /// No description provided for @agentExecutionDepthChooseTitle.
  ///
  /// In en, this message translates to:
  /// **'Execution depth'**
  String get agentExecutionDepthChooseTitle;

  /// No description provided for @agentExecutionDepthQuick.
  ///
  /// In en, this message translates to:
  /// **'Quick'**
  String get agentExecutionDepthQuick;

  /// No description provided for @agentExecutionDepthStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get agentExecutionDepthStandard;

  /// No description provided for @agentExecutionDepthDeep.
  ///
  /// In en, this message translates to:
  /// **'Deep'**
  String get agentExecutionDepthDeep;

  /// No description provided for @agentExecutionDepthCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get agentExecutionDepthCustom;

  /// No description provided for @agentMemoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Local memory'**
  String get agentMemoryTitle;

  /// No description provided for @agentMemoryIntro.
  ///
  /// In en, this message translates to:
  /// **'These memories stay on this device and apply only to the current ledger.'**
  String get agentMemoryIntro;

  /// No description provided for @agentMemoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No local memories yet.'**
  String get agentMemoryEmpty;

  /// No description provided for @agentMemoryDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this memory?'**
  String get agentMemoryDeleteTitle;

  /// No description provided for @agentMemoryDeleteDescription.
  ///
  /// In en, this message translates to:
  /// **'The assistant will no longer use this memory.'**
  String get agentMemoryDeleteDescription;

  /// No description provided for @agentMemoryClear.
  ///
  /// In en, this message translates to:
  /// **'Clear current ledger memories'**
  String get agentMemoryClear;

  /// No description provided for @agentMemoryClearTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear all current ledger memories?'**
  String get agentMemoryClearTitle;

  /// No description provided for @agentMemoryClearDescription.
  ///
  /// In en, this message translates to:
  /// **'This removes every local memory for this ledger and cannot be undone.'**
  String get agentMemoryClearDescription;

  /// No description provided for @agentActivityTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent activity'**
  String get agentActivityTitle;

  /// No description provided for @agentActivityIntro.
  ///
  /// In en, this message translates to:
  /// **'This activity history is stored locally and is never synced.'**
  String get agentActivityIntro;

  /// No description provided for @agentActivityEmpty.
  ///
  /// In en, this message translates to:
  /// **'No assistant activity yet.'**
  String get agentActivityEmpty;

  /// No description provided for @agentActivityCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get agentActivityCompleted;

  /// No description provided for @agentActivityFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get agentActivityFailed;

  /// No description provided for @agentActivityRunning.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get agentActivityRunning;

  /// No description provided for @agentActivityCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get agentActivityCancelled;

  /// No description provided for @agentActivityTools.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get agentActivityTools;

  /// No description provided for @agentActivityToolCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get agentActivityToolCompleted;

  /// No description provided for @agentActivityToolDenied.
  ///
  /// In en, this message translates to:
  /// **'Denied'**
  String get agentActivityToolDenied;

  /// No description provided for @agentActivityToolFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get agentActivityToolFailed;

  /// No description provided for @agentRunCancelled.
  ///
  /// In en, this message translates to:
  /// **'This run was stopped.'**
  String get agentRunCancelled;

  /// No description provided for @agentRunStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get agentRunStop;

  /// No description provided for @agentQueryValidationFailed.
  ///
  /// In en, this message translates to:
  /// **'The query parameters could not be corrected, so a reliable result is unavailable. Please try again.'**
  String get agentQueryValidationFailed;

  /// No description provided for @annualReportInsightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Annual Insights'**
  String get annualReportInsightsTitle;

  /// No description provided for @annualReportInsightsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Discover your spending habits through data'**
  String get annualReportInsightsSubtitle;

  /// No description provided for @annualReportAveragePerRecord.
  ///
  /// In en, this message translates to:
  /// **'Average Spending per Record'**
  String get annualReportAveragePerRecord;

  /// No description provided for @annualReportAveragePerRecordDesc.
  ///
  /// In en, this message translates to:
  /// **'Average amount per bookkeeping record'**
  String get annualReportAveragePerRecordDesc;

  /// No description provided for @annualReportDailyAverage.
  ///
  /// In en, this message translates to:
  /// **'Daily Average Spending'**
  String get annualReportDailyAverage;

  /// No description provided for @annualReportDailyAverageDesc.
  ///
  /// In en, this message translates to:
  /// **'Average amount spent each day'**
  String get annualReportDailyAverageDesc;

  /// No description provided for @annualReportMonthlyAverage.
  ///
  /// In en, this message translates to:
  /// **'Monthly Average Spending'**
  String get annualReportMonthlyAverage;

  /// No description provided for @annualReportMonthlyAverageDesc.
  ///
  /// In en, this message translates to:
  /// **'Average amount spent each month'**
  String get annualReportMonthlyAverageDesc;

  /// No description provided for @annualReportBusiestMonth.
  ///
  /// In en, this message translates to:
  /// **'Most Active Month'**
  String get annualReportBusiestMonth;

  /// No description provided for @annualReportBusiestMonthDesc.
  ///
  /// In en, this message translates to:
  /// **'Month with the most bookkeeping activity'**
  String get annualReportBusiestMonthDesc;

  /// No description provided for @annualReportCategoryCount.
  ///
  /// In en, this message translates to:
  /// **'Spending Categories'**
  String get annualReportCategoryCount;

  /// No description provided for @annualReportCategoryCountDesc.
  ///
  /// In en, this message translates to:
  /// **'Number of spending categories used'**
  String get annualReportCategoryCountDesc;

  /// No description provided for @annualReportCategoryCountValue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 category} other{{count} categories}}'**
  String annualReportCategoryCountValue(int count);

  /// No description provided for @annualReportSavingsRate.
  ///
  /// In en, this message translates to:
  /// **'Savings Rate'**
  String get annualReportSavingsRate;

  /// No description provided for @annualReportSavingsRatePositive.
  ///
  /// In en, this message translates to:
  /// **'The share of your income saved this year'**
  String get annualReportSavingsRatePositive;

  /// No description provided for @annualReportSavingsRateNegative.
  ///
  /// In en, this message translates to:
  /// **'Spending exceeded income this year'**
  String get annualReportSavingsRateNegative;

  /// No description provided for @annualReportComparisonTitle.
  ///
  /// In en, this message translates to:
  /// **'Income vs. Expense'**
  String get annualReportComparisonTitle;

  /// No description provided for @annualReportComparisonSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Compare monthly income and expenses'**
  String get annualReportComparisonSubtitle;

  /// No description provided for @annualReportHighestIncome.
  ///
  /// In en, this message translates to:
  /// **'Highest Income'**
  String get annualReportHighestIncome;

  /// No description provided for @annualReportHighestExpense.
  ///
  /// In en, this message translates to:
  /// **'Highest Expense'**
  String get annualReportHighestExpense;

  /// No description provided for @annualReportConsistency.
  ///
  /// In en, this message translates to:
  /// **'Bookkeeping Streak'**
  String get annualReportConsistency;

  /// No description provided for @annualReportDaysValue.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, one{1 day} other{{days} days}}'**
  String annualReportDaysValue(int days);

  /// No description provided for @annualReportSavingsPositive.
  ///
  /// In en, this message translates to:
  /// **'Congratulations on your savings'**
  String get annualReportSavingsPositive;

  /// No description provided for @annualReportSavingsNegative.
  ///
  /// In en, this message translates to:
  /// **'Spending exceeded income this year'**
  String get annualReportSavingsNegative;

  /// No description provided for @annualReportMonthlyExpenseTrend.
  ///
  /// In en, this message translates to:
  /// **'Monthly Spending Trend'**
  String get annualReportMonthlyExpenseTrend;

  /// No description provided for @annualReportAchieved.
  ///
  /// In en, this message translates to:
  /// **'Achieved'**
  String get annualReportAchieved;

  /// No description provided for @annualReportNotAchieved.
  ///
  /// In en, this message translates to:
  /// **'Not Achieved'**
  String get annualReportNotAchieved;

  /// No description provided for @annualReportDownloadHint.
  ///
  /// In en, this message translates to:
  /// **'Scan to download BeeCount and start bookkeeping'**
  String get annualReportDownloadHint;

  /// No description provided for @attachmentKeepOriginal.
  ///
  /// In en, this message translates to:
  /// **'Keep Original Attachments'**
  String get attachmentKeepOriginal;

  /// No description provided for @attachmentKeepOriginalDesc.
  ///
  /// In en, this message translates to:
  /// **'Uses more storage and sync data'**
  String get attachmentKeepOriginalDesc;

  /// No description provided for @transactionCopyAction.
  ///
  /// In en, this message translates to:
  /// **'Copy as new transaction'**
  String get transactionCopyAction;

  /// No description provided for @transactionCopyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This transaction cannot be copied. Check the ledger and your access.'**
  String get transactionCopyUnavailable;

  /// No description provided for @aiChatGenericFailure.
  ///
  /// In en, this message translates to:
  /// **'Sorry, something went wrong. Please try again.'**
  String get aiChatGenericFailure;

  /// No description provided for @aiChatRecordSuccessOne.
  ///
  /// In en, this message translates to:
  /// **'✅ Transaction recorded'**
  String get aiChatRecordSuccessOne;

  /// No description provided for @aiChatRecordSuccessMany.
  ///
  /// In en, this message translates to:
  /// **'✅ Recorded {count} transactions'**
  String aiChatRecordSuccessMany(int count);

  /// No description provided for @agentEmptyFinalReply.
  ///
  /// In en, this message translates to:
  /// **'Done.'**
  String get agentEmptyFinalReply;

  /// No description provided for @creditCardReminderDueSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'{accountName} payment due soon'**
  String creditCardReminderDueSoonTitle(String accountName);

  /// No description provided for @creditCardReminderDueBody.
  ///
  /// In en, this message translates to:
  /// **'Payment due on day {paymentDueDay} of each month, please repay on time'**
  String creditCardReminderDueBody(int paymentDueDay);

  /// No description provided for @reminderBackupChannelName.
  ///
  /// In en, this message translates to:
  /// **'Recording reminder (backup)'**
  String get reminderBackupChannelName;

  /// No description provided for @reminderBackupChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Backup channel for recording reminders'**
  String get reminderBackupChannelDescription;

  /// No description provided for @autoBillingChannelName.
  ///
  /// In en, this message translates to:
  /// **'Screenshot recognition'**
  String get autoBillingChannelName;

  /// No description provided for @autoBillingChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Notifications for automatic screenshot recognition'**
  String get autoBillingChannelDescription;

  /// No description provided for @appLinkOpenVoiceBilling.
  ///
  /// In en, this message translates to:
  /// **'Open voice billing'**
  String get appLinkOpenVoiceBilling;

  /// No description provided for @appLinkOpenImageBilling.
  ///
  /// In en, this message translates to:
  /// **'Open image billing'**
  String get appLinkOpenImageBilling;

  /// No description provided for @appLinkOpenCameraBilling.
  ///
  /// In en, this message translates to:
  /// **'Open camera billing'**
  String get appLinkOpenCameraBilling;

  /// No description provided for @appLinkOpenAiAssistant.
  ///
  /// In en, this message translates to:
  /// **'Launch AI assistant'**
  String get appLinkOpenAiAssistant;

  /// No description provided for @appLinkOpenManualBilling.
  ///
  /// In en, this message translates to:
  /// **'Open manual billing'**
  String get appLinkOpenManualBilling;

  /// No description provided for @appLinkNoTargetPage.
  ///
  /// In en, this message translates to:
  /// **'No target page provided'**
  String get appLinkNoTargetPage;

  /// No description provided for @appLinkOpenPage.
  ///
  /// In en, this message translates to:
  /// **'Open page: {page}'**
  String appLinkOpenPage(String page);

  /// No description provided for @appLinkUnknownAction.
  ///
  /// In en, this message translates to:
  /// **'Unknown action: {action}'**
  String appLinkUnknownAction(String action);

  /// No description provided for @appLinkNoLedger.
  ///
  /// In en, this message translates to:
  /// **'Select a ledger first'**
  String get appLinkNoLedger;

  /// No description provided for @appLinkMissingAmount.
  ///
  /// In en, this message translates to:
  /// **'Not recorded: enter a valid amount'**
  String get appLinkMissingAmount;

  /// No description provided for @appLinkMissingCategory.
  ///
  /// In en, this message translates to:
  /// **'Not recorded: specify a category'**
  String get appLinkMissingCategory;

  /// No description provided for @appLinkCategoryNotFound.
  ///
  /// In en, this message translates to:
  /// **'Not recorded: category \"{name}\" does not exist'**
  String appLinkCategoryNotFound(String name);

  /// No description provided for @appLinkTypeIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get appLinkTypeIncome;

  /// No description provided for @appLinkTypeExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get appLinkTypeExpense;

  /// No description provided for @appLinkTypeTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get appLinkTypeTransfer;

  /// No description provided for @appLinkRecorded.
  ///
  /// In en, this message translates to:
  /// **'Recorded {type} {amount}'**
  String appLinkRecorded(String type, String amount);

  /// No description provided for @appLinkRecordSuccess.
  ///
  /// In en, this message translates to:
  /// **'Transaction recorded'**
  String get appLinkRecordSuccess;

  /// No description provided for @appLinkParamError.
  ///
  /// In en, this message translates to:
  /// **'Invalid parameters: {message}'**
  String appLinkParamError(String message);

  /// No description provided for @appLinkRecordFailed.
  ///
  /// In en, this message translates to:
  /// **'Recording failed: {error}'**
  String appLinkRecordFailed(String error);

  /// No description provided for @appLinkTextDone.
  ///
  /// In en, this message translates to:
  /// **'Text processing done'**
  String get appLinkTextDone;

  /// No description provided for @appLinkTextFailed.
  ///
  /// In en, this message translates to:
  /// **'Text billing failed: {error}'**
  String appLinkTextFailed(String error);

  /// No description provided for @appLinkNoText.
  ///
  /// In en, this message translates to:
  /// **'No text content provided'**
  String get appLinkNoText;

  /// No description provided for @orphanBudgetTitle.
  ///
  /// In en, this message translates to:
  /// **'Budget #{id}'**
  String orphanBudgetTitle(String id);

  /// No description provided for @orphanBudgetNoLedger.
  ///
  /// In en, this message translates to:
  /// **'{type} · ¥{amount} · ledger deleted (id={id})'**
  String orphanBudgetNoLedger(String type, String amount, String id);

  /// No description provided for @orphanAttachmentRowTitle.
  ///
  /// In en, this message translates to:
  /// **'Attachment row #{id}'**
  String orphanAttachmentRowTitle(String id);

  /// No description provided for @orphanAttachmentNoTx.
  ///
  /// In en, this message translates to:
  /// **'{fileName} · transaction deleted (txId={id})'**
  String orphanAttachmentNoTx(String fileName, String id);

  /// No description provided for @orphanTagLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Tag link #{id}'**
  String orphanTagLinkTitle(String id);

  /// No description provided for @orphanTagLinkNoTx.
  ///
  /// In en, this message translates to:
  /// **'transaction deleted (txId={txId}, tagId={tagId})'**
  String orphanTagLinkNoTx(String txId, String tagId);

  /// No description provided for @orphanTagLinkNoTag.
  ///
  /// In en, this message translates to:
  /// **'tag deleted (txId={txId}, tagId={tagId})'**
  String orphanTagLinkNoTag(String txId, String tagId);

  /// No description provided for @orphanTxTitle.
  ///
  /// In en, this message translates to:
  /// **'Transaction #{id}'**
  String orphanTxTitle(String id);

  /// No description provided for @orphanTxNoMissing.
  ///
  /// In en, this message translates to:
  /// **'{type} · ¥{amount} · {missing} deleted'**
  String orphanTxNoMissing(String type, String amount, String missing);

  /// No description provided for @orphanTxNoCategory.
  ///
  /// In en, this message translates to:
  /// **'{type} · ¥{amount} · category deleted (categoryId={id})'**
  String orphanTxNoCategory(String type, String amount, String id);

  /// No description provided for @orphanSubcategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Subcategory \"{name}\" #{id}'**
  String orphanSubcategoryTitle(String name, String id);

  /// No description provided for @orphanSubcategoryNoParent.
  ///
  /// In en, this message translates to:
  /// **'{kind} · parent category deleted (parentId={id})'**
  String orphanSubcategoryNoParent(String kind, String id);

  /// No description provided for @orphanBudgetNoCategory.
  ///
  /// In en, this message translates to:
  /// **'{type} · ¥{amount} · category deleted (categoryId={id})'**
  String orphanBudgetNoCategory(String type, String amount, String id);

  /// No description provided for @orphanSharedSubcategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Shared subcategory \"{name}\"'**
  String orphanSharedSubcategoryTitle(String name);

  /// No description provided for @orphanSharedSubcategoryNoParent.
  ///
  /// In en, this message translates to:
  /// **'parent category deleted (parentSyncId={id})'**
  String orphanSharedSubcategoryNoParent(String id);

  /// No description provided for @orphanSharedTagOverrideTitle.
  ///
  /// In en, this message translates to:
  /// **'Shared tag override'**
  String get orphanSharedTagOverrideTitle;

  /// No description provided for @orphanSharedTagNoTx.
  ///
  /// In en, this message translates to:
  /// **'transaction deleted (txSyncId={txId}, tagSyncId={tagId})'**
  String orphanSharedTagNoTx(String txId, String tagId);

  /// No description provided for @orphanFileNoRef.
  ///
  /// In en, this message translates to:
  /// **'Attachment file has no DB reference'**
  String get orphanFileNoRef;

  /// No description provided for @orphanCustomIconNoRef.
  ///
  /// In en, this message translates to:
  /// **'Category custom icon has no DB reference'**
  String get orphanCustomIconNoRef;

  /// No description provided for @orphanSharedIconNoRef.
  ///
  /// In en, this message translates to:
  /// **'Shared category icon cache has no DB reference'**
  String get orphanSharedIconNoRef;

  /// No description provided for @orphanSyncChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync change #{id}'**
  String orphanSyncChangeTitle(String id);

  /// No description provided for @orphanSyncChangeNoEntity.
  ///
  /// In en, this message translates to:
  /// **'{entityType} · {action} · entity deleted (syncId={id})'**
  String orphanSyncChangeNoEntity(String entityType, String action, String id);

  /// No description provided for @customIconFileMissing.
  ///
  /// In en, this message translates to:
  /// **'Image file does not exist'**
  String get customIconFileMissing;

  /// No description provided for @customIconFileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Image file is too large (max 5MB)'**
  String get customIconFileTooLarge;

  /// No description provided for @customIconUnsupportedFormat.
  ///
  /// In en, this message translates to:
  /// **'Unsupported image format'**
  String get customIconUnsupportedFormat;

  /// No description provided for @customIconCompressFailed.
  ///
  /// In en, this message translates to:
  /// **'Image compression failed'**
  String get customIconCompressFailed;

  /// No description provided for @customIconSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save icon: {error}'**
  String customIconSaveFailed(String error);

  /// No description provided for @sharePosterAppText.
  ///
  /// In en, this message translates to:
  /// **'BeeCount - Simple Ledger'**
  String get sharePosterAppText;

  /// No description provided for @sharePosterDefaultLedgerName.
  ///
  /// In en, this message translates to:
  /// **'Default Ledger'**
  String get sharePosterDefaultLedgerName;

  /// No description provided for @aiProviderNotConfiguredText.
  ///
  /// In en, this message translates to:
  /// **'No text chat provider configured'**
  String get aiProviderNotConfiguredText;

  /// No description provided for @aiProviderMissingTextModelFor.
  ///
  /// In en, this message translates to:
  /// **'Provider {name} has no text model configured'**
  String aiProviderMissingTextModelFor(String name);

  /// No description provided for @aiProviderNotConfiguredTextUsable.
  ///
  /// In en, this message translates to:
  /// **'No usable text chat provider configured'**
  String get aiProviderNotConfiguredTextUsable;

  /// No description provided for @aiProviderNotConfiguredVision.
  ///
  /// In en, this message translates to:
  /// **'No vision provider configured'**
  String get aiProviderNotConfiguredVision;

  /// No description provided for @aiProviderNotConfiguredSpeech.
  ///
  /// In en, this message translates to:
  /// **'No speech-to-text provider configured'**
  String get aiProviderNotConfiguredSpeech;

  /// No description provided for @aiProviderNoVisionModel.
  ///
  /// In en, this message translates to:
  /// **'No vision model configured'**
  String get aiProviderNoVisionModel;

  /// No description provided for @aiProviderNoSpeechModel.
  ///
  /// In en, this message translates to:
  /// **'No speech model configured'**
  String get aiProviderNoSpeechModel;

  /// No description provided for @aiProviderEmptyResponse.
  ///
  /// In en, this message translates to:
  /// **'API returned an empty response'**
  String get aiProviderEmptyResponse;

  /// No description provided for @xlsxEmptyFile.
  ///
  /// In en, this message translates to:
  /// **'The Excel file is empty or unreadable'**
  String get xlsxEmptyFile;

  /// No description provided for @xlsxEmptySheet.
  ///
  /// In en, this message translates to:
  /// **'The worksheet is empty'**
  String get xlsxEmptySheet;

  /// No description provided for @xlsxParseFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to parse Excel file: {error}'**
  String xlsxParseFailed(String error);

  /// No description provided for @rateFetchAllSourcesFailed.
  ///
  /// In en, this message translates to:
  /// **'All sources failed: {errors}'**
  String rateFetchAllSourcesFailed(String errors);

  /// No description provided for @rateFetchSourcePayloadInvalid.
  ///
  /// In en, this message translates to:
  /// **'Unexpected payload from exchange rate source {source}'**
  String rateFetchSourcePayloadInvalid(String source);

  /// No description provided for @donationPurchaseFailedWith.
  ///
  /// In en, this message translates to:
  /// **'Purchase failed: {error}'**
  String donationPurchaseFailedWith(String error);

  /// No description provided for @donationPurchaseRequestFailed.
  ///
  /// In en, this message translates to:
  /// **'Purchase request failed'**
  String get donationPurchaseRequestFailed;

  /// No description provided for @donationUnknownError.
  ///
  /// In en, this message translates to:
  /// **'Unknown error'**
  String get donationUnknownError;

  /// No description provided for @donationVerificationFailed.
  ///
  /// In en, this message translates to:
  /// **'Purchase verification failed'**
  String get donationVerificationFailed;

  /// No description provided for @donationRestoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases failed: {error}'**
  String donationRestoreFailed(String error);

  /// No description provided for @updateDownloadDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get updateDownloadDone;

  /// No description provided for @attachmentArchiveMissing.
  ///
  /// In en, this message translates to:
  /// **'The archive file does not exist'**
  String get attachmentArchiveMissing;

  /// No description provided for @attachmentArchiveInvalidFormat.
  ///
  /// In en, this message translates to:
  /// **'Invalid archive format: metadata.json is missing'**
  String get attachmentArchiveInvalidFormat;

  /// No description provided for @categoryPackageCompressFailed.
  ///
  /// In en, this message translates to:
  /// **'Compression failed'**
  String get categoryPackageCompressFailed;

  /// No description provided for @categoryPackageFileMissing.
  ///
  /// In en, this message translates to:
  /// **'The file does not exist'**
  String get categoryPackageFileMissing;

  /// No description provided for @categoryPackageMissingYaml.
  ///
  /// In en, this message translates to:
  /// **'Invalid category package: categories.yaml is missing'**
  String get categoryPackageMissingYaml;

  /// No description provided for @categoryPackageInvalidFormat.
  ///
  /// In en, this message translates to:
  /// **'Invalid configuration file format'**
  String get categoryPackageInvalidFormat;

  /// No description provided for @configExportInvalidYaml.
  ///
  /// In en, this message translates to:
  /// **'Invalid YAML format'**
  String get configExportInvalidYaml;

  /// No description provided for @configExportTransferCategoryMissing.
  ///
  /// In en, this message translates to:
  /// **'The transfer category does not exist'**
  String get configExportTransferCategoryMissing;

  /// No description provided for @configExportFileMissing.
  ///
  /// In en, this message translates to:
  /// **'The file does not exist: {path}'**
  String configExportFileMissing(String path);

  /// No description provided for @ledgerTargetIdExists.
  ///
  /// In en, this message translates to:
  /// **'Target ledger ID already exists: {id}'**
  String ledgerTargetIdExists(String id);

  /// No description provided for @ledgerMissing.
  ///
  /// In en, this message translates to:
  /// **'The ledger does not exist'**
  String get ledgerMissing;

  /// No description provided for @sharedLedgerBalanceRestricted.
  ///
  /// In en, this message translates to:
  /// **'Shared-ledger members cannot update account balances'**
  String get sharedLedgerBalanceRestricted;

  /// No description provided for @accountMissing.
  ///
  /// In en, this message translates to:
  /// **'The account does not exist'**
  String get accountMissing;

  /// No description provided for @syncCloudUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Cloud service unavailable. Check your configuration or sign-in'**
  String get syncCloudUnavailable;

  /// No description provided for @syncHealthLedgerMissing.
  ///
  /// In en, this message translates to:
  /// **'Ledger {id} not found locally'**
  String syncHealthLedgerMissing(String id);

  /// No description provided for @logExportTitle.
  ///
  /// In en, this message translates to:
  /// **'=== BeeCount log export ==='**
  String get logExportTitle;

  /// No description provided for @logExportTime.
  ///
  /// In en, this message translates to:
  /// **'Exported at: {time}'**
  String logExportTime(String time);

  /// No description provided for @logExportCount.
  ///
  /// In en, this message translates to:
  /// **'Log entries: {count}'**
  String logExportCount(int count);

  /// No description provided for @creditCardOverpayment.
  ///
  /// In en, this message translates to:
  /// **'Overpayment'**
  String get creditCardOverpayment;

  /// No description provided for @creditCardDebtHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your total outstanding debt as a positive amount; enter 0 if none.'**
  String get creditCardDebtHint;

  /// No description provided for @creditCardOverpaymentHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the positive amount remaining on the card after overpaying.'**
  String get creditCardOverpaymentHint;

  /// No description provided for @creditCardAmountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount; credit-card debt or overpayment must be non-negative.'**
  String get creditCardAmountInvalid;

  /// No description provided for @creditCardReminderDueRequired.
  ///
  /// In en, this message translates to:
  /// **'Set a payment due day before enabling reminders.'**
  String get creditCardReminderDueRequired;

  /// No description provided for @creditCardEstimateHint.
  ///
  /// In en, this message translates to:
  /// **'Estimated from recorded transactions; check your bank for the actual available amount.'**
  String get creditCardEstimateHint;

  /// No description provided for @accountAllFlows.
  ///
  /// In en, this message translates to:
  /// **'All transactions'**
  String get accountAllFlows;

  /// No description provided for @accountOutflows.
  ///
  /// In en, this message translates to:
  /// **'Expenses & transfers out'**
  String get accountOutflows;

  /// No description provided for @accountInflows.
  ///
  /// In en, this message translates to:
  /// **'Income & transfers in'**
  String get accountInflows;

  /// No description provided for @positiveAssetBalance.
  ///
  /// In en, this message translates to:
  /// **'Positive asset balances'**
  String get positiveAssetBalance;

  /// No description provided for @negativeAssetBalanceHint.
  ///
  /// In en, this message translates to:
  /// **'Negative account balances are deducted from total assets.'**
  String get negativeAssetBalanceHint;

  /// No description provided for @importAccountCurrencyPreview.
  ///
  /// In en, this message translates to:
  /// **'Confirm account currencies'**
  String get importAccountCurrencyPreview;

  /// No description provided for @importAccountCurrencyPreviewHint.
  ///
  /// In en, this message translates to:
  /// **'Accounts use statement currencies. Conflicting currencies are split without changing existing accounts. Missing currencies follow an existing account, an unambiguous account currency, or the ledger currency.'**
  String get importAccountCurrencyPreviewHint;

  /// No description provided for @importCurrencyInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid currency; correct this row:'**
  String get importCurrencyInvalid;

  /// No description provided for @transactionReceiptAction.
  ///
  /// In en, this message translates to:
  /// **'Generate receipt'**
  String get transactionReceiptAction;

  /// No description provided for @transactionReceiptTitle.
  ///
  /// In en, this message translates to:
  /// **'Transaction receipt'**
  String get transactionReceiptTitle;

  /// No description provided for @transactionReceiptFields.
  ///
  /// In en, this message translates to:
  /// **'Choose what appears on your receipt'**
  String get transactionReceiptFields;

  /// No description provided for @transactionReceiptLedger.
  ///
  /// In en, this message translates to:
  /// **'Ledger'**
  String get transactionReceiptLedger;

  /// No description provided for @transactionReceiptTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get transactionReceiptTags;

  /// No description provided for @transactionReceiptFooter.
  ///
  /// In en, this message translates to:
  /// **'Little moments, thoughtfully recorded'**
  String get transactionReceiptFooter;

  /// No description provided for @transactionReceiptUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unable to generate a receipt. Check that this transaction still exists.'**
  String get transactionReceiptUnavailable;

  /// No description provided for @transactionReceiptShareFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to share. Please try again.'**
  String get transactionReceiptShareFailed;

  /// No description provided for @v4RecordingMoreCategories.
  ///
  /// In en, this message translates to:
  /// **'More categories'**
  String get v4RecordingMoreCategories;

  /// No description provided for @v4RecordingCategoryColumns.
  ///
  /// In en, this message translates to:
  /// **'Quick categories per row'**
  String get v4RecordingCategoryColumns;

  /// No description provided for @v4RecordingCategoryColumnsFour.
  ///
  /// In en, this message translates to:
  /// **'4 (default)'**
  String get v4RecordingCategoryColumnsFour;

  /// No description provided for @v4RecordingCategoryColumnsFive.
  ///
  /// In en, this message translates to:
  /// **'5'**
  String get v4RecordingCategoryColumnsFive;

  /// No description provided for @v4RecordingCategoryColumnsScope.
  ///
  /// In en, this message translates to:
  /// **'Applies to income and expense entry on this device'**
  String get v4RecordingCategoryColumnsScope;

  /// No description provided for @v4RecordingCategorySort.
  ///
  /// In en, this message translates to:
  /// **'Category order'**
  String get v4RecordingCategorySort;

  /// No description provided for @v4RecordingCategorySortCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get v4RecordingCategorySortCustom;

  /// No description provided for @v4RecordingCategorySortCount.
  ///
  /// In en, this message translates to:
  /// **'By count'**
  String get v4RecordingCategorySortCount;

  /// No description provided for @v4RecordingCategorySortRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get v4RecordingCategorySortRecent;

  /// No description provided for @v4RecordingCategorySortHint.
  ///
  /// In en, this message translates to:
  /// **'Recent uses transaction dates in the current ledger'**
  String get v4RecordingCategorySortHint;

  /// No description provided for @v4RecordingCalculationHint.
  ///
  /// In en, this message translates to:
  /// **'Calculate with + − × ÷'**
  String get v4RecordingCalculationHint;

  /// No description provided for @v4RecordingActualAmount.
  ///
  /// In en, this message translates to:
  /// **'Recorded amount: {amount}'**
  String v4RecordingActualAmount(String amount);

  /// No description provided for @v4RecordingSaveNext.
  ///
  /// In en, this message translates to:
  /// **'Save & add another'**
  String get v4RecordingSaveNext;

  /// No description provided for @v4RecordingClearAmount.
  ///
  /// In en, this message translates to:
  /// **'Clear amount'**
  String get v4RecordingClearAmount;

  /// No description provided for @v4RecordingSelectCategory.
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get v4RecordingSelectCategory;

  /// No description provided for @v4RecordingSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Please try again.'**
  String get v4RecordingSaveFailed;

  /// No description provided for @v4RecordingCategoriesFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load categories'**
  String get v4RecordingCategoriesFailed;

  /// No description provided for @v4RecordingRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get v4RecordingRetry;

  /// No description provided for @v4RecordingDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this entry?'**
  String get v4RecordingDiscardTitle;

  /// No description provided for @v4RecordingDiscardMessage.
  ///
  /// In en, this message translates to:
  /// **'Your unsaved amount, note and selections will be cleared.'**
  String get v4RecordingDiscardMessage;

  /// No description provided for @v4RateInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid exchange rate greater than 0'**
  String get v4RateInvalid;

  /// No description provided for @v4RecordingConvertedLabel.
  ///
  /// In en, this message translates to:
  /// **'In {currency}'**
  String v4RecordingConvertedLabel(String currency);

  /// No description provided for @v4CategoryToolsTitle.
  ///
  /// In en, this message translates to:
  /// **'Category tools'**
  String get v4CategoryToolsTitle;

  /// No description provided for @v4CategoryToolsHint.
  ///
  /// In en, this message translates to:
  /// **'Sort, import, share and default categories'**
  String get v4CategoryToolsHint;

  /// No description provided for @v4AttachmentPending.
  ///
  /// In en, this message translates to:
  /// **'Pending save'**
  String get v4AttachmentPending;

  /// No description provided for @v4ClearSelection.
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get v4ClearSelection;

  /// No description provided for @v4HomeAllTransactions.
  ///
  /// In en, this message translates to:
  /// **'All transactions'**
  String get v4HomeAllTransactions;

  /// No description provided for @v4HomeBatch.
  ///
  /// In en, this message translates to:
  /// **'Batch'**
  String get v4HomeBatch;

  /// No description provided for @v4HomeMonthShare.
  ///
  /// In en, this message translates to:
  /// **'Share monthly summary'**
  String get v4HomeMonthShare;

  /// No description provided for @v4HomeBrandShow.
  ///
  /// In en, this message translates to:
  /// **'Show BeeCount branding'**
  String get v4HomeBrandShow;

  /// No description provided for @v4HomeBrandHide.
  ///
  /// In en, this message translates to:
  /// **'Hide BeeCount branding'**
  String get v4HomeBrandHide;

  /// No description provided for @v4HomeMonthExpense.
  ///
  /// In en, this message translates to:
  /// **'Monthly expenses'**
  String get v4HomeMonthExpense;

  /// No description provided for @v4HomeMonthIncome.
  ///
  /// In en, this message translates to:
  /// **'Monthly income'**
  String get v4HomeMonthIncome;

  /// No description provided for @v4HomeMonthBalance.
  ///
  /// In en, this message translates to:
  /// **'Monthly balance'**
  String get v4HomeMonthBalance;

  /// No description provided for @v4AmountsShow.
  ///
  /// In en, this message translates to:
  /// **'Show amounts'**
  String get v4AmountsShow;

  /// No description provided for @v4AmountsHide.
  ///
  /// In en, this message translates to:
  /// **'Hide amounts'**
  String get v4AmountsHide;

  /// No description provided for @v4SearchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search transactions'**
  String get v4SearchTitle;

  /// No description provided for @v4SearchRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get v4SearchRecent;

  /// No description provided for @v4SearchClearHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear search history'**
  String get v4SearchClearHistory;

  /// No description provided for @v4SearchInvert.
  ///
  /// In en, this message translates to:
  /// **'Invert selection'**
  String get v4SearchInvert;

  /// No description provided for @v4SearchScope.
  ///
  /// In en, this message translates to:
  /// **'Change scope'**
  String get v4SearchScope;

  /// No description provided for @v4SearchOriginalAmount.
  ///
  /// In en, this message translates to:
  /// **'Original amount'**
  String get v4SearchOriginalAmount;

  /// No description provided for @v4SearchLedgerAmount.
  ///
  /// In en, this message translates to:
  /// **'Converted amount'**
  String get v4SearchLedgerAmount;

  /// No description provided for @v4SearchInvalidRange.
  ///
  /// In en, this message translates to:
  /// **'Enter valid nonnegative amounts and check the range'**
  String get v4SearchInvalidRange;

  /// No description provided for @v4SearchSetTags.
  ///
  /// In en, this message translates to:
  /// **'Set tags'**
  String get v4SearchSetTags;

  /// No description provided for @v4SearchTagsSaved.
  ///
  /// In en, this message translates to:
  /// **'Tags updated for selected transactions'**
  String get v4SearchTagsSaved;

  /// No description provided for @v4SearchAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get v4SearchAll;

  /// No description provided for @v4SearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search notes, categories, amounts or tags'**
  String get v4SearchHint;

  /// No description provided for @v4SearchFilterActive.
  ///
  /// In en, this message translates to:
  /// **'Filters applied'**
  String get v4SearchFilterActive;

  /// No description provided for @v4SearchSelected.
  ///
  /// In en, this message translates to:
  /// **'{count} selected transactions'**
  String v4SearchSelected(int count);

  /// No description provided for @v4DetailMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get v4DetailMonth;

  /// No description provided for @v4DetailYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get v4DetailYear;

  /// No description provided for @v4DetailCumulative.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get v4DetailCumulative;

  /// No description provided for @v4DetailCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom range'**
  String get v4DetailCustom;

  /// No description provided for @v4DetailTrend.
  ///
  /// In en, this message translates to:
  /// **'Cumulative amount'**
  String get v4DetailTrend;

  /// No description provided for @v4DetailShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get v4DetailShare;

  /// No description provided for @v4DetailMissingCategory.
  ///
  /// In en, this message translates to:
  /// **'This category no longer exists'**
  String get v4DetailMissingCategory;

  /// No description provided for @v4DetailRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent transactions'**
  String get v4DetailRecent;

  /// No description provided for @v4DetailCollapse.
  ///
  /// In en, this message translates to:
  /// **'Show fewer'**
  String get v4DetailCollapse;

  /// No description provided for @v4DetailCategoryChildren.
  ///
  /// In en, this message translates to:
  /// **'Parent category · {count} subcategories'**
  String v4DetailCategoryChildren(int count);

  /// No description provided for @v4DetailAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'{kind} · {period}'**
  String v4DetailAmountLabel(String period, String kind);

  /// No description provided for @v4DetailAllTransactions.
  ///
  /// In en, this message translates to:
  /// **'View all {count} transactions'**
  String v4DetailAllTransactions(int count);

  /// No description provided for @v4DetailRecord.
  ///
  /// In en, this message translates to:
  /// **'Record in {name}'**
  String v4DetailRecord(String name);

  /// No description provided for @v4MineCloudGroup.
  ///
  /// In en, this message translates to:
  /// **'Cloud and sync'**
  String get v4MineCloudGroup;

  /// No description provided for @v4MineFeaturesGroup.
  ///
  /// In en, this message translates to:
  /// **'Features'**
  String get v4MineFeaturesGroup;

  /// No description provided for @v4MineHelpGroup.
  ///
  /// In en, this message translates to:
  /// **'Help and information'**
  String get v4MineHelpGroup;

  /// No description provided for @v4MineSupportGroup.
  ///
  /// In en, this message translates to:
  /// **'Support us'**
  String get v4MineSupportGroup;

  /// No description provided for @v4ConfigImportWarning.
  ///
  /// In en, this message translates to:
  /// **'Import replaces existing configuration. Back up your current configuration first.'**
  String get v4ConfigImportWarning;

  /// No description provided for @v4CategoryPresetIcons.
  ///
  /// In en, this message translates to:
  /// **'Preset icons'**
  String get v4CategoryPresetIcons;

  /// No description provided for @v4CategoryCommonIcons.
  ///
  /// In en, this message translates to:
  /// **'Common'**
  String get v4CategoryCommonIcons;

  /// No description provided for @v4CategoryImageHint.
  ///
  /// In en, this message translates to:
  /// **'Keep original colors and transparency. Crop to a square after choosing.'**
  String get v4CategoryImageHint;

  /// No description provided for @welcomePreferencesLater.
  ///
  /// In en, this message translates to:
  /// **'You can change these preferences later.'**
  String get welcomePreferencesLater;

  /// No description provided for @welcomeRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back.'**
  String get welcomeRestoreTitle;

  /// No description provided for @welcomeRestoreDescription.
  ///
  /// In en, this message translates to:
  /// **'Restore your familiar ledgers and keep recording your days.'**
  String get welcomeRestoreDescription;

  /// No description provided for @welcomeReadyDescription.
  ///
  /// In en, this message translates to:
  /// **'Record your days with confidence. Your data stays in your control.'**
  String get welcomeReadyDescription;

  /// No description provided for @welcomeCloudLater.
  ///
  /// In en, this message translates to:
  /// **'No setup is needed now. Enable it later in Me > Cloud services.'**
  String get welcomeCloudLater;

  /// No description provided for @welcomeSelectBackup.
  ///
  /// In en, this message translates to:
  /// **'Choose backup file'**
  String get welcomeSelectBackup;

  /// No description provided for @welcomeRestoreContinue.
  ///
  /// In en, this message translates to:
  /// **'Import and continue'**
  String get welcomeRestoreContinue;

  /// No description provided for @welcomeRestoreLedgersAccounts.
  ///
  /// In en, this message translates to:
  /// **'Ledgers and accounts'**
  String get welcomeRestoreLedgersAccounts;

  /// No description provided for @welcomeRestoreCategoriesTags.
  ///
  /// In en, this message translates to:
  /// **'Categories and tags'**
  String get welcomeRestoreCategoriesTags;

  /// No description provided for @welcomeRestoreSettings.
  ///
  /// In en, this message translates to:
  /// **'App settings and preferences'**
  String get welcomeRestoreSettings;

  /// No description provided for @welcomeAttachmentRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Bring your memories back, too.'**
  String get welcomeAttachmentRestoreTitle;

  /// No description provided for @welcomeAttachmentRestoreDescription.
  ///
  /// In en, this message translates to:
  /// **'Restore the attachment files. Import your ledger CSV or sync from the cloud to link them to their transactions.'**
  String get welcomeAttachmentRestoreDescription;

  /// No description provided for @welcomeAttachmentBackupDescription.
  ///
  /// In en, this message translates to:
  /// **'TAR.GZ · Receipts, screenshots and attachments'**
  String get welcomeAttachmentBackupDescription;

  /// No description provided for @welcomeImportAttachmentsContinue.
  ///
  /// In en, this message translates to:
  /// **'Import attachments and finish'**
  String get welcomeImportAttachmentsContinue;

  /// No description provided for @v4QuickAddSlideHint.
  ///
  /// In en, this message translates to:
  /// **'Hold, slide to an action, and release'**
  String get v4QuickAddSlideHint;

  /// No description provided for @v4AccountDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Account details'**
  String get v4AccountDetailTitle;

  /// No description provided for @v4AmountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount'**
  String get v4AmountInvalid;

  /// No description provided for @v4TagCategories.
  ///
  /// In en, this message translates to:
  /// **'Linked categories'**
  String get v4TagCategories;

  /// No description provided for @v4TagRecord.
  ///
  /// In en, this message translates to:
  /// **'Record with this tag'**
  String get v4TagRecord;

  /// No description provided for @v4TagDistribution.
  ///
  /// In en, this message translates to:
  /// **'Category distribution'**
  String get v4TagDistribution;

  /// No description provided for @v4TagOriginalLedgerTotals.
  ///
  /// In en, this message translates to:
  /// **'Totals use each ledger’s original amounts'**
  String get v4TagOriginalLedgerTotals;

  /// No description provided for @v4TagToolsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tag tools'**
  String get v4TagToolsTitle;

  /// No description provided for @v4TagToolsHint.
  ///
  /// In en, this message translates to:
  /// **'Add, import, generate defaults and clean up'**
  String get v4TagToolsHint;

  /// No description provided for @v4TrendClosing.
  ///
  /// In en, this message translates to:
  /// **'Closing balance'**
  String get v4TrendClosing;

  /// No description provided for @v4TrendOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening balance'**
  String get v4TrendOpening;

  /// No description provided for @v4TrendChange.
  ///
  /// In en, this message translates to:
  /// **'Period change'**
  String get v4TrendChange;

  /// No description provided for @v4TrendChangeRate.
  ///
  /// In en, this message translates to:
  /// **'Change rate'**
  String get v4TrendChangeRate;

  /// No description provided for @v4DataBills.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get v4DataBills;

  /// No description provided for @v4DataCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories and tags'**
  String get v4DataCategories;

  /// No description provided for @v4DataConfiguration.
  ///
  /// In en, this message translates to:
  /// **'Configuration and storage'**
  String get v4DataConfiguration;

  /// No description provided for @v4DataAttachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get v4DataAttachments;

  /// No description provided for @v4CustomIcons.
  ///
  /// In en, this message translates to:
  /// **'Custom icons'**
  String get v4CustomIcons;

  /// No description provided for @v4AnalyticsTrend.
  ///
  /// In en, this message translates to:
  /// **'Income and expense trend'**
  String get v4AnalyticsTrend;

  /// No description provided for @v4AnalyticsShowRanking.
  ///
  /// In en, this message translates to:
  /// **'Show category ranking'**
  String get v4AnalyticsShowRanking;

  /// No description provided for @v4AnalyticsShowPie.
  ///
  /// In en, this message translates to:
  /// **'Show category chart'**
  String get v4AnalyticsShowPie;

  /// No description provided for @v4AnalyticsView.
  ///
  /// In en, this message translates to:
  /// **'Statistics view'**
  String get v4AnalyticsView;

  /// No description provided for @v4AnalyticsRecalculate.
  ///
  /// In en, this message translates to:
  /// **'Convert now'**
  String get v4AnalyticsRecalculate;

  /// No description provided for @aiProviderShowKey.
  ///
  /// In en, this message translates to:
  /// **'Show API key'**
  String get aiProviderShowKey;

  /// No description provided for @aiProviderHideKey.
  ///
  /// In en, this message translates to:
  /// **'Hide API key'**
  String get aiProviderHideKey;

  /// No description provided for @aiPromptShare.
  ///
  /// In en, this message translates to:
  /// **'Share prompt'**
  String get aiPromptShare;

  /// No description provided for @aiPromptPaste.
  ///
  /// In en, this message translates to:
  /// **'Paste prompt'**
  String get aiPromptPaste;

  /// No description provided for @v4AIChatSend.
  ///
  /// In en, this message translates to:
  /// **'Send message'**
  String get v4AIChatSend;

  /// No description provided for @v4RecurringLastGeneratedLabel.
  ///
  /// In en, this message translates to:
  /// **'Last generated'**
  String get v4RecurringLastGeneratedLabel;

  /// No description provided for @v4TransactionDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Bill details'**
  String get v4TransactionDetailTitle;

  /// No description provided for @v4TransactionDetailSnapshot.
  ///
  /// In en, this message translates to:
  /// **'Historical conversion'**
  String get v4TransactionDetailSnapshot;

  /// No description provided for @v4TransactionDetailSnapshotRate.
  ///
  /// In en, this message translates to:
  /// **'Rate at entry'**
  String get v4TransactionDetailSnapshotRate;

  /// No description provided for @v4DetailConvertedScope.
  ///
  /// In en, this message translates to:
  /// **'Totals converted to current ledger currency {currency}'**
  String v4DetailConvertedScope(String currency);

  /// No description provided for @v4DetailMissingConversion.
  ///
  /// In en, this message translates to:
  /// **'{count} records not converted · {currencies}. Summary amounts unavailable.'**
  String v4DetailMissingConversion(int count, String currencies);

  /// No description provided for @v4DetailRateDate.
  ///
  /// In en, this message translates to:
  /// **'Rate date {date}'**
  String v4DetailRateDate(String date);

  /// No description provided for @v4DetailRatesStale.
  ///
  /// In en, this message translates to:
  /// **'Rate is more than 7 days old · {date}'**
  String v4DetailRatesStale(String date);

  /// No description provided for @v4ShareCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Share card'**
  String get v4ShareCardTitle;

  /// No description provided for @v4ShareCardProfile.
  ///
  /// In en, this message translates to:
  /// **'My profile'**
  String get v4ShareCardProfile;

  /// No description provided for @v4InsightsCategoryShare.
  ///
  /// In en, this message translates to:
  /// **'Category share'**
  String get v4InsightsCategoryShare;

  /// No description provided for @v4InsightsShareHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a category to view its share of the total'**
  String get v4InsightsShareHint;

  /// No description provided for @v4InsightsTapBar.
  ///
  /// In en, this message translates to:
  /// **'Tap a column to see its amount'**
  String get v4InsightsTapBar;

  /// No description provided for @v4InsightsAverageTitle.
  ///
  /// In en, this message translates to:
  /// **'How the average is calculated'**
  String get v4InsightsAverageTitle;

  /// No description provided for @v4InsightsAverageDays.
  ///
  /// In en, this message translates to:
  /// **'Uses elapsed days in this period, including days without entries. Future dates are excluded.'**
  String get v4InsightsAverageDays;

  /// No description provided for @v4InsightsAverageMonths.
  ///
  /// In en, this message translates to:
  /// **'Uses elapsed months in this year, including months without entries. Future months are excluded.'**
  String get v4InsightsAverageMonths;

  /// No description provided for @v4InsightsAverageYears.
  ///
  /// In en, this message translates to:
  /// **'Uses the years spanned by the ledger, including years without entries. Future years are excluded.'**
  String get v4InsightsAverageYears;

  /// No description provided for @v4InsightsDaysUnit.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get v4InsightsDaysUnit;

  /// No description provided for @v4InsightsMonthsUnit.
  ///
  /// In en, this message translates to:
  /// **'months'**
  String get v4InsightsMonthsUnit;

  /// No description provided for @v4InsightsYearsUnit.
  ///
  /// In en, this message translates to:
  /// **'years'**
  String get v4InsightsYearsUnit;

  /// No description provided for @v4InsightsBalanceComposition.
  ///
  /// In en, this message translates to:
  /// **'Income and expenses'**
  String get v4InsightsBalanceComposition;

  /// No description provided for @v4InsightsBalanceEquation.
  ///
  /// In en, this message translates to:
  /// **'Balance = income − expenses'**
  String get v4InsightsBalanceEquation;

  /// No description provided for @v4InsightsPreviousPeriod.
  ///
  /// In en, this message translates to:
  /// **'Previous period'**
  String get v4InsightsPreviousPeriod;

  /// No description provided for @v4InsightsNextPeriod.
  ///
  /// In en, this message translates to:
  /// **'Next period'**
  String get v4InsightsNextPeriod;

  /// No description provided for @v4InsightsOtherCategories.
  ///
  /// In en, this message translates to:
  /// **'Other categories'**
  String get v4InsightsOtherCategories;

  /// No description provided for @v4InsightsSortedByAmount.
  ///
  /// In en, this message translates to:
  /// **'Sorted by amount'**
  String get v4InsightsSortedByAmount;

  /// No description provided for @v4InsightsNoData.
  ///
  /// In en, this message translates to:
  /// **'Choose another period or use the tabs above to switch between expenses, income and balance.'**
  String get v4InsightsNoData;

  /// No description provided for @v4InsightsTrendTitle.
  ///
  /// In en, this message translates to:
  /// **'{type} trend'**
  String v4InsightsTrendTitle(String type);

  /// No description provided for @v4InsightsAmountUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit: {currency}'**
  String v4InsightsAmountUnit(String currency);

  /// No description provided for @v4InsightsCollapseCategories.
  ///
  /// In en, this message translates to:
  /// **'Collapse categories'**
  String get v4InsightsCollapseCategories;

  /// No description provided for @v4InsightsAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All {count} categories'**
  String v4InsightsAllCategories(int count);

  /// No description provided for @v4AssetsAllAccounts.
  ///
  /// In en, this message translates to:
  /// **'All accounts'**
  String get v4AssetsAllAccounts;

  /// No description provided for @v4AssetsByCurrency.
  ///
  /// In en, this message translates to:
  /// **'By currency'**
  String get v4AssetsByCurrency;

  /// No description provided for @v4AssetsUnifiedConversion.
  ///
  /// In en, this message translates to:
  /// **'Converted total'**
  String get v4AssetsUnifiedConversion;

  /// No description provided for @v4AssetsCurrencyView.
  ///
  /// In en, this message translates to:
  /// **'Amount display'**
  String get v4AssetsCurrencyView;

  /// No description provided for @v4AssetsHiddenIncluded.
  ///
  /// In en, this message translates to:
  /// **'Hidden accounts remain included in net worth.'**
  String get v4AssetsHiddenIncluded;

  /// No description provided for @v4AssetsIncludesHidden.
  ///
  /// In en, this message translates to:
  /// **'Includes {count} hidden accounts'**
  String v4AssetsIncludesHidden(int count);

  /// No description provided for @v4AssetsOrder.
  ///
  /// In en, this message translates to:
  /// **'Account order'**
  String get v4AssetsOrder;

  /// No description provided for @v4AssetsOrderHint.
  ///
  /// In en, this message translates to:
  /// **'Reorder within an account type. Balances stay unchanged.'**
  String get v4AssetsOrderHint;

  /// No description provided for @v4AssetsSeparateCurrencyHint.
  ///
  /// In en, this message translates to:
  /// **'View each currency separately; currencies are not added together.'**
  String get v4AssetsSeparateCurrencyHint;

  /// No description provided for @v4AssetsOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get v4AssetsOriginal;

  /// No description provided for @v4AssetsDefaultExpense.
  ///
  /// In en, this message translates to:
  /// **'Default expense'**
  String get v4AssetsDefaultExpense;

  /// No description provided for @v4AssetsDefaultIncome.
  ///
  /// In en, this message translates to:
  /// **'Default income'**
  String get v4AssetsDefaultIncome;

  /// No description provided for @v4AssetsTrend.
  ///
  /// In en, this message translates to:
  /// **'Trend'**
  String get v4AssetsTrend;

  /// No description provided for @v4AssetsComposition.
  ///
  /// In en, this message translates to:
  /// **'Mix'**
  String get v4AssetsComposition;

  /// No description provided for @v4TransactionRowFieldsTitle.
  ///
  /// In en, this message translates to:
  /// **'Transaction fields'**
  String get v4TransactionRowFieldsTitle;

  /// No description provided for @v4TransactionRowMoreFields.
  ///
  /// In en, this message translates to:
  /// **'{count} more fields'**
  String v4TransactionRowMoreFields(int count);

  /// No description provided for @v4TransactionRowReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Read only'**
  String get v4TransactionRowReadOnly;

  /// No description provided for @v4TransactionRowAccess.
  ///
  /// In en, this message translates to:
  /// **'Access'**
  String get v4TransactionRowAccess;

  /// No description provided for @v4SharePosterProfileEyebrow.
  ///
  /// In en, this message translates to:
  /// **'My everyday records'**
  String get v4SharePosterProfileEyebrow;

  /// No description provided for @v4SharePosterDayCaption.
  ///
  /// In en, this message translates to:
  /// **'days of thoughtful records.'**
  String get v4SharePosterDayCaption;

  /// No description provided for @v4SharePosterProfileJourney.
  ///
  /// In en, this message translates to:
  /// **'A small habit, a lasting story.'**
  String get v4SharePosterProfileJourney;

  /// No description provided for @v4SharePosterPromoInvite.
  ///
  /// In en, this message translates to:
  /// **'Make a record of your days.'**
  String get v4SharePosterPromoInvite;

  /// No description provided for @v4SharePosterOpenSourceBody.
  ///
  /// In en, this message translates to:
  /// **'Your data stays yours. Our code stays open.\nKeep bookkeeping simple, together.'**
  String get v4SharePosterOpenSourceBody;

  /// No description provided for @v4SharePosterOpenSourceAction.
  ///
  /// In en, this message translates to:
  /// **'Explore the source'**
  String get v4SharePosterOpenSourceAction;

  /// No description provided for @v4SharePosterRecommend.
  ///
  /// In en, this message translates to:
  /// **'Recommend to a friend'**
  String get v4SharePosterRecommend;

  /// No description provided for @v4SharePosterTopIncome.
  ///
  /// In en, this message translates to:
  /// **'TOP 3 income'**
  String get v4SharePosterTopIncome;

  /// No description provided for @v4SharePosterAverageRecords.
  ///
  /// In en, this message translates to:
  /// **'Daily records'**
  String get v4SharePosterAverageRecords;

  /// No description provided for @v4ResourceParent.
  ///
  /// In en, this message translates to:
  /// **'Parent'**
  String get v4ResourceParent;

  /// No description provided for @v4AccountNetWorthLabel.
  ///
  /// In en, this message translates to:
  /// **'Net worth'**
  String get v4AccountNetWorthLabel;

  /// No description provided for @v4AccountIncluded.
  ///
  /// In en, this message translates to:
  /// **'Included'**
  String get v4AccountIncluded;

  /// No description provided for @v4AccountLinkedBooks.
  ///
  /// In en, this message translates to:
  /// **'Related ledgers'**
  String get v4AccountLinkedBooks;

  /// No description provided for @v4AccountCashflow.
  ///
  /// In en, this message translates to:
  /// **'Account cash flow'**
  String get v4AccountCashflow;

  /// No description provided for @v4AccountNetIncome.
  ///
  /// In en, this message translates to:
  /// **'Net income'**
  String get v4AccountNetIncome;

  /// No description provided for @v4AccountStatsExcludeTransfers.
  ///
  /// In en, this message translates to:
  /// **'Transfers are excluded from income and expenses'**
  String get v4AccountStatsExcludeTransfers;

  /// No description provided for @v4AccountBalanceRangeNote.
  ///
  /// In en, this message translates to:
  /// **'Current balance is unaffected by the selected range.'**
  String get v4AccountBalanceRangeNote;

  /// No description provided for @v4AccountNoTrend.
  ///
  /// In en, this message translates to:
  /// **'No historical records in this range'**
  String get v4AccountNoTrend;

  /// No description provided for @v4AccountNoPeer.
  ///
  /// In en, this message translates to:
  /// **'Add another account in this currency before transferring.'**
  String get v4AccountNoPeer;

  /// No description provided for @v4AccountActions.
  ///
  /// In en, this message translates to:
  /// **'Account actions'**
  String get v4AccountActions;

  /// No description provided for @v4DetailAllTime.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get v4DetailAllTime;

  /// No description provided for @v4AccountLedgerCount.
  ///
  /// In en, this message translates to:
  /// **'{count} ledgers'**
  String v4AccountLedgerCount(int count);

  /// No description provided for @appearanceCardMaterial.
  ///
  /// In en, this message translates to:
  /// **'Skin card material'**
  String get appearanceCardMaterial;

  /// No description provided for @appearanceCardMaterialDescription.
  ///
  /// In en, this message translates to:
  /// **'Adjust cards over a skin. List rows share their outer card; the bottom navigation stays opaque.'**
  String get appearanceCardMaterialDescription;

  /// No description provided for @appearanceCardTransparency.
  ///
  /// In en, this message translates to:
  /// **'Card transparency'**
  String get appearanceCardTransparency;

  /// No description provided for @appearanceCardOpaque.
  ///
  /// In en, this message translates to:
  /// **'Opaque'**
  String get appearanceCardOpaque;

  /// No description provided for @appearanceCardTransparent.
  ///
  /// In en, this message translates to:
  /// **'More transparent'**
  String get appearanceCardTransparent;

  /// No description provided for @appearanceCardBlur.
  ///
  /// In en, this message translates to:
  /// **'Blur strength'**
  String get appearanceCardBlur;

  /// No description provided for @appearanceCardBlurOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get appearanceCardBlurOff;

  /// No description provided for @appearanceCardBlurStrong.
  ///
  /// In en, this message translates to:
  /// **'Stronger'**
  String get appearanceCardBlurStrong;

  /// No description provided for @appearanceCardMaterialReset.
  ///
  /// In en, this message translates to:
  /// **'Restore default material'**
  String get appearanceCardMaterialReset;

  /// No description provided for @appearanceCardMaterialPreview.
  ///
  /// In en, this message translates to:
  /// **'Live preview'**
  String get appearanceCardMaterialPreview;

  /// No description provided for @appearanceCardMaterialPreviewBody.
  ///
  /// In en, this message translates to:
  /// **'Text and icons stay clear'**
  String get appearanceCardMaterialPreviewBody;

  /// No description provided for @appearanceCardMaterialSummary.
  ///
  /// In en, this message translates to:
  /// **'Transparency {transparency}% · Blur {blur}'**
  String appearanceCardMaterialSummary(int transparency, int blur);

  /// No description provided for @aboutBrandStatement.
  ///
  /// In en, this message translates to:
  /// **'Record life. Keep your data yours.'**
  String get aboutBrandStatement;

  /// No description provided for @aboutHelpSupport.
  ///
  /// In en, this message translates to:
  /// **'Help & support'**
  String get aboutHelpSupport;

  /// No description provided for @aboutProductDetails.
  ///
  /// In en, this message translates to:
  /// **'Explore this product'**
  String get aboutProductDetails;

  /// No description provided for @v4HomeBudgetAvailable.
  ///
  /// In en, this message translates to:
  /// **'Budget left'**
  String get v4HomeBudgetAvailable;

  /// No description provided for @v4HomeUseCompactSummary.
  ///
  /// In en, this message translates to:
  /// **'Use compact summary'**
  String get v4HomeUseCompactSummary;

  /// No description provided for @v4HomeUseStandardSummary.
  ///
  /// In en, this message translates to:
  /// **'Use full summary'**
  String get v4HomeUseStandardSummary;

  /// No description provided for @v4HomeSummaryStyle.
  ///
  /// In en, this message translates to:
  /// **'Summary style'**
  String get v4HomeSummaryStyle;

  /// No description provided for @v4HomeSummaryFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get v4HomeSummaryFull;

  /// No description provided for @v4HomeSummaryCompact.
  ///
  /// In en, this message translates to:
  /// **'Compact'**
  String get v4HomeSummaryCompact;

  /// No description provided for @v4HomeSummarySliding.
  ///
  /// In en, this message translates to:
  /// **'Sliding'**
  String get v4HomeSummarySliding;

  /// No description provided for @v4HomeSummaryStyleOption.
  ///
  /// In en, this message translates to:
  /// **'{style} summary'**
  String v4HomeSummaryStyleOption(String style);

  /// No description provided for @v4HomeSummaryFullDescription.
  ///
  /// In en, this message translates to:
  /// **'Emphasizes spending above income, balance, and budget'**
  String get v4HomeSummaryFullDescription;

  /// No description provided for @v4HomeSummaryCompactDescription.
  ///
  /// In en, this message translates to:
  /// **'Shows the budget ring with spending, income, and balance'**
  String get v4HomeSummaryCompactDescription;

  /// No description provided for @v4HomeSummarySlidingDescription.
  ///
  /// In en, this message translates to:
  /// **'Keeps the budget ring in place while you swipe between totals'**
  String get v4HomeSummarySlidingDescription;

  /// No description provided for @v4HomeBudgetExceeded.
  ///
  /// In en, this message translates to:
  /// **'Over'**
  String get v4HomeBudgetExceeded;

  /// No description provided for @recordingProgressSaving.
  ///
  /// In en, this message translates to:
  /// **'Recording your entries'**
  String get recordingProgressSaving;

  /// No description provided for @recordingProgressRecognizing.
  ///
  /// In en, this message translates to:
  /// **'Reading your bill'**
  String get recordingProgressRecognizing;

  /// No description provided for @recordingProgressRecognizingDetail.
  ///
  /// In en, this message translates to:
  /// **'Organizing amounts, categories and notes'**
  String get recordingProgressRecognizingDetail;

  /// No description provided for @recordingProgressSavingDetail.
  ///
  /// In en, this message translates to:
  /// **'Saving the entries from this recognition'**
  String get recordingProgressSavingDetail;

  /// No description provided for @recordingProgressSlow.
  ///
  /// In en, this message translates to:
  /// **'This is taking a little longer. Processing is continuing.'**
  String get recordingProgressSlow;

  /// No description provided for @v4RecurringNotGeneratedYet.
  ///
  /// In en, this message translates to:
  /// **'Not generated yet'**
  String get v4RecurringNotGeneratedYet;

  /// No description provided for @v4RecurringNextToday.
  ///
  /// In en, this message translates to:
  /// **'Next {date} · Today'**
  String v4RecurringNextToday(String date);

  /// No description provided for @v4RecurringNextTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Next {date} · Tomorrow'**
  String v4RecurringNextTomorrow(String date);

  /// No description provided for @v4RecurringNextInDays.
  ///
  /// In en, this message translates to:
  /// **'Next {date} · in {days}d'**
  String v4RecurringNextInDays(String date, int days);

  /// No description provided for @v4RecurringStatusPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get v4RecurringStatusPaused;

  /// No description provided for @v4RecurringStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get v4RecurringStatusCompleted;

  /// No description provided for @v4RecurringStatusBlocked.
  ///
  /// In en, this message translates to:
  /// **'Account unavailable'**
  String get v4RecurringStatusBlocked;

  /// No description provided for @v4RecurringAccountHiddenWarning.
  ///
  /// In en, this message translates to:
  /// **'Account \"{account}\" is hidden; auto-recording is paused'**
  String v4RecurringAccountHiddenWarning(String account);

  /// No description provided for @v4RecurringToAccountHiddenWarning.
  ///
  /// In en, this message translates to:
  /// **'Target account \"{account}\" is hidden; auto-recording is paused'**
  String v4RecurringToAccountHiddenWarning(String account);

  /// No description provided for @v4RecurringAccountMissingWarning.
  ///
  /// In en, this message translates to:
  /// **'Linked account is missing; please reselect'**
  String get v4RecurringAccountMissingWarning;

  /// No description provided for @v4RecurringMonthlyOnDay.
  ///
  /// In en, this message translates to:
  /// **'{freq} · Day {day}'**
  String v4RecurringMonthlyOnDay(String freq, int day);

  /// No description provided for @v4RecurringWithAnchor.
  ///
  /// In en, this message translates to:
  /// **'{freq} · {anchor}'**
  String v4RecurringWithAnchor(String freq, String anchor);

  /// No description provided for @v4RecurringPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Upcoming dates'**
  String get v4RecurringPreviewTitle;

  /// No description provided for @v4RecurringPreviewCount.
  ///
  /// In en, this message translates to:
  /// **'Next {count}'**
  String v4RecurringPreviewCount(int count);

  /// No description provided for @v4RecurringPreviewEmptyEnded.
  ///
  /// In en, this message translates to:
  /// **'Past the end date; no further bills will be scheduled.'**
  String get v4RecurringPreviewEmptyEnded;

  /// No description provided for @v4RecurringPreviewPausedHint.
  ///
  /// In en, this message translates to:
  /// **'This rule is paused; enable it to resume automatic recording.'**
  String get v4RecurringPreviewPausedHint;

  /// No description provided for @v4RecurringPreviewDueToday.
  ///
  /// In en, this message translates to:
  /// **'Today · Generates on save'**
  String get v4RecurringPreviewDueToday;

  /// No description provided for @v4RecurringPreviewPendingCatchUp.
  ///
  /// In en, this message translates to:
  /// **'Overdue · Generates on save'**
  String get v4RecurringPreviewPendingCatchUp;

  /// No description provided for @v4RecurringPreviewTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get v4RecurringPreviewTomorrow;

  /// No description provided for @v4RecurringPreviewInDays.
  ///
  /// In en, this message translates to:
  /// **'in {days}d'**
  String v4RecurringPreviewInDays(int days);

  /// No description provided for @v4RecurringPreviewMonthEndTag.
  ///
  /// In en, this message translates to:
  /// **'{when} · Month-end'**
  String v4RecurringPreviewMonthEndTag(String when);

  /// No description provided for @v4RecurringPreviewPreservedNote.
  ///
  /// In en, this message translates to:
  /// **'Progress ({date}) is preserved; editing amount or note will not duplicate the current period.'**
  String v4RecurringPreviewPreservedNote(String date);

  /// No description provided for @v4RecurringPreviewMonthEndNote.
  ///
  /// In en, this message translates to:
  /// **'Month-end alignment: shorter months record on their last day, then resume on day {day}.'**
  String v4RecurringPreviewMonthEndNote(int day);

  /// No description provided for @v4RecurringAccountHiddenBadge.
  ///
  /// In en, this message translates to:
  /// **'(Hidden)'**
  String get v4RecurringAccountHiddenBadge;

  /// No description provided for @v4RecurringAmountExpense.
  ///
  /// In en, this message translates to:
  /// **'Per expense'**
  String get v4RecurringAmountExpense;

  /// No description provided for @v4RecurringAmountIncome.
  ///
  /// In en, this message translates to:
  /// **'Per income'**
  String get v4RecurringAmountIncome;

  /// No description provided for @v4RecurringAmountTransfer.
  ///
  /// In en, this message translates to:
  /// **'Per transfer'**
  String get v4RecurringAmountTransfer;

  /// No description provided for @v4RecurringAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Auto-recording'**
  String get v4RecurringAutomatic;

  /// No description provided for @v4RecurringNextCaption.
  ///
  /// In en, this message translates to:
  /// **'Next bill · {when}'**
  String v4RecurringNextCaption(String when);

  /// No description provided for @v4RecurringUsageSummary.
  ///
  /// In en, this message translates to:
  /// **'Due bills are recorded when you open or return to the app. Tap a rule to edit its schedule.'**
  String get v4RecurringUsageSummary;

  /// No description provided for @fullDataExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export all data'**
  String get fullDataExportTitle;

  /// No description provided for @fullDataExportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'All ledgers, image attachments, and settings · ZIP'**
  String get fullDataExportSubtitle;

  /// No description provided for @fullDataExportDescription.
  ///
  /// In en, this message translates to:
  /// **'Package all ledgers on this device into one ZIP. Open it to browse CSV records and image attachments by ledger name.'**
  String get fullDataExportDescription;

  /// No description provided for @fullDataExportLedgers.
  ///
  /// In en, this message translates to:
  /// **'All ledgers and records'**
  String get fullDataExportLedgers;

  /// No description provided for @fullDataExportAttachments.
  ///
  /// In en, this message translates to:
  /// **'Image attachments'**
  String get fullDataExportAttachments;

  /// No description provided for @fullDataExportConfiguration.
  ///
  /// In en, this message translates to:
  /// **'Accounts, categories, tags, and other settings'**
  String get fullDataExportConfiguration;

  /// No description provided for @fullDataExportPrivacy.
  ///
  /// In en, this message translates to:
  /// **'The ZIP contains personal bookkeeping data. Keep it somewhere safe.'**
  String get fullDataExportPrivacy;

  /// No description provided for @fullDataExportGenerate.
  ///
  /// In en, this message translates to:
  /// **'Generate ZIP'**
  String get fullDataExportGenerate;

  /// No description provided for @fullDataExportGenerating.
  ///
  /// In en, this message translates to:
  /// **'Generating ZIP…'**
  String get fullDataExportGenerating;

  /// No description provided for @fullDataExportReady.
  ///
  /// In en, this message translates to:
  /// **'ZIP ready · {ledgers, plural, one{1 ledger} other{{ledgers} ledgers}} · {attachments, plural, one{1 image file} other{{attachments} image files}}'**
  String fullDataExportReady(int ledgers, int attachments);

  /// No description provided for @fullDataExportMissing.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{One file is unavailable.} other{{count} files are unavailable.}} See missing_files.csv for details.'**
  String fullDataExportMissing(int count);

  /// No description provided for @fullDataExportShare.
  ///
  /// In en, this message translates to:
  /// **'Save or share ZIP'**
  String get fullDataExportShare;

  /// No description provided for @fullDataExportAgain.
  ///
  /// In en, this message translates to:
  /// **'Generate again'**
  String get fullDataExportAgain;

  /// No description provided for @fullDataExportError.
  ///
  /// In en, this message translates to:
  /// **'Could not generate the ZIP. Check available storage and try again.'**
  String get fullDataExportError;

  /// No description provided for @fullDataExportShareError.
  ///
  /// In en, this message translates to:
  /// **'Could not open the share sheet. Try again.'**
  String get fullDataExportShareError;

  /// No description provided for @transactionMoveAction.
  ///
  /// In en, this message translates to:
  /// **'Move to ledger'**
  String get transactionMoveAction;

  /// No description provided for @transactionMoveChooseLedger.
  ///
  /// In en, this message translates to:
  /// **'Choose a destination ledger'**
  String get transactionMoveChooseLedger;

  /// No description provided for @transactionMoveNoTarget.
  ///
  /// In en, this message translates to:
  /// **'Choose another personal ledger with the same base currency.'**
  String get transactionMoveNoTarget;

  /// No description provided for @transactionMoveConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm move'**
  String get transactionMoveConfirmTitle;

  /// No description provided for @transactionMoveConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Move one transaction from “{source}” to “{target}”.} other{Move {count} transactions from “{source}” to “{target}”.}}'**
  String transactionMoveConfirmMessage(int count, String source, String target);

  /// No description provided for @transactionMoveCommit.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get transactionMoveCommit;

  /// No description provided for @transactionMoveWorking.
  ///
  /// In en, this message translates to:
  /// **'Moving transactions'**
  String get transactionMoveWorking;

  /// No description provided for @transactionMoveDone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Moved one transaction} other{Moved {count} transactions}}'**
  String transactionMoveDone(int count);

  /// No description provided for @transactionMoveChanged.
  ///
  /// In en, this message translates to:
  /// **'The ledger or selected transactions changed. Refresh and select again.'**
  String get transactionMoveChanged;

  /// No description provided for @transactionMoveUnsynced.
  ///
  /// In en, this message translates to:
  /// **'Sync both ledgers and their attachments before moving.'**
  String get transactionMoveUnsynced;

  /// No description provided for @transactionMovePending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for cloud confirmation. The app will retry when it reconnects.'**
  String get transactionMovePending;

  /// No description provided for @transactionMoveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not move the transactions. Check your connection and try again.'**
  String get transactionMoveFailed;

  /// No description provided for @cloudRecurringOwner.
  ///
  /// In en, this message translates to:
  /// **'Posted by Cloud'**
  String get cloudRecurringOwner;

  /// No description provided for @cloudRecurringPausedService.
  ///
  /// In en, this message translates to:
  /// **'Automatic posting is disabled on this server.'**
  String get cloudRecurringPausedService;

  /// No description provided for @cloudRecurringPending.
  ///
  /// In en, this message translates to:
  /// **'Local recurring bills'**
  String get cloudRecurringPending;

  /// No description provided for @cloudRecurringWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for sync'**
  String get cloudRecurringWaiting;

  /// No description provided for @cloudRecurringReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get cloudRecurringReview;

  /// No description provided for @cloudRecurringSimilar.
  ///
  /// In en, this message translates to:
  /// **'A similar Cloud rule exists. Link it or keep both.'**
  String get cloudRecurringSimilar;

  /// No description provided for @cloudRecurringInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check the linked category, account and schedule.'**
  String get cloudRecurringInvalid;

  /// No description provided for @cloudRecurringAdopt.
  ///
  /// In en, this message translates to:
  /// **'Transfer to Cloud'**
  String get cloudRecurringAdopt;

  /// No description provided for @cloudRecurringCreateSeparate.
  ///
  /// In en, this message translates to:
  /// **'Create a separate Cloud rule'**
  String get cloudRecurringCreateSeparate;

  /// No description provided for @cloudRecurringLink.
  ///
  /// In en, this message translates to:
  /// **'Select the matching Cloud rule, or create a separate one.'**
  String get cloudRecurringLink;

  /// No description provided for @cloudRecurringConflict.
  ///
  /// In en, this message translates to:
  /// **'This rule has changed or is being posted. Review the latest version.'**
  String get cloudRecurringConflict;

  /// No description provided for @cloudRecurringUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Cannot load recurring rules for this ledger. Sync the ledger and check that the server supports recurring rules.'**
  String get cloudRecurringUpgrade;

  /// No description provided for @cloudRecurringCached.
  ///
  /// In en, this message translates to:
  /// **'Offline · Showing cached rules. Cloud continues using the last confirmed schedule.'**
  String get cloudRecurringCached;

  /// No description provided for @cloudRecurringDraft.
  ///
  /// In en, this message translates to:
  /// **'Local draft awaiting submission'**
  String get cloudRecurringDraft;

  /// No description provided for @cloudRecurringSaveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get cloudRecurringSaveDraft;

  /// No description provided for @cloudRecurringName.
  ///
  /// In en, this message translates to:
  /// **'Rule name'**
  String get cloudRecurringName;

  /// No description provided for @cloudRecurringZone.
  ///
  /// In en, this message translates to:
  /// **'Rule time zone'**
  String get cloudRecurringZone;

  /// No description provided for @cloudRecurringConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm the posting dates to save this rule to Cloud.'**
  String get cloudRecurringConfirm;

  /// No description provided for @cloudRecurringDistinct.
  ///
  /// In en, this message translates to:
  /// **'Confirm this is a separate recurring bill'**
  String get cloudRecurringDistinct;

  /// No description provided for @cloudRecurringConflictDraft.
  ///
  /// In en, this message translates to:
  /// **'Edit the latest rule'**
  String get cloudRecurringConflictDraft;

  /// No description provided for @cloudRecurringManualReview.
  ///
  /// In en, this message translates to:
  /// **'This local copy has edits or attachments. Review both entries before removing the duplicate.'**
  String get cloudRecurringManualReview;

  /// No description provided for @cloudRecurringDeletedHistory.
  ///
  /// In en, this message translates to:
  /// **'A cloud transaction was deleted in the following history. Confirm to remove its local copy as well.'**
  String get cloudRecurringDeletedHistory;

  /// No description provided for @cloudRecurringKeepCloud.
  ///
  /// In en, this message translates to:
  /// **'These periods already have a transaction. Keep the confirmed one and remove its unsubmitted local copy.'**
  String get cloudRecurringKeepCloud;

  /// No description provided for @cloudRecurringDraftChanges.
  ///
  /// In en, this message translates to:
  /// **'Changes in your draft'**
  String get cloudRecurringDraftChanges;

  /// No description provided for @cloudRecurringWeekDay.
  ///
  /// In en, this message translates to:
  /// **'Day of week'**
  String get cloudRecurringWeekDay;

  /// No description provided for @cloudRecurringYearMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get cloudRecurringYearMonth;

  /// No description provided for @cloudRecurringSyncFirst.
  ///
  /// In en, this message translates to:
  /// **'Sync this ledger before transferring its rules.'**
  String get cloudRecurringSyncFirst;

  /// No description provided for @aiChatNavigation.
  ///
  /// In en, this message translates to:
  /// **'Conversation options'**
  String get aiChatNavigation;

  /// No description provided for @aiChatNew.
  ///
  /// In en, this message translates to:
  /// **'New conversation'**
  String get aiChatNew;

  /// No description provided for @aiChatHistory.
  ///
  /// In en, this message translates to:
  /// **'Past conversations'**
  String get aiChatHistory;

  /// No description provided for @aiChatNoHistory.
  ///
  /// In en, this message translates to:
  /// **'No earlier conversations in this ledger yet.'**
  String get aiChatNoHistory;

  /// No description provided for @aiChatPermissionsDepth.
  ///
  /// In en, this message translates to:
  /// **'Permissions and execution depth'**
  String get aiChatPermissionsDepth;

  /// No description provided for @aiChatClearCurrent.
  ///
  /// In en, this message translates to:
  /// **'Clear this conversation'**
  String get aiChatClearCurrent;

  /// No description provided for @aiChatAnswerActions.
  ///
  /// In en, this message translates to:
  /// **'Answer options'**
  String get aiChatAnswerActions;

  /// No description provided for @aiChatCopyAnswer.
  ///
  /// In en, this message translates to:
  /// **'Copy answer'**
  String get aiChatCopyAnswer;

  /// No description provided for @aiChatAskAgain.
  ///
  /// In en, this message translates to:
  /// **'Ask again'**
  String get aiChatAskAgain;

  /// No description provided for @aiChatRepeatQuery.
  ///
  /// In en, this message translates to:
  /// **'Run with the same filters'**
  String get aiChatRepeatQuery;

  /// No description provided for @aiChatCheckedCount.
  ///
  /// In en, this message translates to:
  /// **'Checked {count} ledger queries'**
  String aiChatCheckedCount(int count);

  /// No description provided for @aiChatQueryProcess.
  ///
  /// In en, this message translates to:
  /// **'Execution details'**
  String get aiChatQueryProcess;

  /// No description provided for @aiChatWriteAccess.
  ///
  /// In en, this message translates to:
  /// **'Bookkeeping permission'**
  String get aiChatWriteAccess;

  /// No description provided for @aiChatWriteQuestion.
  ///
  /// In en, this message translates to:
  /// **'Save this entry to your ledger?'**
  String get aiChatWriteQuestion;

  /// No description provided for @aiChatConfirmWrite.
  ///
  /// In en, this message translates to:
  /// **'Confirm entry'**
  String get aiChatConfirmWrite;

  /// No description provided for @aiChatWriteCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled. No entry was saved.'**
  String get aiChatWriteCancelled;

  /// No description provided for @aiChatInterrupted.
  ///
  /// In en, this message translates to:
  /// **'Answer interrupted'**
  String get aiChatInterrupted;

  /// No description provided for @aiChatStopped.
  ///
  /// In en, this message translates to:
  /// **'Answer stopped'**
  String get aiChatStopped;

  /// No description provided for @aiChatHiddenMessage.
  ///
  /// In en, this message translates to:
  /// **'Message hidden in privacy mode'**
  String get aiChatHiddenMessage;

  /// No description provided for @aiChatReceiptView.
  ///
  /// In en, this message translates to:
  /// **'View this entry'**
  String get aiChatReceiptView;

  /// No description provided for @aiChatReplyDetails.
  ///
  /// In en, this message translates to:
  /// **'Read the full answer'**
  String get aiChatReplyDetails;

  /// No description provided for @agentAnswerIncomeExpense.
  ///
  /// In en, this message translates to:
  /// **'Income and expenses'**
  String get agentAnswerIncomeExpense;

  /// No description provided for @agentAnswerMonthBalance.
  ///
  /// In en, this message translates to:
  /// **'{month} balance'**
  String agentAnswerMonthBalance(String month);

  /// No description provided for @agentAnswerAccountBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Spending by account'**
  String get agentAnswerAccountBreakdown;

  /// No description provided for @agentAnswerLowerExpense.
  ///
  /// In en, this message translates to:
  /// **'Spent less than the previous period'**
  String get agentAnswerLowerExpense;

  /// No description provided for @agentAnswerHigherExpense.
  ///
  /// In en, this message translates to:
  /// **'Spent more than the previous period'**
  String get agentAnswerHigherExpense;

  /// No description provided for @agentAnswerEqualExpense.
  ///
  /// In en, this message translates to:
  /// **'Spending matched the previous period'**
  String get agentAnswerEqualExpense;

  /// No description provided for @agentAnswerUnassignedAccount.
  ///
  /// In en, this message translates to:
  /// **'No account assigned'**
  String get agentAnswerUnassignedAccount;

  /// No description provided for @agentAnswerTransferNote.
  ///
  /// In en, this message translates to:
  /// **'{count} internal transfers excluded from income and expenses.'**
  String agentAnswerTransferNote(int count);

  /// No description provided for @agentAnswerFrozenBill.
  ///
  /// In en, this message translates to:
  /// **'Bill at the time of the answer'**
  String get agentAnswerFrozenBill;

  /// No description provided for @agentAnswerCurrentBill.
  ///
  /// In en, this message translates to:
  /// **'View current bill'**
  String get agentAnswerCurrentBill;

  /// No description provided for @agentAnswerBillChanged.
  ///
  /// In en, this message translates to:
  /// **'The bill has changed since this answer.'**
  String get agentAnswerBillChanged;

  /// No description provided for @agentAnswerBillGone.
  ///
  /// In en, this message translates to:
  /// **'The original bill is no longer in this ledger. Its recorded values are shown here.'**
  String get agentAnswerBillGone;

  /// No description provided for @agentAnswerCurrentAmount.
  ///
  /// In en, this message translates to:
  /// **'Current amount'**
  String get agentAnswerCurrentAmount;

  /// No description provided for @agentAnswerCurrentAccount.
  ///
  /// In en, this message translates to:
  /// **'Current account'**
  String get agentAnswerCurrentAccount;

  /// No description provided for @agentAnswerLegacyEvidence.
  ///
  /// In en, this message translates to:
  /// **'This older answer saved its filters only. You can use them to look up the current bills.'**
  String get agentAnswerLegacyEvidence;

  /// No description provided for @agentAnswerLookupCurrent.
  ///
  /// In en, this message translates to:
  /// **'Look up current bills'**
  String get agentAnswerLookupCurrent;

  /// No description provided for @agentAnswerCurrentResults.
  ///
  /// In en, this message translates to:
  /// **'Current bills matching the original filters'**
  String get agentAnswerCurrentResults;

  /// No description provided for @agentAnswerSnapshotUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The saved evidence could not be read.'**
  String get agentAnswerSnapshotUnavailable;

  /// No description provided for @aiChatStartTitle.
  ///
  /// In en, this message translates to:
  /// **'What would you like to explore?'**
  String get aiChatStartTitle;

  /// No description provided for @aiChatStartExpense.
  ///
  /// In en, this message translates to:
  /// **'Spending this period'**
  String get aiChatStartExpense;

  /// No description provided for @aiChatStartExpenseCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 expense} other{{count} expenses}}'**
  String aiChatStartExpenseCount(int count);

  /// No description provided for @aiChatStartTrend.
  ///
  /// In en, this message translates to:
  /// **'Spending trend'**
  String get aiChatStartTrend;

  /// No description provided for @aiChatStartReview.
  ///
  /// In en, this message translates to:
  /// **'Review this period'**
  String get aiChatStartReview;

  /// No description provided for @aiChatStartReviewPrompt.
  ///
  /// In en, this message translates to:
  /// **'Review the income and spending in this ledger from {start} through {end}.'**
  String aiChatStartReviewPrompt(String start, String end);

  /// No description provided for @aiChatStartTopics.
  ///
  /// In en, this message translates to:
  /// **'You could also ask'**
  String get aiChatStartTopics;

  /// No description provided for @aiChatStartFood.
  ///
  /// In en, this message translates to:
  /// **'Which accounts paid for dining?'**
  String get aiChatStartFood;

  /// No description provided for @aiChatStartFoodPrompt.
  ///
  /// In en, this message translates to:
  /// **'Which accounts paid for dining in this ledger from {start} through {end}, and how much did each spend?'**
  String aiChatStartFoodPrompt(String start, String end);

  /// No description provided for @aiChatStartCompare.
  ///
  /// In en, this message translates to:
  /// **'How did spending change from the previous period?'**
  String get aiChatStartCompare;

  /// No description provided for @aiChatStartComparePrompt.
  ///
  /// In en, this message translates to:
  /// **'Compare spending in this ledger from {start} through {end} with the corresponding dates in the previous period.'**
  String aiChatStartComparePrompt(String start, String end);

  /// No description provided for @aiChatStartShopping.
  ///
  /// In en, this message translates to:
  /// **'How much went to shopping?'**
  String get aiChatStartShopping;

  /// No description provided for @aiChatStartShoppingPrompt.
  ///
  /// In en, this message translates to:
  /// **'How much did this ledger spend on shopping from {start} through {end}?'**
  String aiChatStartShoppingPrompt(String start, String end);

  /// No description provided for @aiChatStartRecord.
  ///
  /// In en, this message translates to:
  /// **'Record a lunch expense'**
  String get aiChatStartRecord;

  /// No description provided for @aiChatStartRecordDraft.
  ///
  /// In en, this message translates to:
  /// **'Record a lunch expense of '**
  String get aiChatStartRecordDraft;

  /// No description provided for @aiChatStartNoBills.
  ///
  /// In en, this message translates to:
  /// **'Start with your first transaction'**
  String get aiChatStartNoBills;

  /// No description provided for @aiChatStartNoBillsDetail.
  ///
  /// In en, this message translates to:
  /// **'This ledger has no transactions yet. Enter an amount and what it was for to record your first expense.'**
  String get aiChatStartNoBillsDetail;

  /// No description provided for @aiChatStartNoModel.
  ///
  /// In en, this message translates to:
  /// **'Select a text model first'**
  String get aiChatStartNoModel;

  /// No description provided for @aiChatStartNoModelDetail.
  ///
  /// In en, this message translates to:
  /// **'Connect a text service so the assistant can understand your questions and use ledger tools.'**
  String get aiChatStartNoModelDetail;

  /// No description provided for @aiChatStartModelSettings.
  ///
  /// In en, this message translates to:
  /// **'Go to AI service settings'**
  String get aiChatStartModelSettings;

  /// No description provided for @aiChatStartLoadError.
  ///
  /// In en, this message translates to:
  /// **'The ledger overview could not load'**
  String get aiChatStartLoadError;

  /// No description provided for @aiChatStartLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading your ledger…'**
  String get aiChatStartLoading;

  /// No description provided for @aiChatStartQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get aiChatStartQuickActions;

  /// No description provided for @aiChatComposerHint.
  ///
  /// In en, this message translates to:
  /// **'Ask about your ledger…'**
  String get aiChatComposerHint;

  /// No description provided for @aiChatRetryAnswer.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get aiChatRetryAnswer;

  /// No description provided for @aiChatPreviousPeriod.
  ///
  /// In en, this message translates to:
  /// **'What about last month?'**
  String get aiChatPreviousPeriod;

  /// No description provided for @aiChatDiningAccounts.
  ///
  /// In en, this message translates to:
  /// **'Dining by account'**
  String get aiChatDiningAccounts;

  /// No description provided for @agentAnswerSnapshotLimit.
  ///
  /// In en, this message translates to:
  /// **'Saved the latest {saved} of {total} matching bills at the time of the answer.'**
  String agentAnswerSnapshotLimit(int saved, int total);

  /// No description provided for @aiChatComposerUnconfigured.
  ///
  /// In en, this message translates to:
  /// **'Set up a text model to ask…'**
  String get aiChatComposerUnconfigured;

  /// No description provided for @aiChatAssistantName.
  ///
  /// In en, this message translates to:
  /// **'AI Assistant'**
  String get aiChatAssistantName;

  /// No description provided for @skinCollectionCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1-skin collection} other{{count}-skin collection}}'**
  String skinCollectionCount(int count);

  /// No description provided for @skinOwnedCollectionCount.
  ///
  /// In en, this message translates to:
  /// **'Owned · {count, plural, one{1 skin} other{{count} skins}}'**
  String skinOwnedCollectionCount(int count);

  /// No description provided for @skinUnlockPack.
  ///
  /// In en, this message translates to:
  /// **'Unlock {count, plural, one{1 skin} other{{count} skins}} · {price}'**
  String skinUnlockPack(int count, String price);

  /// No description provided for @skinRestoreOwned.
  ///
  /// In en, this message translates to:
  /// **'Purchases restored for {names}.'**
  String skinRestoreOwned(String names);

  /// No description provided for @skinRestoreMissingPack.
  ///
  /// In en, this message translates to:
  /// **'No purchase was found for {name}. Check with the Apple Account used to buy it.'**
  String skinRestoreMissingPack(String name);

  /// No description provided for @skinRedeemDetails.
  ///
  /// In en, this message translates to:
  /// **'Enter an offer code in the App Store sheet to unlock the collection it covers.'**
  String get skinRedeemDetails;

  /// No description provided for @skinPreviewExpand.
  ///
  /// In en, this message translates to:
  /// **'Full-screen preview'**
  String get skinPreviewExpand;

  /// No description provided for @skinPreviewLedger.
  ///
  /// In en, this message translates to:
  /// **'Sample ledger'**
  String get skinPreviewLedger;

  /// No description provided for @skinPreviewLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get skinPreviewLight;

  /// No description provided for @skinPreviewDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get skinPreviewDark;

  /// No description provided for @skinPreviewLunch.
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get skinPreviewLunch;

  /// No description provided for @skinPreviewMetro.
  ///
  /// In en, this message translates to:
  /// **'Subway'**
  String get skinPreviewMetro;

  /// No description provided for @skinPreviewCoffee.
  ///
  /// In en, this message translates to:
  /// **'Coffee'**
  String get skinPreviewCoffee;

  /// No description provided for @skinPreviewIncome.
  ///
  /// In en, this message translates to:
  /// **'Freelance income'**
  String get skinPreviewIncome;

  /// No description provided for @cloudVersionRecommendCloudTitle.
  ///
  /// In en, this message translates to:
  /// **'Upgrade BeeCount Cloud'**
  String get cloudVersionRecommendCloudTitle;

  /// No description provided for @cloudVersionRequireCloudTitle.
  ///
  /// In en, this message translates to:
  /// **'BeeCount Cloud Upgrade Required'**
  String get cloudVersionRequireCloudTitle;

  /// No description provided for @cloudVersionRecommendAppTitle.
  ///
  /// In en, this message translates to:
  /// **'Update BeeCount App'**
  String get cloudVersionRecommendAppTitle;

  /// No description provided for @cloudVersionRequireAppTitle.
  ///
  /// In en, this message translates to:
  /// **'BeeCount App Update Required'**
  String get cloudVersionRequireAppTitle;

  /// No description provided for @cloudVersionHomePauseCloudTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync Paused · Upgrade Cloud'**
  String get cloudVersionHomePauseCloudTitle;

  /// No description provided for @cloudVersionHomePauseAppTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync Paused · Update App'**
  String get cloudVersionHomePauseAppTitle;

  /// No description provided for @cloudVersionRecommendCloudDesc.
  ///
  /// In en, this message translates to:
  /// **'Your Cloud server is below the recommended v{target}+ for this App. Some new features or sync improvements may not work as expected.'**
  String cloudVersionRecommendCloudDesc(String target);

  /// No description provided for @cloudVersionRequireCloudDesc.
  ///
  /// In en, this message translates to:
  /// **'Your Cloud server is below the minimum required v{target}+. Cloud sync is paused to avoid sync errors, while local bookkeeping continues normally.'**
  String cloudVersionRequireCloudDesc(String target);

  /// No description provided for @cloudVersionRecommendAppDesc.
  ///
  /// In en, this message translates to:
  /// **'Your Cloud server is running a newer version. Update BeeCount App to v{target}+ for the best matched experience.'**
  String cloudVersionRecommendAppDesc(String target);

  /// No description provided for @cloudVersionRequireAppDesc.
  ///
  /// In en, this message translates to:
  /// **'Cloud v{server} requires BeeCount App v{target}+. Cloud sync is paused while local bookkeeping continues normally.'**
  String cloudVersionRequireAppDesc(String server, String target);

  /// No description provided for @cloudVersionHomeRecommendCloudDesc.
  ///
  /// In en, this message translates to:
  /// **'Connected to Cloud v{server}. Upgrade to v{target}+ to match this App version.'**
  String cloudVersionHomeRecommendCloudDesc(String server, String target);

  /// No description provided for @cloudVersionHomePauseCloudDesc.
  ///
  /// In en, this message translates to:
  /// **'Cloud v{server} is below minimum v{target}. Local bookkeeping still works and will sync after upgrading.'**
  String cloudVersionHomePauseCloudDesc(String server, String target);

  /// No description provided for @cloudVersionHomeRecommendAppDesc.
  ///
  /// In en, this message translates to:
  /// **'Cloud is now v{server}. Update BeeCount App to v{target}+ to stay matched.'**
  String cloudVersionHomeRecommendAppDesc(String server, String target);

  /// No description provided for @cloudVersionHomePauseAppDesc.
  ///
  /// In en, this message translates to:
  /// **'Cloud v{server} requires App v{target}+. Local bookkeeping still works and will resume after updating.'**
  String cloudVersionHomePauseAppDesc(String server, String target);

  /// No description provided for @cloudVersionChipMinCloud.
  ///
  /// In en, this message translates to:
  /// **'Min Cloud v{version}+'**
  String cloudVersionChipMinCloud(String version);

  /// No description provided for @cloudVersionChipRecCloud.
  ///
  /// In en, this message translates to:
  /// **'Rec Cloud v{version}+'**
  String cloudVersionChipRecCloud(String version);

  /// No description provided for @cloudVersionChipMinApp.
  ///
  /// In en, this message translates to:
  /// **'Min App v{version}+'**
  String cloudVersionChipMinApp(String version);

  /// No description provided for @cloudVersionChipRecApp.
  ///
  /// In en, this message translates to:
  /// **'Rec App v{version}+'**
  String cloudVersionChipRecApp(String version);

  /// No description provided for @cloudVersionRecheckAction.
  ///
  /// In en, this message translates to:
  /// **'Re-check'**
  String get cloudVersionRecheckAction;

  /// No description provided for @cloudVersionUpgradeGuideAction.
  ///
  /// In en, this message translates to:
  /// **'Upgrade guide'**
  String get cloudVersionUpgradeGuideAction;

  /// No description provided for @cloudVersionGoUpdateAction.
  ///
  /// In en, this message translates to:
  /// **'Update app'**
  String get cloudVersionGoUpdateAction;

  /// No description provided for @cloudVersionViewAction.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get cloudVersionViewAction;

  /// No description provided for @cloudVersionDismissAction.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get cloudVersionDismissAction;

  /// No description provided for @cloudVersionUseOfflineAction.
  ///
  /// In en, this message translates to:
  /// **'Use offline'**
  String get cloudVersionUseOfflineAction;

  /// No description provided for @cloudVersionBadgeRecommend.
  ///
  /// In en, this message translates to:
  /// **'Upgrade advised'**
  String get cloudVersionBadgeRecommend;

  /// No description provided for @cloudVersionBadgeOutdated.
  ///
  /// In en, this message translates to:
  /// **'Outdated'**
  String get cloudVersionBadgeOutdated;

  /// No description provided for @cloudVersionBadgeUpdateApp.
  ///
  /// In en, this message translates to:
  /// **'Update app'**
  String get cloudVersionBadgeUpdateApp;

  /// No description provided for @cloudVersionSyncPausedCloud.
  ///
  /// In en, this message translates to:
  /// **'Sync paused · Upgrade Cloud'**
  String get cloudVersionSyncPausedCloud;

  /// No description provided for @cloudVersionSyncPausedApp.
  ///
  /// In en, this message translates to:
  /// **'Sync paused · Update App'**
  String get cloudVersionSyncPausedApp;

  /// No description provided for @cloudVersionMatchedShort.
  ///
  /// In en, this message translates to:
  /// **'Matched'**
  String get cloudVersionMatchedShort;

  /// No description provided for @cloudVersionRecheckMatched.
  ///
  /// In en, this message translates to:
  /// **'Connected to Cloud v{version}, versions matched'**
  String cloudVersionRecheckMatched(String version);

  /// No description provided for @cloudVersionRecheckStillMismatch.
  ///
  /// In en, this message translates to:
  /// **'Versions still mismatch. Please upgrade and try again.'**
  String get cloudVersionRecheckStillMismatch;

  /// No description provided for @cloudVersionRecheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to reach server. Check your network and try again.'**
  String get cloudVersionRecheckFailed;

  /// No description provided for @cloudTestSuccessVersionMatched.
  ///
  /// In en, this message translates to:
  /// **'Connected · BeeCount Cloud v{version} (matched with current App)'**
  String cloudTestSuccessVersionMatched(String version);

  /// No description provided for @cloudTestVersionRecommendCloud.
  ///
  /// In en, this message translates to:
  /// **'Connected to BeeCount Cloud v{version}, below recommended v{target}. Upgrading the server is advised, though you can still save and use it.'**
  String cloudTestVersionRecommendCloud(String version, String target);

  /// No description provided for @cloudTestVersionRequireCloud.
  ///
  /// In en, this message translates to:
  /// **'Reached BeeCount Cloud v{version}, below minimum required v{target}. Please upgrade the server before syncing.'**
  String cloudTestVersionRequireCloud(String version, String target);

  /// No description provided for @cloudTestVersionRecommendApp.
  ///
  /// In en, this message translates to:
  /// **'Connected to BeeCount Cloud v{version}. This server recommends BeeCount App v{target}+.'**
  String cloudTestVersionRecommendApp(String version, String target);

  /// No description provided for @cloudTestVersionRequireApp.
  ///
  /// In en, this message translates to:
  /// **'Reached BeeCount Cloud v{version}, which requires BeeCount App v{target}+. Please update the app before syncing.'**
  String cloudTestVersionRequireApp(String version, String target);

  /// No description provided for @accountsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Track your assets & liabilities'**
  String get accountsEmptyTitle;

  /// No description provided for @accountsEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Add your everyday accounts to see net worth, balance trends, and multi-currency breakdown.'**
  String get accountsEmptyDescription;

  /// No description provided for @accountsEmptyAction.
  ///
  /// In en, this message translates to:
  /// **'Add your first account'**
  String get accountsEmptyAction;

  /// No description provided for @headerSkinGroupCommunity.
  ///
  /// In en, this message translates to:
  /// **'Community Collection'**
  String get headerSkinGroupCommunity;

  /// No description provided for @headerSkinCommunityWoodblockLamp.
  ///
  /// In en, this message translates to:
  /// **'Celadon Lamp'**
  String get headerSkinCommunityWoodblockLamp;

  /// No description provided for @headerSkinCommunityHoneyJar.
  ///
  /// In en, this message translates to:
  /// **'Sunlit Honey'**
  String get headerSkinCommunityHoneyJar;

  /// No description provided for @headerSkinCommunityStarlitHive.
  ///
  /// In en, this message translates to:
  /// **'Starlit Pavilion'**
  String get headerSkinCommunityStarlitHive;

  /// No description provided for @githubCommunityTitle.
  ///
  /// In en, this message translates to:
  /// **'GitHub Community'**
  String get githubCommunityTitle;

  /// No description provided for @githubRateLimitUpdateHint.
  ///
  /// In en, this message translates to:
  /// **'Anonymous GitHub API requests hit the 60/hr rate limit. Add a read-only GitHub token to raise it to 5,000/hr.'**
  String get githubRateLimitUpdateHint;

  /// No description provided for @githubConfigureTokenAction.
  ///
  /// In en, this message translates to:
  /// **'Set Token'**
  String get githubConfigureTokenAction;

  /// No description provided for @githubAboutEntrySubtitleWithUpdate.
  ///
  /// In en, this message translates to:
  /// **'Add a read-only token to lift update rate limits and unlock honors'**
  String get githubAboutEntrySubtitleWithUpdate;

  /// No description provided for @githubAboutEntrySubtitleCommunityOnly.
  ///
  /// In en, this message translates to:
  /// **'Link a read-only token to view ecosystem contributions & honors'**
  String get githubAboutEntrySubtitleCommunityOnly;

  /// No description provided for @githubAboutEntryExpired.
  ///
  /// In en, this message translates to:
  /// **'Token expired — tap to update'**
  String get githubAboutEntryExpired;

  /// No description provided for @githubUpdateBoostedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'GitHub Token active (5,000 req/hr)'**
  String get githubUpdateBoostedSubtitle;

  /// No description provided for @githubTokenSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Personal Access Token (PAT)'**
  String get githubTokenSetupTitle;

  /// No description provided for @githubTokenExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Token Expired'**
  String get githubTokenExpiredTitle;

  /// No description provided for @githubTokenExpiredTag.
  ///
  /// In en, this message translates to:
  /// **'Needs update'**
  String get githubTokenExpiredTag;

  /// No description provided for @githubQuotaAnonTag.
  ///
  /// In en, this message translates to:
  /// **'Anon 60/h'**
  String get githubQuotaAnonTag;

  /// No description provided for @githubTokenSetupDescWithUpdate.
  ///
  /// In en, this message translates to:
  /// **'Enter a zero-scope (public read-only) GitHub token to avoid 403 update rate limits and verify your contributions & donations across all BeeCount repos.'**
  String get githubTokenSetupDescWithUpdate;

  /// No description provided for @githubTokenSetupDescCommunityOnly.
  ///
  /// In en, this message translates to:
  /// **'Enter a zero-scope (public read-only) GitHub token to verify your contributions across BeeCount repositories and unlock community honors.'**
  String get githubTokenSetupDescCommunityOnly;

  /// No description provided for @githubTokenExpiredDesc.
  ///
  /// In en, this message translates to:
  /// **'The saved token {token} has expired or been revoked. Replace or clear it below.'**
  String githubTokenExpiredDesc(String token);

  /// No description provided for @githubTokenInputLabel.
  ///
  /// In en, this message translates to:
  /// **'GitHub Personal Access Token'**
  String get githubTokenInputLabel;

  /// No description provided for @githubTokenVerifyAndSave.
  ///
  /// In en, this message translates to:
  /// **'Verify & Save'**
  String get githubTokenVerifyAndSave;

  /// No description provided for @githubTokenVerifying.
  ///
  /// In en, this message translates to:
  /// **'Verifying...'**
  String get githubTokenVerifying;

  /// No description provided for @githubTokenVerifySuccess.
  ///
  /// In en, this message translates to:
  /// **'GitHub account verified'**
  String get githubTokenVerifySuccess;

  /// No description provided for @githubTokenCreateAction.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get githubTokenCreateAction;

  /// No description provided for @githubTokenSecurityNote.
  ///
  /// In en, this message translates to:
  /// **'Read-only token with zero write scopes. Stored locally and synced with your account when BeeCount Cloud is enabled. Never exported or logged.'**
  String get githubTokenSecurityNote;

  /// No description provided for @githubTokenInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Invalid or expired token (HTTP 401/403). Please check and try again.'**
  String get githubTokenInvalidError;

  /// No description provided for @githubRateLimitedError.
  ///
  /// In en, this message translates to:
  /// **'GitHub API rate limit reached. Please try again later.'**
  String get githubRateLimitedError;

  /// No description provided for @githubNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Unable to reach GitHub. Please check your network and try again.'**
  String get githubNetworkError;

  /// No description provided for @githubRefreshAction.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get githubRefreshAction;

  /// No description provided for @githubRefreshSuccess.
  ///
  /// In en, this message translates to:
  /// **'Community stats & quota refreshed'**
  String get githubRefreshSuccess;

  /// No description provided for @githubBenefitsTitle.
  ///
  /// In en, this message translates to:
  /// **'What You Unlock'**
  String get githubBenefitsTitle;

  /// No description provided for @githubBenefitQuotaTitle.
  ///
  /// In en, this message translates to:
  /// **'Update check API quota'**
  String get githubBenefitQuotaTitle;

  /// No description provided for @githubBenefitReposTitle.
  ///
  /// In en, this message translates to:
  /// **'Core repo contributions'**
  String get githubBenefitReposTitle;

  /// No description provided for @githubBenefitReposValue.
  ///
  /// In en, this message translates to:
  /// **'3 core repos'**
  String get githubBenefitReposValue;

  /// No description provided for @githubBenefitDonationTitle.
  ///
  /// In en, this message translates to:
  /// **'Donation recognition'**
  String get githubBenefitDonationTitle;

  /// No description provided for @githubBenefitDonationValue.
  ///
  /// In en, this message translates to:
  /// **'Matched via supporters list'**
  String get githubBenefitDonationValue;

  /// No description provided for @githubBenefitRewardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Community honors & skins'**
  String get githubBenefitRewardsTitle;

  /// No description provided for @githubBenefitRewardsValue.
  ///
  /// In en, this message translates to:
  /// **'Halo · Skins · Poster seal'**
  String get githubBenefitRewardsValue;

  /// No description provided for @githubStarredMain.
  ///
  /// In en, this message translates to:
  /// **'Starred BeeCount'**
  String get githubStarredMain;

  /// No description provided for @githubNotStarredMain.
  ///
  /// In en, this message translates to:
  /// **'Not starred yet'**
  String get githubNotStarredMain;

  /// No description provided for @githubApiQuotaLabel.
  ///
  /// In en, this message translates to:
  /// **'API Rate Limit (resets hourly)'**
  String get githubApiQuotaLabel;

  /// No description provided for @githubContributionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Core Repository Contributions'**
  String get githubContributionsTitle;

  /// No description provided for @githubReposCoverage.
  ///
  /// In en, this message translates to:
  /// **'{active} / {total} repos'**
  String githubReposCoverage(int active, int total);

  /// No description provided for @githubStatCommits.
  ///
  /// In en, this message translates to:
  /// **'Commits'**
  String get githubStatCommits;

  /// No description provided for @githubStatMergedPrs.
  ///
  /// In en, this message translates to:
  /// **'Merged PRs'**
  String get githubStatMergedPrs;

  /// No description provided for @githubStatIssues.
  ///
  /// In en, this message translates to:
  /// **'Issues'**
  String get githubStatIssues;

  /// No description provided for @githubContributionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No commits, PRs, or issues found yet across the 3 core BeeCount repositories.'**
  String get githubContributionsEmpty;

  /// No description provided for @githubDonationTitle.
  ///
  /// In en, this message translates to:
  /// **'Project Support'**
  String get githubDonationTitle;

  /// No description provided for @githubDonationVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get githubDonationVerified;

  /// No description provided for @githubDonationThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you for supporting BeeCount — every contribution helps the project grow steadily.'**
  String get githubDonationThanks;

  /// No description provided for @githubMaintainerHonorNote.
  ///
  /// In en, this message translates to:
  /// **'Project maintainer privilege: full Hive Co-Creator honors and all community skins unlocked.'**
  String get githubMaintainerHonorNote;

  /// No description provided for @githubDonationNotFound.
  ///
  /// In en, this message translates to:
  /// **'@{login} was not found in the supporters list yet.'**
  String githubDonationNotFound(String login);

  /// No description provided for @githubDonationRegisterAction.
  ///
  /// In en, this message translates to:
  /// **'Donated? Register on GitHub'**
  String get githubDonationRegisterAction;

  /// No description provided for @githubRewardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Community Rewards'**
  String get githubRewardsTitle;

  /// No description provided for @githubRewardsOpenSkins.
  ///
  /// In en, this message translates to:
  /// **'View skins ({count})'**
  String githubRewardsOpenSkins(int count);

  /// No description provided for @githubRewardHaloTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile Avatar Halo & Badge'**
  String get githubRewardHaloTitle;

  /// No description provided for @githubRewardHaloDesc.
  ///
  /// In en, this message translates to:
  /// **'Display your honor ring and pill badge on the Mine screen'**
  String get githubRewardHaloDesc;

  /// No description provided for @githubRewardGreetingTitle.
  ///
  /// In en, this message translates to:
  /// **'Community Greeting Subtitle'**
  String get githubRewardGreetingTitle;

  /// No description provided for @githubRewardGreetingDesc.
  ///
  /// In en, this message translates to:
  /// **'Replace the default Mine slogan with a personal thank-you line'**
  String get githubRewardGreetingDesc;

  /// No description provided for @githubRewardPosterChopTitle.
  ///
  /// In en, this message translates to:
  /// **'Share Poster Ink Seal'**
  String get githubRewardPosterChopTitle;

  /// No description provided for @githubRewardPosterChopDesc.
  ///
  /// In en, this message translates to:
  /// **'Stamp your minimalist woodblock seal onto exported share cards & annual reports'**
  String get githubRewardPosterChopDesc;

  /// No description provided for @githubRewardPosterChopPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview on exported posters'**
  String get githubRewardPosterChopPreview;

  /// No description provided for @githubCurrentTokenLabel.
  ///
  /// In en, this message translates to:
  /// **'Saved Read-Only Token (Cloud Sync)'**
  String get githubCurrentTokenLabel;

  /// No description provided for @githubUnbindAction.
  ///
  /// In en, this message translates to:
  /// **'Unlink'**
  String get githubUnbindAction;

  /// No description provided for @githubUnbindTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlink GitHub Token'**
  String get githubUnbindTitle;

  /// No description provided for @githubUnbindMessage.
  ///
  /// In en, this message translates to:
  /// **'This removes the saved token from this device and BeeCount Cloud, and resets any active community skins or honor decorations.'**
  String get githubUnbindMessage;

  /// No description provided for @githubUnbindConfirm.
  ///
  /// In en, this message translates to:
  /// **'Unlink'**
  String get githubUnbindConfirm;

  /// No description provided for @githubUnboundToast.
  ///
  /// In en, this message translates to:
  /// **'GitHub token cleared'**
  String get githubUnboundToast;

  /// No description provided for @githubSkinLockedHintIOS.
  ///
  /// In en, this message translates to:
  /// **'Community Honor Exclusive'**
  String get githubSkinLockedHintIOS;

  /// No description provided for @githubSkinUnlockAction.
  ///
  /// In en, this message translates to:
  /// **'Unlock in Community'**
  String get githubSkinUnlockAction;

  /// No description provided for @githubTierCoCreator.
  ///
  /// In en, this message translates to:
  /// **'Hive Co-Creator'**
  String get githubTierCoCreator;

  /// No description provided for @githubTierCoreContributor.
  ///
  /// In en, this message translates to:
  /// **'Core Bee'**
  String get githubTierCoreContributor;

  /// No description provided for @githubTierBuilder.
  ///
  /// In en, this message translates to:
  /// **'Hive Builder'**
  String get githubTierBuilder;

  /// No description provided for @githubTierHiveGuardian.
  ///
  /// In en, this message translates to:
  /// **'Hive Guardian'**
  String get githubTierHiveGuardian;

  /// No description provided for @githubTierGoldPatron.
  ///
  /// In en, this message translates to:
  /// **'Gold Patron'**
  String get githubTierGoldPatron;

  /// No description provided for @githubTierSupporter.
  ///
  /// In en, this message translates to:
  /// **'Supporter'**
  String get githubTierSupporter;

  /// No description provided for @githubTierStargazer.
  ///
  /// In en, this message translates to:
  /// **'Stargazer'**
  String get githubTierStargazer;

  /// No description provided for @githubGreetingMaintainer.
  ///
  /// In en, this message translates to:
  /// **'Creator of BeeCount · @{login}'**
  String githubGreetingMaintainer(String login);

  /// No description provided for @githubGreetingCoCreator.
  ///
  /// In en, this message translates to:
  /// **'Co-creating BeeCount · {commits} commits · ¥{amount} supported'**
  String githubGreetingCoCreator(int commits, String amount);

  /// No description provided for @githubGreetingContributor.
  ///
  /// In en, this message translates to:
  /// **'Thank you for contributing · {commits} commits · {prs} PRs'**
  String githubGreetingContributor(int commits, int prs);

  /// No description provided for @githubGreetingSupporter.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your warm support · {tier}'**
  String githubGreetingSupporter(String tier);

  /// No description provided for @githubGreetingStargazer.
  ///
  /// In en, this message translates to:
  /// **'Thanks for starring BeeCount'**
  String get githubGreetingStargazer;

  /// No description provided for @mineProfileBindGitHub.
  ///
  /// In en, this message translates to:
  /// **'Link GitHub'**
  String get mineProfileBindGitHub;

  /// No description provided for @mineProfileBindGitHubSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock open-source badges, halos & skins'**
  String get mineProfileBindGitHubSubtitle;

  /// No description provided for @githubHonorTiersAction.
  ///
  /// In en, this message translates to:
  /// **'Honor Tiers'**
  String get githubHonorTiersAction;

  /// No description provided for @githubHonorTiersTitle.
  ///
  /// In en, this message translates to:
  /// **'Community Honor Tiers'**
  String get githubHonorTiersTitle;

  /// No description provided for @githubHonorTiersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Earned through code contributions and project support; unlocks matching halos, badges, poster chops, and skins.'**
  String get githubHonorTiersSubtitle;

  /// No description provided for @githubHonorTierCurrentHighest.
  ///
  /// In en, this message translates to:
  /// **'Current · Highest Tier'**
  String get githubHonorTierCurrentHighest;

  /// No description provided for @githubHonorTierCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current Tier'**
  String get githubHonorTierCurrent;

  /// No description provided for @githubHonorTierUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Unlocked'**
  String get githubHonorTierUnlocked;

  /// No description provided for @githubHonorRuleStargazer.
  ///
  /// In en, this message translates to:
  /// **'Star the main repo TNT-Likely/BeeCount'**
  String get githubHonorRuleStargazer;

  /// No description provided for @githubHonorRuleBuilder.
  ///
  /// In en, this message translates to:
  /// **'≥1 commit or ≥1 merged PR across the 3 core repos (Issues excluded)'**
  String get githubHonorRuleBuilder;

  /// No description provided for @githubHonorRuleCoreContributor.
  ///
  /// In en, this message translates to:
  /// **'≥5 merged PRs, ≥20 commits, or code across ≥2 core repos'**
  String get githubHonorRuleCoreContributor;

  /// No description provided for @githubHonorRuleSupporter.
  ///
  /// In en, this message translates to:
  /// **'Total support > ¥0 (matched in supporters registry)'**
  String get githubHonorRuleSupporter;

  /// No description provided for @githubHonorRuleGoldPatron.
  ///
  /// In en, this message translates to:
  /// **'Total support ≥ ¥50'**
  String get githubHonorRuleGoldPatron;

  /// No description provided for @githubHonorRuleHiveGuardian.
  ///
  /// In en, this message translates to:
  /// **'Total support ≥ ¥150'**
  String get githubHonorRuleHiveGuardian;

  /// No description provided for @githubHonorRuleCoCreator.
  ///
  /// In en, this message translates to:
  /// **'Both code contribution & support, or project maintainer (highest tier)'**
  String get githubHonorRuleCoCreator;

  /// No description provided for @githubHonorRewardStargazer.
  ///
  /// In en, this message translates to:
  /// **'Dotted star ring · Stargazer badge'**
  String get githubHonorRewardStargazer;

  /// No description provided for @githubHonorRewardCode.
  ///
  /// In en, this message translates to:
  /// **'Celadon/Indigo halo · Woodblock Lamp skin · Contributor chop'**
  String get githubHonorRewardCode;

  /// No description provided for @githubHonorRewardDonation.
  ///
  /// In en, this message translates to:
  /// **'Amber gold halo · Honey Jar skin · Supporter chop'**
  String get githubHonorRewardDonation;

  /// No description provided for @githubHonorRewardCoCreator.
  ///
  /// In en, this message translates to:
  /// **'Double crown halo · All 3 collector skins · Vermilion Co-Creator chop'**
  String get githubHonorRewardCoCreator;

  /// No description provided for @v4InsightsCustomRangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom range'**
  String get v4InsightsCustomRangeTitle;

  /// No description provided for @v4InsightsCustomPresets.
  ///
  /// In en, this message translates to:
  /// **'Quick presets'**
  String get v4InsightsCustomPresets;

  /// No description provided for @v4InsightsCustomDates.
  ///
  /// In en, this message translates to:
  /// **'Start & end date'**
  String get v4InsightsCustomDates;

  /// No description provided for @v4InsightsCustomStartDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get v4InsightsCustomStartDate;

  /// No description provided for @v4InsightsCustomEndDate.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get v4InsightsCustomEndDate;

  /// No description provided for @v4InsightsCustomApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get v4InsightsCustomApply;

  /// No description provided for @v4InsightsPresetLast7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7d'**
  String get v4InsightsPresetLast7Days;

  /// No description provided for @v4InsightsPresetLast30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30d'**
  String get v4InsightsPresetLast30Days;

  /// No description provided for @v4InsightsPresetThisQuarter.
  ///
  /// In en, this message translates to:
  /// **'This quarter'**
  String get v4InsightsPresetThisQuarter;

  /// No description provided for @v4InsightsPresetLastQuarter.
  ///
  /// In en, this message translates to:
  /// **'Last quarter'**
  String get v4InsightsPresetLastQuarter;

  /// No description provided for @v4InsightsPresetLast6Months.
  ///
  /// In en, this message translates to:
  /// **'Last 6m'**
  String get v4InsightsPresetLast6Months;

  /// No description provided for @v4InsightsPresetLastYear.
  ///
  /// In en, this message translates to:
  /// **'Last 1y'**
  String get v4InsightsPresetLastYear;

  /// No description provided for @v4InsightsCustomSpanDays.
  ///
  /// In en, this message translates to:
  /// **'{count} days'**
  String v4InsightsCustomSpanDays(int count);

  /// No description provided for @v4InsightsCustomHintDay.
  ///
  /// In en, this message translates to:
  /// **'{count} days · Daily trend'**
  String v4InsightsCustomHintDay(int count);

  /// No description provided for @v4InsightsCustomHintMonth.
  ///
  /// In en, this message translates to:
  /// **'{count} days · Monthly trend'**
  String v4InsightsCustomHintMonth(int count);

  /// No description provided for @v4InsightsCustomHintYear.
  ///
  /// In en, this message translates to:
  /// **'{count} days · Yearly trend'**
  String v4InsightsCustomHintYear(int count);

  /// No description provided for @v4InsightsCustomInvalidOrder.
  ///
  /// In en, this message translates to:
  /// **'Start date cannot be after end date'**
  String get v4InsightsCustomInvalidOrder;

  /// No description provided for @v4InsightsCustomFutureDate.
  ///
  /// In en, this message translates to:
  /// **'End date cannot be after today'**
  String get v4InsightsCustomFutureDate;

  /// No description provided for @v4InsightsBucketDay.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get v4InsightsBucketDay;

  /// No description provided for @v4InsightsBucketMonth.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get v4InsightsBucketMonth;

  /// No description provided for @v4InsightsBucketYear.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get v4InsightsBucketYear;

  /// No description provided for @v4InsightsAverageCustomDays.
  ///
  /// In en, this message translates to:
  /// **'Uses elapsed days in the custom range up to today, including days without entries. Future dates are excluded.'**
  String get v4InsightsAverageCustomDays;

  /// No description provided for @v4InsightsCustomPosterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Custom range summary'**
  String get v4InsightsCustomPosterSubtitle;

  /// No description provided for @pollEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Product Polls'**
  String get pollEntryTitle;

  /// No description provided for @pollEntryPendingMulti.
  ///
  /// In en, this message translates to:
  /// **'{count} active surveys · Share your thoughts'**
  String pollEntryPendingMulti(int count);

  /// No description provided for @pollEntryAllCompleted.
  ///
  /// In en, this message translates to:
  /// **'All surveys completed · View anytime'**
  String get pollEntryAllCompleted;

  /// No description provided for @pollBadgeOngoing.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get pollBadgeOngoing;

  /// No description provided for @pollBadgePendingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} to vote'**
  String pollBadgePendingCount(int count);

  /// No description provided for @pollBadgePending.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get pollBadgePending;

  /// No description provided for @pollBadgeVoted.
  ///
  /// In en, this message translates to:
  /// **'Voted'**
  String get pollBadgeVoted;

  /// No description provided for @pollBannerAction.
  ///
  /// In en, this message translates to:
  /// **'Vote'**
  String get pollBannerAction;

  /// No description provided for @pollBannerMetaMulti.
  ///
  /// In en, this message translates to:
  /// **'Official poll · {count} active'**
  String pollBannerMetaMulti(int count);

  /// No description provided for @pollBannerMetaLongTerm.
  ///
  /// In en, this message translates to:
  /// **'Official poll · Always open'**
  String get pollBannerMetaLongTerm;

  /// No description provided for @pollBannerMetaDeadline.
  ///
  /// In en, this message translates to:
  /// **'Official poll · Closes {date}'**
  String pollBannerMetaDeadline(String date);

  /// No description provided for @pollSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Active polls ({count})'**
  String pollSheetTitle(int count);

  /// No description provided for @pollMetaLongTerm.
  ///
  /// In en, this message translates to:
  /// **'Always open'**
  String get pollMetaLongTerm;

  /// No description provided for @pollMetaDeadline.
  ///
  /// In en, this message translates to:
  /// **'Closes {date}'**
  String pollMetaDeadline(String date);

  /// No description provided for @pollLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to load the poll. Check your network or open it in your browser.'**
  String get pollLoadFailed;

  /// No description provided for @creditStatementDueTitle.
  ///
  /// In en, this message translates to:
  /// **'Statement due'**
  String get creditStatementDueTitle;

  /// No description provided for @creditStatementBilledRange.
  ///
  /// In en, this message translates to:
  /// **'{range} · Billed'**
  String creditStatementBilledRange(String range);

  /// No description provided for @creditStatementDatesShort.
  ///
  /// In en, this message translates to:
  /// **'Bill {billingDate} · Due {dueDate}'**
  String creditStatementDatesShort(String billingDate, String dueDate);

  /// No description provided for @creditStatementBillDateOnly.
  ///
  /// In en, this message translates to:
  /// **'Bill {billingDate}'**
  String creditStatementBillDateOnly(String billingDate);

  /// No description provided for @creditStatementDatesMonthly.
  ///
  /// In en, this message translates to:
  /// **'Statement day {billingDay} · Due day {dueDay}'**
  String creditStatementDatesMonthly(int billingDay, int dueDay);

  /// No description provided for @creditStatementBillingDayOnly.
  ///
  /// In en, this message translates to:
  /// **'Statement day {billingDay}'**
  String creditStatementBillingDayOnly(int billingDay);

  /// No description provided for @creditStatementDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{days}d left'**
  String creditStatementDaysLeft(int days);

  /// No description provided for @creditStatementDueTodayShort.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get creditStatementDueTodayShort;

  /// No description provided for @creditStatementPaidOff.
  ///
  /// In en, this message translates to:
  /// **'Paid off'**
  String get creditStatementPaidOff;

  /// No description provided for @creditStatementDetailsShort.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get creditStatementDetailsShort;

  /// No description provided for @creditStatementUnbilledHint.
  ///
  /// In en, this message translates to:
  /// **'Unbilled spending {amount} (next cycle)'**
  String creditStatementUnbilledHint(String amount);

  /// No description provided for @creditStatementNoUnbilledHint.
  ///
  /// In en, this message translates to:
  /// **'No new unbilled spending since statement date'**
  String get creditStatementNoUnbilledHint;

  /// No description provided for @creditStatementRuleButton.
  ///
  /// In en, this message translates to:
  /// **'Rule'**
  String get creditStatementRuleButton;

  /// No description provided for @creditStatementExpandBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Show statement breakdown'**
  String get creditStatementExpandBreakdown;

  /// No description provided for @creditStatementCollapseBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Hide statement breakdown'**
  String get creditStatementCollapseBreakdown;

  /// No description provided for @creditStatementCarryover.
  ///
  /// In en, this message translates to:
  /// **'Previous carryover'**
  String get creditStatementCarryover;

  /// No description provided for @creditStatementOpeningOverpayment.
  ///
  /// In en, this message translates to:
  /// **'Opening credit'**
  String get creditStatementOpeningOverpayment;

  /// No description provided for @creditStatementCycleExpense.
  ///
  /// In en, this message translates to:
  /// **'Cycle spending'**
  String get creditStatementCycleExpense;

  /// No description provided for @creditStatementCashOutSublabel.
  ///
  /// In en, this message translates to:
  /// **'Includes cash advance / transfer out'**
  String get creditStatementCashOutSublabel;

  /// No description provided for @creditStatementCashOutBadge.
  ///
  /// In en, this message translates to:
  /// **'Noted'**
  String get creditStatementCashOutBadge;

  /// No description provided for @creditStatementCycleRefund.
  ///
  /// In en, this message translates to:
  /// **'Cycle refunds'**
  String get creditStatementCycleRefund;

  /// No description provided for @creditStatementCycleRepayment.
  ///
  /// In en, this message translates to:
  /// **'Cycle repayments'**
  String get creditStatementCycleRepayment;

  /// No description provided for @creditStatementTotalDue.
  ///
  /// In en, this message translates to:
  /// **'Total statement due'**
  String get creditStatementTotalDue;

  /// No description provided for @creditStatementRuleSummaryPrefix.
  ///
  /// In en, this message translates to:
  /// **'Rule: '**
  String get creditStatementRuleSummaryPrefix;

  /// No description provided for @creditStatementRuleModify.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get creditStatementRuleModify;

  /// No description provided for @creditStatementDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Estimated from recorded transactions and statement day. Post-statement spending and repayments roll into the next cycle; refer to your bank statement.'**
  String get creditStatementDisclaimer;

  /// No description provided for @creditStatementLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load statement'**
  String get creditStatementLoadFailed;

  /// No description provided for @creditStatementLoadFailedDetail.
  ///
  /// In en, this message translates to:
  /// **'Total debt is unaffected. Retry to recalculate the local billing cycle.'**
  String get creditStatementLoadFailedDetail;

  /// No description provided for @creditBillingDayRuleTitle.
  ///
  /// In en, this message translates to:
  /// **'Statement-day transactions'**
  String get creditBillingDayRuleTitle;

  /// No description provided for @creditBillingDayRuleNextCycle.
  ///
  /// In en, this message translates to:
  /// **'Next cycle (default)'**
  String get creditBillingDayRuleNextCycle;

  /// No description provided for @creditBillingDayRuleCurrentCycle.
  ///
  /// In en, this message translates to:
  /// **'Current cycle'**
  String get creditBillingDayRuleCurrentCycle;

  /// No description provided for @creditBillingDayRuleNextCycleShort.
  ///
  /// In en, this message translates to:
  /// **'Statement day counts toward next cycle'**
  String get creditBillingDayRuleNextCycleShort;

  /// No description provided for @creditBillingDayRuleCurrentCycleShort.
  ///
  /// In en, this message translates to:
  /// **'Statement day counts toward current cycle'**
  String get creditBillingDayRuleCurrentCycleShort;

  /// No description provided for @creditBillingDayRuleNeedDay.
  ///
  /// In en, this message translates to:
  /// **'Select a statement day first to configure same-day attribution.'**
  String get creditBillingDayRuleNeedDay;

  /// No description provided for @creditBillingDayRuleNextCycleDesc.
  ///
  /// In en, this message translates to:
  /// **'Transactions on day {day} are counted in the next billing cycle (standard for most banks).'**
  String creditBillingDayRuleNextCycleDesc(int day);

  /// No description provided for @creditBillingDayRuleCurrentCycleDesc.
  ///
  /// In en, this message translates to:
  /// **'Transactions on day {day} are counted in the current billing cycle.'**
  String creditBillingDayRuleCurrentCycleDesc(int day);

  /// No description provided for @creditDetailLimitAndAccount.
  ///
  /// In en, this message translates to:
  /// **'Credit & Account'**
  String get creditDetailLimitAndAccount;

  /// No description provided for @creditDetailAccountInfo.
  ///
  /// In en, this message translates to:
  /// **'Account Info'**
  String get creditDetailAccountInfo;

  /// No description provided for @creditDetailUsedPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent} used'**
  String creditDetailUsedPercent(String percent);

  /// No description provided for @creditDetailTotalDebtNetWorth.
  ///
  /// In en, this message translates to:
  /// **'Total Debt (in Net Worth)'**
  String get creditDetailTotalDebtNetWorth;

  /// No description provided for @creditDetailOverpaymentNetWorth.
  ///
  /// In en, this message translates to:
  /// **'Overpayment (in Net Worth)'**
  String get creditDetailOverpaymentNetWorth;

  /// No description provided for @creditDetailUnbilledNextCycle.
  ///
  /// In en, this message translates to:
  /// **'Unbilled (Next Cycle)'**
  String get creditDetailUnbilledNextCycle;

  /// No description provided for @creditDetailUnbilledLabel.
  ///
  /// In en, this message translates to:
  /// **'Unbilled'**
  String get creditDetailUnbilledLabel;

  /// No description provided for @creditDetailUnbilledNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get creditDetailUnbilledNone;

  /// No description provided for @creditDetailTotalDebtLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Debt'**
  String get creditDetailTotalDebtLabel;

  /// No description provided for @creditDetailCardNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get creditDetailCardNoteLabel;

  /// No description provided for @creditDetailPaymentDueLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment Due'**
  String get creditDetailPaymentDueLabel;

  /// No description provided for @creditDetailSetBillingDayPrompt.
  ///
  /// In en, this message translates to:
  /// **'Set a billing day to calculate statement due'**
  String get creditDetailSetBillingDayPrompt;

  /// No description provided for @creditDetailSetBillingDayAction.
  ///
  /// In en, this message translates to:
  /// **'Set up'**
  String get creditDetailSetBillingDayAction;

  /// No description provided for @creditDetailEstimateFootnote.
  ///
  /// In en, this message translates to:
  /// **'Available credit and statement due are estimated from recorded transactions; refer to your bank statement.'**
  String get creditDetailEstimateFootnote;

  /// No description provided for @creditDetailStatementFootnote.
  ///
  /// In en, this message translates to:
  /// **'Estimated from recorded transactions; refer to your bank statement.'**
  String get creditDetailStatementFootnote;

  /// No description provided for @creditDetailStatementFallbackError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load statement; showing total debt instead'**
  String get creditDetailStatementFallbackError;

  /// No description provided for @creditDetailDatesCompact.
  ///
  /// In en, this message translates to:
  /// **'Bills day {billingDay} · Due day {dueDay}'**
  String creditDetailDatesCompact(int billingDay, int dueDay);

  /// No description provided for @creditDetailBillingDayCompact.
  ///
  /// In en, this message translates to:
  /// **'Bills day {billingDay}'**
  String creditDetailBillingDayCompact(int billingDay);

  /// No description provided for @creditDetailRuleCurrentPill.
  ///
  /// In en, this message translates to:
  /// **'Billing day in current'**
  String get creditDetailRuleCurrentPill;

  /// No description provided for @creditDetailPaymentDayCountdown.
  ///
  /// In en, this message translates to:
  /// **'Day {day} · {countdown}'**
  String creditDetailPaymentDayCountdown(int day, String countdown);

  /// No description provided for @creditCardBillingDayRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select a billing day'**
  String get creditCardBillingDayRequired;

  /// No description provided for @creditCardPaymentDueDayRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select a payment due day'**
  String get creditCardPaymentDueDayRequired;

  /// No description provided for @creditCardDaysSoftHint.
  ///
  /// In en, this message translates to:
  /// **'Add billing and payment due days to enable current statement and payment reminders'**
  String get creditCardDaysSoftHint;

  /// No description provided for @creditDetailBillingDayMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'Billing day not set · Statement disabled'**
  String get creditDetailBillingDayMissingTitle;

  /// No description provided for @creditDetailBillingDayMissingBody.
  ///
  /// In en, this message translates to:
  /// **'Only total debt is shown. Add billing and payment due days to calculate statement due and enable reminders.'**
  String get creditDetailBillingDayMissingBody;

  /// No description provided for @creditDetailPaymentDueMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment due day not set · Reminders disabled'**
  String get creditDetailPaymentDueMissingTitle;

  /// No description provided for @creditDetailPaymentDueMissingBody.
  ///
  /// In en, this message translates to:
  /// **'Add a payment due day to show due countdown and enable payment reminders.'**
  String get creditDetailPaymentDueMissingBody;

  /// No description provided for @creditListBillingDayMissingTag.
  ///
  /// In en, this message translates to:
  /// **'Set billing day ›'**
  String get creditListBillingDayMissingTag;

  /// No description provided for @creditListPaymentDueMissingTag.
  ///
  /// In en, this message translates to:
  /// **'Set due day ›'**
  String get creditListPaymentDueMissingTag;

  /// No description provided for @categoryPickerUseParent.
  ///
  /// In en, this message translates to:
  /// **'Use \"{name}\"'**
  String categoryPickerUseParent(String name);

  /// No description provided for @analyticsCategoryUnspecified.
  ///
  /// In en, this message translates to:
  /// **'Unspecified'**
  String get analyticsCategoryUnspecified;

  /// No description provided for @categoryDetailBackToFamily.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get categoryDetailBackToFamily;

  /// No description provided for @categoryDetailDirectOnlyHint.
  ///
  /// In en, this message translates to:
  /// **'Direct transactions only'**
  String get categoryDetailDirectOnlyHint;

  /// No description provided for @updateBannerAction.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get updateBannerAction;

  /// No description provided for @updateAvailablePill.
  ///
  /// In en, this message translates to:
  /// **'New {version}'**
  String updateAvailablePill(String version);

  /// No description provided for @agentRecordNotSaved.
  ///
  /// In en, this message translates to:
  /// **'This transaction was not saved. Please try again.'**
  String get agentRecordNotSaved;

  /// No description provided for @aiCloudConsentRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a cloud provider in AI Settings and consent to data sharing.'**
  String get aiCloudConsentRequired;

  /// No description provided for @aiOnDeviceProvider.
  ///
  /// In en, this message translates to:
  /// **'On-device'**
  String get aiOnDeviceProvider;

  /// No description provided for @aiOnDeviceModelSize.
  ///
  /// In en, this message translates to:
  /// **'Text model · about {size}'**
  String aiOnDeviceModelSize(String size);

  /// No description provided for @aiOnDeviceBaseSize.
  ///
  /// In en, this message translates to:
  /// **'Base model · about {size}'**
  String aiOnDeviceBaseSize(String size);

  /// No description provided for @aiOnDeviceBaseRemoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Removing the base model pauses on-device text and image understanding. Download it again to resume.'**
  String get aiOnDeviceBaseRemoveConfirm;

  /// No description provided for @aiOnDeviceVisionTitle.
  ///
  /// In en, this message translates to:
  /// **'Vision extension'**
  String get aiOnDeviceVisionTitle;

  /// No description provided for @aiOnDeviceVisionSize.
  ///
  /// In en, this message translates to:
  /// **'About {size} · requires the base model'**
  String aiOnDeviceVisionSize(String size);

  /// No description provided for @aiOnDeviceVisionNeedsBase.
  ///
  /// In en, this message translates to:
  /// **'Download the base model first.'**
  String get aiOnDeviceVisionNeedsBase;

  /// No description provided for @aiOnDeviceVisionDownload.
  ///
  /// In en, this message translates to:
  /// **'Download vision extension'**
  String get aiOnDeviceVisionDownload;

  /// No description provided for @aiOnDeviceVisionTest.
  ///
  /// In en, this message translates to:
  /// **'Test image understanding'**
  String get aiOnDeviceVisionTest;

  /// No description provided for @aiOnDeviceVisionTestPassed.
  ///
  /// In en, this message translates to:
  /// **'Test passed. The on-device model recognized the sample image.'**
  String get aiOnDeviceVisionTestPassed;

  /// No description provided for @aiOnDeviceVisionRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove vision extension'**
  String get aiOnDeviceVisionRemove;

  /// No description provided for @aiOnDeviceVisionRemoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Removing the vision extension pauses on-device image understanding. Download it again to resume.'**
  String get aiOnDeviceVisionRemoveConfirm;

  /// No description provided for @aiOnDeviceVisionChooseHint.
  ///
  /// In en, this message translates to:
  /// **'Choose On device under Image understanding to recognize bills offline.'**
  String get aiOnDeviceVisionChooseHint;

  /// No description provided for @aiOnDeviceVisionRecovery.
  ///
  /// In en, this message translates to:
  /// **'On-device image understanding is unavailable. Check the base model and vision extension in AI Settings, or choose another image provider.'**
  String get aiOnDeviceVisionRecovery;

  /// No description provided for @aiOnDeviceInvalidImage.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read this image. Choose another image and try again.'**
  String get aiOnDeviceInvalidImage;

  /// No description provided for @aiOnDeviceSpeechSize.
  ///
  /// In en, this message translates to:
  /// **'Speech model · about {size}'**
  String aiOnDeviceSpeechSize(String size);

  /// No description provided for @aiOnDeviceSpeechDownload.
  ///
  /// In en, this message translates to:
  /// **'Download speech model'**
  String get aiOnDeviceSpeechDownload;

  /// No description provided for @aiOnDeviceSpeechTest.
  ///
  /// In en, this message translates to:
  /// **'Test speech to text'**
  String get aiOnDeviceSpeechTest;

  /// No description provided for @aiOnDeviceSpeechTestPassed.
  ///
  /// In en, this message translates to:
  /// **'Sample transcript: {transcript}'**
  String aiOnDeviceSpeechTestPassed(String transcript);

  /// No description provided for @aiOnDeviceSpeechRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove speech model'**
  String get aiOnDeviceSpeechRemove;

  /// No description provided for @aiOnDeviceSpeechRemoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Removing the speech model pauses on-device transcription. Download it again to resume.'**
  String get aiOnDeviceSpeechRemoveConfirm;

  /// No description provided for @aiOnDeviceSpeechChooseHint.
  ///
  /// In en, this message translates to:
  /// **'Select On-device under Capability Binding → Speech to Text. Select On-device for Text Chat as well to record expenses entirely offline.'**
  String get aiOnDeviceSpeechChooseHint;

  /// No description provided for @aiOnDeviceSpeechRecovery.
  ///
  /// In en, this message translates to:
  /// **'On-device transcription is unavailable. Check the speech model in AI Settings or select another speech provider.'**
  String get aiOnDeviceSpeechRecovery;

  /// No description provided for @aiOnDeviceInvalidAudio.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read the recording. Please record a new clip.'**
  String get aiOnDeviceInvalidAudio;

  /// No description provided for @aiOnDevicePending.
  ///
  /// In en, this message translates to:
  /// **'Download required'**
  String get aiOnDevicePending;

  /// No description provided for @aiOnDeviceDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading model'**
  String get aiOnDeviceDownloading;

  /// No description provided for @aiOnDevicePaused.
  ///
  /// In en, this message translates to:
  /// **'Download paused'**
  String get aiOnDevicePaused;

  /// No description provided for @aiOnDeviceVerifying.
  ///
  /// In en, this message translates to:
  /// **'Verifying model file'**
  String get aiOnDeviceVerifying;

  /// No description provided for @aiOnDeviceReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get aiOnDeviceReady;

  /// No description provided for @aiOnDeviceDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download interrupted. Check your connection and try again.'**
  String get aiOnDeviceDownloadFailed;

  /// No description provided for @aiOnDeviceIntegrityFailed.
  ///
  /// In en, this message translates to:
  /// **'Model verification failed. Download the model again.'**
  String get aiOnDeviceIntegrityFailed;

  /// No description provided for @aiOnDeviceStorageFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t access the model. Check available storage and try again.'**
  String get aiOnDeviceStorageFailed;

  /// No description provided for @aiOnDeviceDownload.
  ///
  /// In en, this message translates to:
  /// **'Download model'**
  String get aiOnDeviceDownload;

  /// No description provided for @aiOnDeviceResume.
  ///
  /// In en, this message translates to:
  /// **'Resume download'**
  String get aiOnDeviceResume;

  /// No description provided for @aiOnDevicePause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get aiOnDevicePause;

  /// No description provided for @aiOnDeviceRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove model'**
  String get aiOnDeviceRemove;

  /// No description provided for @aiOnDeviceRemoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Removing the model frees storage. If you selected on-device, download it again to continue or choose another provider.'**
  String get aiOnDeviceRemoveConfirm;

  /// No description provided for @aiOnDeviceTest.
  ///
  /// In en, this message translates to:
  /// **'Test model'**
  String get aiOnDeviceTest;

  /// No description provided for @aiOnDeviceTestPassed.
  ///
  /// In en, this message translates to:
  /// **'Test passed. The on-device model completed the sample tool call.'**
  String get aiOnDeviceTestPassed;

  /// No description provided for @aiOnDeviceDownloadHint.
  ///
  /// In en, this message translates to:
  /// **'Once installed, the model can run text chat offline.'**
  String get aiOnDeviceDownloadHint;

  /// No description provided for @aiOnDeviceChooseHint.
  ///
  /// In en, this message translates to:
  /// **'Select On-device under Capability Binding → Text Chat to use this model in the AI assistant.'**
  String get aiOnDeviceChooseHint;

  /// No description provided for @aiOnDeviceUnsupported.
  ///
  /// In en, this message translates to:
  /// **'On-device models are unavailable on this device or app build.'**
  String get aiOnDeviceUnsupported;

  /// No description provided for @aiOnDeviceRecovery.
  ///
  /// In en, this message translates to:
  /// **'The on-device model is unavailable. Check the model in AI Settings or select another text provider.'**
  String get aiOnDeviceRecovery;

  /// No description provided for @aiOnDeviceContextTooLong.
  ///
  /// In en, this message translates to:
  /// **'This conversation is too long for the on-device model. Shorten your request or start a new chat.'**
  String get aiOnDeviceContextTooLong;

  /// No description provided for @aiOnDeviceTimedOut.
  ///
  /// In en, this message translates to:
  /// **'The on-device model timed out. Try again.'**
  String get aiOnDeviceTimedOut;

  /// No description provided for @aiOnDeviceFailed.
  ///
  /// In en, this message translates to:
  /// **'The on-device model couldn\'t complete the request. Try again.'**
  String get aiOnDeviceFailed;

  /// No description provided for @aiOnDeviceSourceTitle.
  ///
  /// In en, this message translates to:
  /// **'Download Source'**
  String get aiOnDeviceSourceTitle;

  /// No description provided for @aiOnDeviceSourceRow.
  ///
  /// In en, this message translates to:
  /// **'{source} · switches to the next site if one is unreachable'**
  String aiOnDeviceSourceRow(String source);

  /// No description provided for @aiOnDeviceSourceAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get aiOnDeviceSourceAutomatic;

  /// No description provided for @aiOnDeviceSourceAutomaticHint.
  ///
  /// In en, this message translates to:
  /// **'Uses the site that worked last time'**
  String get aiOnDeviceSourceAutomaticHint;

  /// No description provided for @aiOnDeviceSourceModelScope.
  ///
  /// In en, this message translates to:
  /// **'ModelScope'**
  String get aiOnDeviceSourceModelScope;

  /// No description provided for @aiOnDeviceSourceModelScopeHint.
  ///
  /// In en, this message translates to:
  /// **'Reachable from mainland China without a proxy'**
  String get aiOnDeviceSourceModelScopeHint;

  /// No description provided for @aiOnDeviceSourceHuggingFace.
  ///
  /// In en, this message translates to:
  /// **'Hugging Face'**
  String get aiOnDeviceSourceHuggingFace;

  /// No description provided for @aiOnDeviceSourceHuggingFaceHint.
  ///
  /// In en, this message translates to:
  /// **'Where the model authors publish the files'**
  String get aiOnDeviceSourceHuggingFaceHint;

  /// No description provided for @aiOnDeviceConnectingSource.
  ///
  /// In en, this message translates to:
  /// **'Connecting to {source}…'**
  String aiOnDeviceConnectingSource(String source);

  /// No description provided for @aiOnDeviceDownloadSource.
  ///
  /// In en, this message translates to:
  /// **'Source: {source}'**
  String aiOnDeviceDownloadSource(String source);

  /// No description provided for @smartBillingGroupAiAndTasks.
  ///
  /// In en, this message translates to:
  /// **'AI & Tasks'**
  String get smartBillingGroupAiAndTasks;

  /// No description provided for @smartBillingGroupExecution.
  ///
  /// In en, this message translates to:
  /// **'Recognition & Saving'**
  String get smartBillingGroupExecution;

  /// No description provided for @smartBillingGroupAutomation.
  ///
  /// In en, this message translates to:
  /// **'System Automation'**
  String get smartBillingGroupAutomation;

  /// No description provided for @smartBillingGroupPreferences.
  ///
  /// In en, this message translates to:
  /// **'Bookkeeping Preferences'**
  String get smartBillingGroupPreferences;

  /// No description provided for @smartBillingGroupGuide.
  ///
  /// In en, this message translates to:
  /// **'Usage Guide'**
  String get smartBillingGroupGuide;

  /// No description provided for @smartBillingGuideAccordionTitle.
  ///
  /// In en, this message translates to:
  /// **'How to Trigger'**
  String get smartBillingGuideAccordionTitle;

  /// No description provided for @smartBillingGuideAccordionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Long-press the bottom \"Add\" button for camera, gallery, or voice'**
  String get smartBillingGuideAccordionSubtitle;

  /// No description provided for @smartBillingBackgroundModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Run silently in background'**
  String get smartBillingBackgroundModeTitle;

  /// No description provided for @smartBillingBackgroundModeDesc.
  ///
  /// In en, this message translates to:
  /// **'Return immediately after picking media or speaking; get notified when done'**
  String get smartBillingBackgroundModeDesc;

  /// No description provided for @smartBillingReviewModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Review before saving'**
  String get smartBillingReviewModeTitle;

  /// No description provided for @smartBillingReviewModeDesc.
  ///
  /// In en, this message translates to:
  /// **'Auto-save is on by default; enable to hold AI results in the Task Center for review'**
  String get smartBillingReviewModeDesc;

  /// No description provided for @smartBillingModeSummaryDefault.
  ///
  /// In en, this message translates to:
  /// **'Active: Foreground · Auto-save (default)\nWaits in a dialog and saves automatically; tap \"Background\" if it takes long.'**
  String get smartBillingModeSummaryDefault;

  /// No description provided for @smartBillingModeSummaryBgAuto.
  ///
  /// In en, this message translates to:
  /// **'Active: Background · Auto-save\nReturns immediately and saves in the background with a notification; errors stay retryable in Task Center.'**
  String get smartBillingModeSummaryBgAuto;

  /// No description provided for @smartBillingModeSummaryFgReview.
  ///
  /// In en, this message translates to:
  /// **'Active: Foreground · Review before saving\nHolds recognized entries in the AI Task Center for review before writing to the ledger.'**
  String get smartBillingModeSummaryFgReview;

  /// No description provided for @smartBillingModeSummaryBgReview.
  ///
  /// In en, this message translates to:
  /// **'Active: Background · Review before saving\nNever blocks the UI; notifies you when ready to review receipts/transcripts and confirm in Task Center.'**
  String get smartBillingModeSummaryBgReview;

  /// No description provided for @smartBillingAiStatusEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get smartBillingAiStatusEnabled;

  /// No description provided for @smartBillingAiStatusDisabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get smartBillingAiStatusDisabled;

  /// No description provided for @smartBillingAutoStatusOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get smartBillingAutoStatusOn;

  /// No description provided for @smartBillingAutoStatusOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get smartBillingAutoStatusOff;

  /// No description provided for @aiTaskCenterTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Task Center'**
  String get aiTaskCenterTitle;

  /// No description provided for @aiTaskCenterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Background progress, pending confirmations, and 7-day history'**
  String get aiTaskCenterSubtitle;

  /// No description provided for @aiTaskBadgePending.
  ///
  /// In en, this message translates to:
  /// **'{count} to review'**
  String aiTaskBadgePending(int count);

  /// No description provided for @aiTaskBadgeRunning.
  ///
  /// In en, this message translates to:
  /// **'{count} running'**
  String aiTaskBadgeRunning(int count);

  /// No description provided for @aiTaskBadgeFailed.
  ///
  /// In en, this message translates to:
  /// **'{count} failed'**
  String aiTaskBadgeFailed(int count);

  /// No description provided for @aiTaskBadgeHistory.
  ///
  /// In en, this message translates to:
  /// **'7-day history'**
  String get aiTaskBadgeHistory;

  /// No description provided for @aiTaskTabPending.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get aiTaskTabPending;

  /// No description provided for @aiTaskTabRunning.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get aiTaskTabRunning;

  /// No description provided for @aiTaskTabAnomaly.
  ///
  /// In en, this message translates to:
  /// **'Issues'**
  String get aiTaskTabAnomaly;

  /// No description provided for @aiTaskTabDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get aiTaskTabDone;

  /// No description provided for @aiTaskHomeBannerPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'{count} AI bill(s) to confirm'**
  String aiTaskHomeBannerPendingTitle(int count);

  /// No description provided for @aiTaskHomeBannerPendingDetail.
  ///
  /// In en, this message translates to:
  /// **'Tap to check receipt or transcript and save'**
  String get aiTaskHomeBannerPendingDetail;

  /// No description provided for @aiTaskHomeBannerPendingWithRunning.
  ///
  /// In en, this message translates to:
  /// **'{runningCount} more running in background'**
  String aiTaskHomeBannerPendingWithRunning(int runningCount);

  /// No description provided for @aiTaskHomeBannerRunningTitle.
  ///
  /// In en, this message translates to:
  /// **'AI recognizing in background ({count})'**
  String aiTaskHomeBannerRunningTitle(int count);

  /// No description provided for @aiTaskHomeBannerRunningDetail.
  ///
  /// In en, this message translates to:
  /// **'{source} · You can keep using the app'**
  String aiTaskHomeBannerRunningDetail(String source);

  /// No description provided for @aiTaskHomeBannerFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'{count} AI task(s) need attention'**
  String aiTaskHomeBannerFailedTitle(int count);

  /// No description provided for @aiTaskHomeBannerFailedDetail.
  ///
  /// In en, this message translates to:
  /// **'Retry or record manually with the original receipt'**
  String get aiTaskHomeBannerFailedDetail;

  /// No description provided for @aiTaskHomeBannerGoReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get aiTaskHomeBannerGoReview;

  /// No description provided for @aiTaskHomeBannerView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get aiTaskHomeBannerView;

  /// No description provided for @aiTaskSourceImage.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get aiTaskSourceImage;

  /// No description provided for @aiTaskSourceCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get aiTaskSourceCamera;

  /// No description provided for @aiTaskSourceVoice.
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get aiTaskSourceVoice;

  /// No description provided for @aiTaskSourceScreenshot.
  ///
  /// In en, this message translates to:
  /// **'Screenshot'**
  String get aiTaskSourceScreenshot;

  /// No description provided for @aiTaskSourceShare.
  ///
  /// In en, this message translates to:
  /// **'Shared Image'**
  String get aiTaskSourceShare;

  /// No description provided for @aiTaskSourceShortcut.
  ///
  /// In en, this message translates to:
  /// **'Shortcut'**
  String get aiTaskSourceShortcut;

  /// No description provided for @aiTaskStageQueued.
  ///
  /// In en, this message translates to:
  /// **'Queued ({ahead} ahead)'**
  String aiTaskStageQueued(int ahead);

  /// No description provided for @aiTaskStagePreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing input…'**
  String get aiTaskStagePreparing;

  /// No description provided for @aiTaskStageTranscribing.
  ///
  /// In en, this message translates to:
  /// **'Transcribing audio…'**
  String get aiTaskStageTranscribing;

  /// No description provided for @aiTaskStageInferring.
  ///
  /// In en, this message translates to:
  /// **'Extracting bill details…'**
  String get aiTaskStageInferring;

  /// No description provided for @aiTaskStageMatching.
  ///
  /// In en, this message translates to:
  /// **'Matching category & account…'**
  String get aiTaskStageMatching;

  /// No description provided for @aiTaskRunningHintReview.
  ///
  /// In en, this message translates to:
  /// **'Results will wait in Review; you can leave this page'**
  String get aiTaskRunningHintReview;

  /// No description provided for @aiTaskRunningHintAuto.
  ///
  /// In en, this message translates to:
  /// **'Will auto-save and notify you; you can leave this page'**
  String get aiTaskRunningHintAuto;

  /// No description provided for @aiTaskQueueSerialHint.
  ///
  /// In en, this message translates to:
  /// **'Runs serially to keep device memory safe'**
  String get aiTaskQueueSerialHint;

  /// No description provided for @aiTaskEvidenceImageTitle.
  ///
  /// In en, this message translates to:
  /// **'Original receipt saved locally'**
  String get aiTaskEvidenceImageTitle;

  /// No description provided for @aiTaskEvidenceImageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap to inspect · Attached automatically on save'**
  String get aiTaskEvidenceImageSubtitle;

  /// No description provided for @aiTaskEvidenceImageNoAttach.
  ///
  /// In en, this message translates to:
  /// **'Tap to inspect original image'**
  String get aiTaskEvidenceImageNoAttach;

  /// No description provided for @aiTaskEvidenceVoiceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Voice transcript · Verify before saving'**
  String get aiTaskEvidenceVoiceSubtitle;

  /// No description provided for @aiTaskEvidenceTextSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Original shortcut text'**
  String get aiTaskEvidenceTextSubtitle;

  /// No description provided for @aiTaskWarningFallbackCategory.
  ///
  /// In en, this message translates to:
  /// **'Fallback category'**
  String get aiTaskWarningFallbackCategory;

  /// No description provided for @aiTaskWarningMissingAccount.
  ///
  /// In en, this message translates to:
  /// **'No account matched'**
  String get aiTaskWarningMissingAccount;

  /// No description provided for @aiTaskWarningMissingRate.
  ///
  /// In en, this message translates to:
  /// **'No local FX rate (1:1)'**
  String get aiTaskWarningMissingRate;

  /// No description provided for @aiTaskWarningPossibleDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Possible duplicate'**
  String get aiTaskWarningPossibleDuplicate;

  /// No description provided for @aiTaskWarningLedgerMissing.
  ///
  /// In en, this message translates to:
  /// **'Target ledger removed — please edit'**
  String get aiTaskWarningLedgerMissing;

  /// No description provided for @aiTaskActionConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get aiTaskActionConfirm;

  /// No description provided for @aiTaskActionConfirmSelected.
  ///
  /// In en, this message translates to:
  /// **'Confirm ({count})'**
  String aiTaskActionConfirmSelected(int count);

  /// No description provided for @aiTaskActionConfirmAll.
  ///
  /// In en, this message translates to:
  /// **'Confirm All'**
  String get aiTaskActionConfirmAll;

  /// No description provided for @aiTaskActionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get aiTaskActionEdit;

  /// No description provided for @aiTaskActionDiscard.
  ///
  /// In en, this message translates to:
  /// **'Ignore'**
  String get aiTaskActionDiscard;

  /// No description provided for @aiTaskActionDiscardGroup.
  ///
  /// In en, this message translates to:
  /// **'Ignore All'**
  String get aiTaskActionDiscardGroup;

  /// No description provided for @aiTaskActionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get aiTaskActionCancel;

  /// No description provided for @aiTaskActionRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get aiTaskActionRetry;

  /// No description provided for @aiTaskActionManualBook.
  ///
  /// In en, this message translates to:
  /// **'Record Manually'**
  String get aiTaskActionManualBook;

  /// No description provided for @aiTaskActionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get aiTaskActionDelete;

  /// No description provided for @aiTaskActionClearDone.
  ///
  /// In en, this message translates to:
  /// **'Clear History'**
  String get aiTaskActionClearDone;

  /// No description provided for @aiTaskActionMoveToBackground.
  ///
  /// In en, this message translates to:
  /// **'Run in Background'**
  String get aiTaskActionMoveToBackground;

  /// No description provided for @aiTaskActionViewOriginal.
  ///
  /// In en, this message translates to:
  /// **'View Image'**
  String get aiTaskActionViewOriginal;

  /// No description provided for @aiTaskBatchSummary.
  ///
  /// In en, this message translates to:
  /// **'{count} selected to confirm'**
  String aiTaskBatchSummary(int count);

  /// No description provided for @aiTaskBatchSub.
  ///
  /// In en, this message translates to:
  /// **'Saves to ledger and syncs immediately'**
  String get aiTaskBatchSub;

  /// No description provided for @aiTaskConfirmAllDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm all pending bills?'**
  String get aiTaskConfirmAllDialogTitle;

  /// No description provided for @aiTaskConfirmAllDialogBody.
  ///
  /// In en, this message translates to:
  /// **'{count} pending draft(s) will be written to your ledger and synced.'**
  String aiTaskConfirmAllDialogBody(int count);

  /// No description provided for @aiTaskStatusFailedBadge.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get aiTaskStatusFailedBadge;

  /// No description provided for @aiTaskStatusNoBillBadge.
  ///
  /// In en, this message translates to:
  /// **'No bill detected'**
  String get aiTaskStatusNoBillBadge;

  /// No description provided for @aiTaskStatusConfirmedBadge.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get aiTaskStatusConfirmedBadge;

  /// No description provided for @aiTaskStatusAutoBookedBadge.
  ///
  /// In en, this message translates to:
  /// **'Auto-saved'**
  String get aiTaskStatusAutoBookedBadge;

  /// No description provided for @aiTaskStatusDiscardedBadge.
  ///
  /// In en, this message translates to:
  /// **'Ignored'**
  String get aiTaskStatusDiscardedBadge;

  /// No description provided for @aiTaskStatusCancelledBadge.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get aiTaskStatusCancelledBadge;

  /// No description provided for @aiTaskNoBillReason.
  ///
  /// In en, this message translates to:
  /// **'No valid payment bill was detected in this input'**
  String get aiTaskNoBillReason;

  /// No description provided for @aiTaskDoneRetentionHint.
  ///
  /// In en, this message translates to:
  /// **'Kept locally for 7 days, then cleaned automatically'**
  String get aiTaskDoneRetentionHint;

  /// No description provided for @aiTaskBookedBills.
  ///
  /// In en, this message translates to:
  /// **'Transactions saved · {count}'**
  String aiTaskBookedBills(int count);

  /// No description provided for @aiTaskEmptyPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to review'**
  String get aiTaskEmptyPendingTitle;

  /// No description provided for @aiTaskEmptyPendingDescReview.
  ///
  /// In en, this message translates to:
  /// **'Recognized AI drafts will appear here for quick confirmation or editing.'**
  String get aiTaskEmptyPendingDescReview;

  /// No description provided for @aiTaskEmptyPendingDescAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto-save mode is active. Enable \"Review before saving\" in Smart Billing to hold results here.'**
  String get aiTaskEmptyPendingDescAuto;

  /// No description provided for @aiTaskEmptyRunningTitle.
  ///
  /// In en, this message translates to:
  /// **'No active recognition tasks'**
  String get aiTaskEmptyRunningTitle;

  /// No description provided for @aiTaskEmptyRunningDesc.
  ///
  /// In en, this message translates to:
  /// **'Enable \"Run silently in background\" to queue image or voice recognition without blocking the UI.'**
  String get aiTaskEmptyRunningDesc;

  /// No description provided for @aiTaskEmptyAnomalyTitle.
  ///
  /// In en, this message translates to:
  /// **'No issues'**
  String get aiTaskEmptyAnomalyTitle;

  /// No description provided for @aiTaskEmptyAnomalyDesc.
  ///
  /// In en, this message translates to:
  /// **'Timed-out, failed, or unrecognized items stay here so you can retry or record manually.'**
  String get aiTaskEmptyAnomalyDesc;

  /// No description provided for @aiTaskEmptyDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'No history in the last 7 days'**
  String get aiTaskEmptyDoneTitle;

  /// No description provided for @aiTaskEmptyDoneDesc.
  ///
  /// In en, this message translates to:
  /// **'Confirmed, auto-saved, and ignored tasks are kept locally for 7 days.'**
  String get aiTaskEmptyDoneDesc;

  /// No description provided for @aiTaskToastQueuedReview.
  ///
  /// In en, this message translates to:
  /// **'Queued in background; results will wait for review'**
  String get aiTaskToastQueuedReview;

  /// No description provided for @aiTaskToastQueuedAuto.
  ///
  /// In en, this message translates to:
  /// **'Queued in background; will auto-save and notify you'**
  String get aiTaskToastQueuedAuto;

  /// No description provided for @aiTaskToastConfirmedCount.
  ///
  /// In en, this message translates to:
  /// **'Saved {count} bill(s)'**
  String aiTaskToastConfirmedCount(int count);

  /// No description provided for @aiTaskToastConfirmedPartial.
  ///
  /// In en, this message translates to:
  /// **'Saved {confirmed}, skipped {skipped} needing attention'**
  String aiTaskToastConfirmedPartial(int confirmed, int skipped);

  /// No description provided for @aiTaskToastDiscarded.
  ///
  /// In en, this message translates to:
  /// **'Ignored and cleaned staged media'**
  String get aiTaskToastDiscarded;

  /// No description provided for @aiTaskToastRetried.
  ///
  /// In en, this message translates to:
  /// **'Re-queued for recognition'**
  String get aiTaskToastRetried;

  /// No description provided for @aiTaskToastRetryMediaMissing.
  ///
  /// In en, this message translates to:
  /// **'Original media is no longer available'**
  String get aiTaskToastRetryMediaMissing;

  /// No description provided for @aiTaskToastCancelled.
  ///
  /// In en, this message translates to:
  /// **'Recognition task cancelled'**
  String get aiTaskToastCancelled;

  /// No description provided for @aiTaskToastDoneCleared.
  ///
  /// In en, this message translates to:
  /// **'History cleared'**
  String get aiTaskToastDoneCleared;

  /// No description provided for @aiTaskToastPendingReady.
  ///
  /// In en, this message translates to:
  /// **'AI finished: {count} bill(s) ready to review'**
  String aiTaskToastPendingReady(int count);

  /// No description provided for @aiTaskToastAutoBooked.
  ///
  /// In en, this message translates to:
  /// **'Auto-saved in background: {amount}'**
  String aiTaskToastAutoBooked(String amount);

  /// No description provided for @aiTaskToastFailed.
  ///
  /// In en, this message translates to:
  /// **'Background recognition failed; retry in Task Center'**
  String get aiTaskToastFailed;

  /// No description provided for @aiTaskEditorBannerVoice.
  ///
  /// In en, this message translates to:
  /// **'Transcript: {text}'**
  String aiTaskEditorBannerVoice(String text);

  /// No description provided for @aiTaskEditorBannerImage.
  ///
  /// In en, this message translates to:
  /// **'{source} receipt attached automatically on save'**
  String aiTaskEditorBannerImage(String source);

  /// No description provided for @aiTaskEditorBannerText.
  ///
  /// In en, this message translates to:
  /// **'Source text: {text}'**
  String aiTaskEditorBannerText(String text);

  /// No description provided for @aiTaskNotifyChannelName.
  ///
  /// In en, this message translates to:
  /// **'AI Recognition Tasks'**
  String get aiTaskNotifyChannelName;

  /// No description provided for @aiTaskNotifyChannelDesc.
  ///
  /// In en, this message translates to:
  /// **'Background AI progress, pending reviews, and auto-book results'**
  String get aiTaskNotifyChannelDesc;

  /// No description provided for @aiTaskBgServiceTitle.
  ///
  /// In en, this message translates to:
  /// **'BeeCount is recognizing bills'**
  String get aiTaskBgServiceTitle;

  /// No description provided for @aiTaskBgServiceBody.
  ///
  /// In en, this message translates to:
  /// **'{count} task(s) remaining in background queue'**
  String aiTaskBgServiceBody(int count);

  /// No description provided for @aiTaskNotifyPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'{count} AI bill(s) to confirm'**
  String aiTaskNotifyPendingTitle(int count);

  /// No description provided for @aiTaskNotifyPendingBody.
  ///
  /// In en, this message translates to:
  /// **'{amount} · {note}. Tap to review in Task Center'**
  String aiTaskNotifyPendingBody(String amount, String note);

  /// No description provided for @aiTaskNotifyTapToReview.
  ///
  /// In en, this message translates to:
  /// **'Tap to review in AI Task Center'**
  String get aiTaskNotifyTapToReview;

  /// No description provided for @aiTaskNotifyIosPausedTitle.
  ///
  /// In en, this message translates to:
  /// **'Background recognition paused'**
  String get aiTaskNotifyIosPausedTitle;

  /// No description provided for @aiTaskNotifyIosPausedBody.
  ///
  /// In en, this message translates to:
  /// **'Open BeeCount to automatically resume remaining AI tasks'**
  String get aiTaskNotifyIosPausedBody;

  /// No description provided for @aiTaskErrorInterrupted.
  ///
  /// In en, this message translates to:
  /// **'Interrupted while the app was closed. Tap Retry to run again.'**
  String get aiTaskErrorInterrupted;

  /// No description provided for @aiTaskErrorMediaMissing.
  ///
  /// In en, this message translates to:
  /// **'Original image or audio file is missing'**
  String get aiTaskErrorMediaMissing;

  /// No description provided for @aiTaskAccountUnmatched.
  ///
  /// In en, this message translates to:
  /// **'No account'**
  String get aiTaskAccountUnmatched;

  /// No description provided for @storageAiTaskCache.
  ///
  /// In en, this message translates to:
  /// **'AI task cache'**
  String get storageAiTaskCache;

  /// No description provided for @storageClearAiTaskCacheMessage.
  ///
  /// In en, this message translates to:
  /// **'Clears finished or expired AI task files ({size}). Active and pending tasks are kept safe.'**
  String storageClearAiTaskCacheMessage(String size);

  /// No description provided for @accountTypeDeposit.
  ///
  /// In en, this message translates to:
  /// **'Fixed Deposit'**
  String get accountTypeDeposit;

  /// No description provided for @loanOverpayment.
  ///
  /// In en, this message translates to:
  /// **'Loan Overpayment'**
  String get loanOverpayment;

  /// No description provided for @accountGroupDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily Funds'**
  String get accountGroupDaily;

  /// No description provided for @accountGroupLiability.
  ///
  /// In en, this message translates to:
  /// **'Credit & Debt'**
  String get accountGroupLiability;

  /// No description provided for @accountGroupInvestment.
  ///
  /// In en, this message translates to:
  /// **'Investments & Savings'**
  String get accountGroupInvestment;

  /// No description provided for @accountGroupFixedReceivable.
  ///
  /// In en, this message translates to:
  /// **'Fixed & Receivable'**
  String get accountGroupFixedReceivable;

  /// No description provided for @accountExcludeFromTotal.
  ///
  /// In en, this message translates to:
  /// **'Exclude from total assets'**
  String get accountExcludeFromTotal;

  /// No description provided for @accountExcludeFromTotalDesc.
  ///
  /// In en, this message translates to:
  /// **'Excluded from net worth, total assets/liabilities, composition, and trends. Recording and transfers still work.'**
  String get accountExcludeFromTotalDesc;

  /// No description provided for @accountExcludedTag.
  ///
  /// In en, this message translates to:
  /// **'Excluded'**
  String get accountExcludedTag;

  /// No description provided for @accountExcludedSummaryCount.
  ///
  /// In en, this message translates to:
  /// **'{count} account(s) excluded from net worth'**
  String accountExcludedSummaryCount(int count);

  /// No description provided for @accountGroupHasExcluded.
  ///
  /// In en, this message translates to:
  /// **'Contains excluded'**
  String get accountGroupHasExcluded;

  /// No description provided for @accountMoreAccountsCount.
  ///
  /// In en, this message translates to:
  /// **'More +{count}'**
  String accountMoreAccountsCount(int count);

  /// No description provided for @accountGroupCollapsedHint.
  ///
  /// In en, this message translates to:
  /// **'Collapsed by default'**
  String get accountGroupCollapsedHint;

  /// No description provided for @accountReconcileUpdateMarketValue.
  ///
  /// In en, this message translates to:
  /// **'Update Value'**
  String get accountReconcileUpdateMarketValue;

  /// No description provided for @accountReconcileUpdateValuation.
  ///
  /// In en, this message translates to:
  /// **'Update Valuation'**
  String get accountReconcileUpdateValuation;

  /// No description provided for @accountReconcileUpdateDebt.
  ///
  /// In en, this message translates to:
  /// **'Update Debt'**
  String get accountReconcileUpdateDebt;

  /// No description provided for @accountReconcileAdjustBalance.
  ///
  /// In en, this message translates to:
  /// **'Reconcile'**
  String get accountReconcileAdjustBalance;

  /// No description provided for @accountReconcileActionRepay.
  ///
  /// In en, this message translates to:
  /// **'Repay / Transfer'**
  String get accountReconcileActionRepay;

  /// No description provided for @accountReconcileActionCollect.
  ///
  /// In en, this message translates to:
  /// **'Collect / Lend'**
  String get accountReconcileActionCollect;

  /// No description provided for @accountReconcileTargetLedger.
  ///
  /// In en, this message translates to:
  /// **'Ledger: {name}'**
  String accountReconcileTargetLedger(String name);

  /// No description provided for @accountReconcileSelectLedger.
  ///
  /// In en, this message translates to:
  /// **'Record adjustment in ledger'**
  String get accountReconcileSelectLedger;

  /// No description provided for @accountReconcileCategoryChip.
  ///
  /// In en, this message translates to:
  /// **'Category: {name}'**
  String accountReconcileCategoryChip(String name);

  /// No description provided for @accountReconcileExcludeStats.
  ///
  /// In en, this message translates to:
  /// **'Exclude from income/expense'**
  String get accountReconcileExcludeStats;

  /// No description provided for @accountReconcileExcludeBudget.
  ///
  /// In en, this message translates to:
  /// **'Exclude from budget'**
  String get accountReconcileExcludeBudget;

  /// No description provided for @accountReconcileLoanInputHint.
  ///
  /// In en, this message translates to:
  /// **'Enter remaining debt as a positive amount (stored internally as a liability).'**
  String get accountReconcileLoanInputHint;

  /// No description provided for @accountReconcileLoanOverpayNotice.
  ///
  /// In en, this message translates to:
  /// **'This loan now has a positive balance ({amount}), counted as an asset without offsetting other liabilities.'**
  String accountReconcileLoanOverpayNotice(String amount);

  /// No description provided for @accountBalanceAdjustmentNote.
  ///
  /// In en, this message translates to:
  /// **'Balance adjustment: {oldBalance} → {newBalance}'**
  String accountBalanceAdjustmentNote(String oldBalance, String newBalance);

  /// No description provided for @accountTypeSwitchAssetOnlyHint.
  ///
  /// In en, this message translates to:
  /// **'Asset types can be freely switched; cross-switching with liability types is disabled.'**
  String get accountTypeSwitchAssetOnlyHint;

  /// No description provided for @accountTypeSwitchLiabilityOnlyHint.
  ///
  /// In en, this message translates to:
  /// **'Liability types cannot switch directly to asset types.'**
  String get accountTypeSwitchLiabilityOnlyHint;

  /// No description provided for @accountLegacyFlowBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Upgrade check: {count} historical transaction(s) detected ({delta})'**
  String accountLegacyFlowBannerTitle(int count, String delta);

  /// No description provided for @accountLegacyFlowBannerBody.
  ///
  /// In en, this message translates to:
  /// **'Cloud sync is active, so opening balance was not modified silently. Choose how to reconcile this former valuation account:'**
  String get accountLegacyFlowBannerBody;

  /// No description provided for @accountLegacyFlowKeepOld.
  ///
  /// In en, this message translates to:
  /// **'Keep {amount}'**
  String accountLegacyFlowKeepOld(String amount);

  /// No description provided for @accountLegacyFlowRecalc.
  ///
  /// In en, this message translates to:
  /// **'Use flows ({amount})'**
  String accountLegacyFlowRecalc(String amount);

  /// No description provided for @accountSharedBalanceHidden.
  ///
  /// In en, this message translates to:
  /// **'Shared account'**
  String get accountSharedBalanceHidden;

  /// No description provided for @accountReconcileCreateDescExcludeBoth.
  ///
  /// In en, this message translates to:
  /// **'Also records a \"{category}\" transaction for audit history, excluded from income/expense and budget statistics.'**
  String accountReconcileCreateDescExcludeBoth(String category);

  /// No description provided for @accountReconcileCreateDescExcludeStats.
  ///
  /// In en, this message translates to:
  /// **'Also records a \"{category}\" transaction, excluded from income/expense statistics but included in budgets.'**
  String accountReconcileCreateDescExcludeStats(String category);

  /// No description provided for @accountReconcileCreateDescExcludeBudget.
  ///
  /// In en, this message translates to:
  /// **'Also records a \"{category}\" transaction, included in income/expense statistics but excluded from budgets.'**
  String accountReconcileCreateDescExcludeBudget(String category);

  /// No description provided for @accountReconcileCreateDescIncludeBoth.
  ///
  /// In en, this message translates to:
  /// **'Also records a \"{category}\" transaction, included in income/expense and budget statistics.'**
  String accountReconcileCreateDescIncludeBoth(String category);

  /// No description provided for @accountReconcileNoWritableLedgerHint.
  ///
  /// In en, this message translates to:
  /// **'No owned ledger available. Only balance-only updates are supported until you create a personal ledger.'**
  String get accountReconcileNoWritableLedgerHint;

  /// No description provided for @accountDetailNoOwnedLedgerHint.
  ///
  /// In en, this message translates to:
  /// **'No owned ledger available. Please create a personal ledger before recording transactions for this account.'**
  String get accountDetailNoOwnedLedgerHint;

  /// No description provided for @accountIncludedInNetWorth.
  ///
  /// In en, this message translates to:
  /// **'Included in net worth, total assets/liabilities, composition, and net worth trends.'**
  String get accountIncludedInNetWorth;

  /// No description provided for @v4AssetsHiddenAllExcluded.
  ///
  /// In en, this message translates to:
  /// **'All hidden accounts below are excluded from net worth.'**
  String get v4AssetsHiddenAllExcluded;

  /// No description provided for @v4AssetsHiddenPartialIncluded.
  ///
  /// In en, this message translates to:
  /// **'Hidden accounts not marked as excluded remain included in net worth.'**
  String get v4AssetsHiddenPartialIncluded;

  /// No description provided for @widgetGuideExpand.
  ///
  /// In en, this message translates to:
  /// **'Show steps'**
  String get widgetGuideExpand;

  /// No description provided for @widgetGuideCollapse.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get widgetGuideCollapse;

  /// No description provided for @widgetAndroidRomTip.
  ///
  /// In en, this message translates to:
  /// **'Xiaomi HyperOS / MIUI tip: if BeeCount is not on the first tab, tap \"All\" at top-right and scroll to \"Android widgets\".'**
  String get widgetAndroidRomTip;

  /// No description provided for @widgetCategoryAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get widgetCategoryAll;

  /// No description provided for @widgetCategoryFlow.
  ///
  /// In en, this message translates to:
  /// **'Cash Flow'**
  String get widgetCategoryFlow;

  /// No description provided for @widgetCategoryAsset.
  ///
  /// In en, this message translates to:
  /// **'Assets & Budget'**
  String get widgetCategoryAsset;

  /// No description provided for @widgetCategoryHabit.
  ///
  /// In en, this message translates to:
  /// **'Quick & Habits'**
  String get widgetCategoryHabit;

  /// No description provided for @widgetHotzoneGlance.
  ///
  /// In en, this message translates to:
  /// **'Tap left for expense · right for income'**
  String get widgetHotzoneGlance;

  /// No description provided for @widgetHotzoneQuickAdd.
  ///
  /// In en, this message translates to:
  /// **'Tap card to add an expense'**
  String get widgetHotzoneQuickAdd;

  /// No description provided for @widgetHotzoneDashboard.
  ///
  /// In en, this message translates to:
  /// **'Tap top for details · bottom button to add'**
  String get widgetHotzoneDashboard;

  /// No description provided for @widgetHotzoneNetWorth.
  ///
  /// In en, this message translates to:
  /// **'Tap to open assets overview'**
  String get widgetHotzoneNetWorth;

  /// No description provided for @widgetHotzoneBudget.
  ///
  /// In en, this message translates to:
  /// **'Tap to open budget details'**
  String get widgetHotzoneBudget;

  /// No description provided for @widgetHotzoneRecent.
  ///
  /// In en, this message translates to:
  /// **'Tap to view transactions'**
  String get widgetHotzoneRecent;

  /// No description provided for @widgetHotzoneRhythm.
  ///
  /// In en, this message translates to:
  /// **'Tap to view insights'**
  String get widgetHotzoneRhythm;

  /// No description provided for @widgetHotzoneBeeTrail.
  ///
  /// In en, this message translates to:
  /// **'Tap to record and light today\'s hex'**
  String get widgetHotzoneBeeTrail;

  /// No description provided for @widgetStageWallpaper.
  ///
  /// In en, this message translates to:
  /// **'Wallpaper'**
  String get widgetStageWallpaper;

  /// No description provided for @widgetStageWhite.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get widgetStageWhite;

  /// No description provided for @widgetGridLabel.
  ///
  /// In en, this message translates to:
  /// **'Grid {grid}'**
  String widgetGridLabel(String grid);

  /// No description provided for @widgetRhythmLess.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get widgetRhythmLess;

  /// No description provided for @widgetRhythmMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get widgetRhythmMore;

  /// No description provided for @widgetBeeTrailActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get widgetBeeTrailActive;

  /// No description provided for @widgetRecentCount.
  ///
  /// In en, this message translates to:
  /// **'Last {count}'**
  String widgetRecentCount(int count);

  /// No description provided for @widgetBudgetDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{days}d left'**
  String widgetBudgetDaysLeft(int days);

  /// No description provided for @assetCompositionByType.
  ///
  /// In en, this message translates to:
  /// **'By type'**
  String get assetCompositionByType;

  /// No description provided for @assetCompositionByGroup.
  ///
  /// In en, this message translates to:
  /// **'By group'**
  String get assetCompositionByGroup;

  /// No description provided for @assetCompositionOtherCount.
  ///
  /// In en, this message translates to:
  /// **'Other ({count})'**
  String assetCompositionOtherCount(int count);

  /// No description provided for @assetCompositionGroupCount.
  ///
  /// In en, this message translates to:
  /// **'{count} groups'**
  String assetCompositionGroupCount(int count);

  /// No description provided for @aiTaskHomeBannerPendingWithAnomaly.
  ///
  /// In en, this message translates to:
  /// **'{anomalyCount} issue(s) also need attention · Tap to review'**
  String aiTaskHomeBannerPendingWithAnomaly(int anomalyCount);

  /// No description provided for @aiTaskBadgePendingAndAnomaly.
  ///
  /// In en, this message translates to:
  /// **'{pendingCount} pending · {anomalyCount} issue(s)'**
  String aiTaskBadgePendingAndAnomaly(int pendingCount, int anomalyCount);

  /// No description provided for @aiOnDeviceTestStatusPassed.
  ///
  /// In en, this message translates to:
  /// **'Passed'**
  String get aiOnDeviceTestStatusPassed;

  /// No description provided for @aiOnDeviceTestStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get aiOnDeviceTestStatusFailed;

  /// No description provided for @aiOnDeviceTestInputLabel.
  ///
  /// In en, this message translates to:
  /// **'Test Input'**
  String get aiOnDeviceTestInputLabel;

  /// No description provided for @aiOnDeviceTestOutputLabel.
  ///
  /// In en, this message translates to:
  /// **'Model Output'**
  String get aiOnDeviceTestOutputLabel;

  /// No description provided for @aiOnDeviceTestExpectedHint.
  ///
  /// In en, this message translates to:
  /// **'Expected: {expected}'**
  String aiOnDeviceTestExpectedHint(String expected);

  /// No description provided for @aiOnDeviceSpeechTestInput.
  ///
  /// In en, this message translates to:
  /// **'Built-in Chinese sample audio ({sample})'**
  String aiOnDeviceSpeechTestInput(String sample);

  /// No description provided for @aiOnDeviceVisionTestImageLabel.
  ///
  /// In en, this message translates to:
  /// **'224×224 solid color test image'**
  String get aiOnDeviceVisionTestImageLabel;

  /// No description provided for @accountReconcileLedgerLabel.
  ///
  /// In en, this message translates to:
  /// **'Target Ledger'**
  String get accountReconcileLedgerLabel;

  /// No description provided for @accountReconcileCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Adjustment Category'**
  String get accountReconcileCategoryLabel;

  /// No description provided for @accountReconcileSelectCategory.
  ///
  /// In en, this message translates to:
  /// **'Select Adjustment Category'**
  String get accountReconcileSelectCategory;

  /// No description provided for @aiSceneSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Models by Scenario'**
  String get aiSceneSectionTitle;

  /// No description provided for @aiSceneChat.
  ///
  /// In en, this message translates to:
  /// **'AI Chat'**
  String get aiSceneChat;

  /// No description provided for @aiSceneTextBookkeeping.
  ///
  /// In en, this message translates to:
  /// **'Text Bookkeeping'**
  String get aiSceneTextBookkeeping;

  /// No description provided for @aiSceneImageBookkeeping.
  ///
  /// In en, this message translates to:
  /// **'Image Bookkeeping'**
  String get aiSceneImageBookkeeping;

  /// No description provided for @aiSceneSpeechToText.
  ///
  /// In en, this message translates to:
  /// **'Speech to Text'**
  String get aiSceneSpeechToText;

  /// No description provided for @aiRouteLocalTag.
  ///
  /// In en, this message translates to:
  /// **'On-Device'**
  String get aiRouteLocalTag;

  /// No description provided for @aiRouteCloudTag.
  ///
  /// In en, this message translates to:
  /// **'Cloud'**
  String get aiRouteCloudTag;

  /// No description provided for @aiSpeechPipelineAllLocalNote.
  ///
  /// In en, this message translates to:
  /// **'Speech is transcribed and then parsed by the text bookkeeping model—both steps run on-device.'**
  String get aiSpeechPipelineAllLocalNote;

  /// No description provided for @aiSpeechPipelineMixedNote.
  ///
  /// In en, this message translates to:
  /// **'Speech is transcribed via {speechTarget}, then bills are extracted via {textTarget}.'**
  String aiSpeechPipelineMixedNote(String speechTarget, String textTarget);

  /// No description provided for @aiSettingsTaskCenterTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Task Center'**
  String get aiSettingsTaskCenterTitle;

  /// No description provided for @aiSettingsTaskCenterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View bookkeeping tasks and chat progress'**
  String get aiSettingsTaskCenterSubtitle;

  /// No description provided for @aiSettingsTaskCenterActiveCount.
  ///
  /// In en, this message translates to:
  /// **'{count} conversation(s) need attention'**
  String aiSettingsTaskCenterActiveCount(int count);

  /// No description provided for @aiSettingsProviderManageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Discover models and test connections'**
  String get aiSettingsProviderManageSubtitle;

  /// No description provided for @aiSettingsProviderConfiguredCount.
  ///
  /// In en, this message translates to:
  /// **'{count} configured'**
  String aiSettingsProviderConfiguredCount(int count);

  /// No description provided for @aiScenePickerChatNote.
  ///
  /// In en, this message translates to:
  /// **'Ledger queries require tool calling. On-device models may respond more slowly.'**
  String get aiScenePickerChatNote;

  /// No description provided for @aiScenePickerTextNote.
  ///
  /// In en, this message translates to:
  /// **'Used for quick text bookkeeping, notifications, and bill extraction after transcription.'**
  String get aiScenePickerTextNote;

  /// No description provided for @aiScenePickerVisionNote.
  ///
  /// In en, this message translates to:
  /// **'Used for gallery, camera, and screenshot recognition.'**
  String get aiScenePickerVisionNote;

  /// No description provided for @aiScenePickerSpeechNote.
  ///
  /// In en, this message translates to:
  /// **'Transcribed text is then passed to Text Bookkeeping for bill extraction.'**
  String get aiScenePickerSpeechNote;

  /// No description provided for @aiSceneManageProvidersAction.
  ///
  /// In en, this message translates to:
  /// **'Manage Providers & Models'**
  String get aiSceneManageProvidersAction;

  /// No description provided for @aiSceneModelCapLedgerTools.
  ///
  /// In en, this message translates to:
  /// **'Ledger Tools'**
  String get aiSceneModelCapLedgerTools;

  /// No description provided for @aiSceneModelCapThinking.
  ///
  /// In en, this message translates to:
  /// **'Adjustable Thinking'**
  String get aiSceneModelCapThinking;

  /// No description provided for @aiSceneModelCapUnverified.
  ///
  /// In en, this message translates to:
  /// **'Capabilities Unverified'**
  String get aiSceneModelCapUnverified;

  /// No description provided for @aiSceneModelCapChatOnly.
  ///
  /// In en, this message translates to:
  /// **'Chat only, no ledger queries'**
  String get aiSceneModelCapChatOnly;

  /// No description provided for @aiSceneModelSelectedToast.
  ///
  /// In en, this message translates to:
  /// **'{scene} set to {model}'**
  String aiSceneModelSelectedToast(String scene, String model);

  /// No description provided for @aiSceneConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Use {provider} for {scene}?'**
  String aiSceneConsentTitle(String provider, String scene);

  /// No description provided for @aiSceneConsentChatBody.
  ///
  /// In en, this message translates to:
  /// **'Your questions and the ledger data needed to answer them will be sent to this provider. Data is processed by this provider and may incur charges.'**
  String get aiSceneConsentChatBody;

  /// No description provided for @aiSceneConsentTextBody.
  ///
  /// In en, this message translates to:
  /// **'Text to be extracted—including transcribed speech—will be sent to this provider. Data is processed by this provider and may incur charges.'**
  String get aiSceneConsentTextBody;

  /// No description provided for @aiSceneConsentVisionBody.
  ///
  /// In en, this message translates to:
  /// **'Images selected for recognition will be sent and may contain personal information. Data is processed by this provider and may incur charges.'**
  String get aiSceneConsentVisionBody;

  /// No description provided for @aiSceneConsentSpeechBody.
  ///
  /// In en, this message translates to:
  /// **'Audio recordings for transcription will be sent to this provider. Data is processed by this provider and may incur charges.'**
  String get aiSceneConsentSpeechBody;

  /// No description provided for @aiSceneConsentIncludeHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Include existing conversation'**
  String get aiSceneConsentIncludeHistoryTitle;

  /// No description provided for @aiSceneConsentIncludeHistorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'When off, starts a fresh context from this message'**
  String get aiSceneConsentIncludeHistorySubtitle;

  /// No description provided for @aiSceneConsentNoFallbackNote.
  ///
  /// In en, this message translates to:
  /// **'Will not automatically fall back to another provider. Declining keeps your current setting.'**
  String get aiSceneConsentNoFallbackNote;

  /// No description provided for @aiSceneConsentAgreeUse.
  ///
  /// In en, this message translates to:
  /// **'Agree & Use'**
  String get aiSceneConsentAgreeUse;

  /// No description provided for @aiSceneConsentAllowOnce.
  ///
  /// In en, this message translates to:
  /// **'Allow Once'**
  String get aiSceneConsentAllowOnce;

  /// No description provided for @aiProviderManageIntro.
  ///
  /// In en, this message translates to:
  /// **'Save multiple models under one provider and assign them by scenario.'**
  String get aiProviderManageIntro;

  /// No description provided for @aiProviderConfiguredSection.
  ///
  /// In en, this message translates to:
  /// **'Configured · {count}'**
  String aiProviderConfiguredSection(int count);

  /// No description provided for @aiProviderBuiltInSection.
  ///
  /// In en, this message translates to:
  /// **'Built-in'**
  String get aiProviderBuiltInSection;

  /// No description provided for @aiProviderModelsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} model(s)'**
  String aiProviderModelsCount(int count);

  /// No description provided for @aiProviderUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Not assigned'**
  String get aiProviderUnassigned;

  /// No description provided for @aiProviderGoConfigure.
  ///
  /// In en, this message translates to:
  /// **'Configure'**
  String get aiProviderGoConfigure;

  /// No description provided for @aiProviderAddAction.
  ///
  /// In en, this message translates to:
  /// **'Add Provider'**
  String get aiProviderAddAction;

  /// No description provided for @aiProviderPostAddNote.
  ///
  /// In en, this message translates to:
  /// **'After adding a provider, assign a scenario before it is used for chat or bookkeeping.'**
  String get aiProviderPostAddNote;

  /// No description provided for @aiProviderHelpAction.
  ///
  /// In en, this message translates to:
  /// **'How to configure a provider'**
  String get aiProviderHelpAction;

  /// No description provided for @aiProviderHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'How to Configure a Provider'**
  String get aiProviderHelpTitle;

  /// No description provided for @aiProviderHelpStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Choose a Provider'**
  String get aiProviderHelpStep1Title;

  /// No description provided for @aiProviderHelpStep1Body.
  ///
  /// In en, this message translates to:
  /// **'Pick a built-in template or enter the endpoint URL of your self-hosted service.'**
  String get aiProviderHelpStep1Body;

  /// No description provided for @aiProviderHelpStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Enter API Key'**
  String get aiProviderHelpStep2Title;

  /// No description provided for @aiProviderHelpStep2Body.
  ///
  /// In en, this message translates to:
  /// **'Get an API Key from your chosen platform, verify the URL, and test the connection.'**
  String get aiProviderHelpStep2Body;

  /// No description provided for @aiProviderHelpStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Discover & Test Models'**
  String get aiProviderHelpStep3Title;

  /// No description provided for @aiProviderHelpStep3Body.
  ///
  /// In en, this message translates to:
  /// **'Filter by capability. For ledger queries, pick a model that supports tool calling.'**
  String get aiProviderHelpStep3Body;

  /// No description provided for @aiProviderHelpStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Assign Scenarios'**
  String get aiProviderHelpStep4Title;

  /// No description provided for @aiProviderHelpStep4Body.
  ///
  /// In en, this message translates to:
  /// **'After saving, assign models separately for chat and the three bookkeeping scenarios.'**
  String get aiProviderHelpStep4Body;

  /// No description provided for @aiProviderHelpPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Connection tests never send ledger data. Review what will be shared before using a cloud model.'**
  String get aiProviderHelpPrivacyNote;

  /// No description provided for @aiProviderLegacyBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'A legacy configuration is unavailable'**
  String get aiProviderLegacyBannerTitle;

  /// No description provided for @aiProviderLegacyBannerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Original settings kept; no requests were sent'**
  String get aiProviderLegacyBannerSubtitle;

  /// No description provided for @aiProviderLegacyDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Legacy Configuration Unavailable'**
  String get aiProviderLegacyDialogTitle;

  /// No description provided for @aiProviderLegacyDialogBody.
  ///
  /// In en, this message translates to:
  /// **'This service is unavailable in the current version. Your original configuration and chat history are preserved, no requests were made, and no provider was switched automatically.'**
  String get aiProviderLegacyDialogBody;

  /// No description provided for @aiProviderLegacyChooseOther.
  ///
  /// In en, this message translates to:
  /// **'Choose Another Model'**
  String get aiProviderLegacyChooseOther;

  /// No description provided for @aiProviderLibraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Provider'**
  String get aiProviderLibraryTitle;

  /// No description provided for @aiProviderLibrarySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name, e.g. Qwen, Kimi'**
  String get aiProviderLibrarySearchHint;

  /// No description provided for @aiProviderCustomName.
  ///
  /// In en, this message translates to:
  /// **'Custom Provider'**
  String get aiProviderCustomName;

  /// No description provided for @aiProviderCustomSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Standard chat API or self-hosted service'**
  String get aiProviderCustomSubtitle;

  /// No description provided for @aiProviderPresetSection.
  ///
  /// In en, this message translates to:
  /// **'Built-in Templates · {count}'**
  String aiProviderPresetSection(int count);

  /// No description provided for @aiProviderSectionDomestic.
  ///
  /// In en, this message translates to:
  /// **'Domestic Providers'**
  String get aiProviderSectionDomestic;

  /// No description provided for @aiProviderSectionInternational.
  ///
  /// In en, this message translates to:
  /// **'International Providers'**
  String get aiProviderSectionInternational;

  /// No description provided for @aiProviderAlreadyAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get aiProviderAlreadyAdded;

  /// No description provided for @aiProviderNoMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'No matching templates'**
  String get aiProviderNoMatchTitle;

  /// No description provided for @aiProviderNoMatchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use Custom Provider below instead'**
  String get aiProviderNoMatchSubtitle;

  /// No description provided for @aiProviderTemplateNote.
  ///
  /// In en, this message translates to:
  /// **'Templates prefill endpoint URLs only and do not include API keys or free quotas.'**
  String get aiProviderTemplateNote;

  /// No description provided for @aiProviderTextModelHint.
  ///
  /// In en, this message translates to:
  /// **'Enter text model ID'**
  String get aiProviderTextModelHint;

  /// No description provided for @aiProviderVisionModelHint.
  ///
  /// In en, this message translates to:
  /// **'Enter image model ID'**
  String get aiProviderVisionModelHint;

  /// No description provided for @aiProviderSpeechModelHint.
  ///
  /// In en, this message translates to:
  /// **'Enter speech model ID'**
  String get aiProviderSpeechModelHint;

  /// No description provided for @aiProviderTestConnection.
  ///
  /// In en, this message translates to:
  /// **'Test Connection'**
  String get aiProviderTestConnection;

  /// No description provided for @aiProviderTestingConnection.
  ///
  /// In en, this message translates to:
  /// **'Testing…'**
  String get aiProviderTestingConnection;

  /// No description provided for @aiProviderConnectSuccess.
  ///
  /// In en, this message translates to:
  /// **'Connected. You can now discover and test models.'**
  String get aiProviderConnectSuccess;

  /// No description provided for @aiProviderConnectFailed.
  ///
  /// In en, this message translates to:
  /// **'Connection failed. Check the endpoint URL, API key, or network.'**
  String get aiProviderConnectFailed;

  /// No description provided for @aiProviderSyntheticTestNote.
  ///
  /// In en, this message translates to:
  /// **'Connection tests send a synthetic request (small usage fee may apply) and never send ledger data.'**
  String get aiProviderSyntheticTestNote;

  /// No description provided for @aiProviderSavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved to Provider Management'**
  String get aiProviderSavedTitle;

  /// No description provided for @aiProviderSavedSummary.
  ///
  /// In en, this message translates to:
  /// **'Saved {count} model(s). Scenario assignments are unchanged.'**
  String aiProviderSavedSummary(int count);

  /// No description provided for @aiProviderAssignLater.
  ///
  /// In en, this message translates to:
  /// **'Assign Later'**
  String get aiProviderAssignLater;

  /// No description provided for @aiProviderChooseUsage.
  ///
  /// In en, this message translates to:
  /// **'Choose Scenarios'**
  String get aiProviderChooseUsage;

  /// No description provided for @aiProviderInUseTitle.
  ///
  /// In en, this message translates to:
  /// **'Model In Use'**
  String get aiProviderInUseTitle;

  /// No description provided for @aiProviderInUseBody.
  ///
  /// In en, this message translates to:
  /// **'Reassign the scenario in AI Assistant first. Removing a model will never automatically redirect data to another provider.'**
  String get aiProviderInUseBody;

  /// No description provided for @aiProviderDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String aiProviderDeleteConfirmTitle(String name);

  /// No description provided for @aiProviderDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This provider and its saved models will be removed. Existing chat history will be kept.'**
  String get aiProviderDeleteConfirmBody;

  /// No description provided for @aiModelDiscoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Discover Models'**
  String get aiModelDiscoveryTitle;

  /// No description provided for @aiModelDiscoveryEntrySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fetch model list or enter an ID manually'**
  String get aiModelDiscoveryEntrySubtitle;

  /// No description provided for @aiModelDiscoverySelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String aiModelDiscoverySelectedCount(int count);

  /// No description provided for @aiModelDiscoverySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name or model ID'**
  String get aiModelDiscoverySearchHint;

  /// No description provided for @aiModelFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get aiModelFilterAll;

  /// No description provided for @aiModelFilterTools.
  ///
  /// In en, this message translates to:
  /// **'Ledger Tools'**
  String get aiModelFilterTools;

  /// No description provided for @aiModelFilterThinking.
  ///
  /// In en, this message translates to:
  /// **'Thinking'**
  String get aiModelFilterThinking;

  /// No description provided for @aiModelFilterVision.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get aiModelFilterVision;

  /// No description provided for @aiModelFilterSpeech.
  ///
  /// In en, this message translates to:
  /// **'Speech'**
  String get aiModelFilterSpeech;

  /// No description provided for @aiModelDiscoveryFetching.
  ///
  /// In en, this message translates to:
  /// **'Fetching models…'**
  String get aiModelDiscoveryFetching;

  /// No description provided for @aiModelDiscoveryFresh.
  ///
  /// In en, this message translates to:
  /// **'Updated just now'**
  String get aiModelDiscoveryFresh;

  /// No description provided for @aiModelDiscoveryLastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated {time}'**
  String aiModelDiscoveryLastUpdated(String time);

  /// No description provided for @aiModelDiscoveryEndpointHint.
  ///
  /// In en, this message translates to:
  /// **'You can enter an endpoint ID manually'**
  String get aiModelDiscoveryEndpointHint;

  /// No description provided for @aiModelDiscoveryCachedFallback.
  ///
  /// In en, this message translates to:
  /// **'Using cached list'**
  String get aiModelDiscoveryCachedFallback;

  /// No description provided for @aiModelDiscoveryRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get aiModelDiscoveryRefresh;

  /// No description provided for @aiModelDiscoveryUnavailableNotice.
  ///
  /// In en, this message translates to:
  /// **'Model list is temporarily unavailable. Retry or tap the top-right button to add a model manually.'**
  String get aiModelDiscoveryUnavailableNotice;

  /// No description provided for @aiModelDiscoveryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No matching models'**
  String get aiModelDiscoveryEmptyTitle;

  /// No description provided for @aiModelDiscoveryNote.
  ///
  /// In en, this message translates to:
  /// **'Ledger queries require tool calling. A listed model may not be enabled for your key—test it before assigning.'**
  String get aiModelDiscoveryNote;

  /// No description provided for @aiModelDiscoveryDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get aiModelDiscoveryDone;

  /// No description provided for @aiModelDiscoveryDoneCount.
  ///
  /// In en, this message translates to:
  /// **'Done · {count}'**
  String aiModelDiscoveryDoneCount(int count);

  /// No description provided for @aiModelManualAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Model Manually'**
  String get aiModelManualAddTitle;

  /// No description provided for @aiModelManualAddAction.
  ///
  /// In en, this message translates to:
  /// **'Enter Model ID Manually'**
  String get aiModelManualAddAction;

  /// No description provided for @aiModelManualIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Model or Endpoint ID'**
  String get aiModelManualIdLabel;

  /// No description provided for @aiModelManualIdHint.
  ///
  /// In en, this message translates to:
  /// **'Enter full ID, e.g. ep-…'**
  String get aiModelManualIdHint;

  /// No description provided for @aiModelManualTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Model Type'**
  String get aiModelManualTypeLabel;

  /// No description provided for @aiModelManualTypeText.
  ///
  /// In en, this message translates to:
  /// **'Text Chat'**
  String get aiModelManualTypeText;

  /// No description provided for @aiModelManualTypeVision.
  ///
  /// In en, this message translates to:
  /// **'Image Recognition'**
  String get aiModelManualTypeVision;

  /// No description provided for @aiModelManualTypeSpeech.
  ///
  /// In en, this message translates to:
  /// **'Speech Transcription'**
  String get aiModelManualTypeSpeech;

  /// No description provided for @aiModelManualNote.
  ///
  /// In en, this message translates to:
  /// **'For unlisted or private models. Test capabilities after adding—tests never access real ledger data.'**
  String get aiModelManualNote;

  /// No description provided for @aiModelManualSubmit.
  ///
  /// In en, this message translates to:
  /// **'Add to Selected'**
  String get aiModelManualSubmit;

  /// No description provided for @aiModelManualInvalidId.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid model ID'**
  String get aiModelManualInvalidId;

  /// No description provided for @aiModelDiagTitle.
  ///
  /// In en, this message translates to:
  /// **'Model Diagnostics'**
  String get aiModelDiagTitle;

  /// No description provided for @aiModelDiagRunning.
  ///
  /// In en, this message translates to:
  /// **'Sending synthetic test request…'**
  String get aiModelDiagRunning;

  /// No description provided for @aiModelDiagText.
  ///
  /// In en, this message translates to:
  /// **'Text Request'**
  String get aiModelDiagText;

  /// No description provided for @aiModelDiagStream.
  ///
  /// In en, this message translates to:
  /// **'Streaming Reply'**
  String get aiModelDiagStream;

  /// No description provided for @aiModelDiagTools.
  ///
  /// In en, this message translates to:
  /// **'Ledger Tool Calling'**
  String get aiModelDiagTools;

  /// No description provided for @aiModelDiagThinking.
  ///
  /// In en, this message translates to:
  /// **'Model Thinking'**
  String get aiModelDiagThinking;

  /// No description provided for @aiModelDiagVision.
  ///
  /// In en, this message translates to:
  /// **'Image Recognition'**
  String get aiModelDiagVision;

  /// No description provided for @aiModelDiagSpeech.
  ///
  /// In en, this message translates to:
  /// **'Speech Recognition'**
  String get aiModelDiagSpeech;

  /// No description provided for @aiModelDiagPass.
  ///
  /// In en, this message translates to:
  /// **'Passed'**
  String get aiModelDiagPass;

  /// No description provided for @aiModelDiagUnverified.
  ///
  /// In en, this message translates to:
  /// **'Unverified'**
  String get aiModelDiagUnverified;

  /// No description provided for @aiModelDiagUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get aiModelDiagUnavailable;

  /// No description provided for @aiModelDiagLatency.
  ///
  /// In en, this message translates to:
  /// **'First token received in {seconds} s'**
  String aiModelDiagLatency(String seconds);

  /// No description provided for @aiModelDiagNoToolsNotice.
  ///
  /// In en, this message translates to:
  /// **'Tool calling unverified. Plain chat works; verify before running ledger queries.'**
  String get aiModelDiagNoToolsNotice;

  /// No description provided for @aiModelDiagNote.
  ///
  /// In en, this message translates to:
  /// **'Tests only use synthetic data. Actual response speed depends on your network and model.'**
  String get aiModelDiagNote;

  /// No description provided for @aiModelDiagRetest.
  ///
  /// In en, this message translates to:
  /// **'Test Again'**
  String get aiModelDiagRetest;

  /// No description provided for @aiModelTagChatOnly.
  ///
  /// In en, this message translates to:
  /// **'Text Only'**
  String get aiModelTagChatOnly;

  /// No description provided for @aiModelTagPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get aiModelTagPending;

  /// No description provided for @aiModelTagInUseTest.
  ///
  /// In en, this message translates to:
  /// **'In Use · Tap to test'**
  String get aiModelTagInUseTest;

  /// No description provided for @aiModelTagClickTest.
  ///
  /// In en, this message translates to:
  /// **'Tap to test capabilities'**
  String get aiModelTagClickTest;

  /// No description provided for @aiChatSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat Settings'**
  String get aiChatSettingsTitle;

  /// No description provided for @aiChatDefaultModelSection.
  ///
  /// In en, this message translates to:
  /// **'Default Chat Model'**
  String get aiChatDefaultModelSection;

  /// No description provided for @aiChatLocalSlowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Runs on-device; responses may be slower'**
  String get aiChatLocalSlowSubtitle;

  /// No description provided for @aiChatCanCallTools.
  ///
  /// In en, this message translates to:
  /// **'Supports ledger tools'**
  String get aiChatCanCallTools;

  /// No description provided for @aiChatOnlyPlainChat.
  ///
  /// In en, this message translates to:
  /// **'Plain chat only'**
  String get aiChatOnlyPlainChat;

  /// No description provided for @aiThinkingTitle.
  ///
  /// In en, this message translates to:
  /// **'Model Thinking'**
  String get aiThinkingTitle;

  /// No description provided for @aiThinkingOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get aiThinkingOff;

  /// No description provided for @aiThinkingFollowModel.
  ///
  /// In en, this message translates to:
  /// **'Follow Model'**
  String get aiThinkingFollowModel;

  /// No description provided for @aiThinkingOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get aiThinkingOn;

  /// No description provided for @aiThinkingFastLabel.
  ///
  /// In en, this message translates to:
  /// **'Fast'**
  String get aiThinkingFastLabel;

  /// No description provided for @aiThinkingModelDefaultLabel.
  ///
  /// In en, this message translates to:
  /// **'Model Default'**
  String get aiThinkingModelDefaultLabel;

  /// No description provided for @aiThinkingActiveLabel.
  ///
  /// In en, this message translates to:
  /// **'Thinking'**
  String get aiThinkingActiveLabel;

  /// No description provided for @aiThinkingNotAdjustable.
  ///
  /// In en, this message translates to:
  /// **'Not Adjustable'**
  String get aiThinkingNotAdjustable;

  /// No description provided for @aiThinkingUnsupportedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Not adjustable on this model'**
  String get aiThinkingUnsupportedSubtitle;

  /// No description provided for @aiThinkingFixedOnSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Thinking is always enabled on this model'**
  String get aiThinkingFixedOnSubtitle;

  /// No description provided for @aiThinkingOffSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Prioritize speed for everyday queries'**
  String get aiThinkingOffSubtitle;

  /// No description provided for @aiThinkingOnSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Complex questions may take longer'**
  String get aiThinkingOnSubtitle;

  /// No description provided for @aiThinkingOffDesc.
  ///
  /// In en, this message translates to:
  /// **'Disables extra reasoning. Best for everyday bookkeeping and quick lookups.'**
  String get aiThinkingOffDesc;

  /// No description provided for @aiThinkingFollowDesc.
  ///
  /// In en, this message translates to:
  /// **'Uses the provider\'s default behavior, which may enable thinking.'**
  String get aiThinkingFollowDesc;

  /// No description provided for @aiThinkingOnDesc.
  ///
  /// In en, this message translates to:
  /// **'Better for complex financial reviews; may increase wait time and cost.'**
  String get aiThinkingOnDesc;

  /// No description provided for @aiThinkingDepthNote.
  ///
  /// In en, this message translates to:
  /// **'Only adjusts model reasoning. The number of ledger query rounds is controlled by Execution Depth.'**
  String get aiThinkingDepthNote;

  /// No description provided for @aiThinkingEffortTitle.
  ///
  /// In en, this message translates to:
  /// **'Thinking Effort'**
  String get aiThinkingEffortTitle;

  /// No description provided for @aiThinkingEffortSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Applies only when thinking is enabled'**
  String get aiThinkingEffortSubtitle;

  /// No description provided for @aiThinkingEffortLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get aiThinkingEffortLow;

  /// No description provided for @aiThinkingEffortHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get aiThinkingEffortHigh;

  /// No description provided for @aiThinkingEffortMax.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get aiThinkingEffortMax;

  /// No description provided for @aiThinkingBookkeepingTitle.
  ///
  /// In en, this message translates to:
  /// **'Text Bookkeeping Thinking Mode'**
  String get aiThinkingBookkeepingTitle;

  /// No description provided for @aiThinkingBookkeepingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'For quick text, notifications, and post-transcription extraction'**
  String get aiThinkingBookkeepingSubtitle;

  /// No description provided for @aiChatOnceTip.
  ///
  /// In en, this message translates to:
  /// **'Temporarily switch model or thinking mode above the input bar—affects only your next message.'**
  String get aiChatOnceTip;

  /// No description provided for @aiChatOnceTitle.
  ///
  /// In en, this message translates to:
  /// **'Next Message Only'**
  String get aiChatOnceTitle;

  /// No description provided for @aiChatOnceNote.
  ///
  /// In en, this message translates to:
  /// **'Reverts to your defaults after sending. Bookkeeping models stay unchanged.'**
  String get aiChatOnceNote;

  /// No description provided for @aiChatOncePrefix.
  ///
  /// In en, this message translates to:
  /// **'Once · '**
  String get aiChatOncePrefix;

  /// No description provided for @aiChatOnceApply.
  ///
  /// In en, this message translates to:
  /// **'Use Once'**
  String get aiChatOnceApply;

  /// No description provided for @aiChatOnceReset.
  ///
  /// In en, this message translates to:
  /// **'Reset to Default'**
  String get aiChatOnceReset;

  /// No description provided for @aiChatOnceSettingsLabel.
  ///
  /// In en, this message translates to:
  /// **'This Message'**
  String get aiChatOnceSettingsLabel;

  /// No description provided for @aiChatSpeedBannerText.
  ///
  /// In en, this message translates to:
  /// **'On-device replies may be slow. You can choose a separate chat model.'**
  String get aiChatSpeedBannerText;

  /// No description provided for @aiChatSpeedBannerAction.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get aiChatSpeedBannerAction;

  /// No description provided for @aiContextWindowTitle.
  ///
  /// In en, this message translates to:
  /// **'Conversation History'**
  String get aiContextWindowTitle;

  /// No description provided for @aiContextWindowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Controls how much past chat is sent with each question'**
  String get aiContextWindowSubtitle;

  /// No description provided for @aiContextWindowNote.
  ///
  /// In en, this message translates to:
  /// **'Only controls sent context; local messages are never deleted. Auto mode compresses longer chats.'**
  String get aiContextWindowNote;

  /// No description provided for @aiContextWindowOnlyCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current Only'**
  String get aiContextWindowOnlyCurrent;

  /// No description provided for @aiContextWindowLast3.
  ///
  /// In en, this message translates to:
  /// **'Last 3 Turns'**
  String get aiContextWindowLast3;

  /// No description provided for @aiContextWindowLast6.
  ///
  /// In en, this message translates to:
  /// **'Last 6 Turns'**
  String get aiContextWindowLast6;

  /// No description provided for @aiContextWindowAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get aiContextWindowAuto;

  /// No description provided for @aiGenOptionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Generation Options'**
  String get aiGenOptionsTitle;

  /// No description provided for @aiGenOptionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Streaming, reply length, and timeout'**
  String get aiGenOptionsSubtitle;

  /// No description provided for @aiGenOptionsNote.
  ///
  /// In en, this message translates to:
  /// **'Applies only to future chat replies. Unsupported options are hidden automatically.'**
  String get aiGenOptionsNote;

  /// No description provided for @aiGenStreamTitle.
  ///
  /// In en, this message translates to:
  /// **'Streaming Output'**
  String get aiGenStreamTitle;

  /// No description provided for @aiGenStreamSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Display text incrementally as it generates when supported'**
  String get aiGenStreamSubtitle;

  /// No description provided for @aiGenMaxTokensTitle.
  ///
  /// In en, this message translates to:
  /// **'Max Final Reply · Tokens'**
  String get aiGenMaxTokensTitle;

  /// No description provided for @aiGenTimeoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Response Timeout'**
  String get aiGenTimeoutTitle;

  /// No description provided for @aiGenTimeoutSeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s'**
  String aiGenTimeoutSeconds(int seconds);

  /// No description provided for @aiGenTimeoutNote.
  ///
  /// In en, this message translates to:
  /// **'Auto timeout is recommended for extended thinking and on-device inference. Too short a limit may cut replies off.'**
  String get aiGenTimeoutNote;

  /// No description provided for @aiChatBookkeepingScopeNote.
  ///
  /// In en, this message translates to:
  /// **'Bookkeeping requests made in chat use the chat model. Quick bookkeeping is configured separately.'**
  String get aiChatBookkeepingScopeNote;

  /// No description provided for @aiChatRunBackgroundHint.
  ///
  /// In en, this message translates to:
  /// **'Continues if you leave this chat; come back anytime to view the result.'**
  String get aiChatRunBackgroundHint;

  /// No description provided for @aiChatRunBackHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get aiChatRunBackHome;

  /// No description provided for @aiChatRunViewTasks.
  ///
  /// In en, this message translates to:
  /// **'View Tasks'**
  String get aiChatRunViewTasks;

  /// No description provided for @aiChatRunReturnToChat.
  ///
  /// In en, this message translates to:
  /// **'Return to Chat'**
  String get aiChatRunReturnToChat;

  /// No description provided for @aiChatRunGoConfirm.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get aiChatRunGoConfirm;

  /// No description provided for @aiChatRunViewAnswer.
  ///
  /// In en, this message translates to:
  /// **'View Answer'**
  String get aiChatRunViewAnswer;

  /// No description provided for @aiChatRunStopAction.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get aiChatRunStopAction;

  /// No description provided for @aiChatRunRetryAction.
  ///
  /// In en, this message translates to:
  /// **'Regenerate'**
  String get aiChatRunRetryAction;

  /// No description provided for @aiChatRunStatusRunning.
  ///
  /// In en, this message translates to:
  /// **'Generating answer'**
  String get aiChatRunStatusRunning;

  /// No description provided for @aiChatRunStatusDone.
  ///
  /// In en, this message translates to:
  /// **'Answer ready'**
  String get aiChatRunStatusDone;

  /// No description provided for @aiChatRunStatusWait.
  ///
  /// In en, this message translates to:
  /// **'1 bookkeeping entry to confirm'**
  String get aiChatRunStatusWait;

  /// No description provided for @aiChatRunStatusStopped.
  ///
  /// In en, this message translates to:
  /// **'Answer stopped'**
  String get aiChatRunStatusStopped;

  /// No description provided for @aiChatRunStatusInterrupted.
  ///
  /// In en, this message translates to:
  /// **'Interrupted · tap to regenerate'**
  String get aiChatRunStatusInterrupted;

  /// No description provided for @aiChatRunStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed · tap to regenerate'**
  String get aiChatRunStatusFailed;

  /// No description provided for @aiChatRunStoppedNotice.
  ///
  /// In en, this message translates to:
  /// **'Stopped. Content received so far has been kept.'**
  String get aiChatRunStoppedNotice;

  /// No description provided for @aiChatRunInterruptedNotice.
  ///
  /// In en, this message translates to:
  /// **'Task interrupted. Your question and partial answer were kept and will not be resent automatically.'**
  String get aiChatRunInterruptedNotice;

  /// No description provided for @aiChatRunWriteWaitNote.
  ///
  /// In en, this message translates to:
  /// **'Stays pending if you leave and will never be saved automatically.'**
  String get aiChatRunWriteWaitNote;

  /// No description provided for @aiChatRunOsKillNote.
  ///
  /// In en, this message translates to:
  /// **'If the system suspends or terminates the app, unfinished answers will be marked interrupted.'**
  String get aiChatRunOsKillNote;

  /// No description provided for @aiChatRunClearActiveConfirm.
  ///
  /// In en, this message translates to:
  /// **'An answer is currently generating in this conversation. Clearing will stop the task. Continue?'**
  String get aiChatRunClearActiveConfirm;

  /// No description provided for @aiChatRunPrivacySummary.
  ///
  /// In en, this message translates to:
  /// **'AI Assistant · {ledger}'**
  String aiChatRunPrivacySummary(String ledger);

  /// No description provided for @annualSpecialBadge.
  ///
  /// In en, this message translates to:
  /// **'New Year Special'**
  String get annualSpecialBadge;

  /// No description provided for @annualSpecialReplayBadge.
  ///
  /// In en, this message translates to:
  /// **'3D Replay'**
  String get annualSpecialReplayBadge;

  /// No description provided for @annualSpecialHeadline.
  ///
  /// In en, this message translates to:
  /// **'Launch {year} 3D orbit journey'**
  String annualSpecialHeadline(int year);

  /// No description provided for @annualSpecialSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Revisit your year in 3D with music and a star map'**
  String get annualSpecialSubtitle;

  /// No description provided for @annualSpecialAction.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get annualSpecialAction;

  /// No description provided for @annualReportPreferences.
  ///
  /// In en, this message translates to:
  /// **'Annual report preferences'**
  String get annualReportPreferences;

  /// No description provided for @categoryChildTitle.
  ///
  /// In en, this message translates to:
  /// **'Add subcategory'**
  String get categoryChildTitle;

  /// No description provided for @categoryAddUnder.
  ///
  /// In en, this message translates to:
  /// **'Add a subcategory to {name}'**
  String categoryAddUnder(String name);

  /// No description provided for @categoryChildCount.
  ///
  /// In en, this message translates to:
  /// **'Subcategories · {count}'**
  String categoryChildCount(int count);

  /// No description provided for @categoryQuickExisting.
  ///
  /// In en, this message translates to:
  /// **'Already exists in {path}'**
  String categoryQuickExisting(String path);

  /// No description provided for @categoryQuickChanged.
  ///
  /// In en, this message translates to:
  /// **'Categories or usage changed. Check your selection again.'**
  String get categoryQuickChanged;

  /// No description provided for @categoryMoveExisting.
  ///
  /// In en, this message translates to:
  /// **'Move existing category here'**
  String get categoryMoveExisting;

  /// No description provided for @categoryMoveOut.
  ///
  /// In en, this message translates to:
  /// **'Make independent'**
  String get categoryMoveOut;

  /// No description provided for @categoryMoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Move category'**
  String get categoryMoveTitle;

  /// No description provided for @categoryMoveHint.
  ///
  /// In en, this message translates to:
  /// **'Entries stay linked. Past totals and budget usage may change.'**
  String get categoryMoveHint;

  /// No description provided for @categoryMoveBlocked.
  ///
  /// In en, this message translates to:
  /// **'Check subcategories, budgets, recurring entries or pending drafts first.'**
  String get categoryMoveBlocked;

  /// No description provided for @categoryActionScope.
  ///
  /// In en, this message translates to:
  /// **'All personal ledgers · direct entries only, excluding subcategories'**
  String get categoryActionScope;

  /// No description provided for @categoryHistoryPick.
  ///
  /// In en, this message translates to:
  /// **'Select entries in this ledger'**
  String get categoryHistoryPick;

  /// No description provided for @categoryHistoryAll.
  ///
  /// In en, this message translates to:
  /// **'Move all direct entries'**
  String get categoryHistoryAll;

  /// No description provided for @categoryClearScope.
  ///
  /// In en, this message translates to:
  /// **'This type only, across all personal ledgers. Selecting a parent also selects its children.'**
  String get categoryClearScope;

  /// No description provided for @categoryProtected.
  ///
  /// In en, this message translates to:
  /// **'Protected by budgets, recurring entries or pending drafts'**
  String get categoryProtected;

  /// No description provided for @categoryPendingDraft.
  ///
  /// In en, this message translates to:
  /// **'Pending drafts'**
  String get categoryPendingDraft;

  /// No description provided for @categoryImportPreview.
  ///
  /// In en, this message translates to:
  /// **'Review category changes'**
  String get categoryImportPreview;

  /// No description provided for @categoryPreviewSkip.
  ///
  /// In en, this message translates to:
  /// **'Keep existing'**
  String get categoryPreviewSkip;

  /// No description provided for @categoryPreviewAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get categoryPreviewAdd;

  /// No description provided for @categoryChildSortTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} · Sort subcategories'**
  String categoryChildSortTitle(String name);

  /// No description provided for @categorySortHint.
  ///
  /// In en, this message translates to:
  /// **'Recording uses “{mode}”. Switch to “Custom” to use this order.'**
  String categorySortHint(String mode);

  /// No description provided for @categoryOrderSaveError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save. Your changes are still here. Please try again.'**
  String get categoryOrderSaveError;

  /// No description provided for @categoryOrderRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry save'**
  String get categoryOrderRetry;

  /// No description provided for @categorySortUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get categorySortUp;

  /// No description provided for @categorySortDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get categorySortDown;

  /// No description provided for @tagSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search tags'**
  String get tagSearchHint;

  /// No description provided for @tagRuleCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 rule} other{{count} rules}}'**
  String tagRuleCount(int count);

  /// No description provided for @tagPinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get tagPinned;

  /// No description provided for @tagPin.
  ///
  /// In en, this message translates to:
  /// **'Pin tag'**
  String get tagPin;

  /// No description provided for @tagUnpin.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get tagUnpin;

  /// No description provided for @tagClearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get tagClearSearch;

  /// No description provided for @tagMatchAny.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get tagMatchAny;

  /// No description provided for @tagMatchAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get tagMatchAll;

  /// No description provided for @tagUntagged.
  ///
  /// In en, this message translates to:
  /// **'Untagged'**
  String get tagUntagged;

  /// No description provided for @tagAppend.
  ///
  /// In en, this message translates to:
  /// **'Append'**
  String get tagAppend;

  /// No description provided for @tagRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get tagRemove;

  /// No description provided for @tagReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace all'**
  String get tagReplace;

  /// No description provided for @tagClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear tags'**
  String get tagClearAll;

  /// No description provided for @tagChanged.
  ///
  /// In en, this message translates to:
  /// **'Tags or links changed. Review again.'**
  String get tagChanged;

  /// No description provided for @tagUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Update BeeCount Cloud and sync first.'**
  String get tagUpgrade;

  /// No description provided for @tagMerge.
  ///
  /// In en, this message translates to:
  /// **'Merge tags'**
  String get tagMerge;

  /// No description provided for @tagRules.
  ///
  /// In en, this message translates to:
  /// **'Recurring'**
  String get tagRules;

  /// No description provided for @tagUnused.
  ///
  /// In en, this message translates to:
  /// **'Unused locally'**
  String get tagUnused;

  /// No description provided for @tagSortTitle.
  ///
  /// In en, this message translates to:
  /// **'Sort tags'**
  String get tagSortTitle;

  /// No description provided for @tagSortAndPin.
  ///
  /// In en, this message translates to:
  /// **'Sort and pin'**
  String get tagSortAndPin;

  /// No description provided for @tagSortCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get tagSortCustom;

  /// No description provided for @tagSortName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get tagSortName;

  /// No description provided for @tagSortCustomHint.
  ///
  /// In en, this message translates to:
  /// **'Pinned tags first, then your custom order'**
  String get tagSortCustomHint;

  /// No description provided for @tagSortFrequentHint.
  ///
  /// In en, this message translates to:
  /// **'Most used tags first'**
  String get tagSortFrequentHint;

  /// No description provided for @tagSortRecentHint.
  ///
  /// In en, this message translates to:
  /// **'Recent tags from this ledger first'**
  String get tagSortRecentHint;

  /// No description provided for @tagSortNameHint.
  ///
  /// In en, this message translates to:
  /// **'Sort alphabetically'**
  String get tagSortNameHint;

  /// No description provided for @tagAdjustOrder.
  ///
  /// In en, this message translates to:
  /// **'Reorder tags'**
  String get tagAdjustOrder;

  /// No description provided for @tagManagePins.
  ///
  /// In en, this message translates to:
  /// **'Manage pinned tags'**
  String get tagManagePins;

  /// No description provided for @tagMergeInto.
  ///
  /// In en, this message translates to:
  /// **'Merge into another tag'**
  String get tagMergeInto;

  /// No description provided for @tagCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom order'**
  String get tagCustom;

  /// No description provided for @tagFrequent.
  ///
  /// In en, this message translates to:
  /// **'Usage count'**
  String get tagFrequent;

  /// No description provided for @tagRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get tagRecent;

  /// No description provided for @tagImpact.
  ///
  /// In en, this message translates to:
  /// **'Affected ledgers and rules'**
  String get tagImpact;

  /// No description provided for @tagDuplicates.
  ///
  /// In en, this message translates to:
  /// **'Duplicate links'**
  String get tagDuplicates;

  /// No description provided for @tagPending.
  ///
  /// In en, this message translates to:
  /// **'Review pending'**
  String get tagPending;

  /// No description provided for @tagRetryOnline.
  ///
  /// In en, this message translates to:
  /// **'Could not verify all links. Review the saved request when online.'**
  String get tagRetryOnline;

  /// No description provided for @tagKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep existing'**
  String get tagKeep;

  /// No description provided for @tagPreview.
  ///
  /// In en, this message translates to:
  /// **'Review changes'**
  String get tagPreview;

  /// No description provided for @tagPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get tagPaused;

  /// No description provided for @tagActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get tagActive;

  /// No description provided for @tagLocalData.
  ///
  /// In en, this message translates to:
  /// **'On device'**
  String get tagLocalData;

  /// No description provided for @tagRemoveLinks.
  ///
  /// In en, this message translates to:
  /// **'This removes tag links from transactions and rules. The transactions and rules remain.'**
  String get tagRemoveLinks;

  /// No description provided for @tagSwitch.
  ///
  /// In en, this message translates to:
  /// **'Switching ledgers removes these tags'**
  String get tagSwitch;

  /// No description provided for @tagPickLedger.
  ///
  /// In en, this message translates to:
  /// **'Switch to a ledger you own'**
  String get tagPickLedger;

  /// No description provided for @tagNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No matching tags'**
  String get tagNoMatch;

  /// No description provided for @tagServerData.
  ///
  /// In en, this message translates to:
  /// **'Cloud'**
  String get tagServerData;

  /// No description provided for @tagKeepCloud.
  ///
  /// In en, this message translates to:
  /// **'Use cloud version'**
  String get tagKeepCloud;

  /// No description provided for @tagPendingOrder.
  ///
  /// In en, this message translates to:
  /// **'Order saved locally. Sync pending.'**
  String get tagPendingOrder;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'it', 'ko', 'ru', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {

  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'zh': {
  switch (locale.countryCode) {
    case 'TW': return AppLocalizationsZhTw();
   }
  break;
   }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'it': return AppLocalizationsIt();
    case 'ko': return AppLocalizationsKo();
    case 'ru': return AppLocalizationsRu();
    case 'zh': return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
