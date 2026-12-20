// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Finnish (`fi`).
class AppLocalizationsFi extends AppLocalizations {
  AppLocalizationsFi([String locale = 'fi']) : super(locale);

  @override
  String get showShootingResults => 'Näytä ampumatulokset';

  @override
  String get hideShootingResults => 'Piilota ampumatulokset';

  @override
  String get eventSportBiathlon => 'Ampumahiihto';

  @override
  String get eventSportCrossCountry => 'Maastohiihto';

  @override
  String get biathlonStatistics => 'Ampumahiihtotilastot';

  @override
  String get biathlonFinishTime => 'Loppuaika';

  @override
  String get biathlonSkiTime => 'Hiihtoaika';

  @override
  String get biathlonShootingTime => 'Ampuma-aika';

  @override
  String get biathlonHitProneLabel => 'Makuuosumaprosentti';

  @override
  String get biathlonHitStandingLabel => 'Pystyosumaprosentti';

  @override
  String get biathlonHitTotalLabel => 'Kokonaisosumaprosentti';

  @override
  String get biathlonAllFinishers => 'Kaikki maaliin tulleet';

  @override
  String get biathlonTopHalf => 'Paras 50 %';

  @override
  String get biathlonNetSkiTime => 'Nettohiihtoaika';

  @override
  String get biathlonPenaltyTime => 'Sakkoaika';

  @override
  String get biathlonRangeTime => 'Aika ampumapaikalla';

  @override
  String get biathlonProneTime => 'Makuuammunnan aika';

  @override
  String get biathlonStandingTime => 'Pystyammunnan aika';

  @override
  String get biathlonTotalMisses => 'Ohilaukaukset yhteensä';

  @override
  String get biathlonProneMisses => 'Makuuammunnan ohilaukaukset';

  @override
  String get biathlonStandingMisses => 'Pystyammunnan ohilaukaukset';

  @override
  String get biathlonSkiRank => 'Hiihtosijoitus';

  @override
  String get biathlonNetSkiRank => 'Nettohiihtosijoitus';

  @override
  String get biathlonShootingRank => 'Ampumasijoitus';

  @override
  String get biathlonRangeRank => 'Ampumapaikan sijoitus';

  @override
  String get biathlonPenaltyRank => 'Sakkoajan sijoitus';

  @override
  String get biathlonFinishRank => 'Loppusijoitus';

  @override
  String get biathlonPassingTime => 'Ohitusaika';

  @override
  String get biathlonSplitTime => 'Väliaika';

  @override
  String get biathlonPassingRank => 'Sijoitus ohituksessa';

  @override
  String get biathlonSplitRank => 'Osuussijoitus';

  @override
  String get biathlonMissesLabel => 'Ohilaukaukset';

  @override
  String get biathlonRangeExitTime => 'Ampumapaikalta poistumisaika';

  @override
  String get biathlonRangeApproach => 'Saapuminen ampumapaikalle';

  @override
  String get biathlonRangeEntry => 'Ampumapaikalle tulo';

  @override
  String get biathlonShootingDone => 'Ammunta valmis';

  @override
  String get biathlonShootingExit => 'Poistuminen ammunnasta';

  @override
  String get biathlonRangeExitTotal =>
      'Kokonaisaika ampumapaikalta poistumiseen';

  @override
  String get biathlonCumulativeMisses => 'Ohilaukaukset tähän asti';

  @override
  String get biathlonStartTime => 'Lähtöaika';

  @override
  String get biathlonDetailSelector =>
      'Lisää mittareita: väliajat, ammunnat ja kierrokset';

  @override
  String get biathlonExtraDetails =>
      'Kaikki väliajat, ammunnat ja hiihtokierrokset';

  @override
  String biathlonComparisonDescription(String group) {
    return 'Omat yksilökilpailusi verrattuna ryhmään $group samassa sarjassa ja kilpailuvaiheessa.';
  }

  @override
  String biathlonComparisonUnavailable(String metric, String group) {
    return 'Mittarin $metric vertailu ryhmään $group ei ole vielä saatavilla. Tämän mittarin vertailutiedot puuttuvat.';
  }

