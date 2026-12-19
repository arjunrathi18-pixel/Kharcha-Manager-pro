import 'package:flutter/material.dart';

/* ============================== CATEGORY MODEL ============================== */

class Category {
  final String key;
  final String label;
  final IconData icon;
  final bool qty;
  final String? unitLabel;
  final bool trackOdo;
  final bool custom;
  final bool generated;

  const Category(
    this.key,
    this.label,
    this.icon, {
    this.qty = false,
    this.unitLabel,
    this.trackOdo = false,
    this.custom = false,
    this.generated = false,
  });
}

const homeCats = [
  Category('milk', 'Milk', Icons.local_drink, qty: true, unitLabel: 'Litre'),
  Category('vegetables', 'Vegetables', Icons.eco),
  Category('fruits', 'Fruits', Icons.apple),
  Category('grocery', 'Grocery', Icons.shopping_cart),
  Category('ration', 'Ration', Icons.inventory_2),
  Category('bakery', 'Bakery', Icons.bakery_dining),
  Category('kitchen', 'Kitchen Items', Icons.kitchen),
  Category('rent', 'Flat Rent', Icons.apartment),
  Category('water', 'Water', Icons.water_drop),
  Category('electricity', 'Electricity', Icons.bolt),
  Category('gas', 'Gas Cylinder', Icons.local_fire_department),
  Category('internet', 'Internet', Icons.wifi),
  Category('dth', 'DTH', Icons.tv),
  Category('recharge', 'Mobile Recharge', Icons.smartphone),
  Category('maintenance', 'House Maintenance', Icons.handyman),
  Category('cleaning', 'Cleaning', Icons.cleaning_services),
  Category('maid', 'Maid Salary', Icons.person),
  Category('medicines', 'Medicines', Icons.medication),
  Category('hospital', 'Hospital', Icons.local_hospital),
  Category('education', 'Education', Icons.school),
  Category('gifts', 'Gifts', Icons.card_giftcard),
  Category('festival', 'Festival', Icons.celebration),
  Category('pets', 'Pets', Icons.pets),
  Category('emi', 'EMI', Icons.payments),
  Category('others', 'Others', Icons.more_horiz, custom: true),
];

const personalCats = [
  Category('recharge', 'Mobile Recharge', Icons.smartphone),
  Category('clothes', 'Clothes', Icons.checkroom),
  Category('shoes', 'Shoes', Icons.hiking),
  Category('mobile', 'Mobile', Icons.phone_android),
  Category('laptop', 'Laptop', Icons.laptop),
  Category('electronics', 'Electronics', Icons.devices_other),
  Category('gym', 'Gym', Icons.fitness_center),
  Category('salon', 'Salon', Icons.content_cut),
  Category('travel', 'Travel', Icons.flight),
  Category('food', 'Food', Icons.restaurant),
  Category('entertainment', 'Entertainment', Icons.movie),
  Category('shopping', 'Shopping', Icons.shopping_bag),
  Category('medicine', 'Medicine', Icons.medication_outlined),
  Category('insurance', 'Insurance', Icons.shield),
  Category('emi', 'EMI', Icons.payments),
  Category('others', 'Others', Icons.more_horiz, custom: true),
];

const bikeCats = [
  Category('petrol', 'Petrol', Icons.local_gas_station, qty: true, unitLabel: 'Litre', trackOdo: true),
  Category('service', 'Service', Icons.build),
  Category('repair', 'Repair', Icons.construction),
  Category('insurance', 'Insurance', Icons.shield),
  Category('pollution', 'Pollution', Icons.air),
  Category('washing', 'Washing', Icons.local_car_wash),
  Category('accessories', 'Accessories', Icons.settings_input_component),
  Category('challan', 'Challan', Icons.receipt_long),
  Category('emi', 'EMI', Icons.payments),
  Category('others', 'Others', Icons.more_horiz, custom: true),
];

