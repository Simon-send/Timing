// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Norwegian Bokmål (`nb`).
class AppLocalizationsNb extends AppLocalizations {
  AppLocalizationsNb([String locale = 'nb']) : super(locale);

  @override
  String get showShootingResults => 'Vis skyteresultater';

  @override
  String get hideShootingResults => 'Skjul skyteresultater';

  @override
  String get eventSportBiathlon => 'Skiskyting';

  @override
  String get eventSportCrossCountry => 'Langrenn';

  @override
  String get biathlonStatistics => 'Skiskytterstatistikk';

  @override
  String get biathlonFinishTime => 'Sluttid';

  @override
  String get biathlonSkiTime => 'Skitid';

  @override
  String get biathlonShootingTime => 'Skytetid';

  @override
  String get biathlonHitProneLabel => 'Treff ligg';

  @override
  String get biathlonHitStandingLabel => 'Treff stå';

  @override
  String get biathlonHitTotalLabel => 'Treff totalt';

  @override
  String get biathlonAllFinishers => 'Alle fullførte';

  @override
  String get biathlonTopHalf => 'Topp 50 %';

  @override
  String get biathlonNetSkiTime => 'Netto skitid';

  @override
  String get biathlonPenaltyTime => 'Straffetid';

  @override
  String get biathlonRangeTime => 'Tid på standplass';

  @override
  String get biathlonProneTime => 'Tid liggende skyting';

  @override
  String get biathlonStandingTime => 'Tid stående skyting';

  @override
  String get biathlonTotalMisses => 'Bom totalt';

  @override
  String get biathlonProneMisses => 'Bom liggende';

  @override
  String get biathlonStandingMisses => 'Bom stående';

  @override
  String get biathlonSkiRank => 'Skiplass';

  @override
  String get biathlonNetSkiRank => 'Netto skiplass';

  @override
  String get biathlonShootingRank => 'Skyteplass';

  @override
  String get biathlonRangeRank => 'Standplassplass';

  @override
  String get biathlonPenaltyRank => 'Straffeplass';

  @override
  String get biathlonFinishRank => 'Sluttplass';

  @override
  String get biathlonPassingTime => 'Passeringstid';

  @override
  String get biathlonSplitTime => 'Deltid';

  @override
  String get biathlonPassingRank => 'Plass ved passering';

  @override
  String get biathlonSplitRank => 'Delplass';

  @override
  String get biathlonMissesLabel => 'Bom';

  @override
  String get biathlonRangeExitTime => 'Tid ut fra standplass';

  @override
  String get biathlonRangeApproach => 'Ankomst standplass';

  @override
  String get biathlonRangeEntry => 'Inn på standplass';

  @override
  String get biathlonShootingDone => 'Skyting ferdig';

  @override
  String get biathlonShootingExit => 'Ut fra skyting';

  @override
  String get biathlonRangeExitTotal => 'Ut fra standplass totalt';

  @override
  String get biathlonCumulativeMisses => 'Bom hittil';

  @override
  String get biathlonStartTime => 'Starttid';

  @override
  String get biathlonDetailSelector =>
      'Flere målinger: splitter, skyting og runder';

  @override
  String get biathlonExtraDetails => 'Alle splitter, skytinger og skirunder';

  @override
  String biathlonComparisonDescription(String group) {
    return 'Dine individuelle løp mot $group i samme klasse og konkurranseledd.';
  }

  @override
  String biathlonComparisonUnavailable(String metric, String group) {
    return 'Ingen sammenligning av $metric mot $group ennå. Referansedata for denne målingen er ikke tilgjengelige.';
  }

  @override
  String get biathlonPercentDifferenceCaption =>
      'Forskjell i prosentpoeng · over linjen er bedre';

  @override
  String biathlonDifferenceCaption(String group) {
    return 'Forskjell fra $group · over linjen er bedre';
  }

  @override
  String biathlonRaceLabel(String id) {
    return 'Løp $id';
  }

  @override
  String biathlonCohortSummary(String group, int count, int total) {
    return '$group: $count av $total fullførte';
  }

  @override
  String biathlonShootingNumber(int index) {
    return 'Skyting $index';
  }

  @override
  String biathlonSkiLap(int index) {
    return 'Skirunde $index';
  }

  @override
  String biathlonOwnValue(String value) {
    return 'Du: $value';
  }

