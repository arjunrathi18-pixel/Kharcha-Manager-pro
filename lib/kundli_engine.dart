import 'dart:math' as math;
import 'kundli_astro.dart';
import 'kundli_ephemeris.dart';
import 'muhurat.dart';

// Planet ids used everywhere in the Kundli.
const int pSun = 0, pMoon = 1, pMars = 2, pMercury = 3, pJupiter = 4, pVenus = 5, pSaturn = 6, pRahu = 7, pKetu = 8;

// Ruling planet of each sign (Aries = 0 ... Pisces = 11).
const List<int> signLord = [pMars, pVenus, pMercury, pMoon, pSun, pMercury, pVenus, pMars, pJupiter, pSaturn, pSaturn, pJupiter];

const double nakSpan = 360.0 / 27.0;

class BirthData {
  final String name;
  final String gender; // M, F or O
  final int year, month, day, hour, minute;
  final double tzHours; // offset from UTC, 5.5 for India
  final double lat, lon; // lon east positive
  final String place;

  const BirthData({
    required this.name,
    required this.gender,
    required this.year,
    required this.month,
    required this.day,
    required this.hour,
    required this.minute,
    required this.tzHours,
    required this.lat,
    required this.lon,
    required this.place,
  });

  double get jdUt => julianDay(year, month, day, hour + minute / 60.0 - tzHours);
}

class PlanetPos {
  final int id;
  final double lon; // sidereal (Lahiri), 0..360
  final double speed; // degrees per day

  const PlanetPos(this.id, this.lon, this.speed);

  int get sign => (lon / 30.0).floor() % 12;
  double get degInSign => lon - sign * 30.0;
  int get nakshatra => (lon / nakSpan).floor() % 27;
  int get pada => ((lon % nakSpan) / (nakSpan / 4)).floor() + 1;
  bool get retro => id >= pRahu ? true : speed < 0;
}

class Kundli {
  final BirthData birth;
  final double jdUt;
  final double ayanamsa;
  final double lagnaLon;
  final double mcLon;
  final List<PlanetPos> planets; // indexed by planet id 0..8

  const Kundli(this.birth, this.jdUt, this.ayanamsa, this.lagnaLon, this.mcLon, this.planets);

  int get lagnaSign => (lagnaLon / 30.0).floor() % 12;
  double get lagnaDeg => lagnaLon - lagnaSign * 30.0;
  int get lagnaNakshatra => (lagnaLon / nakSpan).floor() % 27;
  int get lagnaPada => ((lagnaLon % nakSpan) / (nakSpan / 4)).floor() + 1;
  PlanetPos planet(int id) => planets[id];
  int get moonSign => planets[pMoon].sign;

  // Whole-sign house (1..12) of a planet from the ascendant.
  int houseOf(int id) => (planets[id].sign - lagnaSign + 12) % 12 + 1;
  int houseSign(int house) => (lagnaSign + house - 1) % 12;
  int lordOfHouse(int house) => signLord[houseSign(house)];

  // Houses (1..12) a planet rules.
  List<int> housesRuledBy(int id) {
    final out = <int>[];
    for (var h = 1; h <= 12; h++) {
      if (lordOfHouse(h) == id) out.add(h);
    }
    return out;
  }
}

Kundli computeKundli(Ephemeris eph, BirthData b) {
  final jd = b.jdUt;
  final ay = totalAyanamsa(jd);
  final meanAy = lahiriMeanAyanamsa(jd);
  final list = <PlanetPos>[];
  for (var id = 0; id < 7; id++) {
    list.add(PlanetPos(id, norm360(eph.longitude(id, jd) - ay), eph.speed(id, jd)));
  }
  final rahuLon = norm360(meanNodeLongitude(jd) - meanAy);
  list.add(PlanetPos(pRahu, rahuLon, -0.0529539));
  list.add(PlanetPos(pKetu, norm360(rahuLon + 180.0), -0.0529539));
  final angles = tropicalAngles(jd, b.lat, b.lon);
  return Kundli(b, jd, ay, norm360(angles[0] - ay), norm360(angles[1] - ay), list);
}

// Planets in the sky at any moment (for today's transits).
List<PlanetPos> transitPlanets(Ephemeris eph, double jd) {
  final ay = totalAyanamsa(jd);
  final meanAy = lahiriMeanAyanamsa(jd);
  final list = <PlanetPos>[];
  for (var id = 0; id < 7; id++) {
    list.add(PlanetPos(id, norm360(eph.longitude(id, jd) - ay), eph.speed(id, jd)));
  }
  final rahuLon = norm360(meanNodeLongitude(jd) - meanAy);
  list.add(PlanetPos(pRahu, rahuLon, -0.0529539));
  list.add(PlanetPos(pKetu, norm360(rahuLon + 180.0), -0.0529539));
  return list;
}

