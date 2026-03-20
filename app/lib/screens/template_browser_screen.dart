import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../theme.dart';
import '../providers/template_provider.dart';
import '../providers/exam_provider.dart';
import '../models/index.dart';

class TemplateBrowserScreen extends StatefulWidget {
  const TemplateBrowserScreen({super.key});

  @override
  State<TemplateBrowserScreen> createState() => _TemplateBrowserScreenState();
}

class _TemplateBrowserScreenState extends State<TemplateBrowserScreen> {
  String _selectedCategory = 'All';
  final TextEditingController _searchController = TextEditingController();
  final List<String> _categories = ['All', 'Medical', 'Tech', 'Commerce', 'Legal', 'Others'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TemplateProvider>().fetchAllTemplates();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Browse Templates', style: TextStyle(fontFamily: 'DM Sans', fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          _buildSearchAndFilters(),
          Expanded(
            child: Consumer<TemplateProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator(color: AppTheme.primary));
                }

                List<Template> templatesToDisplay = [];
                if (_searchController.text.isNotEmpty) {
                  templatesToDisplay = provider.searchResults;
                } else {
                  // Combine all for browsing
                  templatesToDisplay = [
                    ...provider.officialTemplates,
                    ...provider.communityTemplates,
                  ];
                }

                // Filter by category
                if (_selectedCategory != 'All') {
                  templatesToDisplay = templatesToDisplay
                      .where((t) => t.examCategory == _selectedCategory)
                      .toList();
                }

                if (templatesToDisplay.isEmpty) {
                  return _buildEmptyState();
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(20),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: templatesToDisplay.length,
                  itemBuilder: (context, index) {
                    return _buildTemplateCard(templatesToDisplay[index]);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilters() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: TextField(
            controller: _searchController,
            onChanged: (val) => context.read<TemplateProvider>().searchTemplates(val),
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Search exams (e.g. UPSC, JEE)',
              prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.textSecondary),
              suffixIcon: _searchController.text.isNotEmpty 
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded, color: AppTheme.textSecondary),
                      onPressed: () {
                        _searchController.clear();
                        context.read<TemplateProvider>().searchTemplates('');
                      },
                    )
                  : null,
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: _categories.map((cat) {
              final isSelected = _selectedCategory == cat;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: ChoiceChip(
                  label: Text(cat),
                  selected: isSelected,
                  onSelected: (val) => setState(() => _selectedCategory = cat),
                  backgroundColor: AppTheme.surface,
                  selectedColor: AppTheme.primary.withOpacity(0.2),
                  labelStyle: TextStyle(
                    color: isSelected ? AppTheme.primary : AppTheme.textSecondary,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                  side: BorderSide(color: isSelected ? AppTheme.primary : AppTheme.surfaceElevated),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  showCheckmark: false,
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildTemplateCard(Template template) {
    final isOfficial = template.isOfficial;

    return GestureDetector(
      onTap: () => _showTemplatePreview(template),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.surfaceElevated),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isOfficial)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'OFFICIAL',
                  style: TextStyle(color: AppTheme.primary, fontSize: 8, fontWeight: FontWeight.bold, letterSpacing: 1),
                ),
              ),
            Text(
              template.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white),
            ),
            const Spacer(),
            Text(
              template.authorName ?? 'Community',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 10),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.subject_rounded, color: AppTheme.accent, size: 14),
                const SizedBox(width: 4),
                Text(
                  '${template.subjectCount} subjects',
                  style: const TextStyle(color: AppTheme.accent, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showTemplatePreview(Template template) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.background,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          maxChildSize: 0.9,
          minChildSize: 0.5,
          expand: false,
          builder: (context, scrollController) {
            return Column(
              children: [
                const SizedBox(height: 12),
                Container(width: 40, height: 4, decoration: BoxDecoration(color: AppTheme.surfaceElevated, borderRadius: BorderRadius.circular(2))),
                const SizedBox(height: 24),
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    children: [
                      Text(template.name, style: const TextStyle(fontFamily: 'DM Sans', fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                      const SizedBox(height: 8),
                      Text(template.description ?? 'No description provided.', style: TextStyle(color: AppTheme.textSecondary, fontSize: 14, height: 1.5)),
                      const SizedBox(height: 24),
                      const Text('WHAT\'S INCLUDED', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1, color: AppTheme.textSecondary)),
                      const SizedBox(height: 16),
                      // Mock subjects display
                      ...List.generate(3, (index) => _buildPreviewSubjectItem('Subject ${index + 1}')),
                      const SizedBox(height: 40),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => _applyTemplate(template),
                          style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 18)),
                          child: const Text('Add to My Exams →', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildPreviewSubjectItem(String name) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.surfaceElevated)),
      child: Row(
        children: [
          const Icon(Icons.check_circle_rounded, color: AppTheme.primary, size: 20),
          const SizedBox(width: 12),
          Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Future<void> _applyTemplate(Template template) async {
    Navigator.pop(context); // Close sheet
    
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 90)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(primary: AppTheme.primary, onPrimary: Colors.white, surface: AppTheme.surface, onSurface: Colors.white),
          ),
          child: child!,
        );
      },
    );

    if (date != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Applying template...'), duration: Duration(seconds: 1)));
      
      try {
        await context.read<ExamProvider>().applyTemplate(
          templateId: template.id,
          examName: template.name,
          examDate: date,
        );
        if (mounted) {
          context.go('/home');
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Exam added successfully! ✨'), backgroundColor: AppTheme.accent));
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to apply template: $e'), backgroundColor: AppTheme.warning));
        }
      }
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.search_off_rounded, size: 64, color: AppTheme.surfaceElevated),
          const SizedBox(height: 16),
          const Text('No templates found', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Try a different search or category.', style: TextStyle(color: AppTheme.textSecondary)),
        ],
      ),
    );
  }
}
