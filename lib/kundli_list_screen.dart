import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../helpers.dart';
import '../muhurat.dart';
import '../kundli_profile.dart';
import '../kundli_texts_core.dart';
import 'kundli_screen.dart';

// All saved Kundlis, with a button to make a new one.
class KundliListScreen extends StatefulWidget {
  final List<KundliProfile> profiles;
  final String lang;
  final void Function(KundliProfile) onSave;
  final void Function(String id) onDelete;

  const KundliListScreen({
    super.key,
    required this.profiles,
    required this.lang,
    required this.onSave,
    required this.onDelete,
  });

  @override
  State<KundliListScreen> createState() => _KundliListScreenState();
}

class _KundliListScreenState extends State<KundliListScreen> {
  late List<KundliProfile> items;
  late String lang;

  @override
  void initState() {
    super.initState();
    items = [...widget.profiles];
    lang = widget.lang;
  }

  String t(String key) => ui(key, lang);

  void _save(KundliProfile p) {
    setState(() {
      final i = items.indexWhere((x) => x.id == p.id);
      if (i == -1) {
        items.add(p);
      } else {
        items[i] = p;
      }
    });
    widget.onSave(p);
  }

  Future<void> _delete(KundliProfile p) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('${t('delete')}: ${p.name}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(t('cancel'))),
          TextButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(t('delete'))),
        ],
      ),
    );
    if (yes == true) {
      setState(() => items.removeWhere((x) => x.id == p.id));
      widget.onDelete(p.id);
    }
  }

  void _openForm([KundliProfile? existing]) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => KundliFormScreen(existing: existing, lang: lang, onSave: _save)),
    );
  }

  Widget _langButton(String code, String label) {
    final on = lang == code;
    return TextButton(
      onPressed: () => setState(() => lang = code),
      child: Text(label, style: TextStyle(color: on ? goldColor : Colors.grey, fontWeight: on ? FontWeight.bold : FontWeight.normal)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(t('my_kundlis')),
        actions: [_langButton('en', 'EN'), _langButton('hi', 'हिं')],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: Text(t('new_kundli')),
      ),
      body: items.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(30),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.auto_awesome, size: 54, color: goldColor),
                    const SizedBox(height: 14),
                    Text(t('no_kundli'), textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 90),
              itemCount: items.length,
              itemBuilder: (_, i) {
                final p = items[i];
                final d = DateTime(p.year, p.month, p.day, p.hour, p.minute);
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: goldColor.withOpacity(0.25),
                      child: Text(p.name.isEmpty ? '?' : p.name.trim()[0].toUpperCase(), style: const TextStyle(color: goldColor, fontWeight: FontWeight.bold)),
                    ),
                    title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${DateFormat('d MMM yyyy, hh:mm a').format(d)}\n${p.place}', style: const TextStyle(fontSize: 12)),
                    isThreeLine: true,
                    trailing: PopupMenuButton<String>(
                      onSelected: (v) {
                        if (v == 'edit') _openForm(p);
                        if (v == 'delete') _delete(p);
                      },
                      itemBuilder: (_) => [
                        PopupMenuItem(value: 'edit', child: Text(t('edit'))),
                        PopupMenuItem(value: 'delete', child: Text(t('delete'))),
                      ],
                    ),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => KundliScreen(profile: p, lang: lang)),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

// Birth details of one person.
class KundliFormScreen extends StatefulWidget {
  final KundliProfile? existing;
  final String lang;
  final void Function(KundliProfile) onSave;

  const KundliFormScreen({super.key, required this.existing, required this.lang, required this.onSave});

  @override
  State<KundliFormScreen> createState() => _KundliFormScreenState();
}

