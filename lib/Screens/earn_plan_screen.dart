import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models.dart';
import '../helpers.dart';
import '../earn_plan.dart';

// Earning goal: a total to earn in some months, broken into months and days, with leave days,
// half days and a separate wish list that never changes the plan.
class EarnPlanScreen extends StatefulWidget {
  final List<EarnPlan> plans;
  final List<Entry> entries;
  final void Function(EarnPlan) onSave;
  final void Function(String id) onDelete;
  final void Function(Entry) onAddEntry;

  const EarnPlanScreen({
    super.key,
    required this.plans,
    required this.entries,
    required this.onSave,
    required this.onDelete,
    required this.onAddEntry,
  });

  @override
  State<EarnPlanScreen> createState() => _EarnPlanScreenState();
}

class _EarnPlanScreenState extends State<EarnPlanScreen> {
  late List<EarnPlan> plans;
  late List<Entry> entries;
  String? selectedId;

  @override
  void initState() {
    super.initState();
    plans = [...widget.plans];
    entries = [...widget.entries];
    if (plans.isNotEmpty) selectedId = plans.last.id;
  }

  EarnPlan? get current {
    for (final p in plans) {
      if (p.id == selectedId) return p;
    }
    return plans.isEmpty ? null : plans.last;
  }

  Map<String, double> _earnedByDate() {
    final m = <String, double>{};
    for (final e in entries) {
      if (e.section == 'income') m[e.date] = (m[e.date] ?? 0) + e.amount;
    }
    return m;
  }

  void _save(EarnPlan p) {
    setState(() {
      final i = plans.indexWhere((x) => x.id == p.id);
      if (i == -1) {
        plans.add(p);
      } else {
        plans[i] = p;
      }
      selectedId = p.id;
    });
    widget.onSave(p);
  }

  String _money(double v) => fmtRs(v);

  /* ---------- dialogs ---------- */

