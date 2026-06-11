import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';

class VaultScreen extends StatefulWidget {
  const VaultScreen({super.key});

  @override
  State<VaultScreen> createState() => _VaultScreenState();
}

class _VaultScreenState extends State<VaultScreen> {
  final ApiService _api = ApiService();
  List<VaultEntry> _entries = [];
  bool _loading = true;
  final Set<String> _revealed = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      _entries = await _api.getVaultEntries();
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _confirmDelete(VaultEntry v) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Remove Password?', style: GoogleFonts.yesevaOne()),
        content: Text(
          'Remove the saved password for "${v.platform}"?',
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
    if (confirmed == true) {
      await _api.deleteVaultEntry(v.id);
      _load();
    }
  }

  void _copyPassword(VaultEntry v) {
    Clipboard.setData(ClipboardData(text: v.password));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Password for ${v.platform} copied!'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showAdd() {
    final platformCtrl = TextEditingController();
    final usernameCtrl = TextEditingController();
    final passwordCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    var obscure = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 16,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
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
                Text('Add Password', style: GoogleFonts.yesevaOne(fontSize: 22)),
                const SizedBox(height: 20),
                TextFormField(
                  controller: platformCtrl,
                  decoration: const InputDecoration(
                    labelText: 'App or Website',
                    prefixIcon: Icon(Icons.web_rounded),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: usernameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Username / Email',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: passwordCtrl,
                  obscureText: obscure,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    suffixIcon: IconButton(
                      icon: Icon(obscure
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined),
                      onPressed: () => setModal(() => obscure = !obscure),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: notesCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                    prefixIcon: Icon(Icons.notes_rounded),
                  ),
                ),
                const SizedBox(height: 28),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.vaultAccent,
                  ),
                  onPressed: () async {
                    if (platformCtrl.text.isEmpty || passwordCtrl.text.isEmpty) return;
                    await _api.createVaultEntry({
                      'platform': platformCtrl.text,
                      'username': usernameCtrl.text,
                      'password': passwordCtrl.text,
                      'notes': notesCtrl.text.isNotEmpty ? notesCtrl.text : null,
                    });
                    _load();
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: const Text('Save Password'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Safe', style: GoogleFonts.yesevaOne(fontSize: 24)),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAdd,
        backgroundColor: AppColors.vaultAccent,
        child: const Icon(Icons.add_rounded, size: 28),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.vaultAccent),
            )
          : _entries.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(40),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('🔐', style: TextStyle(fontSize: 56)),
                        const SizedBox(height: 20),
                        Text(
                          'Your safe is empty',
                          style: GoogleFonts.yesevaOne(
                            fontSize: 22,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Store your passwords here.\nThey are encrypted and safe.',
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
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                  itemCount: _entries.length,
                  itemBuilder: (_, i) => _VaultCard(
                    entry: _entries[i],
                    revealed: _revealed.contains(_entries[i].id),
                    onToggleReveal: () => setState(() {
                      if (_revealed.contains(_entries[i].id)) {
                        _revealed.remove(_entries[i].id);
                      } else {
                        _revealed.add(_entries[i].id);
                      }
                    }),
                    onCopy: () => _copyPassword(_entries[i]),
                    onDelete: () => _confirmDelete(_entries[i]),
                  ),
                ),
    );
  }
}

class _VaultCard extends StatelessWidget {
  final VaultEntry entry;
  final bool revealed;
  final VoidCallback onToggleReveal;
  final VoidCallback onCopy;
  final VoidCallback onDelete;

  const _VaultCard({
    required this.entry,
    required this.revealed,
    required this.onToggleReveal,
    required this.onCopy,
    required this.onDelete,
  });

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
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.vaultBg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Center(
                    child: Text('🔐', style: TextStyle(fontSize: 24)),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.platform,
                        style: GoogleFonts.hind(
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (entry.username.isNotEmpty)
                        Text(
                          entry.username,
                          style: GoogleFonts.hind(
                            fontSize: 14,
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
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: onToggleReveal,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.vaultBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        revealed ? entry.password : '••••••••••',
                        style: GoogleFonts.hind(
                          fontSize: 16,
                          letterSpacing: revealed ? 0 : 4,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Reveal toggle
                SizedBox(
                  width: 48,
                  height: 48,
                  child: IconButton(
                    icon: Icon(
                      revealed
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                    color: AppColors.vaultAccent,
                    onPressed: onToggleReveal,
                  ),
                ),
                // Copy
                SizedBox(
                  width: 48,
                  height: 48,
                  child: IconButton(
                    icon: const Icon(Icons.copy_rounded),
                    color: AppColors.vaultAccent,
                    onPressed: onCopy,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
