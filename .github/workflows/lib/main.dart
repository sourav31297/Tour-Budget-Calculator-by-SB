import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

void main() {
  runApp(const TourExpenseApp());
}

class TourExpenseApp extends StatelessWidget {
  const TourExpenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tour Expense Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF0F4C5C),
        scaffoldBackgroundColor: const Color(0xFFF4F8F9),
      ),
      home: const TourHomeScreen(),
    );
  }
}

class Member {
  String name;
  double initialDeposit;
  double additionalDeposit;

  Member({
    required this.name,
    required this.initialDeposit,
    this.additionalDeposit = 0,
  });

  double get totalContributed => initialDeposit + additionalDeposit;

  Map<String, dynamic> toJson() => {
        'name': name,
        'initialDeposit': initialDeposit,
        'additionalDeposit': additionalDeposit,
      };

  factory Member.fromJson(Map<String, dynamic> json) => Member(
        name: json['name'] as String,
        initialDeposit: (json['initialDeposit'] as num).toDouble(),
        additionalDeposit: (json['additionalDeposit'] as num).toDouble(),
      );
}

class ExpenseItem {
  final String id;
  final String title;
  final String category;
  final String paidBy;
  final bool isPersonal;
  final String? forWhom;
  final double amount;
  final String paymentMethod;
  final String day;

  ExpenseItem({
    required this.id,
    required this.title,
    required this.category,
    required this.paidBy,
    required this.isPersonal,
    this.forWhom,
    required this.amount,
    required this.paymentMethod,
    required this.day,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'paidBy': paidBy,
        'isPersonal': isPersonal,
        'forWhom': forWhom,
        'amount': amount,
        'paymentMethod': paymentMethod,
        'day': day,
      };

  factory ExpenseItem.fromJson(Map<String, dynamic> json) => ExpenseItem(
        id: json['id'] as String,
        title: json['title'] as String,
        category: json['category'] as String,
        paidBy: json['paidBy'] as String,
        isPersonal: json['isPersonal'] as bool,
        forWhom: json['forWhom'] as String?,
        amount: (json['amount'] as num).toDouble(),
        paymentMethod: json['paymentMethod'] as String,
        day: json['day'] as String,
      );
}

class TourHomeScreen extends StatefulWidget {
  const TourHomeScreen({super.key});

  @override
  State<TourHomeScreen> createState() => _TourHomeScreenState();
}

class _TourHomeScreenState extends State<TourHomeScreen> {
  static const String _membersKey = 'tour_members_v1';
  static const String _expensesKey = 'tour_expenses_v1';
  static const String _tripNameKey = 'tour_trip_name_v1';
  static const String _budgetKey = 'tour_budget_v1';

  int _selectedIndex = 0;
  bool _isLoading = true;

  String tripName = "Cox's Bazar Winter Retreat";
  double estimatedBudget = 57000;

  List<Member> _members = [];
  List<ExpenseItem> _expenses = [];

  @override
  void initState() {
    super.initState();
    _loadSavedData();
  }

