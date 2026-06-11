import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';
import '../widgets/add_finance_sheet.dart';
import 'chitti_screen.dart';

class FinanceScreen extends StatefulWidget {
  const FinanceScreen({super.key});

  @override
  State<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends State<FinanceScreen> {
  final ApiService _api = ApiService();
  List<FinanceRecord> _records = [];
  FinanceSummary? _summary;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      _records = await _api.getFinanceRecords();
      _summary = await _api.getFinanceSummary();
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _confirmDelete(FinanceRecord r) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete Record?', style: GoogleFonts.yesevaOne()),
        content: Text(
          'Remove this ${r.type.name} entry?',
          style: GoogleFonts.hind(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Delete', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _api.deleteFinanceRecord(r.id);
      _load();
    }
  }

  void _showAdd() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddFinanceSheet(onSaved: _load),
    );
  }

  Color _typeColor(FinanceType type) {
    switch (type) {
      case FinanceType.Income:
      case FinanceType.BankDeposit:
        return AppColors.financeAccent;
      case FinanceType.MoneyLent:
        return AppColors.chittiAccent;
      case FinanceType.MoneyBorrowed:
        return AppColors.vaultAccent;
      default:
        return AppColors.error;
    }
  }

  String _typeEmoji(FinanceType type) {
    switch (type) {
      case FinanceType.ShoppingBill: return '🛒';
      case FinanceType.BankDeposit:  return '🏦';
      case FinanceType.BankWithdrawal: return '💳';
      case FinanceType.MoneyLent:    return '🤝';
      case FinanceType.MoneyBorrowed: return '🙏';
      case FinanceType.Expense:      return '💸';
      case FinanceType.Income:       return '💵';
    }
  }

  bool _isCredit(FinanceType type) =>
      type == FinanceType.Income || type == FinanceType.BankDeposit;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Money', style: GoogleFonts.yesevaOne(fontSize: 24)),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ChittiScreen()),
            ),
            icon: const Text('🏺', style: TextStyle(fontSize: 18)),
            label: Text(
              'Chitti',
              style: GoogleFonts.hind(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.chittiAccent,
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAdd,
        backgroundColor: AppColors.financeAccent,
        child: const Icon(Icons.add_rounded, size: 28),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.financeAccent),
            )
          : RefreshIndicator(
              color: AppColors.financeAccent,
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                children: [
                  if (_summary != null) _SummaryCard(summary: _summary!),
                  const SizedBox(height: 16),
                  if (_records.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(40),
                        child: Column(
                          children: [
                            const Text('💰', style: TextStyle(fontSize: 56)),
                            const SizedBox(height: 20),
                            Text(
                              'No records yet',
                              style: GoogleFonts.yesevaOne(
                                fontSize: 22,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Tap + to add your first entry.\nYou can also scan a receipt!',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.hind(
                                fontSize: 16,
                                color: AppColors.textSecondary,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ..._records.map((r) => _RecordCard(
                          record: r,
                          emoji: _typeEmoji(r.type),
                          color: _typeColor(r.type),
                          isCredit: _isCredit(r.type),
                          onDelete: () => _confirmDelete(r),
                        )),
                ],
              ),
            ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final FinanceSummary summary;
  const _SummaryCard({required this.summary});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.financeBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.financeAccent.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _SummaryItem(
                  label: 'Income',
                  value: IndianFormatter.rupees(summary.totalIncome),
                  color: AppColors.financeAccent,
                ),
              ),
              Expanded(
                child: _SummaryItem(
                  label: 'Expenses',
                  value: IndianFormatter.rupees(summary.totalExpense),
                  color: AppColors.error,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Divider(color: AppColors.financeAccent.withOpacity(0.2)),
          ),
          Row(
            children: [
              Expanded(
                child: _SummaryItem(
                  label: 'Given',
                  value: IndianFormatter.rupees(summary.totalLent),
                  color: AppColors.chittiAccent,
                ),
              ),
              Expanded(
                child: _SummaryItem(
                  label: 'Taken',
                  value: IndianFormatter.rupees(summary.totalBorrowed),
                  color: AppColors.vaultAccent,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _SummaryItem({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.hind(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.hind(fontSize: 14, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _RecordCard extends StatelessWidget {
  final FinanceRecord record;
  final String emoji;
  final Color color;
  final bool isCredit;
  final VoidCallback onDelete;

  const _RecordCard({
    required this.record,
    required this.emoji,
    required this.color,
    required this.isCredit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Text(emoji, style: const TextStyle(fontSize: 24)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    IndianFormatter.signedRupees(record.amount, isCredit: isCredit),
                    style: GoogleFonts.hind(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    [
                      record.type.name,
                      if (record.personName != null) record.personName!,
                      IndianFormatter.date(record.date),
                    ].join(' • '),
                    style: GoogleFonts.hind(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (record.note != null &&
                      record.note!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      record.note!,
                      style: GoogleFonts.hind(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded),
              color: AppColors.textSecondary,
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
