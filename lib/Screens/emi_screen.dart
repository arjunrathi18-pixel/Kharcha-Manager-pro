import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models.dart';
import '../helpers.dart';
import '../emi.dart';
import '../earn_plan.dart';

// EMI tracker: the loan, the interest, every instalment and a reminder on the EMI date.
class EmiScreen extends StatefulWidget {
  final String section; // where a new EMI is filed: home, personal or vehicle
  final String? vehicleType;
  final List<Emi> emis;
  final void Function(Emi) onSave;
  final void Function(String id) onDelete;
  final void Function(Entry) onAddEntry;
  final void Function(Reminder) onAddReminder;
  final void Function(String id) onDeleteReminder;

  const EmiScreen({
    super.key,
    required this.section,
    required this.vehicleType,
    required this.emis,
    required this.onSave,
    required this.onDelete,
    required this.onAddEntry,
    required this.onAddReminder,
    required this.onDeleteReminder,
  });

  @override
  State<EmiScreen> createState() => _EmiScreenState();
}

class _EmiScreenState extends State<EmiScreen> {
  late List<Emi> emis;

  @override
  void initState() {
    super.initState();
    emis = [...widget.emis];
  }

  String _iso(DateTime d) => DateFormat('yyyy-MM-dd').format(d);
  String _show(DateTime d) => DateFormat('d MMM yyyy').format(d);

  void _save(Emi e) {
    setState(() {
      final i = emis.indexWhere((x) => x.id == e.id);
      if (i == -1) {
        emis.add(e);
      } else {
        emis[i] = e;
      }
    });
    widget.onSave(e);
  }

  // a reminder every month on the EMI day
  void _remind(Emi e, bool on) {
    if (e.reminderId.isNotEmpty) {
      widget.onDeleteReminder(e.reminderId);
      e.reminderId = '';
    }
    final next = e.nextDue;
    if (on && next != null) {
      final rid = 'emi-${e.id}';
      widget.onAddReminder(Reminder(id: rid, title: 'EMI due: ${e.name} ${fmtRs(e.emi)}', dueDate: _iso(next), recurring: true));
      e.reminderId = rid;
    }
  }

