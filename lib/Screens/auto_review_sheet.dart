import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models.dart';
import '../helpers.dart';
import '../translations.dart';
import '../auto_track_logic.dart';
import 'tabs.dart';

// Shown after transactions are picked up from SMS: "Is this category right?"
// Confirm it, or change it - and the app remembers the choice for that payee.
class AutoReviewSheet extends StatefulWidget {
  final List<Entry> entries;
  final void Function(Entry updated) onResolved; // saves the entry + remembers the payee
  final VoidCallback onLater;

  const AutoReviewSheet({
    super.key,
    required this.entries,
    required this.onResolved,
    required this.onLater,
  });

  @override
  State<AutoReviewSheet> createState() => _AutoReviewSheetState();
}

class _AutoReviewSheetState extends State<AutoReviewSheet> {
  late List<Entry> items;

  @override
  void initState() {
    super.initState();
    items = [...widget.entries];
  }

  String _catText(Entry e) {
    final c = findCat(e.section, e.vehicleType, e.category);
    final custom = (c?.custom ?? false) && e.customLabel.trim().isNotEmpty;
    final name = custom ? e.customLabel.trim() : (c?.label ?? e.category);
    return '${secLabelFor(e.section, 'en')}  >  $name';
  }

  void _resolve(Entry e) {
    markChecked(e);
    widget.onResolved(e);
    setState(() => items.removeWhere((x) => x.id == e.id));
    if (items.isEmpty && mounted) Navigator.pop(context);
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
            e.section = section;
            e.category = cat.key;
            e.vehicleType = vehicleType;
            e.customLabel = cat.custom ? (payee.isNotEmpty ? payee : e.customLabel) : '';
            _resolve(e);
          },
        );
      },
    );
  }

  Widget _tile(Entry e) {
    final income = e.section == 'income';
    final color = income ? incomeColor : expenseColor;
    final d = DateTime.tryParse(e.date);
    final payee = payeeOf(e);
    final title = payee.isNotEmpty ? payee : (e.customLabel.isNotEmpty ? e.customLabel : e.label());
    final details = e.notes.replaceFirst(RegExp(r'^Auto \((SMS|checked)\): '), '');

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 5),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(income ? Icons.south_west : Icons.north_east, color: color, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      Text(
                        '${d == null ? e.date : DateFormat('d MMM yyyy').format(d)}  •  $details',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                Text('${income ? '+' : '-'}${fmtRs(e.amount)}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: color)),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(color: goldColor.withOpacity(0.14), borderRadius: BorderRadius.circular(10)),
              child: Row(
                children: [
                  const Icon(Icons.folder_outlined, size: 16, color: goldColor),
                  const SizedBox(width: 8),
                  Expanded(child: Text(_catText(e), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600))),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _resolve(e),
                    icon: const Icon(Icons.check, size: 18),
                    label: const Text('Correct'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _change(e),
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('Change'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.8,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (_, controller) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.withOpacity(0.5), borderRadius: BorderRadius.circular(4))),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 4),
                child: Row(
                  children: [
                    const Icon(Icons.bolt, color: goldColor),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        items.length == 1 ? 'New transaction detected' : '${items.length} new transactions detected',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(18, 0, 18, 6),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Please check the category so your income and expenses stay organised. Your choice is remembered for next time.',
                    style: TextStyle(fontSize: 12, color: Colors.grey, height: 1.35),
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  controller: controller,
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
                  children: items.map(_tile).toList(),
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () {
                            widget.onLater();
                            Navigator.pop(context);
                          },
                          child: const Text('Later'),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          onPressed: () {
                            for (final e in [...items]) {
                              markChecked(e);
                              widget.onResolved(e);
                            }
                            Navigator.pop(context);
                          },
                          child: Text(items.length == 1 ? 'Correct' : 'All correct'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