const carCats = [
  Category('petrol', 'Petrol', Icons.local_gas_station, qty: true, unitLabel: 'Litre', trackOdo: true),
  Category('diesel', 'Diesel', Icons.local_gas_station, qty: true, unitLabel: 'Litre', trackOdo: true),
  Category('cng', 'CNG', Icons.propane_tank, qty: true, unitLabel: 'Kg', trackOdo: true),
  Category('service', 'Service', Icons.build),
  Category('tyres', 'Tyres', Icons.circle),
  Category('repair', 'Repair', Icons.construction),
  Category('insurance', 'Insurance', Icons.shield),
  Category('washing', 'Washing', Icons.local_car_wash),
  Category('accessories', 'Accessories', Icons.settings_input_component),
  Category('challan', 'Challan', Icons.receipt_long),
  Category('emi', 'EMI', Icons.payments),
  Category('others', 'Others', Icons.more_horiz, custom: true),
];

const incomeCats = [
  Category('salary', 'Salary', Icons.account_balance_wallet),
  Category('business', 'Business', Icons.storefront),
  Category('freelance', 'Freelance', Icons.laptop_mac),
  Category('rent', 'Rent', Icons.home),
  Category('interest', 'Interest', Icons.trending_up),
  Category('investment', 'Investment Return', Icons.show_chart),
  Category('gift', 'Gift', Icons.card_giftcard),
  Category('milksales', 'Milk Sales', Icons.local_drink),
  Category('others', 'Others', Icons.more_horiz, custom: true),
];

const savingsCats = [
  Category('cash', 'Cash', Icons.account_balance_wallet),
  Category('bank', 'Bank', Icons.account_balance),
  Category('fd', 'FD', Icons.account_balance),
  Category('rd', 'RD', Icons.account_balance),
  Category('sip', 'SIP', Icons.trending_up),
  Category('mutualfund', 'Mutual Fund', Icons.trending_up),
  Category('gold', 'Gold', Icons.inventory),
  Category('silver', 'Silver', Icons.inventory),
  Category('stocks', 'Stocks', Icons.show_chart),
  Category('emergency', 'Emergency Fund', Icons.shield),
  Category('goal', 'Goal Savings', Icons.flag),
  Category('others', 'Others', Icons.more_horiz, custom: true),
];

// User-created (permanent) categories — when a name is typed into "Others"
// for the first time, it's saved here and shown as a normal tile from then
// on. Loaded from Firestore at runtime (see KharchaApp._onAuthChanged).
List<Map<String, String>> globalCustomCategories = [];

String customSectionKey(String section, String? vehicleType) {
  if (section == 'vehicle') return 'vehicle_${vehicleType ?? 'bike'}';
  return section;
}

List<Category> customCatsFor(String sectionKey) {
  return globalCustomCategories
      .where((c) => c['sectionKey'] == sectionKey)
      .map((c) => Category(c['key']!, c['label']!, Icons.label, generated: true))
      .toList();
}

const fuelKeys = ['petrol', 'diesel', 'cng'];

List<Category> catsFor(String section, String? vehicleType) {
  List<Category> base;
  switch (section) {
    case 'home':
      base = homeCats;
      break;
    case 'personal':
      base = personalCats;
      break;
    case 'income':
      base = incomeCats;
      break;
    case 'savings':
      base = savingsCats;
      break;
    case 'vehicle':
      base = vehicleType == 'car' ? carCats : bikeCats;
      break;
    default:
      base = [];
  }
  final custom = customCatsFor(customSectionKey(section, vehicleType));
  if (custom.isEmpty) return base;
  final othersIndex = base.indexWhere((c) => c.key == 'others');
  if (othersIndex == -1) return [...base, ...custom];
  return [...base.sublist(0, othersIndex), ...custom, ...base.sublist(othersIndex)];
}

Category? findCat(String section, String? vehicleType, String key) {
  final list = catsFor(section, vehicleType);
  for (final c in list) {
    if (c.key == key) return c;
  }
  return null;
}

bool isExpenseSection(String s) => s == 'home' || s == 'personal' || s == 'vehicle';

/* ============================== DATA MODELS ============================== */

// One spare part bought during a vehicle service.
class ServicePart {
  String name;
  double amount;
  ServicePart({required this.name, required this.amount});

  Map<String, dynamic> toJson() => {'name': name, 'amount': amount};

  factory ServicePart.fromJson(Map<String, dynamic> j) {
    return ServicePart(
      name: (j['name'] ?? '').toString(),
      amount: (j['amount'] as num?)?.toDouble() ?? 0,
    );
  }
}

