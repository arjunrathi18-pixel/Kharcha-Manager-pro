import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models.dart';
import '../helpers.dart';

// Rent + electricity for the landlord: one slip as a picture, plus the meter photo and the payment
// screenshot, all sent to WhatsApp in one tap.
class RentSlipScreen extends StatefulWidget {
  final Map<String, dynamic> rentInfo;
  final double? lastReading;
  final double ratePerUnit;
  final List<Entry> entries;
  final void Function(Map<String, dynamic>) onSaveRentInfo;
  final void Function({double? lastReading, double? ratePerUnit}) onUpdateElectricitySettings;
  final void Function(Entry) onAddEntry;

  const RentSlipScreen({
    super.key,
    required this.rentInfo,
    required this.lastReading,
    required this.ratePerUnit,
    required this.entries,
    required this.onSaveRentInfo,
    required this.onUpdateElectricitySettings,
    required this.onAddEntry,
  });

  @override
  State<RentSlipScreen> createState() => _RentSlipScreenState();
}

class _Extra {
  final TextEditingController label = TextEditingController();
  final TextEditingController amount = TextEditingController();
  void dispose() {
    label.dispose();
    amount.dispose();
  }
}

class _RentSlipScreenState extends State<RentSlipScreen> {
  final GlobalKey _slipKey = GlobalKey();
  final ImagePicker _picker = ImagePicker();
  DateTime month = DateTime(DateTime.now().year, DateTime.now().month, 1);
  final tenant = TextEditingController();
  final landlord = TextEditingController();
  final address = TextEditingController();
  final rent = TextEditingController();
  final prev = TextEditingController();
  final curr = TextEditingController();
  final rate = TextEditingController();
  final List<_Extra> extras = [];
  File? meterPhoto;
  File? payPhoto;
  bool paid = false;
  DateTime paidOn = DateTime.now();
  bool busy = false;
  String? meterNote;

  @override
  void initState() {
    super.initState();
    final r = widget.rentInfo;
    tenant.text = (r['tenant'] ?? '').toString();
    landlord.text = (r['landlord'] ?? '').toString();
    address.text = (r['address'] ?? '').toString();
    final rentAmount = (r['rent'] as num?)?.toDouble() ?? 0;
    rent.text = rentAmount > 0 ? _n(rentAmount) : '';
    if (widget.lastReading != null) prev.text = _n(widget.lastReading!);
    rate.text = widget.ratePerUnit > 0 ? _n(widget.ratePerUnit) : '';
  }

  @override
  void dispose() {
    for (final c in [tenant, landlord, address, rent, prev, curr, rate]) {
      c.dispose();
    }
    for (final e in extras) {
      e.dispose();
    }
    super.dispose();
  }

