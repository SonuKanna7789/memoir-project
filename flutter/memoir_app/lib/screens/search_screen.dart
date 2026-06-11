import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final ApiService _api = ApiService();
  final _searchCtrl = TextEditingController();
  List<TimelineItem> _results = [];
  bool _loading = false;
  bool _searched = false;
  int? _selectedMonth;

  Future<void> _search() async {
    if (_searchCtrl.text.isEmpty && _selectedMonth == null) return;
    setState(() { _loading = true; _searched = true; });
    try {
      _results = await _api.search(
        keyword: _searchCtrl.text.isNotEmpty ? _searchCtrl.text : null,
        month: _selectedMonth,
      );
    } catch (_) {}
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('🔍 Search')),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _searchCtrl,
                    decoration: InputDecoration(
                      hintText: 'Search memories, finance, contacts...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchCtrl.text.isNotEmpty
                          ? IconButton(icon: const Icon(Icons.clear), onPressed: () { _searchCtrl.clear(); setState(() {}); })
                          : null,
                    ),
                    onFieldSubmitted: (_) => _search(),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton(
                  onPressed: _search,
                  icon: const Icon(Icons.search_rounded),
                  style: IconButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white, padding: const EdgeInsets.all(14)),
                ),
              ],
            ),
          ),

          // Month filter
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildMonthChip('All', null),
                ...List.generate(12, (i) => _buildMonthChip(
                  DateFormat('MMM').format(DateTime(2024, i + 1)),
                  i + 1,
                )),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Results
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : !_searched
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('🔍', style: TextStyle(fontSize: 48)),
                            const SizedBox(height: 12),
                            Text('Search across everything', style: TextStyle(color: AppColors.textSecondary, fontSize: 16)),
                          ],
                        ),
                      )
                    : _results.isEmpty
                        ? const Center(child: Text('No results found', style: TextStyle(fontSize: 16)))
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: _results.length,
                            itemBuilder: (_, i) => _buildResultCard(_results[i]),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthChip(String label, int? month) {
    final isActive = _selectedMonth == month;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isActive,
        onSelected: (_) {
          setState(() => _selectedMonth = month);
          if (_searchCtrl.text.isNotEmpty || month != null) _search();
        },
        selectedColor: AppColors.primary.withOpacity(0.2),
        checkmarkColor: AppColors.primary,
      ),
    );
  }

  Widget _buildResultCard(TimelineItem item) {
    final color = _categoryColor(item.category);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),
        leading: Container(
          width: 40, height: 40,
          decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
          child: Center(
            child: Text(
              item.category == 'memory' ? '📖' : item.category == 'finance' ? '💰' : item.category == 'health' ? '💊' : '🔐',
              style: const TextStyle(fontSize: 18),
            ),
          ),
        ),
        title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (item.description != null) Text(item.description!, maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
                  child: Text(item.category.toUpperCase(), style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color)),
                ),
                const SizedBox(width: 8),
                Text(DateFormat('MMM d, yyyy').format(item.date), style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
