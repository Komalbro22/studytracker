import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:data_table_2/data_table_2.dart';
import 'package:go_router/go_router.dart';
import '../providers/admin_provider.dart';
import '../models/template.dart';
import '../widgets/status_badge.dart';
import '../theme.dart';

class TemplatesScreen extends StatefulWidget {
  const TemplatesScreen({super.key});

  @override
  State<TemplatesScreen> createState() => _TemplatesScreenState();
}

class _TemplatesScreenState extends State<TemplatesScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  final List<String> _filters = ['all', 'official', 'community', 'pending', 'rejected'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _filters.length, vsync: this);
    _tabController.addListener(_onTabChanged);
    _loadTemplates();
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) {
      _loadTemplates();
    }
  }

  void _loadTemplates() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminProvider>().filterTemplates(
            _filters[_tabController.index],
            query: _searchController.text,
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    final adminProv = context.watch<AdminProvider>();
    final templates = adminProv.templates;
    final isLoading = adminProv.isLoading;

    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Templates',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),
              ElevatedButton.icon(
                onPressed: () => context.go('/templates/new'),
                icon: const Icon(Icons.add),
                label: const Text('Create Official Template'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),

          // Filters & Search
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.sidebar,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.surfaceElevated),
                ),
                child: TabBar(
                  controller: _tabController,
                  isScrollable: true,
                  indicatorWeight: 0,
                  dividerColor: Colors.transparent,
                  indicator: BoxDecoration(
                    color: AppTheme.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  labelColor: Colors.white,
                  unselectedLabelColor: AppTheme.textSecondary,
                  tabs: _filters.map((f) => Tab(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(f.toUpperCase()),
                    ),
                  )).toList(),
                ),
              ),
              const Spacer(),
              SizedBox(
                width: 300,
                child: TextField(
                  controller: _searchController,
                  onChanged: (v) => _loadTemplates(),
                  decoration: InputDecoration(
                    hintText: 'Search templates...',
                    prefixIcon: const Icon(Icons.search, color: AppTheme.textSecondary),
                    contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Table
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.sidebar,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.surfaceElevated),
              ),
              clipBehavior: Clip.antiAlias,
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : templates.isEmpty
                      ? const Center(child: Text('No templates found.', style: TextStyle(color: AppTheme.textSecondary)))
                      : _buildTable(templates),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTable(List<Template> templates) {
    return DataTable2(
      columnSpacing: 12,
      horizontalMargin: 12,
      minWidth: 1000,
      headingRowColor: MaterialStateProperty.all(AppTheme.surfaceElevated),
      headingTextStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
      columns: const [
        DataColumn2(label: Text('NAME'), size: ColumnSize.L),
        DataColumn2(label: Text('CATEGORY'), size: ColumnSize.S),
        DataColumn2(label: Text('CREATED BY'), size: ColumnSize.M),
        DataColumn2(label: Text('STATUS'), size: ColumnSize.S),
        DataColumn2(label: Text('USES'), size: ColumnSize.S, numeric: true),
        DataColumn2(label: Text('FEATURED'), size: ColumnSize.S),
        DataColumn2(label: Text('ACTIONS'), size: ColumnSize.M),
      ],
      rows: templates.map((template) => DataRow2(
            cells: [
              DataCell(Text(template.name, style: const TextStyle(fontWeight: FontWeight.bold))),
              DataCell(Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: AppTheme.surfaceElevated, borderRadius: BorderRadius.circular(6)),
                child: Text(template.examCategory ?? '-', style: const TextStyle(fontSize: 12)),
              )),
              DataCell(Text(template.isOfficial ? 'Official ⭐' : (template.authorName ?? 'Community'))),
              DataCell(StatusBadge(status: template.status)),
              DataCell(Text(template.useCount.toString())),
              DataCell(IconButton(
                icon: Icon(
                  template.isFeatured ? Icons.star : Icons.star_border,
                  color: template.isFeatured ? AppTheme.amber : AppTheme.textSecondary,
                ),
                onPressed: () => context.read<AdminProvider>().featureTemplate(template.id, !template.isFeatured),
              )),
              DataCell(Row(
                children: [
                  if (template.status == 'pending')
                    IconButton(
                      icon: const Icon(Icons.check_circle_outline, color: AppTheme.accent),
                      onPressed: () => context.read<AdminProvider>().approveTemplate(template.id),
                      tooltip: 'Approve',
                    ),
                  if (template.status == 'pending' || template.status == 'published')
                   IconButton(
                      icon: const Icon(Icons.block_outlined, color: AppTheme.warning),
                      onPressed: () => _showRejectDialog(template.id),
                      tooltip: 'Reject',
                    ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: AppTheme.textSecondary),
                    onPressed: () => _confirmDelete(template.id),
                    tooltip: 'Delete',
                  ),
                ],
              )),
            ],
          )).toList(),
    );
  }

  void _showRejectDialog(String id) {
    final reasonController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject Template'),
        content: TextField(
          controller: reasonController,
          decoration: const InputDecoration(hintText: 'Enter reason for rejection...'),
          maxLines: 3,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              context.read<AdminProvider>().rejectTemplate(id, reasonController.text);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.warning),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Template'),
        content: const Text('This will permanently remove this template and all its contents. Continue?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              context.read<AdminProvider>().deleteTemplate(id);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.warning),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
