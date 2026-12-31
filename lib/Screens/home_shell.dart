import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../models.dart';
import '../helpers.dart';
import '../translations.dart';
import 'utility_screens.dart';
import 'grocery_screens.dart';
import 'entry_sheet.dart';
import 'tabs.dart';
import 'settings_and_more.dart';
import 'recurring_screen.dart';
import 'vendor_milk_screen.dart';
import 'monthly_report_screen.dart';
import 'milk_link_screen.dart';
import 'receipt_scan_screen.dart';
import 'savings_goals_screen.dart';
import 'planner_screen.dart';
import 'history_screen.dart';
import 'tithi_events_screen.dart';
import 'service_tracker_screen.dart';
import 'auto_track_screen.dart';
import 'auto_review_sheet.dart';
import 'auto_history_screen.dart';
import 'kundli_list_screen.dart';
import 'delete_account_screen.dart';
import 'earn_plan_screen.dart';
import 'recharge_screen.dart';
import 'lend_borrow_screen.dart';
import '../earn_plan.dart';
import '../loans.dart';
import '../emi.dart';
import 'emi_screen.dart';
import 'rent_slip_screen.dart';
import '../kundli_profile.dart';
import 'profile_screen.dart';
import '../auto_track_logic.dart';
import '../price_history.dart';
import '../service_logic.dart';
import '../receipt_parser.dart';

class HomeShell extends StatefulWidget {
  final String userId;
  final String userEmail;
  final String userName;
  final List<Entry> entries;
  final List<Reminder> reminders;
  final Map<String, double> budgets;
  final bool dark;
  final String lang;
  final String? pin;
  final Map<String, String> milkLeaves;
  final Map<String, double> milkQuantityOverrides;
  final double milkLitresPerDay;
  final double milkPricePerLitre;
  final String? milkmanPhone;
  final String milkMode;
  final List<RecurringExpense> recurringExpenses;
  final List<MilkCustomer> milkCustomers;
  final double? electricityLastReading;
  final double electricityRatePerUnit;
  final String? gasLastCylinderDate;
  final double gasCylinderKg;
  final Map<String, String> waterPresentDays;
  final double waterRatePerDay;
  final Map<String, String> rechargePresentDays;
  final double rechargeRatePerDay;
  final String? rechargeLastDate;
  final void Function(Entry) onAddEntry;
  final void Function(Entry) onUpdateEntry;
  final void Function(String) onDeleteEntry;
  final void Function(Reminder) onAddReminder;
  final void Function(String) onToggleReminder;
  final void Function(String) onDeleteReminder;
  final void Function({bool? dark, String? pin, bool clearPin, Map<String, double>? budgets, String? language, String? milkMode}) onUpdateSettings;
  final void Function(List<Entry>, List<Reminder>) onRestore;
  final VoidCallback onLock;
  final Future<void> Function() onSignOut;
  final void Function(String, double, String) onSetDayQuantity;
  final void Function(String) onResetDay;
  final void Function({double? litresPerDay, double? pricePerLitre, String? milkmanPhone}) onUpdateMilkSettings;
  final void Function(RecurringExpense) onAddRecurring;
  final void Function(RecurringExpense) onUpdateRecurring;
  final void Function(String) onDeleteRecurring;
  final void Function(MilkCustomer) onAddMilkCustomer;
  final void Function(MilkCustomer) onUpdateMilkCustomer;
  final void Function(String) onDeleteMilkCustomer;
  final List<SavingsGoal> savingsGoals;
  final void Function(SavingsGoal) onAddGoal;
  final void Function(SavingsGoal) onUpdateGoal;
  final void Function(String) onDeleteGoal;
  final List<PlanItem> planItems;
  final void Function(PlanItem) onAddPlanItem;
  final void Function(PlanItem) onUpdatePlanItem;
  final void Function(String) onDeletePlanItem;
  final PlannerPrefs plannerPrefs;
  final void Function(PlannerPrefs) onUpdatePlannerPrefs;
  final List<TithiEvent> tithiEvents;
  final void Function(TithiEvent) onAddTithiEvent;
  final void Function(TithiEvent) onUpdateTithiEvent;
  final void Function(String) onDeleteTithiEvent;
  final Map<String, ServiceSettings> serviceSettings;
  final void Function(String vehicleType, ServiceSettings s) onUpdateServiceSettings;
  final String? profilePhoto;
  final void Function({String? name, String? photoB64, bool removePhoto}) onUpdateProfile;
  final Future<int> Function() onImportAuto;
  final Set<String> milkOffMonths;
  final bool milkHomeUse;
  final List<KundliProfile> kundlis;
  final double openingBalance;
  final bool appLock;
  final bool bioUnlock;
  final void Function({bool? appLock, bool? bioUnlock}) onSetSecurity;
  final void Function(double) onSetOpening;
  final List<EarnPlan> earnPlans;
  final void Function(EarnPlan) onSaveEarnPlan;
  final void Function(String) onDeleteEarnPlan;
  final List<Loan> loans;
  final List<Emi> emis;
  final Map<String, dynamic> rentInfo;
  final void Function(Map<String, dynamic>) onSaveRentInfo;
  final void Function(Emi) onSaveEmi;
  final void Function(String) onDeleteEmi;
  final void Function(Loan) onSaveLoan;
  final void Function(String) onDeleteLoan;
  final void Function(KundliProfile) onSaveKundli;
  final void Function(String) onDeleteKundli;
  final void Function(bool) onSetMilkHomeUse;
  final void Function(String monthKey, bool off) onSetMilkMonthOff;
  final void Function(String key, Map<String, dynamic> rule) onSavePayeeRule;
  final Future<String> Function() onEnsureMilkLinkCode;
  final Future<Map<String, String>?> Function(String) onResolveLinkCode;
  final void Function({double? lastReading, double? ratePerUnit}) onUpdateElectricitySettings;
  final void Function({String? lastCylinderDate, double? cylinderKg}) onUpdateGasSettings;
  final void Function(String, String) onMarkWaterPresent;
  final void Function(String) onUnmarkWaterPresent;
  final void Function(double) onUpdateWaterRate;
  final void Function(String, String) onMarkRechargePresent;
  final void Function(String) onUnmarkRechargePresent;
  final void Function(double) onUpdateRechargeRate;
  final void Function(String) onUpdateRechargeLastDate;
  final String Function(String sectionKey, String label) onEnsureCustomCategory;
  final void Function(String sectionKey, String key) onRemoveCustomCategory;

