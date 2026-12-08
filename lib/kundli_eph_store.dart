import 'package:flutter/services.dart';
import 'kundli_ephemeris.dart';

// Loads the planetary table from assets/ephemeris.bin once.
class EphemerisStore {
  static Ephemeris? _cached;

  static Future<Ephemeris> load() async {
    final c = _cached;
    if (c != null) return c;
    final data = await rootBundle.load('ephemeris.bin');
    final eph = Ephemeris.fromBytes(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
    _cached = eph;
    return eph;
  }
}
