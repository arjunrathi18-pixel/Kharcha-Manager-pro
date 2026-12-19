import '../cat_icon.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models.dart';
import '../helpers.dart';
import '../translations.dart';
import '../price_history.dart';
import 'history_screen.dart';

class EntrySheet extends StatefulWidget {
  final String section;
  final Category category;
  final String? vehicleType;
  final String date;
  final Entry? existing;
  final String lang;
  final Entry? prefill;
  final List<Entry> history;
  final void Function(Entry) onSave;

  const EntrySheet({
    super.key,
    required this.section,
    required this.category,
    this.vehicleType,
    required this.date,
    this.existing,
    this.prefill,
    this.history = const <Entry>[],
    required this.lang,
    required this.onSave,
  });

  @override
  State<EntrySheet> createState() => _EntrySheetState();
}

class _EntrySheetState extends State<EntrySheet> {
  late String date;
  final amountCtrl = TextEditingController();
  final qtyCtrl = TextEditingController(text: '1');
  final rateCtrl = TextEditingController();
  final odoCtrl = TextEditingController();
  final customCtrl = TextEditingController();
  final notesCtrl = TextEditingController();
  String? err;
  bool saving = false;
  String lastEdited = 'qty';
  final List<_PartRow> partRows = [];
  final labourCtrl = TextEditingController();

  static const List<String> _bikeParts = [
    'Engine oil', 'Oil filter', 'Air filter', 'Spark plug', 'Chain set', 'Chain lube', 'Brake pads',
    'Brake shoes', 'Clutch plate', 'Clutch cable', 'Accelerator cable', 'Battery', 'Front tyre', 'Rear tyre',
    'Tube', 'Headlight bulb', 'Indicator bulb', 'Fork oil', 'Carburettor cleaning', 'Mirror', 'Horn',
  ];
  static const List<String> _carParts = [
    'Engine oil', 'Oil filter', 'Air filter', 'Cabin / AC filter', 'Fuel filter', 'Spark plugs', 'Brake pads',
    'Brake fluid', 'Coolant', 'Clutch plate', 'Battery', 'Tyre', 'Wiper blades', 'Headlight bulb',
    'Wheel alignment', 'Wheel balancing', 'Shock absorber', 'Timing belt', 'Gear oil', 'Washer fluid', 'Washing / polish',
  ];