class Entry {
  String id;
  String section;
  String category;
  String? vehicleType;
  String date;
  double amount;
  double? quantity;
  double? rate;
  String? unitLabel;
  double? odometer;
  String notes;
  String customLabel;
  int createdAt;
  List<ServicePart> parts; // vehicle service: spare parts bought
  double? labour; // vehicle service: service / labour charge

  Entry({
    required this.id,
    required this.section,
    required this.category,
    this.vehicleType,
    required this.date,
    required this.amount,
    this.quantity,
    this.rate,
    this.unitLabel,
    this.odometer,
    this.notes = '',
    this.customLabel = '',
    required this.createdAt,
    List<ServicePart>? parts,
    this.labour,
  }) : parts = parts ?? [];

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'section': section,
      'category': category,
      'vehicleType': vehicleType,
      'date': date,
      'amount': amount,
      'quantity': quantity,
      'rate': rate,
      'unitLabel': unitLabel,
      'odometer': odometer,
      'notes': notes,
      'customLabel': customLabel,
      'createdAt': createdAt,
      'parts': parts.map((p) => p.toJson()).toList(),
      'labour': labour,
    };
  }

  factory Entry.fromJson(Map<String, dynamic> j) {
    return Entry(
      id: j['id'],
      section: j['section'],
      category: j['category'],
      vehicleType: j['vehicleType'],
      date: j['date'],
      amount: (j['amount'] as num).toDouble(),
      quantity: j['quantity'] == null ? null : (j['quantity'] as num).toDouble(),
      rate: j['rate'] == null ? null : (j['rate'] as num).toDouble(),
      unitLabel: j['unitLabel'],
      odometer: j['odometer'] == null ? null : (j['odometer'] as num).toDouble(),
      notes: j['notes'] ?? '',
      customLabel: j['customLabel'] ?? '',
      createdAt: j['createdAt'] ?? 0,
      parts: (j['parts'] as List? ?? []).whereType<Map>().map((m) => ServicePart.fromJson(Map<String, dynamic>.from(m))).toList(),
      labour: j['labour'] == null ? null : (j['labour'] as num).toDouble(),
    );
  }

  double get partsTotal => parts.fold(0.0, (s, p) => s + p.amount);

  String label() {
    final cat = findCat(section, vehicleType, category);
    final base = cat?.label ?? category;
    return customLabel.isNotEmpty ? '$base: $customLabel' : base;
  }
}

class Reminder {
  String id;
  String title;
  String dueDate;
  bool recurring;
  bool done;

  Reminder({
    required this.id,
    required this.title,
    required this.dueDate,
    this.recurring = false,
    this.done = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'dueDate': dueDate,
      'recurring': recurring,
      'done': done,
    };
  }

  factory Reminder.fromJson(Map<String, dynamic> j) {
    return Reminder(
      id: j['id'],
      title: j['title'],
      dueDate: j['dueDate'],
      recurring: j['recurring'] ?? false,
      done: j['done'] ?? false,
    );
  }
}

/* ============================== RECURRING EXPENSE ============================== */
// A fixed monthly expense (Netflix, Gym, EMI, etc.) that auto-logs itself as
// a normal Entry once per month, on or after `dayOfMonth`, without the user
// re-typing it every month. `lastGeneratedMonth` prevents duplicate logging.

class RecurringExpense {
  String id;
  String section;
  String category;
  String? vehicleType;
  double amount;
  int dayOfMonth;
  String notes;
  String customLabel;
  bool active;
  String? lastGeneratedMonth;

  RecurringExpense({
    required this.id,
    required this.section,
    required this.category,
    this.vehicleType,
    required this.amount,
    required this.dayOfMonth,
    this.notes = '',
    this.customLabel = '',
    this.active = true,
    this.lastGeneratedMonth,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'section': section,
      'category': category,
      'vehicleType': vehicleType,
      'amount': amount,
      'dayOfMonth': dayOfMonth,
      'notes': notes,
      'customLabel': customLabel,
      'active': active,
      'lastGeneratedMonth': lastGeneratedMonth,
    };
  }