  static String _n(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();
  double _d(TextEditingController c) => double.tryParse(c.text.trim()) ?? 0;

  double get units => (_d(curr) - _d(prev)) > 0 ? _d(curr) - _d(prev) : 0;
  double get elecAmount => units * _d(rate);
  double get extrasTotal => extras.fold(0.0, (a, e) => a + (double.tryParse(e.amount.text.trim()) ?? 0));
  double get total => _d(rent) + elecAmount + extrasTotal;
  String get monthName => DateFormat('MMMM yyyy').format(month);

  // an electricity bill already noted for this month, with its meter readings
  Entry? get _recordedElectricity {
    final key = DateFormat('yyyy-MM').format(month);
    for (final e in widget.entries) {
      if (e.section == 'home' && e.category == 'electricity' && e.date.startsWith(key)) return e;
    }
    return null;
  }

  void _useRecorded(Entry e) {
    final m = RegExp(r'([\d.]+)\s*(?:->|→|to)\s*([\d.]+)').firstMatch(e.notes);
    setState(() {
      if (m != null) {
        prev.text = m.group(1)!;
        curr.text = m.group(2)!;
      }
      if (e.rate != null) rate.text = _n(e.rate!);
    });
  }

  Future<void> _pickMonth() async {
    final d = await showDatePicker(context: context, initialDate: month, firstDate: DateTime(2020), lastDate: DateTime(2100), helpText: 'Pick any day of the month');
    if (d != null) setState(() => month = DateTime(d.year, d.month, 1));
  }

  Future<File?> _photo(ImageSource source) async {
    try {
      final x = await _picker.pickImage(source: source, imageQuality: 88, maxWidth: 1800);
      return x == null ? null : File(x.path);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not open the picture: $e')));
      return null;
    }
  }

  Future<ImageSource?> _ask() {
    return showModalBottomSheet<ImageSource>(
      context: context,
      builder: (c) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(leading: const Icon(Icons.photo_camera), title: const Text('Take a photo'), onTap: () => Navigator.pop(c, ImageSource.camera)),
            ListTile(leading: const Icon(Icons.photo_library), title: const Text('Choose from gallery'), onTap: () => Navigator.pop(c, ImageSource.gallery)),
          ],
        ),
      ),
    );
  }

  Future<void> _addMeterPhoto() async {
    final src = await _ask();
    if (src == null) return;
    final f = await _photo(src);
    if (f == null) return;
    setState(() {
      meterPhoto = f;
      meterNote = 'Reading the meter...';
    });
    await _readMeter(f);
  }

  // finds the meter number in the photo: the number that is not below the previous reading and closest to it
  Future<void> _readMeter(File f) async {
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final result = await recognizer.processImage(InputImage.fromFilePath(f.path));
      final found = <double>[];
      for (final block in result.blocks) {
        for (final line in block.lines) {
          for (final m in RegExp(r'\d{3,7}(?:[.,]\d{1,2})?').allMatches(line.text.replaceAll(' ', ''))) {
            final v = double.tryParse(m.group(0)!.replaceAll(',', '.'));
            if (v != null) found.add(v);
          }
        }
      }
      if (found.isEmpty) {
        if (mounted) setState(() => meterNote = 'The number could not be read. Please type the reading.');
        return;
      }
      final p = _d(prev);
      final plausible = found.where((v) => v >= p && v - p <= 5000).toList()..sort((a, b) => (a - p).compareTo(b - p));
      final pick = plausible.isNotEmpty ? plausible.first : (found..sort((a, b) => b.compareTo(a))).first;
      if (mounted) {
        setState(() {
          curr.text = _n(pick);
          meterNote = 'Read ${_n(pick)} from the photo - please check it matches the meter';
        });
      }
    } catch (_) {
      if (mounted) setState(() => meterNote = 'The number could not be read. Please type the reading.');
    } finally {
      await recognizer.close();
    }
  }

  Future<void> _addPayPhoto() async {
    final src = await _ask();
    if (src == null) return;
    final f = await _photo(src);
    if (f != null) setState(() {
      payPhoto = f;
      paid = true;
    });
  }

  String get _caption {
    final b = StringBuffer('Rent and electricity - $monthName\n');
    b.writeln('Rent: ${fmtRs(_d(rent))}');
    b.writeln('Electricity: ${_n(_d(prev))} to ${_n(_d(curr))} = ${_n(units)} units x ₹${_n(_d(rate))} = ${fmtRs(elecAmount)}');
    for (final e in extras) {
      final a = double.tryParse(e.amount.text.trim()) ?? 0;
      if (a > 0) b.writeln('${e.label.text.trim().isEmpty ? 'Other' : e.label.text.trim()}: ${fmtRs(a)}');
    }
    b.writeln('Total: ${fmtRs(total)}');
    b.write(paid ? 'Paid on ${DateFormat('d MMM yyyy').format(paidOn)}' : 'Payment pending');
    return b.toString();
  }

  Future<File> _slipPng() async {
    final boundary = _slipKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 3.0);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    if (data == null) throw Exception('Could not create the image');
    final dir = await getTemporaryDirectory();
    final f = File('${dir.path}/rent_slip_${DateFormat('yyyy_MM').format(month)}.png');
    await f.writeAsBytes(data.buffer.asUint8List());
    return f;
  }

  Map<String, dynamic> _info() => {
        'tenant': tenant.text.trim(),
        'landlord': landlord.text.trim(),
        'address': address.text.trim(),
        'rent': _d(rent),
      };

  Future<void> _share() async {
    if (_d(rent) <= 0 && elecAmount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter the rent or the meter readings first')));
      return;
    }
    setState(() => busy = true);
    try {
      widget.onSaveRentInfo(_info());
      final files = <XFile>[XFile((await _slipPng()).path, mimeType: 'image/png')];
      if (meterPhoto != null) files.add(XFile(meterPhoto!.path, mimeType: 'image/jpeg'));
      if (payPhoto != null) files.add(XFile(payPhoto!.path, mimeType: 'image/jpeg'));
      await Share.shareXFiles(files, text: _caption);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not share: $e')));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  // puts the rent and the electricity bill into the expenses of that month
  void _record() {
    final key = DateFormat('yyyy-MM').format(month);
    final now = DateTime.now();
    final isThisMonth = now.year == month.year && now.month == month.month;
    final day = isThisMonth ? now : DateTime(month.year, month.month + 1, 0);
    final date = DateFormat('yyyy-MM-dd').format(day);
    var added = 0;
    final hasRent = widget.entries.any((e) => e.section == 'home' && e.category == 'rent' && e.date.startsWith(key));
    if (!hasRent && _d(rent) > 0) {
      widget.onAddEntry(Entry(id: uuid.v4(), section: 'home', category: 'rent', date: date, amount: _d(rent), notes: 'Rent for $monthName', createdAt: DateTime.now().millisecondsSinceEpoch));
      added++;
    }
    if (_recordedElectricity == null && elecAmount > 0) {
      widget.onAddEntry(Entry(
        id: uuid.v4(),
        section: 'home',
        category: 'electricity',
        date: date,
        amount: elecAmount,
        quantity: units,
        rate: _d(rate),
        unitLabel: 'Units',
        odometer: null,
        notes: 'Meter: ${_n(_d(prev))} -> ${_n(_d(curr))} (${_n(units)} units)',
        createdAt: DateTime.now().millisecondsSinceEpoch,
      ));
      added++;
    }
    for (final e in extras) {
      final a = double.tryParse(e.amount.text.trim()) ?? 0;
      if (a > 0) {
        widget.onAddEntry(Entry(id: uuid.v4(), section: 'home', category: 'maintenance', date: date, amount: a, customLabel: e.label.text.trim(), notes: 'With the rent for $monthName', createdAt: DateTime.now().millisecondsSinceEpoch));
        added++;
      }
    }
    if (_d(curr) > 0) widget.onUpdateElectricitySettings(lastReading: _d(curr), ratePerUnit: _d(rate) > 0 ? _d(rate) : null);
    widget.onSaveRentInfo(_info());
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(added == 0 ? 'Already recorded for this month' : 'Added $added entr${added == 1 ? 'y' : 'ies'} to your expenses')));
  }

  /* ---------- pieces ---------- */

  Widget _field(TextEditingController c, String label, {String? prefix, bool number = false, String? helper, VoidCallback? onChanged}) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: TextField(
        controller: c,
        keyboardType: number ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
        decoration: InputDecoration(labelText: label, prefixText: prefix, helperText: helper),
        onChanged: (_) => setState(() => onChanged?.call()),
      ),
    );
  }

  Widget _photoBox(String title, File? f, VoidCallback onAdd, VoidCallback onRemove) {
    return Expanded(
      child: Column(
        children: [
          InkWell(
            onTap: onAdd,
            child: Container(
              height: 110,
              decoration: BoxDecoration(border: Border.all(color: goldColor.withOpacity(0.5)), borderRadius: BorderRadius.circular(10)),
              child: f == null
                  ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [const Icon(Icons.add_a_photo_outlined, color: goldColor), const SizedBox(height: 4), Text(title, style: const TextStyle(fontSize: 12), textAlign: TextAlign.center)])
                  : ClipRRect(borderRadius: BorderRadius.circular(9), child: Image.file(f, fit: BoxFit.cover, width: double.infinity, height: 110)),
            ),
          ),
          if (f != null) TextButton(onPressed: onRemove, child: const Text('Remove', style: TextStyle(fontSize: 12))),
        ],
      ),
    );
  }

  Widget _slipRow(String l, String v, {bool bold = false, Color? color}) {
    final style = TextStyle(color: color ?? const Color(0xFF1d2b27), fontSize: 13, fontWeight: bold ? FontWeight.bold : FontWeight.normal);
    return Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: Text(l, style: style)), Text(v, style: style)]));
  }

  // the picture that is shared (always white, so it reads well on any phone)
  Widget _slip() {
    const ink = Color(0xFF1d2b27);
    return RepaintBoundary(
      key: _slipKey,
      child: Container(
        width: 360,
        padding: const EdgeInsets.all(20),
        color: Colors.white,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('RENT & ELECTRICITY SLIP', style: TextStyle(color: Color(0xFF0f4d3a), fontWeight: FontWeight.w800, fontSize: 16, letterSpacing: 0.6)),
            const SizedBox(height: 2),
            Text(monthName, style: const TextStyle(color: Color(0xFFb07d1e), fontWeight: FontWeight.bold, fontSize: 14)),
            const Divider(color: Color(0xFFd9d9d9), height: 18),
            if (landlord.text.trim().isNotEmpty) _slipRow('Landlord', landlord.text.trim()),
            if (tenant.text.trim().isNotEmpty) _slipRow('Tenant', tenant.text.trim()),
            if (address.text.trim().isNotEmpty) _slipRow('Address', address.text.trim()),
            const Divider(color: Color(0xFFd9d9d9), height: 18),
            _slipRow('Rent', fmtRs(_d(rent)), bold: true),
            const SizedBox(height: 6),
            const Text('Electricity', style: TextStyle(color: ink, fontWeight: FontWeight.bold, fontSize: 13)),
            _slipRow('Meter reading', '${_n(_d(prev))}  to  ${_n(_d(curr))}'),
            _slipRow('Units used', _n(units)),
            _slipRow('Rate per unit', '₹${_n(_d(rate))}'),
            _slipRow('Electricity bill', fmtRs(elecAmount), bold: true),
            for (final e in extras)
              if ((double.tryParse(e.amount.text.trim()) ?? 0) > 0) _slipRow(e.label.text.trim().isEmpty ? 'Other charge' : e.label.text.trim(), fmtRs(double.parse(e.amount.text.trim()))),
            const Divider(color: Color(0xFF1d2b27), height: 20),
            _slipRow('TOTAL', fmtRs(total), bold: true, color: const Color(0xFF0f4d3a)),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(color: paid ? const Color(0xFFe3f4ea) : const Color(0xFFfdf0e0), borderRadius: BorderRadius.circular(8)),
              child: Text(
                paid ? 'PAID on ${DateFormat('d MMM yyyy').format(paidOn)}' : 'PAYMENT PENDING',
                textAlign: TextAlign.center,
                style: TextStyle(color: paid ? const Color(0xFF1b7a4a) : const Color(0xFFb06a10), fontWeight: FontWeight.w800, fontSize: 13),
              ),
            ),
            const SizedBox(height: 10),
            const Text('Made with Kharcha Manager', style: TextStyle(color: Color(0xFF8a9792), fontSize: 10)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rec = _recordedElectricity;
    return Scaffold(
      appBar: AppBar(title: const Text('Rent & Electricity Slip')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          OutlinedButton.icon(onPressed: _pickMonth, icon: const Icon(Icons.calendar_month), label: Text('Month: $monthName')),
          Card(
            margin: const EdgeInsets.only(top: 12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Rent', style: TextStyle(fontWeight: FontWeight.bold, color: goldColor)),
                  _field(rent, 'Monthly rent', prefix: '₹ ', number: true),
                  _field(landlord, 'Landlord name'),
                  _field(tenant, 'Your name (tenant)'),
                  _field(address, 'House / flat (optional)'),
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
                  const Text('Electricity (this window)', style: TextStyle(fontWeight: FontWeight.bold, color: goldColor)),
                  if (rec != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Row(
                        children: [
                          Expanded(child: Text('This month\'s bill is already noted: ${fmtRs(rec.amount)}', style: const TextStyle(fontSize: 12, color: Colors.grey))),
                          TextButton(onPressed: () => _useRecorded(rec), child: const Text('Use it')),
                        ],
                      ),
                    ),
                  Row(
                    children: [
                      Expanded(child: _field(prev, 'Previous reading', number: true)),
                      const SizedBox(width: 10),
                      Expanded(child: _field(curr, 'Current reading', number: true)),
                    ],
                  ),
                  _field(rate, 'Rate per unit', prefix: '₹ ', number: true),
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text('${_n(units)} units  =  ${fmtRs(elecAmount)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  if (meterNote != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(meterNote!, style: const TextStyle(fontSize: 12, color: goldColor))),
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
                  const Text('Other charges (maintenance, water...)', style: TextStyle(fontWeight: FontWeight.bold, color: goldColor)),
                  for (var i = 0; i < extras.length; i++)
                    Row(
                      children: [
                        Expanded(flex: 3, child: _field(extras[i].label, 'What')),
                        const SizedBox(width: 8),
                        Expanded(flex: 2, child: _field(extras[i].amount, 'Amount', prefix: '₹ ', number: true)),
                        IconButton(icon: const Icon(Icons.close, size: 18), onPressed: () => setState(() => extras.removeAt(i).dispose())),
                      ],
                    ),
                  TextButton.icon(onPressed: () => setState(() => extras.add(_Extra())), icon: const Icon(Icons.add, size: 18), label: const Text('Add a charge')),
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
                  const Text('Photos to send with the slip', style: TextStyle(fontWeight: FontWeight.bold, color: goldColor)),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _photoBox('Meter photo\n(reading is read from it)', meterPhoto, _addMeterPhoto, () => setState(() => meterPhoto = null)),
                      const SizedBox(width: 10),
                      _photoBox('Payment slip /\nscreenshot', payPhoto, _addPayPhoto, () => setState(() => payPhoto = null)),
                    ],
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: paid,
                    onChanged: (v) => setState(() => paid = v),
                    title: const Text('Payment done', style: TextStyle(fontSize: 13.5)),
                    subtitle: paid
                        ? TextButton(
                            style: TextButton.styleFrom(padding: EdgeInsets.zero, alignment: Alignment.centerLeft),
                            onPressed: () async {
                              final d = await showDatePicker(context: context, initialDate: paidOn, firstDate: DateTime(2020), lastDate: DateTime(2100));
                              if (d != null) setState(() => paidOn = d);
                            },
                            child: Text('Paid on ${DateFormat('d MMM yyyy').format(paidOn)} (tap to change)'),
                          )
                        : null,
                  ),
                ],
              ),
            ),
          ),
          const Padding(padding: EdgeInsets.fromLTRB(2, 8, 2, 8), child: Text('Slip preview', style: TextStyle(fontWeight: FontWeight.bold))),
          Center(child: FittedBox(child: _slip())),
          const SizedBox(height: 16),
          SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed: busy ? null : _share,
              icon: busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.send),
              label: Text(meterPhoto != null || payPhoto != null ? 'Share on WhatsApp (slip + photos)' : 'Share slip on WhatsApp'),
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(onPressed: _record, icon: const Icon(Icons.save_alt), label: const Text('Add rent and bill to my expenses')),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
