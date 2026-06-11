import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/chitti_models.dart';
import '../providers/chitti_provider.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';
import '../widgets/add_chitti_sheet.dart';

class ChittiScreen extends StatefulWidget {
  const ChittiScreen({super.key});

  @override
  State<ChittiScreen> createState() => _ChittiScreenState();
}

class _ChittiScreenState extends State<ChittiScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ChittiProvider>().loadAll();
    });
  }

  void _showAddGroup() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddChittiGroupSheet(
        onSaved: () => context.read<ChittiProvider>().loadAll(),
      ),
    );
  }

  Future<void> _confirmDelete(ChittiGroup group) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete Chitti?', style: GoogleFonts.yesevaOne()),
        content: Text(
          'Remove "${group.name}"? All members and payments will be deleted.',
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
    if (confirmed == true && mounted) {
      await context.read<ChittiProvider>().deleteGroup(group.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Chitti Groups', style: GoogleFonts.yesevaOne(fontSize: 24)),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddGroup,
        backgroundColor: AppColors.chittiAccent,
        child: const Icon(Icons.add_rounded, size: 28),
      ),
      body: Consumer<ChittiProvider>(
        builder: (_, provider, __) {
          if (provider.loading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.chittiAccent),
            );
          }

          return RefreshIndicator(
            color: AppColors.chittiAccent,
            onRefresh: provider.loadAll,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              children: [
                if (provider.overview != null)
                  _OverviewCard(overview: provider.overview!),
                const SizedBox(height: 16),
                if (provider.groups.isEmpty)
                  _EmptyState(onAdd: _showAddGroup)
                else
                  ...provider.groups.map((g) => _GroupCard(
                        group: g,
                        onDelete: () => _confirmDelete(g),
                      )),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _OverviewCard extends StatelessWidget {
  final ChittiOverview overview;
  const _OverviewCard({required this.overview});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.chittiAccent, Color(0xFFE09B28)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.chittiAccent.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${overview.totalGroups} Chitti ${overview.totalGroups == 1 ? 'Group' : 'Groups'}',
            style: GoogleFonts.hind(
              fontSize: 14,
              color: Colors.white70,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${IndianFormatter.rupees(overview.totalMonthlyCommitment)}/month',
            style: GoogleFonts.yesevaOne(fontSize: 26, color: Colors.white),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.savings_rounded, color: Colors.white70, size: 16),
              const SizedBox(width: 6),
              Text(
                'Total paid: ${IndianFormatter.rupees(overview.totalPaidAllGroups)}',
                style: GoogleFonts.hind(fontSize: 14, color: Colors.white70),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  final ChittiGroup group;
  final VoidCallback onDelete;
  const _GroupCard({required this.group, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ChittiDetailScreen(groupId: group.id, groupName: group.name),
          ),
        ),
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
                      color: AppColors.chittiBg,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Center(
                      child: Text('🏺', style: TextStyle(fontSize: 26)),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          group.name,
                          style: GoogleFonts.hind(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          '${group.totalMembers} members • ${group.myRole}',
                          style: GoogleFonts.hind(
                            fontSize: 13,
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
                    child: _Stat(
                      label: 'Monthly',
                      value: IndianFormatter.rupees(group.monthlyAmount),
                      color: AppColors.chittiAccent,
                    ),
                  ),
                  Expanded(
                    child: _Stat(
                      label: 'Paid so far',
                      value: IndianFormatter.rupees(group.totalPaidSoFar),
                      color: AppColors.financeAccent,
                    ),
                  ),
                  Expanded(
                    child: _Stat(
                      label: 'Months left',
                      value: '${group.monthsRemaining}',
                      color: group.monthsRemaining <= 2
                          ? AppColors.error
                          : AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _Stat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.hind(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.hind(fontSize: 12, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🏺', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 20),
            Text(
              'No chitti groups yet',
              style: GoogleFonts.yesevaOne(fontSize: 22, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 10),
            Text(
              'Add your first chitti group\nto start tracking contributions.',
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

// ── Detail Screen ────────────────────────────────────────────────────────────

class ChittiDetailScreen extends StatefulWidget {
  final String groupId;
  final String groupName;
  const ChittiDetailScreen({super.key, required this.groupId, required this.groupName});

  @override
  State<ChittiDetailScreen> createState() => _ChittiDetailScreenState();
}

class _ChittiDetailScreenState extends State<ChittiDetailScreen>
    with SingleTickerProviderStateMixin {
  final ApiService _api = ApiService();
  late TabController _tabs;
  ChittiGroupDetail? _detail;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      _detail = await _api.getChittiGroup(widget.groupId);
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  void _showAddMember() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddChittiMemberSheet(groupId: widget.groupId, onSaved: _load),
    );
  }

  void _showAddPayment() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddChittiPaymentSheet(
        groupId: widget.groupId,
        members: _detail?.members ?? [],
        onSaved: _load,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.groupName, style: GoogleFonts.yesevaOne(fontSize: 22)),
        bottom: TabBar(
          controller: _tabs,
          labelColor: AppColors.chittiAccent,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.chittiAccent,
          labelStyle: GoogleFonts.hind(fontSize: 16, fontWeight: FontWeight.w600),
          unselectedLabelStyle: GoogleFonts.hind(fontSize: 16),
          tabs: const [Tab(text: 'Members'), Tab(text: 'Payments')],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _tabs.index == 0 ? _showAddMember() : _showAddPayment(),
        backgroundColor: AppColors.chittiAccent,
        child: const Icon(Icons.add_rounded, size: 28),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.chittiAccent))
          : TabBarView(
              controller: _tabs,
              children: [
                // Members tab
                _detail == null || _detail!.members.isEmpty
                    ? _tabEmpty('No members yet.\nTap + to add members.')
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                        itemCount: _detail!.members.length,
                        itemBuilder: (_, i) => _MemberCard(
                          member: _detail!.members[i],
                          onDelete: () async {
                            await _api.deleteChittiMember(
                                widget.groupId, _detail!.members[i].id);
                            _load();
                          },
                        ),
                      ),
                // Payments tab
                _detail == null || _detail!.payments.isEmpty
                    ? _tabEmpty('No payments recorded yet.\nTap + to add a payment.')
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                        itemCount: _detail!.payments.length,
                        itemBuilder: (_, i) => _PaymentCard(
                          payment: _detail!.payments[i],
                          onDelete: () async {
                            await _api.deleteChittiPayment(
                                widget.groupId, _detail!.payments[i].id);
                            _load();
                          },
                        ),
                      ),
              ],
            ),
    );
  }

  Widget _tabEmpty(String msg) => Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Text(
            msg,
            textAlign: TextAlign.center,
            style: GoogleFonts.hind(fontSize: 16, color: AppColors.textSecondary, height: 1.5),
          ),
        ),
      );
}

class _MemberCard extends StatelessWidget {
  final ChittiMember member;
  final VoidCallback onDelete;
  const _MemberCard({required this.member, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.chittiBg,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Center(child: Text('👤', style: TextStyle(fontSize: 22))),
        ),
        title: Text(member.name,
            style: GoogleFonts.hind(fontWeight: FontWeight.w600, fontSize: 17)),
        subtitle: Text(
          member.auctionMonth != null
              ? '${member.phone} • Won month ${member.auctionMonth}'
              : member.phone,
          style: GoogleFonts.hind(fontSize: 14, color: AppColors.textSecondary),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline_rounded),
          color: AppColors.textSecondary,
          onPressed: onDelete,
        ),
      ),
    );
  }
}

class _PaymentCard extends StatelessWidget {
  final ChittiPayment payment;
  final VoidCallback onDelete;
  const _PaymentCard({required this.payment, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.chittiBg,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              'M${payment.month}',
              style: GoogleFonts.hind(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.chittiAccent,
              ),
            ),
          ),
        ),
        title: Text(
          IndianFormatter.rupees(payment.amountPaid),
          style: GoogleFonts.hind(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: AppColors.chittiAccent,
          ),
        ),
        subtitle: Text(
          '${payment.memberName} • ${IndianFormatter.date(payment.paidOn)}',
          style: GoogleFonts.hind(fontSize: 14, color: AppColors.textSecondary),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline_rounded),
          color: AppColors.textSecondary,
          onPressed: onDelete,
        ),
      ),
    );
  }
}