  factory RecurringExpense.fromJson(Map<String, dynamic> j) {
    return RecurringExpense(
      id: j['id'],
      section: j['section'],
      category: j['category'],
      vehicleType: j['vehicleType'],
      amount: (j['amount'] as num).toDouble(),
      dayOfMonth: (j['dayOfMonth'] as num).toInt(),
      notes: j['notes'] ?? '',
      customLabel: j['customLabel'] ?? '',
      active: j['active'] ?? true,
      lastGeneratedMonth: j['lastGeneratedMonth'],
    );
  }

  String label() {
    final cat = findCat(section, vehicleType, category);
    final base = cat?.label ?? category;
    return customLabel.isNotEmpty ? '$base: $customLabel' : base;
  }
}

/* ============================== MILK CUSTOMER (Vendor mode) ============================== */
// Used only when the signed-in user has switched Milk Mode to "Vendor" in
// Settings — each MilkCustomer is one household the vendor delivers milk to.

class MilkCustomer {
  String id;
  String name;
  String phone;
  double litresPerDay;
  double pricePerLitre;
  Map<String, String> leaves; // date -> note (for a leave OR a partial-quantity day)
  Map<String, double> quantityOverrides; // date -> actual litres that day (0 = full leave)
  String? linkedCustomerUid; // set once the customer's own account is linked for live sync
  String? linkedCustomerName;
  Set<String> offMonths; // months (yyyy-MM) when this customer gets no milk at all

  MilkCustomer({
    required this.id,
    required this.name,
    required this.phone,
    required this.litresPerDay,
    required this.pricePerLitre,
    Map<String, String>? leaves,
    Map<String, double>? quantityOverrides,
    this.linkedCustomerUid,
    this.linkedCustomerName,
    Set<String>? offMonths,
  })  : leaves = leaves ?? {},
        quantityOverrides = quantityOverrides ?? {},
        offMonths = offMonths ?? {};

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'litresPerDay': litresPerDay,
      'pricePerLitre': pricePerLitre,
      'leaves': leaves.entries.map((e) => {'date': e.key, 'reason': e.value}).toList(),
      'quantityOverrides': quantityOverrides.entries.map((e) => {'date': e.key, 'quantity': e.value}).toList(),
      'linkedCustomerUid': linkedCustomerUid,
      'linkedCustomerName': linkedCustomerName,
      'offMonths': offMonths.toList(),
    };
  }

  factory MilkCustomer.fromJson(Map<String, dynamic> j) {
    final leavesRaw = (j['leaves'] as List? ?? []);
    final parsed = <String, String>{};
    for (final item in leavesRaw) {
      if (item is Map) {
        final d = item['date']?.toString();
        if (d != null) parsed[d] = item['reason']?.toString() ?? '';
      }
    }
    final overridesRaw = (j['quantityOverrides'] as List? ?? []);
    final parsedOverrides = <String, double>{};
    for (final item in overridesRaw) {
      if (item is Map) {
        final d = item['date']?.toString();
        final q = item['quantity'];
        if (d != null && q != null) parsedOverrides[d] = (q as num).toDouble();
      }
    }
    return MilkCustomer(
      id: j['id'],
      name: j['name'],
      phone: j['phone'] ?? '',
      litresPerDay: (j['litresPerDay'] as num).toDouble(),
      pricePerLitre: (j['pricePerLitre'] as num).toDouble(),
      leaves: parsed,
      quantityOverrides: parsedOverrides,
      linkedCustomerUid: j['linkedCustomerUid'],
      linkedCustomerName: j['linkedCustomerName'],
      offMonths: (j['offMonths'] as List? ?? []).map((e) => e.toString()).toSet(),
    );
  }
}


/* ============================== SAVINGS GOALS ============================== */
// A target the user is saving towards (new phone, trip, emergency fund...).
// Every deposit is a GoalContribution; if the user chose to also record it
// as a Savings entry, `entryId` links to that Entry so deleting the
// contribution can remove the matching entry too.

class GoalContribution {
  String id;
  String date;
  double amount;
  String note;
  String? entryId;

  GoalContribution({
    required this.id,
    required this.date,
    required this.amount,
    this.note = '',
    this.entryId,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date,
      'amount': amount,
      'note': note,
      'entryId': entryId,
    };
  }

  factory GoalContribution.fromJson(Map<String, dynamic> j) {
    return GoalContribution(
      id: j['id'],
      date: j['date'],
      amount: (j['amount'] as num).toDouble(),
      note: j['note'] ?? '',
      entryId: j['entryId'],
    );
  }
}