/* ============================== STRENGTH ============================== */

const List<int> _exaltSign = [0, 1, 9, 5, 3, 11, 6]; // Sun Aries, Moon Taurus, Mars Capricorn, Mercury Virgo, Jupiter Cancer, Venus Pisces, Saturn Libra
const List<double> exaltDegree = [10, 3, 28, 15, 5, 27, 20];
const List<List<int>> _ownSigns = [
  [4], [3], [0, 7], [2, 5], [8, 11], [1, 6], [9, 10]
];

// friends of each planet (Sun..Saturn) by natural friendship; enemies are the next list.
const List<List<int>> _friends = [
  [pMoon, pMars, pJupiter],
  [pSun, pMercury],
  [pSun, pMoon, pJupiter],
  [pSun, pVenus],
  [pSun, pMoon, pMars],
  [pMercury, pSaturn],
  [pMercury, pVenus],
];
const List<List<int>> _enemies = [
  [pVenus, pSaturn],
  [],
  [pMercury],
  [pMoon],
  [pMercury, pVenus],
  [pSun, pMoon],
  [pSun, pMoon, pMars],
];

// 'exalted', 'moolatrikona', 'own', 'friend', 'neutral', 'enemy', 'debilitated' or '' (Rahu, Ketu).
String dignityOf(PlanetPos p) {
  if (p.id >= pRahu) return '';
  final sign = p.sign;
  final id = p.id;
  if (sign == _exaltSign[id]) return 'exalted';
  if (sign == (_exaltSign[id] + 6) % 12) return 'debilitated';
  final d = p.degInSign;
  final mt = <int, List<double>>{
    pSun: [4, 0, 20],
    pMoon: [1, 4, 30],
    pMars: [0, 0, 12],
    pMercury: [5, 16, 20],
    pJupiter: [8, 0, 10],
    pVenus: [6, 0, 15],
    pSaturn: [10, 0, 20],
  }[id]!;
  if (sign == mt[0].toInt() && d >= mt[1] && d < mt[2]) return 'moolatrikona';
  if (_ownSigns[id].contains(sign)) return 'own';
  final lord = signLord[sign];
  if (_friends[id].contains(lord)) return 'friend';
  if (_enemies[id].contains(lord)) return 'enemy';
  return 'neutral';
}

bool isCombust(Kundli k, int id) {
  if (id == pSun || id >= pRahu) return false;
  final p = k.planet(id);
  final sunLon = k.planet(pSun).lon;
  final dist = angDiff(p.lon, sunLon).abs();
  double limit;
  switch (id) {
    case pMoon:
      limit = 12;
      break;
    case pMars:
      limit = 17;
      break;
    case pMercury:
      limit = p.retro ? 12 : 14;
      break;
    case pJupiter:
      limit = 11;
      break;
    case pVenus:
      limit = p.retro ? 8 : 10;
      break;
    default:
      limit = 15;
  }
  return dist < limit;
}

/* ============================== DIVISIONAL CHARTS ============================== */

const List<int> vargaList = [1, 2, 3, 4, 7, 9, 10, 12, 16, 20, 24, 27, 30, 40, 45, 60];

int vargaSign(int d, double lon) {
  final sign = (lon / 30.0).floor() % 12;
  final deg = lon - sign * 30.0;
  final odd = sign % 2 == 0; // Aries, Gemini ... are the odd signs
  final mode = sign % 3; // 0 movable, 1 fixed, 2 dual
  switch (d) {
    case 1:
      return sign;
    case 2:
      if (odd) return deg < 15 ? 4 : 3;
      return deg < 15 ? 3 : 4;
    case 3:
      return (sign + (deg / 10).floor() * 4) % 12;
    case 4:
      return (sign + (deg / 7.5).floor() * 3) % 12;
    case 7:
      return ((odd ? sign : (sign + 6) % 12) + (deg / (30 / 7)).floor()) % 12;
    case 9:
      return (lon / (30.0 / 9)).floor() % 12;
    case 10:
      return ((odd ? sign : (sign + 8) % 12) + (deg / 3).floor()) % 12;
    case 12:
      return (sign + (deg / 2.5).floor()) % 12;
    case 16:
      return ((mode == 0 ? 0 : (mode == 1 ? 4 : 8)) + (deg / (30 / 16)).floor()) % 12;
    case 20:
      return ((mode == 0 ? 0 : (mode == 1 ? 8 : 4)) + (deg / 1.5).floor()) % 12;
    case 24:
      return ((odd ? 4 : 3) + (deg / 1.25).floor()) % 12;
    case 27:
      return ([0, 3, 6, 9][sign % 4] + (deg / (30 / 27)).floor()) % 12;
    case 30:
      if (odd) {
        if (deg < 5) return 0;
        if (deg < 10) return 10;
        if (deg < 18) return 8;
        if (deg < 25) return 2;
        return 6;
      }
      if (deg < 5) return 1;
      if (deg < 12) return 5;
      if (deg < 20) return 11;
      if (deg < 25) return 9;
      return 7;
    case 40:
      return ((odd ? 0 : 6) + (deg / 0.75).floor()) % 12;
    case 45:
      return ((mode == 0 ? 0 : (mode == 1 ? 4 : 8)) + (deg / (30 / 45)).floor()) % 12;
    case 60:
      return (sign + (deg * 2).floor()) % 12;
  }
  return sign;
}