  Future<void> _planDialog({EarnPlan? existing}) async {
    final title = TextEditingController(text: existing?.title ?? 'Earning goal');
    final target = TextEditingController(text: existing == null ? '' : existing.target.toStringAsFixed(0));
    final months = TextEditingController(text: existing == null ? '6' : existing.months.toString());
    var start = existing?.start ?? DateTime.now();
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setLocal) {
            return AlertDialog(
              title: Text(existing == null ? 'New earning goal' : 'Edit goal'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(controller: title, decoration: const InputDecoration(labelText: 'Name of the goal')),
                    const SizedBox(height: 8),
                    TextField(controller: target, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Total to earn', prefixText: '₹ ')),
                    const SizedBox(height: 8),
                    TextField(controller: months, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'In how many months')),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final d = await showDatePicker(context: dialogContext, initialDate: start, firstDate: DateTime(2020), lastDate: DateTime(2100));
                        if (d != null) setLocal(() => start = d);
                      },
                      icon: const Icon(Icons.event, size: 18),
                      label: Text('Starts on ${DateFormat('d MMM yyyy').format(start)}'),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
                ElevatedButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Save')),
              ],
            );
          },
        );
      },
    );
    if (ok != true) return;
    final t = double.tryParse(target.text.trim()) ?? 0;
    final m = int.tryParse(months.text.trim()) ?? 0;
    if (t <= 0 || m < 1 || m > 60) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a total and 1 to 60 months')));
      return;
    }
    if (existing == null) {
      _save(EarnPlan(id: DateTime.now().microsecondsSinceEpoch.toString(), title: title.text.trim().isEmpty ? 'Earning goal' : title.text.trim(), target: t, startDate: isoOf(start), months: m));
    } else {
      existing.title = title.text.trim().isEmpty ? existing.title : title.text.trim();
      existing.target = t;
      existing.months = m;
      existing.startDate = isoOf(start);
      _save(existing);
    }
  }

  Future<void> _addEarning(String iso) async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Earning on ${DateFormat('d MMM').format(DateTime.parse(iso))}'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Amount earned', prefixText: '₹ ', helperText: 'Added to your income too'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Add')),
        ],
      ),
    );
    if (ok != true) return;
    final a = double.tryParse(ctrl.text.trim()) ?? 0;
    if (a <= 0) return;
    final e = Entry(
      id: 'earn-${DateTime.now().microsecondsSinceEpoch}',
      section: 'income',
      category: 'others',
      date: iso,
      amount: a,
      customLabel: 'Earning',
      notes: 'Added from the earning goal',
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );
    setState(() => entries.add(e));
    widget.onAddEntry(e);
  }

  void _setMode(EarnPlan p, String iso, String mode) {
    if (mode.isEmpty) {
      p.dayMode.remove(iso);
    } else {
      p.dayMode[iso] = mode;
    }
    _save(p);
  }

  void _dayActions(EarnPlan p, DayPlan d) {
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) {
        Widget tile(IconData icon, String label, VoidCallback onTap) => ListTile(
              leading: Icon(icon, color: goldColor),
              title: Text(label),
              onTap: () {
                Navigator.pop(sheetContext);
                onTap();
              },
            );
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(14),
                child: Text(DateFormat('EEEE, d MMM yyyy').format(DateTime.parse(d.date)), style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
              tile(Icons.add_card, 'Add earning for this day', () => _addEarning(d.date)),
              tile(Icons.beach_access_outlined, 'Leave (no target)', () => _setMode(p, d.date, 'L')),
              tile(Icons.timelapse, 'Half day (half target)', () => _setMode(p, d.date, 'H')),
              if (d.mode.isNotEmpty) tile(Icons.work_outline, 'Full working day', () => _setMode(p, d.date, '')),
            ],
          ),
        );
      },
    );
  }

  Future<void> _wishDialog(EarnPlan p) async {
    final name = TextEditingController();
    final amount = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Something you want to buy'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: name, decoration: const InputDecoration(labelText: 'What (TV, oven, ...)')),
            const SizedBox(height: 8),
            TextField(controller: amount, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Price', prefixText: '₹ ')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Add')),
        ],
      ),
    );
    if (ok != true) return;
    final a = double.tryParse(amount.text.trim()) ?? 0;
    if (name.text.trim().isEmpty || a <= 0) return;
    p.wishes.add(WishItem(id: DateTime.now().microsecondsSinceEpoch.toString(), name: name.text.trim(), amount: a));
    _save(p);
  }

  /* ---------- pieces ---------- */

  Widget _card(List<Widget> children, {Color? tint}) => Card(
        margin: const EdgeInsets.only(bottom: 12),
        color: tint,
        child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children)),
      );

  Widget _chip(String t, Color c) => Container(
        margin: const EdgeInsets.only(left: 6),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: c.withOpacity(0.15), borderRadius: BorderRadius.circular(10), border: Border.all(color: c.withOpacity(0.5))),
        child: Text(t, style: TextStyle(fontSize: 11, color: c, fontWeight: FontWeight.w600)),
      );

  Widget _todayCard(EarnPlan p, PlanView v) {
    final d = v.today;
    if (d == null) {
      return _card([
        Text(v.finished ? 'This goal period is over' : 'This goal has not started yet', style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(v.finished ? 'Earned ${_money(v.earned)} of ${_money(p.target)}.' : 'It starts on ${DateFormat('d MMM yyyy').format(p.start)}.', style: const TextStyle(color: Colors.grey)),
      ]);
    }
    final done = d.target <= 0.5 ? true : d.earned + 0.5 >= d.target;
    final extra = d.earned - d.target;
    return _card([
      Row(
        children: [
          const Text("TODAY", style: TextStyle(color: goldColor, fontWeight: FontWeight.bold, letterSpacing: 1.2, fontSize: 12)),
          if (d.mode == 'L') _chip('Leave', Colors.orange),
          if (d.mode == 'H') _chip('Half day', Colors.orange),
        ],
      ),
      const SizedBox(height: 8),
      Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(_money(d.target), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(width: 8),
          const Padding(padding: EdgeInsets.only(bottom: 4), child: Text('target today', style: TextStyle(color: Colors.grey, fontSize: 12))),
        ],
      ),
      const SizedBox(height: 6),
      Text('Earned so far: ${_money(d.earned)}   (UPI and other income count automatically)', style: const TextStyle(fontSize: 12.5)),
      const SizedBox(height: 6),
      if (d.mode == 'L')
        const Text('Leave day: no target today. Your remaining target is shared over the other days.', style: TextStyle(color: Colors.orange, fontSize: 12.5))
      else if (done)
        Text(extra > 0.5 ? 'Target achieved ✓  (+${_money(extra)} extra, so later days get easier)' : 'Target achieved ✓', style: const TextStyle(color: incomeColor, fontWeight: FontWeight.bold))
      else
        Text('Still to earn today: ${_money(d.target - d.earned)}', style: const TextStyle(color: expenseColor, fontWeight: FontWeight.bold)),
      const SizedBox(height: 10),
      Wrap(
        spacing: 8,
        children: [
          ElevatedButton.icon(onPressed: () => _addEarning(d.date), icon: const Icon(Icons.add, size: 18), label: const Text("Add today's earning")),
          OutlinedButton(onPressed: () => _setMode(p, d.date, d.mode == 'L' ? '' : 'L'), child: Text(d.mode == 'L' ? 'Undo leave' : 'Leave')),
          OutlinedButton(onPressed: () => _setMode(p, d.date, d.mode == 'H' ? '' : 'H'), child: Text(d.mode == 'H' ? 'Undo half day' : 'Half day')),
        ],
      ),
    ]);
  }

  Widget _dayRow(EarnPlan p, DayPlan d) {
    final date = DateTime.parse(d.date);
    Widget status;
    if (d.mode == 'L') {
      status = const Icon(Icons.beach_access_outlined, size: 18, color: Colors.orange);
    } else if (d.isToday) {
      status = Icon(d.achieved ? Icons.check_circle : Icons.radio_button_checked, size: 18, color: d.achieved ? incomeColor : goldColor);
    } else if (d.isPast) {
      status = Icon(d.achieved ? Icons.check_circle : Icons.cancel, size: 18, color: d.achieved ? incomeColor : expenseColor);
    } else {
      status = const Icon(Icons.radio_button_unchecked, size: 18, color: Colors.grey);
    }
    final label = d.mode == 'L'
        ? 'Leave'
        : (d.isPast || d.isToday)
            ? 'Target ${_money(d.target)}  -  Earned ${_money(d.earned)}'
            : 'Target ${_money(d.target)}';
    return InkWell(
      onTap: () => _dayActions(p, d),
      child: Container(
        color: d.isToday ? goldColor.withOpacity(0.08) : null,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        child: Row(
          children: [
            SizedBox(width: 78, child: Text(DateFormat('EEE d MMM').format(date), style: TextStyle(fontSize: 12, fontWeight: d.isToday ? FontWeight.bold : FontWeight.normal))),
            status,
            const SizedBox(width: 8),
            Expanded(child: Text(label, style: const TextStyle(fontSize: 12))),
            if (d.mode == 'H') _chip('Half', Colors.orange),
          ],
        ),
      ),
    );
  }

  Widget _monthTile(EarnPlan p, MonthPlan m, int index) {
    final label = DateFormat('MMMM yyyy').format(DateTime.parse('${m.key}-01'));
    Widget chip;
    if (m.complete) {
      chip = m.achieved ? _chip('Achieved ✓', incomeColor) : _chip('Short ${_money(m.shortBy)}', expenseColor);
    } else if (m.started) {
      chip = _chip('Running', goldColor);
    } else {
      chip = _chip('Upcoming', Colors.grey);
    }
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ExpansionTile(
        initiallyExpanded: m.started && !m.complete,
        tilePadding: const EdgeInsets.symmetric(horizontal: 14),
        title: Row(children: [Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14))), chip]),
        subtitle: Text('Target ${_money(m.target)}   |   Earned ${_money(m.earned)}', style: const TextStyle(fontSize: 12)),
        children: [for (final d in m.days) _dayRow(p, d)],
      ),
    );
  }

  Widget _wishCard(EarnPlan p, PlanView v) {
    return _card([
      Row(
        children: [
          const Expanded(child: Text('Things I want to buy later', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5, color: goldColor))),
          IconButton(onPressed: () => _wishDialog(p), icon: const Icon(Icons.add_circle_outline, color: goldColor)),
        ],
      ),
      const Text('Kept apart from your goal. Adding a wish never changes the monthly or daily targets above.', style: TextStyle(fontSize: 11.5, color: Colors.grey)),
      const SizedBox(height: 8),
      if (p.wishes.isEmpty) const Text('Nothing added yet.', style: TextStyle(fontSize: 12.5)),
      for (final w in p.wishes)
        ListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.shopping_bag_outlined, size: 20),
          title: Text(w.name),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_money(w.amount), style: const TextStyle(fontWeight: FontWeight.bold)),
              IconButton(
                icon: const Icon(Icons.close, size: 18),
                onPressed: () {
                  p.wishes.removeWhere((x) => x.id == w.id);
                  _save(p);
                },
              ),
            ],
          ),
        ),
      if (p.wishes.isNotEmpty) ...[
        const Divider(),
        Text('Your goal: ${_money(p.target)}', style: const TextStyle(fontSize: 13)),
        Text('With these purchases: ${_money(v.totalWithWishes)}  (+${_money(p.wishTotal)})', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Text(
          'To cover them too you would need about ${_money(v.perMonthWithWishes)} a month and ${_money(v.perWorkingDayWithWishes)} per working day, '
          'instead of ${_money(p.target / p.months)} a month and ${_money(v.perWorkingDay)} per working day. '
          'This is only a reminder; if you want, raise your earning to match.',
          style: const TextStyle(fontSize: 12, color: Colors.grey, height: 1.45),
        ),
      ],
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final p = current;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Earning Goal'),
        actions: [
          if (p != null) IconButton(tooltip: 'Edit', icon: const Icon(Icons.edit_outlined), onPressed: () => _planDialog(existing: p)),
          if (p != null)
            IconButton(
              tooltip: 'Delete',
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                final yes = await showDialog<bool>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: Text('Delete "${p.title}"?'),
                    content: const Text('The goal and its wish list are removed. Your income entries stay.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
                      TextButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Delete')),
                    ],
                  ),
                );
                if (yes == true) {
                  setState(() {
                    plans.removeWhere((x) => x.id == p.id);
                    selectedId = plans.isEmpty ? null : plans.last.id;
                  });
                  widget.onDelete(p.id);
                }
              },
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(onPressed: () => _planDialog(), icon: const Icon(Icons.flag), label: const Text('New goal')),
      body: p == null
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(30),
                child: Text(
                  'Set a goal like "earn ₹2,00,000 in 6 months". It is split into months and days, and adjusts every day from what you really earn.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey, height: 1.5),
                ),
              ),
            )
          : _body(p),
    );
  }

  Widget _body(EarnPlan p) {
    final v = buildPlan(p, _earnedByDate(), DateTime.now());
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 90),
      children: [
        if (plans.length > 1)
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final x in plans)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(label: Text(x.title), selected: x.id == p.id, onSelected: (_) => setState(() => selectedId = x.id)),
                  ),
              ],
            ),
          ),
        _card([
          Text(p.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 2),
          Text('${DateFormat('d MMM yyyy').format(p.start)} to ${DateFormat('d MMM yyyy').format(p.end)}  (${p.months} months)', style: const TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 10),
          LinearProgressIndicator(value: v.percent, minHeight: 9, backgroundColor: goldColor.withOpacity(0.15), color: goldColor),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: Text('Earned ${_money(v.earned)}', style: const TextStyle(fontWeight: FontWeight.bold, color: incomeColor))),
              Text('${(v.percent * 100).toStringAsFixed(0)}% of ${_money(p.target)}', style: const TextStyle(fontSize: 12)),
            ],
          ),
          const SizedBox(height: 4),
          Text('Still to earn: ${_money(v.remaining)}', style: const TextStyle(fontSize: 13)),
          if (v.remainingWeight > 0) Text('About ${_money(v.perWorkingDay)} per working day for the ${v.remainingWeight.toStringAsFixed(v.remainingWeight == v.remainingWeight.roundToDouble() ? 0 : 1)} working days left', style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ]),
        _todayCard(p, v),
        const Padding(
          padding: EdgeInsets.fromLTRB(2, 4, 2, 8),
          child: Text('Month by month roadmap (tap a day to add earning, leave or half day)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        ),
        for (var i = 0; i < v.months.length; i++) _monthTile(p, v.months[i], i),
        const SizedBox(height: 8),
        _wishCard(p, v),
      ],
    );
  }
}
