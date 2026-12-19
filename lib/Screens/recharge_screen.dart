import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:intl/intl.dart';
import '../models.dart';
import '../helpers.dart';
import '../recharge_catalog.dart';

// Mobile recharge: record a recharge (the expiry and the next due date come out of the validity by
// themselves), get a reminder, and find the best plan from a list that can be updated online.
class RechargeScreen extends StatefulWidget {
  final String section; // home or personal
  final List<Entry> entries;
  final String? lastDate;
  final void Function(String date) onUpdateLastDate;
  final void Function(Entry) onRecordPayment;
  final void Function(Reminder) onAddReminder;
  final VoidCallback? onOpenHistory;

  const RechargeScreen({
    super.key,
    required this.section,
    required this.entries,
    required this.lastDate,
    required this.onUpdateLastDate,
    required this.onRecordPayment,
    required this.onAddReminder,
    this.onOpenHistory,
  });

  @override
  State<RechargeScreen> createState() => _RechargeScreenState();
}

class _RechargeScreenState extends State<RechargeScreen> {
  static const FlutterSecureStorage _store = FlutterSecureStorage(aOptions: AndroidOptions(encryptedSharedPreferences: true));
  static const List<String> _ops = ['Jio', 'Airtel', 'Vi', 'BSNL', 'Other'];

  DateTime date = DateTime.now();
  final validityCtrl = TextEditingController();
  final priceCtrl = TextEditingController();
  String op = 'Jio';
  bool remind = true;
  String? err;

  // plan finder
  List<RechargePlan> catalog = defaultRechargePlans;
  String catalogNote = 'Sample plans - check them in the operator app';
  String? fOp;
  int? fValidity;
  double? fGb;
  bool fetching = false;

  Entry? _last;

  @override
  void initState() {
    super.initState();
    final mine = widget.entries.where((e) => e.section == widget.section && e.category == 'recharge').toList()..sort((a, b) => b.date.compareTo(a.date));
    _last = mine.isEmpty ? null : mine.first;
    _loadCatalog();
  }

  @override
  void dispose() {
    validityCtrl.dispose();
    priceCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadCatalog() async {
    try {
      final raw = await _store.read(key: 'recharge_catalog_v1');
      if (raw == null) return;
      final j = jsonDecode(raw) as Map<String, dynamic>;
      final plans = (j['plans'] as List).whereType<Map>().map((m) => RechargePlan.fromJson(Map<String, dynamic>.from(m))).toList();
      if (plans.isNotEmpty && mounted) {
        setState(() {
          catalog = plans;
          catalogNote = 'Your plan list${(j['updated'] ?? '').toString().isEmpty ? '' : ' - updated ${j['updated']}'}';
        });
      }
    } catch (_) {}
  }

  Future<void> _saveCatalog(String updated) async {
    try {
      await _store.write(key: 'recharge_catalog_v1', value: jsonEncode({'updated': updated, 'plans': catalog.map((p) => p.toJson()).toList()}));
    } catch (_) {}
  }

  String _iso(DateTime d) => DateFormat('yyyy-MM-dd').format(d);
  String _show(DateTime d) => DateFormat('EEE, d MMM yyyy').format(d);

  int get validity => int.tryParse(validityCtrl.text.trim()) ?? 0;
  double get price => double.tryParse(priceCtrl.text.trim()) ?? 0;
  // "28 days" counted from the day of recharge: valid till that day, recharge again the day after
  DateTime? get validTill => validity > 0 ? date.add(Duration(days: validity - 1)) : null;
  DateTime? get nextDue => validity > 0 ? date.add(Duration(days: validity)) : null;

  Future<void> _pickDate() async {
    final d = await showDatePicker(context: context, initialDate: date, firstDate: DateTime(2020), lastDate: DateTime(2100));
    if (d != null) setState(() => date = d);
  }

  void _save() {
    if (validity <= 0 || price <= 0) {
      setState(() => err = 'Please enter the validity (days) and the price');
      return;
    }
    final prevDate = _last == null ? null : DateTime.tryParse(_last!.date);
    final gap = prevDate == null ? null : date.difference(prevDate).inDays;
    final till = validTill!;
    final entry = Entry(
      id: uuid.v4(),
      section: widget.section,
      category: 'recharge',
      date: _iso(date),
      amount: price,
      quantity: validity.toDouble(),
      unitLabel: 'Din',
      customLabel: op == 'Other' ? '' : op,
      notes: '$op $validity-day plan, ₹${(price / validity).toStringAsFixed(2)}/day, valid till ${_iso(till)}${gap == null ? '' : ' (previous recharge was $gap days ago)'}',
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );
    widget.onRecordPayment(entry);
    widget.onUpdateLastDate(_iso(date));
    if (remind) {
      final remindOn = till.subtract(const Duration(days: 1));
      if (!remindOn.isBefore(DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day))) {
        widget.onAddReminder(Reminder(id: 'recharge-${widget.section}-${_iso(date)}', title: 'Recharge: your $op plan ends on ${DateFormat('d MMM').format(till)}', dueDate: _iso(remindOn)));
      }
    }
    Navigator.pop(context);
  }