  @override
  String biathlonYourDifference(String value) {
    return 'Din forskjell: $value';
  }

  @override
  String biathlonDecimalMisses(String value) {
    return '$value bom';
  }

  @override
  String biathlonPercentagePoints(String value) {
    return '$value prosentpoeng';
  }

  @override
  String get biathlonAverageHitPercent => 'Gjennomsnittlig treffprosent';

  @override
  String get biathlonAverageHitExplanation =>
      'Dine fullførte individuelle skiskytingsløp. Hvert løp teller likt; manglende skytingsdata utelates.';

  @override
  String get biathlonHitProne => 'Liggende';

  @override
  String get biathlonHitStanding => 'Stående';

  @override
  String get biathlonHitTotal => 'Totalt';

  @override
  String biathlonAverageRaceCount(int count) {
    return '$count løp';
  }

  @override
  String get importWaiting => 'Venter på resultater';

  @override
  String get importInProgress => 'Importerer';

  @override
  String get importPartial => 'Delvis importert';

  @override
  String get importUpdated => 'Oppdatert';

  @override
  String regressionCompareWith(String target) {
    return 'Sammenlign med: $target';
  }

  @override
  String get regressionChooseTarget => 'Velg sammenligning';

  @override
  String regressionSelectFromList(String subject) {
    return 'Velg sammenligningsverdi i resultatlisten for $subject, og trykk OK.';
  }

  @override
  String get regressionCancel => 'Avbryt';

  @override
  String get regressionApply => 'OK';

  @override
  String get appTitle => 'Resultater';

  @override
  String get eventsTitle => 'Velg et event';

  @override
  String get eventsSubtitle => 'Finn et event og åpne resultatlisten.';

  @override
  String get searchEvents => 'Søk i events';

  @override
  String get login => 'Logg inn';

  @override
  String get logout => 'Logg ut';

  @override
  String get account => 'Konto';

  @override
  String get settings => 'Innstillinger';

  @override
  String get language => 'Språk';

  @override
  String get tableDensity => 'Tabelltetthet';

  @override
  String get comfortable => 'Luftig';

  @override
  String get compact => 'Kompakt';

  @override
  String get noEventsTitle => 'Ingen events';

  @override
  String get noEventsMessage => 'Importer et EQ Timing-event først.';

  @override
  String get couldNotReadEvents => 'Kunne ikke lese events';

  @override
  String get couldNotReadResults => 'Kunne ikke lese resultater';

  @override
  String get loadingEvents => 'Laster events';

  @override
  String get loadingResults => 'Laster resultater';

  @override
  String get results => 'Resultater';

  @override
  String get classes => 'Klasser';

  @override
  String get classLabel => 'Klasse';

  @override
  String get split => 'Split';

  @override
  String get searchResults => 'Søk etter utøver, klubb eller team';

  @override
  String get athlete => 'Utøver';

  @override
  String get club => 'Klubb';

  @override
  String get shooting => 'Skyting';

  @override
  String biathlonShootingIn(int index) {
    return 'Inn skyting $index';
  }

  @override
  String get biathlonPositionProne => 'liggende';

  @override
  String get biathlonPositionStanding => 'stående';

  @override
  String get biathlonPositionUnknown => 'ukjent stilling';

  @override
  String biathlonMisses(int count) {
    return '$count bom';
  }

  @override
  String biathlonPenalty(String time) {
    return 'Straff $time';
  }

  @override
  String biathlonRankNumber(int rank) {
    return 'Nr $rank';
  }

  @override
  String get biathlonRankUnavailable => 'Nr –';

  @override
  String get time => 'Tid';

  @override
  String get gap => 'Gap';

  @override
  String get place => 'Plass';

  @override
  String get bib => 'Startnr.';

  @override
  String get date => 'Dato';

  @override
  String get sport => 'Idrett';

  @override
  String get eventId => 'Event ID';

  @override
  String get noClassesTitle => 'Ingen klasser';

  @override
  String get noClassesMessage => 'Importen har ikke skrevet klasse-data enda.';

  @override
  String get noResultsTitle => 'Ingen resultater';

  @override
  String get noResultsMessage => 'Klassen har ingen tidsrader enda.';

  @override
  String get athleteDetails => 'Utøverdetaljer';

  @override
  String get splitBreakdown => 'Splitoversikt';

