// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Swedish (`sv`).
class AppLocalizationsSv extends AppLocalizations {
  AppLocalizationsSv([String locale = 'sv']) : super(locale);

  @override
  String get showShootingResults => 'Visa skytteresultat';

  @override
  String get hideShootingResults => 'Dölj skytteresultat';

  @override
  String get eventSportBiathlon => 'Skidskytte';

  @override
  String get eventSportCrossCountry => 'Längdskidåkning';

  @override
  String get biathlonStatistics => 'Skidskyttestatistik';

  @override
  String get biathlonFinishTime => 'Sluttid';

  @override
  String get biathlonSkiTime => 'Skidtid';

  @override
  String get biathlonShootingTime => 'Skjuttid';

  @override
  String get biathlonHitProneLabel => 'Träffprocent liggande';

  @override
  String get biathlonHitStandingLabel => 'Träffprocent stående';

  @override
  String get biathlonHitTotalLabel => 'Total träffprocent';

  @override
  String get biathlonAllFinishers => 'Alla som gått i mål';

  @override
  String get biathlonTopHalf => 'Bästa 50 %';

  @override
  String get biathlonNetSkiTime => 'Netto skidtid';

  @override
  String get biathlonPenaltyTime => 'Strafftid';

  @override
  String get biathlonRangeTime => 'Tid på skjutvallen';

  @override
  String get biathlonProneTime => 'Tid för liggande skytte';

  @override
  String get biathlonStandingTime => 'Tid för stående skytte';

  @override
  String get biathlonTotalMisses => 'Bom totalt';

  @override
  String get biathlonProneMisses => 'Bom liggande';

  @override
  String get biathlonStandingMisses => 'Bom stående';

  @override
  String get biathlonSkiRank => 'Skidplacering';

  @override
  String get biathlonNetSkiRank => 'Netto skidplacering';

  @override
  String get biathlonShootingRank => 'Skjutplacering';

  @override
  String get biathlonRangeRank => 'Placering på skjutvallen';

  @override
  String get biathlonPenaltyRank => 'Straffplacering';

  @override
  String get biathlonFinishRank => 'Slutplacering';

  @override
  String get biathlonPassingTime => 'Passeringstid';

  @override
  String get biathlonSplitTime => 'Deltid';

  @override
  String get biathlonPassingRank => 'Placering vid passering';

  @override
  String get biathlonSplitRank => 'Delplacering';

  @override
  String get biathlonMissesLabel => 'Bom';

  @override
  String get biathlonRangeExitTime => 'Tid ut från skjutvallen';

  @override
  String get biathlonRangeApproach => 'Ankomst till skjutvallen';

  @override
  String get biathlonRangeEntry => 'In på skjutvallen';

  @override
  String get biathlonShootingDone => 'Skytte klart';

  @override
  String get biathlonShootingExit => 'Ut från skyttet';

  @override
  String get biathlonRangeExitTotal => 'Total tid ut från skjutvallen';

  @override
  String get biathlonCumulativeMisses => 'Bom hittills';

  @override
  String get biathlonStartTime => 'Starttid';

  @override
  String get biathlonDetailSelector =>
      'Fler mätningar: mellantider, skytte och varv';

  @override
  String get biathlonExtraDetails =>
      'Alla mellantider, skjutningar och skidvarv';

  @override
  String biathlonComparisonDescription(String group) {
    return 'Dina individuella lopp jämfört med $group i samma klass och tävlingsdel.';
  }

  @override
  String biathlonComparisonUnavailable(String metric, String group) {
    return 'Ingen jämförelse av $metric med $group ännu. Referensdata för denna mätning saknas.';
  }

  @override
  String get biathlonPercentDifferenceCaption =>
      'Skillnad i procentenheter · över linjen är bättre';

  @override
  String biathlonDifferenceCaption(String group) {
    return 'Skillnad från $group · över linjen är bättre';
  }

  @override
  String biathlonRaceLabel(String id) {
    return 'Lopp $id';
  }

  @override
  String biathlonCohortSummary(String group, int count, int total) {
    return '$group: $count av $total som gått i mål';
  }

  @override
  String biathlonShootingNumber(int index) {
    return 'Skjutning $index';
  }

  @override
  String biathlonSkiLap(int index) {
    return 'Skidvarv $index';
  }

  @override
  String biathlonOwnValue(String value) {
    return 'Du: $value';
  }

