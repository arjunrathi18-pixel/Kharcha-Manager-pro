import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models.dart';
import '../helpers.dart';
import '../loans.dart';

// Udhar: money you gave to people or took from them, with a due date and a reminder.
class LendBorrowScreen extends StatefulWidget {
  final List<Loan> loans;
  final void Function(Loan) onSave;
  final void Function(String id) onDelete;
  final void Function(Reminder) onAddReminder;
  final void Function(String id) onDeleteReminder;

  const LendBorrowScreen({
    super.key,
    required this.loans,
    required this.onSave,
    required this.onDelete,
    required this.onAddReminder,
    required this.onDeleteReminder,
  });

  @override
  State<LendBorrowScreen> createState() => _LendBorrowScreenState();
}

class _LendBorrowScreenState extends State<LendBorrowScreen> {
  late List<Loan> loans;
  String filter = 'open'; // open | gave | took | settled

  @override
  void initState() {
    super.initState();
    loans = [...widget.loans];
  }

  String _iso(DateTime d) => DateFormat('yyyy-MM-dd').format(d);
  String _show(String iso) => DateFormat('d MMM yyyy').format(DateTime.parse(iso));

  void _save(Loan l) {
    setState(() {
      final i = loans.indexWhere((x) => x.id == l.id);
      if (i == -1) {
        loans.add(l);
      } else {
        loans[i] = l;
      }
    });
    widget.onSave(l);
  }

  // a reminder on the due date (replaces an older one for the same udhar)
  void _remind(Loan l) {
    if (l.reminderId.isNotEmpty) {
      widget.onDeleteReminder(l.reminderId);
      l.reminderId = '';
    }
    if (l.due != null && !l.settled) {
      final rid = 'loan-${l.id}';
      final text = l.gave ? 'Get ${fmtRs(l.pending)} back from ${l.person}' : 'Return ${fmtRs(l.pending)} to ${l.person}';
      widget.onAddReminder(Reminder(id: rid, title: text, dueDate: l.due!));
      l.reminderId = rid;
    }
  }

