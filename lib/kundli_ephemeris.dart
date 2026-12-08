import 'dart:typed_data';

// Planet positions from the daily table in assets/ephemeris.bin (1900-2100).
// The table holds apparent tropical longitudes at 0h UT, to one arc-second;
// positions in between come from cubic interpolation (error under 6 arc-seconds).
class Ephemeris {
  static const double startJd = 2415020.5;
  static const int sun = 0, moon = 1, mars = 2, mercury = 3, jupiter = 4, venus = 5, saturn = 6;

  final Uint8List _bytes;
  final int days;
  final int bodies;

  Ephemeris._(this._bytes, this.days, this.bodies);

  factory Ephemeris.fromBytes(Uint8List bytes) {
    if (bytes.length < 16 || bytes[0] != 0x4B || bytes[1] != 0x45 || bytes[2] != 0x50 || bytes[3] != 0x48) {
      throw const FormatException('Not an ephemeris file');
    }
    final bd = ByteData.sublistView(bytes);
    final days = bd.getUint32(8, Endian.little);
    final bodies = bd.getUint32(12, Endian.little);
    if (bytes.length < 16 + days * bodies * 3) {
      throw const FormatException('Ephemeris file is cut off');
    }
    return Ephemeris._(bytes, days, bodies);
  }

  double get firstJd => startJd + 1;
  double get lastJd => startJd + days - 3;
  bool covers(double jd) => jd >= firstJd && jd <= lastJd;

  double _sample(int body, int i) {
    final off = 16 + (body * days + i) * 3;
    return (_bytes[off] | (_bytes[off + 1] << 8) | (_bytes[off + 2] << 16)) / 3600.0;
  }

  // Apparent tropical longitude in degrees (0..360).
  double longitude(int body, double jd) {
    var t = jd - startJd;
    if (t < 1) t = 1;
    if (t > days - 3) t = days - 3.0;
    final i = t.floor();
    final f = t - i;
    final p = [_sample(body, i - 1), _sample(body, i), _sample(body, i + 1), _sample(body, i + 2)];
    for (final k in [0, 2, 3]) {
      while (p[k] - p[1] > 180) {
        p[k] -= 360;
      }
      while (p[k] - p[1] < -180) {
        p[k] += 360;
      }
    }
    final l0 = -f * (f - 1) * (f - 2) / 6.0;
    final l1 = (f + 1) * (f - 1) * (f - 2) / 2.0;
    final l2 = -(f + 1) * f * (f - 2) / 2.0;
    final l3 = (f + 1) * f * (f - 1) / 6.0;
    var v = (p[0] * l0 + p[1] * l1 + p[2] * l2 + p[3] * l3) % 360.0;
    if (v < 0) v += 360.0;
    return v;
  }

  // Speed in degrees per day (negative = retrograde).
  double speed(int body, double jd) {
    const h = 0.05;
    var d = longitude(body, jd + h) - longitude(body, jd - h);
    if (d > 180) d -= 360;
    if (d < -180) d += 360;
    return d / (2 * h);
  }
}
