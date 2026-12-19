// Earning goal roadmap: a total target over some months, spread over the working days,
// and re-spread every day from what was really earned (pure Dart, no Flutter).

class WishItem {
  String id;
  String name;
  double amount;
  WishItem({required this.id, required this.name, required this.amount});

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'amount': amount};
  factory WishItem.fromJson(Map<String, dynamic> j) => WishItem(
        id: (j['id'] ?? '').toString(),
        name: (j['name'] ?? '').toString(),
        amount: (j['amount'] as num?)?.toDouble() ?? 0,
      );
}

class EarnPlan {
  String id;
  String title;
  double target;
  String startDate; // yyyy-MM-dd
  int months;
  Map<String, String> dayMode; // yyyy-MM-dd -> 'L' leave or 'H' half day
  List<WishItem> wishes;

  EarnPlan({
    required this.id,
    required this.title,
    required this.target,
    required this.startDate,
    required this.months,
    Map<String, String>? dayMode,
    List<WishItem>? wishes,
  })  : dayMode = dayMode ?? {},
        wishes = wishes ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'target': target,
        'startDate': startDate,
        'months': months,
        'dayMode': dayMode,
        'wishes': wishes.map((w) => w.toJson()).toList(),
      };

  factory EarnPlan.fromJson(Map<String, dynamic> j) => EarnPlan(
        id: (j['id'] ?? '').toString(),
        title: (j['title'] ?? '').toString(),
        target: (j['target'] as num?)?.toDouble() ?? 0,
        startDate: (j['startDate'] ?? '').toString(),
        months: (j['months'] as num?)?.toInt() ?? 1,
        dayMode: j['dayMode'] is Map ? Map<String, String>.from((j['dayMode'] as Map).map((k, v) => MapEntry(k.toString(), v.toString()))) : {},
        wishes: (j['wishes'] as List? ?? []).whereType<Map>().map((m) => WishItem.fromJson(Map<String, dynamic>.from(m))).toList(),
      );

  DateTime get start => DateTime.parse(startDate);
  // the last day of the plan: "6 months from 10 Dec" ends on 9 Jun
  DateTime get end {
    final s = start;
    return DateTime(s.year, s.month + months, s.day).subtract(const Duration(days: 1));
  }

  double get wishTotal => wishes.fold(0.0, (a, w) => a + w.amount);
}

