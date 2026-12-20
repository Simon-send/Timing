// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get showShootingResults => 'Mostra i risultati di tiro';

  @override
  String get hideShootingResults => 'Nascondi i risultati di tiro';

  @override
  String get eventSportBiathlon => 'Biathlon';

  @override
  String get eventSportCrossCountry => 'Sci di fondo';

  @override
  String get biathlonStatistics => 'Statistiche di biathlon';

  @override
  String get biathlonFinishTime => 'Tempo finale';

  @override
  String get biathlonSkiTime => 'Tempo di sci';

  @override
  String get biathlonShootingTime => 'Tempo di tiro';

  @override
  String get biathlonHitProneLabel => 'Percentuale di colpi a terra';

  @override
  String get biathlonHitStandingLabel => 'Percentuale di colpi in piedi';

  @override
  String get biathlonHitTotalLabel => 'Percentuale totale di colpi';

  @override
  String get biathlonAllFinishers => 'Tutti gli arrivati';

  @override
  String get biathlonTopHalf => 'Miglior 50 %';

  @override
  String get biathlonNetSkiTime => 'Tempo netto di sci';

  @override
  String get biathlonPenaltyTime => 'Tempo di penalità';

  @override
  String get biathlonRangeTime => 'Tempo al poligono';

  @override
  String get biathlonProneTime => 'Tempo di tiro a terra';

  @override
  String get biathlonStandingTime => 'Tempo di tiro in piedi';

  @override
  String get biathlonTotalMisses => 'Errori totali';

  @override
  String get biathlonProneMisses => 'Errori a terra';

  @override
  String get biathlonStandingMisses => 'Errori in piedi';

  @override
  String get biathlonSkiRank => 'Posizione nello sci';

  @override
  String get biathlonNetSkiRank => 'Posizione nello sci netto';

  @override
  String get biathlonShootingRank => 'Posizione nel tiro';

  @override
  String get biathlonRangeRank => 'Posizione al poligono';

  @override
  String get biathlonPenaltyRank => 'Posizione nelle penalità';

  @override
  String get biathlonFinishRank => 'Posizione finale';

  @override
  String get biathlonPassingTime => 'Tempo di passaggio';

  @override
  String get biathlonSplitTime => 'Tempo parziale';

  @override
  String get biathlonPassingRank => 'Posizione al passaggio';

  @override
  String get biathlonSplitRank => 'Posizione nel parziale';

  @override
  String get biathlonMissesLabel => 'Errori';

  @override
  String get biathlonRangeExitTime => 'Tempo di uscita dal poligono';

  @override
  String get biathlonRangeApproach => 'Arrivo al poligono';

  @override
  String get biathlonRangeEntry => 'Ingresso al poligono';

  @override
  String get biathlonShootingDone => 'Tiro completato';

  @override
  String get biathlonShootingExit => 'Uscita dal tiro';

  @override
  String get biathlonRangeExitTotal => 'Tempo totale all’uscita dal poligono';

  @override
  String get biathlonCumulativeMisses => 'Errori accumulati';

  @override
  String get biathlonStartTime => 'Ora di partenza';

  @override
  String get biathlonDetailSelector => 'Altre misure: parziali, tiro e giri';

  @override
  String get biathlonExtraDetails =>
      'Tutti i parziali, le serie di tiro e i giri di sci';

  @override
  String biathlonComparisonDescription(String group) {
    return 'Le tue gare individuali confrontate con $group nella stessa categoria e fase.';
  }

  @override
  String biathlonComparisonUnavailable(String metric, String group) {
    return 'Confronto di $metric con $group non ancora disponibile. Mancano i dati di riferimento per questa misura.';
  }

  @override
  String get biathlonPercentDifferenceCaption =>
      'Differenza in punti percentuali · sopra la linea è meglio';

  @override
  String biathlonDifferenceCaption(String group) {
    return 'Differenza rispetto a $group · sopra la linea è meglio';
  }

  @override
  String biathlonRaceLabel(String id) {
    return 'Gara $id';
  }

  @override
  String biathlonCohortSummary(String group, int count, int total) {
    return '$group: $count su $total arrivati';
  }

  @override
  String biathlonShootingNumber(int index) {
    return 'Tiro $index';
  }

  @override
  String biathlonSkiLap(int index) {
    return 'Giro di sci $index';
  }

  @override
  String biathlonOwnValue(String value) {
    return 'Tu: $value';
  }

  @override
  String biathlonYourDifference(String value) {
    return 'La tua differenza: $value';
  }

  @override
  String biathlonDecimalMisses(String value) {
    return '$value errori';
  }

  @override
  String biathlonPercentagePoints(String value) {
    return '$value punti percentuali';
  }

  @override
  String get biathlonAverageHitPercent => 'Percentuale media di precisione';

  @override
  String get biathlonAverageHitExplanation =>
      'Le tue gare individuali di biathlon completate. Ogni gara ha lo stesso peso; i dati di tiro mancanti sono esclusi.';

  @override
  String get biathlonHitProne => 'A terra';

  @override
  String get biathlonHitStanding => 'In piedi';

  @override
  String get biathlonHitTotal => 'Totale';

  @override
  String biathlonAverageRaceCount(int count) {
    return '$count gare';
  }

  @override
  String get importWaiting => 'In attesa dei risultati';

  @override
  String get importInProgress => 'Importazione in corso';

  @override
  String get importPartial => 'Importazione parziale';

  @override
  String get importUpdated => 'Aggiornato';

  @override
  String regressionCompareWith(String target) {
    return 'Confronta con: $target';
  }

  @override
  String get regressionChooseTarget => 'Scegli il confronto';

  @override
  String regressionSelectFromList(String subject) {
    return 'Scegli un valore da confrontare con $subject nell\'elenco dei risultati, poi premi OK.';
  }

  @override
  String get regressionCancel => 'Annulla';

  @override
  String get regressionApply => 'OK';

  @override
  String get appTitle => 'Risultati';

  @override
  String get eventsTitle => 'Choose an event';

  @override
  String get eventsSubtitle => 'Find an event and open live results.';

  @override
  String get searchEvents => 'Search events';

  @override
  String get login => 'Log in';

  @override
  String get logout => 'Log out';

  @override
  String get account => 'Account';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get tableDensity => 'Table density';

  @override
  String get comfortable => 'Comfortable';

  @override
  String get compact => 'Compact';

  @override
  String get noEventsTitle => 'No events';

  @override
  String get noEventsMessage => 'Import an EQ Timing event first.';

  @override
  String get couldNotReadEvents => 'Could not read events';

  @override
  String get couldNotReadResults => 'Could not read results';

  @override
  String get loadingEvents => 'Loading events';

  @override
  String get loadingResults => 'Loading results';

  @override
  String get results => 'Results';

  @override
  String get classes => 'Classes';

  @override
  String get classLabel => 'Class';

  @override
  String get split => 'Split';

  @override
  String get searchResults => 'Cerca atleta, club o squadra';

  @override
  String get athlete => 'Athlete';

  @override
  String get club => 'Club';

  @override
  String get shooting => 'Shooting';

  @override
  String biathlonShootingIn(int index) {
    return 'Ingresso al tiro $index';
  }

  @override
  String get biathlonPositionProne => 'prone';

  @override
  String get biathlonPositionStanding => 'standing';

  @override
  String get biathlonPositionUnknown => 'unknown position';

  @override
  String biathlonMisses(int count) {
    return '$count misses';
  }

  @override
  String biathlonPenalty(String time) {
    return 'Penalty $time';
  }

  @override
  String biathlonRankNumber(int rank) {
    return 'No. $rank';
  }

  @override
  String get biathlonRankUnavailable => 'N. –';

  @override
  String get time => 'Time';

  @override
  String get gap => 'Gap';

  @override
  String get place => 'Place';

  @override
  String get bib => 'Bib';

  @override
  String get date => 'Date';

  @override
  String get sport => 'Sport';

  @override
  String get eventId => 'Event ID';

  @override
  String get noClassesTitle => 'No classes';

  @override
  String get noClassesMessage => 'The import has not written class data yet.';

  @override
  String get noResultsTitle => 'No results';

  @override
  String get noResultsMessage => 'The class has no timing rows yet.';

  @override
  String get athleteDetails => 'Athlete details';

  @override
  String get splitBreakdown => 'Split breakdown';

  @override
  String get sprintPodiumTitle => 'Primi 3 della classifica generale';

  @override
  String sprintPodiumCumulative(String time, int count) {
    return 'Media dalla partenza $time ($count su 3)';
  }

  @override
  String sprintPodiumLeg(String time, int count) {
    return 'Media del tratto $time ($count su 3)';
  }

  @override
  String get backToResults => 'Back to results';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get signInWithGoogle => 'Continue with Google';

  @override
  String get signInWithEmail => 'Sign in with email';

  @override
  String get createAccount => 'Create account';

  @override
  String get connectAthlete => 'Link athlete';

  @override
  String get connectAthleteDescription =>
      'Search by full name to link your account to the right athlete.';

  @override
  String get connectAthleteOnboardingTitle => 'Find your athlete profile';

  @override
  String get connectAthleteOnboardingDescription =>
      'Link your account to your own results, or choose Not now.';

  @override
  String get fullName => 'Full name';

  @override
  String get findAthlete => 'Find athlete';

  @override
  String get noAthleteMatches => 'No athlete was found with this full name.';

  @override
  String get notNow => 'Not now';

  @override
  String get enterFullName => 'Enter your full name first.';

  @override
  String athleteLinked(String name) {
    return '$name is linked to your account';
  }

  @override
  String get couldNotReadAthleteLink => 'Could not read the athlete link';

  @override
  String get settingsSyncFailed =>
      'Impossibile salvare o sincronizzare le impostazioni. La tua scelta rimane selezionata.';

  @override
  String get settingsRetry => 'Riprova';

  @override
  String get seasonTitle => 'Stagioni';

  @override
  String get seasonAll => 'Tutte le stagioni';

  @override
  String get seasonUnknown => 'Stagione sconosciuta';

  @override
  String seasonRaceCount(int count) {
    return '$count gare';
  }

  @override
  String seasonCompletedCount(int count) {
    return '$count gare completate';
  }

  @override
  String seasonObservationCount(int count) {
    return '$count osservazioni valide';
  }

  @override
  String seasonUnassignedNotice(int count) {
    return '$count gare non hanno una stagione assegnata. Restano nell’elenco; scegli Tutte le stagioni per includerle nelle statistiche.';
  }

  @override
  String get seasonStatisticsHint =>
      'Le statistiche escludono le gare non completate e le misurazioni mancanti.';

  @override
  String get shootingSelectionTitle => 'Sessioni di tiro selezionate';

  @override
  String get shootingMetric => 'Misura';

  @override
  String get shootingSelection => 'Sessioni di tiro';

  @override
  String get shootingAll => 'Tutte le sessioni';

  @override
  String get shootingFirstProne => '1ª a terra';

  @override
  String get shootingSecondProne => '2ª a terra';

  @override
  String get shootingFirstStanding => '1ª in piedi';

  @override
  String get shootingSecondStanding => '2ª in piedi';

  @override
  String get shootingHits => 'Bersagli colpiti';

  @override
  String shootingValidCount(int valid, int count) {
    return '$valid sessioni su $count hanno una misurazione';
  }

  @override
  String get shootingNoMatch => 'Nessuna sessione corrispondente registrata.';

  @override
  String get shootingAmbiguous =>
      'Sessioni precedenti mancanti o con posizione sconosciuta impediscono questa numerazione.';

  @override
  String get shootingIncomplete =>
      'Mancano alcune sessioni, posizioni o misurazioni.';

  @override
  String get shootingRelayUnavailable =>
      'Centri ed errori non disponibili: i dati della staffetta non distinguono i colpi di riserva dai giri di penalità. Il tempo al poligono è mostrato se registrato.';

  @override
  String get shootingExcluded =>
      'Questo risultato è escluso dalle statistiche.';

  @override
  String get shootingRelayPositionsUnavailable =>
      'Le posizioni di tiro non sono disponibili per le squadre di staffetta complete. Scegli Tutte le sessioni per i tempi al poligono registrati.';

  @override
  String get seasonShootingTitle => 'Statistiche di tiro della stagione';

  @override
  String get seasonShootingExplanation =>
      'Per i tiri selezionati. La percentuale di successo usa serie note di cinque tiri; i tiri di staffetta sono esclusi. I conteggi riguardano solo le serie registrate. Le serie mancanti e gli ordini incerti non vengono dedotti.';

  @override
  String get seasonShootingHitPercent => 'Percentuale di successo';

  @override
  String get seasonShootingAverageMisses => 'Errori medi per serie';

  @override
  String get seasonShootingMeanRangeTime => 'Tempo medio al poligono';

  @override
  String get seasonShootingMedianRangeTime => 'Tempo mediano al poligono';

  @override
  String seasonShootingCoverage(int valid, int missing) {
    return '$valid serie valide · $missing misurazioni mancanti';
  }

  @override
  String seasonShootingUnavailableRaces(int count) {
    return 'Gare senza serie registrate selezionabili: $count';
  }

  @override
  String seasonShootingKnownShots(int hits, int shots) {
    return '$hits centri / $shots tiri noti';
  }

  @override
  String get seasonDistributionTitle => 'Distribuzione della stagione';

  @override
  String seasonDistributionSeriesCount(int count) {
    return 'n = $count serie misurate · ogni osservazione è una serie';
  }

  @override
  String seasonDistributionSeconds(String value) {
    return '$value s';
  }

  @override
  String get seasonDistributionEmpty =>
      'Nessuna misurazione valida per questa selezione.';

  @override
  String get seasonDistributionLowData =>
      'Pochissimi dati: meno di 5 serie. Interpreta la distribuzione con cautela.';

  @override
  String seasonDistributionMean(String value) {
    return 'Media: $value';
  }

  @override
  String seasonDistributionMedian(String value) {
    return 'Mediana: $value';
  }

  @override
  String get seasonDistributionShowChart => 'Mostra grafico';

  @override
  String get seasonDistributionShowTable => 'Mostra tabella accessibile';

  @override
  String get seasonDistributionCount => 'Numero';

  @override
  String get seasonDistributionShare => 'Quota';

  @override
  String get seasonDistributionSelectBin =>
      'Seleziona una barra o un intervallo per vedere le gare e le serie corrispondenti.';

  @override
  String seasonDistributionIntervals(int count) {
    return 'Numero desiderato di intervalli: $count';
  }

  @override
  String get seasonDistributionContributions => 'Gare e serie corrispondenti';

  @override
  String get seasonDistributionNoContributions =>
      'Nessuna serie in questo intervallo.';

  @override
  String get comparisonTitle => 'Confronta stagioni';

  @override
  String get comparisonSport => 'Biathlon';

  @override
  String get comparisonProgram => 'Formato';

  @override
  String get comparisonSeasonA => 'Stagione A';

  @override
  String get comparisonSeasonB => 'Stagione B';

  @override
  String get comparisonNeedTwoSeasons =>
      'Per il confronto servono due stagioni di biathlon con date note.';

  @override
  String get comparisonNoProgram =>
      'Non è noto alcun formato confrontabile senza ambiguità. Servono metadati espliciti della disciplina di categoria o evento.';

  @override
  String comparisonUnknownCoverage(int unknownSeason, int unknownProgram) {
    return 'Dati esclusi: $unknownSeason gare senza sport biathlon/data noti; $unknownProgram con formato sconosciuto o ambiguo.';
  }

  @override
  String comparisonRaceCoverage(int finished, int excluded) {
    return '$finished gare concluse · $excluded gare non concluse escluse';
  }

  @override
  String get comparisonShowCounts => 'Mostra conteggi';

  @override
  String comparisonFilters(
    String sport,
    String program,
    String metric,
    String selection,
  ) {
    return 'Filtri: $sport · $program · $metric · $selection';
  }

  @override
  String get comparisonPositionCaution =>
      'Le selezioni per posizione non sono disponibili se le posizioni storiche non sono verificabili. Tutte conserva le serie misurate note.';

  @override
  String comparisonDeltaPoints(String value) {
    return 'Differenza di precisione (B − A): $value punti percentuali';
  }

  @override
  String comparisonDeltaMisses(String value) {
    return 'Differenza degli errori medi (B − A): $value per serie';
  }

  @override
  String comparisonDeltaSeconds(String value) {
    return 'Differenza del tempo medio al poligono (B − A): $value s';
  }

  @override
  String get comparisonCaution =>
      'Le differenze descrivono le serie registrate, non un miglioramento dimostrato. Piccoli campioni, gruppi e condizioni possono differire.';

  @override
  String get comparisonSprint => 'Sprint';

  @override
  String get comparisonIndividual => 'Individuale';

  @override
  String get comparisonShortIndividual => 'Individuale corto';

  @override
  String get comparisonPursuit => 'Inseguimento';

  @override
  String get comparisonMassStart => 'Partenza in linea';

  @override
  String get comparisonSuperSprint => 'Super sprint';

  @override
  String get comparisonRelay => 'Staffetta';

  @override
  String get accountPrivacyAcknowledgement =>
      'Ho letto l’informativa privacy per l’account condiviso di Rundeanalyse ed Results.';

  @override
  String get accountPrivacyNoticeTitle => 'Privacy dell’account';

  @override
  String get accountPrivacyNoticeBody =>
      'Hernes Technologies (numero organizzativo 938426074) è il titolare. E-mail, ID ed eventuale nome dal servizio di accesso servono a fornire l’account condiviso richiesto. Firebase/Google Cloud offrono autenticazione e archiviazione. Firebase Authentication tratta i dati negli Stati Uniti. I dati restano fino all’eliminazione dell’account.\n\nAcconsento espressamente alle importazioni Polar e al salvataggio/condivisione richiesti dei file di attività, inclusi GPS e frequenza cardiaca come possibili dati sanitari. L’archiviazione cloud è obbligatoria per registrarsi. Puoi disattivarla o riattivarla nelle impostazioni della privacy. Le e-mail pubblicitarie sono una scelta distinta facoltativa, inizialmente disattivata e revocabile lì. L’analisi locale non richiede caselle.\n\nAccesso, rettifica, cancellazione, limitazione o portabilità: contact@plotting.live. Risposta entro un mese. Puoi reclamare all’autorità norvegese per la protezione dei dati.\n\nhttps://analyse.plotting.live/privacy.html';

  @override
  String get accountPrivacyNoticeClose => 'Chiudi';

  @override
  String get finishSignup => 'Completa registrazione';

  @override
  String get saveConsentChoices => 'Salva scelte';

  @override
  String get consentSaveFailed =>
      'Il salvataggio non è confermato. Aggiorna o riprova.';

  @override
  String get reloadConsentChoices => 'Aggiorna scelte';

  @override
  String get consentSettingsTitle => 'Privacy ed e-mail';

  @override
  String get consentWithdrawTitle => 'Revocare il consenso al cloud?';

  @override
  String get consentWithdrawBody =>
      'Questo interrompe importazioni Polar e nuovi salvataggi/condivisioni ed elimina analisi, gruppi di tua proprietà con tutti i contributi e i tuoi contributi collegati all’account in altri gruppi. Account, impostazioni e scelta e-mail restano. L’azione è irreversibile.';

  @override
  String get consentWithdrawConfirm => 'Revoca ed elimina dati attività';

  @override
  String get consentCleanupPending =>
      'Il consenso è revocato, ma l’eliminazione non è completa. Continua la pulizia.';

  @override
  String get consentResumeCleanup => 'Continua eliminazione';

  @override
  String get consentSaved => 'Scelte salvate.';

  @override
  String get consentEmailRegistrationFailed =>
      'Account creato ed e-mail di verifica inviata, ma il salvataggio delle scelte non è confermato. Verifica l’e-mail e accedi per completare la registrazione.';

  @override
  String get registrationCloud =>
      'Acconsento espressamente alle importazioni Polar e al salvataggio/condivisione richiesti dei file di attività, inclusi GPS e frequenza cardiaca come possibili dati sanitari. L’archiviazione cloud è obbligatoria per registrarsi. Puoi disattivarla o riattivarla nelle impostazioni della privacy.';

  @override
  String get signupPrivacy =>
      'Ho letto l’informativa privacy dell’account condiviso.';

  @override
  String get signupCloud =>
      'Acconsento espressamente alle importazioni Polar e al salvataggio/condivisione richiesti dei file di attività, inclusi GPS e frequenza cardiaca come possibili dati sanitari. Facoltativo; l’analisi locale resta disponibile.';

  @override
  String get signupMarketing =>
      'Desidero ricevere via e-mail notizie e offerte di Hernes Technologies su Rundeanalyse e Results. Facoltativo, revocabile in Le mie pagine.';
}