  @override
  String biathlonYourDifference(String value) {
    return 'Din skillnad: $value';
  }

  @override
  String biathlonDecimalMisses(String value) {
    return '$value bom';
  }

  @override
  String biathlonPercentagePoints(String value) {
    return '$value procentenheter';
  }

  @override
  String get biathlonAverageHitPercent => 'Genomsnittlig träffprocent';

  @override
  String get biathlonAverageHitExplanation =>
      'Dina fullföljda individuella skidskyttelopp. Varje lopp väger lika; saknade skjutdata utelämnas.';

  @override
  String get biathlonHitProne => 'Liggande';

  @override
  String get biathlonHitStanding => 'Stående';

  @override
  String get biathlonHitTotal => 'Totalt';

  @override
  String biathlonAverageRaceCount(int count) {
    return '$count lopp';
  }

  @override
  String get importWaiting => 'Väntar på resultat';

  @override
  String get importInProgress => 'Importerar';

  @override
  String get importPartial => 'Delvis importerat';

  @override
  String get importUpdated => 'Uppdaterat';

  @override
  String regressionCompareWith(String target) {
    return 'Jämför med: $target';
  }

  @override
  String get regressionChooseTarget => 'Välj jämförelse';

  @override
  String regressionSelectFromList(String subject) {
    return 'Välj ett jämförelsevärde i resultatlistan för $subject och tryck på OK.';
  }

  @override
  String get regressionCancel => 'Avbryt';

  @override
  String get regressionApply => 'OK';

  @override
  String get appTitle => 'Resultat';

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
  String get searchResults => 'Sök efter idrottare, klubb eller lag';

  @override
  String get athlete => 'Athlete';

  @override
  String get club => 'Club';

  @override
  String get shooting => 'Shooting';

