import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models.dart';
import '../helpers.dart';
import '../sms_service.dart';
import '../auto_track_logic.dart';
import 'auto_history_screen.dart';

class AutoTrackScreen extends StatefulWidget {
  final List<Entry> entries;
  final Future<int> Function() onImportPending;
  final void Function(String id) onDeleteEntry;
  final VoidCallback onReview;
  final void Function(Entry) onUpdateEntry;
  final void Function(String key, Map<String, dynamic> rule) onSavePayeeRule;

  const AutoTrackScreen({
    super.key,
    required this.entries,
    required this.onImportPending,
    required this.onDeleteEntry,
    required this.onReview,
    required this.onUpdateEntry,
    required this.onSavePayeeRule,
  });

  @override
  State<AutoTrackScreen> createState() => _AutoTrackScreenState();
}

class _AutoTrackScreenState extends State<AutoTrackScreen> with WidgetsBindingObserver {
  SmsStatus status = const SmsStatus();
  List<VoiceInfo> voices = [];
  bool loading = true;
  bool busy = false;
  double pitch = 1.15;
  double rate = 0.92;
  String voiceName = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // coming back from the phone's settings page: re-check the permission
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _load();
  }

  Future<void> _load() async {
    final s = await SmsService.status();
    final v = s.supported ? await SmsService.listVoices() : <VoiceInfo>[];
    if (!mounted) return;
    setState(() {
      status = s;
      voices = v;
      pitch = s.pitch;
      rate = s.rate;
      voiceName = s.voiceName;
      loading = false;
    });
  }

  void _snack(String m) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  Future<void> _grant() async {
    setState(() => busy = true);
    final ok = await SmsService.requestPermission();
    if (ok) await SmsService.setConfig(enabled: true);
    await _load();
    if (!mounted) return;
    setState(() => busy = false);
    if (!ok) {
      _snack('SMS permission was not given. See the note below the button.');
    }
  }

  Future<void> _setEnabled(bool v) async {
    await SmsService.setConfig(enabled: v);
    await _load();
  }

  Future<void> _importPast(int days) async {
    setState(() => busy = true);
    final found = await SmsService.scanInbox(days);
    final added = await widget.onImportPending();
    if (!mounted) return;
    setState(() => busy = false);
    _snack(found == 0 && added == 0
        ? 'No new bank transactions found in the last $days days.'
        : '$added transactions added from the last $days days.');
    _load();
  }

  String _voiceLabel(VoiceInfo v) {
    final tags = <String>[];
    if (v.network) tags.add('online');
    return '${v.name}${tags.isEmpty ? '' : ' (${tags.join(', ')})'}';
  }

  Widget _card({required String title, required IconData icon, required List<Widget> children}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: goldColor),
                const SizedBox(width: 8),
                Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15))),
              ],
            ),
            const SizedBox(height: 10),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _permissionCard() {
    if (!status.supported) {
      return _card(
        title: 'Not included in this version',
        icon: Icons.info_outline,
        children: const [
          Text(
            'This is the LITE version of the app, which does not read SMS so that it installs even with Play Protect on. '
            'To get automatic tracking, install the AUTO version (kharcha-manager-AUTO.apk) from the same download. '
            'Your data is the same in both - just log in with the same account.',
            style: TextStyle(fontSize: 12.5, height: 1.4),
          ),
        ],
      );
    }
    if (!status.granted) {
      return _card(
        title: 'Allow SMS access',
        icon: Icons.sms_outlined,
        children: [
          const Text(
            'Kharcha Manager reads only your bank and UPI messages (like "Rs 500 credited to A/c XX1234") on this phone. '
            'Only the amount, bank and payee are saved to your account - the full SMS is not uploaded.',
            style: TextStyle(fontSize: 12.5, height: 1.4),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: busy ? null : _grant,
              icon: const Icon(Icons.lock_open),
              label: const Text('Allow SMS access'),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'If no permission popup appears (Android 13 and above): open Phone Settings > Apps > Kharcha Manager, tap the three dots at the top right, choose "Allow restricted settings", then come back and try again.',
            style: TextStyle(fontSize: 11.5, color: Colors.grey, height: 1.4),
          ),
        ],
      );
    }
    return _card(
      title: 'Automatic tracking',
      icon: Icons.bolt,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: status.enabled,
          onChanged: _setEnabled,
          title: const Text('Add bank & UPI transactions automatically', style: TextStyle(fontSize: 13.5)),
          subtitle: const Text(
            'Money going out is added as an expense in the matching category, money coming in as income.',
            style: TextStyle(fontSize: 11.5),
          ),
        ),
      ],
    );
  }

  Widget _voiceCard() {
    final lang = status.lang;
    final shown = voices.where((v) => v.locale.toLowerCase().startsWith(lang)).toList();
    final selected = shown.any((v) => v.name == voiceName) ? voiceName : '';

    return _card(
      title: 'Voice announcement',
      icon: Icons.record_voice_over_outlined,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: status.voice,
          onChanged: (v) async {
            await SmsService.setConfig(voice: v);
            _load();
          },
          title: const Text('Speak every transaction aloud', style: TextStyle(fontSize: 13.5)),
          subtitle: const Text('"Aapke SBI khate mein 500 rupaye prapt hue"', style: TextStyle(fontSize: 11.5)),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            ChoiceChip(
              label: const Text('हिंदी'),
              selected: lang == 'hi',
              onSelected: (_) async {
                await SmsService.setConfig(lang: 'hi', voiceName: '');
                voiceName = '';
                _load();
              },
            ),
            const SizedBox(width: 8),
            ChoiceChip(
              label: const Text('English'),
              selected: lang == 'en',
              onSelected: (_) async {
                await SmsService.setConfig(lang: 'en', voiceName: '');
                voiceName = '';
                _load();
              },
            ),
          ],
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          value: selected,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Voice'),
          items: [
            const DropdownMenuItem<String>(value: '', child: Text('Automatic (female voice if the phone has one)')),
            ...shown.map((v) => DropdownMenuItem<String>(value: v.name, child: Text(_voiceLabel(v), overflow: TextOverflow.ellipsis))),
          ],
          onChanged: (v) async {
            setState(() => voiceName = v ?? '');
            await SmsService.setConfig(voiceName: v ?? '');
          },
        ),
        const SizedBox(height: 6),
        Text('Softness (pitch): ${pitch.toStringAsFixed(2)}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
        Slider(
          value: pitch,
          min: 0.8,
          max: 1.5,
          divisions: 14,
          onChanged: (v) => setState(() => pitch = v),
          onChangeEnd: (v) => SmsService.setConfig(pitch: v),
        ),
        Text('Speed: ${rate.toStringAsFixed(2)}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
        Slider(
          value: rate,
          min: 0.6,
          max: 1.3,
          divisions: 14,
          onChanged: (v) => setState(() => rate = v),
          onChangeEnd: (v) => SmsService.setConfig(rate: v),
        ),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => SmsService.speakSample(lang: lang, direction: 'credit', voiceName: voiceName, pitch: pitch, rate: rate),
                icon: const Icon(Icons.south_west, size: 16),
                label: const Text('Hear: money received'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => SmsService.speakSample(lang: lang, direction: 'debit', voiceName: voiceName, pitch: pitch, rate: rate),
                icon: const Icon(Icons.north_east, size: 16),
                label: const Text('Hear: money spent'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        const Text(
          'The voice comes from your phone\'s Google text-to-speech. For the sweetest sound, open Phone Settings > Language > Text-to-speech > Google > install the Hindi and English (India) voices, then pick the one you like above.',
          style: TextStyle(fontSize: 11.5, color: Colors.grey, height: 1.4),
        ),
      ],
    );
  }

  Widget _importCard() {
    return _card(
      title: 'Import past transactions',
      icon: Icons.history,
      children: [
        const Text(
          'Add older bank SMS from your inbox as well (nothing is spoken for these).',
          style: TextStyle(fontSize: 12.5),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          children: [7, 30, 90].map((d) {
            return ActionChip(
              label: Text('Last $d days'),
              onPressed: busy || !status.granted ? null : () => _importPast(d),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _recentCard() {
    final auto = widget.entries.where(isAutoEntry).toList();
    auto.sort((a, b) {
      final c = b.date.compareTo(a.date);
      return c != 0 ? c : b.createdAt.compareTo(a.createdAt);
    });
    final shown = auto.take(15).toList();

    final unchecked = auto.where(needsReview).length;

    return _card(
      title: 'Added automatically (${auto.length})',
      icon: Icons.receipt_long_outlined,
      children: [
        if (unchecked > 0)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: widget.onReview,
                icon: const Icon(Icons.rule, size: 18),
                label: Text('Check category of $unchecked new ${unchecked == 1 ? 'transaction' : 'transactions'}'),
              ),
            ),
          ),
        if (shown.isEmpty)
          const Text('Nothing yet. New bank SMS will appear here.', style: TextStyle(fontSize: 12.5, color: Colors.grey))
        else
          ...shown.map((e) {
            final income = e.section == 'income';
            final d = DateTime.tryParse(e.date);
            return ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: Icon(income ? Icons.south_west : Icons.north_east, color: income ? incomeColor : expenseColor, size: 20),
              title: Text(e.label(), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              subtitle: Text(
                '${d == null ? e.date : DateFormat('d MMM yyyy').format(d)}  •  ${e.notes.replaceFirst(RegExp(r'^Auto \((SMS|checked)\): '), '')}',
                style: const TextStyle(fontSize: 11),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${income ? '+' : '-'}${fmtRs(e.amount)}',
                    style: TextStyle(fontWeight: FontWeight.bold, color: income ? incomeColor : expenseColor),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 18),
                    tooltip: 'Remove',
                    onPressed: () => widget.onDeleteEntry(e.id),
                  ),
                ],
              ),
            );
          }),
        if (auto.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AutoHistoryScreen(
                      entries: widget.entries,
                      onUpdateEntry: widget.onUpdateEntry,
                      onDeleteEntry: widget.onDeleteEntry,
                      onSavePayeeRule: widget.onSavePayeeRule,
                    ),
                  ),
                ),
                icon: const Icon(Icons.history, size: 18),
                label: const Text('View full transaction history'),
              ),
            ),
          ),
        if (shown.isNotEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text(
              'Wrong category? Open the entry from Calendar or Search and edit it. A removed entry is not added again.',
              style: TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Auto Tracking')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(14),
              children: [
                _permissionCard(),
                if (status.supported && status.granted) ...[
                  _voiceCard(),
                  _importCard(),
                ],
                _recentCard(),
                const SizedBox(height: 20),
              ],
            ),
    );
  }
}
