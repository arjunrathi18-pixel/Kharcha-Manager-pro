import 'dart:convert';
import 'dart:io';

// Mobile plans of the Indian operators, used to compare value for money.
// The built-in list is only a SAMPLE: operators change prices often, so the screen can
// load a newer list from a web address (see recharge_plans.json for the format).

class RechargePlan {
  final String op; // Jio, Airtel, Vi, BSNL
  final double price;
  final int validity; // days
  final double gbPerDay; // 0 when the data is a single pack
  final double totalGb; // total data over the validity
  final String data; // text such as "1.5 GB/day"
  final String calls;
  final String extras;

  const RechargePlan({
    required this.op,
    required this.price,
    required this.validity,
    required this.gbPerDay,
    required this.totalGb,
    required this.data,
    this.calls = 'Unlimited calls',
    this.extras = '',
  });

  double get perDay => validity > 0 ? price / validity : 0;
  double get perGb => totalGb > 0 ? price / totalGb : 0;
  double get perMonth => validity > 0 ? price / validity * 30 : 0;

  Map<String, dynamic> toJson() => {
        'op': op,
        'price': price,
        'validity': validity,
        'gbPerDay': gbPerDay,
        'totalGb': totalGb,
        'data': data,
        'calls': calls,
        'extras': extras,
      };

  factory RechargePlan.fromJson(Map<String, dynamic> j) {
    final validity = (j['validity'] as num?)?.toInt() ?? 0;
    final perDay = (j['gbPerDay'] as num?)?.toDouble() ?? 0;
    var total = (j['totalGb'] as num?)?.toDouble() ?? 0;
    if (total <= 0 && perDay > 0) total = perDay * validity;
    final dataText = (j['data'] ?? '').toString();
    return RechargePlan(
      op: (j['op'] ?? '').toString(),
      price: (j['price'] as num?)?.toDouble() ?? 0,
      validity: validity,
      gbPerDay: perDay,
      totalGb: total,
      data: dataText.isNotEmpty ? dataText : (perDay > 0 ? '$perDay GB/day' : '$total GB total'),
      calls: (j['calls'] ?? 'Unlimited calls').toString(),
      extras: (j['extras'] ?? '').toString(),
    );
  }
}

RechargePlan _p(String op, double price, int validity, double perDay, {double total = 0, String extras = '5G'}) {
  final t = total > 0 ? total : perDay * validity;
  return RechargePlan(
    op: op,
    price: price,
    validity: validity,
    gbPerDay: perDay,
    totalGb: t,
    data: perDay > 0 ? '$perDay GB/day' : '${total.toStringAsFixed(0)} GB total',
    extras: extras,
  );
}

// SAMPLE prices (about 2025). Please check them in the operator's app before recharging.
final List<RechargePlan> defaultRechargePlans = [
  _p('Jio', 189, 28, 0, total: 2, extras: ''),
  _p('Jio', 249, 28, 1),
  _p('Jio', 299, 28, 1.5),
  _p('Jio', 349, 28, 2),
  _p('Jio', 399, 28, 2.5),
  _p('Jio', 449, 28, 3),
  _p('Jio', 479, 56, 1.5),
  _p('Jio', 579, 56, 2),
  _p('Jio', 799, 84, 1.5),
  _p('Jio', 859, 84, 2),
  _p('Jio', 3599, 365, 2.5),
  _p('Airtel', 199, 28, 0, total: 2, extras: ''),
  _p('Airtel', 299, 28, 1),
  _p('Airtel', 349, 28, 1.5),
  _p('Airtel', 379, 28, 2),
  _p('Airtel', 409, 28, 2.5),
  _p('Airtel', 449, 28, 3),
  _p('Airtel', 859, 84, 1.5),
  _p('Airtel', 979, 84, 2),
  _p('Airtel', 3599, 365, 2),
  _p('Vi', 199, 18, 1, extras: ''),
  _p('Vi', 299, 28, 1, extras: ''),
  _p('Vi', 349, 28, 1.5, extras: ''),
  _p('Vi', 859, 84, 1.5, extras: ''),
  _p('Vi', 3499, 365, 1.5, extras: ''),
  _p('BSNL', 187, 28, 2, extras: ''),
  _p('BSNL', 485, 82, 2, extras: ''),
  _p('BSNL', 1999, 365, 0, total: 600, extras: ''),
];

class CatalogFetch {
  final List<RechargePlan> plans;
  final String updated;
  const CatalogFetch(this.plans, this.updated);
}

// Downloads a plan list from a web address (JSON: {"updated": "...", "plans": [ ... ]}).
Future<CatalogFetch> fetchPlanCatalog(String url) async {
  final client = HttpClient();
  client.connectionTimeout = const Duration(seconds: 12);
  try {
    final req = await client.getUrl(Uri.parse(url));
    final res = await req.close().timeout(const Duration(seconds: 20));
    if (res.statusCode != 200) {
      throw HttpException('The server answered ${res.statusCode}');
    }
    final body = await res.transform(utf8.decoder).join();
    final data = jsonDecode(body);
    final list = data is Map ? (data['plans'] as List? ?? []) : (data as List);
    final plans = list.whereType<Map>().map((m) => RechargePlan.fromJson(Map<String, dynamic>.from(m))).where((p) => p.price > 0 && p.validity > 0).toList();
    if (plans.isEmpty) throw const FormatException('No plans found in the file');
    return CatalogFetch(plans, data is Map ? (data['updated'] ?? '').toString() : '');
  } finally {
    client.close();
  }
}

// Which plans suit the person best.
List<RechargePlan> rankPlans(List<RechargePlan> plans, {String? op, int? validity, double? minGbPerDay}) {
  final out = plans.where((p) {
    if (op != null && p.op != op) return false;
    if (validity != null && p.validity != validity) return false;
    if (minGbPerDay != null && p.gbPerDay < minGbPerDay) return false;
    return true;
  }).toList();
  out.sort((a, b) => a.perDay.compareTo(b.perDay));
  return out;
}
