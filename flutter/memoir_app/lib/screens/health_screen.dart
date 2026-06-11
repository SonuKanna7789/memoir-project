import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';

class HealthScreen extends StatefulWidget {
  const HealthScreen({super.key});

  @override
  State<HealthScreen> createState() => _HealthScreenState();
}

class _HealthScreenState extends State<HealthScreen>
    with SingleTickerProviderStateMixin {
  final ApiService _api = ApiService();
  late TabController _tabCtrl;
  List<Medicine> _medicines = [];
  List<EmergencyContact> _contacts = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      _medicines = await _api.getMedicines();
      _contacts = await _api.getContacts();
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _deleteMedicine(Medicine m) async {
    final confirmed = await _confirmDelete('medicine "${m.name}"');
    if (confirmed) { await _api.deleteMedicine(m.id); _load(); }
  }

  Future<void> _deleteContact(EmergencyContact c) async {
    final confirmed = await _confirmDelete('contact "${c.name}"');
    if (confirmed) { await _api.deleteContact(c.id); _load(); }
  }

  Future<bool> _confirmDelete(String item) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Remove?', style: GoogleFonts.yesevaOne()),
        content: Text(
          'Remove $item?',
          style: GoogleFonts.hind(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Remove', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  void _showAddMedicine() {
    final nameCtrl = TextEditingController();
    final dosageCtrl = TextEditingController();
    final timeCtrl = TextEditingController();
    final notesCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _AddSheet(
        title: 'Add Medicine',
        accentColor: AppColors.healthAccent,
        fields: [
          _field(nameCtrl, 'Medicine name', Icons.medication_rounded),
          _field(dosageCtrl, 'Dosage (e.g. 500mg)', Icons.straighten_rounded),
          _field(timeCtrl, 'Time (e.g. 8:00 AM)', Icons.access_time_rounded),
          _field(notesCtrl, 'Notes (optional)', Icons.notes_rounded),
        ],
        onSave: () async {
          if (nameCtrl.text.isEmpty) return;
          await _api.createMedicine({
            'name': nameCtrl.text,
            'dosage': dosageCtrl.text,
            'time': timeCtrl.text,
            'notes': notesCtrl.text.isNotEmpty ? notesCtrl.text : null,
            'isActive': true,
          });
          _load();
          if (ctx.mounted) Navigator.pop(ctx);
        },
      ),
    );
  }

  void _showAddContact() {
    final nameCtrl = TextEditingController();
    final relationCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final notesCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _AddSheet(
        title: 'Add Contact',
        accentColor: AppColors.healthAccent,
        fields: [
          _field(nameCtrl, 'Name', Icons.person_rounded),
          _field(relationCtrl, 'Relation (e.g. Doctor, Son)', Icons.people_rounded),
          _field(phoneCtrl, 'Phone number', Icons.phone_rounded,
              keyboardType: TextInputType.phone),
          _field(notesCtrl, 'Notes (optional)', Icons.notes_rounded),
        ],
        onSave: () async {
          if (nameCtrl.text.isEmpty || phoneCtrl.text.isEmpty) return;
          await _api.createContact({
            'name': nameCtrl.text,
            'relation': relationCtrl.text,
            'phone': phoneCtrl.text,
            'notes': notesCtrl.text.isNotEmpty ? notesCtrl.text : null,
          });
          _load();
          if (ctx.mounted) Navigator.pop(ctx);
        },
      ),
    );
  }

  Widget _field(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    TextInputType keyboardType = TextInputType.text,
  }) =>
      TextFormField(
        controller: ctrl,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final dueMedicines = _medicines.where((m) => m.isActive).length;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Health', style: GoogleFonts.yesevaOne(fontSize: 24)),
        bottom: TabBar(
          controller: _tabCtrl,
          labelColor: AppColors.healthAccent,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.healthAccent,
          labelStyle: GoogleFonts.hind(fontSize: 16, fontWeight: FontWeight.w600),
          unselectedLabelStyle: GoogleFonts.hind(fontSize: 16),
          tabs: [
            Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Medicines'),
                  if (dueMedicines > 0) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.warning,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$dueMedicines',
                        style: const TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Tab(text: 'Contacts'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () =>
            _tabCtrl.index == 0 ? _showAddMedicine() : _showAddContact(),
        backgroundColor: AppColors.healthAccent,
        child: const Icon(Icons.add_rounded, size: 28),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.healthAccent),
            )
          : TabBarView(
              controller: _tabCtrl,
              children: [
                _medicines.isEmpty
                    ? _EmptyTab(
                        emoji: '💊',
                        message: 'No medicines added yet.\nTap + to add your first medicine.',
                      )
                    : RefreshIndicator(
                        onRefresh: _load,
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                          itemCount: _medicines.length,
                          itemBuilder: (_, i) => _MedicineCard(
                            medicine: _medicines[i],
                            onDelete: () => _deleteMedicine(_medicines[i]),
                          ),
                        ),
                      ),
                _contacts.isEmpty
                    ? _EmptyTab(
                        emoji: '📞',
                        message: 'No contacts added yet.\nTap + to add an emergency contact.',
                      )
                    : RefreshIndicator(
                        onRefresh: _load,
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                          itemCount: _contacts.length,
                          itemBuilder: (_, i) => _ContactCard(
                            contact: _contacts[i],
                            onDelete: () => _deleteContact(_contacts[i]),
                          ),
                        ),
                      ),
              ],
            ),
    );
  }
}

