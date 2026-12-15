import '../domain/achievements.dart';
import '../domain/city.dart';
import '../l10n/strings.dart';

extension BadgeCopy on Achievement {
  ({String title, String hint}) copy(Strings t) => switch (this) {
    Achievement.firstWalk => (
      title: t.awardFirstWalk,
      hint: t.awardFirstWalkHint,
    ),
    Achievement.newTrail => (title: t.awardNewTrail, hint: t.awardNewTrailHint),
    Achievement.kilometre => (
      title: t.awardKilometre,
      hint: t.awardKilometreHint,
    ),
    Achievement.steadyPace => (
      title: t.awardSteadyPace,
      hint: t.awardSteadyPaceHint,
    ),
    Achievement.earlyBird => (
      title: t.awardEarlyBird,
      hint: t.awardEarlyBirdHint,
    ),
    Achievement.nightOwl => (title: t.awardNightOwl, hint: t.awardNightOwlHint),
    Achievement.weekend => (title: t.awardWeekend, hint: t.awardWeekendHint),
    Achievement.weekdays => (title: t.awardWeekdays, hint: t.awardWeekdaysHint),
    Achievement.fiveWalks => (
      title: t.awardFiveWalks,
      hint: t.awardFiveWalksHint,
    ),
    Achievement.twentyWalks => (
      title: t.awardTwentyWalks,
      hint: t.awardTwentyWalksHint,
    ),
    Achievement.tenKm => (title: t.awardTenKm, hint: t.awardTenKmHint),
    Achievement.twentyFiveKm => (
      title: t.awardTwentyFiveKm,
      hint: t.awardTwentyFiveKmHint,
    ),
    Achievement.hundredKm => (
      title: t.awardHundredKm,
      hint: t.awardHundredKmHint,
    ),
    Achievement.fiveHours => (
      title: t.awardFiveHours,
      hint: t.awardFiveHoursHint,
    ),
    Achievement.fourWeeks => (
      title: t.awardFourWeeks,
      hint: t.awardFourWeeksHint,
    ),
    Achievement.tenDays => (title: t.awardTenDays, hint: t.awardTenDaysHint),
    Achievement.quarter => (title: t.awardQuarter, hint: t.awardQuarterHint),
    Achievement.half => (title: t.awardHalf, hint: t.awardHalfHint),
    Achievement.threeQuarters => (
      title: t.awardThreeQuarters,
      hint: t.awardThreeQuartersHint,
    ),
    Achievement.wholeMap => (title: t.awardWholeMap, hint: t.awardWholeMapHint),
    _ => (title: city!.title, hint: '${city!.motif(t)}\n${t.cityQuest}'),
  };
}

extension on City {
  String motif(Strings t) => switch (this) {
    City.bialystok => t.motifBialystok,
    City.bydgoszcz => t.motifBydgoszcz,
    City.gdansk => t.motifGdansk,
    City.gorzow => t.motifGorzow,
    City.katowice => t.motifKatowice,
    City.kielce => t.motifKielce,
    City.krakow => t.motifKrakow,
    City.lublin => t.motifLublin,
    City.lodz => t.motifLodz,
    City.olsztyn => t.motifOlsztyn,
    City.opole => t.motifOpole,
    City.poznan => t.motifPoznan,
    City.rzeszow => t.motifRzeszow,
    City.szczecin => t.motifSzczecin,
    City.torun => t.motifTorun,
    City.warszawa => t.motifWarszawa,
    City.wroclaw => t.motifWroclaw,
    City.zielonaGora => t.motifZielonaGora,
  };
}
