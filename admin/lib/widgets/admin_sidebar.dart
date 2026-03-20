import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/admin_auth_provider.dart';
import '../theme.dart';

class AdminSidebar extends StatelessWidget {
  const AdminSidebar({super.key});

  @override
  Widget build(BuildContext context) {
    final state = GoRouterState.of(context);
    final currentPath = state.uri.toString();
    final authProv = context.watch<AdminAuthProvider>();

    return Container(
      width: 240,
      color: AppTheme.sidebar,
      child: Column(
        children: [
          // Logo & Badge
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: AppTheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.book, color: Colors.white, size: 16),
                ),
                const SizedBox(width: 12),
                Text(
                  'StudyTracker',
                  style: GoogleFonts.dmSans(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'Admin',
                    style: TextStyle(color: AppTheme.primary, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Nav Items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildNavItem(context, 'Dashboard', Icons.grid_view, '/dashboard', currentPath == '/dashboard'),
                _buildNavItem(context, 'Templates', Icons.library_books, '/templates', currentPath.startsWith('/templates')),
                _buildNavItem(context, 'Users', Icons.people, '/users', currentPath.startsWith('/users')),
                _buildNavItem(context, 'Analytics', Icons.bar_chart, '/analytics', currentPath == '/analytics'),
                _buildNavItem(context, 'Announcements', Icons.campaign, '/announcements', currentPath == '/announcements'),
                _buildNavItem(context, 'Settings', Icons.settings, '/settings', currentPath == '/settings'),
              ],
            ),
          ),

          // Admin User + Logout
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Colors.white10)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: AppTheme.surfaceElevated,
                      child: Text(
                        authProv.adminProfile?.fullName?[0].toUpperCase() ?? 'A',
                        style: const TextStyle(color: Colors.white, fontSize: 14),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            authProv.adminProfile?.fullName ?? 'Admin User',
                            style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const Text(
                            'Administrator',
                            style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextButton.icon(
                  onPressed: () async {
                    await authProv.signOut();
                    if (context.mounted) context.go('/login');
                  },
                  icon: const Icon(Icons.logout, color: AppTheme.warning, size: 18),
                  label: const Text('Logout', style: TextStyle(color: AppTheme.warning)),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                    alignment: Alignment.centerLeft,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, String label, IconData icon, String path, bool isActive) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isActive ? AppTheme.primary.withOpacity(0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: isActive ? const Border(left: BorderSide(color: AppTheme.primary, width: 3)) : null,
      ),
      child: ListTile(
        onTap: () => context.go(path),
        leading: Icon(icon, color: isActive ? AppTheme.primary : AppTheme.textSecondary),
        title: Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : AppTheme.textSecondary,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            fontSize: 14,
          ),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
