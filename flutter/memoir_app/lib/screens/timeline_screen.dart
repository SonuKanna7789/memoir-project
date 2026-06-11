import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';

class TimelineScreen extends StatefulWidget {
  const TimelineScreen({super.key});

  @override
  State<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends State<TimelineScreen> {
  final ApiService _api = ApiService();
  List<TimelineItem> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try { _items = await _api.getTimeline(); } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Color _categoryColor(String category) {
    switch (category) {
      case 'memory': return AppColors.memoryAccent;
      case 'finance': return AppColors.financeAccent;
      case 'health': return AppColors.healthAccent;
      case 'vault': return AppColors.vaultAccent;
      default: return AppColors.primary;
    }
  }

  Color _categoryBg(String category) {
    switch (category) {
      case 'memory': return AppColors.memoryBg;
      case 'finance': return AppColors.financeBg;
      case 'health': return AppColors.healthBg;
      case 'vault': return AppColors.vaultBg;
      default: return AppColors.primaryLight;
    }
  }

  String _categoryEmoji(String category) {
    switch (category) {
      case 'memory': return '📖';
      case 'finance': return '💰';
      case 'health': return '💊';
      case 'vault': return '🔐';
      default: return '📌';
    }
  }

  @override
  Widget build(BuildContext context) {
    // Group by month
    final grouped = <String, List<TimelineItem>>{};
    for (final item in _items) {
      final key = DateFormat('MMMM yyyy').format(item.date);
      grouped.putIfAbsent(key, () => []).add(item);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('📅 Life Timeline')),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.timelineAccent))
          : _items.isEmpty
              ? const Center(child: Text('Your timeline is empty.\nStart adding memories! 🌸', textAlign: TextAlign.center))
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: grouped.keys.length,
                    itemBuilder: (_, i) {
                      final month = grouped.keys.elementAt(i);
                      final items = grouped[month]!;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Text(month, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.timelineAccent)),
                          ),
                          ...items.map((item) => _buildTimelineItem(item)),
                          const SizedBox(height: 8),
                        ],
                      );
                    },
                  ),
                ),
    );
  }

  Widget _buildTimelineItem(TimelineItem item) {
    final color = _categoryColor(item.category);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline line + dot
          SizedBox(
            width: 32,
            child: Column(
              children: [
                Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                Expanded(child: Container(width: 2, color: color.withOpacity(0.2))),
              ],
            ),
          ),
          // Card
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _categoryBg(item.category),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: color.withOpacity(0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(_categoryEmoji(item.category), style: const TextStyle(fontSize: 16)),
                      const SizedBox(width: 8),
                      Expanded(child: Text(item.title, style: TextStyle(fontWeight: FontWeight.w600, color: color))),
                    ],
                  ),
                  if (item.description != null && item.description!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(item.description!, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                  ],
                  const SizedBox(height: 6),
                  Text(DateFormat('MMM d').format(item.date), style: TextStyle(fontSize: 11, color: color.withOpacity(0.7))),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
