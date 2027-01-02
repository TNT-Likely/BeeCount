import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get galleryBatchTitle => 'Registrazione da più immagini';

  @override
  String gallerySelected(int total) {
    return '$total immagini selezionate';
  }

  @override
  String get galleryComplete => 'Spese registrate';

  @override
  String get galleryResult => 'Risultati';

  @override
  String galleryRetryOne(int index) {
    return 'Riprova immagine $index';
  }

  @override
  String get galleryRetrying => 'Nuovo riconoscimento in corso';

  @override
  String galleryRetryDetail(int index) {
    return 'Immagine $index · Le registrazioni già salvate non saranno duplicate';
  }

  @override
  String galleryProgress(int done, int total) {
    return 'Elaborate $done di $total immagini';
  }

  @override
  String gallerySummary(int success, int total, int bills) {
    return 'Registrati movimenti da $success di $total immagini. Salvati $bills movimenti.';
  }

  @override
  String galleryImageIssue(int index, String issue) {
    return 'Immagine $index: $issue';
  }

  @override
  String get galleryRecognitionFailed => 'Riconoscimento non riuscito.';

  @override
  String get galleryAttachmentFailed => 'Movimento salvato, ma non è stato possibile salvare l’allegato.';

  @override
  String get galleryRetry => 'Riprova i riconoscimenti falliti';

  @override
  String agentQueryFlowCount(int count, String flow) {
    return '$flow · $count movimenti';
  }

  @override
  String agentQueryOpenBills(String countLabel) {
    return 'Vedi $countLabel';
  }

  @override
  String get agentQueryIncomeAndExpense => 'Entrate e spese';

  @override
  String agentQueryTotalByDate(String date, String flow) {
    return '$flow di questo mese fino al $date';
  }

  @override
  String get agentQueryBasis => 'Dettagli della ricerca';

  @override
  String agentQueryReading(String scope) {
    return 'Controllo $scope…';
  }

  @override
  String agentQueryThisMonthFlow(String flow) {
    return '$flow di questo mese';
  }

  @override
  String agentQueryReady(String countLabel) {
    return 'Controllati $countLabel. Preparo la risposta…';
  }

  @override
  String get agentQueryReadyPrivate => 'Risultati pronti. Preparo la risposta…';

  @override
  String agentQueryBasisRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get agentQueryStatsExcluded => 'Esclusi i trasferimenti interni e i movimenti esclusi dalle statistiche';

  @override
  String get agentQueryStatsIncluded => 'Inclusi i movimenti esclusi dalle statistiche. I trasferimenti interni sono esclusi.';

  @override
  String get agentQueryRetained => 'La spiegazione si è interrotta. I risultati controllati sono disponibili.';

  @override
  String get agentQueryResume => 'Continua la spiegazione';

  @override
  String get agentQueryRetry => 'Riprova la ricerca';

  @override
  String get agentQueryReadFailed => 'La ricerca nel registro non è terminata';

  @override
  String get agentEvidenceScope => 'Ambito della ricerca';

  @override
  String get agentEvidenceNextPage => 'Pagina successiva';

  @override
  String get agentEvidenceLedgerChanged => 'Il registro attivo è cambiato';

  @override
  String get agentEvidenceBills => 'Vedi i movimenti collegati';

  @override
  String agentEvidenceCount(int count) {
    return '$count movimenti corrispondenti';
  }

  @override
  String get agentEvidenceFirstPage => 'Torna alla prima pagina';

  @override
  String get agentEvidenceExcluded => 'Esclusioni ipotetiche applicate';

  @override
  String get agentDepthAuto => 'Automatica';

  @override
  String get agentDepthAutoDescription => 'Si adatta alla domanda. Le analisi in più passaggi possono usare fino a 8 turni.';

  @override
  String get agentReceiptUnavailable => 'Alcuni movimenti di questo riepilogo sono stati rimossi dal registro.';

  @override
  String get agentReceiptInterrupted => 'I movimenti sono stati salvati. Il resto della risposta si è interrotto.';

  @override
  String get agentReceiptPartlySaved => 'Alcune voci non sono state salvate. Sono mostrate solo quelle salvate.';

  @override
  String get agentQueryPartial => 'Alcuni controlli richiesti sono ancora in sospeso. Puoi continuare da qui.';

  @override
  String get agentMonthlyReview => 'Analizza questo periodo';

  @override
  String get agentMonthlyReviewPrompt => 'Analizza il periodo mostrato nelle Statistiche. Confronta entrate, spese e categorie con il periodo precedente equivalente e spiega le variazioni maggiori.';

  @override
  String get agentActivityPreparing => 'Preparo la risposta…';

  @override
  String get agentActivityAwaitingModel => 'In attesa del modello…';

  @override
  String get agentActivityThinking => 'Il modello sta pensando…';

  @override
  String get agentActivityGenerating => 'Scrivo la risposta…';

  @override
  String agentExecutionCompletedSummary(int count) {
    return 'Completate $count operazioni';
  }

  @override
  String get agentExecutionFailedSummary => 'Alcune operazioni non sono state completate';

  @override
  String get agentActivityUnknownTool => 'Operazione locale';

  @override
  String get agentActivityOverview => 'Panoramica entrate e spese';

  @override
  String get agentActivityTrend => 'Andamento delle spese';

  @override
  String get agentActivityCategories => 'Categorie di spesa';

  @override
  String get agentActivityLeafCategories => 'Categorie dettagliate';

  @override
  String agentActivityCategoryScope(String categories) {
    return 'Categorie: $categories';
  }

  @override
  String agentActivityReturnedRows(int count) {
    return 'Restituiti $count movimenti';
  }

  @override
  String agentActivityReturnedGroups(int count) {
    return 'Restituiti $count gruppi';
  }

  @override
  String get agentActivityTruncated => 'È stata restituita solo una parte dei risultati';

  @override
  String get agentFollowUpRotate => 'Altri suggerimenti';

  @override
  String get agentScrollToLatest => 'Torna all’ultimo messaggio';

  @override
  String get agentSuggestionHealthTitle => 'Salute finanziaria';

  @override
  String get agentSuggestionHealthPrompt => 'Analizza entrate, spese, saldo e tasso di risparmio di questo mese ed elenca le spese mensili degli ultimi sei mesi. Dai osservazioni e consigli sulla salute finanziaria basati sui risultati degli strumenti; spiega gli eventuali limiti dei dati.';

  @override
  String get agentSuggestionSummaryTitle => 'Riepilogo spese del mese';

  @override
  String get agentSuggestionSummaryPrompt => 'Riassumi le spese di questo mese, analizza le principali categorie di primo livello e le loro quote e suggerisci come risparmiare. Usa i risultati reali degli strumenti e spiega gli eventuali limiti dei dati.';

  @override
  String get agentSuggestionAnalysisTitle => 'Analisi per categoria';

  @override
  String get agentSuggestionAnalysisPrompt => 'Analizza le categorie di spesa di primo livello di questo mese e le loro quote e suggerisci miglioramenti. Non giudicare una spesa eccessiva solo dalla sua quota; spiega gli eventuali limiti dei dati.';

  @override
  String get agentSuggestionBudgetTitle => 'Pianificazione del budget';

  @override
  String get agentSuggestionBudgetPrompt => 'Usa entrate, spese e saldo di questo mese, le quote di spesa per categoria di primo livello e l’andamento mensile delle spese degli ultimi sei mesi per suggerire i budget per categoria del mese prossimo. Dai solo consigli; non creare né modificare budget. Spiega gli eventuali limiti dei dati.';

  @override
  String get agentSuggestionAnomalyTitle => 'Controllo spese';

  @override
  String get agentSuggestionAnomalyPrompt => 'Esamina i dettagli dei movimenti e la panoramica di entrate e spese degli ultimi trenta giorni. Segnala i movimenti grandi o ripetuti da verificare e spiega gli elementi a supporto. È solo un controllo preliminare dei dettagli restituiti, non un’analisi di tutti i movimenti; non segnalare come anomali acquisti normali.';

  @override
  String get agentSuggestionSavingTitle => 'Consigli per risparmiare';

  @override
  String get agentSuggestionSavingPrompt => 'Analizza le categorie di spesa di primo livello di questo mese con le loro quote e l’andamento mensile delle spese degli ultimi sei mesi. Offri da tre a cinque consigli pratici per risparmiare basati sui risultati degli strumenti, senza fare ipotesi sulla situazione personale. Spiega gli eventuali limiti dei dati.';

  @override
  String get agentFollowUpTitle => 'Approfondisci';

  @override
  String agentFollowUpRange(String start, String end) {
    return 'dal $start al $end (escluso)';
  }

  @override
  String get agentFollowUpAllCategories => 'tutte le categorie di spesa';

  @override
  String get agentFollowUpCategoryTitle => 'Vedi le quote per categoria';

  @override
  String agentFollowUpCategoryPrompt(String range) {
    return 'Mostra le quote di spesa per categoria di primo livello per il periodo $range.';
  }

  @override
  String get agentFollowUpTrendTitle => 'Vedi l’andamento delle spese';

  @override
  String agentFollowUpTrendPrompt(String category, String range) {
    return 'Elenca le spese mensili per $category nel periodo $range, senza confronti con il mese o l’anno precedente.';
  }

  @override
  String get agentFollowUpCompareTitle => 'Confronta mesi consecutivi';

  @override
  String agentFollowUpComparePrompt(String category, String range) {
    return 'Elenca le spese mensili per $category nel periodo $range, con le variazioni tra mesi consecutivi.';
  }

  @override
  String agentFollowUpLeafTitle(String category) {
    return 'Approfondisci $category';
  }

  @override
  String agentFollowUpLeafPrompt(String category, String range) {
    return 'Mostra le quote di spesa per sottocategoria nella categoria “$category” per il periodo $range.';
  }

  @override
  String get agentFollowUpOverviewTitle => 'Vedi entrate e spese';

  @override
  String agentFollowUpOverviewPrompt(String range) {
    return 'Mostra entrate totali, spese e saldo per il periodo $range.';
  }

  @override
  String get aiConsentTitle => 'Prima di usare l’AI nel cloud';

  @override
  String get aiConsentBody => 'Le funzioni AI nel cloud devono inviare i dati pertinenti al fornitore AI esterno che configuri:\n\n• A chi vanno: per impostazione predefinita a Zhipu GLM (open.bigmodel.cn, gestito da Zhipu); se configuri un altro servizio AI esterno, vanno al fornitore che hai indicato.\n• Cosa viene inviato: i contenuti che usi attivamente per il riconoscimento o la chat (foto di scontrini, registrazioni vocali, testo che scrivi) più i nomi di categorie e conti e i movimenti pertinenti necessari per completare il riconoscimento o l’analisi.\n• Scopo: solo per il riconoscimento delle spese, la registrazione e le chat che avvii tu; BeeCount non raccoglie né conserva questi dati.\n\nI dati sono trattati dal fornitore esterno secondo la sua informativa sulla privacy. Accettando, acconsenti alla condivisione dei dati descritta sopra.';

  @override
  String get aiConsentAgree => 'Accetto';

  @override
  String get aboutPrivacyPolicy => 'Informativa sulla privacy';

  @override
  String get aboutChangelog => 'Novità';

  @override
  String get appTitle => 'BeeCount';

  @override
  String get tabHome => 'Home';

  @override
  String get tabInsights => 'Statistiche';

  @override
  String get tabAssets => 'Patrimonio';

  @override
  String get tabRecord => 'Registra';

  @override
  String get tabMine => 'Io';

  @override
  String get commonCancel => 'Annulla';

  @override
  String get commonConfirm => 'Conferma';

  @override
  String get commonSave => 'Salva';

  @override
  String get commonDelete => 'Elimina';

  @override
  String get commonAdd => 'Aggiungi';

  @override
  String get commonEdit => 'Modifica';

  @override
  String get commonMore => 'Altro';

  @override
  String get commonOk => 'OK';

  @override
  String get commonKnow => 'Ho capito';

  @override
  String get commonNo => 'No';

  @override
  String get commonEmpty => 'Nessun dato';

  @override
  String get commonError => 'Errore';

  @override
  String get commonSuccess => 'Fatto';

  @override
  String get commonFailed => 'Non riuscito';

  @override
  String get commonBack => 'Indietro';

  @override
  String get commonNext => 'Avanti';

  @override
  String get fabActionCamera => 'Fotocamera';

  @override
  String get fabActionGallery => 'Galleria';

  @override
  String get fabActionVoice => 'Voce';

  @override
  String get fabActionVoiceDisabled => 'Servono AI attiva e API Key';

  @override
  String get voiceRecordingTitle => 'Registrazione vocale';

  @override
  String get voiceRecordingPreparing => 'Preparazione...';

  @override
  String get voiceRecordingInProgress => 'Registrazione in corso...';

  @override
  String get voiceRecordingPreview => 'Cloud transcription preview';

  @override
  String get voiceRecordingReleaseButton => 'Release';

  @override
  String get voiceRecordingHoldWaiting => 'Hold the button below to start recording';

  @override
  String get voiceRecordingHoldHint => 'Release to recognize speech';

  @override
  String get voiceRecordingProcessing => 'Riconoscimento...';

  @override
  String voiceRecordingDuration(int duration) {
    return 'Durata: $duration s';
  }

  @override
  String get voiceRecordingSuccess => 'Movimento registrato a voce';

  @override
  String get voiceMicPermissionRestricted => 'L’accesso al microfono è limitato dai criteri di gestione del dispositivo';

  @override
  String get voiceRecordingNoLedger => 'Nessun registro trovato';

  @override
  String get voiceRecordingNoInfo => 'Nessun movimento riconosciuto';

  @override
  String get voiceRecordingPermissionDenied => 'Serve il permesso per il microfono';

  @override
  String get voiceRecordingPermissionDeniedTitle => 'Serve il permesso per il microfono';

  @override
  String get voiceRecordingPermissionDeniedMessage => 'La registrazione vocale richiede il permesso per il microfono. Consenti a BeeCount di usare il microfono nelle impostazioni di sistema.';

  @override
  String voiceRecordingStartFailed(String error) {
    return 'Impossibile avviare la registrazione: $error';
  }

  @override
  String voiceRecordingFailed(String error) {
    return 'Registrazione non riuscita: $error';
  }

  @override
  String voiceRecordingRecognizeFailed(String error) {
    return 'Riconoscimento non riuscito: $error';
  }

  @override
  String voiceRecordingNoInfoDetected(String text) {
    return 'Impossibile ricavare il movimento: $text';
  }

  @override
  String get voiceRecordingNoSpeech => 'Nessuna voce rilevata';

  @override
  String get voiceRecordingHoldToTalk => 'Tieni premuto per parlare';

  @override
  String get voiceRecordingReleaseToFinish => 'Rilascia per terminare';

  @override
  String get voiceRecordingTooShort => 'Registrazione troppo breve';

  @override
  String get voiceRecordingResultLabel => 'Risultato del riconoscimento:';

  @override
  String get voiceRecordingAutoHintSpoken => 'Fai una pausa quando hai finito per il riconoscimento automatico';

  @override
  String get voiceRecordingAutoHintWaiting => 'Inizia a parlare...';

  @override
  String get smartBillingVoiceTrigger => 'Modalità di attivazione vocale';

  @override
  String get voiceTriggerModeAuto => 'Rileva la pausa';

  @override
  String get voiceTriggerModeAutoDesc => 'Si ferma da solo dopo una pausa; ideale per voci brevi';

  @override
  String get voiceTriggerModeHold => 'Tieni premuto per parlare';

  @override
  String get voiceTriggerModeHoldDesc => 'Tieni premuto per registrare, rilascia per fermare; ideale per testi lunghi';

  @override
  String get smartBillingVoiceSilenceTimeout => 'Pausa per terminare';

  @override
  String smartBillingVoiceSilenceTimeoutValue(String seconds) {
    return 'Termina dopo una pausa di $seconds s';
  }

  @override
  String get commonPrevious => 'Indietro';

  @override
  String get commonFinish => 'Fine';

  @override
  String get commonClose => 'Chiudi';

  @override
  String get commonOther => 'Altro';

  @override
  String get commonYesterday => 'Ieri';

  @override
  String get commonSearch => 'Cerca';

  @override
  String get commonNoteHint => 'Nota...';

  @override
  String get commonSettings => 'Impostazioni';

  @override
  String get commonGoSettings => 'Vai alle impostazioni';

  @override
  String get commonLanguage => 'Lingua';

  @override
  String get commonCurrent => 'Attuale';

  @override
  String get commonTutorial => 'Guida';

  @override
  String get commonConfigure => 'Configura';

  @override
  String get commonPressAgainToExit => 'Premi di nuovo per uscire';

  @override
  String get commonWeekdayMonday => 'Lunedì';

  @override
  String get commonWeekdayTuesday => 'Martedì';

  @override
  String get commonWeekdayWednesday => 'Mercoledì';

  @override
  String get commonWeekdayThursday => 'Giovedì';

  @override
  String get commonWeekdayFriday => 'Venerdì';

  @override
  String get commonWeekdaySaturday => 'Sabato';

  @override
  String get commonWeekdaySunday => 'Domenica';

  @override
  String get homeIncome => 'Entrate';

  @override
  String get homeExpense => 'Spese';

  @override
  String get homeBalance => 'Saldo';

  @override
  String get homeNoRecords => 'Ancora nessun movimento';

  @override
  String get homeSelectDate => 'Scegli la data';

  @override
  String get homeAppTitle => 'BeeCount';

  @override
  String get homeSearch => 'Cerca';

  @override
  String homeYear(int year) {
    return '$year';
  }

  @override
  String homeMonth(String month) {
    return '$month';
  }

  @override
  String get homeNoRecordsSubtext => 'Tocca il pulsante + in basso per aggiungere un movimento';

  @override
  String get homeLastMonthReportSubtitle => 'Guarda e condividi il resoconto del mese scorso';

  @override
  String get homeLastMonthReportView => 'Vedi';

  @override
  String homeAnnualReportReminder(int year) {
    return 'Il tuo resoconto annuale $year è pronto';
  }

  @override
  String get homeAnnualReportView => 'Vedi';

  @override
  String get widgetTodayExpense => 'Spese di oggi';

  @override
  String get widgetConsumptionRhythmTitle => 'Ritmo di spesa';

  @override
  String get widgetConsumptionRhythmRange => 'Ultimi 30 giorni';

  @override
  String get widgetConsumptionRhythmStable => 'Spese stabili';

  @override
  String get widgetConsumptionRhythmIncrease => 'Più veloce della settimana scorsa';

  @override
  String get widgetConsumptionRhythmDecrease => 'Più calmo della settimana scorsa';

  @override
  String get widgetConsumptionRhythmEmpty => 'Nessuna spesa negli ultimi 30 giorni';

  @override
  String get widgetBeeTrailTitle => 'Percorso di Bee';

  @override
  String get widgetBeeTrailStreakSuffix => 'giorni';

  @override
  String get widgetBeeTrailCompletion => 'Completamento su 28 giorni';

  @override
  String get widgetBeeTrailEmpty => 'Registra un movimento per accendere la prima casella';

  @override
  String get widgetTodayIncome => 'Entrate di oggi';

  @override
  String get widgetMonthExpense => 'Spese del mese';

  @override
  String get widgetMonthIncome => 'Entrate del mese';

  @override
  String get widgetMonthSuffix => '';

  @override
  String get widgetToday => 'Oggi';

  @override
  String get widgetFrequentCategories => 'Categorie frequenti';

  @override
  String get widgetNoFrequentCategories => 'Nessuna categoria frequente';

  @override
  String get widgetAccountBalances => 'Saldi dei conti';

  @override
  String get widgetSpendingShare => 'Quote di spesa';

  @override
  String get widgetAddExpense => 'Aggiungi spesa';

  @override
  String get widgetQuickAddLabel => 'Aggiungi';

  @override
  String get widgetBudgetTotal => 'Totale';

  @override
  String get widgetBudgetRemaining => 'Resta';

  @override
  String get widgetNoBudget => 'Nessun budget';

  @override
  String get widgetNoTransactions => 'Nessun movimento';

  @override
  String get widgetRecentTransactions => 'Movimenti recenti';

  @override
  String get widgetNoAccounts => 'Nessun conto';

  @override
  String get searchTitle => 'Cerca';

  @override
  String get searchHint => 'Cerca note, categorie o importi...';

  @override
  String get searchCategoryHint => 'Cerca il nome della categoria...';

  @override
  String get searchCategoryFilter => 'Filtro categoria';

  @override
  String get searchMinAmount => 'Importo minimo';

  @override
  String get searchMaxAmount => 'Importo massimo';

  @override
  String get searchNoInput => 'Scrivi delle parole per iniziare a cercare';

  @override
  String get searchNoResults => 'Nessun risultato';

  @override
  String get searchBatchMode => 'Operazioni multiple';

  @override
  String searchBatchModeWithCount(Object selected, Object total) {
    return 'Operazioni multiple ($selected/$total)';
  }

  @override
  String get searchExitBatchMode => 'Esci dalla selezione multipla';

  @override
  String get searchSelectAll => 'Seleziona tutto';

  @override
  String get searchDeselectAll => 'Deseleziona tutto';

  @override
  String searchSelectedCount(Object count) {
    return '$count selezionati';
  }

  @override
  String get searchBatchSetNote => 'Imposta nota';

  @override
  String get searchBatchChangeCategory => 'Cambia categoria';

  @override
  String get searchBatchDeleteConfirmTitle => 'Conferma eliminazione';

  @override
  String searchBatchDeleteConfirmMessage(int count) {
    return 'Vuoi eliminare i $count movimenti selezionati?\nL’operazione non si può annullare.';
  }

  @override
  String get searchBatchSetNoteTitle => 'Nota per più movimenti';

  @override
  String searchBatchSetNoteMessage(Object count) {
    return 'Imposta la stessa nota per i $count movimenti selezionati';
  }

  @override
  String get searchBatchSetNoteHint => 'Scrivi la nota (lascia vuoto per cancellare le note)';

  @override
  String searchBatchDeleteSuccess(int count) {
    return 'Eliminati $count movimenti';
  }

  @override
  String searchBatchDeleteFailed(Object error) {
    return 'Eliminazione non riuscita: $error';
  }

  @override
  String searchBatchSetNoteSuccess(Object count) {
    return 'Nota impostata per $count movimenti';
  }

  @override
  String searchBatchSetNoteFailed(Object error) {
    return 'Impostazione della nota non riuscita: $error';
  }

  @override
  String searchBatchChangeCategorySuccess(Object count) {
    return 'Categoria cambiata per $count movimenti';
  }

  @override
  String searchBatchChangeCategoryFailed(Object error) {
    return 'Cambio di categoria non riuscito: $error';
  }

  @override
  String searchResultsCount(int count) {
    return '$count risultati';
  }

  @override
  String get searchSummaryIncome => 'Totale entrate';

  @override
  String get searchSummaryExpense => 'Totale spese';

  @override
  String get searchFilterTitle => 'Filtro';

  @override
  String get searchAmountFilter => 'Filtro importo';

  @override
  String get searchDateFilter => 'Filtro data';

  @override
  String get searchStartDate => 'Data di inizio';

  @override
  String get searchEndDate => 'Data di fine';

  @override
  String get searchNotSet => 'Non impostata';

  @override
  String get searchClearFilter => 'Azzera filtro';

  @override
  String get searchBatchCategoryTransferError => 'Tra i movimenti selezionati ci sono trasferimenti: impossibile cambiare categoria';

  @override
  String get searchBatchCategoryTypeError => 'I movimenti selezionati sono di tipo diverso: seleziona solo entrate o solo spese';

  @override
  String get searchDateStart => 'Inizio';

  @override
  String get searchDateEnd => 'Fine';

  @override
  String get analyticsMonth => 'Mese';

  @override
  String get analyticsYear => 'Anno';

  @override
  String get analyticsAll => 'Tutto';

  @override
  String get analyticsCategoryRanking => 'Classifica categorie';

  @override
  String get analyticsTotalAmount => 'Totale';

  @override
  String get analyticsNoDataSubtext => 'Scorri a sinistra o a destra per cambiare periodo, o tocca il pulsante per passare tra entrate e spese';

  @override
  String get analyticsSwipeHint => 'Scorri a sinistra o a destra per cambiare periodo';

  @override
  String analyticsSwitchTo(String type) {
    return 'Passa a $type';
  }

  @override
  String get analyticsTipHeader => 'Suggerimento: il selettore in alto passa tra Mese, Anno e Tutto';

  @override
  String get analyticsSwipeToSwitch => 'Scorri per cambiare';

  @override
  String get analyticsAllYears => 'Tutti gli anni';

  @override
  String get analyticsToday => 'Oggi';

  @override
  String get splashAppName => 'BeeCount';

  @override
  String get splashSlogan => 'Registra ogni goccia';

  @override
  String get splashSecurityTitle => 'Dati sicuri, codice aperto';

  @override
  String get splashSecurityFeature1 => '• Dati salvati sul dispositivo, privacy sotto il tuo controllo';

  @override
  String get splashSecurityFeature2 => '• Codice open source trasparente, sicurezza verificabile';

  @override
  String get splashSecurityFeature3 => '• Sincronizzazione cloud facoltativa, dati uguali su tutti i dispositivi';

  @override
  String get splashPreparingRecords => 'Preparo i tuoi movimenti';

  @override
  String get splashSecuritySummary => 'Dati in locale · Open source';

  @override
  String get splashSecurityCaption => 'Sincronizzazione cloud facoltativa. I tuoi dati, la tua scelta.';

  @override
  String get splashSecurityLocalTitle => 'Dati in locale';

  @override
  String get splashSecurityOpenTitle => 'Open source';

  @override
  String get splashSecuritySyncTitle => 'Sincronizzazione facoltativa';

  @override
  String get splashSecurityFootnote => 'Inizia senza account. La sincronizzazione cloud è facoltativa.';

  @override
  String get splashInitializing => 'Inizializzazione dei dati...';

  @override
  String get ledgersTitle => 'Gestione registri';

  @override
  String get ledgersNew => 'Nuovo registro';

  @override
  String get ledgersClear => 'Svuota registro';

  @override
  String ledgersClearMessage(Object name) {
    return 'Vuoi cancellare tutti i movimenti del registro \"$name\"? L’operazione non si può annullare.\\nIl registro resta, vengono eliminati solo i movimenti.';
  }

  @override
  String get ledgerDefaultName => 'Registro predefinito';

  @override
  String get ledgersEdit => 'Modifica registro';

  @override
  String get ledgersDelete => 'Elimina registro';

  @override
  String get ledgersDeleteConfirm => 'Elimina registro';

  @override
  String get ledgersDeleteMessage => 'Vuoi eliminare questo registro e tutti i suoi movimenti? L’operazione non si può annullare.\\nSe c’è un backup nel cloud, verrà eliminato anche quello.';

  @override
  String get ledgersDeleted => 'Eliminato';

  @override
  String get ledgersDeleteFailed => 'Eliminazione non riuscita';

  @override
  String get ledgersClearTitle => 'Svuota registro';

  @override
  String get ledgersClearSuccess => 'Registro svuotato';

  @override
  String get ledgersDeleteLocal => 'Elimina solo il registro locale';

  @override
  String get ledgersDeleteLocalTitle => 'Elimina registro locale';

  @override
  String ledgersDeleteLocalMessage(Object name) {
    return 'Vuoi eliminare il registro locale \"$name\"?\\nIl backup nel cloud resta e puoi ripristinarlo quando vuoi.';
  }

  @override
  String get ledgersDeleteLocalSuccess => 'Registro locale eliminato';

  @override
  String get ledgersName => 'Nome';

  @override
  String get ledgersDefaultLedgerName => 'Registro predefinito';

  @override
  String get ledgersCurrency => 'Valuta';

  @override
  String get ledgersMonthStartDay => 'Giorno di inizio mese';

  @override
  String get ledgersMonthStartDayHint => 'Statistiche e budget usano questo giorno (1-28) come inizio di ogni periodo mensile';

  @override
  String get ledgersMonthStartDayNatural => '1 (mese di calendario)';

  @override
  String ledgersMonthStartDayValue(int day) {
    return 'Il giorno $day di ogni mese';
  }

  @override
  String get ledgersSelectCurrency => 'Scegli la valuta';

  @override
  String get ledgersSearchCurrency => 'Cerca: nome o codice';

  @override
  String get ledgersCreate => 'Crea';

  @override
  String get ledgersActions => 'Azioni';

  @override
  String ledgersRecords(String count) {
    return 'Movimenti: $count';
  }

  @override
  String ledgersBalance(String balance) {
    return 'Saldo: $balance';
  }

  @override
  String get ledgerCardDownloadCloud => 'Scarica dal cloud';

  @override
  String get ledgersLocal => 'Registri locali';

  @override
  String get ledgersRemote => 'Registri nel cloud';

  @override
  String get ledgersEmpty => 'Nessun registro';

  @override
  String get ledgersRestoreAll => 'Ripristina tutti';

  @override
  String ledgersSwitched(String name) {
    return 'Passato al registro \"$name\"';
  }

  @override
  String get ledgersDownloadTitle => 'Scarica registro';

  @override
  String ledgersDownloadMessage(String name) {
    return 'Scaricare il registro \"$name\" sul dispositivo?';
  }

  @override
  String get ledgersDownloading => 'Download in corso...';

  @override
  String ledgersDownloadSuccess(String name) {
    return 'Registro \"$name\" scaricato';
  }

  @override
  String get ledgersDownload => 'Scarica';

  @override
  String get ledgersDeleteRemote => 'Elimina registro nel cloud';

  @override
  String get ledgersDeleteRemoteConfirm => 'Elimina registro nel cloud';

  @override
  String ledgersDeleteRemoteMessage(String name) {
    return 'Eliminare il registro nel cloud \"$name\"? L’operazione non si può annullare.';
  }

  @override
  String get ledgersDeleting => 'Eliminazione...';

  @override
  String get ledgersDeleteRemoteSuccess => 'Registro nel cloud eliminato';

  @override
  String get ledgersCannotDeleteLastOne => 'Non puoi eliminare l’ultimo registro';

  @override
  String get ledgersRestoreAllTitle => 'Ripristino multiplo';

  @override
  String ledgersRestoreAllMessage(int count) {
    return 'Ripristinare tutti i registri nel cloud? Totale: $count.';
  }

  @override
  String get ledgersRestoring => 'Ripristino...';

  @override
  String get ledgersRestoreComplete => 'Ripristino completato';

  @override
  String ledgersRestoreResult(int success, int failed) {
    return 'Riusciti: $success, non riusciti: $failed';
  }

  @override
  String get categoryTitle => 'Gestione categorie';

  @override
  String get categoryIconGroupBasic => 'Base';

  @override
  String get categoryIconGroupFoodDining => 'Cibo e ristoranti';

  @override
  String get categoryIconGroupTransportation => 'Trasporti';

  @override
  String get categoryIconGroupShopping => 'Acquisti';

  @override
  String get categoryIconGroupHomeLiving => 'Casa';

  @override
  String get categoryIconGroupCommunicationDevices => 'Comunicazioni e dispositivi';

  @override
  String get categoryIconGroupEntertainmentLeisure => 'Svago e tempo libero';

  @override
  String get categoryIconGroupHealthMedical => 'Salute e medicine';

  @override
  String get categoryIconGroupEducationLearning => 'Istruzione e studio';

  @override
  String get categoryIconGroupPetsAnimals => 'Animali';

  @override
  String get categoryIconGroupClothingBeauty => 'Abbigliamento e bellezza';

  @override
  String get categoryIconGroupOtherMiscellaneous => 'Altro';

  @override
  String get categoryIconGroupWorkCareer => 'Lavoro e carriera';

  @override
  String get categoryIconGroupFinance => 'Finanza';

  @override
  String get categoryIconGroupRewardsGifts => 'Premi e regali';

  @override
  String get categoryIconGroupInvestmentReturns => 'Rendimenti degli investimenti';

  @override
  String get categoryIconGroupOtherIncome => 'Altre entrate';

  @override
  String get categoryGenerateDefault => 'Genera categorie predefinite';

  @override
  String get categoryGenerateDefaultFlat => 'Categorie a 1 livello';

  @override
  String get categoryGenerateDefaultHierarchical => 'Categorie a 2 livelli';

  @override
  String get categoryGenerateDefaultHint => 'Le categorie esistenti restano. Le categorie predefinite con lo stesso nome vengono saltate.';

  @override
  String categoryGenerateDefaultSuccess(int count) {
    return 'Generate $count categorie predefinite';
  }

  @override
  String get categoryGenerateDefaultNoChanges => 'Le categorie predefinite esistono già';

  @override
  String get categoryGenerateDefaultFailed => 'Impossibile generare le categorie predefinite. Riprova.';

  @override
  String get categoryNew => 'Nuova categoria';

  @override
  String get categoryExpense => 'Spese';

  @override
  String get categoryIncome => 'Entrate';

  @override
  String get categoryEmpty => 'Nessuna categoria';

  @override
  String get categoryDefault => 'Categoria predefinita';

  @override
  String get categoryReorderTip => 'Trascina la maniglia a destra per riordinare le categorie';

  @override
  String categoryLoadFailed(String error) {
    return 'Caricamento non riuscito: $error';
  }

  @override
  String get iconPickerTitle => 'Scegli l’icona';

  @override
  String get iconCategoryTransport => 'Trasporti';

  @override
  String get iconCategoryShopping => 'Acquisti';

  @override
  String get iconCategoryEntertainment => 'Svago';

  @override
  String get iconCategoryLife => 'Vita quotidiana';

  @override
  String get iconCategoryHealth => 'Salute';

  @override
  String get iconCategoryEducation => 'Istruzione';

  @override
  String get iconCategoryWork => 'Lavoro';

  @override
  String get iconCategoryFinance => 'Finanza';

  @override
  String get iconCategoryReward => 'Premi';

  @override
  String get iconCategoryOther => 'Altro';

  @override
  String get iconCategoryDining => 'Ristoranti';

  @override
  String get importTitle => 'Importa movimenti';

  @override
  String get importBillType => 'Tipo di file';

  @override
  String get importBillTypeGeneric => 'CSV generico';

  @override
  String get importBillTypeAlipay => 'Alipay';

  @override
  String get importBillTypeWechat => 'WeChat';

  @override
  String get importChooseFile => 'Scegli file';

  @override
  String get importNoFileSelected => 'Nessun file selezionato';

  @override
  String get importHint => 'Suggerimento: scegli un file per iniziare l’importazione (CSV/TSV/XLSX)';

  @override
  String get importReading => 'Lettura del file…';

  @override
  String get importPreparing => 'Preparazione…';

  @override
  String importColumnNumber(Object number) {
    return 'Colonna $number';
  }

  @override
  String get importConfirmMapping => 'Conferma corrispondenze';

  @override
  String get importCategoryMapping => 'Corrispondenza categorie';

  @override
  String get importNoDataParsed => 'Nessun dato letto. Torna alla pagina precedente e controlla il contenuto del CSV o il separatore.';

  @override
  String get importFieldDate => 'Data';

  @override
  String get importFieldType => 'Tipo';

  @override
  String get importFieldAmount => 'Importo';

  @override
  String get importFieldCategory => 'Categoria';

  @override
  String get importFieldAccount => 'Conto';

  @override
  String get importFieldNote => 'Nota';

  @override
  String get importPreview => 'Anteprima dati';

  @override
  String importPreviewLimit(Object shown, Object total) {
    return 'Mostrati i primi $shown di $total movimenti';
  }

  @override
  String get importCategoryNotSelected => 'Categoria non scelta';

  @override
  String get importCategoryMappingDescription => 'Scegli la categoria locale corrispondente per ogni nome di categoria:';

  @override
  String get importKeepOriginalName => 'Mantieni il nome originale';

  @override
  String importProgress(Object fail, Object ok) {
    return 'Importazione: riusciti $ok, non riusciti $fail';
  }

  @override
  String get importCancelImport => 'Annulla importazione';

  @override
  String get importCompleteTitle => 'Importazione completata';

  @override
  String get importSelectCategoryFirst => 'Prima scegli le corrispondenze delle categorie';

  @override
  String get importNextStep => 'Avanti';

  @override
  String get importPreviousStep => 'Indietro';

  @override
  String get importStartImport => 'Avvia importazione';

  @override
  String get importAutoDetect => 'Rilevamento automatico';

  @override
  String get importInProgress => 'Importazione in corso';

  @override
  String importProgressDetail(Object done, Object fail, Object ok, Object total) {
    return 'Importati $done / $total movimenti, riusciti $ok, non riusciti $fail';
  }

  @override
  String get importBackgroundImport => 'Importa in background';

  @override
  String get importCancelled => 'Importazione annullata';

  @override
  String importCompleted(Object cancelled, Object fail, Object ok) {
    return 'Importazione completata$cancelled, riusciti $ok, non riusciti $fail';
  }

  @override
  String importSkippedNonTransactionTypes(int count) {
    return 'Saltate $count voci che non sono movimenti (debiti, ecc.)';
  }

  @override
  String importTransactionFailed(Object error) {
    return 'Importazione non riuscita, tutte le modifiche sono state annullate: $error';
  }

  @override
  String importFileOpenError(String error) {
    return 'Impossibile aprire la scelta dei file: $error';
  }

  @override
  String get mineTitle => 'Io';

  @override
  String get mineReminder => 'Promemoria';

  @override
  String get mineImport => 'Importa dati';

  @override
  String get mineExport => 'Esporta dati';

  @override
  String get mineCloud => 'Servizio cloud';

  @override
  String get mineUpdate => 'Cerca aggiornamenti';

  @override
  String get mineLanguageSettings => 'Lingua';

  @override
  String get languageTitle => 'Impostazioni lingua';

  @override
  String get languageChinese => '中文';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSystemDefault => 'Come il sistema';

  @override
  String get deleteConfirmTitle => 'Conferma eliminazione';

  @override
  String get deleteConfirmMessage => 'Vuoi eliminare questo movimento?';

  @override
  String get mineSlogan => 'BeeCount, ogni centesimo conta';

  @override
  String get mineDisplayNameEditTitle => 'Imposta il soprannome';

  @override
  String get mineDisplayNameHint => 'Scrivi un soprannome';

  @override
  String get mineDisplayNameSaved => 'Soprannome aggiornato';

  @override
  String get mineGreetingMorning => 'Buongiorno';

  @override
  String get mineGreetingNoon => 'Buon pranzo';

  @override
  String get mineGreetingAfternoon => 'Buon pomeriggio';

  @override
  String get mineGreetingEvening => 'Buonasera';

  @override
  String get mineGreetingNight => 'Buonanotte';

  @override
  String mineGreetingNamed(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get mineProfileEditTitle => 'Modifica profilo';

  @override
  String get headerSkinTitle => 'Skin';

  @override
  String get headerSkinSubtitle => 'Segue il colore del tema, sovrapposta all’intestazione';

  @override
  String get headerSkinGroupBasic => 'Base';

  @override
  String get headerSkinGroupAnniversary => 'Anniversario';

  @override
  String get headerSkinGroupGradient => 'Sfumature';

  @override
  String get headerSkinGroupScene => 'Paesaggi';

  @override
  String get headerSkinGroupPattern => 'Motivi';

  @override
  String get headerSkinGroupGeometric => 'Geometriche';

  @override
  String get headerSkinNone => 'Tinta unita';

  @override
  String get headerSkinAnniversary => 'Constellation No.1';

  @override
  String get headerSkinAnnivCake => 'Torta di compleanno';

  @override
  String get headerSkinTabAll => 'Tutte';

  @override
  String get headerSkinTabAnimated => 'Animate';

  @override
  String get headerSkinTabStatic => 'Statiche';

  @override
  String get headerSkinAnimatedBadge => 'LIVE';

  @override
  String get headerSkinFixedPalette => 'Colori propri';

  @override
  String personalizeLockedBySkin(String skin) {
    return 'La skin \"$skin\" ha i suoi colori, quindi il colore del tema lo decide la skin e non si può cambiare. Passa a un’altra skin per riavere il tuo colore.';
  }

  @override
  String get personalizeFixedSkinAction => 'Cambia skin';

  @override
  String get headerSkinAurora => 'Aurora';

  @override
  String get headerSkinMountains => 'Montagne';

  @override
  String get headerSkinBokeh => 'Bokeh';

  @override
  String get headerSkinWaves => 'Onde';

  @override
  String get headerSkinSunset => 'Tramonto';

  @override
  String get headerSkinClouds => 'Nuvole';

  @override
  String get headerSkinExample => 'Esempio';

  @override
  String get headerSkinHoneycomb => 'Favo';

  @override
  String get headerSkinStarry => 'Cielo stellato';

  @override
  String get headerSkinStripes => 'Righe';

  @override
  String get headerSkinSkyline => 'Skyline';

  @override
  String get headerSkinSakura => 'Sakura';

  @override
  String get headerSkinMeteor => 'Meteore';

  @override
  String get headerSkinMemphis => 'Memphis';

  @override
  String get headerSkinSilk => 'Seta';

  @override
  String get headerSkinBubbles => 'Bolle';

  @override
  String get headerSkinGalaxy => 'Galassia';

  @override
  String get headerSkinLowPoly => 'Low-poly';

  @override
  String get headerSkinPrism => 'Prisma';

  @override
  String get headerSkinTerrazzo => 'Terrazzo';

  @override
  String get mineAvatarTitle => 'Immagine del profilo';

  @override
  String get mineAvatarFromGallery => 'Scegli dalla galleria';

  @override
  String get mineAvatarFromCamera => 'Scatta una foto';

  @override
  String get mineAvatarDelete => 'Elimina immagine';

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
  String get annualReportTitle => 'Resoconto annuale';

  @override
  String annualReportSubtitle(int year) {
    return 'Ripercorri il tuo $year finanziario';
  }

  @override
  String get annualReportEntrySubtitle => 'Crea il tuo resoconto annuale personale da condividere';

  @override
  String annualReportNoData(int year) {
    return 'Nessun dato per il $year';
  }

  @override
  String get annualReportPage1Title => 'Panoramica dell’anno';

  @override
  String annualReportPage1Subtitle(int year) {
    return 'Il tuo $year di registrazioni';
  }

  @override
  String get annualReportTotalDays => 'Giorni registrati';

  @override
  String get annualReportTotalRecords => 'Movimenti totali';

  @override
  String get annualReportTotalIncome => 'Entrate totali';

  @override
  String get annualReportTotalExpense => 'Spese totali';

  @override
  String get annualReportNetSavings => 'Risparmio netto';

  @override
  String get annualReportPage2Title => 'Analisi delle spese';

  @override
  String get annualReportPage2Subtitle => 'Dove sono andati i tuoi soldi';

  @override
  String get annualReportPage3Title => 'Andamento mensile';

  @override
  String get annualReportPage3Subtitle => '12 mesi di entrate e spese';

  @override
  String get annualReportHighestMonth => 'Mese con più spese';

  @override
  String get annualReportLowestMonth => 'Mese con meno spese';

  @override
  String get annualReportPage4Title => 'Momenti speciali';

  @override
  String get annualReportPage4Subtitle => 'Movimenti da ricordare';

  @override
  String get annualReportLargestExpense => 'Spesa più grande';

  @override
  String get annualReportLargestIncome => 'Entrata più grande';

  @override
  String get annualReportFirstRecord => 'Primo movimento';

  @override
  String get annualReportPage5Title => 'Traguardi';

  @override
  String get annualReportPage5Subtitle => 'I tuoi badge di registrazione';

  @override
  String get annualReportAchievementConsistent => 'Costante';

  @override
  String annualReportAchievementConsistentDesc(int days) {
    return 'Registrazioni per più di $days giorni di fila';
  }

  @override
  String get annualReportAchievementSaver => 'Risparmiatore';

  @override
  String get annualReportAchievementSaverDesc => 'Risparmio netto positivo quest’anno';

  @override
  String get annualReportAchievementDetail => 'Preciso';

  @override
  String annualReportAchievementDetailDesc(int count) {
    return 'Più di $count movimenti registrati';
  }

  @override
  String get annualReportShareButton => 'Crea immagine da condividere';

  @override
  String get annualReportGenerating => 'Creazione del resoconto annuale...';

  @override
  String get annualReportSaveSuccess => 'Immagine del resoconto annuale salvata';

  @override
  String get mineShareApp => 'Condividi l’app';

  @override
  String get mineShareWithFriends => 'Condividi BeeCount con gli amici';

  @override
  String get mineCopyPromoText => 'Copia testo di presentazione';

  @override
  String get mineCopyPromoSubtitle => 'Copialo e condividilo con gli amici';

  @override
  String get mineShareGenerating => 'Creazione dell’immagine...';

  @override
  String get sharePosterAppName => 'BeeCount';

  @override
  String get sharePosterSlogan => 'Conti intelligenti, vita più bella';

  @override
  String get sharePosterFeature1 => 'Dati sicuri·Sotto il tuo controllo';

  @override
  String get sharePosterFeature2 => 'Open source·Verificabile';

  @override
  String get sharePosterFeature3 => 'AI·Foto e voce';

  @override
  String get sharePosterFeature4 => 'Registrazione da foto·Riconoscimento automatico';

  @override
  String get sharePosterFeature5 => 'Più registri·Tema scuro';

  @override
  String get sharePosterFeature6 => 'Cloud self-hosted·Gratis per sempre';

  @override
  String get sharePosterScanText => 'Inquadra per visitare il progetto open source';

  @override
  String get appPromoTagOpenSource => 'Open source';

  @override
  String get appPromoTagFree => 'Gratis';

  @override
  String get appPromoFooterText => 'Segui ogni centesimo, ricorda ogni momento';

  @override
  String userProfileJourneyYears(int years) {
    return 'Esperto da $years anni';
  }

  @override
  String get userProfileJourneyOneYear => 'Un anno di registrazioni';

  @override
  String get userProfileJourneyHalfYear => 'Sei mesi di costanza';

  @override
  String get userProfileJourneyThreeMonths => 'Tre mesi di registrazioni';

  @override
  String get userProfileJourneyOneMonth => 'Primo mese raggiunto';

  @override
  String get userProfileJourneyOneWeek => 'Prima settimana fatta';

  @override
  String get userProfileJourneyStart => 'Inizia il viaggio';

  @override
  String get userProfileDailyAverage => 'Media giornaliera';

  @override
  String get sharePosterSave => 'Salva in galleria';

  @override
  String get sharePosterShare => 'Condividi';

  @override
  String get sharePosterHideIncome => 'Nascondi entrate';

  @override
  String get sharePosterShowIncome => 'Mostra entrate';

  @override
  String get sharePosterSaveSuccess => 'Salvata in galleria';

  @override
  String get shareGuidanceCopyText => 'Tengo i conti delle mie spese con BeeCount: open source, gratis e senza pubblicità! 🐝 Scaricalo: https://github.com/TNT-Likely/BeeCount';

  @override
  String get shareGuidanceCopied => 'Testo copiato';

  @override
  String get sharePosterSaveFailed => 'Salvataggio non riuscito';

  @override
  String get sharePosterPermissionDenied => 'Permesso per la galleria negato, attivalo nelle impostazioni';

  @override
  String get sharePosterGenerating => 'Creazione...';

  @override
  String get sharePosterGenerateFailed => 'Impossibile creare l’immagine, riprova';

  @override
  String get sharePosterNoLedger => 'Prima scegli un registro';

  @override
  String get sharePosterYearTitle => 'Il mio resoconto annuale';

  @override
  String get sharePosterYearSubtitle => 'Registra la vita con i dati, pianifica il futuro con giudizio';

  @override
  String get sharePosterMonthTitle => 'Resoconto del mese';

  @override
  String get sharePosterMonthSubtitle => 'Pianifica con saggezza, spendi con criterio';

  @override
  String get sharePosterLedgerTitle => 'Statistiche del registro';

  @override
  String get sharePosterRecordDays => 'Giorni registrati';

  @override
  String get sharePosterRecordCount => 'Movimenti';

  @override
  String get sharePosterTotalExpense => 'Spese totali';

  @override
  String get sharePosterTotalIncome => 'Entrate totali';

  @override
  String get sharePosterYearBalance => 'Saldo annuale';

  @override
  String get sharePosterYearDeficit => 'Disavanzo annuale';

  @override
  String get sharePosterMonthBalance => 'Saldo mensile';

  @override
  String get sharePosterBalance => 'Saldo totale';

  @override
  String get sharePosterAvgMonthlyExpense => 'Spesa media mensile';

  @override
  String get sharePosterAvgMonthlyIncome => 'Entrata media mensile';

  @override
  String get sharePosterAvgDailyExpense => 'Spesa media giornaliera';

  @override
  String get sharePosterMaxExpenseMonth => 'Mese con più spese';

  @override
  String get sharePosterTopExpense => 'Le 3 spese maggiori';

  @override
  String get sharePosterCompareLastMonth => 'rispetto al mese scorso';

  @override
  String get sharePosterIncreaseRate => 'Aumento';

  @override
  String get sharePosterDecreaseRate => 'Calo';

  @override
  String get sharePosterSavedMoneyTitle => 'Complimenti! Questo mese hai risparmiato';

  @override
  String get sharePosterLedgerName => 'Nome del registro';

  @override
  String get sharePosterUnitDay => 'giorni';

  @override
  String get sharePosterUnitCount => '';

  @override
  String get sharePosterUnitYuan => '';

  @override
  String userProfilePosterStartDate(String date) {
    return 'Registra dal $date';
  }

  @override
  String get userProfilePosterRecordDays => 'Giorni';

  @override
  String get userProfilePosterDaysUnit => 'giorni';

  @override
  String get userProfilePosterRecordCount => 'Movimenti';

  @override
  String get userProfilePosterCountUnit => '';

  @override
  String get userProfilePosterLedgerCount => 'Registri';

  @override
  String get userProfilePosterLedgerUnit => '';

  @override
  String get mineDaysCount => 'Giorni';

  @override
  String get mineTotalRecords => 'Movimenti';

  @override
  String get mineCurrentBalance => 'Saldo del registro';

  @override
  String get mineCloudService => 'Servizio cloud';

  @override
  String get mineCloudServiceLoading => 'Caricamento...';

  @override
  String get mineCloudServiceOffline => 'Modalità predefinita (offline)';

  @override
  String get mineCloudServiceCustom => 'Supabase personalizzato';

  @override
  String get mineCloudServiceWebDAV => 'Servizio cloud personalizzato (WebDAV)';

  @override
  String get mineSyncTitle => 'Sincronizzazione';

  @override
  String get mineSyncNotLoggedIn => 'Accesso non effettuato';

  @override
  String get mineSyncNotConfigured => 'Cloud non configurato';

  @override
  String get mineSyncNoRemote => 'Nessun dato nel cloud';

  @override
  String mineSyncInSync(Object count) {
    return 'Sincronizzato ($count movimenti in locale)';
  }

  @override
  String get mineSyncInSyncSimple => 'Sincronizzato';

  @override
  String mineSyncLocalNewer(Object count) {
    return 'Dati locali più recenti ($count movimenti, consigliato il caricamento)';
  }

  @override
  String get mineSyncLocalNewerSimple => 'Locale più recente';

  @override
  String get mineSyncCloudNewer => 'Cloud più recente (scarica per sincronizzare)';

  @override
  String get mineSyncCloudNewerSimple => 'Cloud più recente';

  @override
  String get mineSyncDifferent => 'Locale e cloud sono diversi, scarica per confrontare';

  @override
  String get mineSyncError => 'Impossibile leggere lo stato';

  @override
  String get mineSyncDetailTitle => 'Dettagli della sincronizzazione';

  @override
  String mineSyncLocalRecords(Object count) {
    return 'Movimenti in locale: $count';
  }

  @override
  String mineSyncCloudRecords(Object count) {
    return 'Movimenti nel cloud: $count';
  }

  @override
  String mineSyncCloudLatest(Object time) {
    return 'Ultimo movimento nel cloud: $time';
  }

  @override
  String mineSyncLocalFingerprint(Object fingerprint) {
    return 'Impronta locale: $fingerprint';
  }

  @override
  String mineSyncCloudFingerprint(Object fingerprint) {
    return 'Impronta nel cloud: $fingerprint';
  }

  @override
  String mineSyncMessage(Object message) {
    return 'Messaggio: $message';
  }

  @override
  String get mineUploadTitle => 'Carica';

  @override
  String get mineUploadNeedLogin => 'Serve l’accesso';

  @override
  String get mineUploadNeedCloudService => 'Disponibile solo con il servizio cloud';

  @override
  String get mineUploadInProgress => 'Caricamento...';

  @override
  String get mineUploadRefreshing => 'Aggiornamento...';

  @override
  String get mineUploadSynced => 'Sincronizzato';

  @override
  String get mineUploadSuccess => 'Caricato';

  @override
  String get mineUploadSuccessMessage => 'Registro attuale sincronizzato nel cloud';

  @override
  String get mineDownloadTitle => 'Scarica e sincronizza';

  @override
  String get mineDownloadNeedCloudService => 'Disponibile solo in modalità servizio cloud';

  @override
  String get mineDownloadComplete => 'Sincronizzazione completata';

  @override
  String mineDownloadResult(Object inserted) {
    return 'Nuovi movimenti: $inserted';
  }

  @override
  String get mineLoginTitle => 'Accedi';

  @override
  String get mineLoginSubtitle => 'Serve solo per la sincronizzazione';

  @override
  String get cloudReloginTitle => 'Accedi di nuovo';

  @override
  String get cloudReloginSuccess => 'Accesso effettuato di nuovo';

  @override
  String get cloudReloginFailed => 'Nuovo accesso non riuscito';

  @override
  String get mineLoggedInEmail => 'Accesso effettuato';

  @override
  String get mineLogoutSubtitle => 'Tocca per uscire';

  @override
  String get mineLogoutConfirmTitle => 'Esci';

  @override
  String get mineLogoutConfirmMessage => 'Vuoi davvero uscire?\nDopo l’uscita non potrai usare la sincronizzazione cloud.';

  @override
  String get mineLogoutButton => 'Esci';

  @override
  String get mineAutoSyncTitle => 'Sincronizzazione automatica del registro';

  @override
  String get mineAutoSyncSubtitle => 'Carica nel cloud dopo ogni registrazione';

  @override
  String get mineAutoSyncNeedLogin => 'Accedi per attivarla';

  @override
  String get mineImportProgressTitle => 'Importazione in background...';

  @override
  String mineImportProgressSubtitle(Object done, Object fail, Object ok, Object total) {
    return 'Avanzamento: $done/$total, riusciti $ok, non riusciti $fail';
  }

  @override
  String get mineImportCompleteTitle => 'Importazione completata';

  @override
  String get mineCategoryManagement => 'Gestione categorie';

  @override
  String get mineCategoryManagementSubtitle => 'Modifica le categorie personalizzate';

  @override
  String get mineCategoryMigration => 'Migrazione categorie';

  @override
  String get mineCategoryMigrationSubtitle => 'Sposta i dati di una categoria in altre categorie';

  @override
  String get mineRecurringTransactions => 'Addebiti ricorrenti';

  @override
  String get mineRecurringTransactionsSubtitle => 'Gestisci gli addebiti ricorrenti';

  @override
  String get mineReminderSettings => 'Promemoria';

  @override
  String get mineReminderSettingsSubtitle => 'Imposta un promemoria giornaliero per registrare';

  @override
  String get minePersonalize => 'Personalizzazione';

  @override
  String get mineDisplayScale => 'Scala di visualizzazione';

  @override
  String get mineDisplayScaleSubtitle => 'Regola la dimensione di testi ed elementi';

  @override
  String get mineCheckUpdate => 'Cerca aggiornamenti';

  @override
  String get mineCheckUpdateSubtitle => 'Ricerca dell’ultima versione';

  @override
  String get mineUpdateDownload => 'Scarica aggiornamento';

  @override
  String get mineFeedback => 'Feedback';

  @override
  String get mineFeedbackSubtitle => 'Segnala problemi o suggerimenti';

  @override
  String get feedbackChooseType => 'Scegli il tipo di feedback';

  @override
  String get feedbackBug => 'Segnalazione di bug';

  @override
  String get feedbackQuestion => 'Domanda sull’uso';

  @override
  String get feedbackFeature => 'Richiesta di funzione';

  @override
  String get feedbackBugHint => 'Segnala un crash, un errore o un risultato inatteso';

  @override
  String get feedbackQuestionHint => 'Chiedi come usare una funzione esistente';

  @override
  String get feedbackFeatureHint => 'Proponi una nuova funzione o un miglioramento';

  @override
  String get mineHelp => 'Aiuto';

  @override
  String get helpCenterOpenInBrowser => 'Apri nel browser';

  @override
  String get helpCenterLoadFailed => 'Caricamento non riuscito. Controlla la connessione.';

  @override
  String get helpCenterRetry => 'Riprova';

  @override
  String get mineHelpSubtitle => 'Documentazione e domande frequenti';

  @override
  String get mineSupportAuthor => 'Metti una stella al progetto ⭐️';

  @override
  String mineSupportAuthorSubtitle(String count) {
    return 'Open source, $count stelle';
  }

  @override
  String get githubStarGuideTitle => 'Come mettere una stella al progetto';

  @override
  String get githubStarGuideContent => 'Tocca il pulsante qui sotto per aprire GitHub, poi tocca l’area indicata nell’immagine per mettere la stella';

  @override
  String get githubStarGuideButton => 'Vai su GitHub';

  @override
  String get categoryEditTitle => 'Modifica categoria';

  @override
  String get categoryNewTitle => 'Nuova categoria';

  @override
  String get categoryDetailTooltip => 'Dettagli categoria';

  @override
  String get categoryMigrationTooltip => 'Migrazione categorie';

  @override
  String get categoryMigrationTitle => 'Migrazione categorie';

  @override
  String get categoryMigrationDescription => 'Come funziona la migrazione';

  @override
  String get categoryMigrationDescriptionContent => '• Sposta tutti i movimenti da una categoria a un’altra\n• Dopo la migrazione tutti i movimenti della categoria di origine passano alla categoria di destinazione\n• L’operazione non si può annullare: scegli con attenzione';

  @override
  String get categoryMigrationTypeLabel => 'Seleziona il tipo';

  @override
  String get categoryMigrationFromLabel => 'Da categoria';

  @override
  String get categoryMigrationFromHint => 'Seleziona la categoria di origine';

  @override
  String get categoryMigrationToLabel => 'A categoria';

  @override
  String get categoryMigrationToHint => 'Seleziona la categoria di destinazione';

  @override
  String get categoryMigrationToHintFirst => 'Seleziona prima la categoria di origine';

  @override
  String get categoryMigrationStartButton => 'Avvia migrazione';

  @override
  String get categoryMigrationCannotTitle => 'Migrazione impossibile';

  @override
  String get categoryMigrationCannotMessage => 'Le categorie selezionate non si possono migrare: controlla il loro stato.';

  @override
  String get categoryExpenseType => 'Categoria di spesa';

  @override
  String get categoryIncomeType => 'Categoria di entrata';

  @override
  String get categoryDefaultTitle => 'Categoria predefinita';

  @override
  String get categoryNameLabel => 'Nome categoria';

  @override
  String get categoryNameHint => 'Inserisci il nome della categoria';

  @override
  String get categoryNameRequired => 'Inserisci il nome della categoria';

  @override
  String get categoryNameTooLong => 'Il nome della categoria non può superare 10 caratteri';

  @override
  String get categoryNameDuplicate => 'Esiste già una categoria con questo nome';

  @override
  String get categoryIconLabel => 'Icona categoria';

  @override
  String get categoryCustomIconTitle => 'Icona personalizzata';

  @override
  String get categoryCustomIconTapToSelect => 'Tocca per scegliere un’immagine';

  @override
  String get categoryCustomIconTapToChange => 'Tocca per cambiare immagine';

  @override
  String get categoryCustomIconError => 'Errore nella scelta dell’immagine';

  @override
  String get categoryCustomIconRequired => 'Scegli un’immagine per l’icona personalizzata';

  @override
  String get categoryCustomIconCrop => 'Ritaglia icona';

  @override
  String get categoryDangerousOperations => 'Operazioni pericolose';

  @override
  String get categoryDeleteTitle => 'Elimina categoria';

  @override
  String get categoryDeleteSubtitle => 'Dopo l’eliminazione non si può recuperare';

  @override
  String get categorySaveError => 'Salvataggio non riuscito';

  @override
  String categoryUpdated(Object name) {
    return 'Categoria \"$name\" aggiornata';
  }

  @override
  String categoryCreated(Object name) {
    return 'Categoria \"$name\" creata';
  }

  @override
  String get categoryCannotDelete => 'Impossibile eliminare';

  @override
  String categoryCannotDeleteMessage(int count) {
    return 'Questa categoria ha $count movimenti. Gestiscili prima.';
  }

  @override
  String get categoryShare => 'Condividi categorie';

  @override
  String get categoryImport => 'Importa categorie';

  @override
  String get categoryClearUnused => 'Elimina categorie inutilizzate';

  @override
  String get categoryClearUnusedTitle => 'Elimina categorie inutilizzate';

  @override
  String categoryClearUnusedMessage(int count) {
    return 'Vuoi davvero eliminare $count categorie inutilizzate? L’operazione non si può annullare.';
  }

  @override
  String get categoryClearUnusedListTitle => 'Categorie da eliminare:';

  @override
  String get categoryClearUnusedEmpty => 'Nessuna categoria inutilizzata';

  @override
  String categoryClearUnusedSuccess(int count) {
    return '$count categorie eliminate';
  }

  @override
  String get categoryClearUnusedFailed => 'Eliminazione non riuscita';

  @override
  String get categoryShareScopeTitle => 'Scegli cosa condividere';

  @override
  String get categoryShareScopeExpense => 'Solo categorie di spesa';

  @override
  String get categoryShareScopeIncome => 'Solo categorie di entrata';

  @override
  String get categoryShareScopeAll => 'Tutte le categorie';

  @override
  String categoryShareSuccess(Object path) {
    return 'Salvato in $path';
  }

  @override
  String get categoryShareSubject => 'Configurazione categorie di BeeCount';

  @override
  String get categoryShareFailed => 'Condivisione non riuscita';

  @override
  String get categoryImportInvalidFile => 'Scegli un pacchetto di categorie (.zip)';

  @override
  String get categoryImportModeTitle => 'Modalità di importazione';

  @override
  String get categoryImportModeMerge => 'Unisci';

  @override
  String get categoryImportModeMergeDesc => 'Mantieni le esistenti e aggiungi le nuove';

  @override
  String get categoryImportModeOverwrite => 'Sovrascrivi';

  @override
  String get categoryImportModeOverwriteDesc => 'Elimina le categorie inutilizzate e poi importa';

  @override
  String get categoryImportSuccess => 'Importazione riuscita';

  @override
  String categoryImportSuccessDetail(int imported, int skipped, int icons) {
    return 'Importate $imported categorie, saltate $skipped, importate $icons icone';
  }

  @override
  String get categoryImportFailed => 'Importazione non riuscita';

  @override
  String get categoryDeleteConfirmTitle => 'Elimina categoria';

  @override
  String categoryDeleteConfirmMessage(Object name) {
    return 'Vuoi davvero eliminare la categoria \"$name\"? L’operazione non si può annullare.';
  }

  @override
  String get categoryDeleteError => 'Eliminazione non riuscita';

  @override
  String categoryDeleted(Object name) {
    return 'Categoria \"$name\" eliminata';
  }

  @override
  String get categoryManageChildren => 'Gestisci';

  @override
  String get categorySubCategoryTitle => 'Sottocategoria';

  @override
  String get categorySubCategoryDescriptionEnabled => 'Questa categoria appartiene a una categoria principale';

  @override
  String get categorySubCategoryDescriptionDisabled => 'Questa è una categoria principale indipendente';

  @override
  String get categoryParentCategoryTitle => 'Categoria principale';

  @override
  String get categoryParentCategoryHint => 'Seleziona la categoria principale';

  @override
  String get categorySelectParentTitle => 'Seleziona la categoria principale';

  @override
  String categorySubCategoryCreated(Object name) {
    return 'Sottocategoria aggiunta: $name';
  }

  @override
  String get categoryParentRequired => 'Seleziona la categoria principale';

  @override
  String get categoryParentRequiredTitle => 'Errore';

  @override
  String get categoryExpenseList => 'Ristorazione-Trasporti-Shopping-Svago-Casa-Famiglia-Telefono-Utenze-Abitazione-Salute-Istruzione-Animali-Sport-Tecnologia-Viaggi-Alcol e fumo-Neonato-Bellezza-Riparazioni-Vita sociale-Studio-Auto-Taxi-Metro-Consegne-Condominio-Parcheggio-Donazioni-Regali fatti-Tasse-Bevande-Abbigliamento-Snack-Soldi regalati-Frutta-Giochi-Libri-Partner-Arredamento-Casalinghi-Lotteria-Azioni-Contributi-Spedizioni-Lavoro';

  @override
  String get categoryIncomeList => 'Stipendio-Investimenti-Soldi ricevuti-Premi-Rimborsi spese-Lavoretti-Regali ricevuti-Interessi-Rimborsi-Rendite-Usato-Sussidi-Rimborso tasse-Fondo pensione';

  @override
  String get categoryExpenseDining => 'Ristorazione-Colazione-Pranzo-Cena-Meituan-Ele.me-JD-Ristorante-Cibo';

  @override
  String get categoryExpenseSnacks => 'Snack-Biscotti-Patatine-Caramelle-Cioccolato-Frutta secca';

  @override
  String get categoryExpenseFruit => 'Frutta-Mele-Banane-Arance-Uva-Anguria-Altra frutta';

  @override
  String get categoryExpenseBeverage => 'Bevande-Bubble tea-Caffè-Succhi-Bibite-Acqua';

  @override
  String get categoryExpensePastry => 'Dolci-Torte-Pane-Dessert-Prodotti da forno';

  @override
  String get categoryExpenseCooking => 'Ingredienti-Verdura-Carne-Pesce-Condimenti-Cereali e olio';

  @override
  String get categoryExpenseShopping => 'Shopping-Vestiti-Scarpe e cappelli-Borse-Accessori-Beni di prima necessità';

  @override
  String get categoryExpensePets => 'Animali-Cibo per animali-Accessori animali-Veterinario-Toelettatura';

  @override
  String get categoryExpenseTransport => 'Trasporti-Metro-Autobus-Taxi-Noleggio con autista-Parcheggio-Carburante';

  @override
  String get categoryExpenseCar => 'Auto-Manutenzione auto-Riparazione auto-Assicurazione auto-Autolavaggio-Multe';

  @override
  String get categoryExpenseClothing => 'Abbigliamento-Maglie-Pantaloni-Vestiti-Scarpe-Accessori moda';

  @override
  String get categoryExpenseDailyGoods => 'Casalinghi-Cura personale-Carta-Pulizia-Cucina';

  @override
  String get categoryExpenseEducation => 'Istruzione-Rette-Corsi-Libri-Cancelleria-Forniture ufficio';

  @override
  String get categoryExpenseInvestLoss => 'Perdite investimenti-Perdite azioni-Perdite fondi-Altre perdite';

  @override
  String get categoryExpenseEntertainment => 'Svago-Cinema-Karaoke-Parco divertimenti-Bar-Altro svago';

  @override
  String get categoryExpenseGame => 'Giochi-Ricariche giochi-Accessori gioco-Abbonamenti giochi';

  @override
  String get categoryExpenseHealthProducts => 'Integratori-Vitamine-Alimenti salutari-Integratori alimentari';

  @override
  String get categoryExpenseSubscription => 'Abbonamenti-Streaming video-Streaming musica-Cloud-Altri abbonamenti';

  @override
  String get categoryExpenseSports => 'Sport-Palestra-Attrezzatura sportiva-Corsi sportivi-Attività all’aperto';

  @override
  String get categoryExpenseHousing => 'Abitazione-Affitto-Condominio-Mutuo-Ristrutturazione';

  @override
  String get categoryExpenseHome => 'Casa-Mobili-Elettrodomestici-Decorazioni-Biancheria';

  @override
  String get categoryExpenseBeauty => 'Bellezza-Cura della pelle-Cosmetici-Estetista-Manicure';

  @override
  String get categoryIncomeSalary => 'Stipendio-Stipendio base-Premio produzione-Tredicesima-Straordinari';

  @override
  String get categoryIncomeInvestment => 'Investimenti-Rendimento fondi-Dividendi-Gestione patrimonio-Altri investimenti';

  @override
  String get categoryIncomeRedPacket => 'Regali in denaro-Soldi per le feste-Soldi per il compleanno-Regali ricambiati';

  @override
  String get categoryIncomeBonus => 'Premi-Premio annuale-Premio trimestrale-Premio progetto-Altri premi';

  @override
  String get categoryIncomeReimbursement => 'Rimborsi spese-Rimborso viaggi-Rimborso pasti-Altri rimborsi spese';

  @override
  String get categoryIncomePartTime => 'Lavoretti-Part time-Entrate extra';

  @override
  String get categoryIncomeGift => 'Regali-Regali di nozze-Regali di compleanno-Altri regali';

  @override
  String get categoryIncomeInterest => 'Interessi-Interessi bancari-Altri interessi';

  @override
  String get categoryIncomeRefund => 'Rimborsi-Resi acquisti-Rimborsi servizi-Altri rimborsi';

  @override
  String get categoryIncomeInvestIncome => 'Rendite-Guadagni azioni-Guadagni fondi-Altre rendite';

  @override
  String get categoryIncomeSecondHand => 'Usato-Oggetti inutilizzati-Vendita usato';

  @override
  String get categoryIncomeSocialBenefit => 'Sussidi-Disoccupazione-Maternità-Altri sussidi';

  @override
  String get categoryIncomeTaxRefund => 'Rimborso tasse-Rimborso IRPEF-Altri rimborsi tasse';

  @override
  String get categoryIncomeProvidentFund => 'Fondo pensione-Riscatto fondo-Interessi fondo';

  @override
  String get personalizeTitle => 'Colore del tema';

  @override
  String get personalizeSubtitle => 'Scegli o personalizza il colore principale dell’app';

  @override
  String get personalizeCustomColor => 'Scegli un colore personalizzato';

  @override
  String get personalizeCustomTitle => 'Personalizzato';

  @override
  String personalizeHue(Object value) {
    return 'Tonalità ($value°)';
  }

  @override
  String personalizeSaturation(Object value) {
    return 'Saturazione ($value%)';
  }

  @override
  String personalizeBrightness(Object value) {
    return 'Luminosità ($value%)';
  }

  @override
  String get personalizeSelectColor => 'Usa questo colore';

  @override
  String get appearanceThemeMode => 'Aspetto';

  @override
  String get appearanceThemeModeSystem => 'Come il sistema';

  @override
  String get appearanceThemeModeLight => 'Chiaro';

  @override
  String get appearanceThemeModeDark => 'Scuro';

  @override
  String get appearanceDarkModePattern => 'Motivo dell’intestazione in modalità scura';

  @override
  String get appearancePatternNone => 'Nessuno';

  @override
  String get appearancePatternIcons => 'Icone ripetute';

  @override
  String get appearancePatternParticles => 'Particelle';

  @override
  String get appearancePatternHoneycomb => 'Nido d’ape';

  @override
  String get appearanceAmountFormat => 'Formato del saldo';

  @override
  String get appearanceAmountFormatFull => 'Importo completo';

  @override
  String get appearanceAmountFormatFullDesc => 'Mostra l’importo intero, es. 123,456.78';

  @override
  String get appearanceAmountFormatCompact => 'Compatto';

  @override
  String get appearanceAmountFormatCompactDesc => 'Abbrevia gli importi grandi, es. 12.3K (solo per il saldo dei conti)';

  @override
  String get appearanceSkinAnimation => 'Animazione della skin';

  @override
  String get appearanceSkinAnimationDesc => 'Disattivala per fermare le skin animate su un fotogramma e risparmiare batteria';

  @override
  String get appearanceShowTransactionTime => 'Mostra l’ora dei movimenti';

  @override
  String get appearanceShowTransactionTimeDesc => 'Mostra l’ora nell’elenco dei movimenti e permetti di sceglierla in modifica';

  @override
  String get appearanceNoteDisplay => 'Visualizzazione note';

  @override
  String get appearanceNoteDisplayCategory => 'Prima la categoria';

  @override
  String get appearanceNoteDisplayCategoryDesc => 'Mostra la categoria, con la nota tra parentesi';

  @override
  String get appearanceNoteDisplayNote => 'Prima la nota';

  @override
  String get appearanceNoteDisplayNoteDesc => 'Mostra la nota se c’è, altrimenti la categoria';

  @override
  String get appearanceNoteHistory => 'Note recenti';

  @override
  String get appearanceNoteHistoryScope => 'Mostra';

  @override
  String get appearanceNoteHistoryScopeAllCategories => 'Tutte le categorie';

  @override
  String get appearanceNoteHistoryScopeCurrentCategory => 'Categoria attuale';

  @override
  String get appearanceNoteHistorySort => 'Ordina per';

  @override
  String get appearanceNoteHistorySortFrequency => 'Frequenza d’uso';

  @override
  String get appearanceNoteHistorySortRecent => 'Più recenti';

  @override
  String get appearanceNoteHistoryLimit => 'Numero massimo';

  @override
  String get appearanceNoteHistoryLimitHint => 'Inserisci un valore da 1 a 100';

  @override
  String get appearanceNoteHistoryLimitInvalid => 'Inserisci un numero intero da 1 a 100';

  @override
  String get appearanceColorScheme => 'Colori di entrate e spese';

  @override
  String get appearanceColorSchemeOn => 'Rosso per le entrate · Verde per le spese';

  @override
  String get appearanceColorSchemeOff => 'Rosso per le spese · Verde per le entrate';

  @override
  String get appearanceColorSchemeOnDesc => 'Il rosso indica le entrate, il verde le spese';

  @override
  String get appearanceColorSchemeOffDesc => 'Il rosso indica le spese, il verde le entrate';

  @override
  String fontSettingsCurrentScale(Object scale) {
    return 'Scala attuale: x$scale';
  }

  @override
  String get fontSettingsPreview => 'Anteprima';

  @override
  String get fontSettingsPreviewText => 'Oggi ho speso 23,50 per il pranzo, lo registro;\nQuesto mese ho registrato per 45 giorni, 320 movimenti;\nLa costanza paga!';

  @override
  String fontSettingsCurrentLevel(Object level, Object scale) {
    return 'Livello attuale: $level (scala x$scale)';
  }

  @override
  String get fontSettingsQuickLevel => 'Livelli rapidi';

  @override
  String get fontSettingsCustomAdjust => 'Regolazione personalizzata';

  @override
  String get fontSettingsDescription => 'Nota: con questa impostazione la visualizzazione a 1.0x è uguale su tutti i dispositivi, perché le differenze vengono compensate in automatico; regola i valori per adattare la scala a partire da questa base.';

  @override
  String get fontSettingsExtraSmall => 'Minuscolo';

  @override
  String get fontSettingsVerySmall => 'Molto piccolo';

  @override
  String get fontSettingsSmall => 'Piccolo';

  @override
  String get fontSettingsStandard => 'Standard';

  @override
  String get fontSettingsLarge => 'Grande';

  @override
  String get fontSettingsBig => 'Più grande';

  @override
  String get fontSettingsVeryBig => 'Molto grande';

  @override
  String get fontSettingsExtraBig => 'Enorme';

  @override
  String get fontSettingsMoreStyles => 'Altri stili';

  @override
  String get fontSettingsPageTitle => 'Titolo pagina';

  @override
  String get fontSettingsBlockTitle => 'Titolo sezione';

  @override
  String get fontSettingsBodyExample => 'Testo normale';

  @override
  String get fontSettingsLabelExample => 'Testo etichetta';

  @override
  String get fontSettingsStrongNumber => 'Numero in evidenza';

  @override
  String get fontSettingsListTitle => 'Titolo voce elenco';

  @override
  String get fontSettingsListSubtitle => 'Testo di aiuto';

  @override
  String get fontSettingsScreenInfo => 'Adattamento allo schermo';

  @override
  String get fontSettingsScreenDensity => 'Densità schermo';

  @override
  String get fontSettingsScreenWidth => 'Larghezza schermo';

  @override
  String get fontSettingsDeviceScale => 'Scala dispositivo';

  @override
  String get fontSettingsUserScale => 'Scala utente';

  @override
  String get fontSettingsFinalScale => 'Scala finale';

  @override
  String get fontSettingsBaseDevice => 'Dispositivo di riferimento';

  @override
  String get fontSettingsRecommendedScale => 'Scala consigliata';

  @override
  String get fontSettingsYes => 'Sì';

  @override
  String get fontSettingsNo => 'No';

  @override
  String get fontSettingsScaleExample => 'Questo riquadro e le spaziature si adattano al dispositivo';

  @override
  String get fontSettingsPreciseAdjust => 'Regolazione precisa';

  @override
  String get fontSettingsResetTo1x => 'Ripristina 1.0x';

  @override
  String get fontSettingsAdaptBase => 'Adatta alla base';

  @override
  String get reminderTitle => 'Promemoria di registrazione';

  @override
  String get reminderSubtitle => 'Imposta l’ora del promemoria giornaliero';

  @override
  String get reminderDailyTitle => 'Promemoria giornaliero';

  @override
  String get reminderDailySubtitle => 'Se attivo, ti ricorda di registrare all’ora scelta';

  @override
  String get reminderDailyBody => 'Non dimenticare di registrare le entrate e le spese di oggi 💰';

  @override
  String get reminderTimeTitle => 'Ora del promemoria';

  @override
  String get commonSelectTime => 'Scegli l’ora';

  @override
  String get reminderTestNotification => 'Invia notifica di prova';

  @override
  String get reminderTestSent => 'Notifica di prova inviata';

  @override
  String get reminderTestTitle => 'Notifica di prova';

  @override
  String get reminderTestBody => 'Questa è una notifica di prova, toccala per vedere l’effetto';

  @override
  String get reminderCheckBattery => 'Controlla l’ottimizzazione della batteria';

  @override
  String get reminderBatteryStatus => 'Stato ottimizzazione batteria';

  @override
  String reminderManufacturer(Object value) {
    return 'Produttore: $value';
  }

  @override
  String reminderModel(Object value) {
    return 'Modello: $value';
  }

  @override
  String reminderAndroidVersion(Object value) {
    return 'Versione Android: $value';
  }

  @override
  String get reminderBatteryIgnored => 'Ottimizzazione batteria: ignorata ✅';

  @override
  String get reminderBatteryNotIgnored => 'Ottimizzazione batteria: non ignorata ⚠️';

  @override
  String get reminderBatteryAdvice => 'Disattiva l’ottimizzazione della batteria per ricevere le notifiche';

  @override
  String get reminderCheckChannel => 'Controlla il canale di notifica';

  @override
  String get reminderChannelStatus => 'Stato del canale di notifica';

  @override
  String get reminderChannelEnabled => 'Canale attivo: sì ✅';

  @override
  String get reminderChannelDisabled => 'Canale attivo: no ❌';

  @override
  String reminderChannelImportance(Object value) {
    return 'Importanza: $value';
  }

  @override
  String get reminderChannelSoundOn => 'Suono: attivo 🔊';

  @override
  String get reminderChannelSoundOff => 'Suono: disattivo 🔇';

  @override
  String get reminderChannelVibrationOn => 'Vibrazione: attiva 📳';

  @override
  String get reminderChannelVibrationOff => 'Vibrazione: disattiva';

  @override
  String get reminderChannelDndBypass => 'Non disturbare: può ignorarlo';

  @override
  String get reminderChannelDndNoBypass => 'Non disturbare: non può ignorarlo';

  @override
  String get reminderChannelAdvice => '⚠️ Impostazioni consigliate:';

  @override
  String get reminderChannelAdviceImportance => '• Importanza: urgente o alta';

  @override
  String get reminderChannelAdviceSound => '• Attiva suono e vibrazione';

  @override
  String get reminderChannelAdviceBanner => '• Consenti le notifiche a banner';

  @override
  String get reminderChannelAdviceXiaomi => '• Sui telefoni Xiaomi va configurato ogni canale';

  @override
  String get reminderChannelGood => '✅ Canale di notifica configurato bene';

  @override
  String get reminderOpenAppSettings => 'Apri impostazioni app';

  @override
  String get reminderAppSettingsMessage => 'Nelle impostazioni consenti le notifiche e disattiva l’ottimizzazione della batteria';

  @override
  String get reminderDescription => 'Suggerimento: con il promemoria attivo, il sistema ti manda ogni giorno una notifica all’ora scelta per ricordarti di registrare entrate e spese.';

  @override
  String get reminderIOSInstructions => '🍎 Impostazioni notifiche iOS:\n• Impostazioni > Notifiche > BeeCount\n• Attiva \"Consenti notifiche\"\n• Stile di notifica: banner o avviso\n• Attiva suono e vibrazione\n\n⚠️ Importante:\n• Su iOS le notifiche locali dipendono dal processo dell’app\n• Non chiudere l’app a forza dal multitasking\n• Le notifiche funzionano con l’app in primo piano o in background\n• Se chiudi l’app a forza, le notifiche non arrivano\n\n💡 Consigli:\n• Esci dall’app tornando alla schermata Home\n• iOS gestisce da solo le app in background\n• Lascia l’app in background per ricevere i promemoria';

  @override
  String get reminderAndroidInstructions => 'Se le notifiche non funzionano, controlla che:\n• l’app possa inviare notifiche\n• l’ottimizzazione della batteria/risparmio energetico sia disattivata per l’app\n• l’app possa funzionare in background e avviarsi da sola\n• da Android 12 in poi serve il permesso per le sveglie esatte\n\n📱 Impostazioni particolari sui telefoni Xiaomi:\n• Impostazioni > App > Gestisci app > BeeCount > Notifiche\n• Tocca il canale \"Promemoria di registrazione\"\n• Imposta l’importanza su \"Urgente\" o \"Alta\"\n• Attiva \"Notifiche a banner\", \"Suono\", \"Vibrazione\"\n• Sicurezza > Gestisci app > Autorizzazioni > Avvio automatico\n\n🔒 Bloccare l’app in background:\n• Trova BeeCount nelle app recenti\n• Trascina in basso la scheda dell’app per far comparire il lucchetto\n• Tocca il lucchetto per evitare che venga chiusa';

  @override
  String get categoryDetailLoadFailed => 'Caricamento non riuscito';

  @override
  String get categoryDetailSummaryTitle => 'Riepilogo categoria';

  @override
  String get categoryDetailTotalCount => 'Numero totale';

  @override
  String get categoryDetailTotalAmount => 'Importo totale';

  @override
  String get categoryDetailAverageAmount => 'Importo medio';

  @override
  String get categoryDetailSortTitle => 'Ordina';

  @override
  String get categoryDetailSortTimeDesc => 'Data ↓';

  @override
  String get categoryDetailSortTimeAsc => 'Data ↑';

  @override
  String get categoryDetailSortAmountDesc => 'Importo ↓';

  @override
  String get categoryDetailSortAmountAsc => 'Importo ↑';

  @override
  String get categoryDetailNoTransactions => 'Nessun movimento';

  @override
  String get categoryDetailNoTransactionsSubtext => 'Ancora nessun movimento in questa categoria';

  @override
  String get categoryDetailDeleteFailed => 'Eliminazione non riuscita';

  @override
  String get categoryMigrationConfirmTitle => 'Conferma migrazione';

  @override
  String categoryMigrationConfirmMessage(Object count, Object fromName, Object toName) {
    return 'Spostare $count movimenti da \"$fromName\" a \"$toName\"?\n\nL’operazione non si può annullare!';
  }

  @override
  String get categoryMigrationConfirmOk => 'Conferma migrazione';

  @override
  String get categoryMigrationCompleteTitle => 'Migrazione completata';

  @override
  String categoryMigrationCompleteMessage(Object count, Object fromName, Object toName) {
    return '$count movimenti spostati da \"$fromName\" a \"$toName\".';
  }

  @override
  String get categoryMigrationFailedTitle => 'Migrazione non riuscita';

  @override
  String categoryMigrationFailedMessage(Object error) {
    return 'Errore di migrazione: $error';
  }

  @override
  String categoryMigrationTransactionLabel(int count) {
    return '$count movimenti';
  }

  @override
  String get mineImportCompleteAllSuccess => 'Tutto riuscito';

  @override
  String get mineCheckUpdateDetecting => 'Ricerca aggiornamenti...';

  @override
  String get mineCheckUpdateSubtitleDetecting => 'Ricerca dell’ultima versione';

  @override
  String get mineUpdateDownloadTitle => 'Scarica aggiornamento';

  @override
  String get cloudTest => 'Prova';

  @override
  String get cloudSwitched => 'Servizio cambiato';

  @override
  String get cloudSwitchFailed => 'Cambio non riuscito';

  @override
  String get cloudSupabaseUrlLabel => 'URL Supabase';

  @override
  String get cloudSupabaseUrlHint => 'https://xxx.supabase.co';

  @override
  String get cloudAnonKeyLabel => 'Anon Key';

  @override
  String get cloudSelectServiceType => 'Scegli il tipo di servizio cloud';

  @override
  String get cloudMultiDeviceWarningTitle => 'Consigli per più dispositivi';

  @override
  String get cloudMultiDeviceWarningMessage => 'Carica prima di cambiare dispositivo e scarica sul nuovo prima di modificare. Non modificare lo stesso registro su due dispositivi insieme. Tocca per i dettagli →';

  @override
  String get cloudWebdavUrlLabel => 'URL del server WebDAV';

  @override
  String get cloudWebdavUrlHint => 'https://dav.jianguoyun.com/dav/';

  @override
  String get cloudWebdavUsernameLabel => 'Nome utente';

  @override
  String get cloudWebdavPasswordLabel => 'Password';

  @override
  String get cloudWebdavPathHint => '/BeeCount';

  @override
  String get cloudS3EndpointLabel => 'Endpoint';

  @override
  String get cloudS3EndpointHint => 's3.amazonaws.com o endpoint personalizzato';

  @override
  String get cloudS3RegionLabel => 'Regione';

  @override
  String get cloudS3RegionHint => 'us-east-1 (vuoto per automatico)';

  @override
  String get cloudS3AccessKeyLabel => 'Access Key';

  @override
  String get cloudS3AccessKeyHint => 'Il tuo Access Key ID';

  @override
  String get cloudS3SecretKeyLabel => 'Secret Key';

  @override
  String get cloudS3SecretKeyHint => 'La tua Secret Access Key';

  @override
  String get cloudS3BucketLabel => 'Nome del bucket';

  @override
  String get cloudS3BucketHint => 'beecount-data';

  @override
  String get cloudS3UseSSLLabel => 'Usa HTTPS';

  @override
  String get cloudS3PortLabel => 'Porta (facoltativa)';

  @override
  String get cloudS3PortHint => 'Vuoto per la predefinita';

  @override
  String get cloudSupabaseBucketLabel => 'Nome del bucket di archiviazione';

  @override
  String get cloudSupabaseBucketHint => 'Vuoto per il predefinito: beecount-backups';

  @override
  String get authRememberAccount => 'Ricorda l’account';

  @override
  String get authRememberAccountHint => 'Compila in automatico al prossimo accesso (solo Supabase)';

  @override
  String get cloudConfigSaved => 'Configurazione salvata';

  @override
  String get cloudTestSuccess => 'Prova di connessione riuscita!';

  @override
  String get cloudTestFailed => 'Prova di connessione non riuscita, controlla che la configurazione sia corretta.';

  @override
  String get cloudTestError => 'Prova non riuscita';

  @override
  String get authLogin => 'Accedi';

  @override
  String get authEmail => 'Email';

  @override
  String get authPassword => 'Password';

  @override
  String get authInvalidEmail => 'Inserisci un indirizzo email valido';

  @override
  String get authNoAccountYet => 'Non hai ancora un account? ';

  @override
  String get authViewRegisterGuide => 'Scopri come registrarti';

  @override
  String get authErrorInvalidCredentials => 'Email o password errate.';

  @override
  String get authErrorEmailNotConfirmed => 'Email non verificata: completa la verifica dalla tua email prima di accedere.';

  @override
  String get authErrorRateLimit => 'Troppi tentativi, riprova più tardi.';

  @override
  String get authErrorNetworkIssue => 'Errore di rete, controlla la connessione e riprova.';

  @override
  String get authErrorLoginFailed => 'Accesso non riuscito, riprova più tardi.';

  @override
  String get authErrorEmailInvalid => 'Indirizzo email non valido, controlla che sia scritto bene.';

  @override
  String get authErrorWeakPassword => 'Password troppo semplice: usa lettere e numeri, almeno 6 caratteri.';

  @override
  String get importSelectCsvFile => 'Scegli un file da importare (CSV/TSV/XLSX)';

  @override
  String get exportTitle => 'Esporta';

  @override
  String get exportDescription => 'Esporta in CSV i movimenti del registro selezionato.';

  @override
  String get exportDateRange => 'Periodo';

  @override
  String get exportAllDates => 'Sempre';

  @override
  String get exportThisMonth => 'Questo mese';

  @override
  String get exportLastMonth => 'Mese scorso';

  @override
  String get exportCustomDates => 'Personalizzato';

  @override
  String get exportCustomDateRangeTitle => 'Periodo personalizzato';

  @override
  String get exportCountingTransactions => 'Conteggio dei movimenti…';

  @override
  String get exportRetryCount => 'Riprova';

  @override
  String get exportCountFailed => 'Impossibile contare i movimenti.';

  @override
  String get exportEmptyRange => 'Non ci sono movimenti in questo periodo. Il CSV conterrà solo la riga di intestazione.';

  @override
  String exportCountedButton(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Esporta $countString movimenti',
      one: 'Esporta 1 movimento',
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
      other: 'Esporta e condividi $countString movimenti',
      one: 'Esporta e condividi 1 movimento',
    );
    return '$_temp0';
  }

  @override
  String get exportButtonIOS => 'Esporta e condividi';

  @override
  String get exportButtonAndroid => 'Esporta dati';

  @override
  String exportSavedTo(String path) {
    return 'Salvato in: $path';
  }

  @override
  String get exportCsvHeaderType => 'Tipo';

  @override
  String get exportCsvHeaderCategory => 'Categoria';

  @override
  String get exportCsvHeaderSubCategory => 'Sottocategoria';

  @override
  String get exportCsvHeaderAmount => 'Importo';

  @override
  String get exportCsvHeaderAccount => 'Conto';

  @override
  String get exportCsvHeaderFromAccount => 'Conto di origine';

  @override
  String get exportCsvHeaderToAccount => 'Conto di destinazione';

  @override
  String get exportCsvHeaderNote => 'Nota';

  @override
  String get exportCsvHeaderTime => 'Data';

  @override
  String get exportCsvHeaderTags => 'Tag';

  @override
  String get exportCsvHeaderAttachments => 'Allegati';

  @override
  String get exportShareText => 'File esportato da BeeCount';

  @override
  String get exportSuccessTitle => 'Esportazione riuscita';

  @override
  String exportSuccessMessageIOS(String path) {
    return 'Salvato e disponibile nella cronologia di condivisione:\n$path';
  }

  @override
  String exportSuccessMessageAndroid(String path) {
    return 'Salvato in:\n$path';
  }

  @override
  String get exportFailedTitle => 'Esportazione non riuscita';

  @override
  String get exportTypeIncome => 'Entrata';

  @override
  String get exportTypeExpense => 'Spesa';

  @override
  String get exportTypeTransfer => 'Trasferimento';

  @override
  String get personalizeThemeHoney => 'Giallo ape';

  @override
  String get personalizeThemeOrange => 'Arancio fiamma';

  @override
  String get personalizeThemeGreen => 'Verde smeraldo';

  @override
  String get personalizeThemePurple => 'Loto viola';

  @override
  String get personalizeThemePink => 'Rosa ciliegio';

  @override
  String get personalizeThemeBlue => 'Azzurro cielo';

  @override
  String get personalizeThemeMint => 'Luna nel bosco';

  @override
  String get personalizeThemeSand => 'Duna al tramonto';

  @override
  String get personalizeThemeLavender => 'Neve e pini';

  @override
  String get personalizeThemeSky => 'Nebbia incantata';

  @override
  String get personalizeThemeWarmOrange => 'Arancio caldo';

  @override
  String get personalizeThemeMintGreen => 'Verde menta';

  @override
  String get personalizeThemeRoseGold => 'Oro rosa';

  @override
  String get personalizeThemeDeepBlue => 'Blu profondo';

  @override
  String get personalizeThemeMapleRed => 'Rosso acero';

  @override
  String get personalizeThemeEmerald => 'Smeraldo';

  @override
  String get personalizeThemeLavenderPurple => 'Lavanda';

  @override
  String get personalizeThemeAmber => 'Ambra';

  @override
  String get personalizeThemeRouge => 'Rosso rossetto';

  @override
  String get personalizeThemeIndigo => 'Blu indaco';

  @override
  String get personalizeThemeOlive => 'Verde oliva';

  @override
  String get personalizeThemeCoral => 'Rosa corallo';

  @override
  String get personalizeThemeDarkGreen => 'Verde scuro';

  @override
  String get personalizeThemeViolet => 'Viola';

  @override
  String get personalizeThemeSunset => 'Arancio tramonto';

  @override
  String get personalizeThemePeacock => 'Blu pavone';

  @override
  String get personalizeThemeLime => 'Verde lime';

  @override
  String get analyticsMonthlyAvg => 'Media mensile';

  @override
  String get analyticsDailyAvg => 'Media giornaliera';

  @override
  String get analyticsOverallAvg => 'Media complessiva';

  @override
  String get analyticsTotalIncome => 'Entrate totali: ';

  @override
  String get analyticsTotalExpense => 'Spese totali: ';

  @override
  String get analyticsBalance => 'Saldo: ';

  @override
  String analyticsAvgIncome(String avgLabel) {
    return 'Entrate ($avgLabel): ';
  }

  @override
  String analyticsAvgExpense(String avgLabel) {
    return 'Spese ($avgLabel): ';
  }

  @override
  String get analyticsExpense => 'Spese';

  @override
  String get analyticsIncome => 'Entrate';

  @override
  String analyticsTotal(String type) {
    return 'Totale $type: ';
  }

  @override
  String analyticsAverage(String avgLabel) {
    return '$avgLabel: ';
  }

  @override
  String get updateCheckTitle => 'Cerca aggiornamenti';

  @override
  String updateNewVersionTitle(String version) {
    return 'Nuova versione $version disponibile';
  }

  @override
  String get updateNoApkFound => 'Link per scaricare l’APK non trovato';

  @override
  String get updateAlreadyLatest => 'Hai già l’ultima versione';

  @override
  String get updateCheckFailed => 'Ricerca aggiornamenti non riuscita';

  @override
  String get updatePermissionDenied => 'Permesso negato';

  @override
  String get updateUserCancelled => 'Annullato dall’utente';

  @override
  String get updateDownloadTitle => 'Scarica aggiornamento';

  @override
  String updateDownloading(String percent) {
    return 'Download: $percent%';
  }

  @override
  String get updateDownloadBackgroundHint => 'Puoi mettere l’app in background, il download continua';

  @override
  String get updateCancelButton => 'Annulla';

  @override
  String get updateBackgroundDownload => 'Scarica in background';

  @override
  String get updateLaterButton => 'Più tardi';

  @override
  String get updateDownloadButton => 'Scarica';

  @override
  String get updateInstallingCachedApk => 'Installazione dell’APK già scaricato';

  @override
  String get updateDownloadComplete => 'Download completato';

  @override
  String get updateInstallStarted => 'Download completato, installazione avviata';

  @override
  String get updateInstallFailed => 'Installazione non riuscita';

  @override
  String get updateDownloadFailed => 'Download non riuscito';

  @override
  String get updateInstallNow => 'Installa ora';

  @override
  String get updateNotificationPermissionTitle => 'Permesso per le notifiche negato';

  @override
  String get updateCheckFailedTitle => 'Ricerca aggiornamenti non riuscita';

  @override
  String get updateDownloadFailedTitle => 'Download non riuscito';

  @override
  String get updateGoToGitHub => 'Vai su GitHub';

  @override
  String get updateCannotOpenLink => 'Impossibile aprire il link';

  @override
  String get updateManualVisit => 'Apri a mano nel browser:\\nhttps://github.com/TNT-Likely/BeeCount/releases';

  @override
  String get updateNoLocalApkTitle => 'Nessun pacchetto di aggiornamento trovato';

  @override
  String get updateInstallPackageTitle => 'Installa pacchetto di aggiornamento';

  @override
  String get updateMultiplePackagesTitle => 'Trovati più pacchetti di aggiornamento';

  @override
  String get updateSearchFailedTitle => 'Ricerca non riuscita';

  @override
  String get updateFoundCachedPackageTitle => 'Trovato un aggiornamento già scaricato';

  @override
  String get updateIgnoreButton => 'Ignora';

  @override
  String get updateInstallFailedTitle => 'Installazione non riuscita';

  @override
  String get updateInstallFailedMessage => 'Impossibile avviare l’installazione dell’APK, controlla i permessi del file.';

  @override
  String get updateErrorTitle => 'Errore';

  @override
  String get updateCheckingPermissions => 'Controllo dei permessi...';

  @override
  String get updateCheckingCache => 'Controllo della cache locale...';

  @override
  String get updatePreparingDownload => 'Preparazione del download...';

  @override
  String get updateUserCancelledDownload => 'Download annullato dall’utente';

  @override
  String get updateStartingInstaller => 'Avvio dell’installazione...';

  @override
  String get updateInstallerStarted => 'Installazione avviata';

  @override
  String get updateInstallationFailed => 'Installazione non riuscita';

  @override
  String get updateDownloadCompleted => 'Download completato';

  @override
  String get updateDownloadCompletedManual => 'Download completato, puoi installarlo a mano';

  @override
  String get updateDownloadCompletedDialog => 'Download completato, installalo a mano (errore della finestra)';

  @override
  String get updateDownloadCompletedContext => 'Download completato, installalo a mano';

  @override
  String get updateDownloadFailedGeneric => 'Download non riuscito';

  @override
  String get updateCheckingUpdate => 'Ricerca aggiornamenti...';

  @override
  String get updateCurrentLatestVersion => 'Hai già l’ultima versione';

  @override
  String get updateCheckFailedGeneric => 'Ricerca aggiornamenti non riuscita';

  @override
  String updateDownloadProgress(String percent) {
    return 'Download: $percent%';
  }

  @override
  String updateCheckingUpdateError(String error) {
    return 'Ricerca aggiornamenti non riuscita: $error';
  }

  @override
  String get updateNoLocalApkFoundMessage => 'Nessun pacchetto di aggiornamento scaricato.\\n\\nScarica prima la nuova versione da \"Cerca aggiornamenti\".';

  @override
  String updateInstallPackageFoundMessage(String fileName, String fileSize, String time) {
    return 'Trovato un pacchetto di aggiornamento:\\n\\nNome file: $fileName\\nDimensione: ${fileSize}MB\\nScaricato: $time\\n\\nInstallarlo subito?';
  }

  @override
  String updateMultiplePackagesFoundMessage(int count, String path) {
    return 'Trovati $count pacchetti di aggiornamento.\\n\\nTi consigliamo di usare l’ultima versione scaricata o di installarla a mano dal file manager.\\n\\nPosizione dei file: $path';
  }

  @override
  String updateSearchLocalApkError(String error) {
    return 'Errore durante la ricerca dei pacchetti di aggiornamento locali: $error';
  }

  @override
  String updateCachedPackageFoundMessage(String fileName, String fileSize) {
    return 'Trovato un pacchetto di aggiornamento già scaricato:\\n\\nNome file: $fileName\\nDimensione: ${fileSize}MB\\n\\nInstallarlo subito?';
  }

  @override
  String updateReadCachedPackageError(String error) {
    return 'Impossibile leggere il pacchetto di aggiornamento in cache: $error';
  }

  @override
  String get updateOk => 'OK';

  @override
  String get updateCannotOpenLinkTitle => 'Impossibile aprire il link';

  @override
  String get updateCachedVersionTitle => 'Trovata una versione già scaricata';

  @override
  String get updateCachedVersionMessage => 'Trovato un pacchetto di installazione già scaricato... Tocca \\\"OK\\\" per installarlo subito, \\\"Annulla\\\" per chiudere...';

  @override
  String get updateConfirmDownload => 'Scarica e installa ora';

  @override
  String get updateDownloadCompleteTitle => 'Download completato';

  @override
  String get updateInstallConfirmMessage => 'La nuova versione è stata scaricata. Installarla ora?';

  @override
  String get updateMirrorSelectTitle => 'Scegli l’acceleratore di download';

  @override
  String get updateMirrorSelectHint => 'Se il download è lento, scegli un mirror più veloce. Tocca \"Prova\" per misurare la latenza.';

  @override
  String get updateMirrorTestButton => 'Prova';

  @override
  String updateMirrorTesting(int completed, int total) {
    return 'Prova $completed/$total...';
  }

  @override
  String get updateMirrorDirectHint => 'Per chi ha una buona connessione';

  @override
  String updateDownloadMirror(String mirror) {
    return 'Sorgente: $mirror';
  }

  @override
  String get updateMirrorSettingTitle => 'Acceleratore di download';

  @override
  String get updateNotificationPermissionGuideText => 'Le notifiche sull’avanzamento del download sono disattivate, ma il download funziona lo stesso. Per vedere l’avanzamento:';

  @override
  String get updateNotificationGuideStep1 => 'Vai in Impostazioni di sistema > App';

  @override
  String get updateNotificationGuideStep2 => 'Trova l’app \\\"BeeCount\\\"';

  @override
  String get updateNotificationGuideStep3 => 'Attiva il permesso per le notifiche';

  @override
  String get updateNotificationGuideInfo => 'Il download continua normalmente in background anche senza notifiche';

  @override
  String get currencyCNY => 'Yuan cinese';

  @override
  String get currencyUSD => 'Dollaro statunitense';

  @override
  String get currencyEUR => 'Euro';

  @override
  String get currencyJPY => 'Yen giapponese';

  @override
  String get currencyHKD => 'Dollaro di Hong Kong';

  @override
  String get currencyTWD => 'Nuovo dollaro taiwanese';

  @override
  String get currencyGBP => 'Sterlina britannica';

  @override
  String get currencyAUD => 'Dollaro australiano';

  @override
  String get currencyCAD => 'Dollaro canadese';

  @override
  String get currencyKRW => 'Won sudcoreano';

  @override
  String get currencySGD => 'Dollaro di Singapore';

  @override
  String get currencyMYR => 'Ringgit malese';

  @override
  String get currencyTHB => 'Baht thailandese';

  @override
  String get currencyIDR => 'Rupia indonesiana';

  @override
  String get currencyPHP => 'Peso filippino';

  @override
  String get currencyVND => 'Dong vietnamita';

  @override
  String get currencyINR => 'Rupia indiana';

  @override
  String get currencyRUB => 'Rublo russo';

  @override
  String get currencyBYN => 'Rublo bielorusso';

  @override
  String get currencyNZD => 'Dollaro neozelandese';

  @override
  String get currencyCHF => 'Franco svizzero';

  @override
  String get currencySEK => 'Corona svedese';

  @override
  String get currencyNOK => 'Corona norvegese';

  @override
  String get currencyDKK => 'Corona danese';

  @override
  String get currencyBRL => 'Real brasiliano';

  @override
  String get currencyMXN => 'Peso messicano';

  @override
  String get currencyTRY => 'Lira turca';

  @override
  String get currencyZAR => 'Rand sudafricano';

  @override
  String get currencyAED => 'Dirham degli Emirati';

  @override
  String get currencySAR => 'Riyal saudita';

  @override
  String get currencyPLN => 'Złoty polacco';

  @override
  String get currencyCZK => 'Corona ceca';

  @override
  String get currencyHUF => 'Fiorino ungherese';

  @override
  String get currencyARS => 'Peso argentino';

  @override
  String get currencyCLP => 'Peso cileno';

  @override
  String get currencyCOP => 'Peso colombiano';

  @override
  String get currencyPEN => 'Sol peruviano';

  @override
  String get currencyEGP => 'Sterlina egiziana';

  @override
  String get currencyNGN => 'Naira nigeriana';

  @override
  String get currencyKZT => 'Tenge kazako';

  @override
  String get currencyUAH => 'Grivnia ucraina';

  @override
  String get currencyILS => 'Nuovo shekel israeliano';

  @override
  String get currencyPKR => 'Rupia pakistana';

  @override
  String get currencyBDT => 'Taka bengalese';

  @override
  String get currencyLKR => 'Rupia singalese';

  @override
  String get currencyMMK => 'Kyat birmano';

  @override
  String get webdavConfiguredTitle => 'Servizio cloud WebDAV configurato';

  @override
  String get webdavConfiguredMessage => 'Il servizio cloud WebDAV usa le credenziali inserite nella configurazione, non serve un altro accesso.';

  @override
  String get recurringTransactionTitle => 'Addebiti ricorrenti';

  @override
  String get recurringTransactionAdd => 'Aggiungi addebito ricorrente';

  @override
  String get recurringTransactionEdit => 'Modifica addebito ricorrente';

  @override
  String get recurringTransactionFrequency => 'Frequenza';

  @override
  String get recurringTransactionDaily => 'Ogni giorno';

  @override
  String get recurringTransactionWeekly => 'Ogni settimana';

  @override
  String get recurringTransactionMonthly => 'Ogni mese';

  @override
  String get recurringTransactionYearly => 'Ogni anno';

  @override
  String get recurringTransactionInterval => 'Intervallo';

  @override
  String get recurringTransactionDayOfMonth => 'Giorno del mese';

  @override
  String get recurringTransactionStartDate => 'Data di inizio';

  @override
  String get recurringTransactionEndDate => 'Data di fine';

  @override
  String get recurringTransactionNoEndDate => 'Senza scadenza';

  @override
  String get recurringTransactionDeleteConfirm => 'Vuoi davvero eliminare questo addebito ricorrente?';

  @override
  String get recurringTransactionEmpty => 'Nessun addebito ricorrente';

  @override
  String get recurringTransactionEmptyHint => 'Tocca il pulsante + in alto a destra per aggiungerne uno';

  @override
  String recurringTransactionEveryNDays(int n) {
    return 'Ogni $n giorno/i';
  }

  @override
  String recurringTransactionEveryNWeeks(int n) {
    return 'Ogni $n settimana/e';
  }

  @override
  String recurringTransactionEveryNMonths(int n) {
    return 'Ogni $n mese/i';
  }

  @override
  String recurringTransactionEveryNYears(int n) {
    return 'Ogni $n anno/i';
  }

  @override
  String get recurringTransactionUsageTitle => 'Come funziona';

  @override
  String get recurringTransactionUsageContent => 'Gli addebiti ricorrenti in scadenza vengono controllati e registrati in automatico quando apri o riprendi l’app, o quando salvi una regola. Tocca una scheda per modificarla e vedere le prossime 3 date.';

  @override
  String get ledgerSelectTitle => 'Scegli registro';

  @override
  String get ledgerSelect => 'Scegli registro';

  @override
  String get syncNotConfiguredMessage => 'Cloud non configurato';

  @override
  String get syncNotLoggedInMessage => 'Accesso non effettuato';

  @override
  String get syncCloudBackupCorruptedMessage => 'Il backup nel cloud è danneggiato, forse per problemi di codifica di versioni precedenti. Tocca \"Carica il registro attuale nel cloud\" per sovrascriverlo e correggerlo.';

  @override
  String get syncNoCloudBackupMessage => 'Nessun backup nel cloud';

  @override
  String get syncAccessDeniedMessage => '403 Accesso negato (controlla la policy RLS dello storage e il percorso)';

  @override
  String get cloudTestConnection => 'Prova connessione';

  @override
  String get cloudLocalStorageTitle => 'Archiviazione locale';

  @override
  String get cloudLocalStorageSubtitle => 'I dati restano solo su questo dispositivo';

  @override
  String get cloudCustomSupabaseTitle => 'Supabase personalizzato';

  @override
  String get cloudCustomSupabaseSubtitle => 'Tocca per configurare un Supabase self-hosted';

  @override
  String get cloudCustomWebdavTitle => 'WebDAV personalizzato';

  @override
  String get cloudCustomWebdavSubtitle => 'Tocca per configurare Nutstore, Nextcloud ecc.';

  @override
  String get cloudCustomS3Title => 'Archiviazione compatibile S3';

  @override
  String get cloudCustomS3Subtitle => 'AWS S3 / Cloudflare R2 / MinIO';

  @override
  String get cloudBeeCountCloudTitle => 'BeeCount Cloud';

  @override
  String get cloudBeeCountCloudSubtitle => 'Self-hosted · Sincronizzazione incrementale · Più dispositivi';

  @override
  String get cloudConfigureBeeCountCloudTitle => 'Configura BeeCount Cloud';

  @override
  String get cloudBeeCountCloudUrlLabel => 'URL del server';

  @override
  String get cloudBeeCountCloudUrlHint => 'https://your-server.com';

  @override
  String get cloudBeeCountCloudApiPrefixLabel => 'Prefisso API';

  @override
  String get cloudBeeCountCloudApiPrefixHint => '/api/v1';

  @override
  String get cloudBeeCountCloudEmailLabel => 'Email';

  @override
  String get cloudBeeCountCloudEmailHint => 'your@email.com';

  @override
  String get cloudBeeCountCloudPasswordLabel => 'Password';

  @override
  String get cloudBeeCountCloudPasswordHint => 'Inserisci la password';

  @override
  String get cloudBeeCountCloudLoginSuccess => 'Accesso riuscito';

  @override
  String get cloudBeeCountCloudLoginFailed => 'Accesso non riuscito';

  @override
  String get cloudBeeCountCloudSyncSubtitle => 'Sincronizzazione incrementale · Più dispositivi';

  @override
  String get cloudBeeCountCloudConnected => 'Connesso';

  @override
  String get cloudBeeCountCloudNotConnected => 'Non connesso';

  @override
  String get cloudBeeCountCloudNotConnectedHint => 'Configura e accedi nelle impostazioni del servizio cloud';

  @override
  String get cloudBeeCountCloudAutoSync => 'Sincronizzazione incrementale';

  @override
  String get cloudBeeCountCloudAutoSyncHint => 'Le modifiche si sincronizzano automaticamente sul cloud';

  @override
  String get cloudBeeCountCloudMultiDevice => 'Sincronizzazione su più dispositivi';

  @override
  String get cloudBeeCountCloudMultiDeviceHint => 'Dati coerenti su tutti i dispositivi';

  @override
  String get cloudBeeCountCloudAttachment => 'Sincronizzazione allegati';

  @override
  String get cloudBeeCountCloudAttachmentHint => 'Le foto degli scontrini vengono salvate automaticamente sul cloud';

  @override
  String get cloudTabOffline => 'Offline';

  @override
  String get cloudTabBackup => 'Backup';

  @override
  String get cloudTabCloudSync => 'Sincronizzazione cloud';

  @override
  String get cloudIcloudSubtitle => 'Sincronizzazione automatica con l’ID Apple';

  @override
  String get cloudIcloudNotAvailableTitle => 'iCloud non disponibile';

  @override
  String get cloudIcloudNotAvailableMessage => 'Accedi a iCloud nelle Impostazioni e riprova';

  @override
  String get cloudIcloudHelpTitle => 'Istruzioni iCloud';

  @override
  String get cloudIcloudHelpPrerequisites => 'Requisiti';

  @override
  String get cloudIcloudHelpPrereq1 => '1. Il dispositivo ha effettuato l’accesso con l’ID Apple';

  @override
  String get cloudIcloudHelpPrereq2 => '2. iCloud Drive è attivo';

  @override
  String get cloudIcloudHelpPrereq3 => '3. Il dispositivo è connesso a Internet';

  @override
  String get cloudIcloudHelpCheckTitle => 'Come controllare iCloud Drive';

  @override
  String get cloudIcloudHelpCheck1 => '1. Apri Impostazioni';

  @override
  String get cloudIcloudHelpCheck2 => '2. Tocca il tuo ID Apple in alto';

  @override
  String get cloudIcloudHelpCheck3 => '3. Tocca iCloud';

  @override
  String get cloudIcloudHelpCheck4 => '4. Assicurati che iCloud Drive sia attivo';

  @override
  String get cloudIcloudHelpFaqTitle => 'Domande frequenti';

  @override
  String get cloudIcloudHelpFaq1 => 'Se non è disponibile, controlla che iCloud Drive sia attivo';

  @override
  String get cloudIcloudHelpFaq2 => 'Al primo utilizzo l’inizializzazione può richiedere qualche secondo';

  @override
  String get cloudIcloudHelpFaq3 => 'I dati sono salvati nel tuo spazio iCloud privato';

  @override
  String get cloudIcloudHelpFaq4 => 'I dispositivi con lo stesso ID Apple si sincronizzano automaticamente';

  @override
  String get cloudIcloudHelpNote => 'La sincronizzazione iCloud usa il tuo ID Apple, non serve altra configurazione';

  @override
  String get cloudSupabaseHelpTitle => 'Guida alla configurazione di Supabase';

  @override
  String get cloudSupabaseHelpIntro => 'Cos’è Supabase';

  @override
  String get cloudSupabaseHelpIntro1 => 'Supabase è una piattaforma open source di backend come servizio';

  @override
  String get cloudSupabaseHelpIntro2 => 'Ha un piano gratuito, sufficiente per uso personale';

  @override
  String get cloudSupabaseHelpIntro3 => 'Hai il pieno controllo dei tuoi dati';

  @override
  String get cloudSupabaseHelpSteps => 'Passaggi di configurazione';

  @override
  String get cloudSupabaseHelpStep1 => '1. Vai su supabase.com e crea un account';

  @override
  String get cloudSupabaseHelpStep2 => '2. Crea un nuovo progetto (scegli il piano gratuito)';

  @override
  String get cloudSupabaseHelpStep3 => '3. Vai in Project Settings > API';

  @override
  String get cloudSupabaseHelpStep4 => '4. Copia il Project URL e la anon key';

  @override
  String get cloudSupabaseHelpStep5 => '5. Incollali nella configurazione dell’app';

  @override
  String get cloudSupabaseHelpFaq => 'Domande frequenti';

  @override
  String get cloudSupabaseHelpFaq1 => 'Il piano gratuito include 500MB di spazio';

  @override
  String get cloudSupabaseHelpFaq2 => 'I dati sono cifrati e al sicuro';

  @override
  String get cloudSupabaseHelpFaq3 => 'Supporta la sincronizzazione su più dispositivi';

  @override
  String get cloudSupabaseHelpNote => 'Dopo la configurazione devi registrarti o accedere per usare la sincronizzazione';

  @override
  String get cloudDetailedTutorial => 'Guida dettagliata';

  @override
  String get cloudWebdavHelpTitle => 'Guida alla configurazione di WebDAV';

  @override
  String get cloudWebdavHelpIntro => 'Cos’è WebDAV';

  @override
  String get cloudWebdavHelpIntro1 => 'WebDAV è un protocollo per file in rete';

  @override
  String get cloudWebdavHelpIntro2 => 'Supportato da molti servizi cloud e NAS';

  @override
  String get cloudWebdavHelpIntro3 => 'I dati sono salvati sul tuo server';

  @override
  String get cloudWebdavHelpProviders => 'Servizi supportati';

  @override
  String get cloudWebdavHelpProvider1 => '- Nutstore (consigliato per chi è in Cina)';

  @override
  String get cloudWebdavHelpProvider2 => '- Nextcloud / ownCloud';

  @override
  String get cloudWebdavHelpProvider3 => '- NAS Synology / QNAP';

  @override
  String get cloudWebdavHelpProvider4 => '- Altri servizi compatibili con WebDAV';

  @override
  String get cloudWebdavHelpSteps => 'Passaggi di configurazione (esempio con Nutstore)';

  @override
  String get cloudWebdavHelpStep1 => '1. Accedi alla versione web di Nutstore';

  @override
  String get cloudWebdavHelpStep2 => '2. Clicca sul nome dell’account > Account Info';

  @override
  String get cloudWebdavHelpStep3 => '3. Scegli la scheda Security Options';

  @override
  String get cloudWebdavHelpStep4 => '4. Aggiungi una password per le app (per app di terze parti)';

  @override
  String get cloudWebdavHelpStep5 => '5. Copia indirizzo del server, account e password dell’app';

  @override
  String get cloudWebdavHelpNote => 'Usa una password specifica per l’app invece della password dell’account';

  @override
  String get cloudS3HelpTitle => 'Guida alla configurazione dello spazio S3';

  @override
  String get cloudS3HelpIntro => 'Cos’è S3';

  @override
  String get cloudS3HelpIntro1 => 'S3 è un protocollo standard di archiviazione a oggetti';

  @override
  String get cloudS3HelpIntro2 => 'Supportato da molti fornitori cloud';

  @override
  String get cloudS3HelpIntro3 => 'I dati sono salvati sul servizio cloud che scegli';

  @override
  String get cloudS3HelpProviders => 'Servizi supportati';

  @override
  String get cloudS3HelpProvider1 => '- AWS S3 (Amazon Web Services)';

  @override
  String get cloudS3HelpProvider2 => '- Cloudflare R2 (10GB/mese gratis)';

  @override
  String get cloudS3HelpProvider3 => '- Backblaze B2 (10GB gratis)';

  @override
  String get cloudS3HelpProvider4 => '- MinIO (self-hosted)';

  @override
  String get cloudS3HelpProvider5 => '- Alibaba Cloud OSS';

  @override
  String get cloudS3HelpProvider6 => '- Tencent Cloud COS';

  @override
  String get cloudS3HelpProvider7 => '- Qiniu Kodo';

  @override
  String get cloudS3HelpSteps => 'Passaggi di configurazione (esempio con Cloudflare R2)';

  @override
  String get cloudS3HelpStep1 => '1. Accedi alla Cloudflare Dashboard';

  @override
  String get cloudS3HelpStep2 => '2. Vai in R2 > Create Bucket';

  @override
  String get cloudS3HelpStep3 => '3. Vai in R2 > Manage R2 API Tokens';

  @override
  String get cloudS3HelpStep4 => '4. Crea un API Token e copia le credenziali';

  @override
  String get cloudS3HelpStep5 => '5. Incolla endpoint, access key, secret key e nome del bucket';

  @override
  String get cloudS3HelpNote => 'Consigliato: Cloudflare R2 offre 10GB gratis senza costi di traffico in uscita';

  @override
  String get cloudStatusNotTested => 'Non provato';

  @override
  String get cloudStatusNormal => 'Connessione regolare';

  @override
  String get cloudStatusFailed => 'Connessione non riuscita';

  @override
  String get cloudCannotOpenLink => 'Impossibile aprire il link';

  @override
  String get cloudErrorAuthFailed => 'Autenticazione non riuscita: API Key non valida';

  @override
  String cloudErrorServerStatus(String code) {
    return 'Il server ha risposto con il codice $code';
  }

  @override
  String get cloudErrorWebdavNotSupported => 'Il server non supporta il protocollo WebDAV';

  @override
  String get cloudErrorAuthFailedCredentials => 'Autenticazione non riuscita: nome utente o password errati';

  @override
  String get cloudErrorAccessDenied => 'Accesso negato: controlla i permessi';

  @override
  String cloudErrorPathNotFound(String path) {
    return 'Percorso non trovato sul server: $path';
  }

  @override
  String cloudErrorNetwork(String message) {
    return 'Errore di rete: $message';
  }

  @override
  String get cloudTestSuccessTitle => 'Prova riuscita';

  @override
  String get cloudTestSuccessMessage => 'Connessione regolare, configurazione valida';

  @override
  String get cloudTestFailedTitle => 'Prova non riuscita';

  @override
  String get cloudTestFailedMessage => 'Connessione non riuscita';

  @override
  String get cloudTestErrorTitle => 'Errore nella prova';

  @override
  String get cloudSwitchConfirmTitle => 'Cambia servizio cloud';

  @override
  String get cloudSwitchConfirmMessage => 'Cambiando servizio cloud uscirai dall’account attuale. Vuoi cambiare?';

  @override
  String get cloudSwitchFailedTitle => 'Cambio non riuscito';

  @override
  String get cloudSwitchFailedConfigMissing => 'Configura prima questo servizio cloud';

  @override
  String get cloudConfigInvalidTitle => 'Configurazione non valida';

  @override
  String get cloudConfigInvalidMessage => 'Compila tutti i campi';

  @override
  String get cloudSaveFailed => 'Salvataggio non riuscito';

  @override
  String cloudSwitchedTo(String type) {
    return 'Passato a $type';
  }

  @override
  String get cloudConfigureSupabaseTitle => 'Configura Supabase';

  @override
  String get cloudConfigureWebdavTitle => 'Configura WebDAV';

  @override
  String get cloudConfigureS3Title => 'Configura S3';

  @override
  String get cloudSupabaseAnonKeyHintLong => 'Incolla la anon key completa';

  @override
  String get cloudWebdavRemotePathHelp => 'Percorso della cartella remota in cui salvare i dati';

  @override
  String get cloudWebdavRemotePathLabel => 'Percorso remoto';

  @override
  String get cloudWebdavRemotePathHelperText => 'Percorso della cartella remota in cui salvare i dati';

  @override
  String get accountsTitle => 'Gestione patrimonio';

  @override
  String get accountsEmptyMessage => 'Ancora nessun conto, tocca in alto a destra per aggiungerne uno';

  @override
  String get accountAddTooltip => 'Aggiungi conto';

  @override
  String get accountAddButton => 'Aggiungi conto';

  @override
  String get accountBalance => 'Saldo';

  @override
  String get accountUpdateBalance => 'Aggiorna saldo';

  @override
  String get accountBalanceAdjustmentTitle => 'Conferma la modifica del saldo';

  @override
  String get accountBalanceAdjustmentChooseAction => 'Scegli come salvare questa modifica del saldo';

  @override
  String get accountBalanceAdjustmentOnly => 'Solo saldo';

  @override
  String get accountBalanceAdjustmentOnlyMessage => 'Non verrà creato nessun movimento. L’andamento storico del saldo userà il nuovo saldo come base.';

  @override
  String get accountBalanceAdjustmentCreate => 'Crea movimento';

  @override
  String get accountBalanceAdjustmentCreateMessage => 'Aggiunge anche una normale entrata o spesa nella categoria Saldo, conteggiata nelle statistiche di entrate, spese e budget.';

  @override
  String get accountBalanceAdjustmentConfirmOnly => 'Conferma solo il saldo';

  @override
  String get accountBalanceAdjustmentConfirmCreate => 'Conferma e crea il movimento';

  @override
  String get accountBalanceCurrent => 'Saldo attuale';

  @override
  String get accountBalanceAfterAdjustment => 'Saldo corretto';

  @override
  String get accountBalanceDifference => 'Differenza';

  @override
  String get accountBalanceUnchanged => 'Il saldo non è cambiato';

  @override
  String get accountEditTitle => 'Modifica conto';

  @override
  String get accountNewTitle => 'Nuovo conto';

  @override
  String get accountNameLabel => 'Nome del conto';

  @override
  String get accountNameHint => 'es.: Intesa, PayPal, ecc.';

  @override
  String get accountNameRequired => 'Inserisci il nome del conto';

  @override
  String get accountNameDuplicate => 'Esiste già un conto con questo nome, usane un altro';

  @override
  String get accountTypeLabel => 'Tipo di conto';

  @override
  String get accountTypeCash => 'Contanti';

  @override
  String get accountTypeBankCard => 'Carta bancaria';

  @override
  String get accountTypeCreditCard => 'Carta di credito';

  @override
  String get accountTypeAlipay => 'Alipay';

  @override
  String get accountTypeWechat => 'WeChat';

  @override
  String get accountTypeOther => 'Altro';

  @override
  String get accountInitialBalance => 'Saldo iniziale';

  @override
  String get accountInitialBalanceHint => 'Inserisci il saldo iniziale (facoltativo)';

  @override
  String get accountDeleteWarningTitle => 'Conferma eliminazione';

  @override
  String accountDeleteWarningMessage(int count) {
    return 'Questo conto ha $count movimenti collegati. Dopo l’eliminazione, il conto verrà tolto da quei movimenti. Vuoi eliminarlo?';
  }

  @override
  String get accountDeleteConfirm => 'Vuoi eliminare questo conto?';

  @override
  String get accountSelectTitle => 'Scegli conto';

  @override
  String get accountNone => 'Nessun conto';

  @override
  String get accountsEnableFeature => 'Attiva la funzione conti';

  @override
  String get accountHide => 'Nascondi conto';

  @override
  String get accountUnhide => 'Ripristina conto';

  @override
  String get accountRestore => 'Ripristina';

  @override
  String get accountHiddenTag => 'Nascosto';

  @override
  String get accountHiddenSection => 'Nascosti';

  @override
  String accountHiddenSectionSummary(int count, String total) {
    return '$count nascosti · $total';
  }

  @override
  String get accountHideConfirmTitle => 'Nascondere questo conto?';

  @override
  String get accountHideConfirmBody => 'Non sarà selezionabile per le nuove registrazioni; storico e saldo restano e puoi ripristinarlo quando vuoi.';

  @override
  String accountHideRecurringWarn(int count) {
    return '$count addebiti ricorrenti usano questo conto; verranno saltati finché è nascosto.';
  }

  @override
  String get accountHideClearedDefault => 'Non è più il conto predefinito';

  @override
  String get accountHiddenToast => 'Nascosto';

  @override
  String get accountRestoredToast => 'Ripristinato';

  @override
  String get privacyOpenSourceUrlError => 'Impossibile aprire il link';

  @override
  String get updateCorruptedFileTitle => 'Pacchetto di installazione danneggiato';

  @override
  String get updateCorruptedFileMessage => 'Il pacchetto di installazione scaricato in precedenza è incompleto o danneggiato. Vuoi eliminarlo e riscaricarlo?';

  @override
  String get welcomeTitle => 'Benvenuto in BeeCount';

  @override
  String get welcomeDescription => 'Un’app di contabilità che rispetta davvero la tua privacy';

  @override
  String get welcomeCurrencyDescription => 'Scegli la valuta che preferisci, puoi cambiarla quando vuoi nelle impostazioni';

  @override
  String get welcomeCreateDefaultLedger => 'Crea un registro predefinito';

  @override
  String get welcomePrivacyTitle => 'Open source · Guidato dalla comunità';

  @override
  String get welcomePrivacyFeature1 => 'Codice open source al 100%, controllato dalla comunità';

  @override
  String get welcomePrivacyFeature2 => 'Nessun problema di privacy, dati salvati sul dispositivo';

  @override
  String get welcomeOpenSourceFeature1 => 'Comunità di sviluppatori attiva, miglioramenti continui';

  @override
  String get welcomeViewGitHub => 'Visita il repository GitHub';

  @override
  String get welcomeCloudSyncTitle => 'Sincronizzazione cloud facoltativa';

  @override
  String get welcomeCloudSyncDescription => 'BeeCount supporta più modi di sincronizzare: i tuoi dati, sotto il tuo controllo';

  @override
  String get welcomeCloudSyncFeature1 => 'Uso del tutto offline, senza cloud';

  @override
  String get welcomeCloudSyncFeature2 => 'BeeCount Cloud self-hosted (più dispositivi in tempo reale + interfaccia web)';

  @override
  String get welcomeCloudSyncFeature3 => 'Oppure iCloud / WebDAV / Supabase / S3';

  @override
  String get widgetManagement => 'Widget della schermata Home';

  @override
  String get widgetManagementDesc => 'Entrate e spese a colpo d’occhio sulla schermata Home';

  @override
  String get widgetPreview => 'Anteprima del widget';

  @override
  String get widgetPreviewDesc => 'Il widget mostra i dati reali del registro attuale e il colore del tema segue le impostazioni dell’app';

  @override
  String get widgetGalleryTitle => 'Galleria dei widget';

  @override
  String get widgetGalleryDesc => 'Le anteprime usano dati di esempio: il widget vero mostra il registro attuale e segue il colore del tuo tema.';

  @override
  String get widgetGalleryGlanceTitle => 'Panoramica';

  @override
  String get widgetGalleryGlanceDesc => 'Entrate e spese di oggi e del mese a colpo d’occhio';

  @override
  String get widgetGalleryNetWorthDesc => 'Patrimonio totale, passività e andamento del patrimonio netto';

  @override
  String get widgetGalleryQuickAddTitle => 'Aggiunta rapida';

  @override
  String get widgetGalleryQuickAddDesc => 'Vedi le categorie più usate e tocca per aggiungere una spesa.';

  @override
  String get widgetGalleryBudgetDesc => 'Segui l’avanzamento del budget a colpo d’occhio';

  @override
  String get widgetGalleryRecentDesc => 'Vedi gli ultimi movimenti';

  @override
  String get widgetGalleryDashboardTitle => 'Cruscotto';

  @override
  String get widgetDashboardTitle => 'Questo mese';

  @override
  String get widgetGalleryDashboardDesc => 'Entrate, andamento e ultimi movimenti in un’unica vista';

  @override
  String get widgetGalleryConsumptionRhythmDesc => 'Vedi il ritmo delle tue spese negli ultimi 30 giorni';

  @override
  String get widgetGalleryBeeTrailDesc => 'Crea con calma l’abitudine di registrare ogni giorno';

  @override
  String get widgetSizeSmall => 'Piccolo';

  @override
  String get widgetSizeMedium => 'Medio';

  @override
  String get widgetSizeLarge => 'Grande';

  @override
  String get howToAddWidget => 'Come aggiungere il widget';

  @override
  String get iosWidgetStep1 => 'Tieni premuto su un’area vuota della schermata Home per entrare in modifica';

  @override
  String get iosWidgetStep2 => 'Tocca il pulsante \"+\" in alto a sinistra';

  @override
  String get iosWidgetStep3 => 'Cerca e scegli \"BeeCount\"';

  @override
  String get iosWidgetStep4 => 'Scegli una dimensione e aggiungi il widget alla schermata Home';

  @override
  String get androidWidgetStep1 => 'Tieni premuto su un’area vuota della schermata Home';

  @override
  String get androidWidgetStep2 => 'Scegli \"Widget\"';

  @override
  String get androidWidgetStep3 => 'Trova il widget \"BeeCount\" e tienilo premuto';

  @override
  String get androidWidgetStep4 => 'Trascinalo nella posizione che vuoi sulla schermata Home';

  @override
  String get aboutWidget => 'Informazioni sul widget';

  @override
  String get widgetDescription => 'I widget mostrano l’ultima istantanea del registro. Quando BeeCount segue il sistema, il widget può cambiare lingua e aspetto sulla schermata Home.';

  @override
  String get widgetQuickEntryTitle => 'Inserimento rapido';

  @override
  String get widgetQuickEntryDesc => 'Nel widget Panoramica medio, tocca il lato sinistro per aggiungere una spesa o il lato destro per aggiungere un’entrata. Tocca Aggiunta rapida per inserire una spesa. Per un trasferimento, usa beecount://new?type=transfer in Comandi Rapidi.';

  @override
  String get appName => 'BeeCount';

  @override
  String get monthSuffix => '';

  @override
  String get todayExpense => 'Spese di oggi';

  @override
  String get todayIncome => 'Entrate di oggi';

  @override
  String get monthExpense => 'Spese del mese';

  @override
  String get monthIncome => 'Entrate del mese';

  @override
  String get autoScreenshotBilling => 'Registrazione automatica da screenshot';

  @override
  String get autoScreenshotBillingDesc => 'Riconosce automaticamente i pagamenti dagli screenshot';

  @override
  String get autoScreenshotBillingTitle => 'Registrazione automatica da screenshot';

  @override
  String get featureDescription => 'Descrizione della funzione';

  @override
  String get featureDescriptionContent => 'Dopo uno screenshot della pagina di pagamento, il sistema riconosce automaticamente importo ed esercente e crea una spesa.\n\n⚡ Velocità di riconoscimento: 2-3 secondi (su alcuni dispositivi di più)\n🤖 Abbinamento intelligente della categoria\n📝 Note compilate automaticamente\n\n⚠️ Nota:\n• Ogni dispositivo salva gli screenshot a velocità diverse, il ritardo può essere di 5-10 secondi\n• Su alcuni dispositivi può non funzionare, dipende dal sistema\n• Gli screenshot già riconosciuti vengono saltati automaticamente\n• Per le restrizioni dello Scoped Storage di Android (Android 10+), le app non possono eliminare gli screenshot di sistema. Vanno eliminati a mano';

  @override
  String get autoBilling => 'Registrazione automatica';

  @override
  String get enabled => 'Attivo';

  @override
  String get disabled => 'Disattivato';

  @override
  String get photosPermissionRequired => 'Serve il permesso per le foto per controllare gli screenshot';

  @override
  String get enableSuccess => 'Registrazione automatica attivata';

  @override
  String get disableSuccess => 'Registrazione automatica disattivata';

  @override
  String get autoBillingBatteryTitle => 'Mantieni attiva in background';

  @override
  String get autoBillingBatteryGuideTitle => 'Impostazioni di ottimizzazione batteria';

  @override
  String get autoBillingBatteryDesc => 'La registrazione automatica richiede che l’app resti attiva in background. Alcuni telefoni chiudono le app in background quando lo schermo è bloccato, e la registrazione automatica può non funzionare. Si consiglia di disattivare l’ottimizzazione della batteria.';

  @override
  String get autoBillingCheckBattery => 'Controlla l’ottimizzazione batteria';

  @override
  String get autoBillingBatteryWarning => '⚠️ L’ottimizzazione della batteria non è disattivata. Il sistema potrebbe chiudere l’app e la registrazione automatica non funzionerebbe. Tocca il pulsante \"Impostazioni\" qui sopra per disattivarla.';

  @override
  String get enableFailed => 'Attivazione non riuscita';

  @override
  String get disableFailed => 'Disattivazione non riuscita';

  @override
  String get iosAutoFeatureDesc => 'Usa l’app \"Comandi Rapidi\" di iOS per riconoscere automaticamente i pagamenti dagli screenshot e creare i movimenti. Una volta configurata, si attiva a ogni screenshot.';

  @override
  String get iosAutoShortcutConfigTitle => 'Passaggi di configurazione:';

  @override
  String get iosAutoShortcutStep1 => 'Apri l’app \"Comandi Rapidi\" e tocca \"+\" in alto a destra per creare un nuovo comando';

  @override
  String get iosAutoShortcutStep2 => 'Aggiungi l’azione \"Fai uno screenshot\"';

  @override
  String get iosAutoShortcutStep3 => 'Cerca e aggiungi l’azione \"BeeCount - Auto Billing\"';

  @override
  String get iosAutoShortcutStep4 => 'Imposta il parametro screenshot di \"BeeCount\" sullo \"Screenshot\" precedente';

  @override
  String get iosAutoShortcutStep5 => '(Facoltativo) Vai in Impostazioni > Accessibilità > Tocco > Tocco sul retro e associa questo comando';

  @override
  String get iosAutoShortcutStep6 => 'Fatto! Durante un pagamento tocca due volte il retro del telefono per registrare al volo';

  @override
  String get iosAutoShortcutRecommendedTip => '✅ Consigliato: dopo aver associato il comando a \"Tocco sul retro\", durante un pagamento tocca due volte il retro del telefono per fare lo screenshot e riconoscere la spesa in automatico, senza screenshot manuale.';

  @override
  String get iosAutoBackTapTitle => '💡 Attiva con doppio tocco sul retro (consigliato)';

  @override
  String get iosAutoBackTapDesc => 'Impostazioni > Accessibilità > Tocco > Tocco sul retro\n• Scegli \"Doppio tocco\" o \"Triplo tocco\"\n• Scegli il comando appena creato\n• Fatto questo, durante un pagamento tocca due volte il retro del telefono per registrare in automatico, senza screenshot';

  @override
  String get iosAutoTutorialTitle => 'Video guida';

  @override
  String get iosAutoTutorialDesc => 'Guarda il video con la configurazione passo passo';

  @override
  String get iosAutoImportTitle => 'Ottieni il comando con un tocco';

  @override
  String get iosAutoImportDesc => 'Tocca il pulsante qui sotto per importare il comando già pronto \"Screenshot → Registrazione automatica\": non serve aggiungere l’azione \"Fai uno screenshot\" né collegare i parametri a mano. Dopo l’importazione si consiglia di associarlo a \"Tocco sul retro\".';

  @override
  String get iosAutoImportButton => 'Ottieni il comando';

  @override
  String get iosAutoImportFailed => 'Impossibile aprire il link del comando. Controlla la connessione e riprova.';

  @override
  String get iosAutoManualConfigTitle => 'Configurazione manuale (avanzata)';

  @override
  String get iosAutoManualConfigDesc => 'Se l’importazione con un tocco non è disponibile, segui questi passaggi per creare il comando a mano.';

  @override
  String get aiSettingsTitle => 'Assistente AI';

  @override
  String get aiSettingsSubtitle => 'Gestisci i fornitori AI e le funzioni collegate';

  @override
  String get aiEnableTitle => 'Attiva l’assistente AI';

  @override
  String get aiEnableSubtitle => 'Usa la visione AI per riconoscere gli screenshot delle spese, estrarre importo, esercente e ora, e conversare in linguaggio naturale';

  @override
  String get aiEnableToastOn => 'Assistente AI attivato';

  @override
  String get aiEnableToastOff => 'Assistente AI disattivato';

  @override
  String get aiStrategyTitle => 'Strategia di esecuzione';

  @override
  String get aiStrategyLocalFirst => 'Prima in locale (consigliato)';

  @override
  String get aiStrategyCloudFirst => 'Prima il cloud';

  @override
  String get aiStrategyCloudFirstDesc => 'Usa prima l’API cloud, se non riesce passa al locale';

  @override
  String get aiStrategyLocalOnly => 'Solo locale';

  @override
  String get aiStrategyCloudOnly => 'Solo cloud';

  @override
  String get aiStrategyCloudOnlyDesc => 'Usa solo l’API cloud, senza scaricare modelli';

  @override
  String get aiStrategyUnavailable => 'Modello locale in addestramento, in arrivo';

  @override
  String aiStrategySwitched(String strategy) {
    return 'Passato a: $strategy';
  }

  @override
  String get aiCloudApiKeyHint => 'Inserisci la tua API Key di Zhipu AI';

  @override
  String get aiCloudApiKeyHintCustom => 'Inserisci l’API Key';

  @override
  String get aiCloudApiKeyHelper => 'Il modello GLM-*-Flash è del tutto gratuito';

  @override
  String get aiCloudApiGetKey => 'Ottieni l’API Key';

  @override
  String get aiCloudApiTutorial => 'Guida';

  @override
  String get aiCloudApiTestKey => 'Prova la connessione';

  @override
  String get aiChatConfigWarning => 'Fornitore AI non configurato. Aggiungine e collegane uno nelle Impostazioni';

  @override
  String get aiChatGoToSettings => 'Vai alle impostazioni';

  @override
  String get aiOcrRecognizing => 'Riconoscimento della spesa...';

  @override
  String get aiOcrNoAmount => 'Nessun importo valido riconosciuto, aggiungilo a mano';

  @override
  String get aiNotConfiguredHint => 'Servizio AI non configurato. Vai in \"Io → Assistente AI\" per configurarlo.';

  @override
  String get aiOcrCheckLog => 'Riconoscimento non riuscito. Controlla i log per i dettagli.';

  @override
  String get aiOcrNoBill => 'Nessuna spesa riconosciuta. Controlla che l’immagine sia una ricevuta di pagamento e riprova.';

  @override
  String get aiNotConfiguredNotificationTitle => '❌ Impossibile riconoscere lo screenshot';

  @override
  String get aiNotConfiguredNotificationBody => 'Servizio AI non configurato. Tocca per configurarlo.';

  @override
  String get autoBillingNotifyDetectedTitle => '✅ Screenshot rilevato';

  @override
  String get autoBillingNotifyWaitingFileBody => 'In attesa che il file venga scritto...';

  @override
  String get autoBillingNotifyRecognizingScreenshotTitle => 'Riconoscimento dello screenshot...';

  @override
  String get autoBillingNotifyVisionAnalyzingBody => 'Analisi del pagamento con la visione AI, attendi';

  @override
  String get autoBillingNotifyRecognizingTextTitle => '⏳ Riconoscimento in corso';

  @override
  String get autoBillingNotifyTextAnalyzingBody => 'Analisi del pagamento con l’AI...';

  @override
  String get autoBillingNotifyRecognizeFailedTitle => '❌ Riconoscimento non riuscito';

  @override
  String get autoBillingNotifyRecognizeFailedBody => 'Impossibile estrarre la spesa dallo screenshot. Controlla la configurazione AI o l’immagine.';

  @override
  String get autoBillingNotifyNoBillTitle => 'Nessuna spesa trovata';

  @override
  String get autoBillingNotifyNoBillBody => 'Nessun pagamento trovato in questo screenshot: forse non è una ricevuta.';

  @override
  String get autoBillingNotifyFileUnavailableTitle => 'Riconoscimento non riuscito';

  @override
  String get autoBillingNotifyFileUnavailableBody => 'Il file dello screenshot non è disponibile';

  @override
  String get autoBillingNotifyNoLedgerTitle => '❌ Registrazione automatica non riuscita';

  @override
  String get autoBillingNotifyNoLedgerBody => 'Nessun registro disponibile. Creane prima uno.';

  @override
  String get autoBillingNotifyNoAmountBody => 'Impossibile riconoscere l’importo';

  @override
  String get autoBillingNotifyCreateFailedTitle => '❌ Creazione non riuscita';

  @override
  String get autoBillingNotifyCreateFailedBody => 'Impossibile creare il movimento';

  @override
  String get autoBillingNotifyProcessFailedTitle => '❌ Elaborazione non riuscita';

  @override
  String autoBillingNotifyProcessFailedBody(String error) {
    return 'Errore: $error';
  }

  @override
  String autoBillingNotifySuccessSingleTitle(String amount) {
    return '✅ Registrato in automatico ¥$amount';
  }

  @override
  String autoBillingNotifySuccessMultiTitle(int count) {
    return '✅ Registrato in automatico ($count voci)';
  }

  @override
  String autoBillingNotifySuccessMultiBody(String amount) {
    return 'Totale ¥$amount';
  }

  @override
  String autoBillingNotifySuccessSingleBodyNote(String note) {
    return 'Nota: $note';
  }

  @override
  String get autoBillingNotifySuccessSingleBodyDefault => 'Registrazione creata in automatico';

  @override
  String get aiOcrNoLedger => 'Registro non trovato';

  @override
  String aiBillingRateMissingHint(String currency) {
    return '⚠️ Nessun cambio disponibile per $currency: per ora registrato 1:1; usa “Riconverti” nella pagina delle statistiche per correggere.';
  }

  @override
  String get aiPromptVarCurrencies => 'Valuta base del registro + conti in valuta estera in uso';

  @override
  String get aiPromptVarBillGuard => 'Filtro per immagini che non sono spese (inserito solo per screenshot / registrazione automatica)';

  @override
  String aiPromptMissingVarsHint(String vars) {
    return 'Al tuo modello personalizzato mancano queste variabili, quindi le funzioni collegate smettono di funzionare: $vars';
  }

  @override
  String aiPromptInsertVarSection(String name) {
    return 'Inserisci la sezione $name';
  }

  @override
  String aiPromptVarSectionInserted(String name) {
    return 'Sezione $name aggiunta: controllala e poi salva';
  }

  @override
  String aiOcrSuccess(String type, String amount) {
    return '✅ $type registrata ¥$amount';
  }

  @override
  String aiOcrFailed(String error) {
    return 'Riconoscimento non riuscito: $error';
  }

  @override
  String get aiOcrCreateFailed => 'Impossibile creare la registrazione';

  @override
  String get aiTypeIncome => 'Entrata';

  @override
  String get aiTypeExpense => 'Spesa';

  @override
  String get cloudSyncPageTitle => 'Sincronizzazione cloud';

  @override
  String get cloudSyncPageSubtitle => 'Carica e scarica a mano i dati del registro';

  @override
  String get cloudTutorialTitle => 'Per iniziare';

  @override
  String get cloudTutorialIntro => 'BeeCount Cloud è un server di sincronizzazione self-hosted che permette di collaborare in tempo reale da più dispositivi. Il procedimento è semplice:';

  @override
  String get cloudTutorialStep1Title => 'Passo 1: installa o raggiungi un server';

  @override
  String get cloudTutorialStep1Desc => 'Installalo tu con un solo comando Docker (vedi la guida Docker nel README su GitHub). Oppure usa un server BeeCount Cloud già attivo di un amico o di un gruppo.';

  @override
  String get cloudTutorialStep2Title => 'Passo 2: ottieni un account';

  @override
  String get cloudTutorialStep2Desc => 'BeeCount Cloud NON permette di registrarsi da soli (per evitare abusi sui server pubblici). Se lo installi tu: al primo avvio Docker scrive nei log un’email e una password casuali dell’amministratore, usa quelle. Se usi il server di qualcun altro: chiedi all’amministratore di crearti un account in Web → Utenti.';

  @override
  String get cloudTutorialStep3Title => 'Passo 3: accedi e attiva la sincronizzazione';

  @override
  String get cloudTutorialStep3Desc => 'Nell’app scegli BeeCount Cloud, inserisci l’URL del server e l’account del passo 2. Il primo accesso carica tutto il registro locale; ogni modifica successiva viene inviata in tempo reale.';

  @override
  String get cloudTutorialStep4Title => 'Passo 4: accedi dagli altri dispositivi';

  @override
  String get cloudTutorialStep4Desc => 'Telefono / tablet / Web: stesso account, stato condiviso all’istante. Le modifiche arrivano in pochi secondi.';

  @override
  String get cloudTutorialTipTitle => 'Suggerimento';

  @override
  String get cloudTutorialTipDesc => 'L’interfaccia web si trova all’URL del server. Aprila nel browser per gestire registri e membri e vedere i log.';

  @override
  String get cloudTutorialFeaturesTitle => 'Funzioni';

  @override
  String get cloudTutorialFeature1 => '📱 Più dispositivi in tempo reale: telefono A + telefono B + Web con un solo account, sincronizzazione in meno di un secondo';

  @override
  String get cloudTutorialFeature2 => '🌐 Interfaccia web inclusa: un’unica immagine Docker contiene server e Web, pronta nel browser';

  @override
  String get cloudTutorialFeature3 => '👥 Utenti separati: più utenti sullo stesso server, dati del tutto separati';

  @override
  String get cloudTutorialFeature4 => '🤝 Registri condivisi: invita famiglia o gruppo in un unico registro sincronizzato in pochi secondi';

  @override
  String get cloudTutorialGotIt => 'Ho capito';

  @override
  String get cloudSyncHint => 'Il download confronta in automatico le differenze e ti fa scegliere cosa prendere. Non è in tempo reale: evita di modificare lo stesso registro su più dispositivi contemporaneamente. La sincronizzazione riguarda i dati del registro (con conti, categorie e tag collegati), allegati esclusi.';

  @override
  String get cloudSyncNow => 'Sincronizza ora';

  @override
  String get cloudSyncNowHint => 'Invia le modifiche locali e scarica gli aggiornamenti remoti';

  @override
  String get cloudSyncInProgress => 'Sincronizzazione...';

  @override
  String cloudSyncComplete(int pushed, int pulled) {
    return 'Sincronizzazione completata: inviati $pushed, ricevuti $pulled';
  }

  @override
  String get cloudAutoSyncHint => 'Sincronizza in automatico sul cloud quando i dati cambiano';

  @override
  String get dataManagement => 'Gestione dati';

  @override
  String get dataManagementDesc => 'Importazione, esportazione, categorie e conti';

  @override
  String get dataManagementPageTitle => 'Gestione dati';

  @override
  String get dataManagementPageSubtitle => 'Gestisci movimenti e categorie';

  @override
  String get dataManagementAttachmentHint => 'Per ripristinare i dati, importa prima il pacchetto degli allegati, poi i dati del registro (CSV o sincronizzazione cloud), così gli allegati vengono collegati correttamente.';

  @override
  String get smartBilling => 'Registrazione intelligente';

  @override
  String get smartBillingDesc => 'Assistente AI, riconoscimento intelligente, registrazione automatica';

  @override
  String get smartBillingPageTitle => 'Registrazione intelligente';

  @override
  String get smartBillingPageSubtitle => 'Funzioni di registrazione con AI e automazione';

  @override
  String get smartBillingGuideHint => 'Tieni premuto il pulsante + in basso al centro della home per accedere rapidamente a queste funzioni';

  @override
  String get smartBillingImageBilling => 'Registrazione da immagine';

  @override
  String get smartBillingImageBillingDesc => 'Scegli dalla galleria gli screenshot dei pagamenti da riconoscere';

  @override
  String get smartBillingImageBillingGuide => 'Tieni premuto il pulsante + in basso al centro della home e scegli ‘Galleria’ per registrare da immagine. Serve un servizio AI configurato in \"Io → Assistente AI\"; il modello di visione estrae importo, esercente, ora ecc. dallo screenshot.';

  @override
  String get smartBillingVisionAIRequired => 'Il riconoscimento delle immagini richiede un servizio AI di visione. Configuralo prima in \"Io → Assistente AI\".';

  @override
  String get smartBillingCameraBilling => 'Registrazione con fotocamera';

  @override
  String get smartBillingCameraBillingDesc => 'Fotografa le ricevute di pagamento da riconoscere';

  @override
  String get smartBillingCameraBillingGuide => 'Tieni premuto il pulsante + in basso al centro della home e scegli ‘Fotocamera’ per registrare con la fotocamera. Serve un servizio AI configurato in \"Io → Assistente AI\"; il modello di visione estrae importo, esercente, ora ecc. dalla foto.';

  @override
  String get smartBillingVoiceBilling => 'Registrazione vocale';

  @override
  String get smartBillingVoiceBillingDesc => 'Registra al volo con la voce';

  @override
  String get smartBillingVoiceBillingGuide => 'Tieni premuto il pulsante + in basso al centro della home e scegli ‘Voce’ per registrare con la voce. La registrazione vocale usa l’AI per trasformare la voce in testo ed estrarre i dati della spesa.';

  @override
  String get smartBillingAIRequired => 'La registrazione vocale richiede un servizio AI vocale. Configuralo prima in \"Io → Assistente AI\".';

  @override
  String get smartBillingAutoTags => 'Collega tag in automatico';

  @override
  String get smartBillingAutoTagsDesc => 'Collega in automatico i tag più usati in base alla categoria';

  @override
  String get smartBillingAutoAttachment => 'Aggiungi allegato in automatico';

  @override
  String get smartBillingAutoAttachmentDesc => 'Aggiunge in automatico l’immagine originale come allegato nelle registrazioni da foto';

  @override
  String get autoScreenshotBillingIosTitle => 'Registrazione automatica';

  @override
  String get autoScreenshotBillingIosDesc => 'Riconosce i pagamenti in automatico con Comandi Rapidi';

  @override
  String get shareBilling => 'Registra con Condividi';

  @override
  String get shareBillingDesc => 'Condividi uno screenshot di pagamento da Alipay/WeChat per registrarlo';

  @override
  String get shareBillingGuide => 'Quando vedi uno screenshot di pagamento in Alipay, WeChat, Foto ecc., tocca \"Condividi\" e scegli \"BeeCount\": importo, esercente e ora vengono riconosciuti in automatico e viene creato il movimento, senza salvare prima lo screenshot.';

  @override
  String get shareBillingActionHint => 'Riconosciuto in automatico in background dopo la condivisione, senza aprire BeeCount';

  @override
  String get automation => 'Automazione';

  @override
  String get automationDesc => 'Movimenti ricorrenti e promemoria';

  @override
  String get automationPageTitle => 'Automazione';

  @override
  String get automationPageSubtitle => 'Movimenti ricorrenti e impostazioni dei promemoria';

  @override
  String get appearanceSettings => 'Personalizzazione';

  @override
  String get appearanceSettingsDesc => 'Tema, dimensione del testo, lingua, blocco app ecc.';

  @override
  String get appearanceSettingsPageTitle => 'Personalizzazione';

  @override
  String get appearanceSettingsPageSubtitle => 'Aspetto, visualizzazione, sicurezza e altre preferenze dell’app';

  @override
  String get about => 'Informazioni';

  @override
  String get aboutDesc => 'Versione, aiuto e feedback';

  @override
  String get mineRateApp => 'Valuta l’app';

  @override
  String get mineRateAppSubtitle => 'Lasciaci una valutazione sull’App Store';

  @override
  String get aboutPageTitle => 'Informazioni';

  @override
  String get aboutPageSubtitle => 'Informazioni sull’app e aiuto';

  @override
  String get aboutPageLoadingVersion => 'Caricamento della versione...';

  @override
  String get aboutWebsite => 'Sito ufficiale';

  @override
  String get aboutGitHubRepo => 'Repository GitHub';

  @override
  String get aboutXiaohongshu => 'Xiaohongshu';

  @override
  String get aboutDouyin => 'Douyin';

  @override
  String get aboutTelegram => 'Telegram';

  @override
  String get aboutSupportDevelopment => 'Sostieni lo sviluppo';

  @override
  String get aboutSupportDevelopmentSubtitle => 'Offrimi un caffè';

  @override
  String get aboutDeveloperStoryTitle => 'Dallo sviluppatore';

  @override
  String get aboutDeveloperStory => 'Ho iniziato a segnare le mie spese nel 2015, da stagista, e ho mantenuto l’abitudine per più di dieci anni. Preoccupato da pubblicità, abbonamenti, rischi per la privacy e app che chiudono, ho deciso di costruirne una mia: prima come piccolo strumento per me e la mia famiglia.\n\nA settembre 2025 è uscita la prima versione di BeeCount. Sinceramente non sapevo se qualcuno l’avrebbe usata. Ma piano piano sono arrivati i commenti: qualcuno ha scritto di aver finalmente trovato un’app per il budget pulita, altri hanno dato ottimi suggerimenti, altri ancora hanno lasciato in silenzio recensioni a cinque stelle. Ogni messaggio mi ha ricordato che valeva la pena continuare.\n\nBeeCount è senza pubblicità, senza abbonamenti e del tutto open source. Tutti i tuoi dati restano sul dispositivo e non vengono mai caricati su server di terze parti. Ma pubblicare e mantenere un’app non è gratis: account sviluppatore, server e altri costi sono coperti al momento dalle donazioni della comunità, e ogni aggiornamento, correzione e nuova funzione nasce fuori dal mio lavoro.\n\nSe BeeCount ti è stato utile, una valutazione, una condivisione o una donazione aiuterebbero questo piccolo progetto ad andare più lontano. Grazie per la fiducia.';

  @override
  String get aboutRelatedProducts => 'Altri prodotti';

  @override
  String get aboutBeeAssets => 'BeeAssets';

  @override
  String get aboutBeeAssetsSubtitle => 'Visualizza tutto il tuo patrimonio';

  @override
  String get aboutBeeAssetsIntro => 'BeeCount si concentra sul flusso di cassa quotidiano; BeeAssets è il prodotto fratello open source, dedicato alla visualizzazione del patrimonio: andamento del patrimonio netto tra i conti, suddivisione tra immobili / investimenti / cripto, rendimenti, periodo di possesso e ripartizione. Gratuito e open source, cifrato sul dispositivo, senza caricare dati personali.';

  @override
  String get aboutBeeDNS => 'BeeDNS';

  @override
  String get aboutBeeDNSSubtitle => 'Strumento semplice ed efficiente per gestire i DNS';

  @override
  String get aboutBeeDNSIntro => 'Hai domini su Cloudflare e Aliyun? BeeDNS li riunisce in un unico posto: modifica dei record in blocco, attivazione A/AAAA, migrazione della risoluzione, gestione in blocco dei sottodomini, senza più passare da un pannello all’altro.';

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
  String get productPromoAndroidTitle => 'Richiedi l’accesso alla beta';

  @override
  String get productPromoAndroidMessage => 'Questa app è ancora in test chiuso su Google Play, solo su invito.\n\nCome richiederlo: scrivici un’email con l’indirizzo del tuo account Google (obbligatorio) e una breve descrizione dell’uso (facoltativa). Ti risponderemo entro 1-3 giorni e ti aggiungeremo alla lista dei tester.';

  @override
  String get productPromoOpenStore => 'Apri nell’App Store';

  @override
  String get productPromoTestFlight => 'Beta su TestFlight';

  @override
  String get productPromoLearnMore => 'Pro';

  @override
  String get productPromoEmailLabel => 'Email per la richiesta (tocca per copiare)';

  @override
  String get productPromoCopiedToast => 'Email copiata negli appunti';

  @override
  String get productPromoMailUnavailable => 'Nessuna app di posta trovata. L’indirizzo è stato copiato: incollalo in un’app di posta qualsiasi per inviare.';

  @override
  String get productPromoEmailButton => 'Invia email';

  @override
  String get productPromoWebsiteButton => 'Visita il sito';

  @override
  String productPromoEmailSubject(String productName) {
    return 'Richiesta di accesso alla beta - $productName';
  }

  @override
  String productPromoEmailBody(String productName) {
    return 'Ciao,\n\nvorrei partecipare alla beta chiusa di $productName su Google Play. L’email del mio account Google è:\n\n(inserisci l’email del tuo account Gmail / Google)\n\nGrazie!';
  }

  @override
  String get logCenterTitle => 'Centro log';

  @override
  String get logCenterSubtitle => 'Vedi i log di funzionamento dell’app';

  @override
  String get logCenterSearchHint => 'Cerca nel testo o nei tag dei log...';

  @override
  String get logCenterFilterLevel => 'Livello di log';

  @override
  String get logCenterFilterPlatform => 'Piattaforma';

  @override
  String get logCenterTotal => 'Totale';

  @override
  String get logCenterFiltered => 'Filtrati';

  @override
  String get logCenterEmpty => 'Nessun log';

  @override
  String get logCenterExport => 'Esporta';

  @override
  String get logCenterClear => 'Svuota';

  @override
  String get logCenterExportFailed => 'Esportazione non riuscita';

  @override
  String get logCenterClearConfirmTitle => 'Svuota i log';

  @override
  String get logCenterClearConfirmMessage => 'Vuoi davvero svuotare tutti i log? L’operazione non si può annullare.';

  @override
  String get logCenterCleared => 'Log svuotati';

  @override
  String get logCenterCopied => 'Copiato negli appunti';

  @override
  String get logCenterErrors => 'Errori';

  @override
  String get logCenterNoErrors => 'Nessun log di errore';

  @override
  String logCenterOtherLogs(int count) {
    return 'Altre voci di log: $count';
  }

  @override
  String get logCenterNoMatches => 'Nessun log corrisponde a questi filtri';

  @override
  String get logCenterViewAll => 'Vedi tutti i log';

  @override
  String logCenterSearchAll(int count) {
    return 'Cerca in tutti i log ($count)';
  }

  @override
  String get logCenterResetFilters => 'Azzera i filtri e vedi tutto';

  @override
  String get logShareTitle => 'Condividi i log';

  @override
  String logShareScope(int count) {
    return 'Tutte le $count voci di log verranno condivise così come sono state registrate.';
  }

  @override
  String get logShareOriginalHint => 'I log originali possono contenere indirizzi email, dettagli dei movimenti o indirizzi di server.';

  @override
  String get logSharePreview => 'Anteprima del file';

  @override
  String get logShareFullscreen => 'Schermo intero';

  @override
  String get logShareSend => 'Condividi il file TXT';

  @override
  String get logSharePreparing => 'Preparazione del file…';

  @override
  String get logShareLoadFailed => 'Impossibile preparare il file dei log.';

  @override
  String get logShareFailed => 'Impossibile aprire il menu di condivisione. Riprova o salva il file.';

  @override
  String get logShareSaveFile => 'Salva file';

  @override
  String get logShareSaveFailed => 'Impossibile salvare il file. Puoi riprovare.';

  @override
  String get logShareSubject => 'Log di BeeCount';

  @override
  String get configImportExportTitle => 'Importa/esporta configurazione';

  @override
  String get configImportExportSubtitle => 'Salva e ripristina la configurazione dell’app';

  @override
  String get configImportExportInfoTitle => 'Descrizione della funzione';

  @override
  String get configImportExportInfoMessage => 'Questa funzione esporta e importa la configurazione dell’app, comprese le impostazioni dei servizi cloud, dell’AI ecc. Il file di configurazione è in formato YAML, facile da leggere e modificare.\n\n⚠️ I file di configurazione contengono dati sensibili (come API key, password ecc.): conservali con cura.';

  @override
  String get configExportTitle => 'Esporta configurazione';

  @override
  String get configExportSubtitle => 'Esporta la configurazione attuale in un file YAML';

  @override
  String get configExportShareSubject => 'File di configurazione di BeeCount';

  @override
  String get configExportSuccess => 'Configurazione esportata';

  @override
  String get configExportFailed => 'Esportazione della configurazione non riuscita';

  @override
  String get configImportTitle => 'Importa configurazione';

  @override
  String get configImportSubtitle => 'Ripristina la configurazione da un file YAML';

  @override
  String get configImportNoFilePath => 'Nessun file scelto';

  @override
  String get configImportConfirmTitle => 'Conferma importazione';

  @override
  String get configImportSuccess => 'Configurazione importata';

  @override
  String get configImportFailed => 'Importazione della configurazione non riuscita';

  @override
  String get configImportRestartTitle => 'Riavvio necessario';

  @override
  String get configImportRestartMessage => 'La configurazione è stata importata. Alcune impostazioni avranno effetto dopo il riavvio dell’app.';

  @override
  String get configImportExportIncludesTitle => 'Configurazioni incluse';

  @override
  String configExportSavedTo(String path) {
    return 'Salvato in: $path';
  }

  @override
  String get configExportViewContent => 'Vedi contenuto';

  @override
  String get configExportCopyContent => 'Copia contenuto';

  @override
  String get configExportContentCopied => 'Copiato negli appunti';

  @override
  String get configExportReadFileFailed => 'Impossibile leggere il file';

  @override
  String get configIncludeLedgers => 'Registri';

  @override
  String get configIncludeSupabase => 'Configurazione del servizio cloud Supabase';

  @override
  String get configIncludeWebdav => 'Configurazione del servizio cloud WebDAV';

  @override
  String get configIncludeS3 => 'Configurazione del servizio cloud S3';

  @override
  String get configIncludeAI => 'Configurazione del riconoscimento intelligente AI';

  @override
  String get configIncludeAISubtitle => 'Fornitori, funzioni collegate, impostazioni dei modelli ecc.';

  @override
  String get configIncludeAppSettings => 'Impostazioni dell’app (lingua, aspetto, promemoria, conto predefinito ecc.)';

  @override
  String get configIncludeRecurringTransactions => 'Movimenti ricorrenti';

  @override
  String get configIncludeAccounts => 'Conti';

  @override
  String get configIncludeCategories => 'Categorie';

  @override
  String get configIncludeTags => 'Tag';

  @override
  String get configIncludeBudgets => 'Budget';

  @override
  String get configIncludeOtherSettings => 'Altre impostazioni';

  @override
  String get configIncludeOtherSettingsSubtitle => 'Compresi servizio cloud, configurazione AI, impostazioni dell’app ecc.';

  @override
  String get configExportSelectTitle => 'Scegli cosa esportare';

  @override
  String get configExportPreviewTitle => 'Anteprima dell’esportazione';

  @override
  String get configExportConfirmTitle => 'Conferma esportazione';

  @override
  String get configImportSelectTitle => 'Scegli cosa importare';

  @override
  String get configImportPreviewTitle => 'Anteprima dell’importazione';

  @override
  String get ledgersConflictTitle => 'Conflitto di sincronizzazione';

  @override
  String get ledgersConflictMessage => 'I dati del registro locale e di quello sul cloud non coincidono, scegli cosa fare:';

  @override
  String ledgersConflictLocalInfo(int count) {
    return 'Locale: $count movimenti';
  }

  @override
  String ledgersConflictRemoteInfo(int count) {
    return 'Cloud: $count movimenti';
  }

  @override
  String ledgersConflictRemoteUpdated(String time) {
    return 'Cloud aggiornato: $time';
  }

  @override
  String ledgersConflictLocalFingerprint(String fp) {
    return 'Impronta locale: $fp';
  }

  @override
  String ledgersConflictRemoteFingerprint(String fp) {
    return 'Impronta cloud: $fp';
  }

  @override
  String get ledgersConflictUpload => 'Carica sul cloud';

  @override
  String get ledgersConflictDownload => 'Scarica in locale';

  @override
  String get ledgersConflictUploading => 'Caricamento...';

  @override
  String get ledgersConflictDownloading => 'Download...';

  @override
  String get ledgersConflictUploadSuccess => 'Caricamento riuscito';

  @override
  String ledgersConflictDownloadSuccess(int inserted) {
    return 'Download completato. Nuovi movimenti: $inserted';
  }

  @override
  String get storageManagementTitle => 'Gestione spazio';

  @override
  String get storageManagementSubtitle => 'Svuota la cache per liberare spazio';

  @override
  String get storageAIModels => 'Modelli AI';

  @override
  String get storageAPKFiles => 'Pacchetti di installazione';

  @override
  String get storageNoData => 'Nessun dato';

  @override
  String get storageFiles => 'file';

  @override
  String get storageHint => 'Tocca una voce per svuotare i file di cache corrispondenti';

  @override
  String get storageClearConfirmTitle => 'Conferma svuotamento';

  @override
  String storageClearAIModelsMessage(String size) {
    return 'Vuoi davvero eliminare tutti i modelli AI? Dimensione: $size';
  }

  @override
  String storageClearAPKMessage(String size) {
    return 'Vuoi davvero eliminare tutti i pacchetti di installazione? Dimensione: $size';
  }

  @override
  String get storageClearSuccess => 'Svuotato';

  @override
  String get accountNoTransactions => 'Nessun movimento';

  @override
  String get accountTransactionHistory => 'Storico dei movimenti';

  @override
  String get accountTotalBalance => 'Patrimonio netto';

  @override
  String get accountCurrencyLocked => 'Questo conto ha dei movimenti e non può cambiare valuta';

  @override
  String get accountDefaultIncomeTitle => 'Conto predefinito per le entrate';

  @override
  String get accountDefaultExpenseTitle => 'Conto predefinito per le spese';

  @override
  String get accountDefaultNone => 'Non impostato';

  @override
  String get commonNotice => 'Avviso';

  @override
  String get transferTitle => 'Trasferimento';

  @override
  String get transferIconSettings => 'Icona dei trasferimenti';

  @override
  String get transferIconSettingsDesc => 'Personalizza l’icona mostrata per i trasferimenti';

  @override
  String get transferFromAccount => 'Dal conto';

  @override
  String get transferToAccount => 'Al conto';

  @override
  String get transferSelectAccount => 'Scegli conto';

  @override
  String get transferCreateSuccess => 'Trasferimento creato';

  @override
  String get transferUpdateSuccess => 'Trasferimento aggiornato';

  @override
  String get transferDifferentCurrencyError => 'Il trasferimento funziona solo tra conti con la stessa valuta';

  @override
  String get transferToPrefix => 'A';

  @override
  String get transferFromPrefix => 'Da';

  @override
  String get welcomeCategoryModeTitle => 'Scegli il tipo di categorie';

  @override
  String get welcomeCategoryModeDescription => 'Scegli la struttura delle categorie più adatta a te';

  @override
  String get welcomeCategoryModeFlatTitle => 'Categorie semplici';

  @override
  String get welcomeCategoryModeFlatDescription => 'Semplice e veloce';

  @override
  String get welcomeCategoryModeFlatFeature1 => 'Struttura piatta, facile da usare';

  @override
  String get welcomeCategoryModeFlatFeature2 => 'Ideale per una classificazione semplice';

  @override
  String get welcomeCategoryModeFlatFeature3 => 'Scelta rapida, registrazione efficiente';

  @override
  String get welcomeCategoryModeHierarchicalTitle => 'Categorie gerarchiche';

  @override
  String get welcomeCategoryModeHierarchicalDescription => 'Gestione dettagliata';

  @override
  String get welcomeCategoryModeHierarchicalFeature1 => 'Categorie principali e sottocategorie';

  @override
  String get welcomeCategoryModeHierarchicalFeature2 => 'Classificazione più dettagliata dei movimenti';

  @override
  String get welcomeCategoryModeHierarchicalFeature3 => 'Ideale per una gestione dettagliata';

  @override
  String get welcomeCategoryModeNoneTitle => 'Nessuna categoria';

  @override
  String get welcomeCategoryModeNoneDescription => 'Del tutto personalizzabile, aggiungi quello che serve';

  @override
  String get welcomeCategoryModeNoneFeature1 => 'Nessuna categoria predefinita';

  @override
  String get welcomeCategoryModeNoneFeature2 => 'Crea le categorie che ti servono';

  @override
  String get welcomeCategoryModeNoneFeature3 => 'Ideale per una classificazione personalizzata';

  @override
  String get welcomeExistingUserTitle => 'Usi già BeeCount?';

  @override
  String get welcomeExistingUserButton => 'Importa configurazione';

  @override
  String get welcomeImportingConfig => 'Importazione della configurazione...';

  @override
  String get welcomeImportSuccess => 'Configurazione importata';

  @override
  String welcomeImportFailed(String error) {
    return 'Importazione non riuscita: $error';
  }

  @override
  String get welcomeImportNoFile => 'Nessun file scelto';

  @override
  String get welcomeImportAttachmentTitle => 'Importa allegati';

  @override
  String get welcomeImportAttachmentDesc => 'Vuoi importare anche i file degli allegati?';

  @override
  String get welcomeImportAttachmentButton => 'Scegli il file degli allegati';

  @override
  String get welcomeImportAttachmentSkip => 'Salta';

  @override
  String welcomeImportAttachmentSuccess(int imported) {
    return 'Allegati importati: $imported';
  }

  @override
  String welcomeImportAttachmentFailed(String error) {
    return 'Importazione degli allegati non riuscita: $error';
  }

  @override
  String get welcomeImportingAttachment => 'Importazione degli allegati...';

  @override
  String get iosVersionWarningTitle => 'Richiede iOS 16.0 o successivo';

  @override
  String get iosVersionWarningDesc => 'La registrazione automatica da screenshot usa il framework App Intents introdotto con iOS 16. Il tuo dispositivo ha una versione precedente e non supporta questa funzione.\n\nAggiorna a iOS 16 o successivo per usarla.';

  @override
  String get aiChatTitle => 'Assistente AI';

  @override
  String get aiChatClearHistory => 'Cancella cronologia';

  @override
  String get aiChatClearHistoryDialogTitle => 'Cancella la cronologia della conversazione';

  @override
  String get aiChatClearHistoryDialogContent => 'Cancellare i messaggi di questa conversazione? Le registrazioni che hai salvato resteranno nel registro.';

  @override
  String get aiChatInputHint => 'es.: Preso un caffè, 3,50 €';

  @override
  String get aiQuickCommandsTitle => 'Prova una richiesta';

  @override
  String get agentSuggestionOverviewTitle => 'Totali del mese';

  @override
  String get agentSuggestionOverviewPrompt => 'Riassumi entrate, spese e saldo di questo mese.';

  @override
  String get agentSuggestionCategoryTitle => 'Quote per categoria';

  @override
  String get agentSuggestionCategoryPrompt => 'Come si dividono le spese di questo mese tra le categorie principali?';

  @override
  String get aiQuickCommandsOpen => 'Apri i suggerimenti';

  @override
  String get aiChatEmptyMessages => 'Ancora nessun messaggio';

  @override
  String get aiChatEmptyCurrentLedger => 'Registro attuale';

  @override
  String get aiChatEmptyStartTitle => 'Inizia con un movimento o una domanda';

  @override
  String get aiChatEmptyStartDescription => 'Risponderò in base a questo registro e chiederò il permesso quando serve.';

  @override
  String get aiChatEmptyMonthExpense => 'Spese di questo mese';

  @override
  String get aiChatEmptyRecordedTransactions => 'Movimenti registrati';

  @override
  String aiChatEmptyTransactionCount(int count) {
    return '$count registrati';
  }

  @override
  String get aiChatEmptyQuestionExample => 'Prova a chiedere: in cosa ho speso di più questo mese?';

  @override
  String get aiChatEmptyFirstTransactionTitle => 'Inizia con il primo movimento di oggi';

  @override
  String get aiChatEmptyFirstTransactionDescription => 'Dimmi importo e motivo e ti aiuto a registrarlo.';

  @override
  String get aiChatEmptyFirstTransactionExample => 'Per esempio: pranzo 28';

  @override
  String aiChatMessagesLoadFailed(String error) {
    return 'Impossibile caricare i messaggi: $error';
  }

  @override
  String get aiChatThinking => 'Sto pensando...';

  @override
  String get aiChatHistoryCleared => 'Cronologia della conversazione cancellata';

  @override
  String get aiChatCopy => 'Copia';

  @override
  String get aiChatCopied => 'Copiato negli appunti';

  @override
  String get aiChatDeleteMessageConfirm => 'Vuoi davvero eliminare questo messaggio?';

  @override
  String get aiChatMessageDeleted => 'Messaggio eliminato';

  @override
  String get aiChatUndone => 'Annullato';

  @override
  String get aiChatUndoFailed => 'Annullamento non riuscito';

  @override
  String get aiChatTransactionNotFound => 'Movimento non trovato';

  @override
  String get aiChatOpenEditorFailed => 'Impossibile aprire l’editor';

  @override
  String get aiChatSendFailed => 'Invio non riuscito';

  @override
  String get agentRunFailed => 'Il servizio AI non è disponibile al momento. Riprova più tardi.';

  @override
  String get agentNativeToolsUnsupported => 'Questo modello può conversare normalmente, ma non supporta le chiamate native agli strumenti necessarie per leggere o modificare i dati del registro. Apri Impostazioni > Impostazioni AI > Gestione fornitori per provare o cambiare modello.';

  @override
  String get agentTurnTimedOut => 'La risposta dell’AI ha superato il tempo limite. Riprova tra poco.';

  @override
  String get agentRecordIncomplete => 'I dati del movimento sono incompleti. Indica importo e motivo, poi riprova.';

  @override
  String agentRecordCreated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Creati $count movimenti',
      one: 'Creato 1 movimento',
    );
    return '$_temp0.';
  }

  @override
  String get agentStepsExceeded => 'Questa richiesta ha richiesto troppi passaggi. Semplificala e riprova.';

  @override
  String agentExecutingTool(Object tool) {
    return 'In corso: $tool';
  }

  @override
  String agentToolCompleted(Object tool) {
    return 'Fatto: $tool';
  }

  @override
  String agentToolFailed(Object tool) {
    return 'Impossibile completare: $tool';
  }

  @override
  String get agentToolQueryTransactions => 'cerca movimenti';

  @override
  String get agentToolSpendingSummary => 'riepiloga le spese';

  @override
  String get agentToolTransactionSummary => 'riepiloga i movimenti';

  @override
  String get agentToolBudgetStatus => 'controlla il budget';

  @override
  String get agentToolRecurringTransactions => 'vedi i movimenti ricorrenti';

  @override
  String get agentToolRecordTransaction => 'registra movimento';

  @override
  String get agentToolSaveMemory => 'salva memoria';

  @override
  String get agentToolForgetMemory => 'dimentica memoria';

  @override
  String get agentPermissionsTitle => 'Permessi dell’assistente AI';

  @override
  String get agentPermissionsIntro => 'Scegli cosa può fare qui l’assistente AI. Gli strumenti in sola lettura vedono soltanto i dati; quelli che modificano i dati chiedono l’autorizzazione prima di agire.';

  @override
  String get agentPermissionsReadOnlySection => 'Strumenti in sola lettura';

  @override
  String get agentPermissionsReadOnlySectionDescription => 'Vedono le informazioni del registro senza modificare nulla.';

  @override
  String get agentPermissionsWriteSection => 'Strumenti che modificano i dati';

  @override
  String get agentPermissionsWriteSectionDescription => 'Possono modificare il registro o le memorie locali; si consiglia di chiedere ogni volta.';

  @override
  String get agentPermissionsDefaultsActive => 'Tutti gli strumenti usano i permessi predefiniti';

  @override
  String agentPermissionsModifiedCount(int count) {
    return '$count impostazioni personalizzate';
  }

  @override
  String get agentPermissionsRestoreDefaults => 'Ripristina predefiniti';

  @override
  String get agentPermissionsRestoreTitle => 'Ripristinare i permessi predefiniti?';

  @override
  String get agentPermissionsRestoreDescription => 'Vengono rimossi tutti i «Consenti sempre» e ogni strumento torna al permesso predefinito.';

  @override
  String get agentPermissionsRestoreConfirm => 'Ripristina';

  @override
  String get agentPermissionAsk => 'Chiedi ogni volta';

  @override
  String get agentPermissionAlwaysAllow => 'Consenti sempre';

  @override
  String get agentPermissionWaiting => 'In attesa della tua autorizzazione';

  @override
  String get agentPermissionWriteFailed => 'Impossibile salvare i permessi. Riprova.';

  @override
  String get agentAuthorizationPersistenceFailed => 'Il permesso non è stato salvato; questa operazione segue comunque la tua scelta.';

  @override
  String get agentToolQueryTransactionsDescription => 'Vedi i movimenti del registro attuale in un periodo scelto.';

  @override
  String get agentToolSpendingSummaryDescription => 'Riepiloga le spese del registro attuale in un periodo scelto.';

  @override
  String get agentToolTransactionSummaryDescription => 'Raggruppa i movimenti del registro attuale per tipo, categoria, tag, conto o periodo.';

  @override
  String get agentToolBudgetStatusDescription => 'Vedi lo stato del budget del registro attuale.';

  @override
  String get agentToolRecurringTransactionsDescription => 'Vedi i movimenti ricorrenti attivi nel registro attuale.';

  @override
  String get agentToolRecordTransactionDescription => 'Registra un movimento dal testo originale che hai inviato.';

  @override
  String get agentToolSaveMemoryDescription => 'Salva una cosa che hai chiesto esplicitamente all’assistente di ricordare.';

  @override
  String get agentToolForgetMemoryDescription => 'Elimina una memoria locale salvata.';

  @override
  String get agentToolUnknownDescription => 'Esegui uno strumento locale dell’agente.';

  @override
  String get agentAuthorizationTitle => 'Consentire l’azione dell’agente?';

  @override
  String agentAuthorizationCurrentLedger(int ledgerId) {
    return 'Registro: registro attuale (ID $ledgerId)';
  }

  @override
  String get agentAuthorizationAllLedgers => 'Registro: tutti i registri accessibili';

  @override
  String get agentAuthorizationParameters => 'Informazioni usate questa volta';

  @override
  String get agentAuthorizationNoParameters => 'Nessun parametro da mostrare.';

  @override
  String get agentAuthorizationSourceText => 'Testo originale del movimento';

  @override
  String get agentAuthorizationTimeRange => 'Periodo della ricerca';

  @override
  String get agentAuthorizationSummaryTypes => 'Tipi di movimento';

  @override
  String get agentAuthorizationSummaryGroupBy => 'Raggruppa per';

  @override
  String get agentAuthorizationCategoryIds => 'ID categorie';

  @override
  String get agentAuthorizationTagIds => 'ID tag';

  @override
  String get agentAuthorizationAccountIds => 'ID conti';

  @override
  String get agentAuthorizationMemoryContent => 'Contenuto della memoria';

  @override
  String get agentAuthorizationMemoryId => 'ID memoria';

  @override
  String get agentAuthorizationDeny => 'Nega';

  @override
  String get agentAuthorizationAllowOnce => 'Consenti una volta';

  @override
  String get agentAuthorizationAlwaysAllow => 'Consenti sempre';

  @override
  String get billCardSuccess => 'Registrato';

  @override
  String get billCardUndone => 'Annullato';

  @override
  String get billCardAmount => '💰 Importo';

  @override
  String get billCardCategory => '🏷️ Categoria';

  @override
  String get billCardTime => '📅 Data';

  @override
  String get billCardNote => '📝 Nota';

  @override
  String get billCardAccount => '💳 Conto';

  @override
  String get billCardTransferAccounts => '🔁 Conti del trasferimento';

  @override
  String get billCardType => '↕️ Tipo';

  @override
  String get billCardExpense => 'Spesa';

  @override
  String get billCardIncome => 'Entrata';

  @override
  String get billCardTransfer => 'Trasferimento';

  @override
  String get billCardCurrency => '💱 Valuta';

  @override
  String get billCardTags => '🏷️ Tag';

  @override
  String get billCardUndo => 'Annulla';

  @override
  String get billCardEdit => 'Modifica';

  @override
  String get donationTitle => 'Dona';

  @override
  String get donationSubtitle => 'Offrimi un caffè';

  @override
  String get donationEntrySubtitle => 'Sostieni lo sviluppo';

  @override
  String get donationDescription => 'Descrizione';

  @override
  String get donationDescriptionDetail => 'Grazie per usare BeeCount! Se l’app ti è utile, puoi offrire un caffè allo sviluppatore come incoraggiamento. Il tuo sostegno mi motiva a continuare a migliorarla.';

  @override
  String get donationNoFeatures => 'Nota: le donazioni non sbloccano funzioni. Tutte le funzioni restano completamente gratuite.';

  @override
  String get donationNoProducts => 'Nessun prodotto disponibile';

  @override
  String get donationThankYouTitle => 'Grazie!';

  @override
  String donationThankYouMessage(String productName) {
    return 'Grazie per aver acquistato $productName! Il tuo sostegno conta molto per me. Continuerò a migliorare BeeCount per renderlo ancora migliore!';
  }

  @override
  String get aiQuickCommandFinancialHealthTitle => 'Analisi della salute finanziaria';

  @override
  String get aiQuickCommandFinancialHealthDesc => 'Analizza l’equilibrio tra entrate e spese e il tasso di risparmio';

  @override
  String get aiQuickCommandFinancialHealthPrompt => 'Analizza la mia salute finanziaria in base a questi dati:\n\n[monthlyStats]\n\n[recentTrends]\n\nFornisci un’analisi professionale e dei suggerimenti considerando l’equilibrio tra entrate e spese, il tasso di risparmio e l’andamento delle spese. Rispondi in italiano.';

  @override
  String get aiQuickCommandMonthlyExpenseTitle => 'Riepilogo spese del mese';

  @override
  String get aiQuickCommandMonthlyExpenseDesc => 'Analisi delle spese mensili e consigli';

  @override
  String get aiQuickCommandMonthlyExpensePrompt => 'Riepiloga le mie spese mensili in base a questi dati:\n\n[monthlyStats]\n\n[categoryStats]\n\nAnalizza quali categorie pesano di più e dai suggerimenti per ottimizzare. Rispondi in italiano.';

  @override
  String get aiQuickCommandCategoryAnalysisTitle => 'Analisi per categoria';

  @override
  String get aiQuickCommandCategoryAnalysisDesc => 'Analizza come si distribuiscono le spese per categoria';

  @override
  String get aiQuickCommandCategoryAnalysisPrompt => 'Analizza le mie spese per categoria in base a questi dati:\n\n[categoryStats]\n\nIndica se ci sono proporzioni di spesa poco ragionevoli e dai suggerimenti per ottimizzare. Rispondi in italiano.';

  @override
  String get aiQuickCommandBudgetPlanningTitle => 'Pianificazione del budget';

  @override
  String get aiQuickCommandBudgetPlanningDesc => 'Consigli intelligenti sul budget';

  @override
  String get aiQuickCommandBudgetPlanningPrompt => 'Aiutami a pianificare un budget ragionevole in base a questi dati:\n\n[monthlyStats]\n\n[recentTrends]\n\nIndica importi di budget precisi e suggerimenti pratici per ogni categoria. Rispondi in italiano.';

  @override
  String get aiQuickCommandAbnormalExpenseTitle => 'Avviso spese anomale';

  @override
  String get aiQuickCommandAbnormalExpenseDesc => 'Individua le spese insolite';

  @override
  String get aiQuickCommandAbnormalExpensePrompt => 'Controlla se ci sono spese anomale in base a questi dati:\n\n[recentTransactions]\n\n[monthlyStats]\n\nIndividua le spese molto più alte del solito e analizzale. Rispondi in italiano.';

  @override
  String get aiQuickCommandSavingTipsTitle => 'Consigli per risparmiare';

  @override
  String get aiQuickCommandSavingTipsDesc => 'Suggerimenti di risparmio personalizzati';

  @override
  String get aiQuickCommandSavingTipsPrompt => 'Dammi suggerimenti pratici per risparmiare in base a questi dati:\n\n[categoryStats]\n\n[recentTrends]\n\nDai 3-5 suggerimenti concreti e realizzabili. Rispondi in italiano.';

  @override
  String get billCardUnknownLedger => 'Registro sconosciuto';

  @override
  String get aiPromptEditTitle => 'Editor del prompt';

  @override
  String get aiPromptEditSubtitle => 'Personalizza il prompt AI per riconoscere le spese';

  @override
  String get aiPromptAdvancedSettings => 'Impostazioni avanzate';

  @override
  String get aiAdvancedSettingsDesc => 'Personalizza il prompt per riconoscere le spese';

  @override
  String get aiPromptEditEntry => 'Editor del prompt';

  @override
  String get aiPromptEditEntryDesc => 'Personalizza il prompt AI per riconoscere le spese, condivisibile con altri';

  @override
  String get aiPromptVariables => 'Variabili';

  @override
  String get aiPromptVariablesHint => 'Tocca per vedere le variabili disponibili';

  @override
  String get aiPromptContent => 'Contenuto del prompt';

  @override
  String get aiPromptUnsaved => 'Non salvato';

  @override
  String get aiPromptInputHint => 'Scrivi il prompt...';

  @override
  String get aiPromptPreview => 'Anteprima';

  @override
  String get aiPromptSave => 'Salva';

  @override
  String get aiPromptSaved => 'Prompt salvato';

  @override
  String get aiPromptResetDefault => 'Ripristina predefinito';

  @override
  String get aiPromptResetConfirmTitle => 'Ripristina predefinito';

  @override
  String get aiPromptResetConfirmMessage => 'Vuoi davvero ripristinare il prompt predefinito? Il contenuto personalizzato andrà perso.';

  @override
  String get aiPromptPasted => 'Incollato';

  @override
  String get aiPromptPreviewTitle => 'Anteprima del prompt';

  @override
  String get aiPromptPreviewNote => 'L’anteprima usa dati di esempio per le variabili. Durante l’uso verranno usati i dati reali.';

  @override
  String get aiPromptVarInputSource => 'Descrizione della fonte, es. \"Dal seguente testo di una ricevuta di pagamento\"';

  @override
  String get aiPromptVarCurrentTime => 'Data e ora attuali, es. \"2025-01-15 14:30\"';

  @override
  String get aiPromptVarCurrentDate => 'Data attuale, es. \"2025-01-15\"';

  @override
  String get aiPromptVarOcrText => 'Testo inserito dall’utente';

  @override
  String get aiPromptVarCategories => 'Elenco delle categorie di spesa e di entrata';

  @override
  String get aiPromptVarAccounts => 'Elenco dei conti dell’utente (può essere vuoto)';

  @override
  String get aiModelTitle => 'Modello di ragionamento testuale';

  @override
  String get aiVisionModelTitle => 'Modello visivo';

  @override
  String get aiModelFast => 'Più veloce';

  @override
  String get aiModelAccurate => 'Preciso';

  @override
  String aiModelSwitched(String modelName) {
    return 'Passato a $modelName';
  }

  @override
  String get aiCustomBaseUrlHelper => 'URL di un’API chat completion standard, es. https://api.example.com/v1';

  @override
  String get aiTextModelTitle => 'Modello di testo';

  @override
  String get aiAudioModelTitle => 'Modello audio';

  @override
  String get tagManageTitle => 'Tag';

  @override
  String get tagManageSubtitle => 'Gestisci i tag dei movimenti';

  @override
  String get tagManageEmpty => 'Ancora nessun tag';

  @override
  String get tagManageEmptyHint => 'Tocca + per aggiungere un tag';

  @override
  String get tagManageGenerateDefault => 'Crea tag predefiniti';

  @override
  String get tagManageGenerateDefaultConfirm => 'Creare i tag predefiniti? I tag esistenti con lo stesso nome non verranno sovrascritti.';

  @override
  String get tagManageGenerateDefaultSuccess => 'Tag predefiniti creati';

  @override
  String get tagEditTitle => 'Modifica tag';

  @override
  String get tagAddTitle => 'Aggiungi tag';

  @override
  String get tagNameLabel => 'Nome del tag';

  @override
  String get tagNameHint => 'Inserisci il nome del tag';

  @override
  String get tagNameRequired => 'Il nome del tag è obbligatorio';

  @override
  String get tagNameDuplicate => 'Esiste già un tag con questo nome';

  @override
  String get tagColorLabel => 'Colore del tag';

  @override
  String get tagCreateSuccess => 'Tag creato';

  @override
  String get tagUpdateSuccess => 'Tag aggiornato';

  @override
  String get tagDeleteConfirmTitle => 'Elimina tag';

  @override
  String tagDeleteConfirmMessage(String name) {
    return 'Eliminare il tag \"$name\"? I movimenti collegati non verranno toccati.';
  }

  @override
  String get tagDeleteSuccess => 'Tag eliminato';

  @override
  String get tagSelectTitle => 'Scegli i tag';

  @override
  String get tagSelectHint => 'Selezione multipla';

  @override
  String get tagSelectCreateNew => 'Crea nuovo tag';

  @override
  String get tagSelectOwnerManaged => 'I tag del registro condiviso sono gestiti dal proprietario';

  @override
  String get tagSelectRecentlyUsed => 'Usati di recente';

  @override
  String get tagSelectAllTags => 'Tutti i tag';

  @override
  String tagTransactionCount(int count) {
    return '$count movimenti';
  }

  @override
  String get tagDetailTitle => 'Dettagli del tag';

  @override
  String get tagDetailTotalCount => 'Movimenti';

  @override
  String get tagDetailTotalExpense => 'Spese totali';

  @override
  String get tagDetailTotalIncome => 'Entrate totali';

  @override
  String get tagDetailTransactionList => 'Movimenti collegati';

  @override
  String get tagDetailNoTransactions => 'Nessun movimento collegato';

  @override
  String get tagDetailNoTransactionsHint => 'Qui compariranno i movimenti con questo tag';

  @override
  String get tagNotFound => 'Tag non trovato';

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
  String get tagDefaultMcDonalds => 'McDonald’s';

  @override
  String get tagDefaultKFC => 'KFC';

  @override
  String get tagDefaultHema => 'Hema';

  @override
  String get tagDefaultSams => 'Sam’s Club';

  @override
  String get tagDefaultCostco => 'Costco';

  @override
  String get tagDefaultBusinessTrip => 'Trasferta';

  @override
  String get tagDefaultTravel => 'Viaggi';

  @override
  String get tagDefaultDining => 'Cene fuori';

  @override
  String get tagDefaultOnlineShopping => 'Acquisti online';

  @override
  String get tagDefaultDaily => 'Quotidiano';

  @override
  String get tagDefaultReimbursement => 'Rimborsabile';

  @override
  String get tagDefaultRefundable => 'Da rimborsare';

  @override
  String get tagDefaultRefunded => 'Rimborsato';

  @override
  String get tagDefaultVoiceBilling => 'Voce';

  @override
  String get tagDefaultImageBilling => 'Immagine';

  @override
  String get tagDefaultCameraBilling => 'Fotocamera';

  @override
  String get tagDefaultAiBilling => 'AI';

  @override
  String get tagShare => 'Condividi tag';

  @override
  String get tagImport => 'Importa tag';

  @override
  String get tagClearUnused => 'Rimuovi inutilizzati';

  @override
  String tagShareSuccess(String path) {
    return 'Salvato in $path';
  }

  @override
  String get tagShareSubject => 'Configurazione dei tag di BeeCount';

  @override
  String get tagShareFailed => 'Condivisione non riuscita';

  @override
  String get tagImportInvalidFile => 'Scegli un file YAML';

  @override
  String get tagImportNoTags => 'Nessun tag trovato nel file';

  @override
  String get tagImportModeTitle => 'Scegli come importare';

  @override
  String get tagImportModeMerge => 'Unisci';

  @override
  String get tagImportModeMergeDesc => 'Mantieni i tag esistenti e aggiungi i nuovi';

  @override
  String get tagImportModeOverwrite => 'Sovrascrivi';

  @override
  String get tagImportModeOverwriteDesc => 'Rimuovi i tag inutilizzati prima di importare';

  @override
  String get tagImportSuccess => 'Importazione riuscita';

  @override
  String get tagImportFailed => 'Importazione non riuscita';

  @override
  String get tagClearUnusedEmpty => 'Nessun tag inutilizzato';

  @override
  String get tagClearUnusedTitle => 'Rimuovi tag inutilizzati';

  @override
  String tagClearUnusedMessage(int count) {
    return 'Eliminare $count tag inutilizzati?';
  }

  @override
  String tagClearUnusedSuccess(int count) {
    return 'Eliminati $count tag';
  }

  @override
  String get tagClearUnusedFailed => 'Rimozione non riuscita';

  @override
  String get homeSwitchLedger => 'Scegli registro';

  @override
  String get homeManageLedgers => 'Gestisci registri';

  @override
  String get budgetTitle => 'Budget';

  @override
  String get budgetShowOnHome => 'Mostra il budget nella home';

  @override
  String get budgetEmptyHint => 'Nessun budget impostato';

  @override
  String get budgetAddTotal => 'Aggiungi budget totale';

  @override
  String get budgetMonthlyBudget => 'Budget mensile';

  @override
  String get budgetUsed => 'Usato';

  @override
  String get budgetRemaining => 'Rimasto';

  @override
  String get budgetReserveToggle => 'Accantona le spese ricorrenti di questo periodo';

  @override
  String get budgetReserved => 'Accantonato per le spese ricorrenti';

  @override
  String get budgetDisposable => 'Disponibile da spendere';

  @override
  String get budgetReserveUnavailable => 'Al momento non è possibile stimare le spese ricorrenti';

  @override
  String get budgetReserveDetails => 'Dettagli';

  @override
  String get budgetReserveTitle => 'Spese accantonate';

  @override
  String get budgetReservePending => 'Non ancora registrate';

  @override
  String budgetReserveCount(int count) {
    return '$count in programma · Totale';
  }

  @override
  String get budgetReserveTotal => 'Totale';

  @override
  String get budgetReserveEmpty => 'Nessuna spesa ricorrente in sospeso in questo periodo';

  @override
  String get budgetReserveNoItems => 'Questo server fornisce solo il totale accantonato.';

  @override
  String budgetReserveDays(int days) {
    return '$days giorni rimasti, oggi compreso';
  }

  @override
  String budgetDaysRemaining(int days) {
    return '$days giorni rimasti';
  }

  @override
  String budgetDailyAvailable(String amount) {
    return 'Disponibili al giorno $amount';
  }

  @override
  String get budgetCategoryBudgets => 'Budget per categoria';

  @override
  String get budgetEditTitle => 'Modifica budget';

  @override
  String get budgetAddTitle => 'Aggiungi budget';

  @override
  String get budgetTypeTotalLabel => 'Budget totale';

  @override
  String get budgetTypeCategoryLabel => 'Budget per categoria';

  @override
  String get budgetAmountLabel => 'Importo del budget';

  @override
  String get budgetAmountHint => 'Inserisci l’importo del budget';

  @override
  String get budgetCategoryLabel => 'Scegli categoria';

  @override
  String get budgetCategoryHint => 'Scegli la categoria del budget';

  @override
  String get budgetCategoryAlreadySet => 'This category already has a budget. Choose another category.';

  @override
  String get budgetNoAvailableCategory => 'No budget categories available';

  @override
  String get budgetStartDayLabel => 'Giorno di inizio';

  @override
  String get budgetPeriodLabel => 'Periodo';

  @override
  String get budgetSaveSuccess => 'Budget salvato';

  @override
  String get budgetDeleteConfirm => 'Eliminare questo budget?';

  @override
  String get budgetDeleteSuccess => 'Budget eliminato';

  @override
  String get attachmentAdd => 'Aggiungi immagine';

  @override
  String get attachmentTakePhoto => 'Scatta foto';

  @override
  String get attachmentChooseFromGallery => 'Scegli dalla galleria';

  @override
  String get attachmentMaxReached => 'Numero massimo di allegati raggiunto';

  @override
  String get attachmentDeleteConfirm => 'Eliminare questo allegato?';

  @override
  String attachmentCount(int count) {
    return '$count immagini';
  }

  @override
  String get commonDeleted => 'Eliminato';

  @override
  String get attachmentExportTitle => 'Esporta allegati';

  @override
  String get attachmentExportSubtitle => 'Esporta tutti gli allegati in un file compresso';

  @override
  String get attachmentImportTitle => 'Importa allegati';

  @override
  String get attachmentImportSubtitle => 'Importa gli allegati da un file compresso';

  @override
  String get attachmentExportEmpty => 'Nessun allegato da esportare';

  @override
  String attachmentExportProgress(int current, int total) {
    return 'Esportazione allegati ($current/$total)';
  }

  @override
  String attachmentExportProgressDetail(int attachmentCount, int iconCount, int current, int total) {
    return 'Esportazione di $attachmentCount allegati + $iconCount icone ($current/$total)';
  }

  @override
  String get attachmentExportSuccess => 'Allegati esportati';

  @override
  String attachmentExportSavedTo(String path) {
    return 'Salvato in: $path';
  }

  @override
  String get attachmentImportConflictStrategy => 'In caso di conflitto';

  @override
  String get attachmentImportConflictSkip => 'Salta gli allegati esistenti';

  @override
  String get attachmentImportConflictOverwrite => 'Sovrascrivi gli allegati esistenti';

  @override
  String attachmentImportProgress(int current, int total) {
    return 'Importazione allegati ($current/$total)';
  }

  @override
  String attachmentImportResult(int imported, int skipped, int overwritten, int failed) {
    return 'Importati $imported, saltati $skipped, sovrascritti $overwritten, non riusciti $failed';
  }

  @override
  String get attachmentImportFailed => 'Importazione degli allegati non riuscita';

  @override
  String attachmentArchiveInfo(int count, String date) {
    return '$count allegati, esportati il $date';
  }

  @override
  String get attachmentStartImport => 'Avvia importazione';

  @override
  String get attachmentPreview => 'Anteprima allegati';

  @override
  String attachmentPreviewSubtitle(int count) {
    return '$count immagini in tutto';
  }

  @override
  String get attachmentPreviewEmpty => 'Nessun allegato';

  @override
  String get attachmentExportPreviewTitle => 'Anteprima esportazione';

  @override
  String get attachmentImportPreviewTitle => 'Anteprima importazione';

  @override
  String get shortcutsGuide => 'Scorciatoie';

  @override
  String get shortcutsGuideDesc => 'Accesso rapido a registrazione vocale, con fotocamera e altro';

  @override
  String get shortcutsIntroTitle => 'Registrazione rapida';

  @override
  String get shortcutsIntroDesc => 'Con le scorciatoie apri la registrazione vocale, con fotocamera e altre funzioni direttamente dalla schermata Home, senza aprire prima l’app.';

  @override
  String get availableShortcuts => 'Scorciatoie disponibili';

  @override
  String get shortcutVoice => 'Registrazione vocale';

  @override
  String get shortcutVoiceDesc => 'Registra le spese a voce';

  @override
  String get shortcutImage => 'Registrazione da immagine';

  @override
  String get shortcutImageDesc => 'Riconosci le spese dalle immagini della galleria';

  @override
  String get shortcutCamera => 'Registrazione con fotocamera';

  @override
  String get shortcutCameraDesc => 'Scatta una foto per riconoscere le spese';

  @override
  String get shortcutNewExpense => 'Spesa rapida';

  @override
  String get shortcutNewExpenseDesc => 'Apri direttamente l’inserimento di una spesa';

  @override
  String get shortcutNewIncome => 'Entrata rapida';

  @override
  String get shortcutNewIncomeDesc => 'Apri direttamente l’inserimento di un’entrata';

  @override
  String get shortcutNewTransfer => 'Trasferimento rapido';

  @override
  String get shortcutNewTransferDesc => 'Apri direttamente l’inserimento di un trasferimento';

  @override
  String get shortcutUrlCopied => 'URL copiato negli appunti';

  @override
  String get howToAddShortcut => 'Come aggiungere le scorciatoie';

  @override
  String get iosShortcutStep1 => 'Apri l’app Comandi';

  @override
  String get iosShortcutStep2 => 'Tocca + in alto a destra per creare un nuovo comando';

  @override
  String get iosShortcutStep3 => 'Aggiungi l’azione «Apri URL»';

  @override
  String get iosShortcutStep4 => 'Incolla l’URL copiato (es. beecount://voice)';

  @override
  String get iosShortcutStep5 => 'Salva e aggiungi alla schermata Home';

  @override
  String get androidShortcutStep1 => 'Scarica un’app per creare scorciatoie (es. Shortcut Maker)';

  @override
  String get androidShortcutStep2 => 'Scegli «URL Shortcut»';

  @override
  String get androidShortcutStep3 => 'Incolla l’URL copiato (es. beecount://voice)';

  @override
  String get androidShortcutStep4 => 'Imposta icona e nome, poi aggiungi alla schermata Home';

  @override
  String get shortcutsTip => 'Suggerimenti';

  @override
  String get shortcutsTipDesc => 'Le scorciatoie richiedono le funzioni AI. Assicurati che l’AI sia attiva e che la chiave API sia configurata.';

  @override
  String get shortcutOpenShortcutsApp => 'Apri l’app Comandi';

  @override
  String get shortcutAutoAdd => 'API di registrazione automatica';

  @override
  String get shortcutAutoAddDesc => 'Crea registrazioni in automatico tramite i parametri dell’URL. Ideale con Comandi e con gli strumenti di automazione.';

  @override
  String get shortcutAutoAddExample => 'URL di esempio:';

  @override
  String get shortcutAutoAddParams => 'Parametri supportati:';

  @override
  String get shortcutParamAmount => 'Importo (obbligatorio)';

  @override
  String get shortcutParamType => 'Tipo: expense / income / transfer';

  @override
  String get shortcutParamCategory => 'Nome della categoria (deve corrispondere a una esistente)';

  @override
  String get shortcutParamNote => 'Nota';

  @override
  String get shortcutParamAccount => 'Nome del conto (deve corrispondere a uno esistente)';

  @override
  String get shortcutParamTags => 'Tag (separati da virgola)';

  @override
  String get shortcutParamDate => 'Data (formato ISO, es. 2024-01-15)';

  @override
  String get quickActionImage => 'Registra da foto';

  @override
  String get quickActionCamera => 'Registra con fotocamera';

  @override
  String get quickActionVoice => 'Registra a voce';

  @override
  String get quickActionAiChat => 'Assistente AI';

  @override
  String get calendarTitle => 'Calendario';

  @override
  String get calendarToday => 'Oggi';

  @override
  String get calendarNoTransactions => 'Nessun movimento';

  @override
  String get calendarAddTransaction => 'Aggiungi un movimento in questo giorno';

  @override
  String get calendarAddTransactionTooltip => 'Aggiungi una registrazione nel giorno scelto';

  @override
  String get commonUncategorized => 'Senza categoria';

  @override
  String get commonSaved => 'Salvato';

  @override
  String get aiProviderManageTitle => 'Gestione fornitori';

  @override
  String get aiProviderManageSubtitle => 'Gestisci i fornitori di servizi AI';

  @override
  String get aiProviderAdd => 'Aggiungi fornitore';

  @override
  String get aiProviderBuiltIn => 'Integrato';

  @override
  String get aiProviderEmpty => 'Nessun fornitore configurato';

  @override
  String get aiProviderNoApiKey => 'Chiave API non configurata';

  @override
  String get aiProviderTapToEdit => 'Tocca per modificare';

  @override
  String get aiProviderDeleteTitle => 'Elimina fornitore';

  @override
  String aiProviderDeleteConfirm(String name) {
    return 'Eliminare il fornitore \"$name\"? Le funzioni che lo usano passeranno a quello predefinito.';
  }

  @override
  String get aiProviderDeleted => 'Fornitore eliminato';

  @override
  String get aiProviderEditTitle => 'Modifica fornitore';

  @override
  String get aiProviderAddTitle => 'Aggiungi fornitore';

  @override
  String get aiProviderBasicInfo => 'Informazioni di base';

  @override
  String get aiProviderName => 'Nome del fornitore';

  @override
  String get aiProviderNameHint => 'es. SiliconFlow, DeepSeek';

  @override
  String get aiProviderNameRequired => 'Inserisci il nome del fornitore';

  @override
  String get aiProviderBaseUrlRequired => 'Inserisci il Base URL';

  @override
  String get aiProviderModels => 'Configurazione dei modelli';

  @override
  String get aiProviderModelsHint => 'Le funzioni lasciate vuote non possono usare questo fornitore';

  @override
  String get aiCapabilityText => 'Testo';

  @override
  String get aiCapabilityVision => 'Visione';

  @override
  String get aiCapabilitySpeech => 'Voce';

  @override
  String get aiCapabilitySelectTitle => 'Associazione funzioni';

  @override
  String get aiCapabilitySelectSubtitle => 'Scegli il fornitore per ogni funzione AI';

  @override
  String get aiCapabilityTextChat => 'Chat testuale';

  @override
  String get aiCapabilityTextChatDesc => 'Per la chat AI e l’estrazione delle spese dal testo';

  @override
  String get aiCapabilityImageUnderstand => 'Comprensione immagini';

  @override
  String get aiCapabilityImageUnderstandDesc => 'Per riconoscere le spese dalle immagini';

  @override
  String get aiCapabilitySpeechToText => 'Da voce a testo';

  @override
  String get aiCapabilitySpeechToTextDesc => 'Per la registrazione vocale';

  @override
  String get aiProviderTestRun => 'Tocca per provare';

  @override
  String get aiProviderTestRunning => 'Prova in corso...';

  @override
  String get aiProviderTestSuccess => 'Prova superata';

  @override
  String get aiProviderTestFailed => 'Prova non riuscita';

  @override
  String get aiProviderTestAll => 'Prova tutto';

  @override
  String get aiProviderTestAllRetry => 'Riprova';

  @override
  String get aiModelInputHelper => 'Lascia vuoto per usare il modello predefinito';

  @override
  String get syncPreviewTitle => 'Anteprima sincronizzazione';

  @override
  String get syncPreviewSelectAll => 'Seleziona tutto';

  @override
  String get syncPreviewDeselectAll => 'Deseleziona tutto';

  @override
  String get syncPreviewAdded => 'Aggiunti';

  @override
  String get syncPreviewModified => 'Modificati';

  @override
  String get syncPreviewDeleted => 'Eliminati';

  @override
  String syncPreviewAddedCount(int count) {
    return '$count aggiunti';
  }

  @override
  String syncPreviewModifiedCount(int count) {
    return '$count modificati';
  }

  @override
  String syncPreviewDeletedCount(int count) {
    return '$count eliminati';
  }

  @override
  String syncPreviewApply(int count) {
    return 'Applica $count elementi';
  }

  @override
  String get syncPreviewEmpty => 'I dati nel cloud coincidono con quelli locali, non serve sincronizzare';

  @override
  String get syncPreviewOldFormat => 'Formato cloud vecchio, serve una sostituzione completa';

  @override
  String get syncPreviewOldFormatMessage => 'I dati nel cloud non contengono gli ID di sincronizzazione. I dati locali verranno cancellati e reimportati dal cloud.';

  @override
  String syncPreviewApplied(int count) {
    return 'Applicate $count modifiche';
  }

  @override
  String get cloudSyncGuideTitle => 'Guida alla sincronizzazione cloud';

  @override
  String get cloudSyncGuideGotIt => 'Ho capito';

  @override
  String get cloudSyncGuideHowItWorks => 'Come funziona';

  @override
  String get cloudSyncGuideHowItem1 => 'Carica: impacchetta tutti i dati del registro attuale e li carica nel cloud, sostituendo quelli vecchi';

  @override
  String get cloudSyncGuideHowItem2 => 'Scarica: prende i dati dal cloud e li confronta uno per uno con quelli locali; scegli tu quali modifiche applicare';

  @override
  String get cloudSyncGuideHowItem3 => 'Il cloud conserva solo l’ultima copia caricata, senza cronologia delle versioni';

  @override
  String get cloudSyncGuideCorrect => 'Uso corretto';

  @override
  String get cloudSyncGuideCorrectItem1 => 'Modifica su un dispositivo alla volta e carica quando hai finito';

  @override
  String get cloudSyncGuideCorrectItem2 => 'Sul nuovo dispositivo scarica prima di iniziare a modificare';

  @override
  String get cloudSyncGuideCorrectItem3 => 'Controlla bene l’anteprima prima di applicare le modifiche';

  @override
  String get cloudSyncGuideCorrectItem4 => 'Segui lo schema: modifica → carica → cambia dispositivo → scarica → modifica';

  @override
  String get cloudSyncGuideWrong => 'Cosa evitare';

  @override
  String get cloudSyncGuideWrongItem1 => 'Modificare lo stesso registro su due dispositivi insieme: l’ultimo caricamento sovrascrive il precedente';

  @override
  String get cloudSyncGuideWrongItem2 => 'Scaricare subito dopo aver caricato: i servizi cloud possono avere un ritardo da qualche secondo a qualche minuto, aspetta un momento';

  @override
  String get cloudSyncGuideWrongItem3 => 'Restare a lungo senza sincronizzare e poi scaricare molte modifiche insieme: è facile perdere differenze importanti';

  @override
  String get cloudSyncGuideLimitations => 'Limiti noti';

  @override
  String get cloudSyncGuideLimitItem1 => 'Non in tempo reale: devi toccare tu carica e scarica';

  @override
  String get cloudSyncGuideLimitItem2 => 'Nessuna unione dei conflitti: le modifiche dei due lati non vengono unite, vince l’ultimo caricamento';

  @override
  String get cloudSyncGuideLimitItem3 => 'Ritardo del servizio cloud: i file caricati possono servire da qualche secondo a qualche minuto prima che gli altri dispositivi li leggano, a seconda del fornitore';

  @override
  String get cloudSyncGuideLimitItem4 => 'Allegati esclusi: le immagini allegate ai movimenti non vengono sincronizzate, esportale a parte da Gestione dati';

  @override
  String get mineMultiDeviceSyncTitle => 'Sincronizzazione tra dispositivi';

  @override
  String get mineMultiDeviceSyncSubtitle => 'Controlla le modifiche nel cloud quando apri la pagina';

  @override
  String get appLockTitle => 'Blocco app';

  @override
  String get appLockDesc => 'PIN e biometria per proteggere la privacy';

  @override
  String get appLockEnable => 'Attiva il blocco app';

  @override
  String get appLockEnableDesc => 'Chiedi l’autenticazione all’avvio e al ritorno nell’app';

  @override
  String get appLockSetPin => 'Imposta PIN';

  @override
  String get appLockChangePin => 'Cambia PIN';

  @override
  String get appLockVerifyPin => 'Verifica PIN';

  @override
  String get appLockVerifyCurrentPin => 'Inserisci il PIN attuale';

  @override
  String get appLockSetNewPin => 'Imposta un nuovo PIN';

  @override
  String get appLockConfirmPin => 'Conferma PIN';

  @override
  String get appLockEnterPin => 'Inserisci PIN';

  @override
  String get appLockPinSetSuccess => 'PIN impostato';

  @override
  String get appLockDisabled => 'Blocco app disattivato';

  @override
  String get appLockBiometric => 'Sblocco biometrico';

  @override
  String get appLockBiometricDesc => 'Usa Face ID o l’impronta digitale per sbloccare';

  @override
  String get appLockBiometricReason => 'Verifica la tua identità per sbloccare BeeCount';

  @override
  String get appLockTimeout => 'Blocco automatico dopo';

  @override
  String get appLockTimeoutImmediate => 'Subito';

  @override
  String get appLockTimeout1Min => 'Dopo 1 minuto';

  @override
  String get appLockTimeout5Min => 'Dopo 5 minuti';

  @override
  String get appLockTimeout15Min => 'Dopo 15 minuti';

  @override
  String get creditCardSettings => 'Impostazioni carta di credito';

  @override
  String get accountTabValuation => 'Valutazione';

  @override
  String get creditCardDaysRequired => 'Scegli il giorno dell’estratto conto e quello di scadenza';

  @override
  String get creditLimit => 'Limite di credito';

  @override
  String get creditLimitHint => 'Inserisci il limite di credito';

  @override
  String get billingDay => 'Giorno dell’estratto conto';

  @override
  String get paymentDueDay => 'Giorno di scadenza';

  @override
  String get creditUsed => 'Usato';

  @override
  String get creditAvailable => 'Disponibile stimato';

  @override
  String get creditCardOwed => 'Debito attuale';

  @override
  String dayOfMonth(int day) {
    return 'Il $day di ogni mese';
  }

  @override
  String get creditCardReminderTitle => 'Promemoria pagamento';

  @override
  String get creditCardReminderDesc => 'Avvisa prima della scadenza del pagamento';

  @override
  String creditCardReminderDaysBefore(int days) {
    return '$days giorni prima';
  }

  @override
  String get creditCardInitialBalanceHint => 'Debito attuale (numero negativo)';

  @override
  String get selectDay => 'Scegli il giorno';

  @override
  String get accountBankName => 'Banca';

  @override
  String get accountBankNameHint => 'es. Intesa Sanpaolo';

  @override
  String get accountCardLastFour => 'Ultime 4 cifre';

  @override
  String get accountCardLastFourHint => 'es. 1234';

  @override
  String get accountNote => 'Nota';

  @override
  String get accountNoteHint => 'Aggiungi una nota';

  @override
  String get accountMetaInfo => 'Informazioni sul conto';

  @override
  String get accountBalanceTrend => 'Andamento del saldo';

  @override
  String get accountCategoryBreakdown => 'Ripartizione per categoria';

  @override
  String get accountCategoryExpense => 'Spese';

  @override
  String get accountCategoryIncome => 'Entrate';

  @override
  String get accountNoMoreData => 'Nessun altro dato';

  @override
  String get totalAssets => 'Patrimonio totale';

  @override
  String get totalLiabilities => 'Passività totali';

  @override
  String get assetAccounts => 'Conti di patrimonio';

  @override
  String get liabilityAccounts => 'Conti di passività';

  @override
  String get assetComposition => 'Composizione del patrimonio';

  @override
  String get accountTypeInvestment => 'Investimento';

  @override
  String get accountTypeLoan => 'Prestito';

  @override
  String get accountTypeReceivable => 'Credito';

  @override
  String get accountTypeRealEstate => 'Immobile';

  @override
  String get accountTypeVehicle => 'Veicolo';

  @override
  String get accountTypeInsurance => 'Assicurazione';

  @override
  String get accountTypeSocialFund => 'Fondo previdenziale';

  @override
  String get valuationCurrentValue => 'Valutazione attuale';

  @override
  String get valuationCurrentDebt => 'Debito attuale';

  @override
  String get valuationUpdateValue => 'Aggiorna valutazione';

  @override
  String get valuationUpdateDebt => 'Aggiorna debito';

  @override
  String valuationLastUpdated(String date) {
    return 'Ultimo aggiornamento: $date';
  }

  @override
  String get valuationAccountHint => 'Inserisci la valutazione attuale';

  @override
  String get valuationDebtHint => 'Inserisci l’importo del debito attuale';

  @override
  String get accountGroupTradable => 'Conti di uso quotidiano';

  @override
  String get accountGroupValuation => 'Patrimonio/passività';

  @override
  String creditCardBillingInfo(int billingDay, int paymentDueDay) {
    return 'Estratto conto il $billingDay · Scadenza il $paymentDueDay';
  }

  @override
  String creditCardDaysUntilPayment(int days) {
    return '$days giorni alla scadenza del pagamento';
  }

  @override
  String get creditCardPaymentDueToday => 'Pagamento in scadenza oggi';

  @override
  String get creditCardQuickRepay => 'Registra rimborso';

  @override
  String get budgetManagement => 'Budget';

  @override
  String get budgetManagementDesc => 'Imposta un budget mensile e tieni sotto controllo le spese';

  @override
  String get budgetSetupHint => 'Imposta un budget per controllare le spese del mese';

  @override
  String get budgetSetupAction => 'Imposta';

  @override
  String cloudSyncPushConflicts(int count) {
    return 'Il cloud ha mantenuto la sua versione per $count modifiche in conflitto.';
  }

  @override
  String cloudSyncPushUnconfirmed(int count) {
    return '$count modifiche non sono state confermate e restano in coda.';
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
  String get syncHealthTitle => 'Stato della sincronizzazione';

  @override
  String get cloudSyncHelpTitle => 'Come funziona la sincronizzazione · Perché a volte si blocca';

  @override
  String get cloudSyncHelpModesTitle => 'Tre modi di sincronizzare';

  @override
  String get cloudSyncHelpModesBody => '• Incrementale (automatica, di tutti i giorni): dopo che aggiungi o modifichi una registrazione, viene caricata/scaricata in automatico solo quella modifica; è veloce e non devi fare nulla. È quella sempre attiva.\n• Caricamento completo: la prima volta che attivi la sincronizzazione cloud, o quando nel cloud non ci sono ancora dati per questo registro, tutti i dati locali vengono inviati al cloud in una volta.\n• Scaricamento completo: su un nuovo dispositivo, dopo una reinstallazione o quando i dati locali sono vuoti, tutti i dati vengono scaricati dal cloud.';

  @override
  String get cloudSyncHelpWhenFullTitle => 'Quando avviene una sincronizzazione completa?';

  @override
  String get cloudSyncHelpWhenFullBody => 'Una sincronizzazione completa parte da sola solo quando uno dei due lati è vuoto (prima attivazione della sincronizzazione cloud / nuovo dispositivo / reinstallazione / dopo aver cancellato i dati locali o nel cloud). Finché entrambi i lati hanno dati, la sincronizzazione resta incrementale e non ricomincia mai da sola. Per forzare una nuova sincronizzazione completa, devi prima cancellare i dati sul lato corrispondente.';

  @override
  String get cloudSyncHelpStuckTitle => 'Perché a volte la sincronizzazione si blocca';

  @override
  String get cloudSyncHelpStuckBody => '• Caricamento/scaricamento completo NON riprende da dove si era fermato: se la rete cade o l’app viene chiusa in background, ricomincia da capo. Con molti dati usa una rete stabile (meglio il Wi-Fi) e lascia finire senza cambiare app.\n• La sincronizzazione incrementale riprende senza problemi e nell’uso quotidiano non ne risente.';

  @override
  String get cloudSyncHelpTroubleshootTitle => 'Risoluzione dei problemi';

  @override
  String get cloudSyncHelpTroubleshootBody => '• Per prima cosa trascina verso il basso questa pagina per avviare un controllo approfondito e confrontare dati locali e cloud.\n• Ancora bloccata? Apri il Centro log per vedere i log di sincronizzazione (con i motivi degli errori) da allegare a una segnalazione.';

  @override
  String get cloudSyncHelpOpenLogCenter => 'Apri il Centro log';

  @override
  String syncHealthCheckFailed(String msg) {
    return 'Controllo non riuscito: $msg';
  }

  @override
  String get syncHealthHasDiff => 'Trovate differenze; sincronizzate in automatico';

  @override
  String get syncHealthInSync => 'I dati locali coincidono con il cloud';

  @override
  String get syncHealthGroupCurrentLedger => 'Registro attuale';

  @override
  String get syncHealthGroupAll => 'Tutti i registri';

  @override
  String get syncHealthRowTx => 'Movimenti';

  @override
  String get syncHealthRowAttachment => 'Allegati';

  @override
  String get syncHealthRowCategoryIcon => 'Icone delle categorie';

  @override
  String get syncHealthRowBudget => 'Budget';

  @override
  String get syncHealthRowAccount => 'Conti';

  @override
  String get syncHealthRowCategory => 'Categorie';

  @override
  String get syncHealthRowTag => 'Tag';

  @override
  String get syncHealthRowUnpushed => 'Invii in attesa';

  @override
  String syncHealthRecentConflicts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Negli ultimi 7 giorni il cloud non ha potuto accettare $count modifiche locali per conflitti di versione.',
      one: 'Negli ultimi 7 giorni il cloud non ha potuto accettare 1 modifica locale per un conflitto di versione.',
    );
    return '$_temp0';
  }

  @override
  String syncHealthValue(int local, int remote) {
    return 'Locale $local · Cloud $remote';
  }

  @override
  String syncHealthValueRemoteMissing(int local) {
    return 'Locale $local · Cloud —';
  }

  @override
  String get twofaChallengeTitle => 'Autenticazione a due fattori';

  @override
  String get twofaMethodTotp => 'Codice';

  @override
  String get twofaMethodRecovery => 'Codice di recupero';

  @override
  String get twofaTotpHint => 'Inserisci il codice di 6 cifre dell’app di autenticazione (Google Authenticator / 1Password / Authy / ecc.).';

  @override
  String get twofaRecoveryHint => 'Inserisci un codice di recupero salvato quando hai attivato la 2FA (es. abcd-efgh). Ogni codice vale una sola volta.';

  @override
  String get twofaTotpInputPlaceholder => 'Codice di 6 cifre';

  @override
  String get twofaRecoveryInputPlaceholder => 'Codice di recupero';

  @override
  String twofaCountdown(String time) {
    return 'Tempo rimasto $time';
  }

  @override
  String get twofaVerifyButton => 'Verifica';

  @override
  String get twofaStatusTitle => 'Autenticazione a due fattori';

  @override
  String get twofaStatusEnabled => 'Attiva ✓';

  @override
  String get twofaStatusDisabled => 'Non attiva';

  @override
  String twofaStatusEnabledAt(String date) {
    return 'Attivata il $date';
  }

  @override
  String get twofaStatusManageHint => 'Si gestisce dall’app web (attiva / disattiva / rigenera i codici di recupero)';

  @override
  String get twofaStatusOpenWeb => 'Attiva dall’app web →';

  @override
  String get sharedRoleOwner => 'Proprietario';

  @override
  String get sharedRoleEditor => 'Editor';

  @override
  String get sharedRoleViewer => 'Lettore';

  @override
  String get commonCopied => 'Copiato';

  @override
  String get commonRemove => 'Rimuovi';

  @override
  String get sharedJoinPageTitle => 'Entra in un registro condiviso';

  @override
  String get sharedJoinPageSubtitle => 'Inserisci un codice di invito o tocca un link condiviso';

  @override
  String get sharedJoinEnterCode => 'Inserisci il codice di invito';

  @override
  String get sharedJoinEnterCodeHint => '6 lettere maiuscole / cifre. Puoi anche toccare un link di condivisione per saltare questo passaggio.';

  @override
  String get sharedJoinPreviewButton => 'Verifica codice';

  @override
  String get sharedJoinAcceptButton => 'Entra';

  @override
  String sharedJoinInvitedBy(String name) {
    return '$name ti ha invitato a entrare';
  }

  @override
  String sharedJoinRoleLine(String role) {
    return 'Ruolo: $role';
  }

  @override
  String sharedJoinExpiresInMinutes(int n) {
    return 'Scade tra $n min';
  }

  @override
  String sharedJoinExpiresInHours(int n) {
    return 'Scade tra $n h';
  }

  @override
  String sharedJoinExpiresInDays(int n) {
    return 'Scade tra $n g';
  }

  @override
  String sharedJoinSuccess(String name) {
    return 'Sei entrato in \"$name\"';
  }

  @override
  String get sharedJoinCodeFormatError => 'Il codice di invito deve avere 6 lettere/cifre.';

  @override
  String get sharedJoinInvalidOrExpired => 'Il codice di invito non è valido o è scaduto. Chiedine uno nuovo a chi ti ha invitato.';

  @override
  String get sharedJoinAlreadyMember => 'Sei già membro di questo registro.';

  @override
  String get sharedJoinMemberLimit => 'Questo registro ha raggiunto il limite di membri. Chiedi al proprietario.';

  @override
  String get sharedInvitePageTitle => 'Invita un nuovo membro';

  @override
  String get sharedInviteFormRole => 'Ruolo';

  @override
  String get sharedInviteFormExpiry => 'Valido per';

  @override
  String sharedInviteExpiryHours(int n) {
    return '$n h';
  }

  @override
  String sharedInviteExpiryDays(int n) {
    return '$n giorni';
  }

  @override
  String get sharedInviteGenerate => 'Genera codice di invito';

  @override
  String get sharedInviteGenerateAnother => 'Genera un altro codice';

  @override
  String get sharedInviteCopyCode => 'Copia codice';

  @override
  String get sharedInviteCopyLink => 'Copia link';

  @override
  String get sharedInviteShareLink => 'Condividi link';

  @override
  String sharedInviteExpiresAt(String dt) {
    return 'Scade il $dt';
  }

  @override
  String get sharedInviteWarning => '⚠️ Non pubblicare i codici di invito in gruppi pubblici o sui social. Chiunque abbia il codice può entrare. Se trapela, revocalo e generane un altro da Membri.';

  @override
  String get sharedInviteInstruction => 'Invia il codice o il link breve all’altra persona. Dopo aver installato BeeCount, potrà toccare il link o inserire il codice da \"Io → Entra in un registro condiviso\".';

  @override
  String sharedInviteShareText(String ledger, String code, String url) {
    return 'Ti invito nel registro condiviso di BeeCount \"$ledger\".\n\nCodice: $code\nLink: $url\n\nTocca il link, oppure apri BeeCount → Io → Entra in un registro condiviso e inserisci questo codice.';
  }

  @override
  String get sharedMembersPageTitle => 'Membri';

  @override
  String get sharedMembersYou => 'tu';

  @override
  String get sharedMembersInviteCta => 'Invita un nuovo membro';

  @override
  String get sharedMembersLeaveCta => 'Esci dal registro';

  @override
  String get sharedMembersLeaveTitle => 'Esci dal registro';

  @override
  String sharedMembersLeaveConfirm(String name) {
    return 'Dopo essere uscito da \"$name\" non potrai più vederne i movimenti. Continuare?';
  }

  @override
  String get sharedMembersLeaveDone => 'Sei uscito dal registro';

  @override
  String get sharedMembersRemoveTitle => 'Rimuovi membro';

  @override
  String get sharedMembersRemoveCta => 'Rimuovi questo membro';

  @override
  String sharedMembersRemoveConfirm(String name) {
    return 'Rimuovere $name? Perderà subito l’accesso a questo registro.';
  }

  @override
  String get sharedMembersRemoved => 'Membro rimosso';

  @override
  String get sharedMembersTransferTitle => 'Trasferisci la proprietà';

  @override
  String get sharedMembersTransferTo => 'Trasferisci a questo membro';

  @override
  String sharedMembersTransferConfirm(String name) {
    return 'Trasferire la proprietà a $name? Diventerai editor e non potrai più invitare, rinominare o eliminare il registro.';
  }

  @override
  String get sharedMembersTransferConfirmCta => 'Trasferisci';

  @override
  String get sharedMembersTransferDone => 'Proprietà trasferita';

  @override
  String sharedTxRecordedBy(String name) {
    return 'registrato da $name';
  }

  @override
  String sharedTxCreatedBy(String name) {
    return 'Creato da $name';
  }

  @override
  String sharedTxEditedBy(String name) {
    return 'Modificato l’ultima volta da $name';
  }

  @override
  String sharedTxCreatedAndEditedBy(String name) {
    return 'Creato e modificato da $name';
  }

  @override
  String get sharedRequiresCloudSync => 'Attiva prima la sincronizzazione cloud';

  @override
  String get sharedMembersStatsTitle => 'Saldi dei membri';

  @override
  String get sharedMembersStatsEmpty => 'Ancora nessun movimento';

  @override
  String get sharedMembersStatsLoading => 'Caricamento…';

  @override
  String get sharedMembersStatsIncome => 'Entrate';

  @override
  String get sharedMembersStatsExpense => 'Spese';

  @override
  String sharedMembersStatsTxCount(int count) {
    return '$count mov.';
  }

  @override
  String get maintenanceOrphanCleanupTitle => 'Pulizia dati';

  @override
  String get maintenanceOrphanCleanupSubtitle => 'Trova e pulisci i dati orfani locali';

  @override
  String get maintenanceOrphanRescan => 'Ripeti la scansione';

  @override
  String get maintenanceOrphanEmpty => 'I dati locali sono puliti, nessun dato orfano trovato';

  @override
  String get maintenanceOrphanGroupDb => 'Orfani nel database';

  @override
  String get maintenanceOrphanGroupFile => 'File orfani';

  @override
  String get maintenanceOrphanGroupSync => 'Orfani nello stato di sincronizzazione';

  @override
  String maintenanceOrphanSummary(int count) {
    return 'Trovati $count problemi';
  }

  @override
  String maintenanceOrphanSummarySize(String size) {
    return 'Spazio recuperabile ~ $size';
  }

  @override
  String get maintenanceOrphanSelectAll => 'Seleziona tutto';

  @override
  String get maintenanceOrphanDeselectAll => 'Deseleziona tutto';

  @override
  String get maintenanceOrphanDeleteOne => 'Elimina questo';

  @override
  String maintenanceOrphanSelectedHint(int count) {
    return '$count selezionati';
  }

  @override
  String get maintenanceOrphanCleanSelected => 'Pulisci i selezionati';

  @override
  String get maintenanceOrphanConfirmTitle => 'Conferma pulizia';

  @override
  String maintenanceOrphanConfirmDeleteOne(String title) {
    return 'Eliminare \"$title\"? L’operazione non si può annullare.';
  }

  @override
  String maintenanceOrphanConfirmDeleteBatch(int count) {
    return 'Eliminare i $count elementi selezionati? L’operazione non si può annullare.';
  }

  @override
  String maintenanceOrphanCleanSuccess(int count) {
    return 'Puliti $count elementi';
  }

  @override
  String maintenanceOrphanCleanPartial(int ok, int fail) {
    return 'Puliti $ok elementi, $fail non riusciti';
  }

  @override
  String get syncProgressTitle => 'Sincronizzazione in corso';

  @override
  String syncProgressCount(int applied, int total) {
    return '$applied / $total';
  }

  @override
  String get exchangeRatePageTitle => 'Tassi di cambio';

  @override
  String get exchangeRateEntrySubtitle => 'Tassi scaricati in automatico, modificabili a mano';

  @override
  String get baseCurrencyLabel => 'Valuta principale';

  @override
  String get rateSourceAuto => 'Automatico';

  @override
  String get rateSourceManual => 'Manuale';

  @override
  String rateUpdatedAt(String date) {
    return 'Aggiornato il $date';
  }

  @override
  String get rateNotFetched => 'Non recuperato';

  @override
  String get rateTapToSet => 'Tocca per impostarlo a mano';

  @override
  String get rateEditTitle => 'Modifica tasso';

  @override
  String rateInverseHint(String base, String rate, String quote) {
    return 'Inverso: 1 $base ≈ $rate $quote';
  }

  @override
  String get rateResetToAuto => 'Torna ad automatico';

  @override
  String get rateRefreshSuccess => 'Tassi aggiornati';

  @override
  String get rateRefreshFailed => 'Recupero non riuscito, puoi impostare i tassi a mano';

  @override
  String get ratesEmptyHint => 'I tassi compaiono qui quando i tuoi conti usano valute diverse';

  @override
  String get rateDisclaimer => 'Fonte: dati aperti sui tassi di cambio, aggiornati ogni giorno. La conversione è solo indicativa e può differire dai tassi bancari.';

  @override
  String convertedNetWorth(String currency) {
    return 'Patrimonio netto (in $currency)';
  }

  @override
  String convertedFootnote(String date) {
    return 'Convertito ai tassi del $date, tocca per gestire';
  }

  @override
  String convertedPartialWarning(String currencies) {
    return '$currencies non convertite, tocca per impostare i tassi';
  }

  @override
  String get unconvertedBadge => 'Non convertito';

  @override
  String get commonDetail => 'Dettaglio';

  @override
  String get conversionDetailTitle => 'Dettagli della conversione';

  @override
  String get assetConversionToggle => 'Converti nella valuta principale';

  @override
  String rateManualApplied(int count) {
    return 'Applicati $count tassi manuali';
  }

  @override
  String get netWorthTrendTitle => 'Andamento del patrimonio netto';

  @override
  String get netWorthTrend3M => '3M';

  @override
  String get netWorthTrend6M => '6M';

  @override
  String get netWorthTrend12M => '12M';

  @override
  String get netWorthTrendAll => 'Tutto';

  @override
  String get netWorthTrendLineNet => 'Patrimonio netto';

  @override
  String get netWorthTrendLineAssets => 'Patrimonio totale';

  @override
  String get netWorthTrendLineLiabilities => 'Passività totali';

  @override
  String get netWorthTrendMultiCurrencyNote => 'Convertito nella valuta di base ai tassi attuali. I conti senza tasso sono esclusi.';

  @override
  String get txFlagExcludeFromStats => 'Escludi da entrate/spese';

  @override
  String get txFlagExcludeFromBudget => 'Escludi dal budget';

  @override
  String get txFlagMoreOptions => 'Altre opzioni';

  @override
  String get txFlagDialogTitle => 'Opzioni del movimento';

  @override
  String get txFlagExcludeFromStatsHint => 'Escluso dalle statistiche, conta comunque nel saldo';

  @override
  String get txFlagExcludeFromBudgetHint => 'Non conta nel tuo budget';

  @override
  String get txFlagExcludedTag => 'Escluso';

  @override
  String get txFlagBudgetExcludedTag => 'Fuori budget';

  @override
  String get txCurrencyLabel => 'Valuta';

  @override
  String get txRateLabel => 'Tasso';

  @override
  String get transactionDoubleTapHint => 'Doppio tocco';

  @override
  String get transactionSavedNextCategory => 'Salvato. Scegli un’altra categoria.';

  @override
  String txConvertedPreview(Object amount, Object currency) {
    return '≈ $amount $currency';
  }

  @override
  String get txRateMissingHint => 'Inserisci il tasso di questo movimento prima di salvare';

  @override
  String get txCrossCurrencyTransferBlocked => 'I trasferimenti tra valute diverse non sono ancora supportati. Registra due movimenti o usa conti nella stessa valuta.';

  @override
  String get ledgerBaseCurrencyLabel => 'Valuta principale';

  @override
  String statsConvertedFootnote(Object currency) {
    return 'Include valute estere, convertite in $currency ai tassi del momento della registrazione';
  }

  @override
  String get ledgerCurrencyChangeRecalcHint => 'Cambiando la valuta di base tutto lo storico verrà riconvertito ai tassi attuali';

  @override
  String get recalcForeignTxBanner => 'In questo registro ci sono movimenti in valuta estera non convertiti';

  @override
  String get recalcForeignTxAction => 'Riconverti ai tassi attuali';

  @override
  String recalcForeignTxDone(int count) {
    return 'Riconvertiti $count movimenti in valuta estera';
  }

  @override
  String get txCurrencyPickerTitle => 'Scegli la valuta';

  @override
  String recalcSyncCountHint(int count) {
    return '$count movimenti verranno riconvertiti e sincronizzati';
  }

  @override
  String get exportCsvHeaderCurrency => 'Valuta';

  @override
  String get importFieldCurrency => 'Valuta';

  @override
  String get currencyMOP => 'Pataca di Macao';

  @override
  String get currencyMNT => 'Tugrik mongolo';

  @override
  String get currencyKPW => 'Won nordcoreano';

  @override
  String get currencyKHR => 'Riel cambogiano';

  @override
  String get currencyLAK => 'Kip laotiano';

  @override
  String get currencyBND => 'Dollaro del Brunei';

  @override
  String get currencyNPR => 'Rupia nepalese';

  @override
  String get currencyBTN => 'Ngultrum del Bhutan';

  @override
  String get currencyMVR => 'Rufiyaa delle Maldive';

  @override
  String get currencyAFN => 'Afghani afghano';

  @override
  String get currencyUZS => 'Som uzbeko';

  @override
  String get currencyTJS => 'Somoni tagiko';

  @override
  String get currencyTMT => 'Manat turkmeno';

  @override
  String get currencyKGS => 'Som kirghiso';

  @override
  String get currencyQAR => 'Riyal del Qatar';

  @override
  String get currencyKWD => 'Dinaro kuwaitiano';

  @override
  String get currencyBHD => 'Dinaro del Bahrein';

  @override
  String get currencyOMR => 'Rial omanita';

  @override
  String get currencyJOD => 'Dinaro giordano';

  @override
  String get currencyLBP => 'Lira libanese';

  @override
  String get currencyIQD => 'Dinaro iracheno';

  @override
  String get currencyIRR => 'Rial iraniano';

  @override
  String get currencyYER => 'Rial yemenita';

  @override
  String get currencySYP => 'Lira siriana';

  @override
  String get currencyGEL => 'Lari georgiano';

  @override
  String get currencyAMD => 'Dram armeno';

  @override
  String get currencyAZN => 'Manat azero';

  @override
  String get currencyRON => 'Leu rumeno';

  @override
  String get currencyBGN => 'Lev bulgaro';

  @override
  String get currencyRSD => 'Dinaro serbo';

  @override
  String get currencyISK => 'Corona islandese';

  @override
  String get currencyMDL => 'Leu moldavo';

  @override
  String get currencyALL => 'Lek albanese';

  @override
  String get currencyMKD => 'Denar macedone';

  @override
  String get currencyBAM => 'Marco convertibile bosniaco';

  @override
  String get currencyGIP => 'Sterlina di Gibilterra';

  @override
  String get currencyGTQ => 'Quetzal guatemalteco';

  @override
  String get currencyHNL => 'Lempira honduregna';

  @override
  String get currencyNIO => 'Córdoba nicaraguense';

  @override
  String get currencyCRC => 'Colón costaricano';

  @override
  String get currencyPAB => 'Balboa panamense';

  @override
  String get currencyDOP => 'Peso dominicano';

  @override
  String get currencyCUP => 'Peso cubano';

  @override
  String get currencyJMD => 'Dollaro giamaicano';

  @override
  String get currencyTTD => 'Dollaro di Trinidad e Tobago';

  @override
  String get currencyBSD => 'Dollaro delle Bahamas';

  @override
  String get currencyBBD => 'Dollaro di Barbados';

  @override
  String get currencyBZD => 'Dollaro del Belize';

  @override
  String get currencyHTG => 'Gourde haitiano';

  @override
  String get currencyXCD => 'Dollaro dei Caraibi orientali';

  @override
  String get currencyKYD => 'Dollaro delle Isole Cayman';

  @override
  String get currencyAWG => 'Fiorino di Aruba';

  @override
  String get currencyANG => 'Fiorino delle Antille olandesi';

  @override
  String get currencyBMD => 'Dollaro delle Bermuda';

  @override
  String get currencyUYU => 'Peso uruguaiano';

  @override
  String get currencyPYG => 'Guaraní paraguaiano';

  @override
  String get currencyBOB => 'Boliviano';

  @override
  String get currencyVES => 'Bolívar venezuelano';

  @override
  String get currencyGYD => 'Dollaro della Guyana';

  @override
  String get currencySRD => 'Dollaro del Suriname';

  @override
  String get currencyFJD => 'Dollaro delle Figi';

  @override
  String get currencyPGK => 'Kina della Papua Nuova Guinea';

  @override
  String get currencySBD => 'Dollaro delle Isole Salomone';

  @override
  String get currencyTOP => 'Paʻanga tongano';

  @override
  String get currencyVUV => 'Vatu di Vanuatu';

  @override
  String get currencyWST => 'Tala samoano';

  @override
  String get currencyXPF => 'Franco CFP';

  @override
  String get currencyKES => 'Scellino keniota';

  @override
  String get currencyGHS => 'Cedi ghanese';

  @override
  String get currencyMAD => 'Dirham marocchino';

  @override
  String get currencyDZD => 'Dinaro algerino';

  @override
  String get currencyTND => 'Dinaro tunisino';

  @override
  String get currencyLYD => 'Dinaro libico';

  @override
  String get currencyETB => 'Birr etiope';

  @override
  String get currencyUGX => 'Scellino ugandese';

  @override
  String get currencyTZS => 'Scellino tanzaniano';

  @override
  String get currencyRWF => 'Franco ruandese';

  @override
  String get currencyXAF => 'Franco CFA dell’Africa centrale';

  @override
  String get currencyXOF => 'Franco CFA dell’Africa occidentale';

  @override
  String get currencyMUR => 'Rupia mauriziana';

  @override
  String get currencyBWP => 'Pula del Botswana';

  @override
  String get currencyNAD => 'Dollaro namibiano';

  @override
  String get currencyZMW => 'Kwacha zambiano';

  @override
  String get currencyMWK => 'Kwacha malawiano';

  @override
  String get currencyMZN => 'Metical mozambicano';

  @override
  String get currencyAOA => 'Kwanza angolano';

  @override
  String get currencyCDF => 'Franco congolese';

  @override
  String get currencyGMD => 'Dalasi gambiano';

  @override
  String get currencyGNF => 'Franco guineano';

  @override
  String get currencyLRD => 'Dollaro liberiano';

  @override
  String get currencySLE => 'Leone della Sierra Leone';

  @override
  String get currencySDG => 'Sterlina sudanese';

  @override
  String get currencySSP => 'Sterlina sudsudanese';

  @override
  String get currencySOS => 'Scellino somalo';

  @override
  String get currencyDJF => 'Franco gibutiano';

  @override
  String get currencyERN => 'Nakfa eritreo';

  @override
  String get currencyBIF => 'Franco burundese';

  @override
  String get currencyCVE => 'Escudo capoverdiano';

  @override
  String get currencySTN => 'Dobra di São Tomé e Príncipe';

  @override
  String get currencySCR => 'Rupia delle Seychelles';

  @override
  String get currencyKMF => 'Franco comoriano';

  @override
  String get currencyLSL => 'Loti del Lesotho';

  @override
  String get currencySZL => 'Lilangeni dello Swaziland';

  @override
  String get currencyMGA => 'Ariary malgascio';

  @override
  String get currencyMRU => 'Ouguiya mauritana';

  @override
  String get agentAssistantSettingsTitle => 'Assistente AI';

  @override
  String get agentAssistantSettingsSubtitle => 'Gestisci come l’assistente usa i dati e gli strumenti locali.';

  @override
  String get agentAssistantPermissionsEntry => 'Permessi';

  @override
  String get agentAssistantPermissionsEntryDescription => 'Scegli quando gli strumenti che modificano i dati richiedono la tua approvazione.';

  @override
  String get agentAssistantMemoryEntry => 'Memoria locale';

  @override
  String get agentAssistantMemoryEntryDescription => 'Visualizza e rimuovi i ricordi salvati solo su questo dispositivo.';

  @override
  String get agentAssistantActivityEntry => 'Attività recenti';

  @override
  String get agentAssistantActivityEntryDescription => 'Rivedi le chiamate agli strumenti locali e il loro esito.';

  @override
  String get agentExecutionDepthEntry => 'Profondità di esecuzione';

  @override
  String get agentExecutionDepthEntryDescription => 'Limiti più alti permettono più passaggi ma possono richiedere più tempo.';

  @override
  String agentExecutionDepthSelected(int turns) {
    return 'Fino a $turns turni del modello';
  }

  @override
  String get agentExecutionDepthChooseTitle => 'Profondità di esecuzione';

  @override
  String get agentExecutionDepthQuick => 'Rapida';

  @override
  String get agentExecutionDepthStandard => 'Standard';

  @override
  String get agentExecutionDepthDeep => 'Approfondita';

  @override
  String get agentExecutionDepthCustom => 'Personalizzata';

  @override
  String get agentMemoryTitle => 'Memoria locale';

  @override
  String get agentMemoryIntro => 'Questi ricordi restano su questo dispositivo e valgono solo per il registro attuale.';

  @override
  String get agentMemoryEmpty => 'Ancora nessun ricordo locale.';

  @override
  String get agentMemoryDeleteTitle => 'Eliminare questo ricordo?';

  @override
  String get agentMemoryDeleteDescription => 'L’assistente non userà più questo ricordo.';

  @override
  String get agentMemoryClear => 'Cancella i ricordi del registro attuale';

  @override
  String get agentMemoryClearTitle => 'Cancellare tutti i ricordi del registro attuale?';

  @override
  String get agentMemoryClearDescription => 'Rimuove tutti i ricordi locali di questo registro e non si può annullare.';

  @override
  String get agentActivityTitle => 'Attività recenti';

  @override
  String get agentActivityIntro => 'Questa cronologia delle attività è salvata in locale e non viene mai sincronizzata.';

  @override
  String get agentActivityEmpty => 'Ancora nessuna attività dell’assistente.';

  @override
  String get agentActivityCompleted => 'Completata';

  @override
  String get agentActivityFailed => 'Non riuscita';

  @override
  String get agentActivityRunning => 'In corso';

  @override
  String get agentActivityCancelled => 'Annullata';

  @override
  String get agentActivityTools => 'Strumenti';

  @override
  String get agentActivityToolCompleted => 'Completato';

  @override
  String get agentActivityToolDenied => 'Negato';

  @override
  String get agentActivityToolFailed => 'Non riuscito';

  @override
  String get agentRunCancelled => 'Questa esecuzione è stata interrotta.';

  @override
  String get agentRunStop => 'Ferma';

  @override
  String get agentQueryValidationFailed => 'Non è stato possibile correggere i parametri della richiesta, quindi non c’è un risultato affidabile. Riprova.';

  @override
  String get annualReportInsightsTitle => 'Approfondimenti dell’anno';

  @override
  String get annualReportInsightsSubtitle => 'Scopri le tue abitudini di spesa attraverso i dati';

  @override
  String get annualReportAveragePerRecord => 'Spesa media per registrazione';

  @override
  String get annualReportAveragePerRecordDesc => 'Importo medio di ogni registrazione';

  @override
  String get annualReportDailyAverage => 'Spesa media giornaliera';

  @override
  String get annualReportDailyAverageDesc => 'Importo medio speso ogni giorno';

  @override
  String get annualReportMonthlyAverage => 'Spesa media mensile';

  @override
  String get annualReportMonthlyAverageDesc => 'Importo medio speso ogni mese';

  @override
  String get annualReportBusiestMonth => 'Mese più attivo';

  @override
  String get annualReportBusiestMonthDesc => 'Il mese con più registrazioni';

  @override
  String get annualReportCategoryCount => 'Categorie di spesa';

  @override
  String get annualReportCategoryCountDesc => 'Numero di categorie di spesa usate';

  @override
  String annualReportCategoryCountValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categorie',
      one: '1 categoria',
    );
    return '$_temp0';
  }

  @override
  String get annualReportSavingsRate => 'Tasso di risparmio';

  @override
  String get annualReportSavingsRatePositive => 'La parte delle entrate che hai risparmiato quest’anno';

  @override
  String get annualReportSavingsRateNegative => 'Quest’anno le spese hanno superato le entrate';

  @override
  String get annualReportComparisonTitle => 'Entrate e spese';

  @override
  String get annualReportComparisonSubtitle => 'Confronta entrate e spese mese per mese';

  @override
  String get annualReportHighestIncome => 'Entrata più alta';

  @override
  String get annualReportHighestExpense => 'Spesa più alta';

  @override
  String get annualReportConsistency => 'Costanza nelle registrazioni';

  @override
  String annualReportDaysValue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni',
      one: '1 giorno',
    );
    return '$_temp0';
  }

  @override
  String get annualReportSavingsPositive => 'Complimenti per i tuoi risparmi';

  @override
  String get annualReportSavingsNegative => 'Quest’anno le spese hanno superato le entrate';

  @override
  String get annualReportMonthlyExpenseTrend => 'Andamento mensile delle spese';

  @override
  String get annualReportAchieved => 'Raggiunto';

  @override
  String get annualReportNotAchieved => 'Non raggiunto';

  @override
  String get annualReportDownloadHint => 'Inquadra per scaricare BeeCount e iniziare a registrare le spese';

  @override
  String get attachmentKeepOriginal => 'Conserva gli allegati originali';

  @override
  String get attachmentKeepOriginalDesc => 'Usa più spazio e più dati di sincronizzazione';

  @override
  String get transactionCopyAction => 'Copia come nuovo movimento';

  @override
  String get transactionCopyUnavailable => 'Questo movimento non può essere copiato. Controlla il registro e i tuoi permessi.';

  @override
  String get aiChatGenericFailure => 'Spiacenti, qualcosa è andato storto. Riprova.';

  @override
  String get aiChatRecordSuccessOne => '✅ Movimento registrato';

  @override
  String aiChatRecordSuccessMany(int count) {
    return '✅ Registrati $count movimenti';
  }

  @override
  String get agentEmptyFinalReply => 'Fatto.';

  @override
  String creditCardReminderDueSoonTitle(String accountName) {
    return 'Scadenza del pagamento di $accountName in arrivo';
  }

  @override
  String creditCardReminderDueBody(int paymentDueDay) {
    return 'Il pagamento scade il giorno $paymentDueDay di ogni mese, ricordati di saldarlo in tempo';
  }

  @override
  String get reminderBackupChannelName => 'Promemoria di registrazione (riserva)';

  @override
  String get reminderBackupChannelDescription => 'Canale di riserva per i promemoria di registrazione';

  @override
  String get autoBillingChannelName => 'Riconoscimento degli screenshot';

  @override
  String get autoBillingChannelDescription => 'Notifiche per il riconoscimento automatico degli screenshot';

  @override
  String get appLinkOpenVoiceBilling => 'Apri la registrazione vocale';

  @override
  String get appLinkOpenImageBilling => 'Apri la registrazione da immagine';

  @override
  String get appLinkOpenCameraBilling => 'Apri la registrazione da fotocamera';

  @override
  String get appLinkOpenAiAssistant => 'Apri l’assistente AI';

  @override
  String get appLinkOpenManualBilling => 'Apri la registrazione manuale';

  @override
  String get appLinkNoTargetPage => 'Nessuna pagina di destinazione indicata';

  @override
  String appLinkOpenPage(String page) {
    return 'Apri la pagina: $page';
  }

  @override
  String appLinkUnknownAction(String action) {
    return 'Azione sconosciuta: $action';
  }

  @override
  String get appLinkNoLedger => 'Scegli prima un registro';

  @override
  String get appLinkMissingAmount => 'Non registrato: inserisci un importo valido';

  @override
  String get appLinkMissingCategory => 'Non registrato: indica una categoria';

  @override
  String appLinkCategoryNotFound(String name) {
    return 'Non registrato: la categoria \"$name\" non esiste';
  }

  @override
  String get appLinkTypeIncome => 'Entrata';

  @override
  String get appLinkTypeExpense => 'Spesa';

  @override
  String get appLinkTypeTransfer => 'Trasferimento';

  @override
  String appLinkRecorded(String type, String amount) {
    return 'Registrato: $type $amount';
  }

  @override
  String get appLinkRecordSuccess => 'Movimento registrato';

  @override
  String appLinkParamError(String message) {
    return 'Parametri non validi: $message';
  }

  @override
  String appLinkRecordFailed(String error) {
    return 'Registrazione non riuscita: $error';
  }

  @override
  String get appLinkTextDone => 'Elaborazione del testo completata';

  @override
  String appLinkTextFailed(String error) {
    return 'Registrazione da testo non riuscita: $error';
  }

  @override
  String get appLinkNoText => 'Nessun testo fornito';

  @override
  String orphanBudgetTitle(String id) {
    return 'Budget #$id';
  }

  @override
  String orphanBudgetNoLedger(String type, String amount, String id) {
    return '$type · ¥$amount · registro eliminato (id=$id)';
  }

  @override
  String orphanAttachmentRowTitle(String id) {
    return 'Riga allegato #$id';
  }

  @override
  String orphanAttachmentNoTx(String fileName, String id) {
    return '$fileName · movimento eliminato (txId=$id)';
  }

  @override
  String orphanTagLinkTitle(String id) {
    return 'Collegamento tag #$id';
  }

  @override
  String orphanTagLinkNoTx(String txId, String tagId) {
    return 'movimento eliminato (txId=$txId, tagId=$tagId)';
  }

  @override
  String orphanTagLinkNoTag(String txId, String tagId) {
    return 'tag eliminato (txId=$txId, tagId=$tagId)';
  }

  @override
  String orphanTxTitle(String id) {
    return 'Movimento #$id';
  }

  @override
  String orphanTxNoMissing(String type, String amount, String missing) {
    return '$type · ¥$amount · $missing eliminato';
  }

  @override
  String orphanTxNoCategory(String type, String amount, String id) {
    return '$type · ¥$amount · categoria eliminata (categoryId=$id)';
  }

  @override
  String orphanSubcategoryTitle(String name, String id) {
    return 'Sottocategoria \"$name\" #$id';
  }

  @override
  String orphanSubcategoryNoParent(String kind, String id) {
    return '$kind · categoria superiore eliminata (parentId=$id)';
  }

  @override
  String orphanBudgetNoCategory(String type, String amount, String id) {
    return '$type · ¥$amount · categoria eliminata (categoryId=$id)';
  }

  @override
  String orphanSharedSubcategoryTitle(String name) {
    return 'Sottocategoria condivisa \"$name\"';
  }

  @override
  String orphanSharedSubcategoryNoParent(String id) {
    return 'categoria superiore eliminata (parentSyncId=$id)';
  }

  @override
  String get orphanSharedTagOverrideTitle => 'Modifica di tag condiviso';

  @override
  String orphanSharedTagNoTx(String txId, String tagId) {
    return 'movimento eliminato (txSyncId=$txId, tagSyncId=$tagId)';
  }

  @override
  String get orphanFileNoRef => 'File allegato senza riferimento nel database';

  @override
  String get orphanCustomIconNoRef => 'Icona personalizzata di categoria senza riferimento nel database';

  @override
  String get orphanSharedIconNoRef => 'Cache dell’icona di categoria condivisa senza riferimento nel database';

  @override
  String orphanSyncChangeTitle(String id) {
    return 'Modifica di sincronizzazione #$id';
  }

  @override
  String orphanSyncChangeNoEntity(String entityType, String action, String id) {
    return '$entityType · $action · elemento eliminato (syncId=$id)';
  }

  @override
  String get customIconFileMissing => 'Il file immagine non esiste';

  @override
  String get customIconFileTooLarge => 'Il file immagine è troppo grande (max 5MB)';

  @override
  String get customIconUnsupportedFormat => 'Formato immagine non supportato';

  @override
  String get customIconCompressFailed => 'Compressione dell’immagine non riuscita';

  @override
  String customIconSaveFailed(String error) {
    return 'Salvataggio dell’icona non riuscito: $error';
  }

  @override
  String get sharePosterAppText => 'BeeCount - Contabilità semplice';

  @override
  String get sharePosterDefaultLedgerName => 'Registro predefinito';

  @override
  String get aiProviderNotConfiguredText => 'Nessun fornitore di chat testuale configurato';

  @override
  String aiProviderMissingTextModelFor(String name) {
    return 'Il fornitore $name non ha un modello di testo configurato';
  }

  @override
  String get aiProviderNotConfiguredTextUsable => 'Nessun fornitore di chat testuale utilizzabile configurato';

  @override
  String get aiProviderNotConfiguredVision => 'Nessun fornitore di visione configurato';

  @override
  String get aiProviderNotConfiguredSpeech => 'Nessun fornitore di riconoscimento vocale configurato';

  @override
  String get aiProviderNoVisionModel => 'Nessun modello di visione configurato';

  @override
  String get aiProviderNoSpeechModel => 'Nessun modello vocale configurato';

  @override
  String get aiProviderEmptyResponse => 'L’API ha restituito una risposta vuota';

  @override
  String get xlsxEmptyFile => 'Il file Excel è vuoto o illeggibile';

  @override
  String get xlsxEmptySheet => 'Il foglio di lavoro è vuoto';

  @override
  String xlsxParseFailed(String error) {
    return 'Lettura del file Excel non riuscita: $error';
  }

  @override
  String rateFetchAllSourcesFailed(String errors) {
    return 'Tutte le fonti non hanno risposto: $errors';
  }

  @override
  String rateFetchSourcePayloadInvalid(String source) {
    return 'Risposta inattesa dalla fonte dei tassi di cambio $source';
  }

  @override
  String donationPurchaseFailedWith(String error) {
    return 'Acquisto non riuscito: $error';
  }

  @override
  String get donationPurchaseRequestFailed => 'Richiesta di acquisto non riuscita';

  @override
  String get donationUnknownError => 'Errore sconosciuto';

  @override
  String get donationVerificationFailed => 'Verifica dell’acquisto non riuscita';

  @override
  String donationRestoreFailed(String error) {
    return 'Ripristino degli acquisti non riuscito: $error';
  }

  @override
  String get updateDownloadDone => 'Fatto';

  @override
  String get attachmentArchiveMissing => 'Il file di archivio non esiste';

  @override
  String get attachmentArchiveInvalidFormat => 'Formato di archivio non valido: manca metadata.json';

  @override
  String get categoryPackageCompressFailed => 'Compressione non riuscita';

  @override
  String get categoryPackageFileMissing => 'Il file non esiste';

  @override
  String get categoryPackageMissingYaml => 'Pacchetto di categorie non valido: manca categories.yaml';

  @override
  String get categoryPackageInvalidFormat => 'Formato del file di configurazione non valido';

  @override
  String get configExportInvalidYaml => 'Formato YAML non valido';

  @override
  String get configExportTransferCategoryMissing => 'La categoria dei trasferimenti non esiste';

  @override
  String configExportFileMissing(String path) {
    return 'Il file non esiste: $path';
  }

  @override
  String ledgerTargetIdExists(String id) {
    return 'L’ID del registro di destinazione esiste già: $id';
  }

  @override
  String get ledgerMissing => 'Il registro non esiste';

  @override
  String get sharedLedgerBalanceRestricted => 'I membri di un registro condiviso non possono aggiornare il saldo dei conti';

  @override
  String get accountMissing => 'Il conto non esiste';

  @override
  String get syncCloudUnavailable => 'Servizio cloud non disponibile. Controlla la configurazione o l’accesso';

  @override
  String syncHealthLedgerMissing(String id) {
    return 'Registro $id non trovato in locale';
  }

  @override
  String get logExportTitle => '=== Esportazione log di BeeCount ===';

  @override
  String logExportTime(String time) {
    return 'Esportato il: $time';
  }

  @override
  String logExportCount(int count) {
    return 'Voci del log: $count';
  }

  @override
  String get creditCardOverpayment => 'Pagamento in eccesso';

  @override
  String get creditCardDebtHint => 'Inserisci il debito totale da saldare come importo positivo; inserisci 0 se non ne hai.';

  @override
  String get creditCardOverpaymentHint => 'Inserisci l’importo positivo rimasto sulla carta dopo aver pagato in eccesso.';

  @override
  String get creditCardAmountInvalid => 'Inserisci un importo valido; il debito o il pagamento in eccesso della carta di credito non può essere negativo.';

  @override
  String get creditCardReminderDueRequired => 'Imposta il giorno di scadenza del pagamento prima di attivare i promemoria.';

  @override
  String get creditCardEstimateHint => 'Stima basata sui movimenti registrati; controlla con la tua banca l’importo realmente disponibile.';

  @override
  String get accountAllFlows => 'Tutti i movimenti';

  @override
  String get accountOutflows => 'Spese e trasferimenti in uscita';

  @override
  String get accountInflows => 'Entrate e trasferimenti in entrata';

  @override
  String get positiveAssetBalance => 'Saldi positivi del patrimonio';

  @override
  String get negativeAssetBalanceHint => 'I saldi negativi dei conti vengono sottratti dal patrimonio totale.';

  @override
  String get importAccountCurrencyPreview => 'Conferma le valute dei conti';

  @override
  String get importAccountCurrencyPreviewHint => 'I conti usano le valute dell’estratto conto. Le valute in conflitto vengono separate senza modificare i conti esistenti. Le valute mancanti seguono un conto esistente, una valuta del conto non ambigua o la valuta del registro.';

  @override
  String get importCurrencyInvalid => 'Valuta non valida; correggi questa riga:';

  @override
  String get transactionReceiptAction => 'Genera ricevuta';

  @override
  String get transactionReceiptTitle => 'Ricevuta del movimento';

  @override
  String get transactionReceiptFields => 'Scegli cosa mostrare nella ricevuta';

  @override
  String get transactionReceiptLedger => 'Registro';

  @override
  String get transactionReceiptTags => 'Tag';

  @override
  String get transactionReceiptFooter => 'Piccoli momenti, registrati con cura';

  @override
  String get transactionReceiptUnavailable => 'Impossibile generare la ricevuta. Controlla che questo movimento esista ancora.';

  @override
  String get transactionReceiptShareFailed => 'Impossibile condividere. Riprova.';

  @override
  String get v4RecordingMoreCategories => 'Altre categorie';

  @override
  String get v4RecordingCategoryColumns => 'Categorie rapide per riga';

  @override
  String get v4RecordingCategoryColumnsFour => '4 (predefinito)';

  @override
  String get v4RecordingCategoryColumnsFive => '5';

  @override
  String get v4RecordingCategoryColumnsScope => 'Vale per l’inserimento di entrate e spese su questo dispositivo';

  @override
  String get v4RecordingCategorySort => 'Ordine delle categorie';

  @override
  String get v4RecordingCategorySortCustom => 'Personalizzato';

  @override
  String get v4RecordingCategorySortCount => 'Per utilizzo';

  @override
  String get v4RecordingCategorySortRecent => 'Recenti';

  @override
  String get v4RecordingCategorySortHint => '«Recenti» usa le date dei movimenti del registro attuale';

  @override
  String get v4RecordingCalculationHint => 'Calcola con + − × ÷';

  @override
  String v4RecordingActualAmount(String amount) {
    return 'Importo registrato: $amount';
  }

  @override
  String get v4RecordingSaveNext => 'Salva e aggiungi un altro';

  @override
  String get v4RecordingClearAmount => 'Cancella importo';

  @override
  String get v4RecordingSelectCategory => 'Scegli una categoria';

  @override
  String get v4RecordingSaveFailed => 'Salvataggio non riuscito. Riprova.';

  @override
  String get v4RecordingCategoriesFailed => 'Impossibile caricare le categorie';

  @override
  String get v4RecordingRetry => 'Riprova';

  @override
  String get v4RecordingDiscardTitle => 'Scartare questo movimento?';

  @override
  String get v4RecordingDiscardMessage => 'L’importo, la nota e le scelte non salvate verranno cancellati.';

  @override
  String get v4RateInvalid => 'Inserisci un tasso di cambio valido maggiore di 0';

  @override
  String v4RecordingConvertedLabel(String currency) {
    return 'In $currency';
  }

  @override
  String get v4CategoryToolsTitle => 'Strumenti per le categorie';

  @override
  String get v4CategoryToolsHint => 'Ordina, importa, condividi e categorie predefinite';

  @override
  String get v4AttachmentPending => 'Da salvare';

  @override
  String get v4ClearSelection => 'Annulla selezione';

  @override
  String get v4HomeAllTransactions => 'Tutti i movimenti';

  @override
  String get v4HomeBatch => 'Selezione multipla';

  @override
  String get v4HomeMonthShare => 'Condividi il riepilogo del mese';

  @override
  String get v4HomeBrandShow => 'Mostra il marchio BeeCount';

  @override
  String get v4HomeBrandHide => 'Nascondi il marchio BeeCount';

  @override
  String get v4HomeMonthExpense => 'Spese del mese';

  @override
  String get v4HomeMonthIncome => 'Entrate del mese';

  @override
  String get v4HomeMonthBalance => 'Saldo del mese';

  @override
  String get v4AmountsShow => 'Mostra importi';

  @override
  String get v4AmountsHide => 'Nascondi importi';

  @override
  String get v4SearchTitle => 'Cerca movimenti';

  @override
  String get v4SearchRecent => 'Ricerche recenti';

  @override
  String get v4SearchClearHistory => 'Cancella la cronologia delle ricerche';

  @override
  String get v4SearchInvert => 'Inverti selezione';

  @override
  String get v4SearchScope => 'Cambia ambito';

  @override
  String get v4SearchOriginalAmount => 'Importo originale';

  @override
  String get v4SearchLedgerAmount => 'Importo convertito';

  @override
  String get v4SearchInvalidRange => 'Inserisci importi validi non negativi e controlla l’intervallo';

  @override
  String get v4SearchSetTags => 'Imposta tag';

  @override
  String get v4SearchTagsSaved => 'Tag aggiornati per i movimenti selezionati';

  @override
  String get v4SearchAll => 'Tutti';

  @override
  String get v4SearchHint => 'Cerca note, categorie, importi o tag';

  @override
  String get v4SearchFilterActive => 'Filtri applicati';

  @override
  String v4SearchSelected(int count) {
    return '$count movimenti selezionati';
  }

  @override
  String get v4DetailMonth => 'Mese';

  @override
  String get v4DetailYear => 'Anno';

  @override
  String get v4DetailCumulative => 'Sempre';

  @override
  String get v4DetailCustom => 'Intervallo personalizzato';

  @override
  String get v4DetailTrend => 'Importo cumulativo';

  @override
  String get v4DetailShare => 'Condividi';

  @override
  String get v4DetailMissingCategory => 'Questa categoria non esiste più';

  @override
  String get v4DetailRecent => 'Movimenti recenti';

  @override
  String get v4DetailCollapse => 'Mostra meno';

  @override
  String v4DetailCategoryChildren(int count) {
    return 'Categoria superiore · $count sottocategorie';
  }

  @override
  String v4DetailAmountLabel(String period, String kind) {
    return '$kind · $period';
  }

  @override
  String v4DetailAllTransactions(int count) {
    return 'Vedi tutti i $count movimenti';
  }

  @override
  String v4DetailRecord(String name) {
    return 'Registra in $name';
  }

  @override
  String get v4MineCloudGroup => 'Cloud e sincronizzazione';

  @override
  String get v4MineFeaturesGroup => 'Funzioni';

  @override
  String get v4MineHelpGroup => 'Aiuto e informazioni';

  @override
  String get v4MineSupportGroup => 'Sostienici';

  @override
  String get v4ConfigImportWarning => 'L’importazione sostituisce la configurazione esistente. Fai prima un backup della configurazione attuale.';

  @override
  String get v4CategoryPresetIcons => 'Icone predefinite';

  @override
  String get v4CategoryCommonIcons => 'Comuni';

  @override
  String get v4CategoryImageHint => 'Mantiene i colori originali e la trasparenza. Dopo la scelta ritaglia in un quadrato.';

  @override
  String get welcomePreferencesLater => 'Puoi cambiare queste preferenze in seguito.';

  @override
  String get welcomeRestoreTitle => 'Bentornato.';

  @override
  String get welcomeRestoreDescription => 'Ripristina i tuoi registri e continua a registrare le tue giornate.';

  @override
  String get welcomeReadyDescription => 'Registra le tue giornate con fiducia. I tuoi dati restano sotto il tuo controllo.';

  @override
  String get welcomeCloudLater => 'Ora non serve configurare nulla. Puoi attivarlo più tardi in Io → Servizio cloud.';

  @override
  String get welcomeSelectBackup => 'Scegli il file di backup';

  @override
  String get welcomeRestoreContinue => 'Importa e continua';

  @override
  String get welcomeRestoreLedgersAccounts => 'Registri e conti';

  @override
  String get welcomeRestoreCategoriesTags => 'Categorie e tag';

  @override
  String get welcomeRestoreSettings => 'Impostazioni e preferenze dell’app';

  @override
  String get welcomeAttachmentRestoreTitle => 'Riporta indietro anche i tuoi ricordi.';

  @override
  String get welcomeAttachmentRestoreDescription => 'Ripristina i file degli allegati. Importa il CSV del registro o sincronizza dal cloud per collegarli ai loro movimenti.';

  @override
  String get welcomeAttachmentBackupDescription => 'TAR.GZ · Scontrini, screenshot e allegati';

  @override
  String get welcomeImportAttachmentsContinue => 'Importa gli allegati e termina';

  @override
  String get v4QuickAddSlideHint => 'Tieni premuto, scorri su un’azione e rilascia';

  @override
  String get v4AccountDetailTitle => 'Dettagli del conto';

  @override
  String get v4AmountInvalid => 'Inserisci un importo valido';

  @override
  String get v4TagCategories => 'Categorie collegate';

  @override
  String get v4TagRecord => 'Registra con questo tag';

  @override
  String get v4TagDistribution => 'Distribuzione per categoria';

  @override
  String get v4TagOriginalLedgerTotals => 'I totali usano gli importi originali di ogni registro';

  @override
  String get v4TagToolsTitle => 'Strumenti per i tag';

  @override
  String get v4TagToolsHint => 'Aggiungi, importa, genera i predefiniti e fai pulizia';

  @override
  String get v4TrendClosing => 'Saldo finale';

  @override
  String get v4TrendOpening => 'Saldo iniziale';

  @override
  String get v4TrendChange => 'Variazione nel periodo';

  @override
  String get v4TrendChangeRate => 'Tasso di variazione';

  @override
  String get v4DataBills => 'Movimenti';

  @override
  String get v4DataCategories => 'Categorie e tag';

  @override
  String get v4DataConfiguration => 'Configurazione e archiviazione';

  @override
  String get v4DataAttachments => 'Allegati';

  @override
  String get v4CustomIcons => 'Icone personalizzate';

  @override
  String get v4AnalyticsTrend => 'Andamento di entrate e spese';

  @override
  String get v4AnalyticsShowRanking => 'Mostra la classifica delle categorie';

  @override
  String get v4AnalyticsShowPie => 'Mostra il grafico delle categorie';

  @override
  String get v4AnalyticsView => 'Vista statistiche';

  @override
  String get v4AnalyticsRecalculate => 'Converti ora';

  @override
  String get aiProviderShowKey => 'Mostra la chiave API';

  @override
  String get aiProviderHideKey => 'Nascondi la chiave API';

  @override
  String get aiPromptShare => 'Condividi prompt';

  @override
  String get aiPromptPaste => 'Incolla prompt';

  @override
  String get v4AIChatSend => 'Invia messaggio';

  @override
  String get v4RecurringLastGeneratedLabel => 'Ultima generazione';

  @override
  String get v4TransactionDetailTitle => 'Dettagli del movimento';

  @override
  String get v4TransactionDetailSnapshot => 'Conversione storica';

  @override
  String get v4TransactionDetailSnapshotRate => 'Tasso alla registrazione';

  @override
  String v4DetailConvertedScope(String currency) {
    return 'Totali convertiti nella valuta del registro attuale $currency';
  }

  @override
  String v4DetailMissingConversion(int count, String currencies) {
    return '$count registrazioni non convertite · $currencies. Importi di riepilogo non disponibili.';
  }

  @override
  String v4DetailRateDate(String date) {
    return 'Data del tasso $date';
  }

  @override
  String v4DetailRatesStale(String date) {
    return 'Il tasso ha più di 7 giorni · $date';
  }

  @override
  String get v4ShareCardTitle => 'Scheda da condividere';

  @override
  String get v4ShareCardProfile => 'Il mio profilo';

  @override
  String get v4InsightsCategoryShare => 'Quota per categoria';

  @override
  String get v4InsightsShareHint => 'Tocca una categoria per vederne la quota sul totale';

  @override
  String get v4InsightsTapBar => 'Tocca una colonna per vederne l’importo';

  @override
  String get v4InsightsAverageTitle => 'Come si calcola la media';

  @override
  String get v4InsightsAverageDays => 'Usa i giorni trascorsi nel periodo, compresi quelli senza movimenti. Le date future sono escluse.';

  @override
  String get v4InsightsAverageMonths => 'Usa i mesi trascorsi nell’anno, compresi quelli senza movimenti. I mesi futuri sono esclusi.';

  @override
  String get v4InsightsAverageYears => 'Usa gli anni coperti dal registro, compresi quelli senza movimenti. Gli anni futuri sono esclusi.';

  @override
  String get v4InsightsDaysUnit => 'giorni';

  @override
  String get v4InsightsMonthsUnit => 'mesi';

  @override
  String get v4InsightsYearsUnit => 'anni';

  @override
  String get v4InsightsBalanceComposition => 'Entrate e spese';

  @override
  String get v4InsightsBalanceEquation => 'Saldo = entrate − spese';

  @override
  String get v4InsightsPreviousPeriod => 'Periodo precedente';

  @override
  String get v4InsightsNextPeriod => 'Periodo successivo';

  @override
  String get v4InsightsOtherCategories => 'Altre categorie';

  @override
  String get v4InsightsSortedByAmount => 'Ordinate per importo';

  @override
  String get v4InsightsNoData => 'Scegli un altro periodo o usa le schede in alto per passare tra spese, entrate e saldo.';

  @override
  String v4InsightsTrendTitle(String type) {
    return 'Andamento: $type';
  }

  @override
  String v4InsightsAmountUnit(String currency) {
    return 'Unità: $currency';
  }

  @override
  String get v4InsightsCollapseCategories => 'Comprimi le categorie';

  @override
  String v4InsightsAllCategories(int count) {
    return 'Tutte le $count categorie';
  }

  @override
  String get v4AssetsAllAccounts => 'Tutti i conti';

  @override
  String get v4AssetsByCurrency => 'Per valuta';

  @override
  String get v4AssetsUnifiedConversion => 'Totale convertito';

  @override
  String get v4AssetsCurrencyView => 'Visualizzazione importi';

  @override
  String get v4AssetsHiddenIncluded => 'I conti nascosti restano inclusi nel patrimonio netto.';

  @override
  String v4AssetsIncludesHidden(int count) {
    return 'Include $count conti nascosti';
  }

  @override
  String get v4AssetsOrder => 'Ordine dei conti';

  @override
  String get v4AssetsOrderHint => 'Riordina all’interno di un tipo di conto. I saldi non cambiano.';

  @override
  String get v4AssetsSeparateCurrencyHint => 'Visualizza ogni valuta separatamente; le valute non vengono sommate.';

  @override
  String get v4AssetsOriginal => 'Originale';

  @override
  String get v4AssetsDefaultExpense => 'Spesa predefinita';

  @override
  String get v4AssetsDefaultIncome => 'Entrata predefinita';

  @override
  String get v4AssetsTrend => 'Andamento';

  @override
  String get v4AssetsComposition => 'Composizione';

  @override
  String get v4TransactionRowFieldsTitle => 'Campi del movimento';

  @override
  String v4TransactionRowMoreFields(int count) {
    return 'Altri $count campi';
  }

  @override
  String get v4TransactionRowReadOnly => 'Sola lettura';

  @override
  String get v4TransactionRowAccess => 'Accesso';

  @override
  String get v4SharePosterProfileEyebrow => 'Le mie registrazioni quotidiane';

  @override
  String get v4SharePosterDayCaption => 'giorni di registrazioni fatte con cura.';

  @override
  String get v4SharePosterProfileJourney => 'Una piccola abitudine, una storia che dura.';

  @override
  String get v4SharePosterPromoInvite => 'Tieni traccia delle tue giornate.';

  @override
  String get v4SharePosterOpenSourceBody => 'I tuoi dati restano tuoi. Il nostro codice resta aperto.\nTeniamo semplice la contabilità, insieme.';

  @override
  String get v4SharePosterOpenSourceAction => 'Esplora il codice sorgente';

  @override
  String get v4SharePosterRecommend => 'Consiglialo a un amico';

  @override
  String get v4SharePosterTopIncome => 'TOP 3 entrate';

  @override
  String get v4SharePosterAverageRecords => 'Registrazioni al giorno';

  @override
  String get v4ResourceParent => 'Superiore';

  @override
  String get v4AccountNetWorthLabel => 'Patrimonio netto';

  @override
  String get v4AccountIncluded => 'Incluso';

  @override
  String get v4AccountLinkedBooks => 'Registri collegati';

  @override
  String get v4AccountCashflow => 'Flusso di cassa del conto';

  @override
  String get v4AccountNetIncome => 'Entrate nette';

  @override
  String get v4AccountStatsExcludeTransfers => 'I trasferimenti sono esclusi da entrate e spese';

  @override
  String get v4AccountBalanceRangeNote => 'Il saldo attuale non dipende dall’intervallo scelto.';

  @override
  String get v4AccountNoTrend => 'Nessuna registrazione storica in questo intervallo';

  @override
  String get v4AccountNoPeer => 'Aggiungi un altro conto in questa valuta prima di trasferire.';

  @override
  String get v4AccountActions => 'Azioni sul conto';

  @override
  String get v4DetailAllTime => 'Sempre';

  @override
  String v4AccountLedgerCount(int count) {
    return '$count registri';
  }

  @override
  String get appearanceCardMaterial => 'Materiale delle schede sulla skin';

  @override
  String get appearanceCardMaterialDescription => 'Regola le schede sopra una skin. Le righe degli elenchi condividono la scheda esterna; la barra di navigazione in basso resta opaca.';

  @override
  String get appearanceCardTransparency => 'Trasparenza delle schede';

  @override
  String get appearanceCardOpaque => 'Opaca';

  @override
  String get appearanceCardTransparent => 'Più trasparente';

  @override
  String get appearanceCardBlur => 'Intensità della sfocatura';

  @override
  String get appearanceCardBlurOff => 'No';

  @override
  String get appearanceCardBlurStrong => 'Più forte';

  @override
  String get appearanceCardMaterialReset => 'Ripristina il materiale predefinito';

  @override
  String get appearanceCardMaterialPreview => 'Anteprima dal vivo';

  @override
  String get appearanceCardMaterialPreviewBody => 'Testi e icone restano nitidi';

  @override
  String appearanceCardMaterialSummary(int transparency, int blur) {
    return 'Trasparenza $transparency% · Sfocatura $blur';
  }

  @override
  String get aboutBrandStatement => 'Registra la vita. I tuoi dati restano tuoi.';

  @override
  String get aboutHelpSupport => 'Aiuto e supporto';

  @override
  String get aboutProductDetails => 'Scopri questo prodotto';

  @override
  String get v4HomeBudgetAvailable => 'Budget rimasto';

  @override
  String get v4HomeUseCompactSummary => 'Usa il riepilogo compatto';

  @override
  String get v4HomeUseStandardSummary => 'Usa il riepilogo completo';

  @override
  String get v4HomeSummaryStyle => 'Stile del riepilogo';

  @override
  String get v4HomeSummaryFull => 'Completo';

  @override
  String get v4HomeSummaryCompact => 'Compatto';

  @override
  String get v4HomeSummarySliding => 'Scorrevole';

  @override
  String v4HomeSummaryStyleOption(String style) {
    return 'Riepilogo $style';
  }

  @override
  String get v4HomeSummaryFullDescription => 'Mette in evidenza le spese sopra entrate, saldo e budget';

  @override
  String get v4HomeSummaryCompactDescription => 'Mostra l’anello del budget con spese, entrate e saldo';

  @override
  String get v4HomeSummarySlidingDescription => 'Tiene fermo l’anello del budget mentre scorri tra i totali';

  @override
  String get v4HomeBudgetExceeded => 'Superato';

  @override
  String get recordingProgressSaving => 'Registrazione dei movimenti';

  @override
  String get recordingProgressRecognizing => 'Lettura dello scontrino';

  @override
  String get recordingProgressRecognizingDetail => 'Organizzo importi, categorie e note';

  @override
  String get recordingProgressSavingDetail => 'Salvo i movimenti di questo riconoscimento';

  @override
  String get recordingProgressSlow => 'Ci vuole un po’ più del previsto. L’elaborazione continua.';

  @override
  String get v4RecurringNotGeneratedYet => 'Non ancora generato';

  @override
  String v4RecurringNextToday(String date) {
    return 'Prossimo $date · Oggi';
  }

  @override
  String v4RecurringNextTomorrow(String date) {
    return 'Prossimo $date · Domani';
  }

  @override
  String v4RecurringNextInDays(String date, int days) {
    return 'Prossimo $date · tra $days g';
  }

  @override
  String get v4RecurringStatusPaused => 'In pausa';

  @override
  String get v4RecurringStatusCompleted => 'Terminato';

  @override
  String get v4RecurringStatusBlocked => 'Conto non disponibile';

  @override
  String v4RecurringAccountHiddenWarning(String account) {
    return 'Il conto \"$account\" è nascosto; la registrazione automatica è in pausa';
  }

  @override
  String v4RecurringToAccountHiddenWarning(String account) {
    return 'Il conto di destinazione \"$account\" è nascosto; la registrazione automatica è in pausa';
  }

  @override
  String get v4RecurringAccountMissingWarning => 'Il conto collegato non esiste più; sceglilo di nuovo';

  @override
  String v4RecurringMonthlyOnDay(String freq, int day) {
    return '$freq · Giorno $day';
  }

  @override
  String v4RecurringWithAnchor(String freq, String anchor) {
    return '$freq · $anchor';
  }

  @override
  String get v4RecurringPreviewTitle => 'Prossime date';

  @override
  String v4RecurringPreviewCount(int count) {
    return 'Prossime $count';
  }

  @override
  String get v4RecurringPreviewEmptyEnded => 'Data di fine superata; non verranno programmati altri addebiti.';

  @override
  String get v4RecurringPreviewPausedHint => 'Questa regola è in pausa; attivala per riprendere la registrazione automatica.';

  @override
  String get v4RecurringPreviewDueToday => 'Oggi · Generato al salvataggio';

  @override
  String get v4RecurringPreviewPendingCatchUp => 'In ritardo · Generato al salvataggio';

  @override
  String get v4RecurringPreviewTomorrow => 'Domani';

  @override
  String v4RecurringPreviewInDays(int days) {
    return 'tra $days g';
  }

  @override
  String v4RecurringPreviewMonthEndTag(String when) {
    return '$when · Fine mese';
  }

  @override
  String v4RecurringPreviewPreservedNote(String date) {
    return 'L’avanzamento ($date) viene mantenuto; modificare importo o nota non duplica il periodo attuale.';
  }

  @override
  String v4RecurringPreviewMonthEndNote(int day) {
    return 'Allineamento a fine mese: nei mesi più corti si registra l’ultimo giorno, poi si riprende dal giorno $day.';
  }

  @override
  String get v4RecurringAccountHiddenBadge => '(Nascosto)';

  @override
  String get v4RecurringAmountExpense => 'Per spesa';

  @override
  String get v4RecurringAmountIncome => 'Per entrata';

  @override
  String get v4RecurringAmountTransfer => 'Per trasferimento';

  @override
  String get v4RecurringAutomatic => 'Registrazione automatica';

  @override
  String v4RecurringNextCaption(String when) {
    return 'Prossimo addebito · $when';
  }

  @override
  String get v4RecurringUsageSummary => 'Gli addebiti in scadenza vengono registrati quando apri o torni nell’app. Tocca una regola per modificarne la pianificazione.';

  @override
  String get fullDataExportTitle => 'Esporta tutti i dati';

  @override
  String get fullDataExportSubtitle => 'Tutti i registri, le immagini allegate e le impostazioni · ZIP';

  @override
  String get fullDataExportDescription => 'Raccoglie tutti i registri di questo dispositivo in un unico ZIP. Aprilo per sfogliare le registrazioni CSV e le immagini allegate per nome del registro.';

  @override
  String get fullDataExportLedgers => 'Tutti i registri e le registrazioni';

  @override
  String get fullDataExportAttachments => 'Immagini allegate';

  @override
  String get fullDataExportConfiguration => 'Conti, categorie, tag e altre impostazioni';

  @override
  String get fullDataExportPrivacy => 'Lo ZIP contiene dati contabili personali. Conservalo in un posto sicuro.';

  @override
  String get fullDataExportGenerate => 'Genera ZIP';

  @override
  String get fullDataExportGenerating => 'Generazione dello ZIP…';

  @override
  String fullDataExportReady(int ledgers, int attachments) {
    String _temp0 = intl.Intl.pluralLogic(
      ledgers,
      locale: localeName,
      other: '$ledgers registri',
      one: '1 registro',
    );
    String _temp1 = intl.Intl.pluralLogic(
      attachments,
      locale: localeName,
      other: '$attachments immagini',
      one: '1 immagine',
    );
    return 'ZIP pronto · $_temp0 · $_temp1';
  }

  @override
  String fullDataExportMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file non sono disponibili.',
      one: 'Un file non è disponibile.',
    );
    return '$_temp0 Vedi missing_files.csv per i dettagli.';
  }

  @override
  String get fullDataExportShare => 'Salva o condividi lo ZIP';

  @override
  String get fullDataExportAgain => 'Genera di nuovo';

  @override
  String get fullDataExportError => 'Impossibile generare lo ZIP. Controlla lo spazio disponibile e riprova.';

  @override
  String get fullDataExportShareError => 'Impossibile aprire la condivisione. Riprova.';

  @override
  String get transactionMoveAction => 'Sposta in un registro';

  @override
  String get transactionMoveChooseLedger => 'Scegli il registro di destinazione';

  @override
  String get transactionMoveNoTarget => 'Scegli un altro registro personale con la stessa valuta di base.';

  @override
  String get transactionMoveConfirmTitle => 'Conferma lo spostamento';

  @override
  String transactionMoveConfirmMessage(int count, String source, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sposta $count movimenti da “$source” a “$target”.',
      one: 'Sposta un movimento da “$source” a “$target”.',
    );
    return '$_temp0';
  }

  @override
  String get transactionMoveCommit => 'Sposta';

  @override
  String get transactionMoveWorking => 'Spostamento dei movimenti';

  @override
  String transactionMoveDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Spostati $count movimenti',
      one: 'Spostato un movimento',
    );
    return '$_temp0';
  }

  @override
  String get transactionMoveChanged => 'Il registro o i movimenti selezionati sono cambiati. Aggiorna e seleziona di nuovo.';

  @override
  String get transactionMoveUnsynced => 'Sincronizza entrambi i registri e i loro allegati prima di spostare.';

  @override
  String get transactionMovePending => 'In attesa della conferma del cloud. L’app riproverà quando si riconnette.';

  @override
  String get transactionMoveFailed => 'Impossibile spostare i movimenti. Controlla la connessione e riprova.';

  @override
  String get cloudRecurringOwner => 'Registrato dal Cloud';

  @override
  String get cloudRecurringPausedService => 'La registrazione automatica è disattivata su questo server.';

  @override
  String get cloudRecurringPending => 'Addebiti ricorrenti locali';

  @override
  String get cloudRecurringWaiting => 'In attesa di sincronizzazione';

  @override
  String get cloudRecurringReview => 'Controlla';

  @override
  String get cloudRecurringSimilar => 'Esiste una regola Cloud simile. Collegala o tienile entrambe.';

  @override
  String get cloudRecurringInvalid => 'Controlla categoria, conto e pianificazione collegati.';

  @override
  String get cloudRecurringAdopt => 'Trasferisci al Cloud';

  @override
  String get cloudRecurringCreateSeparate => 'Crea una regola Cloud separata';

  @override
  String get cloudRecurringLink => 'Seleziona la regola Cloud corrispondente o creane una separata.';

  @override
  String get cloudRecurringConflict => 'Questa regola è cambiata o è in fase di registrazione. Controlla la versione più recente.';

  @override
  String get cloudRecurringUpgrade => 'Impossibile caricare le regole ricorrenti di questo registro. Sincronizza il registro e verifica che il server supporti le regole ricorrenti.';

  @override
  String get cloudRecurringCached => 'Offline · Regole in cache. Il Cloud continua a usare l’ultima pianificazione confermata.';

  @override
  String get cloudRecurringDraft => 'Bozza locale in attesa di invio';

  @override
  String get cloudRecurringSaveDraft => 'Salva bozza';

  @override
  String get cloudRecurringName => 'Nome della regola';

  @override
  String get cloudRecurringZone => 'Fuso orario della regola';

  @override
  String get cloudRecurringConfirm => 'Conferma le date di registrazione per salvare questa regola nel Cloud.';

  @override
  String get cloudRecurringDistinct => 'Conferma che è un addebito ricorrente separato';

  @override
  String get cloudRecurringConflictDraft => 'Modifica la regola più recente';

  @override
  String get cloudRecurringManualReview => 'Questa copia locale ha modifiche o allegati. Controlla entrambe le voci prima di rimuovere il duplicato.';

  @override
  String get cloudRecurringDeletedHistory => 'Nella cronologia seguente è stato eliminato un movimento del cloud. Conferma per rimuovere anche la sua copia locale.';

  @override
  String get cloudRecurringKeepCloud => 'Questi periodi hanno già un movimento. Tieni quello confermato e rimuovi la sua copia locale non inviata.';

  @override
  String get cloudRecurringDraftChanges => 'Modifiche nella bozza';

  @override
  String get cloudRecurringWeekDay => 'Giorno della settimana';

  @override
  String get cloudRecurringYearMonth => 'Mese';

  @override
  String get cloudRecurringSyncFirst => 'Sincronizza questo registro prima di trasferirne le regole.';

  @override
  String get aiChatNavigation => 'Opzioni della conversazione';

  @override
  String get aiChatNew => 'Nuova conversazione';

  @override
  String get aiChatHistory => 'Conversazioni passate';

  @override
  String get aiChatNoHistory => 'Ancora nessuna conversazione precedente in questo registro.';

  @override
  String get aiChatPermissionsDepth => 'Permessi e profondità di esecuzione';

  @override
  String get aiChatClearCurrent => 'Cancella questa conversazione';

  @override
  String get aiChatAnswerActions => 'Opzioni della risposta';

  @override
  String get aiChatCopyAnswer => 'Copia risposta';

  @override
  String get aiChatAskAgain => 'Chiedi di nuovo';

  @override
  String get aiChatRepeatQuery => 'Esegui con gli stessi filtri';

  @override
  String aiChatCheckedCount(int count) {
    return 'Controllate $count interrogazioni del registro';
  }

  @override
  String get aiChatQueryProcess => 'Dettagli dell’esecuzione';

  @override
  String get aiChatWriteAccess => 'Permesso di registrazione';

  @override
  String get aiChatWriteQuestion => 'Salvare questa registrazione nel registro?';

  @override
  String get aiChatConfirmWrite => 'Conferma registrazione';

  @override
  String get aiChatWriteCancelled => 'Annullato. Nessuna registrazione salvata.';

  @override
  String get aiChatInterrupted => 'Risposta interrotta';

  @override
  String get aiChatStopped => 'Risposta fermata';

  @override
  String get aiChatHiddenMessage => 'Messaggio nascosto in modalità privacy';

  @override
  String get aiChatReceiptView => 'Vedi questa registrazione';

  @override
  String get aiChatReplyDetails => 'Leggi la risposta completa';

  @override
  String get agentAnswerIncomeExpense => 'Entrate e spese';

  @override
  String agentAnswerMonthBalance(String month) {
    return 'Saldo di $month';
  }

  @override
  String get agentAnswerAccountBreakdown => 'Spese per conto';

  @override
  String get agentAnswerLowerExpense => 'Speso meno del periodo precedente';

  @override
  String get agentAnswerHigherExpense => 'Speso più del periodo precedente';

  @override
  String get agentAnswerEqualExpense => 'Spese uguali al periodo precedente';

  @override
  String get agentAnswerUnassignedAccount => 'Nessun conto assegnato';

  @override
  String agentAnswerTransferNote(int count) {
    return '$count trasferimenti interni esclusi da entrate e spese.';
  }

  @override
  String get agentAnswerFrozenBill => 'Registrazione al momento della risposta';

  @override
  String get agentAnswerCurrentBill => 'Vedi registrazione attuale';

  @override
  String get agentAnswerBillChanged => 'La registrazione è cambiata dopo questa risposta.';

  @override
  String get agentAnswerBillGone => 'La registrazione originale non è più in questo registro. Qui sono mostrati i valori salvati.';

  @override
  String get agentAnswerCurrentAmount => 'Importo attuale';

  @override
  String get agentAnswerCurrentAccount => 'Conto attuale';

  @override
  String get agentAnswerLegacyEvidence => 'Questa risposta più vecchia ha salvato solo i filtri. Puoi usarli per cercare le registrazioni attuali.';

  @override
  String get agentAnswerLookupCurrent => 'Cerca registrazioni attuali';

  @override
  String get agentAnswerCurrentResults => 'Registrazioni attuali che corrispondono ai filtri originali';

  @override
  String get agentAnswerSnapshotUnavailable => 'Impossibile leggere le prove salvate.';

  @override
  String get aiChatStartTitle => 'Cosa vuoi esplorare?';

  @override
  String get aiChatStartExpense => 'Spese di questo periodo';

  @override
  String aiChatStartExpenseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spese',
      one: '1 spesa',
    );
    return '$_temp0';
  }

  @override
  String get aiChatStartTrend => 'Andamento delle spese';

  @override
  String get aiChatStartReview => 'Rivedi questo periodo';

  @override
  String aiChatStartReviewPrompt(String start, String end) {
    return 'Rivedi le entrate e le spese di questo registro dal $start al $end.';
  }

  @override
  String get aiChatStartTopics => 'Potresti anche chiedere';

  @override
  String get aiChatStartFood => 'Quali conti hanno pagato i pasti fuori?';

  @override
  String aiChatStartFoodPrompt(String start, String end) {
    return 'Quali conti hanno pagato i pasti fuori in questo registro dal $start al $end, e quanto ha speso ciascuno?';
  }

  @override
  String get aiChatStartCompare => 'Come sono cambiate le spese rispetto al periodo precedente?';

  @override
  String aiChatStartComparePrompt(String start, String end) {
    return 'Confronta le spese di questo registro dal $start al $end con le date corrispondenti del periodo precedente.';
  }

  @override
  String get aiChatStartShopping => 'Quanto è andato in acquisti?';

  @override
  String aiChatStartShoppingPrompt(String start, String end) {
    return 'Quanto ha speso questo registro in acquisti dal $start al $end?';
  }

  @override
  String get aiChatStartRecord => 'Registra la spesa del pranzo';

  @override
  String get aiChatStartRecordDraft => 'Registra una spesa per il pranzo di ';

  @override
  String get aiChatStartNoBills => 'Inizia con il primo movimento';

  @override
  String get aiChatStartNoBillsDetail => 'Questo registro non ha ancora movimenti. Inserisci un importo e a cosa si riferisce per registrare la tua prima spesa.';

  @override
  String get aiChatStartNoModel => 'Seleziona prima un modello di testo';

  @override
  String get aiChatStartNoModelDetail => 'Collega un servizio di testo così l’assistente può capire le tue domande e usare gli strumenti del registro.';

  @override
  String get aiChatStartModelSettings => 'Apri impostazioni del servizio AI';

  @override
  String get aiChatStartLoadError => 'Impossibile caricare la panoramica del registro';

  @override
  String get aiChatStartLoading => 'Caricamento del registro…';

  @override
  String get aiChatStartQuickActions => 'Azioni rapide';

  @override
  String get aiChatComposerHint => 'Chiedi qualcosa sul tuo registro…';

  @override
  String get aiChatRetryAnswer => 'Riprova';

  @override
  String get aiChatPreviousPeriod => 'E il mese scorso?';

  @override
  String get aiChatDiningAccounts => 'Pasti fuori per conto';

  @override
  String agentAnswerSnapshotLimit(int saved, int total) {
    return 'Salvate le ultime $saved di $total registrazioni corrispondenti al momento della risposta.';
  }

  @override
  String get aiChatComposerUnconfigured => 'Configura un modello di testo per chiedere…';

  @override
  String get aiChatAssistantName => 'Assistente AI';

  @override
  String skinCollectionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Collezione da $count skin',
      one: 'Collezione da 1 skin',
    );
    return '$_temp0';
  }

  @override
  String skinOwnedCollectionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count skin',
      one: '1 skin',
    );
    return 'Posseduta · $_temp0';
  }

  @override
  String skinUnlockPack(int count, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count skin',
      one: '1 skin',
    );
    return 'Sblocca $_temp0 · $price';
  }

  @override
  String skinRestoreOwned(String names) {
    return 'Acquisti ripristinati per $names.';
  }

  @override
  String skinRestoreMissingPack(String name) {
    return 'Nessun acquisto trovato per $name. Controlla con l’Apple Account usato per comprarlo.';
  }

  @override
  String get skinRedeemDetails => 'Inserisci un codice offerta nella finestra dell’App Store per sbloccare la collezione corrispondente.';

  @override
  String get skinPreviewExpand => 'Anteprima a schermo intero';

  @override
  String get skinPreviewLedger => 'Registro di esempio';

  @override
  String get skinPreviewLight => 'Chiaro';

  @override
  String get skinPreviewDark => 'Scuro';

  @override
  String get skinPreviewLunch => 'Pranzo';

  @override
  String get skinPreviewMetro => 'Metro';

  @override
  String get skinPreviewCoffee => 'Caffè';

  @override
  String get skinPreviewIncome => 'Entrata da freelance';

  @override
  String get cloudVersionRecommendCloudTitle => 'Aggiorna BeeCount Cloud';

  @override
  String get cloudVersionRequireCloudTitle => 'Aggiornamento di BeeCount Cloud richiesto';

  @override
  String get cloudVersionRecommendAppTitle => 'Aggiorna l’app BeeCount';

  @override
  String get cloudVersionRequireAppTitle => 'Aggiornamento dell’app BeeCount richiesto';

  @override
  String get cloudVersionHomePauseCloudTitle => 'Sincronizzazione in pausa · Aggiorna il Cloud';

  @override
  String get cloudVersionHomePauseAppTitle => 'Sincronizzazione in pausa · Aggiorna l’app';

  @override
  String cloudVersionRecommendCloudDesc(String target) {
    return 'Il tuo server Cloud è sotto la versione consigliata v$target+ per questa app. Alcune nuove funzioni o miglioramenti della sincronizzazione potrebbero non funzionare come previsto.';
  }

  @override
  String cloudVersionRequireCloudDesc(String target) {
    return 'Il tuo server Cloud è sotto la versione minima richiesta v$target+. La sincronizzazione Cloud è in pausa per evitare errori, mentre la contabilità locale continua normalmente.';
  }

  @override
  String cloudVersionRecommendAppDesc(String target) {
    return 'Il tuo server Cloud usa una versione più recente. Aggiorna l’app BeeCount alla v$target+ per la migliore compatibilità.';
  }

  @override
  String cloudVersionRequireAppDesc(String server, String target) {
    return 'Cloud v$server richiede l’app BeeCount v$target+. La sincronizzazione Cloud è in pausa mentre la contabilità locale continua normalmente.';
  }

  @override
  String cloudVersionHomeRecommendCloudDesc(String server, String target) {
    return 'Connesso a Cloud v$server. Aggiorna alla v$target+ per allinearti a questa versione dell’app.';
  }

  @override
  String cloudVersionHomePauseCloudDesc(String server, String target) {
    return 'Cloud v$server è sotto la minima v$target. La contabilità locale funziona e si sincronizzerà dopo l’aggiornamento.';
  }

  @override
  String cloudVersionHomeRecommendAppDesc(String server, String target) {
    return 'Il Cloud ora è v$server. Aggiorna l’app BeeCount alla v$target+ per restare allineato.';
  }

  @override
  String cloudVersionHomePauseAppDesc(String server, String target) {
    return 'Cloud v$server richiede l’app v$target+. La contabilità locale funziona e la sincronizzazione riprenderà dopo l’aggiornamento.';
  }

  @override
  String cloudVersionChipMinCloud(String version) {
    return 'Cloud min. v$version+';
  }

  @override
  String cloudVersionChipRecCloud(String version) {
    return 'Cloud cons. v$version+';
  }

  @override
  String cloudVersionChipMinApp(String version) {
    return 'App min. v$version+';
  }

  @override
  String cloudVersionChipRecApp(String version) {
    return 'App cons. v$version+';
  }

  @override
  String get cloudVersionRecheckAction => 'Ricontrolla';

  @override
  String get cloudVersionUpgradeGuideAction => 'Guida all’aggiornamento';

  @override
  String get cloudVersionGoUpdateAction => 'Aggiorna app';

  @override
  String get cloudVersionViewAction => 'Dettagli';

  @override
  String get cloudVersionDismissAction => 'Ho capito';

  @override
  String get cloudVersionUseOfflineAction => 'Usa offline';

  @override
  String get cloudVersionBadgeRecommend => 'Aggiornamento consigliato';

  @override
  String get cloudVersionBadgeOutdated => 'Non aggiornato';

  @override
  String get cloudVersionBadgeUpdateApp => 'Aggiorna app';

  @override
  String get cloudVersionSyncPausedCloud => 'Sincronizzazione in pausa · Aggiorna il Cloud';

  @override
  String get cloudVersionSyncPausedApp => 'Sincronizzazione in pausa · Aggiorna l’app';

  @override
  String get cloudVersionMatchedShort => 'Compatibile';

  @override
  String cloudVersionRecheckMatched(String version) {
    return 'Connesso a Cloud v$version, versioni compatibili';
  }

  @override
  String get cloudVersionRecheckStillMismatch => 'Le versioni non sono ancora compatibili. Aggiorna e riprova.';

  @override
  String get cloudVersionRecheckFailed => 'Impossibile raggiungere il server. Controlla la rete e riprova.';

  @override
  String cloudTestSuccessVersionMatched(String version) {
    return 'Connesso · BeeCount Cloud v$version (compatibile con l’app attuale)';
  }

  @override
  String cloudTestVersionRecommendCloud(String version, String target) {
    return 'Connesso a BeeCount Cloud v$version, sotto la versione consigliata v$target. È consigliato aggiornare il server, ma puoi comunque salvare e usarlo.';
  }

  @override
  String cloudTestVersionRequireCloud(String version, String target) {
    return 'Raggiunto BeeCount Cloud v$version, sotto la versione minima richiesta v$target. Aggiorna il server prima di sincronizzare.';
  }

  @override
  String cloudTestVersionRecommendApp(String version, String target) {
    return 'Connesso a BeeCount Cloud v$version. Questo server consiglia l’app BeeCount v$target+.';
  }

  @override
  String cloudTestVersionRequireApp(String version, String target) {
    return 'Raggiunto BeeCount Cloud v$version, che richiede l’app BeeCount v$target+. Aggiorna l’app prima di sincronizzare.';
  }

  @override
  String get accountsEmptyTitle => 'Tieni traccia di patrimonio e passività';

  @override
  String get accountsEmptyDescription => 'Aggiungi i tuoi conti di tutti i giorni per vedere patrimonio netto, andamento dei saldi e ripartizione per valuta.';

  @override
  String get accountsEmptyAction => 'Aggiungi il primo conto';

  @override
  String get headerSkinGroupCommunity => 'Collezione della community';

  @override
  String get headerSkinCommunityWoodblockLamp => 'Lanterna celadon';

  @override
  String get headerSkinCommunityHoneyJar => 'Miele al sole';

  @override
  String get headerSkinCommunityStarlitHive => 'Padiglione stellato';

  @override
  String get githubCommunityTitle => 'Community GitHub';

  @override
  String get githubRateLimitUpdateHint => 'Le richieste anonime alla GitHub API hanno raggiunto il limite di 60/ora. Aggiungi un token GitHub di sola lettura per portarlo a 5.000/ora.';

  @override
  String get githubConfigureTokenAction => 'Imposta token';

  @override
  String get githubAboutEntrySubtitleWithUpdate => 'Aggiungi un token di sola lettura per alzare i limiti degli aggiornamenti e sbloccare i riconoscimenti';

  @override
  String get githubAboutEntrySubtitleCommunityOnly => 'Collega un token di sola lettura per vedere contributi all’ecosistema e riconoscimenti';

  @override
  String get githubAboutEntryExpired => 'Token scaduto: tocca per aggiornarlo';

  @override
  String get githubUpdateBoostedSubtitle => 'Token GitHub attivo (5.000 rich./ora)';

  @override
  String get githubTokenSetupTitle => 'Personal Access Token (PAT)';

  @override
  String get githubTokenExpiredTitle => 'Token scaduto';

  @override
  String get githubTokenExpiredTag => 'Da aggiornare';

  @override
  String get githubQuotaAnonTag => 'Anonimo 60/h';

  @override
  String get githubTokenSetupDescWithUpdate => 'Inserisci un token GitHub senza permessi (sola lettura pubblica) per evitare i limiti 403 sugli aggiornamenti e verificare contributi e donazioni in tutti i repo BeeCount.';

  @override
  String get githubTokenSetupDescCommunityOnly => 'Inserisci un token GitHub senza permessi (sola lettura pubblica) per verificare i tuoi contributi nei repository BeeCount e sbloccare i riconoscimenti della community.';

  @override
  String githubTokenExpiredDesc(String token) {
    return 'Il token salvato $token è scaduto o è stato revocato. Sostituiscilo o cancellalo qui sotto.';
  }

  @override
  String get githubTokenInputLabel => 'Personal Access Token GitHub';

  @override
  String get githubTokenVerifyAndSave => 'Verifica e salva';

  @override
  String get githubTokenVerifying => 'Verifica in corso...';

  @override
  String get githubTokenVerifySuccess => 'Account GitHub verificato';

  @override
  String get githubTokenCreateAction => 'Crea';

  @override
  String get githubTokenSecurityNote => 'Salvato solo su questo dispositivo. Nessun permesso di scrittura richiesto. Mai sincronizzato nel cloud, esportato o registrato nei log.';

  @override
  String get githubTokenInvalidError => 'Token non valido o scaduto (HTTP 401/403). Controlla e riprova.';

  @override
  String get githubRateLimitedError => 'Raggiunto il limite di richieste della GitHub API. Riprova più tardi.';

  @override
  String get githubNetworkError => 'Impossibile raggiungere GitHub. Controlla la rete e riprova.';

  @override
  String get githubRefreshAction => 'Aggiorna';

  @override
  String get githubRefreshSuccess => 'Statistiche della community e quota aggiornate';

  @override
  String get githubBenefitsTitle => 'Cosa sblocchi';

  @override
  String get githubBenefitQuotaTitle => 'Quota API per il controllo aggiornamenti';

  @override
  String get githubBenefitReposTitle => 'Contributi all’ecosistema';

  @override
  String get githubBenefitReposValue => '6 repo collegati';

  @override
  String get githubBenefitDonationTitle => 'Riconoscimento delle donazioni';

  @override
  String get githubBenefitDonationValue => 'Verificato tramite l’elenco dei sostenitori';

  @override
  String get githubBenefitRewardsTitle => 'Riconoscimenti e skin della community';

  @override
  String get githubBenefitRewardsValue => 'Aureola · Skin · Sigillo sui poster';

  @override
  String get githubStarredMain => 'Stella data a BeeCount';

  @override
  String get githubNotStarredMain => 'Nessuna stella ancora';

  @override
  String get githubApiQuotaLabel => 'Limite API (si azzera ogni ora)';

  @override
  String get githubContributionsTitle => 'Contributi all’ecosistema';

  @override
  String githubReposCoverage(int active, int total) {
    return '$active / $total repo';
  }

  @override
  String get githubStatCommits => 'Commit';

  @override
  String get githubStatMergedPrs => 'PR unite';

  @override
  String get githubStatIssues => 'Issue';

  @override
  String get githubContributionsEmpty => 'Ancora nessun commit, PR o issue trovato nei repository BeeCount.';

  @override
  String get githubDonationTitle => 'Sostegno al progetto';

  @override
  String get githubDonationVerified => 'Verificato';

  @override
  String get githubDonationThanks => 'Grazie per sostenere BeeCount: ogni contributo aiuta il progetto a crescere con costanza.';

  @override
  String get githubMaintainerHonorNote => 'Privilegio del manutentore: tutti i riconoscimenti di Co-creatore dell’alveare e tutte le skin della community sbloccati.';

  @override
  String githubDonationNotFound(String login) {
    return '@$login non è ancora nell’elenco dei sostenitori.';
  }

  @override
  String get githubDonationRegisterAction => 'Hai donato? Registrati su GitHub';

  @override
  String get githubRewardsTitle => 'Premi della community';

  @override
  String githubRewardsOpenSkins(int count) {
    return 'Vedi skin ($count)';
  }

  @override
  String get githubRewardHaloTitle => 'Aureola e badge sull’avatar';

  @override
  String get githubRewardHaloDesc => 'Mostra l’anello d’onore e il badge nella schermata Io';

  @override
  String get githubRewardGreetingTitle => 'Sottotitolo di saluto della community';

  @override
  String get githubRewardGreetingDesc => 'Sostituisce lo slogan predefinito di Io con un ringraziamento personale';

  @override
  String get githubRewardPosterChopTitle => 'Sigillo d’inchiostro sui poster';

  @override
  String get githubRewardPosterChopDesc => 'Applica il tuo sigillo minimalista in xilografia alle schede condivise e ai resoconti annuali esportati';

  @override
  String get githubRewardPosterChopPreview => 'Anteprima sui poster esportati';

  @override
  String get githubCurrentTokenLabel => 'Token salvato (solo locale)';

  @override
  String get githubUnbindAction => 'Scollega';

  @override
  String get githubUnbindTitle => 'Scollega token GitHub';

  @override
  String get githubUnbindMessage => 'Rimuove il token salvato sul dispositivo e azzera le skin della community o le decorazioni d’onore attive.';

  @override
  String get githubUnbindConfirm => 'Scollega';

  @override
  String get githubUnboundToast => 'Token GitHub cancellato';

  @override
  String get githubSkinLockedHintIOS => 'Esclusiva per i riconoscimenti della community';

  @override
  String get githubSkinUnlockAction => 'Sblocca nella community';

  @override
  String get githubTierCoCreator => 'Co-creatore dell’alveare';

  @override
  String get githubTierCoreContributor => 'Ape centrale';

  @override
  String get githubTierBuilder => 'Costruttore dell’alveare';

  @override
  String get githubTierHiveGuardian => 'Guardiano dell’alveare';

  @override
  String get githubTierGoldPatron => 'Mecenate d’oro';

  @override
  String get githubTierSupporter => 'Sostenitore';

  @override
  String get githubTierStargazer => 'Stargazer';

  @override
  String githubGreetingMaintainer(String login) {
    return 'Creatore di BeeCount · @$login';
  }

  @override
  String githubGreetingCoCreator(int commits, String amount) {
    return 'Co-creatore di BeeCount · $commits commit · ¥$amount di sostegno';
  }

  @override
  String githubGreetingContributor(int commits, int prs) {
    return 'Grazie per il contributo · $commits commit · $prs PR';
  }

  @override
  String githubGreetingSupporter(String tier) {
    return 'Grazie per il tuo caloroso sostegno · $tier';
  }

  @override
  String get githubGreetingStargazer => 'Grazie per la stella a BeeCount';

  @override
  String get mineProfileBindGitHub => 'Collega GitHub';

  @override
  String get mineProfileBindGitHubSubtitle => 'Sblocca badge open source, aureole e skin';

  @override
  String get githubHonorTiersAction => 'Livelli d’onore';

  @override
  String get githubHonorTiersTitle => 'Livelli d’onore della community';

  @override
  String get githubHonorTiersSubtitle => 'Si ottengono con contributi al codice e sostegno al progetto; sbloccano aureole, badge, sigilli sui poster e skin.';

  @override
  String get githubHonorTierCurrentHighest => 'Attuale · Livello massimo';

  @override
  String get githubHonorTierCurrent => 'Livello attuale';

  @override
  String get githubHonorTierUnlocked => 'Sbloccato';

  @override
  String get githubHonorRuleStargazer => 'Metti una stella al repo principale TNT-Likely/BeeCount';

  @override
  String get githubHonorRuleBuilder => '≥1 commit o ≥1 PR unita nei 6 repo dell’ecosistema (issue escluse)';

  @override
  String get githubHonorRuleCoreContributor => '≥5 PR unite, ≥20 commit o codice in ≥2 repo';

  @override
  String get githubHonorRuleSupporter => 'Sostegno totale > ¥0 (verificato nell’elenco dei sostenitori)';

  @override
  String get githubHonorRuleGoldPatron => 'Sostegno totale ≥ ¥50';

  @override
  String get githubHonorRuleHiveGuardian => 'Sostegno totale ≥ ¥150';

  @override
  String get githubHonorRuleCoCreator => 'Sia contributi al codice sia sostegno, oppure manutentore del progetto (livello massimo)';

  @override
  String get githubHonorRewardStargazer => 'Anello di stelle puntinato · Badge Stargazer';

  @override
  String get githubHonorRewardCode => 'Aureola celadon/indaco · Skin Lanterna celadon · Sigillo da contributore';

  @override
  String get githubHonorRewardDonation => 'Aureola oro ambra · Skin Miele al sole · Sigillo da sostenitore';

  @override
  String get githubHonorRewardCoCreator => 'Aureola a doppia corona · Tutte e 3 le skin da collezione · Sigillo vermiglio da co-creatore';

  @override
  String get v4InsightsCustomRangeTitle => 'Intervallo personalizzato';

  @override
  String get v4InsightsCustomPresets => 'Scelte rapide';

  @override
  String get v4InsightsCustomDates => 'Data di inizio e fine';

  @override
  String get v4InsightsCustomStartDate => 'Data di inizio';

  @override
  String get v4InsightsCustomEndDate => 'Data di fine';

  @override
  String get v4InsightsCustomApply => 'Applica';

  @override
  String get v4InsightsPresetLast7Days => 'Ultimi 7 g';

  @override
  String get v4InsightsPresetLast30Days => 'Ultimi 30 g';

  @override
  String get v4InsightsPresetThisQuarter => 'Questo trimestre';

  @override
  String get v4InsightsPresetLastQuarter => 'Trimestre scorso';

  @override
  String get v4InsightsPresetLast6Months => 'Ultimi 6 mesi';

  @override
  String get v4InsightsPresetLastYear => 'Ultimo anno';

  @override
  String v4InsightsCustomSpanDays(int count) {
    return '$count giorni';
  }

  @override
  String v4InsightsCustomHintDay(int count) {
    return '$count giorni · Andamento giornaliero';
  }

  @override
  String v4InsightsCustomHintMonth(int count) {
    return '$count giorni · Andamento mensile';
  }

  @override
  String v4InsightsCustomHintYear(int count) {
    return '$count giorni · Andamento annuale';
  }

  @override
  String get v4InsightsCustomInvalidOrder => 'La data di inizio non può essere dopo quella di fine';

  @override
  String get v4InsightsCustomFutureDate => 'La data di fine non può essere dopo oggi';

  @override
  String get v4InsightsBucketDay => 'Giornaliero';

  @override
  String get v4InsightsBucketMonth => 'Mensile';

  @override
  String get v4InsightsBucketYear => 'Annuale';

  @override
  String get v4InsightsAverageCustomDays => 'Usa i giorni trascorsi nell’intervallo personalizzato fino a oggi, compresi quelli senza registrazioni. Le date future sono escluse.';

  @override
  String get v4InsightsCustomPosterSubtitle => 'Riepilogo dell’intervallo personalizzato';

  @override
  String get pollEntryTitle => 'Sondaggi sul prodotto';

  @override
  String pollEntryPendingMulti(int count) {
    return '$count sondaggi attivi · Dicci la tua';
  }

  @override
  String get pollEntryAllCompleted => 'Tutti i sondaggi completati · Consultali quando vuoi';

  @override
  String get pollBadgeOngoing => 'Attivo';

  @override
  String pollBadgePendingCount(int count) {
    return '$count da votare';
  }

  @override
  String get pollBadgePending => 'Aperto';

  @override
  String get pollBadgeVoted => 'Votato';

  @override
  String get pollBannerAction => 'Vota';

  @override
  String pollBannerMetaMulti(int count) {
    return 'Sondaggio ufficiale · $count attivi';
  }

  @override
  String get pollBannerMetaLongTerm => 'Sondaggio ufficiale · Sempre aperto';

  @override
  String pollBannerMetaDeadline(String date) {
    return 'Sondaggio ufficiale · Chiude il $date';
  }

  @override
  String pollSheetTitle(int count) {
    return 'Sondaggi attivi ($count)';
  }

  @override
  String get pollMetaLongTerm => 'Sempre aperto';

  @override
  String pollMetaDeadline(String date) {
    return 'Chiude il $date';
  }

  @override
  String get pollLoadFailed => 'Impossibile caricare il sondaggio. Controlla la rete o aprilo nel browser.';

  @override
  String get creditStatementDueTitle => 'Estratto conto da pagare';

  @override
  String creditStatementBilledRange(String range) {
    return '$range · Addebitato';
  }

  @override
  String creditStatementDatesShort(String billingDate, String dueDate) {
    return 'Estratto $billingDate · Scadenza $dueDate';
  }

  @override
  String creditStatementBillDateOnly(String billingDate) {
    return 'Estratto $billingDate';
  }

  @override
  String creditStatementDatesMonthly(int billingDay, int dueDay) {
    return 'Giorno estratto conto $billingDay · Giorno scadenza $dueDay';
  }

  @override
  String creditStatementBillingDayOnly(int billingDay) {
    return 'Giorno estratto conto $billingDay';
  }

  @override
  String creditStatementDaysLeft(int days) {
    return 'Ancora $days g';
  }

  @override
  String get creditStatementDueTodayShort => 'Scade oggi';

  @override
  String get creditStatementPaidOff => 'Saldato';

  @override
  String get creditStatementDetailsShort => 'Dettagli';

  @override
  String creditStatementUnbilledHint(String amount) {
    return 'Spese non ancora addebitate $amount (ciclo successivo)';
  }

  @override
  String get creditStatementNoUnbilledHint => 'Nessuna nuova spesa non addebitata dalla data dell’estratto conto';

  @override
  String get creditStatementRuleButton => 'Regola';

  @override
  String get creditStatementExpandBreakdown => 'Mostra dettaglio dell’estratto conto';

  @override
  String get creditStatementCollapseBreakdown => 'Nascondi dettaglio dell’estratto conto';

  @override
  String get creditStatementCarryover => 'Riporto precedente';

  @override
  String get creditStatementOpeningOverpayment => 'Credito iniziale';

  @override
  String get creditStatementCycleExpense => 'Spese del ciclo';

  @override
  String get creditStatementCashOutSublabel => 'Include anticipi di contante / trasferimenti in uscita';

  @override
  String get creditStatementCashOutBadge => 'Segnato';

  @override
  String get creditStatementCycleRefund => 'Rimborsi del ciclo';

  @override
  String get creditStatementCycleRepayment => 'Pagamenti del ciclo';

  @override
  String get creditStatementTotalDue => 'Totale estratto conto da pagare';

  @override
  String get creditStatementRuleSummaryPrefix => 'Regola: ';

  @override
  String get creditStatementRuleModify => 'Modifica';

  @override
  String get creditStatementDisclaimer => 'Stima basata sui movimenti registrati e sul giorno dell’estratto conto. Spese e pagamenti successivi all’estratto passano al ciclo seguente; fai riferimento all’estratto conto della banca.';

  @override
  String get creditStatementLoadFailed => 'Impossibile caricare l’estratto conto';

  @override
  String get creditStatementLoadFailedDetail => 'Il debito totale non cambia. Riprova per ricalcolare il ciclo di fatturazione locale.';

  @override
  String get creditBillingDayRuleTitle => 'Movimenti nel giorno dell’estratto conto';

  @override
  String get creditBillingDayRuleNextCycle => 'Ciclo successivo (predefinito)';

  @override
  String get creditBillingDayRuleCurrentCycle => 'Ciclo attuale';

  @override
  String get creditBillingDayRuleNextCycleShort => 'Il giorno dell’estratto conto va nel ciclo successivo';

  @override
  String get creditBillingDayRuleCurrentCycleShort => 'Il giorno dell’estratto conto va nel ciclo attuale';

  @override
  String get creditBillingDayRuleNeedDay => 'Seleziona prima un giorno dell’estratto conto per configurare l’attribuzione dello stesso giorno.';

  @override
  String creditBillingDayRuleNextCycleDesc(int day) {
    return 'I movimenti del giorno $day vanno nel ciclo di fatturazione successivo (standard per la maggior parte delle banche).';
  }

  @override
  String creditBillingDayRuleCurrentCycleDesc(int day) {
    return 'I movimenti del giorno $day vanno nel ciclo di fatturazione attuale.';
  }

  @override
  String get creditDetailLimitAndAccount => 'Fido e conto';

  @override
  String get creditDetailAccountInfo => 'Informazioni sul conto';

  @override
  String creditDetailUsedPercent(String percent) {
    return '$percent usato';
  }

  @override
  String get creditDetailTotalDebtNetWorth => 'Debito totale (nel patrimonio netto)';

  @override
  String get creditDetailOverpaymentNetWorth => 'Pagamento in eccesso (nel patrimonio netto)';

  @override
  String get creditDetailUnbilledNextCycle => 'Non addebitato (ciclo successivo)';

  @override
  String get creditDetailUnbilledLabel => 'Non addebitato';

  @override
  String get creditDetailUnbilledNone => 'Nessuno';

  @override
  String get creditDetailTotalDebtLabel => 'Debito totale';

  @override
  String get creditDetailCardNoteLabel => 'Nota';

  @override
  String get creditDetailPaymentDueLabel => 'Da pagare';

  @override
  String get creditDetailSetBillingDayPrompt => 'Imposta un giorno dell’estratto conto per calcolare l’importo da pagare';

  @override
  String get creditDetailSetBillingDayAction => 'Imposta';

  @override
  String get creditDetailEstimateFootnote => 'Credito disponibile e importo da pagare sono stimati dai movimenti registrati; fai riferimento all’estratto conto della banca.';

  @override
  String get creditDetailStatementFootnote => 'Stima basata sui movimenti registrati; fai riferimento all’estratto conto della banca.';

  @override
  String get creditDetailStatementFallbackError => 'Impossibile caricare l’estratto conto; mostro il debito totale';

  @override
  String creditDetailDatesCompact(int billingDay, int dueDay) {
    return 'Estratto il giorno $billingDay · Scadenza il giorno $dueDay';
  }

  @override
  String creditDetailBillingDayCompact(int billingDay) {
    return 'Estratto il giorno $billingDay';
  }

  @override
  String get creditDetailRuleCurrentPill => 'Giorno estratto nel ciclo attuale';

  @override
  String creditDetailPaymentDayCountdown(int day, String countdown) {
    return 'Giorno $day · $countdown';
  }

  @override
  String get creditCardBillingDayRequired => 'Seleziona un giorno dell’estratto conto';

  @override
  String get creditCardPaymentDueDayRequired => 'Seleziona un giorno di scadenza del pagamento';

  @override
  String get creditCardDaysSoftHint => 'Aggiungi i giorni dell’estratto conto e di scadenza per attivare l’estratto attuale e i promemoria di pagamento';

  @override
  String get creditDetailBillingDayMissingTitle => 'Giorno estratto conto non impostato · Estratto disattivato';

  @override
  String get creditDetailBillingDayMissingBody => 'Viene mostrato solo il debito totale. Aggiungi i giorni dell’estratto conto e di scadenza per calcolare l’importo da pagare e attivare i promemoria.';

  @override
  String get creditDetailPaymentDueMissingTitle => 'Giorno di scadenza non impostato · Promemoria disattivati';

  @override
  String get creditDetailPaymentDueMissingBody => 'Aggiungi un giorno di scadenza del pagamento per mostrare il conto alla rovescia e attivare i promemoria.';

  @override
  String get creditListBillingDayMissingTag => 'Imposta giorno estratto ›';

  @override
  String get creditListPaymentDueMissingTag => 'Imposta giorno scadenza ›';

  @override
  String categoryPickerUseParent(String name) {
    return 'Usa \"$name\"';
  }

  @override
  String get analyticsCategoryUnspecified => 'Non specificata';

  @override
  String get categoryDetailBackToFamily => 'Vedi tutte';

  @override
  String get categoryDetailDirectOnlyHint => 'Solo movimenti diretti';

  @override
  String get updateBannerAction => 'Aggiorna';

  @override
  String updateAvailablePill(String version) {
    return 'Nuova $version';
  }

  @override
  String get agentRecordNotSaved => 'Questo movimento non è stato salvato. Riprova.';

  @override
  String get aiCloudConsentRequired => 'Scegli un fornitore cloud in Impostazioni AI e acconsenti alla condivisione dei dati.';

  @override
  String get aiOnDeviceProvider => 'Sul dispositivo';

  @override
  String aiOnDeviceModelSize(String size) {
    return 'Modello di testo · circa $size';
  }

  @override
  String aiOnDeviceBaseSize(String size) {
    return 'Modello base · circa $size';
  }

  @override
  String get aiOnDeviceBaseRemoveConfirm => 'Rimuovere il modello base sospende la comprensione di testo e immagini sul dispositivo. Scaricalo di nuovo per riprendere.';

  @override
  String get aiOnDeviceVisionTitle => 'Estensione visione';

  @override
  String aiOnDeviceVisionSize(String size) {
    return 'Circa $size · richiede il modello base';
  }

  @override
  String get aiOnDeviceVisionNeedsBase => 'Scarica prima il modello base.';

  @override
  String get aiOnDeviceVisionDownload => 'Scarica estensione visione';

  @override
  String get aiOnDeviceVisionTest => 'Prova la comprensione delle immagini';

  @override
  String get aiOnDeviceVisionTestPassed => 'Prova superata. Il modello sul dispositivo ha riconosciuto l’immagine di esempio.';

  @override
  String get aiOnDeviceVisionRemove => 'Rimuovi estensione visione';

  @override
  String get aiOnDeviceVisionRemoveConfirm => 'Rimuovere l’estensione visione sospende la comprensione delle immagini sul dispositivo. Scaricala di nuovo per riprendere.';

  @override
  String get aiOnDeviceVisionChooseHint => 'Scegli Sul dispositivo in Comprensione immagini per riconoscere le spese offline.';

  @override
  String get aiOnDeviceVisionRecovery => 'La comprensione delle immagini sul dispositivo non è disponibile. Controlla modello base ed estensione visione in Impostazioni AI, oppure scegli un altro fornitore per le immagini.';

  @override
  String get aiOnDeviceInvalidImage => 'Impossibile leggere questa immagine. Scegline un’altra e riprova.';

  @override
  String aiOnDeviceSpeechSize(String size) {
    return 'Modello vocale · circa $size';
  }

  @override
  String get aiOnDeviceSpeechDownload => 'Scarica modello vocale';

  @override
  String get aiOnDeviceSpeechTest => 'Prova la trascrizione vocale';

  @override
  String aiOnDeviceSpeechTestPassed(String transcript) {
    return 'Trascrizione di esempio: $transcript';
  }

  @override
  String get aiOnDeviceSpeechRemove => 'Rimuovi modello vocale';

  @override
  String get aiOnDeviceSpeechRemoveConfirm => 'Rimuovere il modello vocale sospende la trascrizione sul dispositivo. Scaricalo di nuovo per riprendere.';

  @override
  String get aiOnDeviceSpeechChooseHint => 'Seleziona Sul dispositivo in Associazione funzionalità → Da voce a testo. Seleziona Sul dispositivo anche per Chat testuale per registrare le spese completamente offline.';

  @override
  String get aiOnDeviceSpeechRecovery => 'La trascrizione sul dispositivo non è disponibile. Controlla il modello vocale in Impostazioni AI o seleziona un altro fornitore vocale.';

  @override
  String get aiOnDeviceInvalidAudio => 'Impossibile leggere la registrazione. Registra un nuovo audio.';

  @override
  String get aiOnDevicePending => 'Download necessario';

  @override
  String get aiOnDeviceDownloading => 'Download del modello';

  @override
  String get aiOnDevicePaused => 'Download in pausa';

  @override
  String get aiOnDeviceVerifying => 'Verifica del file del modello';

  @override
  String get aiOnDeviceReady => 'Pronto';

  @override
  String get aiOnDeviceDownloadFailed => 'Download interrotto. Controlla la connessione e riprova.';

  @override
  String get aiOnDeviceIntegrityFailed => 'Verifica del modello non riuscita. Scarica di nuovo il modello.';

  @override
  String get aiOnDeviceStorageFailed => 'Impossibile accedere al modello. Controlla lo spazio disponibile e riprova.';

  @override
  String get aiOnDeviceDownload => 'Scarica modello';

  @override
  String get aiOnDeviceResume => 'Riprendi download';

  @override
  String get aiOnDevicePause => 'Pausa';

  @override
  String get aiOnDeviceRemove => 'Rimuovi modello';

  @override
  String get aiOnDeviceRemoveConfirm => 'Rimuovere il modello libera spazio. Se hai selezionato Sul dispositivo, scaricalo di nuovo per continuare o scegli un altro fornitore.';

  @override
  String get aiOnDeviceTest => 'Prova modello';

  @override
  String get aiOnDeviceTestPassed => 'Prova superata. Il modello sul dispositivo ha completato la chiamata di strumento di esempio.';

  @override
  String get aiOnDeviceDownloadHint => 'Una volta installato, il modello può usare la chat testuale offline.';

  @override
  String get aiOnDeviceChooseHint => 'Seleziona Sul dispositivo in Associazione funzionalità → Chat testuale per usare questo modello nell’assistente AI.';

  @override
  String get aiOnDeviceUnsupported => 'I modelli sul dispositivo non sono disponibili su questo dispositivo o in questa versione dell’app.';

  @override
  String get aiOnDeviceRecovery => 'Il modello sul dispositivo non è disponibile. Controlla il modello in Impostazioni AI o seleziona un altro fornitore di testo.';

  @override
  String get aiOnDeviceContextTooLong => 'Questa conversazione è troppo lunga per il modello sul dispositivo. Accorcia la richiesta o inizia una nuova chat.';

  @override
  String get aiOnDeviceTimedOut => 'Il modello sul dispositivo ha impiegato troppo tempo. Riprova.';

  @override
  String get aiOnDeviceFailed => 'Il modello sul dispositivo non è riuscito a completare la richiesta. Riprova.';

  @override
  String get aiOnDeviceSourceTitle => 'Fonte del download';

  @override
  String aiOnDeviceSourceRow(String source) {
    return '$source · passa al sito successivo se uno non è raggiungibile';
  }

  @override
  String get aiOnDeviceSourceAutomatic => 'Automatica';

  @override
  String get aiOnDeviceSourceAutomaticHint => 'Usa il sito che ha funzionato l’ultima volta';

  @override
  String get aiOnDeviceSourceModelScope => 'ModelScope';

  @override
  String get aiOnDeviceSourceModelScopeHint => 'Raggiungibile dalla Cina continentale senza proxy';

  @override
  String get aiOnDeviceSourceHuggingFace => 'Hugging Face';

  @override
  String get aiOnDeviceSourceHuggingFaceHint => 'Dove gli autori del modello pubblicano i file';

  @override
  String aiOnDeviceConnectingSource(String source) {
    return 'Connessione a $source…';
  }

  @override
  String aiOnDeviceDownloadSource(String source) {
    return 'Fonte: $source';
  }

  @override
  String get smartBillingGroupAiAndTasks => 'AI e attività';

  @override
  String get smartBillingGroupExecution => 'Riconoscimento e salvataggio';

  @override
  String get smartBillingGroupAutomation => 'Automazione di sistema';

  @override
  String get smartBillingGroupPreferences => 'Preferenze di registrazione';

  @override
  String get smartBillingGroupGuide => 'Guida all’uso';

  @override
  String get smartBillingGuideAccordionTitle => 'Come attivarla';

  @override
  String get smartBillingGuideAccordionSubtitle => 'Tieni premuto il pulsante \"Aggiungi\" in basso per fotocamera, galleria o voce';

  @override
  String get smartBillingBackgroundModeTitle => 'Esegui in silenzio in background';

  @override
  String get smartBillingBackgroundModeDesc => 'Torna subito indietro dopo aver scelto i file o parlato; ricevi una notifica quando ha finito';

  @override
  String get smartBillingReviewModeTitle => 'Controlla prima di salvare';

  @override
  String get smartBillingReviewModeDesc => 'Il salvataggio automatico è attivo di default; attiva questa opzione per tenere i risultati dell’AI nel Centro attività da controllare';

  @override
  String get smartBillingModeSummaryDefault => 'Attivo: In primo piano · Salvataggio automatico (predefinito)\nAttende in una finestra e salva da solo; tocca \"Background\" se ci mette troppo.';

  @override
  String get smartBillingModeSummaryBgAuto => 'Attivo: Background · Salvataggio automatico\nTorna subito indietro e salva in background con una notifica; gli errori restano da riprovare nel Centro attività.';

  @override
  String get smartBillingModeSummaryFgReview => 'Attivo: In primo piano · Controlla prima di salvare\nApre l’editor completo per una singola spesa, o il Centro attività per più spese, prima di scrivere nel registro.';

  @override
  String get smartBillingModeSummaryBgReview => 'Attivo: Background · Controlla prima di salvare\nNon blocca mai l’interfaccia; ti avvisa quando scontrini/trascrizioni sono pronti da controllare e confermare nel Centro attività.';

  @override
  String get smartBillingAiStatusEnabled => 'Attivata';

  @override
  String get smartBillingAiStatusDisabled => 'Disattivata';

  @override
  String get smartBillingAutoStatusOn => 'Sì';

  @override
  String get smartBillingAutoStatusOff => 'No';

  @override
  String get aiTaskCenterTitle => 'Centro attività AI';

  @override
  String get aiTaskCenterSubtitle => 'Avanzamento in background, conferme in sospeso e cronologia di 7 giorni';

  @override
  String aiTaskBadgePending(int count) {
    return '$count da controllare';
  }

  @override
  String aiTaskBadgeRunning(int count) {
    return '$count in corso';
  }

  @override
  String aiTaskBadgeFailed(int count) {
    return '$count non riuscite';
  }

  @override
  String get aiTaskBadgeHistory => 'Cronologia 7 giorni';

  @override
  String get aiTaskTabPending => 'Da controllare';

  @override
  String get aiTaskTabRunning => 'In corso';

  @override
  String get aiTaskTabAnomaly => 'Problemi';

  @override
  String get aiTaskTabDone => 'Fatte';

  @override
  String aiTaskHomeBannerPendingTitle(int count) {
    return '$count spese AI da confermare';
  }

  @override
  String get aiTaskHomeBannerPendingDetail => 'Tocca per controllare scontrino o trascrizione e salvare';

  @override
  String aiTaskHomeBannerPendingWithRunning(int runningCount) {
    return 'Altre $runningCount in corso in background';
  }

  @override
  String aiTaskHomeBannerRunningTitle(int count) {
    return 'Riconoscimento AI in background ($count)';
  }

  @override
  String aiTaskHomeBannerRunningDetail(String source) {
    return '$source · Puoi continuare a usare l’app';
  }

  @override
  String aiTaskHomeBannerFailedTitle(int count) {
    return '$count attività AI richiedono attenzione';
  }

  @override
  String get aiTaskHomeBannerFailedDetail => 'Riprova o registra a mano con lo scontrino originale';

  @override
  String get aiTaskHomeBannerGoReview => 'Controlla';

  @override
  String get aiTaskHomeBannerView => 'Vedi';

  @override
  String get aiTaskSourceImage => 'Galleria';

  @override
  String get aiTaskSourceCamera => 'Fotocamera';

  @override
  String get aiTaskSourceVoice => 'Voce';

  @override
  String get aiTaskSourceScreenshot => 'Screenshot';

  @override
  String get aiTaskSourceShare => 'Immagine condivisa';

  @override
  String get aiTaskSourceShortcut => 'Comando rapido';

  @override
  String aiTaskStageQueued(int ahead) {
    return 'In coda ($ahead prima)';
  }

  @override
  String get aiTaskStagePreparing => 'Preparazione dell’input…';

  @override
  String get aiTaskStageTranscribing => 'Trascrizione dell’audio…';

  @override
  String get aiTaskStageInferring => 'Estrazione dei dettagli della spesa…';

  @override
  String get aiTaskStageMatching => 'Abbinamento di categoria e conto…';

  @override
  String get aiTaskRunningHintReview => 'I risultati ti aspetteranno in Da controllare; puoi lasciare questa pagina';

  @override
  String get aiTaskRunningHintAuto => 'Salverà da solo e ti avviserà; puoi lasciare questa pagina';

  @override
  String get aiTaskQueueSerialHint => 'Esegue una alla volta per non esaurire la memoria del dispositivo';

  @override
  String get aiTaskEvidenceImageTitle => 'Scontrino originale salvato sul dispositivo';

  @override
  String get aiTaskEvidenceImageSubtitle => 'Tocca per vederlo · Allegato automaticamente al salvataggio';

  @override
  String get aiTaskEvidenceImageNoAttach => 'Tocca per vedere l’immagine originale';

  @override
  String get aiTaskEvidenceVoiceSubtitle => 'Trascrizione vocale · Verifica prima di salvare';

  @override
  String get aiTaskEvidenceTextSubtitle => 'Testo originale del comando rapido';

  @override
  String get aiTaskWarningFallbackCategory => 'Categoria di ripiego';

  @override
  String get aiTaskWarningMissingAccount => 'Nessun conto corrispondente';

  @override
  String get aiTaskWarningMissingRate => 'Nessun cambio locale (1:1)';

  @override
  String get aiTaskWarningPossibleDuplicate => 'Possibile duplicato';

  @override
  String get aiTaskWarningLedgerMissing => 'Registro di destinazione rimosso: modifica';

  @override
  String get aiTaskActionConfirm => 'Conferma';

  @override
  String aiTaskActionConfirmSelected(int count) {
    return 'Conferma ($count)';
  }

  @override
  String get aiTaskActionConfirmAll => 'Conferma tutte';

  @override
  String get aiTaskActionEdit => 'Modifica';

  @override
  String get aiTaskActionDiscard => 'Ignora';

  @override
  String get aiTaskActionDiscardGroup => 'Ignora tutte';

  @override
  String get aiTaskActionCancel => 'Annulla';

  @override
  String get aiTaskActionRetry => 'Riprova';

  @override
  String get aiTaskActionManualBook => 'Registra a mano';

  @override
  String get aiTaskActionDelete => 'Elimina';

  @override
  String get aiTaskActionClearDone => 'Cancella cronologia';

  @override
  String get aiTaskActionMoveToBackground => 'Esegui in background';

  @override
  String get aiTaskActionViewOriginal => 'Vedi immagine';

  @override
  String aiTaskBatchSummary(int count) {
    return '$count selezionate da confermare';
  }

  @override
  String get aiTaskBatchSub => 'Salva nel registro e sincronizza subito';

  @override
  String get aiTaskConfirmAllDialogTitle => 'Confermare tutte le spese in sospeso?';

  @override
  String aiTaskConfirmAllDialogBody(int count) {
    return '$count bozze in sospeso verranno scritte nel registro e sincronizzate.';
  }

  @override
  String get aiTaskStatusFailedBadge => 'Non riuscita';

  @override
  String get aiTaskStatusNoBillBadge => 'Nessuna spesa rilevata';

  @override
  String get aiTaskStatusConfirmedBadge => 'Confermata';

  @override
  String get aiTaskStatusAutoBookedBadge => 'Salvata in automatico';

  @override
  String get aiTaskStatusDiscardedBadge => 'Ignorata';

  @override
  String get aiTaskStatusCancelledBadge => 'Annullata';

  @override
  String get aiTaskNoBillReason => 'In questo input non è stato rilevato nessun pagamento valido';

  @override
  String get aiTaskDoneRetentionHint => 'Conservate sul dispositivo per 7 giorni, poi eliminate in automatico';

  @override
  String aiTaskBookedBills(int count) {
    return 'Transactions saved · $count';
  }

  @override
  String get aiTaskEmptyPendingTitle => 'Niente da controllare';

  @override
  String get aiTaskEmptyPendingDescReview => 'Le bozze riconosciute dall’AI compariranno qui per conferma o modifica rapida.';

  @override
  String get aiTaskEmptyPendingDescAuto => 'È attivo il salvataggio automatico. Attiva \"Controlla prima di salvare\" in Registrazione intelligente per tenere qui i risultati.';

  @override
  String get aiTaskEmptyRunningTitle => 'Nessun riconoscimento in corso';

  @override
  String get aiTaskEmptyRunningDesc => 'Attiva \"Esegui in silenzio in background\" per mettere in coda il riconoscimento di immagini o voce senza bloccare l’interfaccia.';

  @override
  String get aiTaskEmptyAnomalyTitle => 'Nessun problema';

  @override
  String get aiTaskEmptyAnomalyDesc => 'Le voci scadute, non riuscite o non riconosciute restano qui per riprovare o registrarle a mano.';

  @override
  String get aiTaskEmptyDoneTitle => 'Nessuna cronologia negli ultimi 7 giorni';

  @override
  String get aiTaskEmptyDoneDesc => 'Le attività confermate, salvate in automatico e ignorate restano sul dispositivo per 7 giorni.';

  @override
  String get aiTaskToastQueuedReview => 'In coda in background; i risultati ti aspetteranno da controllare';

  @override
  String get aiTaskToastQueuedAuto => 'In coda in background; salverà da solo e ti avviserà';

  @override
  String aiTaskToastConfirmedCount(int count) {
    return 'Salvate $count spese';
  }

  @override
  String aiTaskToastConfirmedPartial(int confirmed, int skipped) {
    return 'Salvate $confirmed, saltate $skipped che richiedono attenzione';
  }

  @override
  String get aiTaskToastDiscarded => 'Ignorata ed eliminati i file temporanei';

  @override
  String get aiTaskToastRetried => 'Rimessa in coda per il riconoscimento';

  @override
  String get aiTaskToastRetryMediaMissing => 'Il file originale non è più disponibile';

  @override
  String get aiTaskToastCancelled => 'Riconoscimento annullato';

  @override
  String get aiTaskToastDoneCleared => 'Cronologia cancellata';

  @override
  String aiTaskToastPendingReady(int count) {
    return 'AI terminata: $count spese pronte da controllare';
  }

  @override
  String aiTaskToastAutoBooked(String amount) {
    return 'Salvata in automatico in background: $amount';
  }

  @override
  String get aiTaskToastFailed => 'Riconoscimento in background non riuscito; riprova nel Centro attività';

  @override
  String aiTaskEditorBannerVoice(String text) {
    return 'Trascrizione: $text';
  }

  @override
  String aiTaskEditorBannerImage(String source) {
    return 'Scontrino da $source allegato automaticamente al salvataggio';
  }

  @override
  String aiTaskEditorBannerText(String text) {
    return 'Testo di origine: $text';
  }

  @override
  String get aiTaskNotifyChannelName => 'Attività di riconoscimento AI';

  @override
  String get aiTaskNotifyChannelDesc => 'Avanzamento AI in background, controlli in sospeso e risultati dei salvataggi automatici';

  @override
  String get aiTaskBgServiceTitle => 'BeeCount sta riconoscendo le spese';

  @override
  String aiTaskBgServiceBody(int count) {
    return '$count attività rimaste nella coda in background';
  }

  @override
  String aiTaskNotifyPendingTitle(int count) {
    return '$count spese AI da confermare';
  }

  @override
  String aiTaskNotifyPendingBody(String amount, String note) {
    return '$amount · $note. Tocca per controllare nel Centro attività';
  }

  @override
  String get aiTaskNotifyTapToReview => 'Tocca per controllare nel Centro attività AI';

  @override
  String get aiTaskNotifyIosPausedTitle => 'Riconoscimento in background in pausa';

  @override
  String get aiTaskNotifyIosPausedBody => 'Apri BeeCount per riprendere in automatico le attività AI rimaste';

  @override
  String get aiTaskErrorInterrupted => 'Interrotta mentre l’app era chiusa. Tocca Riprova per rieseguirla.';

  @override
  String get aiTaskErrorMediaMissing => 'Manca l’immagine o il file audio originale';

  @override
  String get aiTaskAccountUnmatched => 'Nessun conto';

  @override
  String get storageAiTaskCache => 'Cache delle attività AI';

  @override
  String storageClearAiTaskCacheMessage(String size) {
    return 'Elimina i file delle attività AI finite o scadute ($size). Le attività in corso e in sospeso restano al sicuro.';
  }

  @override
  String get accountTypeDeposit => 'Deposito vincolato';

  @override
  String get loanOverpayment => 'Pagamento in eccesso del prestito';

  @override
  String get accountGroupDaily => 'Fondi quotidiani';

  @override
  String get accountGroupLiability => 'Credito e debiti';

  @override
  String get accountGroupInvestment => 'Investimenti e risparmi';

  @override
  String get accountGroupFixedReceivable => 'Beni e crediti';

  @override
  String get accountExcludeFromTotal => 'Escludi dal patrimonio totale';

  @override
  String get accountExcludeFromTotalDesc => 'Escluso da patrimonio netto, totale di patrimonio/passività, composizione e andamenti. Registrazioni e trasferimenti funzionano comunque.';

  @override
  String get accountExcludedTag => 'Escluso';

  @override
  String accountExcludedSummaryCount(int count) {
    return '$count conti esclusi dal patrimonio netto';
  }

  @override
  String get accountGroupHasExcluded => 'Contiene esclusi';

  @override
  String accountMoreAccountsCount(int count) {
    return 'Altri +$count';
  }

  @override
  String get accountGroupCollapsedHint => 'Chiuso di default';

  @override
  String get accountReconcileUpdateMarketValue => 'Aggiorna valore';

  @override
  String get accountReconcileUpdateValuation => 'Aggiorna valutazione';

  @override
  String get accountReconcileUpdateDebt => 'Aggiorna debito';

  @override
  String get accountReconcileAdjustBalance => 'Riconcilia';

  @override
  String get accountReconcileActionRepay => 'Rimborsa / Trasferisci';

  @override
  String get accountReconcileActionCollect => 'Incassa / Presta';

  @override
  String accountReconcileTargetLedger(String name) {
    return 'Registro: $name';
  }

  @override
  String get accountReconcileSelectLedger => 'Registra la rettifica nel registro';

  @override
  String accountReconcileCategoryChip(String name) {
    return 'Categoria: $name';
  }

  @override
  String get accountReconcileExcludeStats => 'Escludi da entrate/spese';

  @override
  String get accountReconcileExcludeBudget => 'Escludi dal budget';

  @override
  String get accountReconcileLoanInputHint => 'Inserisci il debito residuo come importo positivo (salvato internamente come passività).';

  @override
  String accountReconcileLoanOverpayNotice(String amount) {
    return 'Questo prestito ora ha un saldo positivo ($amount), contato come attività senza compensare altre passività.';
  }

  @override
  String accountBalanceAdjustmentNote(String oldBalance, String newBalance) {
    return 'Rettifica del saldo: $oldBalance → $newBalance';
  }

  @override
  String get accountTypeSwitchAssetOnlyHint => 'I tipi di attività si possono cambiare liberamente; il passaggio da e verso i tipi di passività è disattivato.';

  @override
  String get accountTypeSwitchLiabilityOnlyHint => 'I tipi di passività non possono passare direttamente a tipi di attività.';

  @override
  String accountLegacyFlowBannerTitle(int count, String delta) {
    return 'Controllo aggiornamento: rilevati $count movimenti storici ($delta)';
  }

  @override
  String get accountLegacyFlowBannerBody => 'La sincronizzazione Cloud è attiva, quindi il saldo iniziale non è stato modificato in silenzio. Scegli come riconciliare questo ex conto a valutazione:';

  @override
  String accountLegacyFlowKeepOld(String amount) {
    return 'Tieni $amount';
  }

  @override
  String accountLegacyFlowRecalc(String amount) {
    return 'Usa i flussi ($amount)';
  }

  @override
  String get accountSharedBalanceHidden => 'Conto condiviso';

  @override
  String accountReconcileCreateDescExcludeBoth(String category) {
    return 'Registra anche un movimento \"$category\" per la cronologia, escluso dalle statistiche di entrate/spese e budget.';
  }

  @override
  String accountReconcileCreateDescExcludeStats(String category) {
    return 'Registra anche un movimento \"$category\", escluso dalle statistiche di entrate/spese ma incluso nei budget.';
  }

  @override
  String accountReconcileCreateDescExcludeBudget(String category) {
    return 'Registra anche un movimento \"$category\", incluso nelle statistiche di entrate/spese ma escluso dai budget.';
  }

  @override
  String accountReconcileCreateDescIncludeBoth(String category) {
    return 'Registra anche un movimento \"$category\", incluso nelle statistiche di entrate/spese e budget.';
  }

  @override
  String get accountReconcileNoWritableLedgerHint => 'Nessun registro di tua proprietà disponibile. Finché non crei un registro personale puoi aggiornare solo il saldo.';

  @override
  String get accountDetailNoOwnedLedgerHint => 'Nessun registro di tua proprietà disponibile. Crea un registro personale prima di registrare movimenti per questo conto.';

  @override
  String get accountIncludedInNetWorth => 'Incluso in patrimonio netto, totale di patrimonio/passività, composizione e andamento del patrimonio netto.';

  @override
  String get v4AssetsHiddenAllExcluded => 'Tutti i conti nascosti qui sotto sono esclusi dal patrimonio netto.';

  @override
  String get v4AssetsHiddenPartialIncluded => 'I conti nascosti non segnati come esclusi restano inclusi nel patrimonio netto.';

  @override
  String get widgetGuideExpand => 'Mostra passaggi';

  @override
  String get widgetGuideCollapse => 'Nascondi';

  @override
  String get widgetAndroidRomTip => 'Consiglio per Xiaomi HyperOS / MIUI: se BeeCount non è nella prima scheda, tocca \"Tutti\" in alto a destra e scorri fino a \"Widget Android\".';

  @override
  String get widgetCategoryAll => 'Tutti';

  @override
  String get widgetCategoryFlow => 'Flusso di cassa';

  @override
  String get widgetCategoryAsset => 'Patrimonio e budget';

  @override
  String get widgetCategoryHabit => 'Rapidi e abitudini';

  @override
  String get widgetHotzoneGlance => 'Tocca a sinistra per una spesa · a destra per un’entrata';

  @override
  String get widgetHotzoneQuickAdd => 'Tocca la scheda per aggiungere una spesa';

  @override
  String get widgetHotzoneDashboard => 'Tocca in alto per i dettagli · il pulsante in basso per aggiungere';

  @override
  String get widgetHotzoneNetWorth => 'Tocca per aprire la panoramica del patrimonio';

  @override
  String get widgetHotzoneBudget => 'Tocca per aprire i dettagli del budget';

  @override
  String get widgetHotzoneRecent => 'Tocca per vedere i movimenti';

  @override
  String get widgetHotzoneRhythm => 'Tocca per vedere le analisi';

  @override
  String get widgetHotzoneBeeTrail => 'Tocca per registrare e accendere l’esagono di oggi';

  @override
  String get widgetStageWallpaper => 'Sfondo';

  @override
  String get widgetStageWhite => 'Bianco';

  @override
  String widgetGridLabel(String grid) {
    return 'Griglia $grid';
  }

  @override
  String get widgetRhythmLess => 'Meno';

  @override
  String get widgetRhythmMore => 'Più';

  @override
  String get widgetBeeTrailActive => 'Attivo';

  @override
  String widgetRecentCount(int count) {
    return 'Ultimi $count';
  }

  @override
  String widgetBudgetDaysLeft(int days) {
    return 'Ancora $days g';
  }

  @override
  String get assetCompositionByType => 'Per tipo';

  @override
  String get assetCompositionByGroup => 'Per gruppo';

  @override
  String assetCompositionOtherCount(int count) {
    return 'Altro ($count)';
  }

  @override
  String assetCompositionGroupCount(int count) {
    return '$count gruppi';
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
