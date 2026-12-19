import 'kundli_engine.dart';
import 'kundli_yogas.dart';

// Ashtakoot (36 point) matching of two Kundlis, North Indian method.

const List<double> kootaMax = [1, 2, 3, 4, 5, 6, 7, 8];
const List<String> kootaIds = ['varna', 'vashya', 'tara', 'yoni', 'maitri', 'gana', 'bhakoot', 'nadi'];

// Varna by Moon sign: 4 Brahmin, 3 Kshatriya, 2 Vaishya, 1 Shudra
const List<int> _varnaOfSign = [3, 2, 1, 4, 3, 2, 1, 4, 3, 2, 1, 4];

// Vashya groups: 0 quadruped, 1 human, 2 water, 3 wild, 4 insect
int vashyaGroup(int sign, double degInSign) {
  switch (sign) {
    case 0:
    case 1:
      return 0;
    case 8:
      return degInSign < 15 ? 1 : 0;
    case 9:
      return degInSign < 15 ? 0 : 2;
    case 2:
    case 5:
    case 6:
    case 10:
      return 1;
    case 3:
    case 11:
      return 2;
    case 4:
      return 3;
  }
  return 4;
}

const List<List<double>> _vashyaMatrix = [
  [2, 1, 1, 0.5, 1],
  [1, 2, 0.5, 0, 1],
  [1, 0.5, 2, 1, 1],
  [0, 0, 0, 2, 0],
  [1, 1, 1, 0, 2],
];

// Yoni (animal) of each nakshatra, and the compatibility matrix of the 14 animals
const List<int> yoniOfNakshatra = [0, 1, 2, 3, 3, 4, 5, 2, 5, 6, 6, 7, 8, 9, 8, 9, 10, 10, 4, 11, 12, 11, 13, 0, 13, 7, 1];
const List<List<int>> _yoniMatrix = [
  [4, 2, 2, 3, 2, 2, 2, 1, 0, 1, 3, 3, 2, 1],
  [2, 4, 3, 3, 2, 2, 2, 2, 3, 1, 2, 3, 2, 0],
  [2, 3, 4, 2, 1, 2, 1, 3, 3, 1, 2, 0, 3, 1],
  [3, 3, 2, 4, 2, 1, 1, 1, 1, 2, 2, 2, 0, 2],
  [2, 2, 1, 2, 4, 2, 1, 2, 2, 1, 0, 2, 1, 1],
  [2, 2, 2, 1, 2, 4, 0, 2, 2, 1, 3, 3, 2, 1],
  [2, 2, 1, 1, 1, 0, 4, 2, 2, 2, 2, 2, 1, 2],
  [1, 2, 3, 1, 2, 2, 2, 4, 3, 0, 3, 2, 2, 1],
  [0, 3, 3, 1, 2, 2, 2, 3, 4, 1, 2, 2, 2, 1],
  [1, 1, 1, 2, 1, 1, 2, 0, 1, 4, 1, 1, 2, 1],
  [3, 2, 2, 2, 0, 3, 2, 3, 2, 1, 4, 2, 2, 2],
  [3, 3, 0, 2, 2, 3, 2, 2, 2, 1, 2, 4, 3, 2],
  [2, 2, 3, 0, 1, 2, 1, 2, 2, 2, 2, 3, 4, 2],
  [1, 0, 1, 2, 1, 1, 2, 1, 1, 1, 2, 2, 2, 4],
];

// Gana: 0 Deva, 1 Manushya, 2 Rakshasa
const List<int> ganaOfNakshatra = [0, 1, 2, 1, 0, 1, 0, 0, 2, 2, 1, 1, 0, 2, 0, 2, 0, 2, 2, 1, 1, 0, 2, 2, 1, 1, 0];

// Nadi: 0 Aadi, 1 Madhya, 2 Antya
int nadiOfNakshatra(int n) {
  const aadi = [0, 5, 6, 11, 12, 17, 18, 23, 24];
  const madhya = [1, 4, 7, 10, 13, 16, 19, 22, 25];
  if (aadi.contains(n)) return 0;
  if (madhya.contains(n)) return 1;
  return 2;
}

// Friendship of the sign lords (Sun..Saturn): 'f' friend or same, 'n' neutral, 'e' enemy
String _lordRel(int a, int b) {
  const friends = [
    [1, 2, 4],
    [0, 3],
    [0, 1, 4],
    [0, 5],
    [0, 1, 2],
    [3, 6],
    [3, 5],
  ];
  const enemies = [
    [5, 6],
    <int>[],
    [3],
    [1],
    [3, 5],
    [0, 1],
    [0, 1, 2],
  ];
  if (a == b || friends[a].contains(b)) return 'f';
  if (enemies[a].contains(b)) return 'e';
  return 'n';
}

class KootaScore {
  final String id;
  final double got;
  final double max;
  final int boyValue; // index into the name lists of the screen
  final int girlValue;
  const KootaScore(this.id, this.got, this.max, this.boyValue, this.girlValue);
}

// The moon details of one person that the matching needs.
class MoonPoint {
  final int sign;
  final double degInSign;
  final int nakshatra;
  const MoonPoint(this.sign, this.degInSign, this.nakshatra);
}