  static String _num(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

  // total = parts + service charge (still editable by hand afterwards)
  void _recalcServiceTotal() {
    var total = double.tryParse(labourCtrl.text) ?? 0;
    for (final r in partRows) {
      total += double.tryParse(r.amt.text) ?? 0;
    }
    setState(() {
      amountCtrl.text = total > 0 ? _num(total) : '';
    });
  }

  @override
  void dispose() {
    for (final r in partRows) {
      r.dispose();
    }
    labourCtrl.dispose();
    super.dispose();
  }

  Widget _servicePartsCard() {
    final suggestions = widget.vehicleType == 'car' ? _carParts : _bikeParts;
    final used = partRows.map((r) => r.name.text.trim().toLowerCase()).toSet();
    final partsSum = partRows.fold<double>(0, (a, r) => a + (double.tryParse(r.amt.text) ?? 0));
    final labour = double.tryParse(labourCtrl.text) ?? 0;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: goldColor.withOpacity(0.45)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.build_circle_outlined, color: goldColor, size: 18),
                SizedBox(width: 8),
                Text('Spare parts & service charge', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'Tap a part to add it and enter its price. The total above fills in by itself.',
              style: TextStyle(fontSize: 11.5, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              children: suggestions.where((x) => !used.contains(x.toLowerCase())).map((x) {
                return ActionChip(
                  label: Text(x, style: const TextStyle(fontSize: 11.5)),
                  visualDensity: VisualDensity.compact,
                  onPressed: () => setState(() => partRows.add(_PartRow(x, ''))),
                );
              }).toList(),
            ),
            ...partRows.asMap().entries.map((en) {
              final i = en.key;
              final r = en.value;
              return Padding(
                key: ObjectKey(r),
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: TextField(
                        controller: r.name,
                        decoration: const InputDecoration(labelText: 'Part', isDense: true),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: r.amt,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Price', prefixText: '₹ ', isDense: true),
                        onChanged: (_) => _recalcServiceTotal(),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () {
                        final removed = partRows.removeAt(i);
                        removed.dispose();
                        _recalcServiceTotal();
                      },
                    ),
                  ],
                ),
              );
            }),
            TextButton.icon(
              onPressed: () => setState(() => partRows.add(_PartRow('', ''))),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add another part'),
            ),
            TextField(
              controller: labourCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Service / labour charge', prefixText: '₹ ', isDense: true),
              onChanged: (_) => _recalcServiceTotal(),
            ),
            if (partsSum > 0 || labour > 0)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  'Parts ₹${_num(partsSum)}  +  Service charge ₹${_num(labour)}  =  ₹${_num(partsSum + labour)}',
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: goldColor),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    final ex = widget.existing;
    date = ex?.date ?? widget.date;
    if (ex != null && widget.section == 'vehicle' && widget.category.key == 'service') {
      for (final p in ex.parts) {
        partRows.add(_PartRow(p.name, _num(p.amount)));
      }
      if (ex.labour != null && ex.labour! > 0) labourCtrl.text = _num(ex.labour!);
    }
    if (ex != null) {
      if (widget.category.qty) {
        qtyCtrl.text = ex.quantity?.toString() ?? '1';
        rateCtrl.text = ex.rate?.toString() ?? '';
      }
      amountCtrl.text = ex.amount.toString();
      odoCtrl.text = ex.odometer?.toString() ?? '';
      notesCtrl.text = ex.notes;
      customCtrl.text = ex.customLabel;
    } else if (widget.prefill != null) {
      // Values detected from a scanned receipt — shown for review, not saved yet.
      final pf = widget.prefill!;
      amountCtrl.text = pf.amount <= 0 ? '' : (pf.amount == pf.amount.roundToDouble() ? pf.amount.toStringAsFixed(0) : pf.amount.toStringAsFixed(2));
      notesCtrl.text = pf.notes;
      customCtrl.text = pf.customLabel;
      if (pf.odometer != null) odoCtrl.text = pf.odometer!.round().toString();
      lastEdited = 'amount';
      if (widget.category.qty && pf.quantity != null && pf.quantity! > 0) {
        qtyCtrl.text = pf.quantity.toString();
        rateCtrl.text = (pf.amount / pf.quantity!).toStringAsFixed(2);
      }
    } else if (widget.category.qty) {
      amountCtrl.text = '';
    }
  }

  void recompute() {
    final qty = double.tryParse(qtyCtrl.text) ?? 0;
    final rate = double.tryParse(rateCtrl.text) ?? 0;
    final amt = double.tryParse(amountCtrl.text) ?? 0;

    if (lastEdited == 'amount') {
      if (qty > 0) {
        rateCtrl.text = (amt / qty).toStringAsFixed(2);
      } else if (rate > 0) {
        qtyCtrl.text = (amt / rate).toStringAsFixed(2);
      }
    } else {
      amountCtrl.text = (qty * rate).toStringAsFixed(2);
    }
  }

  double get computedAmount {
    return double.tryParse(amountCtrl.text) ?? 0;
  }

  // Service entries get an optional odometer field so the next-service reminder
  // knows at which kilometre the service was done.
  bool get isServiceCat => widget.section == 'vehicle' && widget.category.key == 'service';

  List<Entry> get pastEntries {
    if (widget.history.isEmpty) return const <Entry>[];
    if (widget.category.custom && customCtrl.text.trim().isEmpty) return const <Entry>[];
    return historyFor(
      widget.history,
      section: widget.section,
      category: widget.category.key,
      vehicleType: widget.vehicleType,
      customLabel: widget.category.custom ? customCtrl.text : '',
      excludeId: widget.existing?.id,
    );
  }

  Future<void> save() async {
    final amt = computedAmount;
    if (amt <= 0) {
      setState(() => err = 'Please enter a valid amount');
      return;
    }
    if (widget.category.custom && customCtrl.text.trim().isEmpty) {
      setState(() => err = 'Please name this category');
      return;
    }
    if (widget.category.trackOdo && double.tryParse(odoCtrl.text) == null) {
      setState(() => err = 'Please enter the odometer reading (km)');
      return;
    }

    setState(() {
      err = null;
      saving = true;
    });

    final e = Entry(
      id: widget.existing?.id ?? uuid.v4(),
      section: widget.section,
      category: widget.category.key,
      vehicleType: widget.vehicleType,
      date: date,
      amount: amt,
      quantity: widget.category.qty ? double.tryParse(qtyCtrl.text) : null,
      rate: widget.category.qty ? double.tryParse(rateCtrl.text) : null,
      unitLabel: widget.category.unitLabel,
      odometer: (widget.category.trackOdo || isServiceCat) ? double.tryParse(odoCtrl.text) : null,
      notes: notesCtrl.text.trim(),
      customLabel: widget.category.custom ? customCtrl.text.trim() : '',
      createdAt: widget.existing?.createdAt ?? DateTime.now().millisecondsSinceEpoch,
      parts: isServiceCat
          ? partRows
              .where((r) => r.name.text.trim().isNotEmpty && (double.tryParse(r.amt.text) ?? 0) > 0)
              .map((r) => ServicePart(name: r.name.text.trim(), amount: double.parse(r.amt.text)))
              .toList()
          : <ServicePart>[],
      labour: isServiceCat ? double.tryParse(labourCtrl.text) : null,
    );

    await Future.delayed(const Duration(milliseconds: 150));
    widget.onSave(e);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existing != null;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CatIcon(cat: widget.category, size: 26),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      isEditing ? 'Edit: ${widget.category.label}' : widget.category.label,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                ],
              ),
              const SizedBox(height: 8),
              if (widget.category.custom) ...[
                TextField(
                  controller: customCtrl,
                  decoration: InputDecoration(labelText: tr('Category name', widget.lang)),
                  onChanged: (_) => setState(() {}),
                ),
                const Padding(
                  padding: EdgeInsets.only(top: 4, left: 4),
                  child: Text(
                    'This name becomes a permanent tile as soon as you save — you won\'t need to type it again.',
                    style: TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ),
              ],
              const SizedBox(height: 10),
              if (pastEntries.isNotEmpty)
                LastPurchaseCard(
                  title: isServiceCat ? 'Last service' : 'Last purchase',
                  history: pastEntries,
                  onOpenHistory: () {
                    final label = widget.category.custom && customCtrl.text.trim().isNotEmpty
                        ? customCtrl.text.trim()
                        : widget.category.label;
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => HistoryScreen(title: '$label - history', entries: pastEntries)),
                    );
                  },
                ),
              TextField(
                readOnly: true,
                controller: TextEditingController(text: date),
                decoration: InputDecoration(labelText: tr('Date', widget.lang), suffixIcon: const Icon(Icons.calendar_today)),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.parse(date),
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) {
                    setState(() => date = DateFormat('yyyy-MM-dd').format(picked));
                  }
                },
              ),
              const SizedBox(height: 10),
              if (widget.category.qty) ...[
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: qtyCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(labelText: 'Quantity (${widget.category.unitLabel})'),
                        onChanged: (_) => setState(() {
                          lastEdited = 'qty';
                          recompute();
                        }),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: rateCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(labelText: 'Price / ${widget.category.unitLabel}'),
                        onChanged: (_) => setState(() {
                          lastEdited = 'rate';
                          recompute();
                        }),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: tr('Total Amount (editable)', widget.lang), prefixText: '₹ '),
                  onChanged: (_) => setState(() {
                    lastEdited = 'amount';
                    recompute();
                  }),
                ),
              ] else
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: tr('Amount', widget.lang), prefixText: '₹ '),
                  onChanged: (_) => setState(() {}),
                ),
              if (isServiceCat) _servicePartsCard(),
              if (widget.category.trackOdo)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: TextField(
                    controller: odoCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Odometer reading (km) at this fill-up',
                      prefixIcon: Icon(Icons.speed),
                    ),
                  ),
                ),
              if (isServiceCat)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: TextField(
                    controller: odoCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Odometer at this service (km) - optional',
                      helperText: 'Used to remind you when the next service is due',
                      prefixIcon: Icon(Icons.speed),
                    ),
                  ),
                ),
              const SizedBox(height: 10),
              TextField(
                controller: notesCtrl,
                decoration: InputDecoration(labelText: tr('Note (optional)', widget.lang)),
                maxLines: 2,
              ),
              if (err != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(err!, style: const TextStyle(color: expenseColor)),
                ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: saving ? null : save,
                  style: ElevatedButton.styleFrom(backgroundColor: goldColor, foregroundColor: Colors.black87),
                  child: Text(
                    saving
                        ? tr(isEditing ? 'Updating...' : 'Saving...', widget.lang)
                        : tr(isEditing ? 'Update Entry' : 'Save Entry', widget.lang),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PartRow {
  final TextEditingController name;
  final TextEditingController amt;
  _PartRow(String n, String a)
      : name = TextEditingController(text: n),
        amt = TextEditingController(text: a);

  void dispose() {
    name.dispose();
    amt.dispose();
  }
}