  Future<void> _edit({Loan? existing}) async {
    final person = TextEditingController(text: existing?.person ?? '');
    final amount = TextEditingController(text: existing == null ? '' : existing.amount.toStringAsFixed(existing.amount == existing.amount.roundToDouble() ? 0 : 2));
    final note = TextEditingController(text: existing?.note ?? '');
    var gave = existing?.gave ?? true;
    var date = existing == null ? DateTime.now() : DateTime.parse(existing.date);
    DateTime? due = existing?.due == null ? null : DateTime.parse(existing!.due!);
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setLocal) {
            return AlertDialog(
              title: Text(existing == null ? 'New udhar' : 'Edit udhar'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(label: const Text('I gave'), selected: gave, onSelected: (_) => setLocal(() => gave = true)),
                        ChoiceChip(label: const Text('I took'), selected: !gave, onSelected: (_) => setLocal(() => gave = false)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(controller: person, textCapitalization: TextCapitalization.words, decoration: InputDecoration(labelText: gave ? 'Given to (name)' : 'Taken from (name)')),
                    const SizedBox(height: 8),
                    TextField(controller: amount, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Amount', prefixText: '₹ ')),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final d = await showDatePicker(context: dialogContext, initialDate: date, firstDate: DateTime(2000), lastDate: DateTime(2100));
                        if (d != null) setLocal(() => date = d);
                      },
                      icon: const Icon(Icons.event, size: 18),
                      label: Text('${gave ? 'Given' : 'Taken'} on ${DateFormat('d MMM yyyy').format(date)}'),
                    ),
                    const SizedBox(height: 6),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final d = await showDatePicker(context: dialogContext, initialDate: due ?? date.add(const Duration(days: 30)), firstDate: DateTime(2000), lastDate: DateTime(2100));
                        if (d != null) setLocal(() => due = d);
                      },
                      icon: const Icon(Icons.alarm, size: 18),
                      label: Text(due == null ? 'Return date (reminder)' : 'To be returned on ${DateFormat('d MMM yyyy').format(due!)}'),
                    ),
                    if (due != null)
                      TextButton(onPressed: () => setLocal(() => due = null), child: const Text('No return date')),
                    const SizedBox(height: 4),
                    TextField(controller: note, decoration: const InputDecoration(labelText: 'Note (optional)')),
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
    final a = double.tryParse(amount.text.trim()) ?? 0;
    if (person.text.trim().isEmpty || a <= 0) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter a name and an amount')));
      return;
    }
    final l = existing ?? Loan(id: DateTime.now().microsecondsSinceEpoch.toString(), person: '', amount: 0, gave: true, date: _iso(date));
    l.person = person.text.trim();
    l.amount = a;
    l.gave = gave;
    l.date = _iso(date);
    l.due = due == null ? null : _iso(due!);
    l.note = note.text.trim();
    _remind(l);
    _save(l);
  }

  Future<void> _payment(Loan l) async {
    final ctrl = TextEditingController(text: l.pending.toStringAsFixed(l.pending == l.pending.roundToDouble() ? 0 : 2));
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.gave ? '${l.person} returned' : 'You returned to ${l.person}'),
        content: TextField(controller: ctrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Amount', prefixText: '₹ ')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Save')),
        ],
      ),
    );
    if (ok != true) return;
    final a = double.tryParse(ctrl.text.trim()) ?? 0;
    if (a <= 0) return;
    l.payments.add(LoanPayment(_iso(DateTime.now()), a > l.pending ? l.pending : a));
    _remind(l); // refreshes the reminder amount, or removes it when fully settled
    _save(l);
  }

  Future<void> _delete(Loan l) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete udhar of ${l.person}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Delete')),
        ],
      ),
    );
    if (yes == true) {
      if (l.reminderId.isNotEmpty) widget.onDeleteReminder(l.reminderId);
      setState(() => loans.removeWhere((x) => x.id == l.id));
      widget.onDelete(l.id);
    }
  }

  Widget _chip(String label, String value) => ChoiceChip(label: Text(label), selected: filter == value, onSelected: (_) => setState(() => filter = value));

  Widget _tile(Loan l) {
    final today = DateTime.now();
    String dueText = '';
    Color dueColor = Colors.grey;
    if (l.due != null && !l.settled) {
      final days = DateTime.parse(l.due!).difference(DateTime(today.year, today.month, today.day)).inDays;
      if (days < 0) {
        dueText = 'Overdue by ${-days} day${days == -1 ? '' : 's'}';
        dueColor = expenseColor;
      } else if (days == 0) {
        dueText = 'Due today';
        dueColor = Colors.orange;
      } else {
        dueText = 'Due in $days day${days == 1 ? '' : 's'} (${_show(l.due!)})';
      }
    }
    final color = l.gave ? incomeColor : expenseColor;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(l.gave ? Icons.call_made : Icons.call_received, color: color, size: 20),
                const SizedBox(width: 8),
                Expanded(child: Text(l.person, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15))),
                Text(l.settled ? 'Settled ✓' : fmtRs(l.pending), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: l.settled ? Colors.grey : color)),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${l.gave ? 'Given' : 'Taken'} ${fmtRs(l.amount)} on ${_show(l.date)}${l.paid > 0 ? '   |   Returned ${fmtRs(l.paid)}' : ''}',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            if (dueText.isNotEmpty) Text(dueText, style: TextStyle(fontSize: 12, color: dueColor, fontWeight: FontWeight.w600)),
            if (l.note.isNotEmpty) Text(l.note, style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 6),
            Row(
              children: [
                if (!l.settled) TextButton.icon(onPressed: () => _payment(l), icon: const Icon(Icons.payments_outlined, size: 18), label: Text(l.gave ? 'Got money back' : 'I returned')),
                const Spacer(),
                IconButton(icon: const Icon(Icons.edit_outlined, size: 20), onPressed: () => _edit(existing: l)),
                IconButton(icon: const Icon(Icons.delete_outline, size: 20), onPressed: () => _delete(l)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lent = lentOutstanding(loans);
    final borrowed = borrowedOutstanding(loans);
    final shown = loans.where((l) {
      if (filter == 'settled') return l.settled;
      if (l.settled) return false;
      if (filter == 'gave') return l.gave;
      if (filter == 'took') return !l.gave;
      return true;
    }).toList()
      ..sort((a, b) => (a.due ?? '9999').compareTo(b.due ?? '9999'));
    return Scaffold(
      appBar: AppBar(title: const Text('Udhar')),
      floatingActionButton: FloatingActionButton.extended(onPressed: () => _edit(), icon: const Icon(Icons.add), label: const Text('Add udhar')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 90),
        children: [
          Row(
            children: [
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('You will get', style: TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(fmtRs(lent), style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: incomeColor)),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('You have to give', style: TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(fmtRs(borrowed), style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: expenseColor)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Wrap(spacing: 8, children: [_chip('Open', 'open'), _chip('I gave', 'gave'), _chip('I took', 'took'), _chip('Settled', 'settled')]),
          const SizedBox(height: 10),
          if (shown.isEmpty)
            const Padding(
              padding: EdgeInsets.all(30),
              child: Text('Nothing here. Tap "Add udhar" to note money you gave or took. It is kept apart from your expenses and income, and a reminder is set for the return date.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, height: 1.5)),
            ),
          for (final l in shown) _tile(l),
        ],
      ),
    );
  }
}
