import 'package:flutter/services.dart';

// A bank / UPI transaction picked up from an SMS by the Android side.
class AutoTxn {
  final String id;
  final int ts; // milliseconds since epoch
  final String direction; // debit | credit
  final double amount;
  final String bank;
  final String account;
  final String counterparty;
  final String mode;
  final String ref;
  final String sender;

  const AutoTxn({
    required this.id,
    required this.ts,
    required this.direction,
    required this.amount,
    required this.bank,
    required this.account,
    required this.counterparty,
    required this.mode,
    required this.ref,
    required this.sender,
  });

  factory AutoTxn.fromMap(Map<dynamic, dynamic> m) {
    return AutoTxn(
      id: (m['id'] ?? '').toString(),
      ts: (m['ts'] as num?)?.toInt() ?? DateTime.now().millisecondsSinceEpoch,
      direction: (m['direction'] ?? 'debit').toString(),
      amount: (m['amount'] as num?)?.toDouble() ?? 0,
      bank: (m['bank'] ?? '').toString(),
      account: (m['account'] ?? '').toString(),
      counterparty: (m['counterparty'] ?? '').toString(),
      mode: (m['mode'] ?? '').toString(),
      ref: (m['ref'] ?? '').toString(),
      sender: (m['sender'] ?? '').toString(),
    );
  }

  bool get isCredit => direction == 'credit';
  DateTime get when => DateTime.fromMillisecondsSinceEpoch(ts);
}

class VoiceInfo {
  final String name;
  final String locale;
  final bool network;
  final int quality;
  const VoiceInfo(this.name, this.locale, this.network, this.quality);
}

class SmsStatus {
  final bool supported;
  final bool granted;
  final bool enabled;
  final bool voice;
  final String lang;
  final String voiceName;
  final double pitch;
  final double rate;
  final int pending;

  const SmsStatus({
    this.supported = false,
    this.granted = false,
    this.enabled = false,
    this.voice = true,
    this.lang = 'hi',
    this.voiceName = '',
    this.pitch = 1.15,
    this.rate = 0.92,
    this.pending = 0,
  });
}

// Talks to the Android code that listens for bank SMS (works on Android only).
class SmsService {
  static const MethodChannel _ch = MethodChannel('kharcha/sms');

  static Future<SmsStatus> status() async {
    try {
      final m = await _ch.invokeMethod<Map<dynamic, dynamic>>('status');
      if (m == null) return const SmsStatus();
      return SmsStatus(
        supported: true,
        granted: m['granted'] == true,
        enabled: m['enabled'] == true,
        voice: m['voice'] != false,
        lang: (m['lang'] ?? 'hi').toString(),
        voiceName: (m['voiceName'] ?? '').toString(),
        pitch: (m['pitch'] as num?)?.toDouble() ?? 1.15,
        rate: (m['rate'] as num?)?.toDouble() ?? 0.92,
        pending: (m['pending'] as num?)?.toInt() ?? 0,
      );
    } catch (_) {
      return const SmsStatus();
    }
  }

  static Future<bool> requestPermission() async {
    try {
      return (await _ch.invokeMethod<bool>('requestPermission')) ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> setConfig({
    bool? enabled,
    bool? voice,
    String? lang,
    String? voiceName,
    double? pitch,
    double? rate,
  }) async {
    final args = <String, dynamic>{};
    if (enabled != null) args['enabled'] = enabled;
    if (voice != null) args['voice'] = voice;
    if (lang != null) args['lang'] = lang;
    if (voiceName != null) args['voiceName'] = voiceName;
    if (pitch != null) args['pitch'] = pitch;
    if (rate != null) args['rate'] = rate;
    try {
      await _ch.invokeMethod<bool>('setConfig', args);
    } catch (_) {}
  }

  static Future<List<AutoTxn>> getPending() async {
    try {
      final list = await _ch.invokeMethod<List<dynamic>>('getPending');
      if (list == null) return [];
      return list.whereType<Map<dynamic, dynamic>>().map(AutoTxn.fromMap).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> ack(List<String> ids) async {
    if (ids.isEmpty) return;
    try {
      await _ch.invokeMethod<bool>('ackPending', {'ids': ids});
    } catch (_) {}
  }

  static Future<int> scanInbox(int days) async {
    try {
      return (await _ch.invokeMethod<int>('scanInbox', {'days': days})) ?? 0;
    } catch (_) {
      return 0;
    }
  }

  static Future<List<VoiceInfo>> listVoices() async {
    try {
      final list = await _ch.invokeMethod<List<dynamic>>('listVoices');
      if (list == null) return [];
      return list.whereType<Map<dynamic, dynamic>>().map((m) {
        return VoiceInfo(
          (m['name'] ?? '').toString(),
          (m['locale'] ?? '').toString(),
          m['network'] == true,
          (m['quality'] as num?)?.toInt() ?? 0,
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  // Speaks a sample sentence with the given voice settings; returns what was said.
  static Future<String> speakSample({
    required String lang,
    required String direction,
    String bank = 'SBI',
    String voiceName = '',
    double? pitch,
    double? rate,
  }) async {
    try {
      final args = <String, dynamic>{'lang': lang, 'direction': direction, 'bank': bank, 'voiceName': voiceName};
      if (pitch != null) args['pitch'] = pitch;
      if (rate != null) args['rate'] = rate;
      return (await _ch.invokeMethod<String>('speakSample', args)) ?? '';
    } catch (_) {
      return '';
    }
  }
}
