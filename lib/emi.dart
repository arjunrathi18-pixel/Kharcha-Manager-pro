import 'earn_plan.dart';

// One loan that is paid back in EMIs.
class Emi {
  String id;
  String name;
  String section; // home, personal or vehicle
  String? vehicleType;
  double principal; // the base amount that was given as a loan
  double rate; // yearly interest in percent
  int months;
  double emi;
  String firstDate; // yyyy-MM-dd of the first EMI
  int paid; // EMIs paid so far
  String reminderId;

  Emi({
    required this.id,
    required this.name,
    required this.section,
    this.vehicleType,
    required this.principal,
    required this.rate,
    required this.months,
    required this.emi,
    required this.firstDate,
    this.paid = 0,
    this.reminderId = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'section': section,
        'vehicleType': vehicleType,
        'principal': principal,
        'rate': rate,
        'months': months,
        'emi': emi,
        'firstDate': firstDate,
        'paid': paid,
        'reminderId': reminderId,
      };

  factory Emi.fromJson(Map<String, dynamic> j) => Emi(
        id: (j['id'] ?? '').toString(),
        name: (j['name'] ?? '').toString(),
        section: (j['section'] ?? 'home').toString(),
        vehicleType: j['vehicleType']?.toString(),
        principal: (j['principal'] as num?)?.toDouble() ?? 0,
        rate: (j['rate'] as num?)?.toDouble() ?? 0,
        months: (j['months'] as num?)?.toInt() ?? 1,
        emi: (j['emi'] as num?)?.toDouble() ?? 0,
        firstDate: (j['firstDate'] ?? '').toString(),
        paid: (j['paid'] as num?)?.toInt() ?? 0,
        reminderId: (j['reminderId'] ?? '').toString(),
      );

  double get totalPayable => emi * months;
  double get totalInterest => (totalPayable - principal) > 0 ? totalPayable - principal : 0;
  int get left => (months - paid) > 0 ? months - paid : 0;
  bool get finished => paid >= months;

  // the loan still to be repaid after `k` EMIs
  double outstandingAfter(int k) {
    if (k <= 0) return principal;
    if (k >= months) return 0;
    final r = rate / 12 / 100;
    if (r == 0) return principal - emi * k;
    var bal = principal;
    for (var i = 0; i < k; i++) {
      bal = bal * (1 + r) - emi;
    }
    return bal > 0 ? bal : 0;
  }

  double get outstanding => outstandingAfter(paid);

  // the date of EMI number n (0 = the first); a 31st becomes the last day of a short month
  DateTime dueOf(int n) {
    final f = DateTime.parse(firstDate);
    final total = f.month - 1 + n;
    final y = f.year + total ~/ 12;
    final m = total % 12 + 1;
    final lastDay = DateTime(y, m + 1, 0).day;
    return DateTime(y, m, f.day > lastDay ? lastDay : f.day);
  }

  DateTime? get nextDue => finished ? null : dueOf(paid);
}

class EmiRow {
  final int no;
  final double emi;
  final double interest;
  final double principalPart;
  final double balance;
  const EmiRow(this.no, this.emi, this.interest, this.principalPart, this.balance);
}

List<EmiRow> emiSchedule(Emi e) {
  final rows = <EmiRow>[];
  final r = e.rate / 12 / 100;
  var bal = e.principal;
  for (var i = 1; i <= e.months; i++) {
    final interest = bal * r;
    var princ = e.emi - interest;
    if (i == e.months || princ > bal) princ = bal;
    bal = bal - princ;
    rows.add(EmiRow(i, princ + interest, interest, princ, bal < 0.005 ? 0 : bal));
  }
  return rows;
}

// Works out the missing one of (rate, emi) from the loan amount and months.
Emi buildEmi({
  required String id,
  required String name,
  required String section,
  String? vehicleType,
  required double principal,
  required int months,
  double? rate,
  double? emi,
  required String firstDate,
}) {
  final r = rate ?? emiRate(principal, emi ?? 0, months);
  final e = emi ?? emiAmount(principal, r, months);
  return Emi(id: id, name: name, section: section, vehicleType: vehicleType, principal: principal, rate: r, months: months, emi: e, firstDate: firstDate);
}
