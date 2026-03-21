import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../theme.dart';
import '../providers/auth_provider.dart';
import '../providers/analytics_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  double _dailyGoalValue = 120; // Default 2 hours

  @override
  void initState() {
    super.initState();
    final profile = context.read<AuthProvider>().profile;
    if (profile != null) {
      _dailyGoalValue = (profile.dailyStudyGoalMinutes ?? 120).toDouble();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatRow(),
                  const SizedBox(height: 32),
                  const Text('STUDY SETTINGS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.textSecondary, letterSpacing: 1.5)),
                  const SizedBox(height: 16),
                  _buildDailyGoalSlider(),
                  const SizedBox(height: 32),
                  const Text('PREFERENCES', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.textSecondary, letterSpacing: 1.5)),
                  const SizedBox(height: 16),
                  _buildPreferenceTile(Icons.notifications_none_rounded, 'Push Notifications', true),
                  _buildPreferenceTile(Icons.dark_mode_outlined, 'Dark Mode', true),
                  _buildPreferenceTile(Icons.vibration_rounded, 'Timer Haptics', true),
                  const SizedBox(height: 32),
                  const Text('ACCOUNT', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.textSecondary, letterSpacing: 1.5)),
                  const SizedBox(height: 16),
                  _buildAccountTile(Icons.person_outline_rounded, 'Edit Profile', _showEditProfileModal),
                  _buildAccountTile(Icons.lock_outline_rounded, 'Security', () {}),
                  _buildAccountTile(Icons.help_outline_rounded, 'Help & Support', () {}),
                  const SizedBox(height: 40),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _handleLogout(),
                      icon: const Icon(Icons.logout_rounded, size: 18),
                      label: const Text('Log Out'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.warning,
                        side: const BorderSide(color: AppTheme.warning),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        final profile = auth.profile;
        final name = profile?.fullName ?? 'Student';
        final email = profile?.email ?? 'student@example.com';

        return SliverAppBar(
          expandedHeight: 220,
          pinned: true,
          backgroundColor: AppTheme.background,
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [AppTheme.primary.withOpacity(0.2), AppTheme.background],
                    ),
                  ),
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 48),
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppTheme.primary, width: 2),
                        color: AppTheme.surfaceElevated,
                        image: profile?.avatarUrl != null && profile!.avatarUrl!.isNotEmpty
                            ? DecorationImage(image: NetworkImage(profile.avatarUrl!), fit: BoxFit.cover)
                            : null,
                      ),
                      child: profile?.avatarUrl == null || profile!.avatarUrl!.isEmpty
                          ? const Icon(Icons.person_rounded, color: AppTheme.textSecondary, size: 40)
                          : null,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      name,
                      style: const TextStyle(fontFamily: 'DM Sans', fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    Text(
                      email,
                      style: TextStyle(fontFamily: 'Inter', fontSize: 13, color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatRow() {
    return Consumer<AnalyticsProvider>(
      builder: (context, analytics, _) {
        return Row(
          children: [
            _buildStatBox('7d', 'STREAK'),
            const SizedBox(width: 12),
            _buildStatBox('124h', 'FOCUS'),
            const SizedBox(width: 12),
            _buildStatBox('12', 'BADGES'),
          ],
        );
      },
    );
  }

  Widget _buildStatBox(String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppTheme.surfaceElevated)),
        child: Column(
          children: [
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
            Text(label, style: TextStyle(fontSize: 10, color: AppTheme.textSecondary, letterSpacing: 1)),
          ],
        ),
      ),
    );
  }

  Widget _buildDailyGoalSlider() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppTheme.surfaceElevated)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Daily Goal', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
              Text('${_dailyGoalValue.toInt()} mins', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primary)),
            ],
          ),
          const SizedBox(height: 12),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 4,
              activeTrackColor: AppTheme.primary,
              inactiveTrackColor: AppTheme.surfaceElevated,
              thumbColor: Colors.white,
              overlayColor: AppTheme.primary.withOpacity(0.2),
            ),
            child: Slider(
              value: _dailyGoalValue,
              min: 30,
              max: 480,
              divisions: 15,
              onChanged: (val) => setState(() => _dailyGoalValue = val),
              onChangeEnd: (val) {
                context.read<AuthProvider>().updateProfile({'daily_study_goal_minutes': val.toInt()});
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreferenceTile(IconData icon, String title, bool value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: AppTheme.textSecondary),
        title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 14)),
        trailing: Switch.adaptive(
          value: value,
          onChanged: (val) {},
          activeColor: AppTheme.primary,
        ),
        tileColor: AppTheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  Widget _buildAccountTile(IconData icon, String title, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: AppTheme.textSecondary),
        title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 14)),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppTheme.surfaceElevated),
        tileColor: AppTheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onTap: onTap,
      ),
    );
  }

  void _showEditProfileModal() {
    final auth = context.read<AuthProvider>();
    final currentName = auth.profile?.fullName ?? '';
    final nameController = TextEditingController(text: currentName);

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.background,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(context).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Edit Profile', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 24),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Full Name'),
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  await auth.updateProfile({'full_name': nameController.text.trim()});
                  if (context.mounted) Navigator.pop(context);
                },
                child: const Text('Save Changes'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('Log Out?'),
        content: const Text('Are you sure you want to log out of your account?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Log Out', style: TextStyle(color: AppTheme.warning)),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await context.read<AuthProvider>().signOut();
      if (mounted) context.go('/signin');
    }
  }
}