  @override
  String get biathlonPercentDifferenceCaption =>
      'Ero prosenttiyksikköinä · viivan yläpuolella on parempi';

  @override
  String biathlonDifferenceCaption(String group) {
    return 'Ero ryhmään $group · viivan yläpuolella on parempi';
  }

  @override
  String biathlonRaceLabel(String id) {
    return 'Kilpailu $id';
  }

  @override
  String biathlonCohortSummary(String group, int count, int total) {
    return '$group: $count maaliin tullutta $total:stä';
  }

  @override
  String biathlonShootingNumber(int index) {
    return 'Ammunta $index';
  }

  @override
  String biathlonSkiLap(int index) {
    return 'Hiihtokierros $index';
  }

  @override
  String biathlonOwnValue(String value) {
    return 'Sinä: $value';
  }

  @override
  String biathlonYourDifference(String value) {
    return 'Oma erosi: $value';
  }

  @override
  String biathlonDecimalMisses(String value) {
    return '$value ohilaukausta';
  }

  @override
  String biathlonPercentagePoints(String value) {
    return '$value prosenttiyksikköä';
  }

  @override
  String get biathlonAverageHitPercent => 'Keskimääräinen osumaprosentti';

  @override
  String get biathlonAverageHitExplanation =>
      'Loppuun suoritetut henkilökohtaiset ampumahiihtokilpailusi. Jokaisella kilpailulla on sama paino; puuttuvat ammuntatiedot jätetään pois.';

  @override
  String get biathlonHitProne => 'Makuu';

  @override
  String get biathlonHitStanding => 'Pysty';

  @override
  String get biathlonHitTotal => 'Yhteensä';

  @override
  String biathlonAverageRaceCount(int count) {
    return '$count kilpailua';
  }

  @override
  String get importWaiting => 'Odotetaan tuloksia';

  @override
  String get importInProgress => 'Tuodaan';

  @override
  String get importPartial => 'Osittain tuotu';

  @override
  String get importUpdated => 'Päivitetty';

  @override
  String regressionCompareWith(String target) {
    return 'Vertaa kohteeseen: $target';
  }

  @override
  String get regressionChooseTarget => 'Valitse vertailu';

  @override
  String regressionSelectFromList(String subject) {
    return 'Valitse tulosluettelosta vertailuarvo kohteelle $subject ja paina OK.';
  }

  @override
  String get regressionCancel => 'Peruuta';

  @override
  String get regressionApply => 'OK';

  @override
  String get appTitle => 'Tulokset';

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
  String get searchResults => 'Hae urheilijaa, seuraa tai joukkuetta';

  @override
  String get athlete => 'Athlete';

  @override
  String get club => 'Club';

  @override
  String get shooting => 'Shooting';

