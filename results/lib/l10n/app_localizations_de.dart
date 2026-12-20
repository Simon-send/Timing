// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get showShootingResults => 'Schießergebnisse anzeigen';

  @override
  String get hideShootingResults => 'Schießergebnisse ausblenden';

  @override
  String get eventSportBiathlon => 'Biathlon';

  @override
  String get eventSportCrossCountry => 'Skilanglauf';

  @override
  String get biathlonStatistics => 'Biathlonstatistik';

  @override
  String get biathlonFinishTime => 'Zielzeit';

  @override
  String get biathlonSkiTime => 'Laufzeit';

  @override
  String get biathlonShootingTime => 'Schießzeit';

  @override
  String get biathlonHitProneLabel => 'Trefferquote liegend';

  @override
  String get biathlonHitStandingLabel => 'Trefferquote stehend';

  @override
  String get biathlonHitTotalLabel => 'Trefferquote gesamt';

  @override
  String get biathlonAllFinishers => 'Alle Finisher';

  @override
  String get biathlonTopHalf => 'Beste 50 %';

  @override
  String get biathlonNetSkiTime => 'Netto-Laufzeit';

  @override
  String get biathlonPenaltyTime => 'Strafzeit';

  @override
  String get biathlonRangeTime => 'Zeit am Schießstand';

  @override
  String get biathlonProneTime => 'Schießzeit liegend';

  @override
  String get biathlonStandingTime => 'Schießzeit stehend';

  @override
  String get biathlonTotalMisses => 'Fehlschüsse gesamt';

  @override
  String get biathlonProneMisses => 'Fehlschüsse liegend';

  @override
  String get biathlonStandingMisses => 'Fehlschüsse stehend';

  @override
  String get biathlonSkiRank => 'Laufplatzierung';

  @override
  String get biathlonNetSkiRank => 'Netto-Laufplatzierung';

  @override
  String get biathlonShootingRank => 'Schießplatzierung';

  @override
  String get biathlonRangeRank => 'Schießstandplatzierung';

  @override
  String get biathlonPenaltyRank => 'Strafzeitplatzierung';

  @override
  String get biathlonFinishRank => 'Zielplatzierung';

  @override
  String get biathlonPassingTime => 'Durchgangszeit';

  @override
  String get biathlonSplitTime => 'Abschnittszeit';

  @override
  String get biathlonPassingRank => 'Platz beim Durchgang';

  @override
  String get biathlonSplitRank => 'Abschnittsplatz';

  @override
  String get biathlonMissesLabel => 'Fehlschüsse';

  @override
  String get biathlonRangeExitTime => 'Zeit bis zum Verlassen des Schießstands';

  @override
  String get biathlonRangeApproach => 'Ankunft am Schießstand';

  @override
  String get biathlonRangeEntry => 'Eintritt in den Schießstand';

  @override
  String get biathlonShootingDone => 'Schießen beendet';

  @override
  String get biathlonShootingExit => 'Verlassen des Schießbereichs';

  @override
  String get biathlonRangeExitTotal =>
      'Gesamtzeit bis zum Verlassen des Schießstands';

  @override
  String get biathlonCumulativeMisses => 'Bisherige Fehlschüsse';

  @override
  String get biathlonStartTime => 'Startzeit';

  @override
  String get biathlonDetailSelector =>
      'Weitere Messwerte: Zwischenzeiten, Schießen und Runden';

  @override
  String get biathlonExtraDetails =>
      'Alle Zwischenzeiten, Schießeinlagen und Laufrunden';

  @override
  String biathlonComparisonDescription(String group) {
    return 'Deine Einzelrennen im Vergleich mit $group in derselben Klasse und Wettkampfstufe.';
  }

  @override
  String biathlonComparisonUnavailable(String metric, String group) {
    return 'Noch kein Vergleich von $metric mit $group. Referenzdaten für diese Messung sind nicht verfügbar.';
  }

  @override
  String get biathlonPercentDifferenceCaption =>
      'Differenz in Prozentpunkten · oberhalb der Linie ist besser';

  @override
  String biathlonDifferenceCaption(String group) {
    return 'Differenz zu $group · oberhalb der Linie ist besser';
  }

  @override
  String biathlonRaceLabel(String id) {
    return 'Rennen $id';
  }

  @override
  String biathlonCohortSummary(String group, int count, int total) {
    return '$group: $count von $total Finishern';
  }

  @override
  String biathlonShootingNumber(int index) {
    return 'Schießen $index';
  }

  @override
  String biathlonSkiLap(int index) {
    return 'Laufrunde $index';
  }

  @override
  String biathlonOwnValue(String value) {
    return 'Du: $value';
  }

  @override
  String biathlonYourDifference(String value) {
    return 'Deine Differenz: $value';
  }

  @override
  String biathlonDecimalMisses(String value) {
    return '$value Fehlschüsse';
  }

  @override
  String biathlonPercentagePoints(String value) {
    return '$value Prozentpunkte';
  }

  @override
  String get biathlonAverageHitPercent => 'Durchschnittliche Trefferquote';

  @override
  String get biathlonAverageHitExplanation =>
      'Deine abgeschlossenen Einzelrennen im Biathlon. Jedes Rennen zählt gleich; fehlende Schießdaten werden ausgelassen.';

  @override
  String get biathlonHitProne => 'Liegend';

  @override
  String get biathlonHitStanding => 'Stehend';

  @override
  String get biathlonHitTotal => 'Gesamt';

  @override
  String biathlonAverageRaceCount(int count) {
    return '$count Rennen';
  }

  @override
  String get importWaiting => 'Warten auf Ergebnisse';

  @override
  String get importInProgress => 'Import läuft';

  @override
  String get importPartial => 'Teilweise importiert';

  @override
  String get importUpdated => 'Aktualisiert';

  @override
  String regressionCompareWith(String target) {
    return 'Vergleichen mit: $target';
  }

  @override
  String get regressionChooseTarget => 'Vergleich auswählen';

  @override
  String regressionSelectFromList(String subject) {
    return 'Wählen Sie den Vergleichswert in der Ergebnisliste für $subject, dann OK.';
  }

  @override
  String get regressionCancel => 'Abbrechen';

  @override
  String get regressionApply => 'OK';

  @override
  String get appTitle => 'Ergebnisse';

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
  String get searchResults => 'Athlet, Verein oder Team suchen';

  @override
  String get athlete => 'Athlete';

  @override
  String get club => 'Club';

  @override
  String get shooting => 'Shooting';

  @override
  String biathlonShootingIn(int index) {
    return 'Zum Schießen $index';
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
  String get biathlonRankUnavailable => 'Nr. –';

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
  String get sprintPodiumTitle => 'Top 3 der Gesamtwertung';

  @override
  String sprintPodiumCumulative(String time, int count) {
    return 'Durchschnitt ab Start $time ($count von 3)';
  }

  @override
  String sprintPodiumLeg(String time, int count) {
    return 'Abschnittsdurchschnitt $time ($count von 3)';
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
      'Die Einstellungen konnten nicht gespeichert oder synchronisiert werden. Ihre Auswahl bleibt bestehen.';

  @override
  String get settingsRetry => 'Erneut versuchen';

  @override
  String get seasonTitle => 'Saisons';

  @override
  String get seasonAll => 'Alle Saisons';

  @override
  String get seasonUnknown => 'Saison unbekannt';

  @override
  String seasonRaceCount(int count) {
    return '$count Rennen';
  }

  @override
  String seasonCompletedCount(int count) {
    return '$count beendete Rennen';
  }

  @override
  String seasonObservationCount(int count) {
    return '$count gültige Beobachtungen';
  }

  @override
  String seasonUnassignedNotice(int count) {
    return '$count Rennen haben keine zugeordnete Saison. Sie bleiben in der Liste; wählen Sie Alle Saisons, um sie in die Statistik aufzunehmen.';
  }

  @override
  String get seasonStatisticsHint =>
      'Nicht beendete Rennen und fehlende Messwerte fließen nicht in die Statistik ein.';

  @override
  String get shootingSelectionTitle => 'Ausgewählte Schießeinlagen';

  @override
  String get shootingMetric => 'Messgröße';

  @override
  String get shootingSelection => 'Schießeinlagen';

  @override
  String get shootingAll => 'Alle Schießeinlagen';

  @override
  String get shootingFirstProne => '1. Liegendschießen';

  @override
  String get shootingSecondProne => '2. Liegendschießen';

  @override
  String get shootingFirstStanding => '1. Stehendschießen';

  @override
  String get shootingSecondStanding => '2. Stehendschießen';

  @override
  String get shootingHits => 'Treffer';

  @override
  String shootingValidCount(int valid, int count) {
    return '$valid von $count Schießeinlagen mit Messwert';
  }

  @override
  String get shootingNoMatch => 'Keine passende Schießeinlage erfasst.';

  @override
  String get shootingAmbiguous =>
      'Fehlende frühere Schießeinlagen oder unbekannte Anschläge verhindern diese Nummerierung.';

  @override
  String get shootingIncomplete =>
      'Einige Schießeinlagen, Anschläge oder Messwerte fehlen.';

  @override
  String get shootingRelayUnavailable =>
      'Treffer und Fehlschüsse sind nicht verfügbar: Staffeldaten unterscheiden Nachlader nicht von Strafrunden. Schießstandzeit wird angezeigt, wenn erfasst.';

  @override
  String get shootingExcluded =>
      'Dieses Ergebnis ist von der Statistik ausgeschlossen.';

  @override
  String get shootingRelayPositionsUnavailable =>
      'Anschläge sind für ganze Staffelteams nicht verfügbar. Wähle Alle Schießeinlagen für erfasste Schießstandzeiten.';

  @override
  String get seasonShootingTitle => 'Schießstatistik der Saison';

  @override
  String get seasonShootingExplanation =>
      'Für die gewählten Schießeinlagen. Die Trefferquote nutzt bekannte Fünf-Schuss-Serien; Staffelschüsse sind ausgeschlossen. Gezählt werden nur erfasste Serien. Fehlende Serien und eine unsichere Reihenfolge werden nicht geschätzt.';

  @override
  String get seasonShootingHitPercent => 'Trefferquote';

  @override
  String get seasonShootingAverageMisses =>
      'Durchschnittliche Fehler pro Serie';

  @override
  String get seasonShootingMeanRangeTime => 'Mittlere Schießstandzeit';

  @override
  String get seasonShootingMedianRangeTime => 'Mediane Schießstandzeit';

  @override
  String seasonShootingCoverage(int valid, int missing) {
    return '$valid gültige Serien · $missing fehlende Messungen';
  }

  @override
  String seasonShootingUnavailableRaces(int count) {
    return 'Rennen ohne auswählbare erfasste Serien: $count';
  }

  @override
  String seasonShootingKnownShots(int hits, int shots) {
    return '$hits Treffer / $shots bekannte Schüsse';
  }

  @override
  String get seasonDistributionTitle => 'Saisonverteilung';

  @override
  String seasonDistributionSeriesCount(int count) {
    return 'n = $count gemessene Serien · jede Beobachtung ist eine Serie';
  }

  @override
  String seasonDistributionSeconds(String value) {
    return '$value s';
  }

  @override
  String get seasonDistributionEmpty =>
      'Keine gültigen Messwerte für diese Auswahl.';

  @override
  String get seasonDistributionLowData =>
      'Sehr wenige Daten: weniger als 5 Serien. Die Verteilung vorsichtig interpretieren.';

  @override
  String seasonDistributionMean(String value) {
    return 'Mittelwert: $value';
  }

  @override
  String seasonDistributionMedian(String value) {
    return 'Median: $value';
  }

  @override
  String get seasonDistributionShowChart => 'Diagramm anzeigen';

  @override
  String get seasonDistributionShowTable => 'Barrierefreie Tabelle anzeigen';

  @override
  String get seasonDistributionCount => 'Anzahl';

  @override
  String get seasonDistributionShare => 'Anteil';

  @override
  String get seasonDistributionSelectBin =>
      'Wähle einen Balken oder ein Intervall, um die zugehörigen Rennen und Serien zu sehen.';

  @override
  String seasonDistributionIntervals(int count) {
    return 'Gewünschte Intervallanzahl: $count';
  }

  @override
  String get seasonDistributionContributions => 'Zugehörige Rennen und Serien';

  @override
  String get seasonDistributionNoContributions =>
      'Keine Serien in diesem Intervall.';

  @override
  String get comparisonTitle => 'Saisons vergleichen';

  @override
  String get comparisonSport => 'Biathlon';

  @override
  String get comparisonProgram => 'Disziplin';

  @override
  String get comparisonSeasonA => 'Saison A';

  @override
  String get comparisonSeasonB => 'Saison B';

  @override
  String get comparisonNeedTwoSeasons =>
      'Für den Vergleich werden zwei datierte Biathlonsaisons benötigt.';

  @override
  String get comparisonNoProgram =>
      'Keine eindeutig vergleichbare Disziplin bekannt. Explizite Disziplinangaben der Klasse oder Veranstaltung sind erforderlich.';

  @override
  String comparisonUnknownCoverage(int unknownSeason, int unknownProgram) {
    return 'Ausgeschlossen: $unknownSeason Rennen ohne bekannte Biathlonsportart/Datum; $unknownProgram mit unbekannter oder mehrdeutiger Disziplin.';
  }

  @override
  String comparisonRaceCoverage(int finished, int excluded) {
    return '$finished beendete Rennen · $excluded nicht beendete Rennen ausgeschlossen';
  }

  @override
  String get comparisonShowCounts => 'Anzahlen anzeigen';

  @override
  String comparisonFilters(
    String sport,
    String program,
    String metric,
    String selection,
  ) {
    return 'Filter: $sport · $program · $metric · $selection';
  }

  @override
  String get comparisonPositionCaution =>
      'Positionsauswahlen sind nicht verfügbar, wenn historische Schießpositionen nicht bestätigt werden können. Alle behält bekannte gemessene Serien bei.';

  @override
  String comparisonDeltaPoints(String value) {
    return 'Trefferquotendifferenz (B − A): $value Prozentpunkte';
  }

  @override
  String comparisonDeltaMisses(String value) {
    return 'Differenz der mittleren Fehler (B − A): $value pro Serie';
  }

  @override
  String comparisonDeltaSeconds(String value) {
    return 'Differenz der mittleren Schießstandzeit (B − A): $value s';
  }

  @override
  String get comparisonCaution =>
      'Die Unterschiede beschreiben erfasste Serien, keine bewiesene Verbesserung. Kleine Stichproben, Gruppen und Bedingungen können abweichen.';

  @override
  String get comparisonSprint => 'Sprint';

  @override
  String get comparisonIndividual => 'Einzel';

  @override
  String get comparisonShortIndividual => 'Verkürztes Einzel';

  @override
  String get comparisonPursuit => 'Verfolgung';

  @override
  String get comparisonMassStart => 'Massenstart';

  @override
  String get comparisonSuperSprint => 'Supersprint';

  @override
  String get comparisonRelay => 'Staffel';

  @override
  String get accountPrivacyAcknowledgement =>
      'Ich habe die Datenschutzhinweise für das gemeinsame Konto von Rundeanalyse und Results gelesen.';

  @override
  String get accountPrivacyNoticeTitle => 'Datenschutz für das Konto';

  @override
  String get accountPrivacyNoticeBody =>
      'Verantwortlich ist Hernes Technologies (Organisationsnummer 938426074). E-Mail-Adresse, Konto-ID und gegebenenfalls der Name des Anmeldeanbieters dienen dem angeforderten gemeinsamen Konto. Firebase/Google Cloud stellen Anmeldung und Speicherung bereit. Firebase Authentication verarbeitet Daten in den USA. Kontodaten bleiben bis zur Kontolöschung gespeichert.\n\nIch willige ausdrücklich in Polar-Importe und das Speichern/Teilen angeforderter Aktivitätsdateien ein, einschließlich GPS und Puls als mögliche Gesundheitsdaten. Für die Registrierung ist die Cloud-Speicherung erforderlich. Du kannst sie später in den Datenschutzeinstellungen aus- und einschalten. Werbe-E-Mails sind eine eigene freiwillige Auswahl, anfangs deaktiviert und dort widerrufbar. Lokale Analyse erfordert kein Häkchen.\n\nAuskunft, Berichtigung, Löschung, Einschränkung oder Datenübertragbarkeit: contact@plotting.live. Antwort innerhalb eines Monats. Beschwerden sind bei der norwegischen Datenschutzbehörde möglich.\n\nhttps://analyse.plotting.live/privacy.html';

  @override
  String get accountPrivacyNoticeClose => 'Schließen';

  @override
  String get finishSignup => 'Registrierung abschließen';

  @override
  String get saveConsentChoices => 'Auswahl speichern';

  @override
  String get consentSaveFailed =>
      'Die Speicherung wurde nicht bestätigt. Aktualisieren oder erneut versuchen.';

  @override
  String get reloadConsentChoices => 'Auswahl aktualisieren';

  @override
  String get consentSettingsTitle => 'Datenschutz und E-Mail';

  @override
  String get consentWithdrawTitle => 'Cloud-Einwilligung widerrufen?';

  @override
  String get consentWithdrawBody =>
      'Dies stoppt Polar-Importe und neues Speichern/Teilen und löscht gespeicherte Analysen, eigene Gruppen mit allen Beiträgen und Ihre kontobezogenen Beiträge in anderen Gruppen. Konto, Einstellungen und E-Mail-Auswahl bleiben erhalten. Dies ist unwiderruflich.';

  @override
  String get consentWithdrawConfirm => 'Widerrufen und Aktivitätsdaten löschen';

  @override
  String get consentCleanupPending =>
      'Die Einwilligung ist widerrufen, die Löschung aber unvollständig. Bereinigung fortsetzen.';

  @override
  String get consentResumeCleanup => 'Löschung fortsetzen';

  @override
  String get consentSaved => 'Die Auswahl wurde gespeichert.';

  @override
  String get consentEmailRegistrationFailed =>
      'Konto erstellt und Bestätigungs-E-Mail gesendet, die Auswahl wurde aber nicht bestätigt gespeichert. E-Mail bestätigen und anmelden, um die Registrierung abzuschließen.';

  @override
  String get registrationCloud =>
      'Ich willige ausdrücklich in Polar-Importe und das Speichern/Teilen angeforderter Aktivitätsdateien ein, einschließlich GPS und Puls als mögliche Gesundheitsdaten. Für die Registrierung ist die Cloud-Speicherung erforderlich. Du kannst sie später in den Datenschutzeinstellungen aus- und einschalten.';

  @override
  String get signupPrivacy =>
      'Ich habe die Datenschutzhinweise für das gemeinsame Konto gelesen.';

  @override
  String get signupCloud =>
      'Ich willige ausdrücklich in Polar-Importe und das Speichern/Teilen angeforderter Aktivitätsdateien ein, einschließlich GPS und Puls als mögliche Gesundheitsdaten. Optional; lokale Analyse funktioniert ohne.';

  @override
  String get signupMarketing =>
      'Ich möchte Neuigkeiten und Angebote von Hernes Technologies zu Rundeanalyse und Results per E-Mail. Freiwillig, unter Meine Seiten widerrufbar.';
}