  Future<void> _edit({Emi? existing}) async {
    final name = TextEditingController(text: existing?.name ?? '');
    final amount = TextEditingController(text: existing == null ? '' : existing.principal.toStringAsFixed(0));
    final months = TextEditingController(text: existing == null ? '12' : existing.months.toString());
    final rate = TextEditingController(text: existing == null ? '' : existing.rate.toStringAsFixed(2));
    final emiCtrl = TextEditingController(text: existing == null ? '' : existing.emi.toStringAsFixed(2));
    var knowRate = true;
    var first = existing == null ? DateTime.now().add(const Duration(days: 30)) : DateTime.parse(existing.firstDate);
    var remind = existing == null ? true : existing.reminderId.isNotEmpty;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setLocal) {
            final p = double.tryParse(amount.text.trim()) ?? 0;
            final m = int.tryParse(months.text.trim()) ?? 0;
            double? r = knowRate ? double.tryParse(rate.text.trim()) : null;
            double? em = knowRate ? null : double.tryParse(emiCtrl.text.trim());
            String preview = '';
            if (p > 0 && m > 0 && ((knowRate && r != null) || (!knowRate && em != null && em > 0))) {
              final calcRate = knowRate ? r! : emiRate(p, em!, m);
              final calcEmi = knowRate ? emiAmount(p, r!, m) : em!;
              final total = calcEmi * m;
              preview = 'EMI ${fmtRs(calcEmi)} a month\nInterest rate ${calcRate.toStringAsFixed(2)}% a year\nTotal interest ${fmtRs((total - p) > 0 ? total - p : 0)}\nTotal to pay ${fmtRs(total)}';
            }
            return AlertDialog(
              title: Text(existing == null ? 'New EMI' : 'Edit EMI'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(controller: name, textCapitalization: TextCapitalization.words, decoration: const InputDecoration(labelText: 'What is it for (TV, bike, phone...)')),
                    TextField(controller: amount, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Loan amount (base amount)', prefixText: '₹ '), onChanged: (_) => setLocal(() {})),
                    TextField(controller: months, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Number of EMIs (months)'), onChanged: (_) => setLocal(() {})),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(label: const Text('I know the interest rate'), selected: knowRate, onSelected: (_) => setLocal(() => knowRate = true)),
                        ChoiceChip(label: const Text('I know the EMI'), selected: !knowRate, onSelected: (_) => setLocal(() => knowRate = false)),
                      ],
                    ),
                    if (knowRate)
                      TextField(controller: rate, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Interest rate (% a year)'), onChanged: (_) => setLocal(() {}))
                    else
                      TextField(controller: emiCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'EMI you pay each month', prefixText: '₹ '), onChanged: (_) => setLocal(() {})),
                    if (preview.isNotEmpty)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(top: 10),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: goldColor.withOpacity(0.14), borderRadius: BorderRadius.circular(10)),
                        child: Text(preview, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, height: 1.4)),
                      ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final d = await showDatePicker(context: dialogContext, initialDate: first, firstDate: DateTime(2000), lastDate: DateTime(2100));
                        if (d != null) setLocal(() => first = d);
                      },
                      icon: const Icon(Icons.event, size: 18),
                      label: Text('First EMI on ${DateFormat('d MMM yyyy').format(first)}'),
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: remind,
                      onChanged: (v) => setLocal(() => remind = v ?? true),
                      title: const Text('Remind me every month on the EMI date', style: TextStyle(fontSize: 12.5)),
                      controlAffinity: ListTileControlAffinity.leading,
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
    final p = double.tryParse(amount.text.trim()) ?? 0;
    final m = int.tryParse(months.text.trim()) ?? 0;
    final r = knowRate ? (double.tryParse(rate.text.trim()) ?? 0) : null;
    final em = knowRate ? null : double.tryParse(emiCtrl.text.trim());
    if (name.text.trim().isEmpty || p <= 0 || m < 1 || m > 600 || (!knowRate && (em == null || em <= 0))) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill the name, loan amount, months and the rate or EMI')));
      return;
    }
    final built = buildEmi(
      id: existing?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      name: name.text.trim(),
      section: existing?.section ?? widget.section,
      vehicleType: existing?.vehicleType ?? widget.vehicleType,
      principal: p,
      months: m,
      rate: r,
      emi: em,
      firstDate: _iso(first),
    );
    built.paid = existing?.paid ?? 0;
    built.reminderId = existing?.reminderId ?? '';
    _remind(built, remind);
    _save(built);
  }

  void _pay(Emi e) {
    final entry = Entry(
      id: uuid.v4(),
      section: e.section,
      category: 'emi',
      vehicleType: e.section == 'vehicle' ? (e.vehicleType ?? 'bike') : null,
      date: _iso(DateTime.now()),
      amount: e.emi,
      customLabel: e.name,
      notes: 'EMI ${e.paid + 1} of ${e.months}',
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );
    widget.onAddEntry(entry);
    e.paid += 1;
    if (e.finished) {
      if (e.reminderId.isNotEmpty) widget.onDeleteReminder(e.reminderId);
      e.reminderId = '';
    } else if (e.reminderId.isNotEmpty) {
      _remind(e, true);
    }
    _save(e);
  }

  void _schedule(Emi e) {
    final rows = emiSchedule(e);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        maxChildSize: 0.95,
        builder: (_, c) => ListView(
          controller: c,
          padding: const EdgeInsets.all(16),
          children: [
            Text('${e.name} - every EMI', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            Row(
              children: const [
                SizedBox(width: 62, child: Text('EMI', style: TextStyle(fontSize: 11, color: Colors.grey))),
                Expanded(child: Text('Interest', style: TextStyle(fontSize: 11, color: Colors.grey))),
                Expanded(child: Text('Principal', style: TextStyle(fontSize: 11, color: Colors.grey))),
                Expanded(child: Text('Left', style: TextStyle(fontSize: 11, color: Colors.grey))),
              ],
            ),
            for (final r in rows)
              Container(
                color: r.no <= e.paid ? incomeColor.withOpacity(0.10) : null,
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    SizedBox(width: 62, child: Text('${r.no}  ${DateFormat('MMM yy').format(e.dueOf(r.no - 1))}', style: const TextStyle(fontSize: 11))),
                    Expanded(child: Text(fmtRs(r.interest), style: const TextStyle(fontSize: 12))),
                    Expanded(child: Text(fmtRs(r.principalPart), style: const TextStyle(fontSize: 12))),
                    Expanded(child: Text(fmtRs(r.balance), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600))),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _delete(Emi e) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete the EMI "${e.name}"?'),
        content: const Text('Payments already added to your expenses stay.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Delete')),
        ],
      ),
    );
    if (yes == true) {
      if (e.reminderId.isNotEmpty) widget.onDeleteReminder(e.reminderId);
      setState(() => emis.removeWhere((x) => x.id == e.id));
      widget.onDelete(e.id);
    }
  }

  Widget _card(Emi e) {
    final next = e.nextDue;
    final days = next == null ? null : next.difference(DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day)).inDays;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(e.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15))),
                Text('${fmtRs(e.emi)} / month', style: const TextStyle(fontWeight: FontWeight.bold, color: goldColor)),
              ],
            ),
            const SizedBox(height: 4),
            Text('Loan ${fmtRs(e.principal)}  |  ${e.rate.toStringAsFixed(2)}% a year  |  ${e.months} months', style: const TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: e.months == 0 ? 0 : e.paid / e.months, minHeight: 8, backgroundColor: goldColor.withOpacity(0.15), color: incomeColor),
            const SizedBox(height: 6),
            Text('Paid ${e.paid} of ${e.months}  |  ${e.left} left  |  Still to repay ${fmtRs(e.outstanding)}', style: const TextStyle(fontSize: 12.5)),
            Text('Total interest ${fmtRs(e.totalInterest)}  |  Total to pay ${fmtRs(e.totalPayable)}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
            if (next != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  days! < 0 ? 'EMI was due on ${_show(next)} (${-days} days ago)' : (days == 0 ? 'EMI is due today' : 'Next EMI ${_show(next)} (in $days days)'),
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: days < 0 ? expenseColor : (days <= 3 ? Colors.orange : null)),
                ),
              )
            else
              const Padding(padding: EdgeInsets.only(top: 4), child: Text('All EMIs paid ✓', style: TextStyle(color: incomeColor, fontWeight: FontWeight.bold))),
            const SizedBox(height: 6),
            Row(
              children: [
                if (!e.finished) ElevatedButton.icon(onPressed: () => _pay(e), icon: const Icon(Icons.check, size: 18), label: const Text('Pay this EMI')),
                const SizedBox(width: 6),
                TextButton(onPressed: () => _schedule(e), child: const Text('Schedule')),
                const Spacer(),
                IconButton(icon: const Icon(Icons.edit_outlined, size: 20), onPressed: () => _edit(existing: e)),
                IconButton(icon: const Icon(Icons.delete_outline, size: 20), onPressed: () => _delete(e)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final active = emis.where((e) => !e.finished).toList();
    final monthly = active.fold(0.0, (a, e) => a + e.emi);
    final owed = active.fold(0.0, (a, e) => a + e.outstanding);
    return Scaffold(
      appBar: AppBar(title: const Text('EMI')),
      floatingActionButton: FloatingActionButton.extended(onPressed: () => _edit(), icon: const Icon(Icons.add), label: const Text('Add EMI')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 90),
        children: [
          if (emis.isNotEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('EMIs every month', style: TextStyle(fontSize: 11, color: Colors.grey)), Text(fmtRs(monthly), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: expenseColor))])),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Total still to repay', style: TextStyle(fontSize: 11, color: Colors.grey)), Text(fmtRs(owed), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))])),
                  ],
                ),
              ),
            ),
          if (emis.isEmpty)
            const Padding(
              padding: EdgeInsets.all(30),
              child: Text('Add an EMI to see the instalment, the interest you will pay, what is left to repay, and get a reminder every month.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, height: 1.5)),
            ),
          for (final e in emis) _card(e),
        ],
      ),
    );
  }
}