// A chart ready to draw: the sign in the first house and the sign of every planet.
class ChartView {
  final int lagnaSign;
  final List<int> planetSigns; // by planet id
  const ChartView(this.lagnaSign, this.planetSigns);

  int houseOfSign(int sign) => (sign - lagnaSign + 12) % 12 + 1;
  List<int> planetsInHouse(int house) {
    final out = <int>[];
    for (var id = 0; id < planetSigns.length; id++) {
      if (houseOfSign(planetSigns[id]) == house) out.add(id);
    }
    return out;
  }
}

ChartView vargaChart(Kundli k, int d) {
  return ChartView(vargaSign(d, k.lagnaLon), [for (final p in k.planets) vargaSign(d, p.lon)]);
}

// Chart counted from the Moon.
ChartView moonChart(Kundli k) {
  return ChartView(k.moonSign, [for (final p in k.planets) p.sign]);
}

// Bhava Chalit: house of every planet when houses are made around the house middles (Sripati).
List<int> chalitHouses(Kundli k) {
  final asc = k.lagnaLon;
  final mc = k.mcLon;
  final ic = norm360(mc + 180);
  final dsc = norm360(asc + 180);
  double arc(double a, double b) => norm360(b - a);
  final mid = List<double>.filled(13, 0);
  mid[1] = asc;
  mid[4] = ic;
  mid[7] = dsc;
  mid[10] = mc;
  final a1 = arc(asc, ic) / 3;
  mid[2] = norm360(asc + a1);
  mid[3] = norm360(asc + 2 * a1);
  final a2 = arc(ic, dsc) / 3;
  mid[5] = norm360(ic + a2);
  mid[6] = norm360(ic + 2 * a2);
  final a3 = arc(dsc, mc) / 3;
  mid[8] = norm360(dsc + a3);
  mid[9] = norm360(dsc + 2 * a3);
  final a4 = arc(mc, asc) / 3;
  mid[11] = norm360(mc + a4);
  mid[12] = norm360(mc + 2 * a4);
  // a house starts halfway between the previous middle and its own middle
  final start = List<double>.filled(13, 0);
  for (var h = 1; h <= 12; h++) {
    final prev = mid[h == 1 ? 12 : h - 1];
    start[h] = norm360(prev + arc(prev, mid[h]) / 2);
  }
  final out = <int>[];
  for (final p in k.planets) {
    var found = 1;
    for (var h = 1; h <= 12; h++) {
      final next = start[h == 12 ? 1 : h + 1];
      if (arc(start[h], p.lon) < arc(start[h], next)) {
        found = h;
        break;
      }
    }
    out.add(found);
  }
  return out;
}

/* ============================== VIMSHOTTARI DASHA ============================== */

const List<int> dashaOrder = [pKetu, pVenus, pSun, pMoon, pMars, pRahu, pJupiter, pSaturn, pMercury];
const List<int> dashaYears = [7, 20, 6, 10, 7, 18, 16, 19, 17];
const double yearDays = 365.25;

int nakshatraLord(int nakshatra) => dashaOrder[nakshatra % 9];
int _orderIndex(int planet) => dashaOrder.indexOf(planet);

class DashaPeriod {
  final int lord;
  final double startJd;
  final double endJd;
  final int level; // 1 = Mahadasha, 2 = Antardasha, 3 = Pratyantar
  final List<int> chain; // lords from the Mahadasha down to this one
  const DashaPeriod(this.lord, this.startJd, this.endJd, this.level, this.chain);
  double get days => endJd - startJd;
}