class SavingsGoal {
  String id;
  String name;
  double targetAmount;
  String? targetDate;
  String createdDate;
  List<GoalContribution> contributions;

  SavingsGoal({
    required this.id,
    required this.name,
    required this.targetAmount,
    this.targetDate,
    required this.createdDate,
    List<GoalContribution>? contributions,
  }) : contributions = contributions ?? [];

  double get saved => contributions.fold(0.0, (s, c) => s + c.amount);

  double get progress {
    if (targetAmount <= 0) return 0.0;
    final p = saved / targetAmount;
    if (p < 0) return 0.0;
    if (p > 1) return 1.0;
    return p;
  }

  bool get completed => targetAmount > 0 && saved >= targetAmount;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'targetAmount': targetAmount,
      'targetDate': targetDate,
      'createdDate': createdDate,
      'contributions': contributions.map((c) => c.toJson()).toList(),
    };
  }

  factory SavingsGoal.fromJson(Map<String, dynamic> j) {
    final raw = (j['contributions'] as List? ?? []);
    return SavingsGoal(
      id: j['id'],
      name: j['name'],
      targetAmount: (j['targetAmount'] as num).toDouble(),
      targetDate: j['targetDate'],
      createdDate: j['createdDate'] ?? '',
      contributions: raw.map((c) => GoalContribution.fromJson(Map<String, dynamic>.from(c))).toList(),
    );
  }
}


/* ============================== PLANNER NOTEPAD ============================== */
// An upcoming expense the user wants to remember — e.g. "Sweets" for Diwali.
// `reminderId` links to the Reminder that was created for it (if any) so that
// editing, completing or deleting the plan also cleans up the notification.

class PlanItem {
  String id;
  String title;
  double amount;
  String date; // yyyy-MM-dd
  String occasionCode; // festival code from the panchang catalog, '' if none
  String occasionName; // display name of the occasion, '' if none
  String note;
  bool done;
  String? reminderId;
  int? remindDaysBefore;

  PlanItem({
    required this.id,
    required this.title,
    this.amount = 0,
    required this.date,
    this.occasionCode = '',
    this.occasionName = '',
    this.note = '',
    this.done = false,
    this.reminderId,
    this.remindDaysBefore,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'date': date,
      'occasionCode': occasionCode,
      'occasionName': occasionName,
      'note': note,
      'done': done,
      'reminderId': reminderId,
      'remindDaysBefore': remindDaysBefore,
    };
  }

  factory PlanItem.fromJson(Map<String, dynamic> j) {
    return PlanItem(
      id: j['id'],
      title: j['title'] ?? '',
      amount: (j['amount'] as num?)?.toDouble() ?? 0,
      date: j['date'] ?? '',
      occasionCode: j['occasionCode'] ?? '',
      occasionName: j['occasionName'] ?? '',
      note: j['note'] ?? '',
      done: j['done'] ?? false,
      reminderId: j['reminderId'],
      remindDaysBefore: (j['remindDaysBefore'] as num?)?.toInt(),
    );
  }
}


/* ============================== PLANNER PREFERENCES ============================== */

// Festivals that get an automatic "plan your expenses" reminder by default.
const List<String> kDefaultNudgeCodes = [
  'diwali', 'dhanteras', 'holi', 'raksha_bandhan', 'karwa_chauth', 'dussehra', 'navratri_start',
  'ganesh_chaturthi', 'janmashtami', 'makar_sankranti', 'bhai_dooj', 'mahashivaratri', 'ram_navami',
  'eid_ul_fitr', 'christmas',
];

class PlannerPrefs {
  String cityKey;
  bool nudgesOn;
  int nudgeLeadDays;
  List<String> nudgeCodes;

  PlannerPrefs({
    this.cityKey = 'delhi',
    this.nudgesOn = true,
    this.nudgeLeadDays = 15,
    List<String>? nudgeCodes,
  }) : nudgeCodes = nudgeCodes ?? List<String>.from(kDefaultNudgeCodes);

  Map<String, dynamic> toJson() {
    return {
      'cityKey': cityKey,
      'nudgesOn': nudgesOn,
      'nudgeLeadDays': nudgeLeadDays,
      'nudgeCodes': nudgeCodes,
    };
  }

