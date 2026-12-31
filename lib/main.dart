import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'models.dart';
import 'helpers.dart';
import 'notification_service.dart';
import 'notify_plan.dart';
import 'translations.dart';
import 'sms_service.dart';
import 'kundli_profile.dart';
import 'earn_plan.dart';
import 'loans.dart';
import 'emi.dart';
import 'receipt_parser.dart';
import 'auto_track_logic.dart';
import 'screens/auth_screen.dart';
import 'screens/lock_screen.dart';
import 'screens/home_shell.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  ErrorWidget.builder = (FlutterErrorDetails details) {
    return Material(
      color: Colors.black,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: SelectableText(
            'UI Error:\n\n${details.exceptionAsString()}\n\n${details.stack}',
            style: const TextStyle(color: Colors.red, fontSize: 12, fontFamily: 'monospace'),
          ),
        ),
      ),
    );
  };

  runZonedGuarded(() async {
    try {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
      runApp(const KharchaApp());
    } catch (e, st) {
      runApp(StartupErrorApp(error: e.toString(), stack: st.toString()));
    }
  }, (error, stack) {
    runApp(StartupErrorApp(error: error.toString(), stack: stack.toString()));
  });
}

class StartupErrorApp extends StatelessWidget {
  final String error;
  final String stack;
  const StartupErrorApp({super.key, required this.error, required this.stack});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(title: const Text('Startup Error'), backgroundColor: Colors.red[900]),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: SelectableText(
            'An error occurred while starting the app:\n\n$error\n\n$stack',
            style: const TextStyle(color: Colors.white, fontSize: 12, fontFamily: 'monospace'),
          ),
        ),
      ),
    );
  }
}

/* ============================== APP ROOT ============================== */

class KharchaApp extends StatefulWidget {
  const KharchaApp({super.key});

  @override
  State<KharchaApp> createState() => _KharchaAppState();
}

class _KharchaAppState extends State<KharchaApp> with WidgetsBindingObserver {
  bool dark = true;
  String language = 'en';
  List<Entry> entries = [];
  List<Reminder> reminders = [];
  Map<String, double> budgets = {'home': 0, 'personal': 0, 'vehicle': 0};
  Map<String, String> milkLeaves = {};
  Map<String, double> milkQuantityOverrides = {};
  double milkLitresPerDay = 1.0;
  double milkPricePerLitre = 60.0;
  String? milkmanPhone;
  String milkMode = 'customer';
  String? myMilkLinkCode;
  List<RecurringExpense> recurringExpenses = [];
  List<MilkCustomer> milkCustomers = [];
  List<SavingsGoal> savingsGoals = [];
  List<PlanItem> planItems = [];
  PlannerPrefs plannerPrefs = PlannerPrefs();
  String profileName = '';
  Set<String> milkOffMonths = {};
  bool milkHomeUse = false; // milk vendor: also count the milk used in his own home
  double openingBalance = 0; // money held on the day he began using the app
  List<EarnPlan> earnPlans = [];
  List<Loan> loans = [];
  List<Emi> emis = [];
  Map<String, dynamic> rentInfo = {};
  String? profilePhoto;
  Map<String, dynamic> payeeRules = {};
  List<TithiEvent> tithiEvents = [];
  List<KundliProfile> kundlis = [];
  Map<String, ServiceSettings> serviceSettings = {'bike': ServiceSettings(), 'car': ServiceSettings()};
  double? electricityLastReading;
  double electricityRatePerUnit = 8.0;
  String? gasLastCylinderDate;
  double gasCylinderKg = 14.2;
  Map<String, String> waterPresentDays = {};
  double waterRatePerDay = 20.0;
  Map<String, String> rechargePresentDays = {};
  double rechargeRatePerDay = 10.0;
  String? rechargeLastDate;
  List<Map<String, String>> customCategories = [];
  String? pin;
  bool locked = false;
  bool appLockOn = false; // ask for the PIN / fingerprint whenever the app is opened
  bool bioUnlock = true; // allow the fingerprint on the lock screen
  bool _startupLockDone = false;
  bool docLoaded = false;
  String? docLoadError;
  bool docLoadTimedOut = false;
  Timer? _docLoadTimeoutTimer;

