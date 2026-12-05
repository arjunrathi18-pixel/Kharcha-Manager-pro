import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models.dart';
import '../helpers.dart';
import '../translations.dart';
import '../auto_track_logic.dart';
import 'tabs.dart';

// Every bank / UPI transaction picked up from SMS - money received and money spent -
// with filters, totals, and a way to correct the category of any of them.
class AutoHistoryScreen extends StatefulWidget {
  final List<Entry> entries;
  final void Function(Entry) onUpdateEntry;
  final void Function(String id) onDeleteEntry;
  final void Function(String key, Map<String, dynamic> rule) onSavePayeeRule;

  const AutoHistoryScreen({
    super.key,
    required this.entries,
    required this.onUpdateEntry,
    required this.onDeleteEntry,
    required this.onSavePayeeRule,
  });

  @override
  State<AutoHistoryScreen> createState() => _AutoHistoryScreenState();
}

class _AutoHistoryScreenState extends State<AutoHistoryScreen> {
  late List<Entry> all;
  String filter = 'all'; // all | in | out
  String month = 'all'; // all | yyyy-MM

  @override
  void initState() {
    super.initState();
    all = widget.entries.where(isAutoEntry).toList();
  }

  String _catText(Entry e) {
    final c = findCat(e.section, e.vehicleType, e.category);
    final custom = (c?.custom ?? false) && e.customLabel.trim().isNotEmpty;
    final name = custom ? e.customLabel.trim() : (c?.label ?? e.category);
    return '${secLabelFor(e.section, 'en')} > $name';
  }

  Future<void> _change(Entry e) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return CategoryPickerSheet(
          onPick: (section, cat, vehicleType) {
            Navigator.pop(sheetContext);
            final payee = payeeOf(e);
            setState(() {
              e.section = section;
              e.category = cat.key;
              e.vehicleType = vehicleType;
              e.customLabel = cat.custom ? (payee.isNotEmpty ? payee : e.customLabel) : '';
              markChecked(e);
            });
            widget.onUpdateEntry(e);
            final key = payeeKey(payee);
            if (key.isNotEmpty) widget.onSavePayeeRule(key, ruleOf(e));
          },
        );
      },
    );
  }

  Future<void> _delete(Entry e) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove this transaction?'),
        content: const Text('It is removed from your expenses and will not be added again.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Remove')),
        ],
      ),
    );
    if (yes == true) {
      setState(() => all.removeWhere((x) => x.id == e.id));
      widget.onDeleteEntry(e.id);
    }
  }

  Widget _chip(String label, String value) {
    return ChoiceChip(
      label: Text(label),
      selected: filter == value,
      onSelected: (_) => setState(() => filter = value),
    );
  }

  @override
  Widget build(BuildContext context) {
    final months = all.map((e) => monthKeyOf(e.date)).toSet().toList()..sort((a, b) => b.compareTo(a));
    final shown = all.where((e) {
      if (month != 'all' && monthKeyOf(e.date) != month) return false;
      final income = e.section == 'income';
      if (filter == 'in' && !income) return false;
      if (filter == 'out' && income) return false;
      return true;
    }).toList()
      ..sort((a, b) {
        final c = b.date.compareTo(a.date);
        return c != 0 ? c : b.createdAt.compareTo(a.createdAt);
      });

    double moneyIn = 0, moneyOut = 0;
    for (final e in shown) {
      if (e.section == 'income') {
        moneyIn += e.amount;
      } else {
        moneyOut += e.amount;
      }
    }

    // group by date
    final byDate = <String, List<Entry>>{};
    for (final e in shown) {
      byDate.putIfAbsent(e.date, () => []).add(e);
    }
    final dates = byDate.keys.toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Transaction History')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
            child: Row(
              children: [
                _chip('All', 'all'),
                const SizedBox(width: 8),
                _chip('Money in', 'in'),
                const SizedBox(width: 8),
                _chip('Money out', 'out'),
                const Spacer(),
                DropdownButton<String>(
                  value: months.contains(month) ? month : 'all',
                  underline: const SizedBox(),
                  items: [
                    const DropdownMenuItem(value: 'all', child: Text('All time')),
                    ...months.map((m) {
                      final d = DateTime.tryParse('$m-01');
                      return DropdownMenuItem(value: m, child: Text(d == null ? m : DateFormat('MMM yyyy').format(d)));
                    }),
                  ],
                  onChanged: (v) => setState(() => month = v ?? 'all'),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
            child: Row(
              children: [
                _total('Received', moneyIn, incomeColor),
                _total('Spent', moneyOut, expenseColor),
                _total('Net', moneyIn - moneyOut, moneyIn - moneyOut >= 0 ? incomeColor : expenseColor),
              ],
            ),
          ),
          const Divider(height: 14),
          Expanded(
            child: shown.isEmpty
                ? const Center(child: Text('No transactions yet.', style: TextStyle(color: Colors.grey)))
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 24),
                    itemCount: dates.length,
                    itemBuilder: (_, i) {
                      final d = DateTime.tryParse(dates[i]);
                      final list = byDate[dates[i]]!;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                            child: Text(
                              d == null ? dates[i] : DateFormat('EEE, d MMM yyyy').format(d),
                              style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w600),
                            ),
                          ),
                          ...list.map(_tile),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _total(String label, double v, Color c) {
    return Expanded(
      child: Column(
        children: [
          Text(fmtRs(v), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: c)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _tile(Entry e) {
    final income = e.section == 'income';
    final color = income ? incomeColor : expenseColor;
    final payee = payeeOf(e);
    final title = payee.isNotEmpty ? payee : (e.customLabel.isNotEmpty ? e.customLabel : e.label());
    final details = e.notes.replaceFirst(RegExp(r'^Auto \((SMS|checked)\): '), '');
    final unchecked = needsReview(e);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: InkWell(
        onTap: () => _change(e),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
          child: Row(
            children: [
              Icon(income ? Icons.south_west : Icons.north_east, color: color, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Flexible(
                          child: Text(_catText(e), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, color: goldColor)),
                        ),
                        if (unchecked)
                          const Padding(
                            padding: EdgeInsets.only(left: 6),
                            child: Icon(Icons.help_outline, size: 13, color: Colors.grey),
                          ),
                      ],
                    ),
                    Text(details, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10.5, color: Colors.grey)),
                  ],
                ),
              ),
              Text('${income ? '+' : '-'}${fmtRs(e.amount)}', style: TextStyle(fontWeight: FontWeight.bold, color: color)),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, size: 18),
                onSelected: (v) {
                  if (v == 'change') _change(e);
                  if (v == 'delete') _delete(e);
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'change', child: Text('Change category')),
                  PopupMenuItem(value: 'delete', child: Text('Remove')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