// Mahadashas from birth (the first one is the part that was left at birth), 120 years in all.
List<DashaPeriod> mahaDashas(Kundli k) {
  final moon = k.planet(pMoon);
  final firstLord = nakshatraLord(moon.nakshatra);
  final i0 = _orderIndex(firstLord);
  final elapsedFraction = (moon.lon % nakSpan) / nakSpan;
  var start = k.jdUt - elapsedFraction * dashaYears[i0] * yearDays;
  final out = <DashaPeriod>[];
  for (var n = 0; n < 10; n++) {
    final idx = (i0 + n) % 9;
    final end = start + dashaYears[idx] * yearDays;
    out.add(DashaPeriod(dashaOrder[idx], start, end, 1, [dashaOrder[idx]]));
    start = end;
  }
  return out;
}

List<DashaPeriod> subDashas(DashaPeriod parent) {
  final i0 = _orderIndex(parent.lord);
  final out = <DashaPeriod>[];
  var start = parent.startJd;
  for (var n = 0; n < 9; n++) {
    final idx = (i0 + n) % 9;
    final end = start + parent.days * dashaYears[idx] / 120.0;
    out.add(DashaPeriod(dashaOrder[idx], start, end, parent.level + 1, [...parent.chain, dashaOrder[idx]]));
    start = end;
  }
  return out;
}

DashaPeriod? periodAt(List<DashaPeriod> list, double jd) {
  for (final p in list) {
    if (jd >= p.startJd && jd < p.endJd) return p;
  }
  return null;
}

/* ============================== PANCHANG AT BIRTH ============================== */

class PanchangInfo {
  final int tithi; // 1..30 (16..30 = Krishna paksha)
  final int nakshatra; // 0..26
  final int yoga; // 1..27
  final int karana; // 0..59 (half tithi number)
  final int vaar; // 0 Sunday ... 6 Saturday
  const PanchangInfo(this.tithi, this.nakshatra, this.yoga, this.karana, this.vaar);
  bool get shukla => tithi <= 15;
  int get tithiInPaksha => tithi <= 15 ? tithi : tithi - 15;
}

PanchangInfo panchangAtBirth(Kundli k) {
  final sun = k.planet(pSun).lon;
  final moon = k.planet(pMoon).lon;
  final diff = norm360(moon - sun);
  final tithi = (diff / 12.0).floor() + 1;
  final yoga = (norm360(sun + moon) / nakSpan).floor() + 1;
  final karana = (diff / 6.0).floor();
  // the Hindu day starts at sunrise: before sunrise the weekday is still the previous one
  final b = k.birth;
  var day = DateTime(b.year, b.month, b.day);
  final st = sunTimes(day, City('', '', b.lat, b.lon), tz: b.tzHours);
  if (st != null && b.hour * 60 + b.minute < st.sunrise) {
    day = day.subtract(const Duration(days: 1));
  }
  return PanchangInfo(tithi, k.planet(pMoon).nakshatra, yoga, karana, day.weekday % 7);
}

/* ============================== SADE SATI & DHAIYA ============================== */

class SaturnPhase {
  final String kind; // rising, peak, setting (Sade Sati) or dhaiya4, dhaiya8
  final double startJd;
  final double endJd;
  const SaturnPhase(this.kind, this.startJd, this.endJd);
}

String? _phaseKind(int rel) {
  switch (rel) {
    case 11:
      return 'rising';
    case 0:
      return 'peak';
    case 1:
      return 'setting';
    case 3:
      return 'dhaiya4';
    case 7:
      return 'dhaiya8';
  }
  return null;
}

// Saturn's journey over the Moon sign between two dates (Sade Sati and the two Dhaiyas).
List<SaturnPhase> saturnPhases(Ephemeris eph, int moonSign, double fromJd, double toJd) {
  final out = <SaturnPhase>[];
  var curKind = '';
  var curStart = 0.0;
  var lastJd = fromJd;
  var jd = math.max(fromJd, eph.firstJd);
  final end = math.min(toJd, eph.lastJd);
  while (jd <= end) {
    final sign = (norm360(eph.longitude(Ephemeris.saturn, jd) - totalAyanamsa(jd)) / 30.0).floor() % 12;
    final kind = _phaseKind((sign - moonSign + 12) % 12) ?? '';
    if (kind != curKind) {
      if (curKind.isNotEmpty) out.add(SaturnPhase(curKind, curStart, jd));
      curKind = kind;
      curStart = jd;
    }
    lastJd = jd;
    jd += 1;
  }
  if (curKind.isNotEmpty) out.add(SaturnPhase(curKind, curStart, lastJd + 1));
  // Saturn turns back for a few months at a sign border: join the pieces of the same phase
  final merged = <SaturnPhase>[];
  for (final p in out) {
    if (merged.isNotEmpty && merged.last.kind == p.kind && p.startJd - merged.last.endJd < 400) {
      final last = merged.removeLast();
      merged.add(SaturnPhase(p.kind, last.startJd, p.endJd));
    } else {
      merged.add(p);
    }
  }
  return merged;
}