  /* ---------- plan finder ---------- */

  Future<void> _fetch() async {
    String url = '';
    try {
      url = await _store.read(key: 'recharge_catalog_url') ?? '';
    } catch (_) {}
    final ctrl = TextEditingController(text: url);
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Update plans from the internet'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Operators do not give an official plan list, so the app reads a plan file (JSON) from a web address you choose, for example a file in your own GitHub repo. Once the address is saved, one tap updates every operator at once.',
              style: TextStyle(fontSize: 12, color: Colors.grey, height: 1.4),
            ),
            const SizedBox(height: 10),
            TextField(controller: ctrl, keyboardType: TextInputType.url, decoration: const InputDecoration(labelText: 'Web address of the plan file')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Update now')),
        ],
      ),
    );
    if (ok != true || ctrl.text.trim().isEmpty) return;
    setState(() => fetching = true);
    try {
      await _store.write(key: 'recharge_catalog_url', value: ctrl.text.trim());
      final r = await fetchPlanCatalog(ctrl.text.trim());
      setState(() {
        catalog = r.plans;
        catalogNote = 'Updated from the internet${r.updated.isEmpty ? '' : ' (${r.updated})'} - ${r.plans.length} plans';
      });
      await _saveCatalog(r.updated);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not update the plans: $e')));
    } finally {
      if (mounted) setState(() => fetching = false);
    }
  }

  Future<void> _addPlan() async {
    final price = TextEditingController();
    final val = TextEditingController();
    final gb = TextEditingController();
    var o = 'Jio';
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          title: const Text('Add a plan to the list'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Wrap(spacing: 6, children: [for (final x in _ops.take(4)) ChoiceChip(label: Text(x), selected: o == x, onSelected: (_) => setLocal(() => o = x))]),
                TextField(controller: price, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Price', prefixText: '₹ ')),
                TextField(controller: val, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Validity (days)')),
                TextField(controller: gb, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Data per day (GB)')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
            ElevatedButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Add')),
          ],
        ),
      ),
    );
    if (ok != true) return;
    final p = double.tryParse(price.text.trim()) ?? 0;
    final v = int.tryParse(val.text.trim()) ?? 0;
    final g = double.tryParse(gb.text.trim()) ?? 0;
    if (p <= 0 || v <= 0) return;
    setState(() {
      catalog = [...catalog, RechargePlan(op: o, price: p, validity: v, gbPerDay: g, totalGb: g * v, data: g > 0 ? '$g GB/day' : '')];
      catalogNote = 'Your plan list (edited)';
    });
    await _saveCatalog(DateFormat('yyyy-MM-dd').format(DateTime.now()));
  }

  Widget _filters() {
    final ops = catalog.map((p) => p.op).toSet().toList();
    final vals = catalog.map((p) => p.validity).toSet().toList()..sort();
    Widget chip(String label, bool on, VoidCallback f) => Padding(padding: const EdgeInsets.only(right: 6), child: ChoiceChip(label: Text(label, style: const TextStyle(fontSize: 12)), selected: on, onSelected: (_) => f()));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [chip('All operators', fOp == null, () => setState(() => fOp = null)), for (final o in ops) chip(o, fOp == o, () => setState(() => fOp = fOp == o ? null : o))])),
        SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [chip('Any validity', fValidity == null, () => setState(() => fValidity = null)), for (final v in vals) chip('$v days', fValidity == v, () => setState(() => fValidity = fValidity == v ? null : v))])),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            chip('Any data', fGb == null, () => setState(() => fGb = null)),
            for (final g in [1.0, 1.5, 2.0, 3.0]) chip('${g}GB/day+', fGb == g, () => setState(() => fGb = fGb == g ? null : g)),
          ]),
        ),
      ],
    );
  }

  Widget _planTile(RechargePlan p, bool best, double cheapestPerGb) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: best ? goldColor.withOpacity(0.14) : null,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: best ? goldColor : Colors.grey.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('${p.op}  ${fmtRs(p.price)}  -  ${p.validity} days', style: const TextStyle(fontWeight: FontWeight.bold))),
              if (best) const Text('⭐ Best value', style: TextStyle(color: goldColor, fontWeight: FontWeight.bold, fontSize: 11)),
            ],
          ),
          const SizedBox(height: 2),
          Text('${p.data.isEmpty ? '-' : p.data}  |  ${p.calls}${p.extras.isEmpty ? '' : '  |  ${p.extras}'}', style: const TextStyle(fontSize: 11.5, color: Colors.grey)),
          const SizedBox(height: 4),
          Row(
            children: [
              Text('₹${p.perDay.toStringAsFixed(2)}/day', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              const SizedBox(width: 12),
              Text('₹${p.perMonth.toStringAsFixed(0)}/month', style: const TextStyle(fontSize: 12)),
              if (p.totalGb > 0) ...[
                const SizedBox(width: 12),
                Text('₹${p.perGb.toStringAsFixed(1)}/GB', style: TextStyle(fontSize: 12, color: p.perGb <= cheapestPerGb + 0.001 ? incomeColor : null)),
              ],
              const Spacer(),
              TextButton(
                style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                onPressed: () => setState(() {
                  op = _ops.contains(p.op) ? p.op : 'Other';
                  validityCtrl.text = p.validity.toString();
                  priceCtrl.text = p.price.toStringAsFixed(0);
                }),
                child: const Text('Use'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ranked = rankPlans(catalog, op: fOp, validity: fValidity, minGbPerDay: fGb);
    var cheapestPerGb = 1e9;
    for (final p in ranked) {
      if (p.totalGb > 0 && p.perGb < cheapestPerGb) cheapestPerGb = p.perGb;
    }
    final last = _last;
    DateTime? lastTill;
    if (last != null && last.quantity != null) {
      lastTill = DateTime.tryParse(last.date)?.add(Duration(days: last.quantity!.toInt() - 1));
    }
    final daysLeft = lastTill == null ? null : lastTill.difference(DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day)).inDays;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.section == 'personal' ? 'Mobile Recharge (Personal)' : 'Mobile Recharge'),
        actions: [if (widget.onOpenHistory != null) IconButton(icon: const Icon(Icons.history), tooltip: 'Past recharges', onPressed: widget.onOpenHistory)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (last != null && lastTill != null)
            Card(
              color: (daysLeft ?? 0) < 0 ? expenseColor.withOpacity(0.15) : ((daysLeft ?? 0) <= 3 ? Colors.orange.withOpacity(0.15) : incomeColor.withOpacity(0.12)),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Current plan', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('${last.customLabel.isEmpty ? 'Recharge' : last.customLabel} ${fmtRs(last.amount)} on ${_show(DateTime.parse(last.date))}', style: const TextStyle(fontSize: 12.5)),
                    Text('Valid till ${_show(lastTill)}', style: const TextStyle(fontWeight: FontWeight.w600)),
                    Text(
                      daysLeft! < 0 ? 'Expired ${-daysLeft} day${daysLeft == -1 ? '' : 's'} ago - recharge now' : (daysLeft == 0 ? 'Ends today' : '$daysLeft day${daysLeft == 1 ? '' : 's'} left'),
                      style: TextStyle(fontWeight: FontWeight.bold, color: daysLeft < 0 ? expenseColor : (daysLeft <= 3 ? Colors.orange : incomeColor)),
                    ),
                  ],
                ),
              ),
            ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Record a recharge', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 8),
                  Wrap(spacing: 6, children: [for (final o in _ops) ChoiceChip(label: Text(o), selected: op == o, onSelected: (_) => setState(() => op = o))]),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(onPressed: _pickDate, icon: const Icon(Icons.calendar_today, size: 18), label: Text('Recharge date: ${_show(date)}')),
                  const SizedBox(height: 10),
                  TextField(controller: validityCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Validity (days)'), onChanged: (_) => setState(() {})),
                  Wrap(spacing: 6, children: [for (final d in [28, 56, 84, 180, 365]) ActionChip(label: Text('$d'), onPressed: () => setState(() => validityCtrl.text = d.toString()))]),
                  const SizedBox(height: 6),
                  TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Price', prefixText: '₹ '), onChanged: (_) => setState(() {})),
                  const SizedBox(height: 12),
                  if (validTill != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: goldColor.withOpacity(0.13), borderRadius: BorderRadius.circular(10)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Valid till ${_show(validTill!)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text('Next recharge on ${_show(nextDue!)}', style: const TextStyle(fontSize: 12.5)),
                          if (price > 0) Text('₹${(price / validity).toStringAsFixed(2)} per day  |  ₹${(price / validity * 30).toStringAsFixed(0)} per month', style: const TextStyle(fontSize: 12.5)),
                          if (_last != null) Text('Previous recharge was ${date.difference(DateTime.parse(_last!.date)).inDays} days ago', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                        ],
                      ),
                    ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: remind,
                    onChanged: (v) => setState(() => remind = v ?? true),
                    title: const Text('Remind me a day before it ends', style: TextStyle(fontSize: 13)),
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                  if (err != null) Text(err!, style: const TextStyle(color: expenseColor)),
                  const SizedBox(height: 6),
                  SizedBox(width: double.infinity, height: 46, child: ElevatedButton(onPressed: _save, child: const Text('Record recharge'))),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Find the best plan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 2),
                  Text(catalogNote, style: const TextStyle(fontSize: 11.5, color: Colors.grey)),
                  const SizedBox(height: 8),
                  _filters(),
                  Row(
                    children: [
                      TextButton.icon(onPressed: fetching ? null : _fetch, icon: fetching ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.cloud_download_outlined, size: 18), label: const Text('Update plans')),
                      TextButton.icon(onPressed: _addPlan, icon: const Icon(Icons.add, size: 18), label: const Text('Add plan')),
                    ],
                  ),
                  if (ranked.isEmpty) const Padding(padding: EdgeInsets.all(8), child: Text('No plan matches these filters.', style: TextStyle(color: Colors.grey))),
                  for (var i = 0; i < ranked.length && i < 10; i++) _planTile(ranked[i], i == 0, cheapestPerGb),
                  if (ranked.length > 10) Padding(padding: const EdgeInsets.only(top: 8), child: Text('${ranked.length - 10} more plans - narrow the filters to see them.', style: const TextStyle(fontSize: 11.5, color: Colors.grey))),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