  @override
  String biathlonShootingIn(int index) {
    return 'Ampumapaikalle $index';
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
  String get biathlonRankUnavailable => 'Nro –';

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
  String get sprintPodiumTitle => 'Lopputulosten 3 parasta';

  @override
  String sprintPodiumCumulative(String time, int count) {
    return 'Keskiaika lähdöstä $time ($count/3)';
  }

  @override
  String sprintPodiumLeg(String time, int count) {
    return 'Osuuden keskiaika $time ($count/3)';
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
      'Asetuksia ei voitu tallentaa tai synkronoida. Valintasi säilyy.';

  @override
  String get settingsRetry => 'Yritä uudelleen';

  @override
  String get seasonTitle => 'Kaudet';

  @override
  String get seasonAll => 'Kaikki kaudet';

  @override
  String get seasonUnknown => 'Tuntematon kausi';

  @override
  String seasonRaceCount(int count) {
    return '$count kilpailua';
  }

  @override
  String seasonCompletedCount(int count) {
    return '$count loppuun suoritettua kilpailua';
  }

  @override
  String seasonObservationCount(int count) {
    return '$count kelvollista havaintoa';
  }

  @override
  String seasonUnassignedNotice(int count) {
    return '$count kilpailulla ei ole kautta. Ne näkyvät luettelossa; sisällytä ne tilastoihin valitsemalla Kaikki kaudet.';
  }

  @override
  String get seasonStatisticsHint =>
      'Tilastot eivät sisällä keskeytettyjä kilpailuja eivätkä puuttuvia mittauksia.';

  @override
  String get shootingSelectionTitle => 'Valitut ammunnat';

  @override
  String get shootingMetric => 'Mittari';

  @override
  String get shootingSelection => 'Ammunnat';

  @override
  String get shootingAll => 'Kaikki ammunnat';

  @override
  String get shootingFirstProne => '1. makuu';

  @override
  String get shootingSecondProne => '2. makuu';

  @override
  String get shootingFirstStanding => '1. pysty';

  @override
  String get shootingSecondStanding => '2. pysty';

  @override
  String get shootingHits => 'Osumat';

  @override
  String shootingValidCount(int valid, int count) {
    return '$valid ammunnalla $count:sta on mittaustulos';
  }

  @override
  String get shootingNoMatch => 'Vastaavaa ammuntaa ei ole kirjattu.';

  @override
  String get shootingAmbiguous =>
      'Aikaisempia ammuntoja puuttuu tai niiden asento on tuntematon. Järjestysnumeroa ei voi määrittää.';

  @override
  String get shootingIncomplete =>
      'Joitakin ammuntoja, asentoja tai mittauksia puuttuu.';

  @override
  String get shootingRelayUnavailable =>
      'Osumia ja ohilaukauksia ei ole saatavilla: viestitiedot eivät erota varapatruunoita sakkokierroksista. Ampumapaikka-aika näytetään, jos se on kirjattu.';

  @override
  String get shootingExcluded =>
      'Tämä tulos on jätetty tilastojen ulkopuolelle.';

  @override
  String get shootingRelayPositionsUnavailable =>
      'Ampuma-asentoja ei ole saatavilla koko viestijoukkueelle. Valitse Kaikki ammunnat nähdäksesi kirjatut ampumapaikka-ajat.';

  @override
  String get seasonShootingTitle => 'Kauden ampumatilastot';

  @override
  String get seasonShootingExplanation =>
      'Valituille ammunnoille. Osumaprosentti käyttää tunnettuja viiden laukauksen sarjoja; viestin laukaukset jätetään pois. Määrät koskevat vain tallennettuja sarjoja. Puuttuvia sarjoja ja epävarmaa järjestystä ei päätellä.';

  @override
  String get seasonShootingHitPercent => 'Osumaprosentti';

  @override
  String get seasonShootingAverageMisses =>
      'Keskimääräiset ohilaukaukset sarjaa kohti';

  @override
  String get seasonShootingMeanRangeTime => 'Keskimääräinen ampumapaikka-aika';

  @override
  String get seasonShootingMedianRangeTime => 'Ampumapaikka-ajan mediaani';

  @override
  String seasonShootingCoverage(int valid, int missing) {
    return '$valid kelvollista sarjaa · $missing puuttuvaa mittausta';
  }

  @override
  String seasonShootingUnavailableRaces(int count) {
    return 'Kilpailut ilman valittavia tallennettuja sarjoja: $count';
  }

  @override
  String seasonShootingKnownShots(int hits, int shots) {
    return '$hits osumaa / $shots tunnettua laukausta';
  }

  @override
  String get seasonDistributionTitle => 'Kauden jakauma';

  @override
  String seasonDistributionSeriesCount(int count) {
    return 'n = $count mitattua sarjaa · kukin havainto on yksi sarja';
  }

  @override
  String seasonDistributionSeconds(String value) {
    return '$value s';
  }

  @override
  String get seasonDistributionEmpty =>
      'Tälle valinnalle ei ole kelvollisia mittauksia.';

  @override
  String get seasonDistributionLowData =>
      'Hyvin vähän tietoja: alle 5 sarjaa. Tulkitse jakaumaa varoen.';

  @override
  String seasonDistributionMean(String value) {
    return 'Keskiarvo: $value';
  }

  @override
  String seasonDistributionMedian(String value) {
    return 'Mediaani: $value';
  }

  @override
  String get seasonDistributionShowChart => 'Näytä kaavio';

  @override
  String get seasonDistributionShowTable => 'Näytä saavutettava taulukko';

  @override
  String get seasonDistributionCount => 'Määrä';

  @override
  String get seasonDistributionShare => 'Osuus';

  @override
  String get seasonDistributionSelectBin =>
      'Valitse pylväs tai väli nähdäksesi siihen kuuluvat kilpailut ja sarjat.';

  @override
  String seasonDistributionIntervals(int count) {
    return 'Tavoiteltu välien määrä: $count';
  }

  @override
  String get seasonDistributionContributions =>
      'Jakaumaan kuuluvat kilpailut ja sarjat';

  @override
  String get seasonDistributionNoContributions =>
      'Tällä välillä ei ole sarjoja.';

  @override
  String get comparisonTitle => 'Vertaa kausia';

  @override
  String get comparisonSport => 'Ampumahiihto';

  @override
  String get comparisonProgram => 'Kilpailumuoto';

  @override
  String get comparisonSeasonA => 'Kausi A';

  @override
  String get comparisonSeasonB => 'Kausi B';

  @override
  String get comparisonNeedTwoSeasons =>
      'Vertailuun tarvitaan kaksi ampumahiihtokautta, joiden päivämäärät tunnetaan.';

  @override
  String get comparisonNoProgram =>
      'Yksiselitteistä vertailukelpoista kilpailumuotoa ei tunneta. Sarjan tai tapahtuman lajitiedot tarvitaan.';

  @override
  String comparisonUnknownCoverage(int unknownSeason, int unknownProgram) {
    return 'Pois rajattu aineisto: $unknownSeason kilpailua ilman tunnettua ampumahiihtolajia/päivämäärää; $unknownProgram kilpailua, joiden kilpailumuoto on tuntematon tai epäselvä.';
  }

  @override
  String comparisonRaceCoverage(int finished, int excluded) {
    return '$finished maaliin tullutta kilpailua · $excluded keskeytettyä kilpailua rajattu pois';
  }

  @override
  String get comparisonShowCounts => 'Näytä lukumäärät';

  @override
  String comparisonFilters(
    String sport,
    String program,
    String metric,
    String selection,
  ) {
    return 'Suodattimet: $sport · $program · $metric · $selection';
  }

  @override
  String get comparisonPositionCaution =>
      'Asentovalinnat eivät ole käytettävissä, jos historiallisia ampuma-asentoja ei voida varmistaa. Kaikki säilyttää tunnetut mitatut sarjat.';

  @override
  String comparisonDeltaPoints(String value) {
    return 'Osumaprosentin ero (B − A): $value prosenttiyksikköä';
  }

  @override
  String comparisonDeltaMisses(String value) {
    return 'Keskimääräisten ohilaukausten ero (B − A): $value sarjaa kohti';
  }

  @override
  String comparisonDeltaSeconds(String value) {
    return 'Keskimääräisen ampumapaikka-ajan ero (B − A): $value s';
  }

  @override
  String get comparisonCaution =>
      'Erot kuvaavat kirjattuja sarjoja, eivät todistettua parannusta. Pienet otokset, osallistujaryhmät ja olosuhteet voivat erota.';

  @override
  String get comparisonSprint => 'Pikamatka';

  @override
  String get comparisonIndividual => 'Normaalimatka';

  @override
  String get comparisonShortIndividual => 'Lyhennetty normaalimatka';

  @override
  String get comparisonPursuit => 'Takaa-ajo';

  @override
  String get comparisonMassStart => 'Yhteislähtö';

  @override
  String get comparisonSuperSprint => 'Supersprintti';

  @override
  String get comparisonRelay => 'Viesti';

  @override
  String get accountPrivacyAcknowledgement =>
      'Olen lukenut Rundeanalysen ja Resultsin yhteisen tilin tietosuojailmoituksen.';

  @override
  String get accountPrivacyNoticeTitle => 'Tilin tietosuoja';

  @override
  String get accountPrivacyNoticeBody =>
      'Rekisterinpitäjä on Hernes Technologies (organisaationumero 938426074). Sähköposti, tilitunnus ja kirjautumispalvelun antama nimi käytetään pyydetyn yhteisen tilin tarjoamiseen. Firebase/Google Cloud tarjoavat kirjautumisen ja tallennuksen. Firebase Authentication käsittelee tietoja Yhdysvalloissa. Tilitiedot säilytetään tilin poistamiseen asti.\n\nAnnan nimenomaisen suostumukseni Polar-tuontiin ja pyytämääni aktiivisuustiedostojen tallentamiseen/jakamiseen, mukaan lukien GPS ja syke mahdollisina terveystietoina. Pilvitallennus vaaditaan rekisteröityessä. Voit myöhemmin poistaa sen käytöstä tai ottaa sen käyttöön tietosuoja-asetuksissa. Mainossähköposti on erillinen vapaaehtoinen valinta, aluksi pois päältä ja peruttavissa siellä. Paikallinen analyysi ei vaadi valintaruutua.\n\nPyydä pääsyä tietoihin, oikaisua, poistamista, rajoittamista tai siirtoa: contact@plotting.live. Vastaamme kuukaudessa. Voit valittaa Norjan tietosuojaviranomaiselle.\n\nhttps://analyse.plotting.live/privacy.html';

  @override
  String get accountPrivacyNoticeClose => 'Sulje';

  @override
  String get finishSignup => 'Viimeistele rekisteröityminen';

  @override
  String get saveConsentChoices => 'Tallenna valinnat';

  @override
  String get consentSaveFailed =>
      'Tallennusta ei ole vahvistettu. Päivitä tai yritä uudelleen.';

  @override
  String get reloadConsentChoices => 'Päivitä valinnat';

  @override
  String get consentSettingsTitle => 'Tietosuoja ja sähköposti';

  @override
  String get consentWithdrawTitle => 'Perutaanko pilvisuostumus?';

  @override
  String get consentWithdrawBody =>
      'Tämä estää Polar-tuonnin ja uuden tallennuksen/jakamisen sekä poistaa tallennetut analyysit, omistamasi ryhmät kaikkine aineistoineen ja tiliisi liittyvät aineistot muista ryhmistä. Tili, asetukset ja sähköpostivalinta säilyvät. Tätä ei voi perua.';

  @override
  String get consentWithdrawConfirm =>
      'Peru suostumus ja poista aktiivisuustiedot';

  @override
  String get consentCleanupPending =>
      'Suostumus on peruttu, mutta poisto on kesken. Jatka siivousta.';

  @override
  String get consentResumeCleanup => 'Jatka poistoa';

  @override
  String get consentSaved => 'Valinnat tallennettiin.';

  @override
  String get consentEmailRegistrationFailed =>
      'Tili luotiin ja vahvistussähköposti lähetettiin, mutta valintojen tallennusta ei vahvistettu. Vahvista sähköposti ja kirjaudu viimeistelemään rekisteröityminen.';

  @override
  String get registrationCloud =>
      'Annan nimenomaisen suostumukseni Polar-tuontiin ja pyytämääni aktiivisuustiedostojen tallentamiseen/jakamiseen, mukaan lukien GPS ja syke mahdollisina terveystietoina. Pilvitallennus vaaditaan rekisteröityessä. Voit myöhemmin poistaa sen käytöstä tai ottaa sen käyttöön tietosuoja-asetuksissa.';

  @override
  String get signupPrivacy =>
      'Olen lukenut yhteisen tilin tietosuojailmoituksen.';

  @override
  String get signupCloud =>
      'Annan nimenomaisen suostumukseni Polar-tuontiin ja pyytämääni aktiivisuustiedostojen tallentamiseen/jakamiseen, mukaan lukien GPS ja syke mahdollisina terveystietoina. Vapaaehtoinen; paikallinen analyysi toimii ilmankin.';

  @override
  String get signupMarketing =>
      'Haluan Hernes Technologiesilta uutisia ja tarjouksia Rundeanalysesta ja Resultsista sähköpostitse. Vapaaehtoinen, peruttavissa Omilla sivuilla.';
}
