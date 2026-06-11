import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../services/ocr_service.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';

class AddFinanceSheet extends StatefulWidget {
  final VoidCallback onSaved;
  const AddFinanceSheet({super.key, required this.onSaved});

  @override
  State<AddFinanceSheet> createState() => _AddFinanceSheetState();
}

class _AddFinanceSheetState extends State<AddFinanceSheet> {
  final _amountCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _personCtrl = TextEditingController();
  FinanceType _type = FinanceType.Expense;
  DateTime _date = DateTime.now();
  bool _saving = false;
  bool _scanning = false;
  OcrResult? _ocrResult;

  bool get _needsPerson =>
      _type == FinanceType.MoneyLent || _type == FinanceType.MoneyBorrowed;

  Future<void> _scanReceipt() async {
    final picker = ImagePicker();
    final source = await _pickImageSource();
    if (source == null) return;

    final file = await picker.pickImage(source: source, imageQuality: 85);
    if (file == null) return;

    setState(() => _scanning = true);
    try {
      final result = await OcrService.instance.analyzeReceipt(File(file.path));
      setState(() => _ocrResult = result);

      if (result.amount != null) {
        _amountCtrl.text = result.amount!.toStringAsFixed(0);
      }
      if (result.description != null && _descCtrl.text.isEmpty) {
        _descCtrl.text = result.description!;
      }
      if (result.date != null) {
        setState(() => _date = result.date!);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Couldn't read the receipt. Please fill in manually."),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }

  Future<ImageSource?> _pickImageSource() async {
    return showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_rounded),
              title: Text('Take a photo', style: GoogleFonts.hind(fontSize: 17)),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded),
              title: Text('Choose from gallery', style: GoogleFonts.hind(fontSize: 17)),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    final rawAmount = _amountCtrl.text.replaceAll(',', '').trim();
    if (rawAmount.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter an amount.')),
      );
      return;
    }
    final amount = double.tryParse(rawAmount);
    if (amount == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid amount.')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await ApiService().createFinanceRecord({
        'type': _type.name,
        'amount': amount,
        'currency': 'INR',
        'note': _descCtrl.text.trim().isNotEmpty ? _descCtrl.text.trim() : null,
        'personName': _needsPerson && _personCtrl.text.trim().isNotEmpty
            ? _personCtrl.text.trim()
            : null,
        'date': _date.toIso8601String(),
      });
      widget.onSaved();
      if (mounted) Navigator.pop(context);
    } catch (e, st) {
      debugPrint('Finance save error: $e\n$st');
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Couldn\'t save record. Please try again.')),
        );
      }
    }
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _descCtrl.dispose();
    _personCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 28,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),

            Row(
              children: [
                Text(
                  'New Record',
                  style: GoogleFonts.yesevaOne(
                    fontSize: 22,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                // Scan receipt button
                _scanning
                    ? const SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(
                          color: AppColors.financeAccent,
                          strokeWidth: 2.5,
                        ),
                      )
                    : IconButton(
                        icon: const Icon(
                          Icons.document_scanner_rounded,
                          color: AppColors.financeAccent,
                          size: 28,
                        ),
                        tooltip: 'Scan receipt',
                        onPressed: _scanReceipt,
                      ),
              ],
            ),

            // Show extracted OCR summary if available
            if (_ocrResult != null && _ocrResult!.hasFields) ...[
              const SizedBox(height: 10),
              _OcrResultBanner(result: _ocrResult!),
            ],

            const SizedBox(height: 16),

            DropdownButtonFormField<FinanceType>(
              value: _type,
              decoration: const InputDecoration(labelText: 'Type'),
              items: FinanceType.values
                  .map((t) => DropdownMenuItem(value: t, child: Text(t.name)))
                  .toList(),
              onChanged: (v) => setState(() => _type = v!),
            ),
            const SizedBox(height: 14),

            // Amount field — shows ₹ prefix, accepts plain numbers
            TextFormField(
              controller: _amountCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Amount',
                prefixText: '₹ ',
                prefixStyle: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 14),

            TextFormField(
              controller: _descCtrl,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                prefixIcon: Icon(Icons.notes_rounded),
              ),
            ),

            if (_needsPerson) ...[
              const SizedBox(height: 14),
              TextFormField(
                controller: _personCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Person name',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
              ),
            ],

            const SizedBox(height: 14),

            GestureDetector(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now(),
                );
                if (picked != null) setState(() => _date = picked);
              },
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Date',
                  suffixIcon: Icon(Icons.calendar_today_rounded),
                ),
                child: Text(
                  IndianFormatter.date(_date),
                  style: GoogleFonts.hind(fontSize: 16),
                ),
              ),
            ),

            const SizedBox(height: 28),

            ElevatedButton(
              onPressed: _saving ? null : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.financeAccent,
              ),
              child: _saving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                  : const Text('Save Record'),
            ),
          ],
        ),
      ),
    );
  }
}

class _OcrResultBanner extends StatelessWidget {
  final OcrResult result;
  const _OcrResultBanner({required this.result});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.financeBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.financeAccent.withOpacity(0.4)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_outline_rounded,
            color: AppColors.financeAccent,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Receipt scanned — fields pre-filled. Please review and edit if needed.',
              style: GoogleFonts.hind(
                fontSize: 13,
                color: AppColors.financeAccent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