  @override
  String get sprintPodiumTitle => 'Topp 3 sammenlagt';

  @override
  String sprintPodiumCumulative(String time, int count) {
    return 'Snitt fra start $time ($count av 3)';
  }

  @override
  String sprintPodiumLeg(String time, int count) {
    return 'Snitt for splitt $time ($count av 3)';
  }

  @override
  String get backToResults => 'Tilbake til resultater';

  @override
  String get email => 'E-post';

  @override
  String get password => 'Passord';

  @override
  String get signInWithGoogle => 'Fortsett med Google';

  @override
  String get signInWithEmail => 'Logg inn med e-post';

  @override
  String get createAccount => 'Opprett konto';

  @override
  String get connectAthlete => 'Koble til utøver';

  @override
  String get connectAthleteDescription =>
      'Søk på fullt navn for å koble kontoen din til riktig utøver.';

  @override
  String get connectAthleteOnboardingTitle => 'Finn utøveren din';

  @override
  String get connectAthleteOnboardingDescription =>
      'Koble kontoen din til egne resultater, eller velg Ikke nå.';

  @override
  String get fullName => 'Fullt navn';

  @override
  String get findAthlete => 'Finn utøver';

  @override
  String get noAthleteMatches => 'Fant ingen utøver med dette fulle navnet.';

  @override
  String get notNow => 'Ikke nå';

  @override
  String get enterFullName => 'Skriv inn fullt navn først.';

  @override
  String athleteLinked(String name) {
    return '$name er koblet til kontoen';
  }

  @override
  String get couldNotReadAthleteLink => 'Kunne ikke lese utøverkoblingen';

  @override
  String get settingsSyncFailed =>
      'Kunne ikke lagre eller synkronisere innstillingene. Valget ditt er fortsatt valgt.';

  @override
  String get settingsRetry => 'Prøv igjen';

  @override
  String get seasonTitle => 'Sesonger';

  @override
  String get seasonAll => 'Alle sesonger';

  @override
  String get seasonUnknown => 'Ukjent sesong';

  @override
  String seasonRaceCount(int count) {
    return '$count løp';
  }

  @override
  String seasonCompletedCount(int count) {
    return '$count fullførte løp';
  }

  @override
  String seasonObservationCount(int count) {
    return '$count gyldige observasjoner';
  }

  @override
  String seasonUnassignedNotice(int count) {
    return '$count løp har ukjent sesong. De vises i listen; velg Alle sesonger for å ta dem med i statistikken.';
  }

  @override
  String get seasonStatisticsHint =>
      'Statistikk utelater ikke-fullførte løp og manglende målinger.';

  @override
  String get shootingSelectionTitle => 'Valgte skytinger';

  @override
  String get shootingMetric => 'Måltall';

  @override
  String get shootingSelection => 'Skytinger';

  @override
  String get shootingAll => 'Alle skytinger';

  @override
  String get shootingFirstProne => '1. ligg';

  @override
  String get shootingSecondProne => '2. ligg';

  @override
  String get shootingFirstStanding => '1. stå';

  @override
  String get shootingSecondStanding => '2. stå';

  @override
  String get shootingHits => 'Treff';

  @override
  String shootingValidCount(int valid, int count) {
    return '$valid av $count skytinger har en måling';
  }

  @override
  String get shootingNoMatch => 'Ingen tilsvarende skyting er registrert.';

  @override
  String get shootingAmbiguous =>
      'Tidligere skytinger mangler eller har ukjent stilling. Nummeret kan ikke fastslås.';

  @override
  String get shootingIncomplete =>
      'Noen skytinger, stillinger eller målinger mangler.';

  @override
  String get shootingRelayUnavailable =>
      'Treff og bom er utilgjengelig: stafettdata skiller ikke reserveskudd fra strafferunder. Standplasstid vises når den er registrert.';

  @override
  String get shootingExcluded =>
      'Dette resultatet er utelukket fra statistikken.';

  @override
  String get shootingRelayPositionsUnavailable =>
      'Skytestillinger er utilgjengelig for hele stafettlag. Velg Alle skytinger for registrerte standplasstider.';

  @override
  String get seasonShootingTitle => 'Skytestatistikk for sesongen';

  @override
  String get seasonShootingExplanation =>
      'For valgte skytinger. Treffprosent bruker kjente femskuddsserier; stafetteskudd er utelatt. Antall gjelder registrerte serier. Manglende serier og usikker rekkefølge gjettes ikke.';

