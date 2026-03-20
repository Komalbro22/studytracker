import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:data_table_2/data_table_2.dart';
import 'package:intl/intl.dart';
import '../providers/admin_provider.dart';
import '../models/profile.dart';
import '../theme.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  final TextEditingController _searchController = TextEditingController();
  final List<String> _filters = ['all', 'admins', 'active', 'inactive'];
  int _selectedFilterIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  void _loadUsers() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminProvider>().searchUsers(
        _searchController.text,
        status: _filters[_selectedFilterIndex],
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final adminProv = context.watch<AdminProvider>();
    final users = adminProv.users;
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
                'User Management',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),
              ElevatedButton.icon(
                onPressed: () {}, // Add export logic
                icon: const Icon(Icons.download),
                label: const Text('Export CSV'),
              ),
            ],
          ),
          const SizedBox(height: 32),

          Row(
            children: [
              DropdownButton<String>(
                value: _filters[_selectedFilterIndex],
                items: _filters.map((f) => DropdownMenuItem(value: f, child: Text(f.toUpperCase()))).toList(),
                onChanged: (v) {
                  setState(() => _selectedFilterIndex = _filters.indexOf(v!));
                  _loadUsers();
                },
              ),
              const SizedBox(width: 24),
              SizedBox(
                width: 300,
                child: TextField(
                  controller: _searchController,
                  onChanged: (v) => _loadUsers(),
                  decoration: const InputDecoration(
                    hintText: 'Search by full name...',
                    prefixIcon: Icon(Icons.search, color: AppTheme.textSecondary),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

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
                  : users.isEmpty
                      ? const Center(child: Text('No users found.', style: TextStyle(color: AppTheme.textSecondary)))
                      : _buildTable(users),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTable(List<Profile> users) {
    final dateFormat = DateFormat('MMM dd, yyyy');

    return DataTable2(
      columnSpacing: 12,
      horizontalMargin: 12,
      minWidth: 1000,
      headingRowColor: MaterialStateProperty.all(AppTheme.surfaceElevated),
      headingTextStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
      columns: const [
        DataColumn2(label: Text('FULL NAME'), size: ColumnSize.L),
        DataColumn2(label: Text('ADMIN STATUS'), size: ColumnSize.S),
        DataColumn2(label: Text('DAILY GOAL'), size: ColumnSize.S, numeric: true),
        DataColumn2(label: Text('TOTAL MINS'), size: ColumnSize.S, numeric: true),
        DataColumn2(label: Text('JOINED DATE'), size: ColumnSize.M),
        DataColumn2(label: Text('ACTIONS'), size: ColumnSize.S),
      ],
      rows: users.map((user) => DataRow2(
            cells: [
              DataCell(Row(
                children: [
                  CircleAvatar(radius: 12, backgroundColor: AppTheme.surfaceElevated, child: Text(user.fullName?[0].toUpperCase() ?? 'U', style: const TextStyle(fontSize: 10))),
                  const SizedBox(width: 12),
                  Text(user.fullName ?? 'Anonymous', style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              )),
              DataCell(
                Switch(
                  value: user.isAdmin,
                  activeColor: AppTheme.primary,
                  onChanged: (val) => _confirmAdminToggle(user.id, val, user.fullName ?? 'this user'),
                ),
              ),
              DataCell(Text('${user.dailyStudyGoalMinutes}m')),
              DataCell(Text(user.totalStudyMinutes.toString())),
              DataCell(Text(user.createdAt != null ? dateFormat.format(user.createdAt!) : '-')),
              DataCell(Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.visibility_outlined, size: 18),
                    onPressed: () => _viewDetails(user),
                    tooltip: 'View Details',
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 18, color: AppTheme.warning),
                    onPressed: () => _confirmDelete(user.id, user.fullName ?? 'this user'),
                    tooltip: 'Delete User',
                  ),
                ],
              )),
            ],
          )).toList(),
    );
  }

  void _confirmAdminToggle(String userId, bool val, String name) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(val ? 'Grant Admin Status' : 'Revoke Admin Status'),
        content: Text('Are you sure you want to ${val ? 'grant' : 'revoke'} admin privileges for $name?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              context.read<AdminProvider>().toggleAdmin(userId, val);
              Navigator.pop(context);
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(String userId, String name) {
     showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete User', style: TextStyle(color: AppTheme.warning)),
        content: Text('This will permanently delete the account for $name. This action cannot be undone. To confirm, click Delete.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              context.read<AdminProvider>().deleteUser(userId);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.warning),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _viewDetails(Profile user) {
     showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: const BoxDecoration(color: AppTheme.sidebar, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
             CircleAvatar(radius: 40, backgroundColor: AppTheme.surfaceElevated, child: Text(user.fullName?[0].toUpperCase() ?? 'U', style: const TextStyle(fontSize: 24))),
             const SizedBox(height: 16),
             Text(user.fullName ?? 'Anonymous', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
             const SizedBox(height: 4),
             Text('Joined: ${user.createdAt != null ? DateFormat('MMMM yyyy').format(user.createdAt!) : '-'}', style: const TextStyle(color: AppTheme.textSecondary)),
             const SizedBox(height: 32),
             Row(
               mainAxisAlignment: MainAxisAlignment.spaceEvenly,
               children: [
                 _buildDetailStat('Streak', '${user.currentStreak} 🔥'),
                 _buildDetailStat('Total Study', '${(user.totalStudyMinutes / 60).toStringAsFixed(1)}h'),
                 _buildDetailStat('Timezone', user.timezone ?? 'UTC'),
               ],
             ),
             const SizedBox(height: 32),
             const Divider(color: Colors.white10),
             const SizedBox(height: 32),
             const Text('Engagement History', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
             const Expanded(child: Center(child: Text('Study session history will appear here.', style: TextStyle(color: AppTheme.textSecondary)))),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailStat(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
      ],
    );
  }
}
