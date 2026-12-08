import 'kundli_astro.dart';
import 'kundli_engine.dart';

// One yoga or dosha found in a chart. The wording for each id lives in texts_yoga.dart.
class YogaResult {
  final String id;
  final String kind; // 'yoga' or 'dosha'
  final List<int> planets;
  final List<int> houses;
  final String note; // small codes the text can use, e.g. 'mitigated', 'cancelled'
  const YogaResult(this.id, this.kind, {this.planets = const [], this.houses = const [], this.note = ''});
}

const List<int> _kendra = [1, 4, 7, 10];
const List<int> _benefics = [pMercury, pJupiter, pVenus];

// Parashari aspect: does planet `from` look at the sign `toSign`?
bool _aspectsSign(Kundli k, int from, int toSign) {
  final dist = (toSign - k.planet(from).sign + 12) % 12 + 1;
  if (dist == 7) return true;
  if (from == pMars) return dist == 4 || dist == 8;
  if (from == pJupiter) return dist == 5 || dist == 9;
  if (from == pSaturn) return dist == 3 || dist == 10;
  return false;
}

List<YogaResult> detectYogas(Kundli k) {
  final out = <YogaResult>[];
  int sign(int id) => k.planet(id).sign;
  int house(int id) => k.houseOf(id);
  int fromMoon(int id) => (sign(id) - k.moonSign + 12) % 12 + 1;
  String dig(int id) => dignityOf(k.planet(id));
  bool strong(int id) {
    final d = dig(id);
    return d == 'own' || d == 'exalted' || d == 'moolatrikona';
  }

  bool together(int a, int b) => sign(a) == sign(b);
  bool opposite(int a, int b) => (sign(a) - sign(b) + 12) % 12 == 6;
  bool exchange(int a, int b) => signLord[sign(a)] == b && signLord[sign(b)] == a;
  bool connected(int a, int b) => together(a, b) || opposite(a, b) || exchange(a, b);

  // ----- Pancha Mahapurusha -----
  const mahapurusha = {pMars: 'ruchaka', pMercury: 'bhadra', pJupiter: 'hamsa', pVenus: 'malavya', pSaturn: 'shasha'};
  mahapurusha.forEach((p, id) {
    final d = dig(p);
    if ((d == 'own' || d == 'exalted' || d == 'moolatrikona') && _kendra.contains(house(p))) {
      out.add(YogaResult(id, 'yoga', planets: [p], houses: [house(p)]));
    }
  });

  // ----- Moon based -----
  final jupFromMoon = fromMoon(pJupiter);
  if (_kendra.contains(jupFromMoon)) {
    out.add(YogaResult('gajakesari', 'yoga', planets: [pJupiter, pMoon], houses: [house(pJupiter)], note: dig(pJupiter) == 'debilitated' ? 'weak' : ''));
  }
  if (together(pSun, pMercury)) {
    final close = angDiff(k.planet(pSun).lon, k.planet(pMercury).lon).abs() < 3;
    out.add(YogaResult('budhaditya', 'yoga', planets: [pSun, pMercury], houses: [house(pSun)], note: close ? 'close' : ''));
  }
  if (together(pMoon, pMars)) {
    out.add(YogaResult('chandra_mangala', 'yoga', planets: [pMoon, pMars], houses: [house(pMoon)]));
  }

  // Sunapha / Anapha / Durudhura and Kemadruma
  const others = [pMars, pMercury, pJupiter, pVenus, pSaturn];
  final second = others.where((p) => fromMoon(p) == 2).toList();
  final twelfth = others.where((p) => fromMoon(p) == 12).toList();
  final withMoon = others.where((p) => fromMoon(p) == 1).toList();
  if (second.isNotEmpty && twelfth.isNotEmpty) {
    out.add(YogaResult('durudhura', 'yoga', planets: [...second, ...twelfth]));
  } else if (second.isNotEmpty) {
    out.add(YogaResult('sunapha', 'yoga', planets: second));
  } else if (twelfth.isNotEmpty) {
    out.add(YogaResult('anapha', 'yoga', planets: twelfth));
  }
  if (second.isEmpty && twelfth.isEmpty && withMoon.isEmpty) {
    final cancelled = _kendra.contains(k.houseOf(pMoon)) || others.any((p) => [4, 7, 10].contains(fromMoon(p)));
    out.add(YogaResult('kemadruma', 'yoga', planets: [pMoon], note: cancelled ? 'cancelled' : ''));
  }

  // Vesi / Vosi / Ubhayachari from the Sun
  const fromSunPlanets = [pMars, pMercury, pJupiter, pVenus, pSaturn];
  int fromSun(int id) => (sign(id) - sign(pSun) + 12) % 12 + 1;
  final vesi = fromSunPlanets.where((p) => fromSun(p) == 2).toList();
  final vosi = fromSunPlanets.where((p) => fromSun(p) == 12).toList();
  if (vesi.isNotEmpty && vosi.isNotEmpty) {
    out.add(YogaResult('ubhayachari', 'yoga', planets: [...vesi, ...vosi]));
  } else if (vesi.isNotEmpty) {
    out.add(YogaResult('vesi', 'yoga', planets: vesi));
  } else if (vosi.isNotEmpty) {
    out.add(YogaResult('vosi', 'yoga', planets: vosi));
  }

  // Chandra Adhi: benefics in 6th, 7th, 8th from the Moon
  final adhi = _benefics.where((p) => [6, 7, 8].contains(fromMoon(p))).toList();
  if (adhi.length >= 2) out.add(YogaResult('adhi', 'yoga', planets: adhi));

  // Shakata: Jupiter 6/8/12 from the Moon without kendra support
  if ([6, 8, 12].contains(jupFromMoon) && !_kendra.contains(house(pJupiter))) {
    out.add(const YogaResult('shakata', 'yoga', planets: [pJupiter, pMoon]));
  }

  // Amala: a natural benefic in the 10th from the Lagna or the Moon
  final amala = _benefics.where((p) => house(p) == 10 || fromMoon(p) == 10).toList();
  if (amala.isNotEmpty) out.add(YogaResult('amala', 'yoga', planets: amala, houses: [10]));

  // Saraswati
  const saraswatiHouses = [1, 2, 4, 5, 7, 9, 10];
  if (_benefics.every((p) => saraswatiHouses.contains(house(p))) &&
      (strong(pJupiter) || dig(pJupiter) == 'friend')) {
    out.add(const YogaResult('saraswati', 'yoga', planets: [pJupiter, pVenus, pMercury]));
  }

  // Lakshmi
  final lord9 = k.lordOfHouse(9);
  final lord1 = k.lordOfHouse(1);
  if (strong(lord9) && [1, 4, 5, 7, 9, 10].contains(house(lord9)) && dig(lord1) != 'debilitated') {
    out.add(YogaResult('lakshmi', 'yoga', planets: [lord9, lord1], houses: [house(lord9)]));
  }

  // ----- Rajayoga, Yogakaraka, Dhana, Viparita, Parivartana -----
  final kendraLords = <int>{lord1, k.lordOfHouse(4), k.lordOfHouse(7), k.lordOfHouse(10)};
  final trikonaLords = <int>{lord1, k.lordOfHouse(5), k.lordOfHouse(9)};
  final seenPairs = <String>{};
  for (final a in kendraLords) {
    for (final b in trikonaLords) {
      if (a == b || a >= pRahu || b >= pRahu) continue;
      final key = a < b ? '$a-$b' : '$b-$a';
      if (seenPairs.contains(key)) continue;
      if (connected(a, b)) {
        seenPairs.add(key);
        if (seenPairs.length <= 4) {
          out.add(YogaResult('raja_yoga', 'yoga', planets: [a, b], houses: [house(a), house(b)]));
        }
      }
    }
  }
  for (var p = pSun; p <= pSaturn; p++) {
    final ruled = k.housesRuledBy(p);
    if (ruled.any((h) => [4, 7, 10].contains(h)) && ruled.any((h) => [5, 9].contains(h))) {
      out.add(YogaResult('yogakaraka', 'yoga', planets: [p], houses: ruled));
    }
  }
  final wealthLords = <int>{k.lordOfHouse(2), k.lordOfHouse(5), k.lordOfHouse(9), k.lordOfHouse(11)}.where((p) => p < pRahu).toList();
  final dhanaSeen = <String>{};
  for (var i = 0; i < wealthLords.length; i++) {
    for (var j = i + 1; j < wealthLords.length; j++) {
      final a = wealthLords[i];
      final b = wealthLords[j];
      final key = a < b ? '$a-$b' : '$b-$a';
      if (connected(a, b) && !dhanaSeen.contains(key) && dhanaSeen.length < 3) {
        dhanaSeen.add(key);
        out.add(YogaResult('dhana_yoga', 'yoga', planets: [a, b], houses: [house(a), house(b)]));
      }
    }
  }
  const dusthana = [6, 8, 12];
  final l6 = k.lordOfHouse(6);
  final l8 = k.lordOfHouse(8);
  final l12 = k.lordOfHouse(12);
  if (dusthana.contains(house(l6))) out.add(YogaResult('viparita_raja', 'yoga', planets: [l6], houses: [house(l6)], note: 'harsha'));
  if (dusthana.contains(house(l8))) out.add(YogaResult('viparita_raja', 'yoga', planets: [l8], houses: [house(l8)], note: 'sarala'));
  if (dusthana.contains(house(l12))) out.add(YogaResult('viparita_raja', 'yoga', planets: [l12], houses: [house(l12)], note: 'vimala'));

  for (var a = pSun; a <= pSaturn; a++) {
    for (var b = a + 1; b <= pSaturn; b++) {
      if (exchange(a, b)) {
        final ha = k.housesRuledBy(a);
        final hb = k.housesRuledBy(b);
        final all = [...ha, ...hb];
        final variant = all.any((h) => dusthana.contains(h)) ? 'dainya' : (all.contains(3) ? 'khala' : 'maha');
        out.add(YogaResult('parivartana', 'yoga', planets: [a, b], houses: [house(a), house(b)], note: variant));
      }
    }
  }

  // ----- Neecha Bhanga -----
  for (var p = pSun; p <= pSaturn; p++) {
    if (dig(p) != 'debilitated') continue;
    final s = sign(p);
    final dispositor = signLord[s];
    var exaltedLord = -1;
    for (var q = pSun; q <= pSaturn; q++) {
      if (sign(q) == s && q != p) {
        // the planet that is exalted in this sign (if it sits anywhere) is found below
      }
    }
    for (var q = pSun; q <= pSaturn; q++) {
      final exSign = [0, 1, 9, 5, 3, 11, 6][q];
      if (exSign == s) exaltedLord = q;
    }
    bool kendraFrom(int id) => _kendra.contains(house(id)) || [1, 4, 7, 10].contains(fromMoon(id));
    final cancelled = kendraFrom(dispositor) || (exaltedLord >= 0 && kendraFrom(exaltedLord));
    if (cancelled) out.add(YogaResult('neecha_bhanga', 'yoga', planets: [p, dispositor], houses: [house(p)]));
  }

  // ================= DOSHAS =================
  // Kuja (Manglik) dosha: Mars in the 1st, 4th, 7th, 8th or 12th from the Lagna or the Moon.
  // Venus is only mentioned when the dosha already exists from the Lagna or the Moon.
  const mangalHouses = [1, 4, 7, 8, 12];
  final fromLagna = house(pMars);
  final fromMoonH = fromMoon(pMars);
  final fromVenus = (sign(pMars) - sign(pVenus) + 12) % 12 + 1;
  final flags = <String>[];
  if (mangalHouses.contains(fromLagna)) flags.add('lagna');
  if (mangalHouses.contains(fromMoonH)) flags.add('moon');
  if (flags.isNotEmpty && mangalHouses.contains(fromVenus)) flags.add('venus');
  if (flags.isNotEmpty) {
    final eased = strong(pMars) || together(pMars, pJupiter) || _aspectsSign(k, pJupiter, sign(pMars));
    out.add(YogaResult('kuja', 'dosha', planets: [pMars], houses: [fromLagna], note: '${flags.join(',')}${eased ? '|mitigated' : ''}'));
  }

  // Kaal Sarp dosha
  final rahuLon = k.planet(pRahu).lon;
  var inFront = 0;
  var behind = 0;
  for (var p = pSun; p <= pSaturn; p++) {
    final rel = norm360(k.planet(p).lon - rahuLon);
    if (rel < 180) {
      inFront++;
    } else {
      behind++;
    }
  }
  if (inFront == 7) {
    out.add(YogaResult('kaal_sarp', 'dosha', planets: [pRahu, pKetu], houses: [house(pRahu)], note: 'full'));
  } else if (behind == 7) {
    out.add(YogaResult('kaal_sarp', 'dosha', planets: [pRahu, pKetu], houses: [house(pRahu)], note: 'reverse'));
  }

  if (together(pJupiter, pRahu)) out.add(YogaResult('guru_chandal', 'dosha', planets: [pJupiter, pRahu], houses: [house(pJupiter)]));
  if (together(pSun, pRahu) || together(pSun, pKetu)) {
    out.add(YogaResult('grahan', 'dosha', planets: [pSun, together(pSun, pRahu) ? pRahu : pKetu], houses: [house(pSun)], note: 'sun'));
  }
  if (together(pMoon, pRahu) || together(pMoon, pKetu)) {
    out.add(YogaResult('grahan', 'dosha', planets: [pMoon, together(pMoon, pRahu) ? pRahu : pKetu], houses: [house(pMoon)], note: 'moon'));
  }
  if (together(pSaturn, pRahu)) out.add(YogaResult('shrapit', 'dosha', planets: [pSaturn, pRahu], houses: [house(pSaturn)]));
  final sunAfflicted = together(pSun, pSaturn) || together(pSun, pRahu) || together(pSun, pKetu);
  if (house(pRahu) == 9 || house(pKetu) == 9 || (house(pSun) == 9 && sunAfflicted)) {
    out.add(const YogaResult('pitra', 'dosha', planets: [pSun, pRahu, pKetu]));
  }
  const gandMool = [0, 8, 9, 17, 18, 26];
  if (gandMool.contains(k.planet(pMoon).nakshatra)) {
    out.add(YogaResult('gand_mool', 'dosha', planets: [pMoon], note: 'moon${k.planet(pMoon).nakshatra}'));
  }
  return out;
}