  Future<void> _loadSavedData() async {
    final prefs = await SharedPreferences.getInstance();
    final membersRaw = prefs.getString(_membersKey);
    final expensesRaw = prefs.getString(_expensesKey);
    final savedTripName = prefs.getString(_tripNameKey);
    final savedBudget = prefs.getDouble(_budgetKey);

    if (savedTripName != null && savedTripName.trim().isNotEmpty) {
      tripName = savedTripName;
    }
    if (savedBudget != null && savedBudget > 0) {
      estimatedBudget = savedBudget;
    }

    if (membersRaw != null && expensesRaw != null) {
      final List<dynamic> mList = jsonDecode(membersRaw);
      final List<dynamic> eList = jsonDecode(expensesRaw);
      _members = mList.map((e) => Member.fromJson(e)).toList();
      _expenses = eList.map((e) => ExpenseItem.fromJson(e)).toList();
    } else {
      _loadDefaultSampleData();
      await _saveAllData();
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  void _loadDefaultSampleData() {
    tripName = "Cox's Bazar Winter Retreat";
    estimatedBudget = 57000;
    _members = [
      Member(name: 'Sourav', initialDeposit: 10000, additionalDeposit: 2000),
      Member(name: 'Rafiq', initialDeposit: 10000, additionalDeposit: 0),
      Member(name: 'Tanvir', initialDeposit: 10000, additionalDeposit: 1500),
      Member(name: 'Nabil', initialDeposit: 10000, additionalDeposit: 0),
      Member(name: 'Mahmud', initialDeposit: 10000, additionalDeposit: 1000),
    ];
    _expenses = [
      ExpenseItem(
        id: '1',
        title: "AC Bus Tickets (5 Seats)",
        category: "Transport",
        paidBy: "Sourav",
        isPersonal: false,
        amount: 10000,
        paymentMethod: "bKash",
        day: "Day 1",
      ),
      ExpenseItem(
        id: '2',
        title: "Highway Breakfast & Tea",
        category: "Food & Dining",
        paidBy: "Rafiq",
        isPersonal: false,
        amount: 1250,
        paymentMethod: "Cash",
        day: "Day 1",
      ),
      ExpenseItem(
        id: '3',
        title: "Resort Advance (2 Rooms)",
        category: "Hotel",
        paidBy: "Sourav",
        isPersonal: false,
        amount: 16000,
        paymentMethod: "Card",
        day: "Day 1",
      ),
      ExpenseItem(
        id: '4',
        title: "Parasailing Adventure",
        category: "Sightseeing",
        paidBy: "Tanvir",
        isPersonal: true,
        forWhom: "Tanvir",
        amount: 2500,
        paymentMethod: "Cash",
        day: "Day 2",
      ),
      ExpenseItem(
        id: '5',
        title: "Beachside BBQ Dinner",
        category: "Food & Dining",
        paidBy: "Mahmud",
        isPersonal: false,
        amount: 4500,
        paymentMethod: "bKash",
        day: "Day 2",
      ),
    ];
  }

  Future<void> _saveAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _membersKey, jsonEncode(_members.map((m) => m.toJson()).toList()));
    await prefs.setString(
        _expensesKey, jsonEncode(_expenses.map((e) => e.toJson()).toList()));
    await prefs.setString(_tripNameKey, tripName);
    await prefs.setDouble(_budgetKey, estimatedBudget);
  }

  double get totalDeposit =>
      _members.fold(0, (sum, m) => sum + m.totalContributed);

  double get totalExpense => _expenses.fold(0, (sum, e) => sum + e.amount);

  double get sharedExpense =>
      _expenses.where((e) => !e.isPersonal).fold(0, (sum, e) => sum + e.amount);

  double get perPersonSharedCost =>
      _members.isEmpty ? 0 : sharedExpense / _members.length;

  double get remainingBalance => totalDeposit - totalExpense;

  double personalExpenseFor(String memberName) => _expenses
      .where((e) => e.isPersonal && e.forWhom == memberName)
      .fold(0, (sum, e) => sum + e.amount);

  String _formatBDT(double value) {
    final intVal = value.round();
    final str = intVal.abs().toString();
    final reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    final formatted = str.replaceAllMapped(reg, (Match m) => '${m[1]},');
    return intVal < 0 ? '-৳$formatted' : '৳$formatted';
  }

  String _formatPdfNum(double value) {
    final intVal = value.round();
    final str = intVal.abs().toString();
    final reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    final formatted = str.replaceAllMapped(reg, (Match m) => '${m[1]},');
    return intVal < 0 ? '-BDT $formatted' : 'BDT $formatted';
  }