class _MedicineCard extends StatelessWidget {
  final Medicine medicine;
  final VoidCallback onDelete;
  const _MedicineCard({required this.medicine, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.healthBg,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Center(
                child: Text('💊', style: TextStyle(fontSize: 26)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    medicine.name,
                    style: GoogleFonts.hind(
                      fontWeight: FontWeight.w600,
                      fontSize: 18,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${medicine.dosage} • ${medicine.time}',
                    style: GoogleFonts.hind(
                      fontSize: 15,
                      color: AppColors.healthAccent,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (medicine.notes != null && medicine.notes!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      medicine.notes!,
                      style: GoogleFonts.hind(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded),
              color: AppColors.textSecondary,
              onPressed: onDelete,
              iconSize: 24,
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  final EmergencyContact contact;
  final VoidCallback onDelete;
  const _ContactCard({required this.contact, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.healthBg,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Center(
                    child: Text('👤', style: TextStyle(fontSize: 26)),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        contact.name,
                        style: GoogleFonts.hind(
                          fontWeight: FontWeight.w600,
                          fontSize: 18,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        contact.relation,
                        style: GoogleFonts.hind(
                          fontSize: 15,
                          color: AppColors.textSecondary,
                        ),
                      ),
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
            const SizedBox(height: 14),
            // Large, prominent call button — 56px height
            SizedBox(
              height: 56,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD32F2F),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () => launchUrl(Uri.parse('tel:${contact.phone}')),
                icon: const Icon(Icons.call_rounded, size: 22),
                label: Text(
                  contact.phone,
                  style: GoogleFonts.hind(fontSize: 17, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyTab extends StatelessWidget {
  final String emoji;
  final String message;
  const _EmptyTab({required this.emoji, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 56)),
            const SizedBox(height: 20),
            Text(
              message,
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
    );
  }
}

class _AddSheet extends StatelessWidget {
  final String title;
  final Color accentColor;
  final List<Widget> fields;
  final Future<void> Function() onSave;

  const _AddSheet({
    required this.title,
    required this.accentColor,
    required this.fields,
    required this.onSave,
  });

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
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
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
            Text(title, style: GoogleFonts.yesevaOne(fontSize: 22)),
            const SizedBox(height: 20),
            ...fields.map((f) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: f,
                )),
            const SizedBox(height: 10),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: accentColor),
              onPressed: onSave,
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