  factory PlannerPrefs.fromJson(Map<String, dynamic> j) {
    final codes = j['nudgeCodes'];
    return PlannerPrefs(
      cityKey: j['cityKey'] ?? 'delhi',
      nudgesOn: j['nudgesOn'] ?? true,
      nudgeLeadDays: (j['nudgeLeadDays'] as num?)?.toInt() ?? 15,
      nudgeCodes: codes is List ? codes.map((e) => e.toString()).toList() : null,
    );
  }
}

/* ============================== HINDU BIRTHDAYS / SHRADDH ============================== */
// A date that repeats every year by TITHI (not by the Gregorian date):
// a Hindu birthday, a wedding anniversary, a shraddh / punya tithi, etc.

class TithiEvent {
  String id;
  String name;
  String kind; // birthday | anniversary | shraddh | other
  int monthIdx; // amanta month, 0 = Chaitra ... 11 = Phalguna
  int tithi; // 1..30 (1-15 Shukla, 16-30 Krishna)
  String note;
  int remindDaysBefore;
  String sourceDate; // Gregorian date it was worked out from, '' if entered manually

  TithiEvent({
    required this.id,
    required this.name,
    this.kind = 'birthday',
    required this.monthIdx,
    required this.tithi,
    this.note = '',
    this.remindDaysBefore = 1,
    this.sourceDate = '',
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'kind': kind,
      'monthIdx': monthIdx,
      'tithi': tithi,
      'note': note,
      'remindDaysBefore': remindDaysBefore,
      'sourceDate': sourceDate,
    };
  }

  factory TithiEvent.fromJson(Map<String, dynamic> j) {
    return TithiEvent(
      id: j['id'],
      name: j['name'] ?? '',
      kind: j['kind'] ?? 'birthday',
      monthIdx: (j['monthIdx'] as num?)?.toInt() ?? 0,
      tithi: (j['tithi'] as num?)?.toInt() ?? 1,
      note: j['note'] ?? '',
      remindDaysBefore: (j['remindDaysBefore'] as num?)?.toInt() ?? 1,
      sourceDate: j['sourceDate'] ?? '',
    );
  }
}

/* ============================== VEHICLE SERVICE REMINDER ============================== */
// One per vehicle type ('bike' / 'car'). The next service is due after
// [intervalKm] kilometres OR [intervalMonths] months from the last service,
// whichever comes first.

class ServiceSettings {
  int intervalKm;
  int intervalMonths;
  int warnKm;
  int warnDays;
  bool remind;
  double? lastServiceKm; // manual starting point (before any service entry exists)
  String? lastServiceDate;
  double? currentKmManual; // optional manual odometer reading
  String? currentKmManualDate;

  ServiceSettings({
    this.intervalKm = 6000,
    this.intervalMonths = 6,
    this.warnKm = 500,
    this.warnDays = 15,
    this.remind = true,
    this.lastServiceKm,
    this.lastServiceDate,
    this.currentKmManual,
    this.currentKmManualDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'intervalKm': intervalKm,
      'intervalMonths': intervalMonths,
      'warnKm': warnKm,
      'warnDays': warnDays,
      'remind': remind,
      'lastServiceKm': lastServiceKm,
      'lastServiceDate': lastServiceDate,
      'currentKmManual': currentKmManual,
      'currentKmManualDate': currentKmManualDate,
    };
  }

  factory ServiceSettings.fromJson(Map<String, dynamic> j) {
    return ServiceSettings(
      intervalKm: (j['intervalKm'] as num?)?.toInt() ?? 6000,
      intervalMonths: (j['intervalMonths'] as num?)?.toInt() ?? 6,
      warnKm: (j['warnKm'] as num?)?.toInt() ?? 500,
      warnDays: (j['warnDays'] as num?)?.toInt() ?? 15,
      remind: j['remind'] ?? true,
      lastServiceKm: (j['lastServiceKm'] as num?)?.toDouble(),
      lastServiceDate: j['lastServiceDate'],
      currentKmManual: (j['currentKmManual'] as num?)?.toDouble(),
      currentKmManualDate: j['currentKmManualDate'],
    );
  }
}