class _KundliFormScreenState extends State<KundliFormScreen> {
  final nameCtrl = TextEditingController();
  final latCtrl = TextEditingController();
  final lonCtrl = TextEditingController();
  final tzCtrl = TextEditingController(text: '5.5');
  final placeCtrl = TextEditingController();
  String gender = 'M';
  DateTime? date;
  TimeOfDay? time;
  String placeKey = ''; // a city name, '__other__' or ''
  String? error;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      nameCtrl.text = e.name;
      gender = e.gender;
      date = DateTime(e.year, e.month, e.day);
      time = TimeOfDay(hour: e.hour, minute: e.minute);
      tzCtrl.text = e.tzHours.toString();
      final match = kCities.where((c) => c.name == e.place).toList();
      if (match.isNotEmpty) {
        placeKey = match.first.name;
      } else {
        placeKey = '__other__';
        placeCtrl.text = e.place;
        latCtrl.text = e.lat.toString();
        lonCtrl.text = e.lon.toString();
      }
    }
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    latCtrl.dispose();
    lonCtrl.dispose();
    tzCtrl.dispose();
    placeCtrl.dispose();
    super.dispose();
  }

  String t(String key) => ui(key, widget.lang);

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: date ?? DateTime(1995, 1, 1),
      firstDate: DateTime(1901),
      lastDate: DateTime(2099, 12, 31),
    );
    if (d != null) setState(() => date = d);
  }

  Future<void> _pickTime() async {
    final x = await showTimePicker(context: context, initialTime: time ?? const TimeOfDay(hour: 12, minute: 0));
    if (x != null) setState(() => time = x);
  }

  void _save() {
    final name = nameCtrl.text.trim();
    if (name.isEmpty) {
      setState(() => error = t('enter_name'));
      return;
    }
    if (date == null || time == null) {
      setState(() => error = '${t('birth_date')} / ${t('birth_time')}');
      return;
    }
    double lat;
    double lon;
    String place;
    var tz = double.tryParse(tzCtrl.text.trim()) ?? 5.5;
    if (placeKey.isEmpty) {
      setState(() => error = t('enter_place'));
      return;
    } else if (placeKey == '__other__') {
      final la = double.tryParse(latCtrl.text.trim());
      final lo = double.tryParse(lonCtrl.text.trim());
      if (la == null || lo == null || la.abs() > 66 || lo.abs() > 180) {
        setState(() => error = t('enter_place'));
        return;
      }
      lat = la;
      lon = lo;
      place = placeCtrl.text.trim().isEmpty ? '$la, $lo' : placeCtrl.text.trim();
    } else {
      final c = kCities.firstWhere((x) => x.name == placeKey);
      lat = c.lat;
      lon = c.lon;
      place = c.name;
      tz = 5.5;
    }
    final p = KundliProfile(
      id: widget.existing?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      name: name,
      gender: gender,
      year: date!.year,
      month: date!.month,
      day: date!.day,
      hour: time!.hour,
      minute: time!.minute,
      tzHours: tz,
      lat: lat,
      lon: lon,
      place: place,
      createdAt: widget.existing?.createdAt ?? DateTime.now().millisecondsSinceEpoch,
    );
    widget.onSave(p);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final other = placeKey == '__other__';
    return Scaffold(
      appBar: AppBar(title: Text(widget.existing == null ? t('new_kundli') : t('edit'))),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          TextField(
            controller: nameCtrl,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: t('name'), prefixIcon: const Icon(Icons.person_outline)),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(label: Text(t('male')), selected: gender == 'M', onSelected: (_) => setState(() => gender = 'M')),
              ChoiceChip(label: Text(t('female')), selected: gender == 'F', onSelected: (_) => setState(() => gender = 'F')),
              ChoiceChip(label: Text(t('other')), selected: gender == 'O', onSelected: (_) => setState(() => gender = 'O')),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.event),
                  label: Text(date == null ? t('birth_date') : DateFormat('d MMM yyyy').format(date!)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickTime,
                  icon: const Icon(Icons.access_time),
                  label: Text(time == null ? t('birth_time') : time!.format(context)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            value: placeKey.isEmpty ? null : placeKey,
            isExpanded: true,
            decoration: InputDecoration(labelText: t('birth_place'), prefixIcon: const Icon(Icons.place_outlined)),
            items: [
              ...kCities.map((c) => DropdownMenuItem<String>(value: c.name, child: Text(c.name))),
              DropdownMenuItem<String>(value: '__other__', child: Text(t('other_place'))),
            ],
            onChanged: (v) => setState(() => placeKey = v ?? ''),
          ),
          if (other) ...[
            const SizedBox(height: 12),
            TextField(controller: placeCtrl, decoration: InputDecoration(labelText: t('birth_place'))),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: latCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                    decoration: InputDecoration(labelText: t('latitude')),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: lonCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                    decoration: InputDecoration(labelText: t('longitude')),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: tzCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
              decoration: InputDecoration(labelText: t('timezone'), helperText: t('tz_help')),
            ),
          ],
          const SizedBox(height: 14),
          Text(t('accuracy'), style: const TextStyle(fontSize: 11.5, color: Colors.grey, height: 1.4)),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(error!, style: const TextStyle(color: expenseColor)),
            ),
          const SizedBox(height: 18),
          SizedBox(height: 50, child: ElevatedButton(onPressed: _save, child: Text(t('save')))),
        ],
      ),
    );
  }
}
