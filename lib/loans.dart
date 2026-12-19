// Money lent to or borrowed from people (udhar). Kept apart from expenses and income.

class LoanPayment {
  final String date; // yyyy-MM-dd
  final double amount;
  const LoanPayment(this.date, this.amount);

  Map<String, dynamic> toJson() => {'date': date, 'amount': amount};
  factory LoanPayment.fromJson(Map<String, dynamic> j) =>
      LoanPayment((j['date'] ?? '').toString(), (j['amount'] as num?)?.toDouble() ?? 0);
}

class Loan {
  String id;
  String person;
  double amount;
  bool gave; // true: I gave (will get back), false: I took (have to return)
  String date; // yyyy-MM-dd the money changed hands
  String? due; // yyyy-MM-dd the money is to be returned
  String note;
  List<LoanPayment> payments; // part or full returns
  String reminderId; // the reminder made for the due date

  Loan({
    required this.id,
    required this.person,
    required this.amount,
    required this.gave,
    required this.date,
    this.due,
    this.note = '',
    List<LoanPayment>? payments,
    this.reminderId = '',
  }) : payments = payments ?? [];

  double get paid => payments.fold(0.0, (a, p) => a + p.amount);
  double get pending => (amount - paid) > 0 ? amount - paid : 0;
  bool get settled => pending <= 0.5;

  Map<String, dynamic> toJson() => {
        'id': id,
        'person': person,
        'amount': amount,
        'gave': gave,
        'date': date,
        'due': due,
        'note': note,
        'payments': payments.map((p) => p.toJson()).toList(),
        'reminderId': reminderId,
      };

  factory Loan.fromJson(Map<String, dynamic> j) => Loan(
        id: (j['id'] ?? '').toString(),
        person: (j['person'] ?? '').toString(),
        amount: (j['amount'] as num?)?.toDouble() ?? 0,
        gave: j['gave'] != false,
        date: (j['date'] ?? '').toString(),
        due: j['due']?.toString(),
        note: (j['note'] ?? '').toString(),
        payments: (j['payments'] as List? ?? []).whereType<Map>().map((m) => LoanPayment.fromJson(Map<String, dynamic>.from(m))).toList(),
        reminderId: (j['reminderId'] ?? '').toString(),
      );
}

double lentOutstanding(List<Loan> loans) => loans.where((l) => l.gave).fold(0.0, (a, l) => a + l.pending);
double borrowedOutstanding(List<Loan> loans) => loans.where((l) => !l.gave).fold(0.0, (a, l) => a + l.pending);