  @override
  String get seasonShootingHitPercent => 'Treffprosent';

  @override
  String get seasonShootingAverageMisses => 'Gjennomsnittlige bom per serie';

  @override
  String get seasonShootingMeanRangeTime => 'Gjennomsnittlig standplasstid';

  @override
  String get seasonShootingMedianRangeTime => 'Median standplasstid';

  @override
  String seasonShootingCoverage(int valid, int missing) {
    return '$valid gyldige serier · $missing manglende målinger';
  }

  @override
  String seasonShootingUnavailableRaces(int count) {
    return 'Løp uten registrerte serier som kan velges: $count';
  }

  @override
  String seasonShootingKnownShots(int hits, int shots) {
    return '$hits treff / $shots kjente skudd';
  }

  @override
  String get seasonDistributionTitle => 'Sesongfordeling';

  @override
  String seasonDistributionSeriesCount(int count) {
    return 'n = $count målte serier · hver observasjon er én serie';
  }

  @override
  String seasonDistributionSeconds(String value) {
    return '$value s';
  }

  @override
  String get seasonDistributionEmpty =>
      'Ingen gyldige målinger for dette utvalget.';

  @override
  String get seasonDistributionLowData =>
      'Svært lite datagrunnlag: færre enn 5 serier. Tolk fordelingen med varsomhet.';

  @override
  String seasonDistributionMean(String value) {
    return 'Snitt: $value';
  }

  @override
  String seasonDistributionMedian(String value) {
    return 'Median: $value';
  }

  @override
  String get seasonDistributionShowChart => 'Vis graf';

  @override
  String get seasonDistributionShowTable => 'Vis tilgjengelig tabell';

  @override
  String get seasonDistributionCount => 'Antall';

  @override
  String get seasonDistributionShare => 'Andel';

  @override
  String get seasonDistributionSelectBin =>
      'Velg en søyle eller et intervall for å se løpene og seriene som bidrar.';

  @override
  String seasonDistributionIntervals(int count) {
    return 'Ønsket antall intervaller: $count';
  }

  @override
  String get seasonDistributionContributions => 'Løp og serier som bidrar';

  @override
  String get seasonDistributionNoContributions =>
      'Ingen serier i dette intervallet.';

  @override
  String get comparisonTitle => 'Sammenlign sesonger';

  @override
  String get comparisonSport => 'Skiskyting';

  @override
  String get comparisonProgram => 'Program';

  @override
  String get comparisonSeasonA => 'Sesong A';

  @override
  String get comparisonSeasonB => 'Sesong B';

  @override
  String get comparisonNeedTwoSeasons =>
      'Sammenligning krever to skiskyttersesonger med kjent dato.';

  @override
  String get comparisonNoProgram =>
      'Ingen entydig sammenlignbare programmer er kjent. Eksplisitt disiplinmetadata for klasse eller arrangement kreves.';

  @override
  String comparisonUnknownCoverage(int unknownSeason, int unknownProgram) {
    return 'Utelatt grunnlag: $unknownSeason løp uten kjent skiskytteridrett/dato; $unknownProgram med ukjent eller tvetydig program.';
  }

  @override
  String comparisonRaceCoverage(int finished, int excluded) {
    return '$finished fullførte løp · $excluded ufullførte løp utelatt';
  }

  @override
  String get comparisonShowCounts => 'Vis antall';

  @override
  String comparisonFilters(
    String sport,
    String program,
    String metric,
    String selection,
  ) {
    return 'Filtre: $sport · $program · $metric · $selection';
  }

  @override
  String get comparisonPositionCaution =>
      'Stillingsvalg er utilgjengelige når historiske skytestillinger ikke kan bekreftes. Alle beholder kjente målte serier.';

  @override
  String comparisonDeltaPoints(String value) {
    return 'Forskjell i treffprosent (B − A): $value prosentpoeng';
  }

  @override
  String comparisonDeltaMisses(String value) {
    return 'Forskjell i gjennomsnittlig bom (B − A): $value per serie';
  }

  @override
  String comparisonDeltaSeconds(String value) {
    return 'Forskjell i gjennomsnittlig standplasstid (B − A): $value s';
  }

