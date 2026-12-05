import 'package:intl/intl.dart';
import 'models.dart';
import 'receipt_parser.dart';
import 'sms_service.dart';

// Income categories picked from words in the payer's name / narration.
String _incomeCategoryFor(String text) {
  final t = text.toLowerCase();
  if (t.contains('salary') || RegExp(r'\bsal\b').hasMatch(t)) return 'salary';
  if (t.contains('interest')) return 'interest';
  if (RegExp(r'\brent\b').hasMatch(t)) return 'rent';
  if (t.contains('dividend') || t.contains('mutual fund') || t.contains('mf ')) return 'investment';
  if (t.contains('freelance') || t.contains('invoice')) return 'freelance';
  return 'others';
}

// Lets the app remember "this payee = this category" once you have confirmed it.
String payeeKey(String who) {
  final k = who.toLowerCase().replaceAll('@', '_').replaceAll('.', '_').replaceAll(RegExp(r'[^a-z0-9_]'), '');
  return k.length < 3 ? '' : k;
}

// The payee written into the entry's note ("UPI paid to SWIGGY | ...").
String payeeOf(Entry e) {
  final m = RegExp(r'(?:paid to|received from) (.+?)(?: \||$)').firstMatch(e.notes);
  return m == null ? '' : m.group(1)!.trim();
}

Map<String, dynamic> ruleOf(Entry e) {
  final cat = findCat(e.section, e.vehicleType, e.category);
  return {
    'section': e.section,
    'category': e.category,
    'vehicleType': e.vehicleType,
    'custom': cat?.custom ?? false,
  };
}

// An auto-added entry whose category the user has not confirmed yet.
bool needsReview(Entry e) => e.id.startsWith('sms-') && e.notes.startsWith('Auto (SMS)');

void markChecked(Entry e) {
  if (e.notes.startsWith('Auto (SMS)')) e.notes = e.notes.replaceFirst('Auto (SMS)', 'Auto (checked)');
}

bool isAutoEntry(Entry e) => e.id.startsWith('sms-');

// Turns an SMS transaction into an Entry: money going out becomes an expense in
// the matching category (payee -> category, like the receipt scanner), money
// coming in becomes income. If you already confirmed this payee before, that
// category is used and no question is asked. The id is derived from the SMS, so
// the same SMS is never added twice.
Entry entryFromTxn(AutoTxn t, {Map<String, dynamic>? rules}) {
  final date = DateFormat('yyyy-MM-dd').format(t.when);
  final bank = (t.bank.isEmpty || t.bank == 'your bank') ? 'Bank' : t.bank;
  final acct = t.account.isEmpty ? '' : ' a/c ..${t.account}';
  final ref = t.ref.isEmpty ? '' : ' | Ref ${t.ref}';
  final who = t.counterparty.trim();
  final dirText = t.isCredit ? 'received' : 'paid';
  final payeeText = who.isEmpty ? '' : (t.isCredit ? ' from $who' : ' to $who');

  // 1) a payee you have already confirmed
  final key = payeeKey(who);
  final rule = (key.isEmpty || rules == null) ? null : rules[key];
  if (rule is Map) {
    final sec = (rule['section'] ?? '').toString();
    final cat = (rule['category'] ?? '').toString();
    final veh = rule['vehicleType']?.toString();
    if (sec.isNotEmpty && cat.isNotEmpty) {
      return Entry(
        id: 'sms-${t.id}',
        section: sec,
        category: cat,
        vehicleType: veh,
        date: date,
        amount: t.amount,
        customLabel: rule['custom'] == true ? who : '',
        notes: 'Auto (checked): ${t.mode} $dirText$payeeText | $bank$acct$ref',
        createdAt: t.ts,
      );
    }
  }

  final notes = 'Auto (SMS): ${t.mode} $dirText$payeeText | $bank$acct$ref';

  // 0) the category the phone already worked out (also while the app was closed)
  if (t.section.isNotEmpty && t.category.isNotEmpty) {
    final label = who.isEmpty ? '${t.mode} ${t.isCredit ? 'received' : 'payment'}' : (t.isCredit ? 'From $who' : who);
    return Entry(
      id: 'sms-${t.id}',
      section: t.section,
      category: t.category,
      vehicleType: t.section == 'vehicle' ? (t.vehicleType ?? 'bike') : null,
      date: date,
      amount: t.amount,
      customLabel: t.custom ? label : '',
      notes: '${t.fromRule ? 'Auto (checked)' : 'Auto (SMS)'}: ${t.mode} $dirText$payeeText | $bank$acct$ref',
      createdAt: t.ts,
    );
  }

  if (t.isCredit) {
    final cat = _incomeCategoryFor(who);
    return Entry(
      id: 'sms-${t.id}',
      section: 'income',
      category: cat,
      date: date,
      amount: t.amount,
      customLabel: cat == 'others' ? (who.isEmpty ? '${t.mode} received' : 'From $who') : '',
      notes: notes,
      createdAt: t.ts,
    );
  }

  // 2) expense: try to recognise the shop / service from the payee
  String section = 'personal';
  String category = 'others';
  String? vehicleType;
  var custom = who.isEmpty ? '${t.mode} payment' : who;

  if (who.isNotEmpty) {
    final p = parseReceipt([who]);
    final k = p.categoryKey;
    final sec = p.section;
    if (p.confidence >= 1 && k != null && sec != null) {
      final found = findCat(sec, p.vehicleType, k);
      if (found != null) {
        section = sec;
        category = k;
        vehicleType = p.vehicleType;
        custom = found.custom ? who : '';
      }
    }
  }

  return Entry(
    id: 'sms-${t.id}',
    section: section,
    category: category,
    vehicleType: vehicleType,
    date: date,
    amount: t.amount,
    customLabel: custom,
    notes: notes,
    createdAt: t.ts,
  );
}

// Every category the person can choose from the pop-up, grouped by section.
List<Map<String, dynamic>> exportPickerCategories() {
  final out = <Map<String, dynamic>>[];
  void add(String section, String? vehicleType, String group) {
    for (final c in catsFor(section, vehicleType)) {
      out.add({
        'section': section,
        'vehicleType': vehicleType,
        'key': c.key,
        'label': c.label,
        'group': group,
        'custom': c.custom,
      });
    }
  }

  add('home', null, 'Home');
  add('personal', null, 'Personal');
  add('vehicle', 'bike', 'Vehicle - Bike');
  add('vehicle', 'car', 'Vehicle - Car');
  add('income', null, 'Income');
  return out;
}

// A category change made from the pop-up (app closed): put it on the entry.
void applyAutoEdit(Entry e, AutoEdit ed) {
  final payee = payeeOf(e);
  e.section = ed.section;
  e.category = ed.category;
  e.vehicleType = ed.section == 'vehicle' ? (ed.vehicleType ?? 'bike') : null;
  if (ed.custom) {
    if (payee.isNotEmpty) e.customLabel = ed.section == 'income' ? 'From $payee' : payee;
  } else {
    e.customLabel = '';
  }
  if (ed.checked) markChecked(e);
}