String isoOf(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class DayPlan {
  final String date;
  final String mode; // '', 'L', 'H'
  final double weight;
  final double target;
  final double earned;
  final bool isPast;
  final bool isToday;
  const DayPlan(this.date, this.mode, this.weight, this.target, this.earned, this.isPast, this.isToday);

  bool get achieved => target <= 0.5 || earned + 0.5 >= target;
}

class MonthPlan {
  final String key; // yyyy-MM
  final List<DayPlan> days;
  final double target;
  final double earned;
  final bool complete; // every day of it is over
  final bool started; // it has begun
  const MonthPlan(this.key, this.days, this.target, this.earned, this.complete, this.started);

  bool get achieved => earned + 0.5 >= target;
  double get shortBy => target - earned > 0 ? target - earned : 0;
}

class PlanView {
  final EarnPlan plan;
  final List<DayPlan> days;
  final List<MonthPlan> months;
  final double earned; // total earned from the start until today
  final double remaining; // what is still to earn
  final double remainingWeight; // working days left (a half day counts 0.5), today included
  final DayPlan? today;
  final bool finished; // today is after the last day
  const PlanView(this.plan, this.days, this.months, this.earned, this.remaining, this.remainingWeight, this.today, this.finished);

  double get percent => plan.target <= 0 ? 0 : (earned / plan.target).clamp(0.0, 1.0);
  double get todayTarget => today?.target ?? 0;
  double get todayEarned => today?.earned ?? 0;
  double get todayLeft => (todayTarget - todayEarned) > 0 ? todayTarget - todayEarned : 0;
  // an even per-day figure for what is left, from today
  double get perWorkingDay => remainingWeight <= 0 ? 0 : remaining / remainingWeight;

  // what the same days would need if the wished-for purchases were added (a reminder only)
  double get totalWithWishes => plan.target + plan.wishTotal;
  double get perMonthWithWishes => plan.months <= 0 ? 0 : totalWithWishes / plan.months;
  double get perWorkingDayWithWishes => remainingWeight <= 0 ? 0 : (remaining + plan.wishTotal) / remainingWeight;
}

double _weightOf(String mode) => mode == 'L' ? 0.0 : (mode == 'H' ? 0.5 : 1.0);

PlanView buildPlan(EarnPlan p, Map<String, double> earnedByDate, DateTime todayDate) {
  final start = DateTime(p.start.year, p.start.month, p.start.day);
  final end = p.end;
  final today = DateTime(todayDate.year, todayDate.month, todayDate.day);
  final dates = <DateTime>[];
  for (var d = start; !d.isAfter(end); d = DateTime(d.year, d.month, d.day + 1)) {
    dates.add(d);
  }
  final n = dates.length;
  final weights = [for (final d in dates) _weightOf(p.dayMode[isoOf(d)] ?? '')];
  final suffix = List<double>.filled(n + 1, 0);
  for (var i = n - 1; i >= 0; i--) {
    suffix[i] = suffix[i + 1] + weights[i];
  }
  // index of today inside the plan (-1 before the start, n-1 after the end)
  var todayIdx = -1;
  for (var i = 0; i < n; i++) {
    if (!dates[i].isAfter(today)) todayIdx = i;
  }

  final days = <DayPlan>[];
  var cum = 0.0; // what the plan counts as done before this day (real earnings so far, then the planned targets)
  var actual = 0.0; // what was really earned until today
  for (var i = 0; i < n; i++) {
    final iso = isoOf(dates[i]);
    final left = p.target - cum;
    final remaining = left > 0 ? left : 0.0;
    final target = suffix[i] > 0 ? remaining * weights[i] / suffix[i] : 0.0;
    final isPastOrToday = i <= todayIdx;
    final earned = isPastOrToday ? (earnedByDate[iso] ?? 0.0) : 0.0;
    days.add(DayPlan(iso, p.dayMode[iso] ?? '', weights[i], target, earned, i < todayIdx || (todayIdx == n - 1 && today.isAfter(end) && i == todayIdx), i == todayIdx && !today.isAfter(end)));
    if (isPastOrToday) {
      actual += earned;
      // today with nothing entered yet is still open: until an amount is entered, assume today's target is met
      cum += (i == todayIdx && earned <= 0) ? target : earned;
    } else {
      cum += target; // days to come: assume each day's target will be met
    }
  }

  // months
  final months = <MonthPlan>[];
  final order = <String>[];
  final byMonth = <String, List<DayPlan>>{};
  for (final d in days) {
    final k = d.date.substring(0, 7);
    if (!byMonth.containsKey(k)) order.add(k);
    byMonth.putIfAbsent(k, () => []).add(d);
  }
  final todayIso = isoOf(today);
  for (final k in order) {
    final list = byMonth[k]!;
    final target = list.fold(0.0, (a, d) => a + d.target);
    final earned = list.fold(0.0, (a, d) => a + d.earned);
    months.add(MonthPlan(k, list, target, earned, list.last.date.compareTo(todayIso) < 0, list.first.date.compareTo(todayIso) <= 0));
  }

  final earnedTotal = actual;
  final remainingTotal = (p.target - earnedTotal) > 0 ? p.target - earnedTotal : 0.0;
  double remainingWeight = 0;
  if (todayIdx < 0) {
    remainingWeight = suffix[0];
  } else if (todayIdx < n) {
    remainingWeight = suffix[todayIdx]; // today still counts: the day is not over
  }
  DayPlan? todayPlan;
  for (final d in days) {
    if (d.isToday) todayPlan = d;
  }
  return PlanView(p, days, months, earnedTotal, remainingTotal, remainingWeight, todayPlan, today.isAfter(end));
}

// ---------------- EMI maths ----------------

// monthly EMI for a loan
double emiAmount(double principal, double annualRatePercent, int months) {
  if (months <= 0) return 0;
  final r = annualRatePercent / 12 / 100;
  if (r == 0) return principal / months;
  final f = _pow(1 + r, months);
  return principal * r * f / (f - 1);
}

double _pow(double base, int exp) {
  var result = 1.0;
  for (var i = 0; i < exp; i++) {
    result *= base;
  }
  return result;
}

// the yearly interest rate (percent) that gives this EMI for the loan; found by bisection
double emiRate(double principal, double emi, int months) {
  if (months <= 0 || principal <= 0 || emi <= 0) return 0;
  if (emi * months <= principal + 0.5) return 0;
  var lo = 0.0;
  var hi = 100.0;
  for (var i = 0; i < 80; i++) {
    final mid = (lo + hi) / 2;
    if (emiAmount(principal, mid, months) > emi) {
      hi = mid;
    } else {
      lo = mid;
    }
  }
  return (lo + hi) / 2;
}