List<KootaScore> ashtakoot(MoonPoint boy, MoonPoint girl) {
  // 1 Varna: groom's varna equal or higher than the bride's
  final vb = _varnaOfSign[boy.sign];
  final vg = _varnaOfSign[girl.sign];
  final varna = KootaScore('varna', vb >= vg ? 1 : 0, 1, vb, vg);

  // 2 Vashya
  final gb = vashyaGroup(boy.sign, boy.degInSign);
  final gg = vashyaGroup(girl.sign, girl.degInSign);
  final vashya = KootaScore('vashya', _vashyaMatrix[gb][gg], 2, gb, gg);

  // 3 Tara: count from each nakshatra to the other; 2,4,6,8,9 are good
  bool good(int from, int to) {
    final r = ((to - from + 27) % 27 + 1) % 9;
    return r == 2 || r == 4 || r == 6 || r == 8 || r == 0;
  }

  final a = good(girl.nakshatra, boy.nakshatra);
  final b = good(boy.nakshatra, girl.nakshatra);
  final taraScore = (a && b) ? 3.0 : ((a || b) ? 1.5 : 0.0);
  final tara = KootaScore('tara', taraScore, 3, ((girl.nakshatra - boy.nakshatra + 27) % 27 + 1) % 9, ((boy.nakshatra - girl.nakshatra + 27) % 27 + 1) % 9);

  // 4 Yoni
  final yb = yoniOfNakshatra[boy.nakshatra];
  final yg = yoniOfNakshatra[girl.nakshatra];
  final yoni = KootaScore('yoni', _yoniMatrix[yb][yg].toDouble(), 4, yb, yg);

  // 5 Graha Maitri: friendship of the two Moon sign lords
  final lb = signLord[boy.sign];
  final lg = signLord[girl.sign];
  double maitriScore;
  final r1 = _lordRel(lb, lg);
  final r2 = _lordRel(lg, lb);
  final pair = [r1, r2]..sort();
  if (lb == lg || (r1 == 'f' && r2 == 'f')) {
    maitriScore = 5;
  } else if (pair[0] == 'f' && pair[1] == 'n') {
    maitriScore = 4;
  } else if (r1 == 'n' && r2 == 'n') {
    maitriScore = 3;
  } else if (pair[0] == 'e' && pair[1] == 'f') {
    maitriScore = 1;
  } else if (pair[0] == 'e' && pair[1] == 'n') {
    maitriScore = 0.5;
  } else {
    maitriScore = 0;
  }
  final maitri = KootaScore('maitri', maitriScore, 5, lb, lg);

  // 6 Gana
  final nb = ganaOfNakshatra[boy.nakshatra];
  final ng = ganaOfNakshatra[girl.nakshatra];
  double ganaScore;
  if (nb == ng) {
    ganaScore = 6;
  } else if (nb == 0 && ng == 1) {
    ganaScore = 5;
  } else if (nb == 1 && ng == 0) {
    ganaScore = 6;
  } else if (nb == 0 && ng == 2) {
    ganaScore = 1;
  } else {
    ganaScore = 0;
  }
  final gana = KootaScore('gana', ganaScore, 6, nb, ng);

  // 7 Bhakoot: the two Moon signs must not be 2/12, 5/9 or 6/8 from each other
  final d = (girl.sign - boy.sign + 12) % 12 + 1;
  final bad = d == 2 || d == 12 || d == 5 || d == 9 || d == 6 || d == 8;
  final bhakoot = KootaScore('bhakoot', bad ? 0 : 7, 7, d, 13 - d);

  // 8 Nadi
  final db = nadiOfNakshatra(boy.nakshatra);
  final dg = nadiOfNakshatra(girl.nakshatra);
  final nadi = KootaScore('nadi', db == dg ? 0 : 8, 8, db, dg);

  return [varna, vashya, tara, yoni, maitri, gana, bhakoot, nadi];
}

class MilanResult {
  final List<KootaScore> kootas;
  final double total;
  final bool boyManglik;
  final bool girlManglik;
  final bool nadiDosha;
  final bool bhakootDosha;
  final bool ganaDosha;
  const MilanResult(this.kootas, this.total, this.boyManglik, this.girlManglik, this.nadiDosha, this.bhakootDosha, this.ganaDosha);

  // 0 below average, 1 average, 2 good, 3 excellent
  int get band => total < 18 ? 0 : (total < 25 ? 1 : (total < 33 ? 2 : 3));
}

MoonPoint moonPointOf(Kundli k) {
  final m = k.planet(pMoon);
  return MoonPoint(m.sign, m.degInSign, m.nakshatra);
}

bool _isManglik(Kundli k) {
  for (final y in detectYogas(k)) {
    if (y.id == 'kuja' && !y.note.contains('mitigated')) return true;
  }
  return false;
}

MilanResult computeMilan(Kundli boy, Kundli girl) {
  final scores = ashtakoot(moonPointOf(boy), moonPointOf(girl));
  var total = 0.0;
  for (final s in scores) {
    total += s.got;
  }
  return MilanResult(
    scores,
    total,
    _isManglik(boy),
    _isManglik(girl),
    scores[7].got == 0,
    scores[6].got == 0,
    scores[5].got == 0,
  );
}