  StreamSubscription<User?>? authSub;
  StreamSubscription<DocumentSnapshot>? docSub;
  String? currentUid;
  String? currentUserName;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // while the app is open, pick up a bank SMS that arrives right now (the Android side stores it first)
    _autoTimer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (_foreground) importAutoTxns();
    });
    NotificationService.init();
    authSub = FirebaseAuth.instance.authStateChanges().listen(_onAuthChanged);
  }

  void _onAuthChanged(User? user) {
    docSub?.cancel();
    docSub = null;
    _docLoadTimeoutTimer?.cancel();
    _docLoadTimeoutTimer = null;

    if (user == null) {
      setState(() {
        currentUid = null;
        docLoaded = false;
        docLoadError = null;
        docLoadTimedOut = false;
        entries = [];
        reminders = [];
        milkLeaves = {};
        milkQuantityOverrides = {};
        milkLitresPerDay = 1.0;
        milkPricePerLitre = 60.0;
        milkmanPhone = null;
        milkMode = 'customer';
        myMilkLinkCode = null;
        recurringExpenses = [];
        milkCustomers = [];
        savingsGoals = [];
        planItems = [];
        plannerPrefs = PlannerPrefs();
        profileName = '';
        milkOffMonths = {};
        milkHomeUse = false;
        openingBalance = 0;
        earnPlans = [];
        loans = [];
        emis = [];
        rentInfo = {};
        profilePhoto = null;
        payeeRules = {};
        tithiEvents = [];
        kundlis = [];
        serviceSettings = {'bike': ServiceSettings(), 'car': ServiceSettings()};
        dark = true;
        pin = null;
        locked = false;
        _startupLockDone = false;
        budgets = {'home': 0, 'personal': 0, 'vehicle': 0};
        customCategories = [];
        globalCustomCategories = [];
      });
      return;
    }

    currentUid = user.uid;
    currentUserName = user.displayName;
    docLoadError = null;
    docLoadTimedOut = false;
    final docRef = FirebaseFirestore.instance.collection('users').doc(user.uid);

    // Safety net: if nothing has come back within 12 seconds (slow/no
    // network, misconfigured Firestore rules, etc.), stop showing a bare
    // spinner forever — show an actionable Retry/Sign Out screen instead.
    _docLoadTimeoutTimer = Timer(const Duration(seconds: 12), () {
      if (mounted && !docLoaded) {
        setState(() => docLoadTimedOut = true);
      }
    });

    docSub = docRef.snapshots().listen((snap) async {
      if (!snap.exists) {
        // A snapshot straight from the (empty, post-reinstall/update) local
        // cache can report "doesn't exist" even when the real document is
        // sitting on the server — the client just hasn't heard back yet.
        // Only create a fresh document once Firestore has actually confirmed
        // with the server that there is nothing there; otherwise wait
        // quietly for the next (server-backed) snapshot.
        if (snap.metadata.isFromCache) return;
        try {
          await docRef.set({
            'entries': [],
            'reminders': [],
            'milkLeaves': [],
            'milkQuantityOverrides': [],
            'myMilkLinkCode': null,
            'milkSettings': {'litresPerDay': 1.0, 'pricePerLitre': 60.0, 'milkmanPhone': null},
            'electricitySettings': {'lastReading': null, 'ratePerUnit': 8.0},
            'gasSettings': {'lastCylinderDate': null, 'cylinderKg': 14.2},
            'waterData': {'presentDays': [], 'ratePerDay': 20.0},
            'rechargeData': {'presentDays': [], 'ratePerDay': 10.0},
            'rechargeLastDate': null,
            'customCategories': [],
            'recurringExpenses': [],
            'milkCustomers': [],
            'savingsGoals': [],
            'planItems': [],
            'plannerPrefs': PlannerPrefs().toJson(),
            'profile': {},
            'milkOffMonths': [],
            'payeeRules': {},
            'tithiEvents': [],
            'kundlis': [],
            'earnPlans': [],
            'loans': [],
            'emis': [],
            'rentInfo': {},
            'serviceSettings': {'bike': ServiceSettings().toJson(), 'car': ServiceSettings().toJson()},
            'settings': {'dark': true, 'pin': null, 'budgets': {'home': 0, 'personal': 0, 'vehicle': 0}, 'milkMode': 'customer'},
          });
        } catch (e) {
          if (mounted) setState(() => docLoadError = e.toString());
        }
        return;
      }
      final data = snap.data() as Map<String, dynamic>;
      final entriesRaw = (data['entries'] as List? ?? []);
      final remindersRaw = (data['reminders'] as List? ?? []);
      final milkLeavesRaw = (data['milkLeaves'] as List? ?? []);
      final milkOverridesRaw = (data['milkQuantityOverrides'] as List? ?? []);
      final milkSettingsRaw = (data['milkSettings'] as Map<String, dynamic>? ?? {});
      final electricityRaw = (data['electricitySettings'] as Map<String, dynamic>? ?? {});
      final gasRaw = (data['gasSettings'] as Map<String, dynamic>? ?? {});
      final waterRaw = (data['waterData'] as Map<String, dynamic>? ?? {});
      final rechargeRaw = (data['rechargeData'] as Map<String, dynamic>? ?? {});
      final customCatsRaw = (data['customCategories'] as List? ?? []);
      final recurringRaw = (data['recurringExpenses'] as List? ?? []);
      final milkCustomersRaw = (data['milkCustomers'] as List? ?? []);
      final goalsRaw = (data['savingsGoals'] as List? ?? []);
      final planRaw = (data['planItems'] as List? ?? []);
      final settingsRaw = (data['settings'] as Map<String, dynamic>? ?? {});

      final parsedLeaves = <String, String>{};
      for (final item in milkLeavesRaw) {
        if (item is Map) {
          final d = item['date']?.toString();
          if (d != null) parsedLeaves[d] = item['reason']?.toString() ?? '';
        } else if (item is String) {
          parsedLeaves[item] = '';
        }
      }

      final parsedMilkOverrides = <String, double>{};
      for (final item in milkOverridesRaw) {
        if (item is Map) {
          final d = item['date']?.toString();
          final q = item['quantity'];
          if (d != null && q != null) parsedMilkOverrides[d] = (q as num).toDouble();
        }
      }

      Map<String, String> parsePresentDays(dynamic raw) {
        final result = <String, String>{};
        if (raw is List) {
          for (final item in raw) {
            if (item is Map) {
              final d = item['date']?.toString();
              if (d != null) result[d] = item['note']?.toString() ?? '';
            }
          }
        }
        return result;
      }

      final parsedCustomCats = customCatsRaw
          .whereType<Map>()
          .map((c) => c.map((k, v) => MapEntry(k.toString(), v.toString())))
          .toList();

      final parsedReminders = remindersRaw.map((r) => Reminder.fromJson(Map<String, dynamic>.from(r))).toList();
      final parsedRecurring = recurringRaw.map((r) => RecurringExpense.fromJson(Map<String, dynamic>.from(r))).toList();
      final parsedMilkCustomers = milkCustomersRaw.map((c) => MilkCustomer.fromJson(Map<String, dynamic>.from(c))).toList();
      final parsedGoals = goalsRaw.map((g) => SavingsGoal.fromJson(Map<String, dynamic>.from(g))).toList();
      final parsedPlans = planRaw.map((p) => PlanItem.fromJson(Map<String, dynamic>.from(p))).toList();
      final prefsRaw = data['plannerPrefs'];
      final parsedPrefs = prefsRaw is Map ? PlannerPrefs.fromJson(Map<String, dynamic>.from(prefsRaw)) : PlannerPrefs();
      final tithiRaw = (data['tithiEvents'] as List? ?? []);
      final kundliRaw = (data['kundlis'] as List? ?? []);
      final parsedEarnPlans = (data['earnPlans'] as List? ?? []).whereType<Map>().map((m) => EarnPlan.fromJson(Map<String, dynamic>.from(m))).toList();
      final rentRaw = data['rentInfo'];
      final parsedRent = rentRaw is Map ? Map<String, dynamic>.from(rentRaw) : <String, dynamic>{};
      final parsedEmis = (data['emis'] as List? ?? []).whereType<Map>().map((m) => Emi.fromJson(Map<String, dynamic>.from(m))).toList();
      final parsedLoans = (data['loans'] as List? ?? []).whereType<Map>().map((m) => Loan.fromJson(Map<String, dynamic>.from(m))).toList();
      final parsedKundlis = kundliRaw.whereType<Map>().map((m) => KundliProfile.fromJson(Map<String, dynamic>.from(m))).toList();
      final profileRaw = data['profile'];
      final parsedOffMonths = (data['milkOffMonths'] as List? ?? []).map((e) => e.toString()).toSet();
      final parsedProfileName = profileRaw is Map ? (profileRaw['name'] ?? '').toString() : '';
      final parsedProfilePhoto = profileRaw is Map ? profileRaw['photo']?.toString() : null;
      final rulesRaw = data['payeeRules'];
      final parsedRules = rulesRaw is Map ? Map<String, dynamic>.from(rulesRaw) : <String, dynamic>{};
      final parsedTithi = tithiRaw.map((t) => TithiEvent.fromJson(Map<String, dynamic>.from(t))).toList();
      final serviceRaw = data['serviceSettings'];
      final parsedService = <String, ServiceSettings>{'bike': ServiceSettings(), 'car': ServiceSettings()};
      if (serviceRaw is Map) {
        serviceRaw.forEach((k, v) {
          if (v is Map) parsedService[k.toString()] = ServiceSettings.fromJson(Map<String, dynamic>.from(v));
        });
      }

      setState(() {
        entries = entriesRaw.map((e) => Entry.fromJson(Map<String, dynamic>.from(e))).toList();
        reminders = parsedReminders;
        milkLeaves = parsedLeaves;
        milkQuantityOverrides = parsedMilkOverrides;
        myMilkLinkCode = data['myMilkLinkCode']?.toString();
        milkLitresPerDay = (milkSettingsRaw['litresPerDay'] as num?)?.toDouble() ?? 1.0;
        milkPricePerLitre = (milkSettingsRaw['pricePerLitre'] as num?)?.toDouble() ?? 60.0;
        milkmanPhone = milkSettingsRaw['milkmanPhone']?.toString();
        recurringExpenses = parsedRecurring;
        milkCustomers = parsedMilkCustomers;
        savingsGoals = parsedGoals;
        planItems = parsedPlans;
        plannerPrefs = parsedPrefs;
        profileName = parsedProfileName;
        milkOffMonths = parsedOffMonths;
        milkHomeUse = settingsRaw['milkHomeUse'] == true;
        openingBalance = (settingsRaw['openingBalance'] as num?)?.toDouble() ?? 0;
        earnPlans = parsedEarnPlans;
        loans = parsedLoans;
        emis = parsedEmis;
        rentInfo = parsedRent;
        profilePhoto = (parsedProfilePhoto == null || parsedProfilePhoto.isEmpty) ? null : parsedProfilePhoto;
        payeeRules = parsedRules;
        tithiEvents = parsedTithi;
        kundlis = parsedKundlis;
        serviceSettings = parsedService;
        electricityLastReading = (electricityRaw['lastReading'] as num?)?.toDouble();
        electricityRatePerUnit = (electricityRaw['ratePerUnit'] as num?)?.toDouble() ?? 8.0;
        gasLastCylinderDate = gasRaw['lastCylinderDate']?.toString();
        gasCylinderKg = (gasRaw['cylinderKg'] as num?)?.toDouble() ?? 14.2;
        waterPresentDays = parsePresentDays(waterRaw['presentDays']);
        waterRatePerDay = (waterRaw['ratePerDay'] as num?)?.toDouble() ?? 20.0;
        rechargePresentDays = parsePresentDays(rechargeRaw['presentDays']);
        rechargeRatePerDay = (rechargeRaw['ratePerDay'] as num?)?.toDouble() ?? 10.0;
        rechargeLastDate = data['rechargeLastDate']?.toString();
        customCategories = parsedCustomCats;
        globalCustomCategories = parsedCustomCats;
        dark = settingsRaw['dark'] ?? true;
        language = settingsRaw['language'] ?? 'en';
        milkMode = settingsRaw['milkMode'] ?? 'customer';
        pin = settingsRaw['pin'];
        appLockOn = settingsRaw.containsKey('appLock') ? settingsRaw['appLock'] == true : (pin != null);
        bioUnlock = settingsRaw['bioUnlock'] != false;
        if (settingsRaw['budgets'] != null) {
          final rawBudgets = settingsRaw['budgets'] as Map;
          budgets = rawBudgets.map((k, v) => MapEntry(k as String, (v as num).toDouble()));
        }
        docLoaded = true;
        if (!_startupLockDone) {
          _startupLockDone = true;
          if (appLockOn && pin != null) locked = true;
        }
        docLoadError = null;
        docLoadTimedOut = false;
      });
      _docLoadTimeoutTimer?.cancel();
      _rescheduleNotifications(parsedReminders);
      _processRecurringExpenses(parsedRecurring);
      importAutoTxns();
    }, onError: (Object e) {
      if (mounted) setState(() => docLoadError = e.toString());
    });
  }

  void _retryDocLoad() {
    _onAuthChanged(FirebaseAuth.instance.currentUser);
  }

  DocumentReference<Map<String, dynamic>>? get _docRef {
    if (currentUid == null) return null;
    return FirebaseFirestore.instance.collection('users').doc(currentUid);
  }

  Future<void> _pushEntries() async {
    await _docRef?.update({'entries': entries.map((e) => e.toJson()).toList()});
  }

  Future<void> _pushReminders() async {
    await _docRef?.update({'reminders': reminders.map((r) => r.toJson()).toList()});
  }

  Future<void> _pushSettings() async {
    await _docRef?.update({
      'settings': {'dark': dark, 'pin': pin, 'budgets': budgets, 'language': language, 'milkMode': milkMode, 'milkHomeUse': milkHomeUse, 'openingBalance': openingBalance, 'appLock': appLockOn, 'bioUnlock': bioUnlock}
    });
  }

  Future<void> _pushMilk() async {
    await _docRef?.update({
      'milkLeaves': milkLeaves.entries.map((e) => {'date': e.key, 'reason': e.value}).toList(),
      'milkQuantityOverrides': milkQuantityOverrides.entries.map((e) => {'date': e.key, 'quantity': e.value}).toList(),
      'milkSettings': {'litresPerDay': milkLitresPerDay, 'pricePerLitre': milkPricePerLitre, 'milkmanPhone': milkmanPhone},
    });
  }

  Future<void> _pushRecurring() async {
    await _docRef?.update({'recurringExpenses': recurringExpenses.map((r) => r.toJson()).toList()});
  }

  // Reminders created by hand + automatic ones (festival nudges, Hindu
  // birthdays / shraddh, vehicle service). Rebuilt from the latest data each time.
  void _rescheduleNotifications(List<Reminder> rem) {
    NotificationService.rescheduleAll(
      rem,
      extras: buildScheduledNotes(
        prefs: plannerPrefs,
        events: tithiEvents,
        service: serviceSettings,
        entries: entries,
      ),
    );
  }

  Future<void> _pushPlannerPrefs() async {
    await _docRef?.update({'plannerPrefs': plannerPrefs.toJson()});
  }

  Future<void> _pushKundlis() async {
    await _docRef?.update({'kundlis': kundlis.map((k) => k.toJson()).toList()});
  }

  void saveKundli(KundliProfile p) {
    setState(() {
      final i = kundlis.indexWhere((x) => x.id == p.id);
      if (i == -1) {
        kundlis.add(p);
      } else {
        kundlis[i] = p;
      }
    });
    _pushKundlis();
  }

  void deleteKundli(String id) {
    setState(() => kundlis.removeWhere((x) => x.id == id));
    _pushKundlis();
  }

  Future<void> _pushTithiEvents() async {
    await _docRef?.update({'tithiEvents': tithiEvents.map((e) => e.toJson()).toList()});
  }

  Future<void> _pushServiceSettings() async {
    await _docRef?.update({'serviceSettings': serviceSettings.map((k, v) => MapEntry(k, v.toJson()))});
  }

  Future<void> _pushPlans() async {
    await _docRef?.update({'planItems': planItems.map((p) => p.toJson()).toList()});
  }

  Future<void> _pushGoals() async {
    await _docRef?.update({'savingsGoals': savingsGoals.map((g) => g.toJson()).toList()});
  }

  Future<void> _pushMilkCustomers() async {
    await _docRef?.update({'milkCustomers': milkCustomers.map((c) => c.toJson()).toList()});
  }

  Future<void> _pushElectricity() async {
    await _docRef?.update({
      'electricitySettings': {'lastReading': electricityLastReading, 'ratePerUnit': electricityRatePerUnit},
    });
  }

  Future<void> _pushGas() async {
    await _docRef?.update({
      'gasSettings': {'lastCylinderDate': gasLastCylinderDate, 'cylinderKg': gasCylinderKg},
    });
  }

  Future<void> _pushWater() async {
    await _docRef?.update({
      'waterData': {
        'presentDays': waterPresentDays.entries.map((e) => {'date': e.key, 'note': e.value}).toList(),
        'ratePerDay': waterRatePerDay,
      },
    });
  }

  Future<void> _pushRecharge() async {
    await _docRef?.update({
      'rechargeData': {
        'presentDays': rechargePresentDays.entries.map((e) => {'date': e.key, 'note': e.value}).toList(),
        'ratePerDay': rechargeRatePerDay,
      },
    });
  }

  Future<void> _pushCustomCategories() async {
    await _docRef?.update({'customCategories': customCategories});
  }

  void updateElectricitySettings({double? lastReading, double? ratePerUnit}) {
    setState(() {
      if (lastReading != null) electricityLastReading = lastReading;
      if (ratePerUnit != null) electricityRatePerUnit = ratePerUnit;
    });
    _pushElectricity();
  }

  void updateGasSettings({String? lastCylinderDate, double? cylinderKg}) {
    setState(() {
      if (lastCylinderDate != null) gasLastCylinderDate = lastCylinderDate;
      if (cylinderKg != null) gasCylinderKg = cylinderKg;
    });
    _pushGas();
  }

  void markWaterPresent(String date, String note) {
    setState(() => waterPresentDays[date] = note);
    _pushWater();
  }

  void unmarkWaterPresent(String date) {
    setState(() => waterPresentDays.remove(date));
    _pushWater();
  }

  void updateWaterRate(double rate) {
    setState(() => waterRatePerDay = rate);
    _pushWater();
  }

  void markRechargePresent(String date, String note) {
    setState(() => rechargePresentDays[date] = note);
    _pushRecharge();
  }

  void unmarkRechargePresent(String date) {
    setState(() => rechargePresentDays.remove(date));
    _pushRecharge();
  }

  void updateRechargeRate(double rate) {
    setState(() => rechargeRatePerDay = rate);
    _pushRecharge();
  }

  void updateRechargeLastDate(String date) {
    setState(() => rechargeLastDate = date);
    _docRef?.update({'rechargeLastDate': date});
  }

  // Returns the key to use for this category name inside this section.
  // If the name already exists (case-insensitive), reuses its key. Otherwise
  // creates a brand-new permanent tile and syncs it to Firestore.
  String ensureCustomCategory(String sectionKey, String label) {
    final normalized = label.trim();
    for (final c in customCategories) {
      if (c['sectionKey'] == sectionKey && (c['label'] ?? '').toLowerCase() == normalized.toLowerCase()) {
        return c['key']!;
      }
    }
    final key = 'c${DateTime.now().millisecondsSinceEpoch}';
    setState(() {
      customCategories = [
        ...customCategories,
        {'sectionKey': sectionKey, 'key': key, 'label': normalized},
      ];
      globalCustomCategories = customCategories;
    });
    _pushCustomCategories();
    return key;
  }

  void removeCustomCategory(String sectionKey, String key) {
    setState(() {
      customCategories = customCategories
          .where((c) => !(c['sectionKey'] == sectionKey && c['key'] == key))
          .toList();
      globalCustomCategories = customCategories;
    });
    _pushCustomCategories();
  }

  // Back in the app: pick up bank SMS transactions that arrived while it was closed.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    if (_foreground) importAutoTxns();
  }

  Timer? _autoTimer;
  bool _foreground = true;

  bool _importingAuto = false;

  // Adds transactions found by the SMS tracker (expense or income). Each one has a
  // fixed id, so the same SMS can never be added twice.
  String _lastNativeSync = '';

  // Hands the phone the confirmed payees, keyword rules and category list (only when they changed).
  void _syncNative() {
    final rules = exportCategoryRules();
    final cats = exportPickerCategories();
    final sig = jsonEncode([payeeRules, rules, cats]);
    if (sig == _lastNativeSync) return;
    _lastNativeSync = sig;
    SmsService.syncData(rules: payeeRules, catRules: rules, categories: cats);
  }

  Future<int> importAutoTxns() async {
    if (_importingAuto || currentUid == null || !docLoaded) return 0;
    _importingAuto = true;
    try {
      _syncNative();
      final edits = await SmsService.getEdits();
      final pending = await SmsService.getPending();
      if (pending.isEmpty && edits.isEmpty) return 0;

      final editById = {for (final x in edits) x.id: x};
      final doneEdits = <String>[];
      final ids = <String>[];
      final learn = <Entry>[];
      var added = 0;
      var changed = false;

      setState(() {
        for (final t in pending) {
          final e = entryFromTxn(t, rules: payeeRules);
          final ed = editById[t.id];
          if (ed != null) {
            applyAutoEdit(e, ed);
            learn.add(e);
            doneEdits.add(t.id);
          }
          if (!entries.any((x) => x.id == e.id)) {
            entries.add(e);
            added++;
            changed = true;
          }
          ids.add(t.id);
        }
        for (final ed in edits) {
          if (doneEdits.contains(ed.id)) continue;
          final idx = entries.indexWhere((x) => x.id == 'sms-${ed.id}');
          if (idx != -1) {
            applyAutoEdit(entries[idx], ed);
            learn.add(entries[idx]);
            changed = true;
          }
          doneEdits.add(ed.id);
        }
      });

      // remember "this payee = this category" for next time
      var learned = false;
      for (final e in learn) {
        final key = payeeKey(payeeOf(e));
        if (key.isEmpty) continue;
        payeeRules[key] = ruleOf(e);
        learned = true;
      }
      if (changed) await _pushEntries();
      for (final t in pending) {
        final ne = entries.where((x) => x.id == 'sms-${t.id}');
        if (ne.isNotEmpty) _budgetAlertFor(ne.first);
      }
      if (learned) {
        await _docRef?.update({'payeeRules': payeeRules});
        _syncNative();
      }
      await SmsService.ack(ids);
      await SmsService.ackEdits(doneEdits);
      return added;
    } finally {
      _importingAuto = false;
    }
  }

  // Tells you the moment an expense takes a section past 80% or 100% of its monthly budget.
  void _budgetAlertFor(Entry e) {
    if (!isExpenseSection(e.section)) return;
    final limit = budgets[e.section] ?? 0;
    if (limit <= 0) return;
    final month = monthKeyOf(e.date);
    if (month != monthKeyOf(todayISO())) return;
    final spent = entries.where((x) => x.section == e.section && monthKeyOf(x.date) == month).fold<double>(0, (a, x) => a + x.amount);
    final before = spent - e.amount;
    final name = secLabelFor(e.section, 'en');
    if (before < limit && spent >= limit) {
      NotificationService.showNow('budget-${e.section}-$month-100', '$name budget crossed',
          'You have spent ${fmtRs(spent)} of your ${fmtRs(limit)} monthly budget.');
    } else if (before < limit * 0.8 && spent >= limit * 0.8) {
      NotificationService.showNow('budget-${e.section}-$month-80', '$name budget: 80% used',
          '${fmtRs(spent)} of ${fmtRs(limit)} spent this month.');
    }
  }

  void addEntry(Entry e) {
    setState(() => entries.add(e));
    _pushEntries();
    _budgetAlertFor(e);
  }

  void updateEntry(Entry updated) {
    setState(() {
      final idx = entries.indexWhere((e) => e.id == updated.id);
      if (idx != -1) entries[idx] = updated;
    });
    _pushEntries();
  }

  void deleteEntry(String id) {
    setState(() => entries.removeWhere((e) => e.id == id));
    _pushEntries();
  }

  void addReminder(Reminder r) {
    setState(() => reminders.add(r));
    _pushReminders();
    NotificationService.scheduleReminder(r);
  }

  void toggleReminder(String id) {
    late Reminder toggled;
    setState(() {
      final r = reminders.firstWhere((r) => r.id == id);
      r.done = !r.done;
      toggled = r;
    });
    _pushReminders();
    if (toggled.done) {
      NotificationService.cancelReminder(id);
    } else {
      NotificationService.scheduleReminder(toggled);
    }
  }

  void deleteReminder(String id) {
    NotificationService.cancelReminder(id);
    setState(() => reminders.removeWhere((r) => r.id == id));
    _pushReminders();
  }

  void updateSettings({bool? dark, String? pin, bool clearPin = false, Map<String, double>? budgets, String? language, String? milkMode}) {
    setState(() {
      if (dark != null) this.dark = dark;
      if (clearPin) this.pin = null;
      if (pin != null) this.pin = pin;
      if (budgets != null) this.budgets = budgets;
      if (language != null) this.language = language;
      if (milkMode != null) this.milkMode = milkMode;
    });
    _pushSettings();
  }

  void setMilkDayQuantity(String date, double quantity, String note) {
    setState(() {
      milkQuantityOverrides[date] = quantity;
      if (note.isNotEmpty) {
        milkLeaves[date] = note;
      } else {
        milkLeaves.remove(date);
      }
    });
    _pushMilk();
  }

  void resetMilkDay(String date) {
    setState(() {
      milkQuantityOverrides.remove(date);
      milkLeaves.remove(date);
    });
    _pushMilk();
  }

  void updateMilkSettings({double? litresPerDay, double? pricePerLitre, String? milkmanPhone}) {
    setState(() {
      if (litresPerDay != null) milkLitresPerDay = litresPerDay;
      if (pricePerLitre != null) milkPricePerLitre = pricePerLitre;
      if (milkmanPhone != null) this.milkmanPhone = milkmanPhone;
    });
    _pushMilk();
  }

  void addRecurring(RecurringExpense r) {
    setState(() => recurringExpenses.add(r));
    _pushRecurring();
  }

  void updateRecurring(RecurringExpense r) {
    setState(() {
      final idx = recurringExpenses.indexWhere((x) => x.id == r.id);
      if (idx != -1) recurringExpenses[idx] = r;
    });
    _pushRecurring();
  }

  void deleteRecurring(String id) {
    setState(() => recurringExpenses.removeWhere((r) => r.id == id));
    _pushRecurring();
  }

  // Checks every active recurring expense and auto-logs it as a normal
  // Entry once per month, on or after its chosen day — so fixed bills like
  // Netflix/Gym/EMI don't need to be re-typed every month.
  void _processRecurringExpenses(List<RecurringExpense> list) {
    final now = DateTime.now();
    final currentMonth = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    final newEntries = <Entry>[];
    final updated = <RecurringExpense>[];
    var changed = false;

    for (final r in list) {
      if (r.active && r.lastGeneratedMonth != currentMonth && now.day >= r.dayOfMonth) {
        final dateStr = '$currentMonth-${r.dayOfMonth.toString().padLeft(2, '0')}';
        newEntries.add(Entry(
          id: uuid.v4(),
          section: r.section,
          category: r.category,
          vehicleType: r.vehicleType,
          date: dateStr,
          amount: r.amount,
          notes: r.notes.isEmpty ? 'Auto-logged recurring expense' : r.notes,
          customLabel: r.customLabel,
          createdAt: DateTime.now().millisecondsSinceEpoch,
        ));
        updated.add(RecurringExpense(
          id: r.id,
          section: r.section,
          category: r.category,
          vehicleType: r.vehicleType,
          amount: r.amount,
          dayOfMonth: r.dayOfMonth,
          notes: r.notes,
          customLabel: r.customLabel,
          active: r.active,
          lastGeneratedMonth: currentMonth,
        ));
        changed = true;
      } else {
        updated.add(r);
      }
    }

    if (changed) {
      setState(() {
        entries = [...entries, ...newEntries];
        recurringExpenses = updated;
      });
      _pushEntries();
      _pushRecurring();
    }
  }

  // App security: ask for the PIN / fingerprint when the app opens, and allow the fingerprint
  void setSecurity({bool? appLock, bool? bioUnlock}) {
    setState(() {
      if (appLock != null) appLockOn = appLock;
      if (bioUnlock != null) this.bioUnlock = bioUnlock;
    });
    final upd = <String, dynamic>{};
    if (appLock != null) upd['settings.appLock'] = appLock;
    if (bioUnlock != null) upd['settings.bioUnlock'] = bioUnlock;
    if (upd.isNotEmpty) _docRef?.update(upd);
  }

  void setOpeningBalance(double v) {
    setState(() => openingBalance = v);
    _docRef?.update({'settings.openingBalance': v});
  }

  void saveEarnPlan(EarnPlan p) {
    setState(() {
      final i = earnPlans.indexWhere((x) => x.id == p.id);
      if (i == -1) {
        earnPlans.add(p);
      } else {
        earnPlans[i] = p;
      }
    });
    _docRef?.update({'earnPlans': earnPlans.map((x) => x.toJson()).toList()});
  }

  void deleteEarnPlan(String id) {
    setState(() => earnPlans.removeWhere((x) => x.id == id));
    _docRef?.update({'earnPlans': earnPlans.map((x) => x.toJson()).toList()});
  }

  void saveRentInfo(Map<String, dynamic> info) {
    setState(() => rentInfo = info);
    _docRef?.update({'rentInfo': info});
  }

  void saveEmi(Emi e) {
    setState(() {
      final i = emis.indexWhere((x) => x.id == e.id);
      if (i == -1) {
        emis.add(e);
      } else {
        emis[i] = e;
      }
    });
    _docRef?.update({'emis': emis.map((x) => x.toJson()).toList()});
  }

  void deleteEmi(String id) {
    setState(() => emis.removeWhere((x) => x.id == id));
    _docRef?.update({'emis': emis.map((x) => x.toJson()).toList()});
  }

  void saveLoan(Loan l) {
    setState(() {
      final i = loans.indexWhere((x) => x.id == l.id);
      if (i == -1) {
        loans.add(l);
      } else {
        loans[i] = l;
      }
    });
    _docRef?.update({'loans': loans.map((x) => x.toJson()).toList()});
  }

  void deleteLoan(String id) {
    setState(() => loans.removeWhere((x) => x.id == id));
    _docRef?.update({'loans': loans.map((x) => x.toJson()).toList()});
  }

  void setMilkHomeUse(bool v) {
    setState(() => milkHomeUse = v);
    _docRef?.update({'settings.milkHomeUse': v});
  }

  // Switch milk off / on for a whole month (no milk and no expense while it is off).
  void setMilkMonthOff(String monthKey, bool off) {
    setState(() {
      if (off) {
        milkOffMonths.add(monthKey);
      } else {
        milkOffMonths.remove(monthKey);
      }
    });
    _docRef?.update({'milkOffMonths': milkOffMonths.toList()});
  }

  Future<void> _pushProfile() async {
    // dotted paths: only these two fields change - phone, date of birth and email saved at sign-up stay
    await _docRef?.update({'profile.name': profileName, 'profile.photo': profilePhoto ?? ''});
  }

  // Name and picture shown in the app (the picture is a small JPEG kept in the account).
  void updateProfile({String? name, String? photoB64, bool removePhoto = false}) {
    setState(() {
      if (name != null && name.trim().isNotEmpty) profileName = name.trim();
      if (removePhoto) {
        profilePhoto = null;
      } else if (photoB64 != null && photoB64.isNotEmpty) {
        profilePhoto = photoB64;
      }
    });
    _pushProfile();
    if (name != null && name.trim().isNotEmpty) {
      FirebaseAuth.instance.currentUser?.updateDisplayName(name.trim()).catchError((_) {});
    }
  }

  // Remembers "this payee = this category" after the user confirmed or changed it.
  void savePayeeRule(String key, Map<String, dynamic> rule) {
    setState(() => payeeRules[key] = rule);
    _docRef?.update({'payeeRules': payeeRules});
    _syncNative();
  }

  void updatePlannerPrefs(PlannerPrefs p) {
    setState(() => plannerPrefs = p);
    _pushPlannerPrefs();
  }

  void addTithiEvent(TithiEvent e) {
    setState(() => tithiEvents.add(e));
    _pushTithiEvents();
  }

  void updateTithiEvent(TithiEvent e) {
    setState(() {
      final idx = tithiEvents.indexWhere((x) => x.id == e.id);
      if (idx != -1) tithiEvents[idx] = e;
    });
    _pushTithiEvents();
  }

  void deleteTithiEvent(String id) {
    setState(() => tithiEvents.removeWhere((e) => e.id == id));
    _pushTithiEvents();
  }

  void updateServiceSettings(String vehicleType, ServiceSettings s) {
    setState(() => serviceSettings[vehicleType] = s);
    _pushServiceSettings();
  }

  void addPlanItem(PlanItem p) {
    setState(() => planItems.add(p));
    _pushPlans();
  }

  void updatePlanItem(PlanItem p) {
    setState(() {
      final idx = planItems.indexWhere((x) => x.id == p.id);
      if (idx != -1) planItems[idx] = p;
    });
    _pushPlans();
  }

  void deletePlanItem(String id) {
    setState(() => planItems.removeWhere((p) => p.id == id));
    _pushPlans();
  }

  void addGoal(SavingsGoal g) {
    setState(() => savingsGoals.add(g));
    _pushGoals();
  }

  void updateGoal(SavingsGoal g) {
    setState(() {
      final idx = savingsGoals.indexWhere((x) => x.id == g.id);
      if (idx != -1) savingsGoals[idx] = g;
    });
    _pushGoals();
  }

  void deleteGoal(String id) {
    setState(() => savingsGoals.removeWhere((g) => g.id == id));
    _pushGoals();
  }

  void addMilkCustomer(MilkCustomer c) {
    setState(() => milkCustomers.add(c));
    _pushMilkCustomers();
    _syncLinkedCustomer(c);
  }

  void updateMilkCustomer(MilkCustomer c) {
    setState(() {
      final idx = milkCustomers.indexWhere((x) => x.id == c.id);
      if (idx != -1) milkCustomers[idx] = c;
    });
    _pushMilkCustomers();
    _syncLinkedCustomer(c);
  }

  void deleteMilkCustomer(String id) {
    setState(() => milkCustomers.removeWhere((c) => c.id == id));
    _pushMilkCustomers();
  }

  // Mirrors a linked customer's bill into a shared document both the vendor
  // and that customer's own account can read, so it shows up live on the
  // customer's phone if they also use this app. Editing still only happens
  // from the vendor's side — the customer's copy is read-only.
  Future<void> _syncLinkedCustomer(MilkCustomer c) async {
    if (c.linkedCustomerUid == null || currentUid == null) return;
    final linkId = '${currentUid}_${c.linkedCustomerUid}';
    try {
      await FirebaseFirestore.instance.collection('milk_shared').doc(linkId).set({
        'vendorUid': currentUid,
        'vendorName': FirebaseAuth.instance.currentUser?.displayName ?? currentUserName ?? '',
        'customerUid': c.linkedCustomerUid,
        'customerName': c.name,
        'litresPerDay': c.litresPerDay,
        'pricePerLitre': c.pricePerLitre,
        'leaves': c.leaves.entries.map((e) => {'date': e.key, 'reason': e.value}).toList(),
        'quantityOverrides': c.quantityOverrides.entries.map((e) => {'date': e.key, 'quantity': e.value}).toList(),
        'offMonths': c.offMonths.toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {
      // If the Firestore rules for milk_shared haven't been published yet,
      // fail quietly — the vendor's own records are unaffected either way.
    }
  }

  // Lazily creates (once) and returns this account's short code that a
  // vendor can enter to link this customer for live bill sync.
  Future<String> ensureMilkLinkCode() async {
    if (myMilkLinkCode != null) return myMilkLinkCode!;
    final code = generateMilkLinkCode();
    try {
      await FirebaseFirestore.instance.collection('milk_link_codes').doc(code).set({
        'customerUid': currentUid,
        'customerName': FirebaseAuth.instance.currentUser?.displayName ?? currentUserName ?? '',
        'createdAt': FieldValue.serverTimestamp(),
      });
      await _docRef?.update({'myMilkLinkCode': code});
      setState(() => myMilkLinkCode = code);
    } catch (_) {}
    return code;
  }

  // Looks up a code a vendor typed in and returns the matching customer's
  // uid/name, or null if the code doesn't exist.
  Future<Map<String, String>?> resolveLinkCode(String code) async {
    try {
      final snap = await FirebaseFirestore.instance.collection('milk_link_codes').doc(code.trim().toUpperCase()).get();
      if (!snap.exists) return null;
      final data = snap.data();
      if (data == null) return null;
      return {
        'uid': data['customerUid']?.toString() ?? '',
        'name': data['customerName']?.toString() ?? '',
      };
    } catch (_) {
      return null;
    }
  }

  void restoreBackup(List<Entry> e, List<Reminder> r) {
    setState(() {
      entries = e;
      reminders = r;
    });
    _pushEntries();
    _pushReminders();
    _rescheduleNotifications(r);
  }

  Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _autoTimer?.cancel();
    authSub?.cancel();
    docSub?.cancel();
    _docLoadTimeoutTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = dark
        ? ColorScheme.fromSeed(
            seedColor: goldColor,
            brightness: Brightness.dark,
            surface: bgDark,
            surfaceTint: Colors.transparent,
          )
        : ColorScheme.fromSeed(seedColor: goldColor, brightness: Brightness.light);

    final theme = dark
        ? ThemeData(
            colorScheme: scheme,
            useMaterial3: true,
            scaffoldBackgroundColor: bgDark,
            cardColor: cardDark,
            appBarTheme: const AppBarTheme(
              backgroundColor: bgDark,
              foregroundColor: Colors.white,
              elevation: 0,
              titleTextStyle: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold),
            ),
            drawerTheme: const DrawerThemeData(backgroundColor: cardDark),
            navigationBarTheme: NavigationBarThemeData(
              backgroundColor: cardDark,
              indicatorColor: goldColor.withOpacity(0.22),
              elevation: 0,
            ),
            dialogTheme: const DialogTheme(backgroundColor: cardDark),
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: Colors.white.withOpacity(0.05),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
            textTheme: ThemeData.dark().textTheme.apply(bodyColor: Colors.white, displayColor: Colors.white),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: goldColor,
                foregroundColor: Colors.black87,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          )
        : ThemeData(colorScheme: scheme, useMaterial3: true);

    return MaterialApp(
      title: appName,
      debugShowCheckedModeBanner: false,
      theme: theme,
      navigatorObservers: [routeObserver],
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          final user = snap.data;
          if (user == null) {
            return const AuthScreen();
          }
          if (!docLoaded) {
            if (docLoadError != null) {
              return Scaffold(
                body: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.cloud_off, size: 40, color: Colors.grey),
                        const SizedBox(height: 12),
                        const Text(
                          'Could not load your data.',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          docLoadError!,
                          style: const TextStyle(fontSize: 11, color: Colors.grey),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(onPressed: _retryDocLoad, child: const Text('Retry')),
                        const SizedBox(height: 4),
                        TextButton(onPressed: signOut, child: const Text('Sign Out')),
                      ],
                    ),
                  ),
                ),
              );
            }
            if (docLoadTimedOut) {
              return Scaffold(
                body: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.wifi_off, size: 40, color: Colors.grey),
                        const SizedBox(height: 12),
                        const Text(
                          'This is taking longer than usual.',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Check your internet connection and try again.',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(onPressed: _retryDocLoad, child: const Text('Retry')),
                        const SizedBox(height: 4),
                        TextButton(onPressed: signOut, child: const Text('Sign Out')),
                      ],
                    ),
                  ),
                ),
              );
            }
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          if (locked && pin != null) {
            return LockScreen(pin: pin!, allowFingerprint: bioUnlock, onUnlock: () => setState(() => locked = false));
          }
          return HomeShell(
            userId: user.uid,
            userEmail: user.email ?? '',
            userName: profileName.isNotEmpty ? profileName : (user.displayName ?? ''),
            entries: entries,
            reminders: reminders,
            budgets: budgets,
            dark: dark,
            lang: language,
            pin: pin,
            milkLeaves: milkLeaves,
            milkQuantityOverrides: milkQuantityOverrides,
            milkLitresPerDay: milkLitresPerDay,
            milkPricePerLitre: milkPricePerLitre,
            milkmanPhone: milkmanPhone,
            milkMode: milkMode,
            recurringExpenses: recurringExpenses,
            milkCustomers: milkCustomers,
            electricityLastReading: electricityLastReading,
            electricityRatePerUnit: electricityRatePerUnit,
            gasLastCylinderDate: gasLastCylinderDate,
            gasCylinderKg: gasCylinderKg,
            waterPresentDays: waterPresentDays,
            waterRatePerDay: waterRatePerDay,
            rechargePresentDays: rechargePresentDays,
            rechargeRatePerDay: rechargeRatePerDay,
            rechargeLastDate: rechargeLastDate,
            onAddEntry: addEntry,
            onUpdateEntry: updateEntry,
            onDeleteEntry: deleteEntry,
            onAddReminder: addReminder,
            onToggleReminder: toggleReminder,
            onDeleteReminder: deleteReminder,
            onUpdateSettings: updateSettings,
            onRestore: restoreBackup,
            onLock: () => setState(() => locked = true),
            onSignOut: signOut,
            onSetDayQuantity: setMilkDayQuantity,
            onResetDay: resetMilkDay,
            onUpdateMilkSettings: updateMilkSettings,
            onAddRecurring: addRecurring,
            onUpdateRecurring: updateRecurring,
            onDeleteRecurring: deleteRecurring,
            onAddMilkCustomer: addMilkCustomer,
            onUpdateMilkCustomer: updateMilkCustomer,
            onDeleteMilkCustomer: deleteMilkCustomer,
            savingsGoals: savingsGoals,
            onAddGoal: addGoal,
            onUpdateGoal: updateGoal,
            onDeleteGoal: deleteGoal,
            planItems: planItems,
            onAddPlanItem: addPlanItem,
            onUpdatePlanItem: updatePlanItem,
            onDeletePlanItem: deletePlanItem,
            plannerPrefs: plannerPrefs,
            onUpdatePlannerPrefs: updatePlannerPrefs,
            tithiEvents: tithiEvents,
            onAddTithiEvent: addTithiEvent,
            onUpdateTithiEvent: updateTithiEvent,
            onDeleteTithiEvent: deleteTithiEvent,
            serviceSettings: serviceSettings,
            onUpdateServiceSettings: updateServiceSettings,
            profilePhoto: profilePhoto,
            onUpdateProfile: updateProfile,
            onImportAuto: importAutoTxns,
            milkOffMonths: milkOffMonths,
            milkHomeUse: milkHomeUse,
            kundlis: kundlis,
            openingBalance: openingBalance,
            appLock: appLockOn,
            bioUnlock: bioUnlock,
            onSetSecurity: setSecurity,
            onSetOpening: setOpeningBalance,
            earnPlans: earnPlans,
            onSaveEarnPlan: saveEarnPlan,
            onDeleteEarnPlan: deleteEarnPlan,
            loans: loans,
            emis: emis,
            rentInfo: rentInfo,
            onSaveRentInfo: saveRentInfo,
            onSaveEmi: saveEmi,
            onDeleteEmi: deleteEmi,
            onSaveLoan: saveLoan,
            onDeleteLoan: deleteLoan,
            onSaveKundli: saveKundli,
            onDeleteKundli: deleteKundli,
            onSetMilkHomeUse: setMilkHomeUse,
            onSetMilkMonthOff: setMilkMonthOff,
            onSavePayeeRule: savePayeeRule,
            onEnsureMilkLinkCode: ensureMilkLinkCode,
            onResolveLinkCode: resolveLinkCode,
            onUpdateElectricitySettings: updateElectricitySettings,
            onUpdateGasSettings: updateGasSettings,
            onMarkWaterPresent: markWaterPresent,
            onUnmarkWaterPresent: unmarkWaterPresent,
            onUpdateWaterRate: updateWaterRate,
            onMarkRechargePresent: markRechargePresent,
            onUnmarkRechargePresent: unmarkRechargePresent,
            onUpdateRechargeRate: updateRechargeRate,
            onUpdateRechargeLastDate: updateRechargeLastDate,
            onEnsureCustomCategory: ensureCustomCategory,
            onRemoveCustomCategory: removeCustomCategory,
          );
        },
      ),
    );
  }
}