  @override
  String biathlonShootingIn(int index) {
    return 'In till skjutning $index';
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
  String get biathlonRankUnavailable => 'Nr –';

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
  String get sprintPodiumTitle => 'Topp 3 totalt';

  @override
  String sprintPodiumCumulative(String time, int count) {
    return 'Snitt från start $time ($count av 3)';
  }

  @override
  String sprintPodiumLeg(String time, int count) {
    return 'Snitt för delsträckan $time ($count av 3)';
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
      'Det gick inte att spara eller synkronisera inställningarna. Ditt val finns kvar.';

  @override
  String get settingsRetry => 'Försök igen';

  @override
  String get seasonTitle => 'Säsonger';

  @override
  String get seasonAll => 'Alla säsonger';

  @override
  String get seasonUnknown => 'Okänd säsong';

  @override
  String seasonRaceCount(int count) {
    return '$count lopp';
  }

  @override
  String seasonCompletedCount(int count) {
    return '$count fullföljda lopp';
  }

  @override
  String seasonObservationCount(int count) {
    return '$count giltiga observationer';
  }

  @override
  String seasonUnassignedNotice(int count) {
    return '$count lopp saknar säsong. De visas i listan; välj Alla säsonger för att ta med dem i statistiken.';
  }

  @override
  String get seasonStatisticsHint =>
      'Statistiken utesluter ej fullföljda lopp och saknade mätvärden.';

  @override
  String get shootingSelectionTitle => 'Valda skjutningar';

  @override
  String get shootingMetric => 'Mått';

  @override
  String get shootingSelection => 'Skjutningar';

  @override
  String get shootingAll => 'Alla skjutningar';

  @override
  String get shootingFirstProne => '1:a liggande';

  @override
  String get shootingSecondProne => '2:a liggande';

  @override
  String get shootingFirstStanding => '1:a stående';

  @override
  String get shootingSecondStanding => '2:a stående';

  @override
  String get shootingHits => 'Träffar';

  @override
  String shootingValidCount(int valid, int count) {
    return '$valid av $count skjutningar har ett mätvärde';
  }

  @override
  String get shootingNoMatch => 'Ingen motsvarande skjutning är registrerad.';

  @override
  String get shootingAmbiguous =>
      'Tidigare skjutningar saknas eller har okänd ställning. Numret kan inte fastställas.';

  @override
  String get shootingIncomplete =>
      'Vissa skjutningar, ställningar eller mätvärden saknas.';

  @override
  String get shootingRelayUnavailable =>
      'Träffar och bom är inte tillgängliga: stafettdata skiljer inte extraskott från straffrundor. Skjutvallstid visas när den finns.';

  @override
  String get shootingExcluded => 'Detta resultat ingår inte i statistiken.';

  @override
  String get shootingRelayPositionsUnavailable =>
      'Skjutställningar är inte tillgängliga för hela stafettlag. Välj Alla skjutningar för registrerade skjutvallstider.';

  @override
  String get seasonShootingTitle => 'Säsongens skyttestatistik';

  @override
  String get seasonShootingExplanation =>
      'För valda skjutningar. Träffprocenten använder kända femskottsserier; stafettskott utesluts. Antalen gäller registrerade serier. Saknade serier och osäker ordning uppskattas inte.';

  @override
  String get seasonShootingHitPercent => 'Träffprocent';

  @override
  String get seasonShootingAverageMisses => 'Genomsnittliga bom per serie';

  @override
  String get seasonShootingMeanRangeTime => 'Genomsnittlig tid på skjutvallen';

  @override
  String get seasonShootingMedianRangeTime => 'Mediantid på skjutvallen';

  @override
  String seasonShootingCoverage(int valid, int missing) {
    return '$valid giltiga serier · $missing saknade mätningar';
  }

  @override
  String seasonShootingUnavailableRaces(int count) {
    return 'Lopp utan registrerade serier som kan väljas: $count';
  }

  @override
  String seasonShootingKnownShots(int hits, int shots) {
    return '$hits träffar / $shots kända skott';
  }

  @override
  String get seasonDistributionTitle => 'Säsongsfördelning';

  @override
  String seasonDistributionSeriesCount(int count) {
    return 'n = $count uppmätta serier · varje observation är en serie';
  }

  @override
  String seasonDistributionSeconds(String value) {
    return '$value s';
  }

  @override
  String get seasonDistributionEmpty =>
      'Inga giltiga mätningar för detta urval.';

  @override
  String get seasonDistributionLowData =>
      'Mycket litet underlag: färre än 5 serier. Tolka fördelningen med försiktighet.';

  @override
  String seasonDistributionMean(String value) {
    return 'Medelvärde: $value';
  }

  @override
  String seasonDistributionMedian(String value) {
    return 'Median: $value';
  }

  @override
  String get seasonDistributionShowChart => 'Visa diagram';

  @override
  String get seasonDistributionShowTable => 'Visa tillgänglig tabell';

  @override
  String get seasonDistributionCount => 'Antal';

  @override
  String get seasonDistributionShare => 'Andel';

  @override
  String get seasonDistributionSelectBin =>
      'Välj en stapel eller ett intervall för att se bidragande lopp och serier.';

  @override
  String seasonDistributionIntervals(int count) {
    return 'Önskat antal intervall: $count';
  }

  @override
  String get seasonDistributionContributions => 'Bidragande lopp och serier';

  @override
  String get seasonDistributionNoContributions =>
      'Inga serier i detta intervall.';

  @override
  String get comparisonTitle => 'Jämför säsonger';

  @override
  String get comparisonSport => 'Skidskytte';

  @override
  String get comparisonProgram => 'Program';

  @override
  String get comparisonSeasonA => 'Säsong A';

  @override
  String get comparisonSeasonB => 'Säsong B';

  @override
  String get comparisonNeedTwoSeasons =>
      'Jämförelsen kräver två skidskyttesäsonger med kända datum.';

  @override
  String get comparisonNoProgram =>
      'Inget entydigt jämförbart program är känt. Explicit disciplininformation för klass eller evenemang krävs.';

  @override
  String comparisonUnknownCoverage(int unknownSeason, int unknownProgram) {
    return 'Uteslutet underlag: $unknownSeason lopp utan känd skidskyttesport/datum; $unknownProgram med okänt eller tvetydigt program.';
  }

  @override
  String comparisonRaceCoverage(int finished, int excluded) {
    return '$finished slutförda lopp · $excluded ej slutförda lopp uteslutna';
  }

  @override
  String get comparisonShowCounts => 'Visa antal';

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
      'Positionsval är otillgängliga när historiska skjutpositioner inte kan verifieras. Alla behåller kända uppmätta serier.';

  @override
  String comparisonDeltaPoints(String value) {
    return 'Skillnad i träffprocent (B − A): $value procentenheter';
  }

  @override
  String comparisonDeltaMisses(String value) {
    return 'Skillnad i genomsnittliga bom (B − A): $value per serie';
  }

  @override
  String comparisonDeltaSeconds(String value) {
    return 'Skillnad i genomsnittlig skjutvallstid (B − A): $value s';
  }

  @override
  String get comparisonCaution =>
      'Skillnaderna beskriver registrerade serier, inte bevisad förbättring. Små urval, deltagargrupper och förhållanden kan skilja sig.';

  @override
  String get comparisonSprint => 'Sprint';

  @override
  String get comparisonIndividual => 'Distans';

  @override
  String get comparisonShortIndividual => 'Kort distans';

  @override
  String get comparisonPursuit => 'Jaktstart';

  @override
  String get comparisonMassStart => 'Masstart';

  @override
  String get comparisonSuperSprint => 'Supersprint';

  @override
  String get comparisonRelay => 'Stafett';

  @override
  String get accountPrivacyAcknowledgement =>
      'Jag har läst integritetsinformationen för det gemensamma kontot i Rundeanalyse och Results.';

  @override
  String get accountPrivacyNoticeTitle => 'Kontots integritet';

  @override
  String get accountPrivacyNoticeBody =>
      'Hernes Technologies (organisationsnummer 938426074) är personuppgiftsansvarig. E-post, konto-ID och eventuellt namn från inloggningsleverantören används för det gemensamma konto du begär. Firebase/Google Cloud tillhandahåller inloggning och lagring. Firebase Authentication behandlar data i USA. Kontouppgifter behålls tills kontot raderas.\n\nJag samtycker uttryckligen till Polar-import och att spara/dela aktivitetsfiler när jag ber om det, inklusive GPS och puls som kan vara hälsouppgifter. Molnlagring krävs vid registrering. Du kan senare stänga av och slå på den i integritetsinställningarna. Reklammejl är ett eget frivilligt val, avstängt från början och kan återkallas där. Lokal analys kräver ingen avkryssning.\n\nBegär tillgång, rättelse, radering, begränsning eller dataportabilitet på contact@plotting.live. Vi svarar inom en månad. Du kan klaga hos norska Datatilsynet.\n\nhttps://analyse.plotting.live/privacy.html';

  @override
  String get accountPrivacyNoticeClose => 'Stäng';

  @override
  String get finishSignup => 'Slutför registrering';

  @override
  String get saveConsentChoices => 'Spara val';

  @override
  String get consentSaveFailed =>
      'Valen är inte bekräftat sparade. Uppdatera eller försök igen.';

  @override
  String get reloadConsentChoices => 'Uppdatera val';

  @override
  String get consentSettingsTitle => 'Integritet och e-post';

  @override
  String get consentWithdrawTitle => 'Återkalla molnsamtycke?';

  @override
  String get consentWithdrawBody =>
      'Detta stoppar Polar-import och ny lagring/delning och raderar sparade analyser, grupper du äger med alla bidrag och dina kontokopplade bidrag i andra grupper. Konto, inställningar och e-postval behålls. Detta kan inte ångras.';

  @override
  String get consentWithdrawConfirm => 'Återkalla och radera aktivitetsdata';

  @override
  String get consentCleanupPending =>
      'Samtycket är återkallat men raderingen är inte klar. Fortsätt rensningen.';

  @override
  String get consentResumeCleanup => 'Fortsätt radering';

  @override
  String get consentSaved => 'Valen har sparats.';

  @override
  String get consentEmailRegistrationFailed =>
      'Kontot har skapats och bekräftelsemejl skickats, men valen är inte bekräftat sparade. Bekräfta e-post och logga in för att slutföra registreringen.';

  @override
  String get registrationCloud =>
      'Jag samtycker uttryckligen till Polar-import och att spara/dela aktivitetsfiler när jag ber om det, inklusive GPS och puls som kan vara hälsouppgifter. Molnlagring krävs vid registrering. Du kan senare stänga av och slå på den i integritetsinställningarna.';

  @override
  String get signupPrivacy =>
      'Jag har läst integritetsinformationen för det gemensamma kontot.';

  @override
  String get signupCloud =>
      'Jag samtycker uttryckligen till Polar-import och att spara/dela aktivitetsfiler när jag ber om det, inklusive GPS och puls som kan vara hälsouppgifter. Valfritt; lokal analys fungerar utan.';

  @override
  String get signupMarketing =>
      'Jag vill få nyheter och erbjudanden från Hernes Technologies om Rundeanalyse och Results via e-post. Valfritt, kan återkallas på Mina sidor.';
}
