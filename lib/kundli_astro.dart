import 'dart:math' as math;

// Basic astronomy used by the Kundli: Julian day, Lahiri ayanamsa, sidereal time, ascendant.

const double _d2r = math.pi / 180.0;

double norm360(double x) {
  var v = x % 360.0;
  if (v < 0) v += 360.0;
  return v;
}

double sinD(double d) => math.sin(d * _d2r);
double cosD(double d) => math.cos(d * _d2r);
double tanD(double d) => math.tan(d * _d2r);
double atan2D(double y, double x) => math.atan2(y, x) / _d2r;

// Difference a - b folded into -180..180
double angDiff(double a, double b) {
  var d = (a - b) % 360.0;
  if (d > 180) d -= 360;
  if (d < -180) d += 360;
  return d;
}

// Julian day (UT) of a Gregorian date and a time in hours.
double julianDay(int year, int month, int day, double hourUt) {
  var y = year;
  var m = month;
  if (m <= 2) {
    y -= 1;
    m += 12;
  }
  final a = (y / 100).floor();
  final b = 2 - a + (a / 4).floor();
  return (365.25 * (y + 4716)).floorToDouble() + (30.6001 * (m + 1)).floorToDouble() + day + hourUt / 24.0 + b - 1524.5;
}

DateTime dateTimeFromJd(double jd) {
  final ms = ((jd - 2440587.5) * 86400000.0).round();
  return DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
}

double jdFromUtc(DateTime utc) {
  return julianDay(utc.year, utc.month, utc.day, utc.hour + utc.minute / 60.0 + utc.second / 3600.0 + utc.millisecond / 3600000.0);
}

// Lahiri (Chitrapaksha) mean ayanamsa in degrees.
const double _lahiriAtJ2000 = 23.857092;

double lahiriMeanAyanamsa(double jd) {
  final t = (jd - 2451545.0) / 36525.0;
  return _lahiriAtJ2000 + (5028.796195 * t + 1.1054348 * t * t) / 3600.0;
}

// Nutation: [in longitude, in obliquity], degrees.
List<double> nutation(double jd) {
  final t = (jd - 2451545.0) / 36525.0;
  final om = 125.04452 - 1934.136261 * t;
  final l = 280.4665 + 36000.7698 * t;
  final lp = 218.3165 + 481267.8813 * t;
  final dpsi = (-17.20 * sinD(om) - 1.32 * sinD(2 * l) - 0.23 * sinD(2 * lp) + 0.21 * sinD(2 * om)) / 3600.0;
  final deps = (9.20 * cosD(om) + 0.57 * cosD(2 * l) + 0.10 * cosD(2 * lp) - 0.09 * cosD(2 * om)) / 3600.0;
  return [dpsi, deps];
}

double meanObliquity(double jd) {
  final t = (jd - 2451545.0) / 36525.0;
  return 23.439291111 - 0.0130041667 * t - 0.00000016667 * t * t + 0.00000050278 * t * t * t;
}

// Total ayanamsa to take off an "apparent" tropical longitude (mean ayanamsa + nutation).
double totalAyanamsa(double jd) => lahiriMeanAyanamsa(jd) + nutation(jd)[0];

double meanSiderealTime(double jd) {
  final t = (jd - 2451545.0) / 36525.0;
  return norm360(280.46061837 + 360.98564736629 * (jd - 2451545.0) + 0.000387933 * t * t - t * t * t / 38710000.0);
}

// Mean lunar node (Rahu), longitude on the mean equinox of the date.
double meanNodeLongitude(double jd) {
  final t = (jd - 2451545.0) / 36525.0;
  return norm360(125.0445479 - 1934.1362891 * t + 0.0020754 * t * t + t * t * t / 467441.0 - t * t * t * t / 60616000.0);
}

// Tropical ascendant and midheaven (true equinox of date), degrees.
List<double> tropicalAngles(double jdUt, double lat, double lonEast) {
  final nut = nutation(jdUt);
  final eps = meanObliquity(jdUt) + nut[1];
  final gast = norm360(meanSiderealTime(jdUt) + nut[0] * cosD(eps));
  final ramc = norm360(gast + lonEast);
  final asc = norm360(atan2D(cosD(ramc), -(sinD(ramc) * cosD(eps) + tanD(lat) * sinD(eps))));
  final mc = norm360(atan2D(sinD(ramc), cosD(ramc) * cosD(eps)));
  return [asc, mc];
}