  @override
  String get comparisonCaution =>
      'Forskjellene beskriver registrerte serier, ikke sikker forbedring. Små utvalg, deltakergrunnlag og forhold kan variere.';

  @override
  String get comparisonSprint => 'Sprint';

  @override
  String get comparisonIndividual => 'Normal';

  @override
  String get comparisonShortIndividual => 'Kort normal';

  @override
  String get comparisonPursuit => 'Jaktstart';

  @override
  String get comparisonMassStart => 'Fellesstart';

  @override
  String get comparisonSuperSprint => 'Supersprint';

  @override
  String get comparisonRelay => 'Stafett';

  @override
  String get accountPrivacyAcknowledgement =>
      'Jeg har lest personvernerklæringen for den felles kontoen i Rundeanalyse og Results.';

  @override
  String get accountPrivacyNoticeTitle => 'Personvern for kontoen';

  @override
  String get accountPrivacyNoticeBody =>
      'Hernes Technologies (org.nr. 938426074) er behandlingsansvarlig. E-post, konto-ID og eventuelt navn fra innloggingsleverandøren brukes for å levere den felles kontoen du ber om. Firebase/Google Cloud leverer innlogging og lagring. Firebase Authentication behandler data i USA. Kontoopplysningene beholdes til kontoen slettes.\n\nJeg samtykker uttrykkelig til Polar-import og til lagring/deling av aktivitetsfiler når jeg ber om det, inkludert GPS og puls som kan være helseopplysninger. Skylagring er obligatorisk ved registrering. Du kan slå den av og på under personverninnstillingene etterpå. Reklamemail er et eget frivillig valg som starter avslått og kan trekkes tilbake på Min side. Lokal analyse krever ingen avkryssing.\n\nBe om innsyn, retting, sletting, begrensning eller dataportabilitet på contact@plotting.live. Vi svarer innen én måned. Du kan klage til Datatilsynet.\n\nhttps://analyse.plotting.live/privacy.html';

  @override
  String get accountPrivacyNoticeClose => 'Lukk';

  @override
  String get finishSignup => 'Fullfør registrering';

  @override
  String get saveConsentChoices => 'Lagre valg';

  @override
  String get consentSaveFailed =>
      'Valgene er ikke bekreftet lagret. Oppdater eller prøv igjen.';

  @override
  String get reloadConsentChoices => 'Oppdater valg';

  @override
  String get consentSettingsTitle => 'Personvern og e-post';

  @override
  String get consentWithdrawTitle => 'Trekke tilbake skylagring?';

  @override
  String get consentWithdrawBody =>
      'Dette stopper Polar-import og ny lagring/deling, og sletter lagrede analyser, grupper du eier med alle bidrag og dine kontotilknyttede bidrag i andre grupper. Konto, innstillinger og e-postvalg beholdes. Dette kan ikke angres.';

  @override
  String get consentWithdrawConfirm => 'Trekk tilbake og slett aktivitetsdata';

  @override
  String get consentCleanupPending =>
      'Samtykket er trukket tilbake, men slettingen er ikke fullført. Fortsett oppryddingen.';

  @override
  String get consentResumeCleanup => 'Fortsett sletting';

  @override
  String get consentSaved => 'Valgene er lagret.';

  @override
  String get consentEmailRegistrationFailed =>
      'Kontoen er opprettet og bekreftelsesmail sendt, men valgene er ikke bekreftet lagret. Bekreft e-post og logg inn for å fullføre registreringen.';

  @override
  String get registrationCloud =>
      'Jeg samtykker uttrykkelig til Polar-import og til lagring/deling av aktivitetsfiler når jeg ber om det, inkludert GPS og puls som kan være helseopplysninger. Skylagring er obligatorisk ved registrering. Du kan slå den av og på under personverninnstillingene etterpå.';

  @override
  String get signupPrivacy =>
      'Jeg har lest personvernerklæringen for den felles kontoen.';

  @override
  String get signupCloud =>
      'Jeg samtykker uttrykkelig til Polar-import og til lagring/deling av aktivitetsfiler når jeg ber om det, inkludert GPS og puls som kan være helseopplysninger. Valgfritt; lokal analyse virker uten.';

  @override
  String get signupMarketing =>
      'Jeg ønsker nyheter og tilbud fra Hernes Technologies om Rundeanalyse og Results på e-post. Valgfritt, og kan trekkes tilbake på Mine sider.';
}
