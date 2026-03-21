import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../theme.dart';
import '../providers/plan_provider.dart';

class PlannerScreen extends StatefulWidget {
  const PlannerScreen({super.key});

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  DateTime _selectedDay = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PlanProvider>().fetchPlanForDate(_selectedDay);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildCalendarStrip(),
            _buildDayHeader(),
            Expanded(child: _buildPlannerList()),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {}, // TODO: AI Planner Adjust
        backgroundColor: AppTheme.primary,
        icon: const Icon(Icons.auto_awesome_rounded, size: 20),
        label: const Text('Ask Gemini', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildCalendarStrip() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: List.generate(14, (index) {
            final day = DateTime.now().add(Duration(days: index - 2));
            final isSelected = isSameDay(day, _selectedDay);
            
            return GestureDetector(
              onTap: () {
                setState(() => _selectedDay = day);
                context.read<PlanProvider>().fetchPlanForDate(day);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 55,
                margin: const EdgeInsets.only(right: 12),
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: isSelected ? AppTheme.primary : AppTheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: isSelected ? AppTheme.primary : AppTheme.surfaceElevated),
                ),
                child: Column(
                  children: [
                    Text(DateFormat('E').format(day), style: TextStyle(fontSize: 12, color: isSelected ? Colors.white : AppTheme.textSecondary, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                    const SizedBox(height: 8),
                    Text('${day.day}', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isSelected ? Colors.white : Colors.white)),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildDayHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            isSameDay(_selectedDay, DateTime.now()) ? 'Today\'s Schedule' : DateFormat('MMMM d, yyyy').format(_selectedDay),
            style: const TextStyle(fontFamily: 'DM Sans', fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const Icon(Icons.calendar_month_rounded, color: AppTheme.textSecondary, size: 20),
        ],
      ),
    );
  }

  Widget _buildPlannerList() {
    return Consumer<PlanProvider>(
      builder: (context, planProv, _) {
        if (planProv.isLoading || planProv.isGenerating) {
          return const Center(child: CircularProgressIndicator(color: AppTheme.primary));
        }
        
        final items = planProv.planItems;
        if (items.isEmpty) {
          return Center(child: Text('Nothing scheduled for this day.', style: TextStyle(color: AppTheme.textSecondary)));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(24),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.surfaceElevated)),
              child: Row(
                children: [
                  Column(
                    children: [
                      Text(DateFormat('hh:mm').format(DateTime.now().add(Duration(hours: index))), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                      Text(DateFormat('a').format(DateTime.now().add(Duration(hours: index))), style: TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
                    ],
                  ),
                  const SizedBox(width: 20),
                  Container(width: 2, height: 40, color: AppTheme.primary.withOpacity(0.3)),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.topic?.name ?? 'Study Topic', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                        Text('${item.topic?.subject?.name ?? ''} • ${item.topic?.estimatedMinutes ?? 45} mins', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                      ],
                    ),
                  ),
                  if (item.isCompleted) const Icon(Icons.check_circle_rounded, color: AppTheme.accent) else const Icon(Icons.radio_button_unchecked_rounded, color: AppTheme.surfaceElevated),
                ],
              ),
            );
          },
        );
      },
    );
  }

  bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