  const HomeShell({
    super.key,
    required this.userId,
    required this.userEmail,
    required this.userName,
    required this.entries,
    required this.reminders,
    required this.budgets,
    required this.dark,
    required this.lang,
    required this.pin,
    required this.milkLeaves,
    required this.milkQuantityOverrides,
    required this.milkLitresPerDay,
    required this.milkPricePerLitre,
    required this.milkmanPhone,
    required this.milkMode,
    required this.recurringExpenses,
    required this.milkCustomers,
    required this.electricityLastReading,
    required this.electricityRatePerUnit,
    required this.gasLastCylinderDate,
    required this.gasCylinderKg,
    required this.waterPresentDays,
    required this.waterRatePerDay,
    required this.rechargePresentDays,
    required this.rechargeRatePerDay,
    required this.rechargeLastDate,
    required this.onAddEntry,
    required this.onUpdateEntry,
    required this.onDeleteEntry,
    required this.onAddReminder,
    required this.onToggleReminder,
    required this.onDeleteReminder,
    required this.onUpdateSettings,
    required this.onRestore,
    required this.onLock,
    required this.onSignOut,
    required this.onSetDayQuantity,
    required this.onResetDay,
    required this.onUpdateMilkSettings,
    required this.onAddRecurring,
    required this.onUpdateRecurring,
    required this.onDeleteRecurring,
    required this.onAddMilkCustomer,
    required this.onUpdateMilkCustomer,
    required this.onDeleteMilkCustomer,
    required this.savingsGoals,
    required this.onAddGoal,
    required this.onUpdateGoal,
    required this.onDeleteGoal,
    required this.planItems,
    required this.onAddPlanItem,
    required this.onUpdatePlanItem,
    required this.onDeletePlanItem,
    required this.plannerPrefs,
    required this.onUpdatePlannerPrefs,
    required this.tithiEvents,
    required this.onAddTithiEvent,
    required this.onUpdateTithiEvent,
    required this.onDeleteTithiEvent,
    required this.serviceSettings,
    required this.onUpdateServiceSettings,
    required this.profilePhoto,
    required this.onUpdateProfile,
    required this.onImportAuto,
    required this.milkOffMonths,
    required this.milkHomeUse,
    required this.kundlis,
    required this.openingBalance,
    required this.appLock,
    required this.bioUnlock,
    required this.onSetSecurity,
    required this.onSetOpening,
    required this.earnPlans,
    required this.onSaveEarnPlan,
    required this.onDeleteEarnPlan,
    required this.loans,
    required this.emis,
    required this.rentInfo,
    required this.onSaveRentInfo,
    required this.onSaveEmi,
    required this.onDeleteEmi,
    required this.onSaveLoan,
    required this.onDeleteLoan,
    required this.onSaveKundli,
    required this.onDeleteKundli,
    required this.onSetMilkHomeUse,
    required this.onSetMilkMonthOff,
    required this.onSavePayeeRule,
    required this.onEnsureMilkLinkCode,
    required this.onResolveLinkCode,
    required this.onUpdateElectricitySettings,
    required this.onUpdateGasSettings,
    required this.onMarkWaterPresent,
    required this.onUnmarkWaterPresent,
    required this.onUpdateWaterRate,
    required this.onMarkRechargePresent,
    required this.onUnmarkRechargePresent,
    required this.onUpdateRechargeRate,
    required this.onUpdateRechargeLastDate,
    required this.onEnsureCustomCategory,
    required this.onRemoveCustomCategory,
  });

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with RouteAware {
  int tabIndex = 0;
  final scaffoldKey = GlobalKey<ScaffoldState>();

  // ---- auto-detected transactions: "is this category right?" ----
  bool _reviewOpen = false;
  final Set<String> _reviewSkipped = {};

  // ---- back button: return to the menu you opened a screen from ----
  bool _drawerTapped = false;
  bool _reopenDrawer = false;
  String _openGroup = '';

  void _markDrawerTap() {
    _drawerTapped = true;
    Future.delayed(const Duration(milliseconds: 700), () => _drawerTapped = false);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) routeObserver.subscribe(this, route);
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPushNext() {
    _reopenDrawer = _drawerTapped;
    _drawerTapped = false;
  }

  @override
  void didPopNext() {
    if (_reopenDrawer) {
      _reopenDrawer = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) scaffoldKey.currentState?.openEndDrawer();
      });
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkAutoReview());
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkAutoReview());
  }

  @override
  void didUpdateWidget(covariant HomeShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.entries.length != oldWidget.entries.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _checkAutoReview());
    }
  }

  void _checkAutoReview({bool force = false}) {
    if (!mounted || _reviewOpen) return;
    if (force) _reviewSkipped.clear();
    // only interrupt when this screen is the one in front (not while an entry is being typed)
    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) return;
    final pending = widget.entries.where((e) => needsReview(e) && !_reviewSkipped.contains(e.id)).toList();
    if (pending.isEmpty) return;
    _reviewOpen = true;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return AutoReviewSheet(
          entries: pending,
          onResolved: (e) {
            widget.onUpdateEntry(e);
            final key = payeeKey(payeeOf(e));
            if (key.isNotEmpty) widget.onSavePayeeRule(key, ruleOf(e));
          },
          onLater: () {
            for (final e in pending) {
              _reviewSkipped.add(e.id);
            }
          },
        );
      },
    ).whenComplete(() {
      _reviewOpen = false;
      for (final e in pending) {
        _reviewSkipped.add(e.id); // dismissed by swiping down: ask again next time the app opens
      }
    });
  }

  void openAutoTrack() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AutoTrackScreen(
          entries: widget.entries,
          onImportPending: widget.onImportAuto,
          onDeleteEntry: widget.onDeleteEntry,
          onReview: () {
            Navigator.pop(context);
            _checkAutoReview(force: true);
          },
          onUpdateEntry: widget.onUpdateEntry,
          onSavePayeeRule: widget.onSavePayeeRule,
        ),
      ),
    );
  }

  // A milk vendor's own household milk (separate from his customers).
  void openOwnMilk() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MilkScreen(
          milkLeaves: widget.milkLeaves,
          quantityOverrides: widget.milkQuantityOverrides,
          litresPerDay: widget.milkLitresPerDay,
          pricePerLitre: widget.milkPricePerLitre,
          milkmanPhone: widget.milkmanPhone,
          billName: widget.userName,
          offMonths: widget.milkOffMonths,
          onSetMonthOff: widget.onSetMilkMonthOff,
          onSetDayQuantity: widget.onSetDayQuantity,
          onResetDay: widget.onResetDay,
          onUpdateSettings: widget.onUpdateMilkSettings,
          onRecordPayment: widget.onAddEntry,
          onAddReminder: widget.onAddReminder,
          screenTitle: 'My Home Milk',
          homeUseEnabled: widget.milkHomeUse,
          onSetHomeUse: widget.onSetMilkHomeUse,
        ),
      ),
    );
  }

  void openVendorMilk({bool addCustomer = false}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VendorMilkScreen(
          vendorUid: widget.userId,
          customers: widget.milkCustomers,
          onAddCustomer: widget.onAddMilkCustomer,
          onUpdateCustomer: widget.onUpdateMilkCustomer,
          onDeleteCustomer: widget.onDeleteMilkCustomer,
          onAddEntry: widget.onAddEntry,
          onResolveLinkCode: widget.onResolveLinkCode,
          autoAdd: addCustomer,
          onOpenHomeMilk: openOwnMilk,
        ),
      ),
    );
  }

  void openEarnPlan() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EarnPlanScreen(
          plans: widget.earnPlans,
          entries: widget.entries,
          onSave: widget.onSaveEarnPlan,
          onDelete: widget.onDeleteEarnPlan,
          onAddEntry: widget.onAddEntry,
        ),
      ),
    );
  }

  void openLoans() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LendBorrowScreen(
          loans: widget.loans,
          onSave: widget.onSaveLoan,
          onDelete: widget.onDeleteLoan,
          onAddReminder: widget.onAddReminder,
          onDeleteReminder: widget.onDeleteReminder,
        ),
      ),
    );
  }

  void openKundli() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => KundliListScreen(
          profiles: widget.kundlis,
          lang: widget.lang,
          onSave: widget.onSaveKundli,
          onDelete: widget.onDeleteKundli,
        ),
      ),
    );
  }

  void openAutoHistory() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AutoHistoryScreen(
          entries: widget.entries,
          onUpdateEntry: widget.onUpdateEntry,
          onDeleteEntry: widget.onDeleteEntry,
          onSavePayeeRule: widget.onSavePayeeRule,
        ),
      ),
    );
  }

  void openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProfileScreen(
          name: widget.userName,
          email: widget.userEmail,
          photoB64: widget.profilePhoto,
          onSave: widget.onUpdateProfile,
        ),
      ),
    );
  }

  void openEntrySheet(String section, Category cat, String? vehicleType, {String? date, Entry? existing, Entry? prefill, VoidCallback? onSaved}) {
    if (section == 'home' && cat.key == 'milk' && existing == null && prefill == null) {
      if (widget.milkMode == 'vendor') {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) {
              return VendorMilkScreen(
                vendorUid: widget.userId,
                customers: widget.milkCustomers,
                onAddCustomer: widget.onAddMilkCustomer,
                onUpdateCustomer: widget.onUpdateMilkCustomer,
                onDeleteCustomer: widget.onDeleteMilkCustomer,
                onAddEntry: widget.onAddEntry,
                onResolveLinkCode: widget.onResolveLinkCode,
              );
            },
          ),
        );
        return;
      }
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) {
            return MilkScreen(
              milkLeaves: widget.milkLeaves,
              quantityOverrides: widget.milkQuantityOverrides,
              litresPerDay: widget.milkLitresPerDay,
              pricePerLitre: widget.milkPricePerLitre,
              milkmanPhone: widget.milkmanPhone,
              billName: widget.userName,
              offMonths: widget.milkOffMonths,
              onSetMonthOff: widget.onSetMilkMonthOff,
              onSetDayQuantity: widget.onSetDayQuantity,
              onResetDay: widget.onResetDay,
              onUpdateSettings: widget.onUpdateMilkSettings,
              onRecordPayment: widget.onAddEntry,
              onAddReminder: widget.onAddReminder,
            );
          },
        ),
      );
      return;
    }

    if (section == 'home' && cat.key == 'rent' && existing == null && prefill == null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RentSlipScreen(
            rentInfo: widget.rentInfo,
            lastReading: widget.electricityLastReading,
            ratePerUnit: widget.electricityRatePerUnit,
            entries: widget.entries,
            onSaveRentInfo: widget.onSaveRentInfo,
            onUpdateElectricitySettings: widget.onUpdateElectricitySettings,
            onAddEntry: widget.onAddEntry,
          ),
        ),
      );
      return;
    }

    if (section == 'home' && cat.key == 'electricity' && existing == null && prefill == null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) {
            return ElectricityScreen(
              lastReading: widget.electricityLastReading,
              ratePerUnit: widget.electricityRatePerUnit,
              onUpdateSettings: widget.onUpdateElectricitySettings,
              onRecordPayment: widget.onAddEntry,
              onOpenHistory: () => openHistory(section: 'home', category: 'electricity', title: 'Electricity bills'),
            );
          },
        ),
      );
      return;
    }

    if (section == 'home' && cat.key == 'gas' && existing == null && prefill == null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) {
            return GasScreen(
              lastCylinderDate: widget.gasLastCylinderDate,
              cylinderKg: widget.gasCylinderKg,
              onUpdateSettings: widget.onUpdateGasSettings,
              onRecordPayment: widget.onAddEntry,
              onOpenHistory: () => openHistory(section: 'home', category: 'gas', title: 'Gas cylinders'),
            );
          },
        ),
      );
      return;
    }

    if (section == 'home' && cat.key == 'water' && existing == null && prefill == null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) {
            return PresenceCalendarScreen(
              title: 'Water Tracker',
              categoryKey: 'water',
              instructionText: 'Tap the date when water arrived',
              presentLabel: 'Water Arrived',
              absentLabel: 'Water Did Not Arrive',
              presentDays: widget.waterPresentDays,
              ratePerDay: widget.waterRatePerDay,
              onMarkPresent: widget.onMarkWaterPresent,
              onUnmarkPresent: widget.onUnmarkWaterPresent,
              onUpdateRate: widget.onUpdateWaterRate,
              onRecordPayment: widget.onAddEntry,
              onAddReminder: widget.onAddReminder,
              onOpenHistory: () => openHistory(section: 'home', category: 'water', title: 'Water payments'),
            );
          },
        ),
      );
      return;
    }

    if (cat.key == 'emi' && existing == null && prefill == null && (section == 'home' || section == 'personal' || section == 'vehicle')) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => EmiScreen(
            section: section,
            vehicleType: vehicleType,
            emis: widget.emis,
            onSave: widget.onSaveEmi,
            onDelete: widget.onDeleteEmi,
            onAddEntry: widget.onAddEntry,
            onAddReminder: widget.onAddReminder,
            onDeleteReminder: widget.onDeleteReminder,
          ),
        ),
      );
      return;
    }
    if ((section == 'home' || section == 'personal') && cat.key == 'recharge' && existing == null && prefill == null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) {
            return RechargeScreen(
              section: section,
              entries: widget.entries,
              lastDate: widget.rechargeLastDate,
              onUpdateLastDate: widget.onUpdateRechargeLastDate,
              onRecordPayment: widget.onAddEntry,
              onAddReminder: widget.onAddReminder,
              onOpenHistory: () => openHistory(section: section, category: 'recharge', title: 'Recharges'),
            );
          },
        ),
      );
      return;
    }

    if (section == 'home' && (cat.key == 'ration' || cat.key == 'grocery') && existing == null && prefill == null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => GroceryScreen(onSave: widget.onAddEntry, history: widget.entries),
        ),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return EntrySheet(
          section: section,
          category: cat,
          vehicleType: vehicleType,
          date: date ?? todayISO(),
          existing: existing,
          prefill: prefill,
          history: widget.entries,
          lang: widget.lang,
          onSave: (e) {
            Entry finalEntry = e;
            // "Others" tile: typed name becomes a brand-new permanent tile from now on.
            if (cat.custom && e.customLabel.trim().isNotEmpty) {
              final sectionKey = customSectionKey(section, vehicleType);
              final newKey = widget.onEnsureCustomCategory(sectionKey, e.customLabel.trim());
              finalEntry = Entry(
                id: e.id,
                section: e.section,
                category: newKey,
                vehicleType: e.vehicleType,
                date: e.date,
                amount: e.amount,
                quantity: e.quantity,
                rate: e.rate,
                unitLabel: e.unitLabel,
                odometer: e.odometer,
                notes: e.notes,
                customLabel: '',
                createdAt: e.createdAt,
              );
            }
            if (existing != null) {
              widget.onUpdateEntry(finalEntry);
            } else {
              widget.onAddEntry(finalEntry);
            }
            Navigator.pop(context);
            onSaved?.call();
          },
        );
      },
    );
  }

  // Scan a receipt → the scan screen returns the confirmed section/category,
  // and the normal entry sheet opens pre-filled so nothing is saved blindly.
  Future<void> scanReceipt() async {
    final r = await Navigator.push<ReceiptResult>(
      context,
      MaterialPageRoute(builder: (_) => const ReceiptScanScreen()),
    );
    if (r == null || !mounted) return;
    final cat = findCat(r.section, r.vehicleType, r.categoryKey);
    if (cat == null) return;
    final prefill = Entry(
      id: '',
      section: r.section,
      category: r.categoryKey,
      vehicleType: r.vehicleType,
      date: r.dateISO,
      amount: r.amount,
      quantity: r.quantity,
      notes: r.merchant.isEmpty ? 'Scanned receipt' : 'Receipt: ${r.merchant}',
      customLabel: cat.custom ? r.merchant : '',
      createdAt: 0,
    );
    openEntrySheet(r.section, cat, r.vehicleType, date: r.dateISO, prefill: prefill);
  }

  void openPlanner({int tab = 0}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PlannerScreen(
          items: widget.planItems,
          lang: widget.lang,
          initialTab: tab,
          onAddItem: widget.onAddPlanItem,
          onUpdateItem: widget.onUpdatePlanItem,
          onDeleteItem: widget.onDeletePlanItem,
          onAddReminder: widget.onAddReminder,
          onDeleteReminder: widget.onDeleteReminder,
          onRecordExpense: recordPlanExpense,
          entries: widget.entries,
          prefs: widget.plannerPrefs,
          onUpdatePrefs: widget.onUpdatePlannerPrefs,
          tithiEvents: widget.tithiEvents,
          onOpenTithiEvents: openTithiEvents,
        ),
      ),
    );
  }

  void openTithiEvents() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TithiEventsScreen(
          events: widget.tithiEvents,
          lang: widget.lang,
          onAdd: widget.onAddTithiEvent,
          onUpdate: widget.onUpdateTithiEvent,
          onDelete: widget.onDeleteTithiEvent,
        ),
      ),
    );
  }

  // Past purchases of one category (all months and years) with price analytics.
  void openHistory({required String section, required String category, String? vehicleType, required String title}) {
    final list = historyFor(widget.entries, section: section, category: category, vehicleType: vehicleType);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => HistoryScreen(title: title, entries: list)),
    );
  }

  void openServiceTracker() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ServiceTrackerScreen(
          entries: widget.entries,
          settings: widget.serviceSettings,
          onUpdateSettings: widget.onUpdateServiceSettings,
          onRecordService: recordService,
        ),
      ),
    );
  }

  // Opens the normal entry form for a service, with the odometer pre-filled.
  void recordService(String vehicleType) {
    final cat = findCat('vehicle', vehicleType, 'service');
    if (cat == null) return;
    final info = computeServiceInfo(widget.entries, vehicleType, widget.serviceSettings[vehicleType] ?? ServiceSettings());
    final prefill = Entry(
      id: '',
      section: 'vehicle',
      category: 'service',
      vehicleType: vehicleType,
      date: todayISO(),
      amount: 0,
      odometer: info.currentKm,
      createdAt: 0,
    );
    openEntrySheet('vehicle', cat, vehicleType, date: todayISO(), prefill: prefill);
  }

  void markPlanDone(PlanItem it) {
    it.done = true;
    if (it.reminderId != null) {
      widget.onDeleteReminder(it.reminderId!);
      it.reminderId = null;
    }
    widget.onUpdatePlanItem(it);
  }

  // Turn a planned item into a real expense: pick the category, review the
  // pre-filled entry, and once saved the plan is ticked off.
  void recordPlanExpense(PlanItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return CategoryPickerSheet(
          onPick: (s, c, v) {
            Navigator.pop(context);
            final prefill = Entry(
              id: '',
              section: s,
              category: c.key,
              vehicleType: v,
              date: item.date,
              amount: item.amount,
              notes: item.occasionName.isEmpty ? item.title : '${item.occasionName}: ${item.title}',
              customLabel: c.custom ? item.title : '',
              createdAt: 0,
            );
            openEntrySheet(s, c, v, date: item.date, prefill: prefill, onSaved: () => markPlanDone(item));
          },
        );
      },
    );
  }

  void openGoals() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SavingsGoalsScreen(
          goals: widget.savingsGoals,
          onAdd: widget.onAddGoal,
          onUpdate: widget.onUpdateGoal,
          onDelete: widget.onDeleteGoal,
          onAddEntry: widget.onAddEntry,
          onDeleteEntry: widget.onDeleteEntry,
        ),
      ),
    );
  }

  void openEditEntry(Entry e) {
    final cat = findCat(e.section, e.vehicleType, e.category) ?? Category(e.category, e.label(), Icons.receipt_long, custom: true);
    openEntrySheet(e.section, cat, e.vehicleType, date: e.date, existing: e);
  }

  void showCategoryPickerForDate(String date) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return CategoryPickerSheet(
          onPick: (s, c, v) {
            Navigator.pop(context);
            openEntrySheet(s, c, v, date: date);
          },
        );
      },
    );
  }

  Future<void> confirmSignOut() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text('Sign out?'),
          content: const Text('You will be signed out from this device. Your data will come back once you log in again.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Sign Out')),
          ],
        );
      },
    );
    if (yes == true) {
      await widget.onSignOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      DashboardTab(
        entries: widget.entries,
        budgets: widget.budgets,
        reminders: widget.reminders,
        milkLeaves: widget.milkLeaves,
        milkQuantityOverrides: widget.milkQuantityOverrides,
        goals: widget.savingsGoals,
        onOpenGoals: openGoals,
        planItems: widget.planItems,
        onOpenPlanner: openPlanner,
        serviceSettings: widget.serviceSettings,
        onOpenService: openServiceTracker,
        milkOffMonths: widget.milkOffMonths,
        milkMode: widget.milkMode,
        milkHomeUse: widget.milkHomeUse,
        openingBalance: widget.openingBalance,
        onSetOpening: widget.onSetOpening,
        loans: widget.loans,
        earnPlans: widget.earnPlans,
        onOpenEarn: openEarnPlan,
        onOpenLoans: openLoans,
        milkLitresPerDay: widget.milkLitresPerDay,
        milkPricePerLitre: widget.milkPricePerLitre,
        onEditEntry: openEditEntry,
        lang: widget.lang,
      ),
      AddTab(
        onPick: openEntrySheet,
        entries: widget.entries,
        onEditEntry: openEditEntry,
        lang: widget.lang,
        onRemoveCustomCategory: widget.onRemoveCustomCategory,
        onScanReceipt: scanReceipt,
      ),
      CalendarTab(
        entries: widget.entries,
        onDelete: widget.onDeleteEntry,
        onAdd: showCategoryPickerForDate,
        onEdit: openEditEntry,
        lang: widget.lang,
      ),
      AnalyticsTab(entries: widget.entries, budgets: widget.budgets),
      SearchTab(entries: widget.entries, onDelete: widget.onDeleteEntry, onEdit: openEditEntry, lang: widget.lang),
    ];

    return PopScope(
      canPop: tabIndex == 0,
      onPopInvoked: (didPop) {
        if (!didPop) setState(() => tabIndex = 0);
      },
      child: Scaffold(
      key: scaffoldKey,
      appBar: AppBar(
        leadingWidth: 56,
        leading: Padding(
          padding: const EdgeInsets.all(9),
          child: GestureDetector(
            onTap: openProfile,
            child: ProfileAvatar(photoB64: widget.profilePhoto, name: widget.userName, radius: 16),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(appName, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
            if (widget.userName.isNotEmpty)
              Text('Hi, ${widget.userName}', style: const TextStyle(fontSize: 11.5, color: goldColor)),
          ],
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [heroDark2, bgDark], begin: Alignment.topLeft, end: Alignment.bottomRight),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Search all expenses',
            onPressed: () => setState(() => tabIndex = tabs.length - 1),
          ),
          if (widget.pin != null) IconButton(icon: const Icon(Icons.lock), onPressed: widget.onLock),
          IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => scaffoldKey.currentState?.openEndDrawer(),
          ),
        ],
      ),
      endDrawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            GestureDetector(
              onTap: () {
                Navigator.pop(context);
                _markDrawerTap();
                openProfile();
              },
              child: Container(
                padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 22, 20, 20),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [heroDark2, bgDark], begin: Alignment.topLeft, end: Alignment.bottomRight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        ProfileAvatar(photoB64: widget.profilePhoto, name: widget.userName, radius: 36),
                        const Spacer(),
                        const Icon(Icons.edit_outlined, color: goldColor, size: 20),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      (widget.userName.trim().isEmpty ? 'WELCOME' : widget.userName.trim()).toUpperCase(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: 1.2),
                    ),
                    const SizedBox(height: 4),
                    Text(widget.userEmail, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                    const SizedBox(height: 8),
                    const Text("Developed by HOUSE OF D'VISHA", style: TextStyle(color: goldColor, fontSize: 11, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
            Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                initiallyExpanded: _openGroup == 'Money & Auto Tracking',
                onExpansionChanged: (open) {
                  if (open) {
                    _openGroup = 'Money & Auto Tracking';
                  } else if (_openGroup == 'Money & Auto Tracking') {
                    _openGroup = '';
                  }
                },
                leading: const Icon(Icons.account_balance_wallet_outlined, color: goldColor),
                title: const Text('Money & Auto Tracking', style: TextStyle(fontWeight: FontWeight.bold)),
                children: [
                  ListTile(
              contentPadding: const EdgeInsets.only(left: 30, right: 16),
              leading: const Icon(Icons.trending_up),
              title: const Text('Earning Goal'),
              subtitle: const Text('Monthly and daily roadmap', style: TextStyle(fontSize: 11)),
              onTap: () {
                Navigator.pop(context);
                _markDrawerTap();
                openEarnPlan();
              },
            ),
            ListTile(
              contentPadding: const EdgeInsets.only(left: 30, right: 16),
              leading: const Icon(Icons.handshake_outlined),
              title: const Text('Udhar'),
              subtitle: const Text('Money given or taken', style: TextStyle(fontSize: 11)),
              onTap: () {
                Navigator.pop(context);
                _markDrawerTap();
                openLoans();
              },
            ),
                  ListTile(
              contentPadding: const EdgeInsets.only(left: 30, right: 16),
              leading: const Icon(Icons.swap_vert),
              title: const Text('Transaction History'),
              subtitle: const Text('Money in and out', style: TextStyle(fontSize: 11)),
              onTap: () {
                Navigator.pop(context);
                _markDrawerTap();
                openAutoHistory();
              },
            ),
            ListTile(
              contentPadding: const EdgeInsets.only(left: 30, right: 16),
              leading: const Icon(Icons.bolt),
              title: const Text('Auto Tracking'),
              subtitle: const Text('Bank & UPI SMS, voice', style: TextStyle(fontSize: 11)),
              onTap: () {
                Navigator.pop(context);
                _markDrawerTap();
                openAutoTrack();
              },
            ),
                  ListTile(
              contentPadding: const EdgeInsets.only(left: 30, right: 16),
              leading: const Icon(Icons.flag_outlined),
              title: const Text('Savings Goals'),
              onTap: () {
                Navigator.pop(context);
                _markDrawerTap();
                openGoals();
              },
            ),
                  ListTile(
              contentPadding: const EdgeInsets.only(left: 30, right: 16),
              leading: const Icon(Icons.repeat),
              title: const Text('Recurring Expenses'),
              onTap: () {
                Navigator.pop(context);
                _markDrawerTap();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) {
                      return RecurringExpensesScreen(
                        recurringExpenses: widget.recurringExpenses,
                        onAdd: widget.onAddRecurring,
                        onUpdate: widget.onUpdateRecurring,
                        onDelete: widget.onDeleteRecurring,
                      );
                    },
                  ),
                );
              },
            ),
                  ListTile(
              contentPadding: const EdgeInsets.only(left: 30, right: 16),
              leading: const Icon(Icons.picture_as_pdf_outlined),
              title: const Text('Monthly Report'),
              onTap: () {
                Navigator.pop(context);
                _markDrawerTap();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) {
                      return MonthlyReportScreen(entries: widget.entries, budgets: widget.budgets);
                    },
                  ),
                );
              },
            ),
                  ListTile(
              contentPadding: const EdgeInsets.only(left: 30, right: 16),
              leading: const Icon(Icons.download),
              title: const Text('Export / Backup'),
              onTap: () {
                Navigator.pop(context);
                _markDrawerTap();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) {
                      return ExportScreen(
                        entries: widget.entries,
                        reminders: widget.reminders,
                        onRestore: widget.onRestore,
                      );
                    },
                  ),
                );
              },
            ),
                ],
              ),
            ),
            Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                initiallyExpanded: _openGroup == 'Home & Vehicle',
                onExpansionChanged: (open) {
                  if (open) {
                    _openGroup = 'Home & Vehicle';
                  } else if (_openGroup == 'Home & Vehicle') {
                    _openGroup = '';
                  }
                },
                leading: const Icon(Icons.home_work_outlined, color: goldColor),
                title: const Text('Home & Vehicle', style: TextStyle(fontWeight: FontWeight.bold)),
                children: [
                  ListTile(
              contentPadding: const EdgeInsets.only(left: 30, right: 16),
              leading: const Icon(Icons.build_circle_outlined),
              title: const Text('Service Reminders'),
              onTap: () {
                Navigator.pop(context);
                _markDrawerTap();
                openServiceTracker();
              },
            ),
                  if (widget.milkMode == 'vendor') ...[
              ListTile(
                contentPadding: const EdgeInsets.only(left: 30, right: 16),
                leading: const Icon(Icons.groups_outlined),
                title: const Text('Milk Customers'),
                subtitle: const Text('Daily milk, bills, payments', style: TextStyle(fontSize: 11)),
                onTap: () {
                  Navigator.pop(context);
                  _markDrawerTap();
                  openVendorMilk();
                },
              ),
              ListTile(
                contentPadding: const EdgeInsets.only(left: 30, right: 16),
                leading: const Icon(Icons.home_outlined),
                title: const Text('My Home Milk'),
                subtitle: const Text('Milk used in your own house', style: TextStyle(fontSize: 11)),
                onTap: () {
                  Navigator.pop(context);
                  _markDrawerTap();
                  openOwnMilk();
                },
              ),
              ListTile(
                contentPadding: const EdgeInsets.only(left: 30, right: 16),
                leading: const Icon(Icons.qr_code_scanner),
                title: const Text('Add Customer (scan QR)'),
                onTap: () {
                  Navigator.pop(context);
                  _markDrawerTap();
                  openVendorMilk(addCustomer: true);
                },
              ),
              ] else
              ListTile(
              contentPadding: const EdgeInsets.only(left: 30, right: 16),
              leading: const Icon(Icons.link),
              title: const Text('My Milk Link'),
              subtitle: const Text('Code and QR for your milkman', style: TextStyle(fontSize: 11)),
              onTap: () {
                Navigator.pop(context);
                _markDrawerTap();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MyMilkLinkScreen(onEnsureLinkCode: widget.onEnsureMilkLinkCode),
                  ),
                );
              },
            ),
                ],
              ),
            ),
            Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                initiallyExpanded: _openGroup == 'Planner & Panchang',
                onExpansionChanged: (open) {
                  if (open) {
                    _openGroup = 'Planner & Panchang';
                  } else if (_openGroup == 'Planner & Panchang') {
                    _openGroup = '';
                  }
                },
                leading: const Icon(Icons.event_note_outlined, color: goldColor),
                title: const Text('Planner & Panchang', style: TextStyle(fontWeight: FontWeight.bold)),
                children: [
                  ListTile(
              contentPadding: const EdgeInsets.only(left: 30, right: 16),
              leading: const Icon(Icons.auto_awesome),
              title: const Text('Kundli'),
              subtitle: const Text('Birth chart in Hindi and English', style: TextStyle(fontSize: 11)),
              onTap: () {
                Navigator.pop(context);
                _markDrawerTap();
                openKundli();
              },
            ),
                  ListTile(
              contentPadding: const EdgeInsets.only(left: 30, right: 16),
              leading: const Icon(Icons.event_note_outlined),
              title: const Text('Planner & Panchang'),
              onTap: () {
                Navigator.pop(context);
                _markDrawerTap();
                openPlanner();
              },
            ),
                  ListTile(
              contentPadding: const EdgeInsets.only(left: 30, right: 16),
              leading: const Icon(Icons.cake_outlined),
              title: const Text('Hindu Birthdays & Shraddh'),
              onTap: () {
                Navigator.pop(context);
                _markDrawerTap();
                openTithiEvents();
              },
            ),
                  ListTile(
              contentPadding: const EdgeInsets.only(left: 30, right: 16),
              leading: const Icon(Icons.notifications),
              title: const Text('Reminders'),
              onTap: () {
                Navigator.pop(context);
                _markDrawerTap();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) {
                      return RemindersScreen(
                        reminders: widget.reminders,
                        onAdd: widget.onAddReminder,
                        onToggle: widget.onToggleReminder,
                        onDelete: widget.onDeleteReminder,
                      );
                    },
                  ),
                );
              },
            ),
                ],
              ),
            ),
            Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                initiallyExpanded: _openGroup == 'Settings & Help',
                onExpansionChanged: (open) {
                  if (open) {
                    _openGroup = 'Settings & Help';
                  } else if (_openGroup == 'Settings & Help') {
                    _openGroup = '';
                  }
                },
                leading: const Icon(Icons.settings_outlined, color: goldColor),
                title: const Text('Settings & Help', style: TextStyle(fontWeight: FontWeight.bold)),
                children: [
                  ListTile(
              contentPadding: const EdgeInsets.only(left: 30, right: 16),
              leading: const Icon(Icons.settings),
              title: const Text('Settings'),
              onTap: () {
                Navigator.pop(context);
                _markDrawerTap();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) {
                      return SettingsScreen(
            appLock: widget.appLock,
            bioUnlock: widget.bioUnlock,
            onSetSecurity: widget.onSetSecurity,
                        dark: widget.dark,
                        lang: widget.lang,
                        budgets: widget.budgets,
                        pin: widget.pin,
                        milkMode: widget.milkMode,
                        onUpdate: widget.onUpdateSettings,
                      );
                    },
                  ),
                );
              },
            ),
                  ListTile(
              contentPadding: const EdgeInsets.only(left: 30, right: 16),
              leading: const Icon(Icons.share_outlined),
              title: const Text('Share App'),
              onTap: () {
                Navigator.pop(context);
                _markDrawerTap();
                Share.share(
                  'I use $appName to track my daily expenses, milk accounts, and vehicle petrol/km costing. You should try it too!',
                  subject: appName,
                );
              },
            ),
                  ListTile(
              contentPadding: const EdgeInsets.only(left: 30, right: 16),
              leading: const Icon(Icons.feedback_outlined),
              title: const Text('Feedback / Suggestion'),
              onTap: () {
                Navigator.pop(context);
                _markDrawerTap();
                Navigator.push(context, MaterialPageRoute(builder: (_) => const FeedbackScreen()));
              },
            ),
                  ListTile(
              contentPadding: const EdgeInsets.only(left: 30, right: 16),
              leading: const Icon(Icons.info_outline),
              title: const Text('About Us'),
              onTap: () {
                Navigator.pop(context);
                _markDrawerTap();
                Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutScreen()));
              },
            ),
            ListTile(
              contentPadding: const EdgeInsets.only(left: 30, right: 16),
              leading: const Icon(Icons.delete_forever_outlined, color: expenseColor),
              title: const Text('Delete Account', style: TextStyle(color: expenseColor)),
              onTap: () {
                Navigator.pop(context);
                _markDrawerTap();
                Navigator.push(context, MaterialPageRoute(builder: (_) => DeleteAccountScreen(email: widget.userEmail)));
              },
            ),
                ],
              ),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: expenseColor),
              title: const Text('Sign Out', style: TextStyle(color: expenseColor)),
              onTap: () {
                Navigator.pop(context);
                _markDrawerTap();
                confirmSignOut();
              },
            ),
          ],
        ),
      ),
      body: tabs[tabIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: tabIndex,
        onDestinationSelected: (i) => setState(() => tabIndex = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.dashboard), label: navLabelFor('Dashboard', widget.lang)),
          NavigationDestination(icon: const Icon(Icons.add_circle), label: navLabelFor('Add', widget.lang)),
          NavigationDestination(icon: const Icon(Icons.calendar_month), label: navLabelFor('Calendar', widget.lang)),
          NavigationDestination(icon: const Icon(Icons.bar_chart), label: navLabelFor('Analytics', widget.lang)),
          NavigationDestination(icon: const Icon(Icons.search), label: navLabelFor('Search', widget.lang)),
        ],
      ),
    ),
    );
  }
}