  // ===========================================================================
  // PDF REPORT GENERATOR & SHARE/PRINT PREVIEW
  // ===========================================================================
  Future<void> _generateAndSharePdfReport() async {
    final pdf = pw.Document();
    final primaryColor = PdfColor.fromHex('#0F4C5C');
    final lightBg = PdfColor.fromHex('#F1F7F8');
    final borderColor = PdfColor.fromHex('#CBD5E1');

    final now = DateTime.now();
    final dateStr =
        "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (pw.Context context) {
          return [
            // Header Banner
            pw.Container(
              padding: const pw.EdgeInsets.all(16),
              decoration: pw.BoxDecoration(
                color: primaryColor,
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        tripName,
                        style: pw.TextStyle(
                          color: PdfColors.white,
                          fontSize: 18,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        "Group Tour Financial & Settlement Report",
                        style: const pw.TextStyle(
                          color: PdfColors.white,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                  pw.Text(
                    "Date: $dateStr\nMembers: ${_members.length}",
                    textAlign: pw.TextAlign.right,
                    style: const pw.TextStyle(
                      color: PdfColors.white,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 16),

            // KPI Summary Grid
            pw.Text(
              "1. Financial Overview",
              style: pw.TextStyle(
                fontSize: 13,
                fontWeight: pw.FontWeight.bold,
                color: primaryColor,
              ),
            ),
            pw.SizedBox(height: 8),
            pw.Table(
              border: pw.TableBorder.all(color: borderColor, width: 0.7),
              children: [
                pw.TableRow(
                  decoration: pw.BoxDecoration(color: lightBg),
                  children: [
                    _pdfCell("Estimated Budget", isHeader: true),
                    _pdfCell("Total Deposits", isHeader: true),
                    _pdfCell("Total Spent", isHeader: true),
                    _pdfCell("Remaining Fund", isHeader: true),
                  ],
                ),
                pw.TableRow(
                  children: [
                    _pdfCell(_formatPdfNum(estimatedBudget)),
                    _pdfCell(_formatPdfNum(totalDeposit)),
                    _pdfCell(_formatPdfNum(totalExpense)),
                    _pdfCell(_formatPdfNum(remainingBalance), isBold: true),
                  ],
                ),
                pw.TableRow(
                  decoration: pw.BoxDecoration(color: lightBg),
                  children: [
                    _pdfCell("Shared Expense Pool", isHeader: true),
                    _pdfCell("Per Person Shared Cost", isHeader: true),
                    _pdfCell("Personal Expenses", isHeader: true),
                    _pdfCell("Total Transactions", isHeader: true),
                  ],
                ),
                pw.TableRow(
                  children: [
                    _pdfCell(_formatPdfNum(sharedExpense)),
                    _pdfCell(_formatPdfNum(perPersonSharedCost), isBold: true),
                    _pdfCell(_formatPdfNum(totalExpense - sharedExpense)),
                    _pdfCell("${_expenses.length} Items"),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 18),

            // Members & Settlement Table
            pw.Text(
              "2. Members Contribution & Final Settlement",
              style: pw.TextStyle(
                fontSize: 13,
                fontWeight: pw.FontWeight.bold,
                color: primaryColor,
              ),
            ),
            pw.SizedBox(height: 8),
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(
                color: PdfColors.white,
                fontWeight: pw.FontWeight.bold,
                fontSize: 9.5,
              ),
              headerDecoration: pw.BoxDecoration(color: primaryColor),
              cellStyle: const pw.TextStyle(fontSize: 9.5),
              border: pw.TableBorder.all(color: borderColor, width: 0.6),
              cellAlignment: pw.Alignment.centerRight,
              headerAlignments: {
                0: pw.Alignment.centerLeft,
                6: pw.Alignment.center,
              },
              cellAlignments: {
                0: pw.Alignment.centerLeft,
                6: pw.Alignment.center,
              },
              headers: [
                'Member',
                'Deposit',
                'Shared Cost',
                'Personal',
                'Total Payable',
                'Net Balance',
                'Status'
              ],
              data: _members.map((m) {
                final personal = personalExpenseFor(m.name);
                final payable = perPersonSharedCost + personal;
                final balance = m.totalContributed - payable;
                final status = balance > 0.5
                    ? 'Will Receive'
                    : balance < -0.5
                        ? 'Will Pay'
                        : 'Settled';
                return [
                  m.name,
                  _formatPdfNum(m.totalContributed),
                  _formatPdfNum(perPersonSharedCost),
                  _formatPdfNum(personal),
                  _formatPdfNum(payable),
                  _formatPdfNum(balance.abs()),
                  status,
                ];
              }).toList(),
            ),
            pw.SizedBox(height: 18),

            // Daily Expense Log Table
            pw.Text(
              "3. Detailed Expense Log",
              style: pw.TextStyle(
                fontSize: 13,
                fontWeight: pw.FontWeight.bold,
                color: primaryColor,
              ),
            ),
            pw.SizedBox(height: 8),
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(
                color: PdfColors.white,
                fontWeight: pw.FontWeight.bold,
                fontSize: 9,
              ),
              headerDecoration: pw.BoxDecoration(color: primaryColor),
              cellStyle: const pw.TextStyle(fontSize: 9),
              border: pw.TableBorder.all(color: borderColor, width: 0.6),
              headerAlignments: {
                0: pw.Alignment.center,
                1: pw.Alignment.centerLeft,
                2: pw.Alignment.centerLeft,
                3: pw.Alignment.centerLeft,
                4: pw.Alignment.center,
                5: pw.Alignment.centerRight,
              },
              cellAlignments: {
                0: pw.Alignment.center,
                1: pw.Alignment.centerLeft,
                2: pw.Alignment.centerLeft,
                3: pw.Alignment.centerLeft,
                4: pw.Alignment.center,
                5: pw.Alignment.centerRight,
              },
              headers: [
                'Day',
                'Description',
                'Category',
                'Paid By',
                'Type / For',
                'Amount'
              ],
              data: _expenses.map((e) {
                return [
                  e.day,
                  e.title,
                  e.category,
                  "${e.paidBy} (${e.paymentMethod})",
                  e.isPersonal ? "Personal (${e.forWhom})" : "Shared (All)",
                  _formatPdfNum(e.amount),
                ];
              }).toList(),
            ),
          ];
        },
      ),
    );

    final safeFilename =
        "${tripName.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_')}_Report.pdf";

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: safeFilename,
    );
  }

  pw.Widget _pdfCell(String text,
      {bool isHeader = false, bool isBold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 9.5,
          fontWeight: (isHeader || isBold)
              ? pw.FontWeight.bold
              : pw.FontWeight.normal,
        ),
      ),
    );
  }

  void _confirmResetAllData() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("সব ডাটা রিসেট করবেন?"),
        content: const Text(
          "আপনি চাইলে একদম ফাঁকা নতুন ট্যুর শুরু করতে পারেন অথবা ডিফল্ট স্যাম্পল ডাটায় ফিরে যেতে পারেন। বর্তমান সব খরচ ও মেম্বার ডাটা মুছে যাবে।",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("বাতিল"),
          ),
          TextButton(
            onPressed: () async {
              setState(() {
                tripName = "New Tour";
                estimatedBudget = 50000;
                _members = [];
                _expenses = [];
              });
              await _saveAllData();
              if (ctx.mounted) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("নতুন ফাঁকা ট্যুর শুরু হয়েছে")),
                );
              }
            },
            child: const Text("ফাঁকা নতুন ট্যুর"),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () async {
              setState(() {
                _loadDefaultSampleData();
              });
              await _saveAllData();
              if (ctx.mounted) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("সব ডাটা রিসেট করা হয়েছে")),
                );
              }
            },
            child: const Text("রিসেট করুন"),
          ),
        ],
      ),
    );
  }

  void _openEditTripDialog() {
    final nameCtrl = TextEditingController(text: tripName);
    final budgetCtrl =
        TextEditingController(text: estimatedBudget.toStringAsFixed(0));

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("ট্যুরের তথ্য এডিট করুন"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                labelText: "ট্যুরের নাম (Trip Name)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: budgetCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "আনুমানিক বাজেট (Estimated Budget - BDT)",
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("বাতিল"),
          ),
          FilledButton(
            onPressed: () async {
              final newName = nameCtrl.text.trim();
              final newBudget = double.tryParse(budgetCtrl.text.trim());
              if (newName.isEmpty || newBudget == null || newBudget <= 0) {
                return;
              }
              setState(() {
                tripName = newName;
                estimatedBudget = newBudget;
              });
              await _saveAllData();
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text("সেভ করুন"),
          ),
        ],
      ),
    );
  }

  void _openMemberDialog({Member? existingMember, int? index}) {
    final nameCtrl = TextEditingController(text: existingMember?.name ?? '');
    final initCtrl = TextEditingController(
        text: existingMember != null
            ? existingMember.initialDeposit.toStringAsFixed(0)
            : '10000');
    final addCtrl = TextEditingController(
        text: existingMember != null
            ? existingMember.additionalDeposit.toStringAsFixed(0)
            : '0');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existingMember == null
            ? "নতুন মেম্বার যুক্ত করুন"
            : "মেম্বার এডিট করুন"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: "মেম্বারের নাম",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: initCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "প্রাথমিক জমা (Initial Deposit - BDT)",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: addCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "অতিরিক্ত জমা (Additional Deposit - BDT)",
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("বাতিল"),
          ),
          FilledButton(
            onPressed: () async {
              final name = nameCtrl.text.trim();
              final initVal = double.tryParse(initCtrl.text.trim()) ?? 0;
              final addVal = double.tryParse(addCtrl.text.trim()) ?? 0;
              if (name.isEmpty) return;

              setState(() {
                if (existingMember != null && index != null) {
                  _members[index] = Member(
                    name: name,
                    initialDeposit: initVal,
                    additionalDeposit: addVal,
                  );
                } else {
                  _members.add(Member(
                    name: name,
                    initialDeposit: initVal,
                    additionalDeposit: addVal,
                  ));
                }
              });
              await _saveAllData();
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text("সেভ করুন"),
          ),
        ],
      ),
    );
  }

  void _openAddExpenseSheet() {
    if (_members.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("আগে অন্তত একজন মেম্বার যুক্ত করুন")),
      );
      return;
    }

    final titleCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    String selectedCategory = 'Food & Dining';
    String selectedPaidBy = _members.first.name;
    String selectedMethod = 'Cash';
    String selectedDay = 'Day 1';
    bool isPersonal = false;
    String selectedForWhom = _members.first.name;

    final categories = [
      'Transport',
      'Hotel',
      'Food & Dining',
      'Sightseeing',
      'Shopping/Misc'
    ];
    final methods = ['Cash', 'bKash', 'Nagad', 'Card'];
    final days = ['Day 1', 'Day 2', 'Day 3', 'Day 4', 'Day 5'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "নতুন খরচ যুক্ত করুন (Add Expense)",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(
                        labelText: "খরচের বিবরণ (Description)",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: amountCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "টাকার পরিমাণ (BDT)",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: selectedCategory,
                            decoration: const InputDecoration(
                              labelText: "ক্যাটাগরি",
                              border: OutlineInputBorder(),
                            ),
                            items: categories
                                .map((c) =>
                                    DropdownMenuItem(value: c, child: Text(c)))
                                .toList(),
                            onChanged: (v) =>
                                setModalState(() => selectedCategory = v!),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: selectedDay,
                            decoration: const InputDecoration(
                              labelText: "দিন",
                              border: OutlineInputBorder(),
                            ),
                            items: days
                                .map((d) =>
                                    DropdownMenuItem(value: d, child: Text(d)))
                                .toList(),
                            onChanged: (v) =>
                                setModalState(() => selectedDay = v!),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: selectedPaidBy,
                            decoration: const InputDecoration(
                              labelText: "কে পরিশোধ করেছেন",
                              border: OutlineInputBorder(),
                            ),
                            items: _members
                                .map((m) => DropdownMenuItem(
                                    value: m.name, child: Text(m.name)))
                                .toList(),
                            onChanged: (v) =>
                                setModalState(() => selectedPaidBy = v!),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: selectedMethod,
                            decoration: const InputDecoration(
                              labelText: "মাধ্যম",
                              border: OutlineInputBorder(),
                            ),
                            items: methods
                                .map((m) =>
                                    DropdownMenuItem(value: m, child: Text(m)))
                                .toList(),
                            onChanged: (v) =>
                                setModalState(() => selectedMethod = v!),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text("ব্যক্তিগত খরচ? (Personal Expense)"),
                      subtitle:
                          const Text("অফ থাকলে সবার মাঝে সমানভাবে ভাগ হবে"),
                      value: isPersonal,
                      onChanged: (val) => setModalState(() => isPersonal = val),
                    ),
                    if (isPersonal) ...[
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        value: selectedForWhom,
                        decoration: const InputDecoration(
                          labelText: "কার ব্যক্তিগত খরচ?",
                          border: OutlineInputBorder(),
                        ),
                        items: _members
                            .map((m) => DropdownMenuItem(
                                value: m.name, child: Text(m.name)))
                            .toList(),
                        onChanged: (v) =>
                            setModalState(() => selectedForWhom = v!),
                      ),
                    ],
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: FilledButton.icon(
                        icon: const Icon(Icons.check_circle),
                        label: const Text("খরচ সেভ করুন"),
                        onPressed: () async {
                          final amt = double.tryParse(amountCtrl.text.trim());
                          if (titleCtrl.text.trim().isEmpty ||
                              amt == null ||
                              amt <= 0) {
                            return;
                          }
                          setState(() {
                            _expenses.insert(
                              0,
                              ExpenseItem(
                                id: DateTime.now()
                                    .millisecondsSinceEpoch
                                    .toString(),
                                title: titleCtrl.text.trim(),
                                category: selectedCategory,
                                paidBy: selectedPaidBy,
                                isPersonal: isPersonal,
                                forWhom: isPersonal ? selectedForWhom : null,
                                amount: amt,
                                paymentMethod: selectedMethod,
                                day: selectedDay,
                              ),
                            );
                          });
                          await _saveAllData();
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDashboardTab() {
    final progress = estimatedBudget > 0
        ? (totalExpense / estimatedBudget).clamp(0.0, 1.0)
        : 0.0;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0F4C5C), Color(0xFF1D6A7E)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      tripName,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    onPressed: _openEditTripDialog,
                    tooltip: "ট্যুরের নাম ও বাজেট এডিট করুন",
                    icon: const Icon(Icons.edit, color: Colors.white),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                "${_members.length} Members • Shared Per Person: ${_formatBDT(perPersonSharedCost)}",
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("মোট খরচ (Total Spent)",
                      style: TextStyle(color: Colors.white70)),
                  Text(
                    "${_formatBDT(totalExpense)} / ${_formatBDT(estimatedBudget)}",
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 9,
                  backgroundColor: Colors.white24,
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(Color(0xFF4ADE80)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.55,
          children: [
            _kpiCard("মোট জমা (Deposits)", _formatBDT(totalDeposit), Colors.teal),
            _kpiCard(
                "অবশিষ্ট ফান্ড (Balance)",
                _formatBDT(remainingBalance),
                remainingBalance >= 0 ? Colors.green : Colors.red),
            _kpiCard("শেয়ার্ড খরচ", _formatBDT(sharedExpense), Colors.indigo),
            _kpiCard(
                "জনপ্রতি শেয়ার", _formatBDT(perPersonSharedCost), Colors.orange),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: FilledButton.tonalIcon(
            onPressed: _generateAndSharePdfReport,
            icon: const Icon(Icons.picture_as_pdf),
            label: const Text(
              "PDF রিপোর্ট তৈরি ও শেয়ার করুন",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  Widget _kpiCard(String title, String value, Color accent) {
    return Card(
      elevation: 1.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(title,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: accent,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettlementTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "মেম্বার ও সেটেলমেন্ট হিসাব",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              FilledButton.tonalIcon(
                onPressed: () => _openMemberDialog(),
                icon: const Icon(Icons.person_add, size: 18),
                label: const Text("মেম্বার যোগ"),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
            itemCount: _members.length,
            itemBuilder: (context, index) {
              final m = _members[index];
              final personal = personalExpenseFor(m.name);
              final payable = perPersonSharedCost + personal;
              final balance = m.totalContributed - payable;

              final bool willReceive = balance > 0.5;
              final bool willPay = balance < -0.5;
              final statusText = willReceive
                  ? "পাবে (Will Receive)"
                  : willPay
                      ? "দিবে (Will Pay)"
                      : "সমান (Settled)";
              final statusColor = willReceive
                  ? Colors.green.shade700
                  : willPay
                      ? Colors.red.shade700
                      : Colors.grey.shade700;

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(m.name,
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold)),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: statusColor.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  statusText,
                                  style: TextStyle(
                                      color: statusColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.edit_outlined, size: 20),
                                onPressed: () => _openMemberDialog(
                                    existingMember: m, index: index),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    size: 20, color: Colors.redAccent),
                                onPressed: () async {
                                  setState(() => _members.removeAt(index));
                                  await _saveAllData();
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                      const Divider(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("মোট জমা: ${_formatBDT(m.totalContributed)}"),
                          Text("মোট খরচ: ${_formatBDT(payable)}"),
                          Text(
                            _formatBDT(balance.abs()),
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: statusColor),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildExpensesTab() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
      itemCount: _expenses.length,
      itemBuilder: (context, index) {
        final e = _expenses[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: const Color(0xFF0F4C5C).withOpacity(0.12),
              child: const Icon(Icons.receipt_long, color: Color(0xFF0F4C5C)),
            ),
            title: Text(e.title,
                style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(
              "${e.day} • ${e.category} • Paid by ${e.paidBy} (${e.isPersonal ? 'Personal: ${e.forWhom}' : 'Shared'})",
              style: const TextStyle(fontSize: 12),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _formatBDT(e.amount),
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Color(0xFF0F4C5C)),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 18, color: Colors.grey),
                  onPressed: () async {
                    setState(() => _expenses.removeAt(index));
                    await _saveAllData();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final tabs = [
      _buildDashboardTab(),
      _buildSettlementTab(),
      _buildExpensesTab(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Tour Hisab Calculator"),
        backgroundColor: const Color(0xFF0F4C5C),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _generateAndSharePdfReport,
            tooltip: "PDF রিপোর্ট ডাউনলোড/শেয়ার করুন",
            icon: const Icon(Icons.picture_as_pdf),
          ),
          IconButton(
            onPressed: _openEditTripDialog,
            tooltip: "ট্যুরের তথ্য এডিট করুন",
            icon: const Icon(Icons.tune),
          ),
          IconButton(
            onPressed: _confirmResetAllData,
            tooltip: "সব ডাটা রিসেট করুন",
            icon: const Icon(Icons.restart_alt),
          ),
        ],
      ),
      body: tabs[_selectedIndex],
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddExpenseSheet,
        icon: const Icon(Icons.add),
        label: const Text("খরচ যোগ করুন"),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (idx) => setState(() => _selectedIndex = idx),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.dashboard_outlined), label: "Dashboard"),
          NavigationDestination(
              icon: Icon(Icons.groups_outlined), label: "Members"),
          NavigationDestination(
              icon: Icon(Icons.list_alt_outlined), label: "Expenses"),
        ],
      ),
    );
  }
}
