import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'login_page.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF1A1F24),
            const Color(0xFF0F1419),
          ],
        ),
      ),
      child: SafeArea(
        child: CustomScrollView(
          slivers: [
            // App Bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6C8EFF).withAlpha((0.2 * 255).round()),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFF6C8EFF).withAlpha((0.3 * 255).round()),
                        ),
                      ),
                      child: const Icon(
                        Icons.settings_rounded,
                        color: Color(0xFF6C8EFF),
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Text(
                      'Settings',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // User Profile Section
            SliverToBoxAdapter(
              child: _buildSection(
                title: 'Account',
                children: [
                  _buildSettingTile(
                    icon: Icons.person_rounded,
                    title: 'Profile',
                    subtitle: 'Manage your profile information',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Profile feature coming soon!'),
                          backgroundColor: Color(0xFF6C8EFF),
                        ),
                      );
                    },
                  ),
                  _buildSettingTile(
                    icon: Icons.email_rounded,
                    title: 'Email',
                    subtitle: authService.currentUserId != null
                        ? 'Manage email preferences'
                        : 'Not available',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Email settings coming soon!'),
                          backgroundColor: Color(0xFF6C8EFF),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            // App Settings Section
            SliverToBoxAdapter(
              child: _buildSection(
                title: 'Preferences',
                children: [
                  _buildSettingTile(
                    icon: Icons.notifications_rounded,
                    title: 'Notifications',
                    subtitle: 'Manage notification preferences',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Notifications coming soon!'),
                          backgroundColor: Color(0xFF6C8EFF),
                        ),
                      );
                    },
                  ),
                  _buildSettingTile(
                    icon: Icons.dark_mode_rounded,
                    title: 'Theme',
                    subtitle: 'Dark mode (always on)',
                    trailing: Icon(
                      Icons.check_circle_rounded,
                      color: const Color(0xFF6C8EFF),
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),

            // Support Section
            SliverToBoxAdapter(
              child: _buildSection(
                title: 'Help & Support',
                children: [
                  _buildSettingTile(
                    icon: Icons.help_outline_rounded,
                    title: 'Help Center',
                    subtitle: 'Get help and learn how to use Habitual',
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          backgroundColor: const Color(0xFF1A1F24),
                          title: const Text(
                            'Help Center',
                            style: TextStyle(color: Colors.white),
                          ),
                          content: const Text(
                            'Welcome to Habitual!\n\n'
                            '• Create habits with daily, weekly, or custom frequencies\n'
                            '• Track your streaks by completing habits\n'
                            '• View your progress with beautiful charts\n'
                            '• Build better habits, one day at a time\n\n'
                            'Need more help? Contact support at support@habitual.app',
                            style: TextStyle(color: Colors.white70),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Close', style: TextStyle(color: Color(0xFF6C8EFF))),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  _buildSettingTile(
                    icon: Icons.info_outline_rounded,
                    title: 'About',
                    subtitle: 'Version 1.0.0',
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          backgroundColor: const Color(0xFF1A1F24),
                          title: const Text(
                            'About Habitual',
                            style: TextStyle(color: Colors.white),
                          ),
                          content: const Text(
                            'Habitual v1.0.0\n\n'
                            'A beautiful habit tracking app to help you build better routines.\n\n'
                            'Made with ❤️ using Flutter & Firebase',
                            style: TextStyle(color: Colors.white70),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Close', style: TextStyle(color: Color(0xFF6C8EFF))),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  _buildSettingTile(
                    icon: Icons.bug_report_rounded,
                    title: 'Report a Bug',
                    subtitle: 'Found something wrong? Let us know!',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please email bugs@habitual.app'),
                          backgroundColor: Color(0xFF6C8EFF),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            // Logout Section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: ElevatedButton(
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        backgroundColor: const Color(0xFF1A1F24),
                        title: const Text(
                          'Sign Out',
                          style: TextStyle(color: Colors.white),
                        ),
                        content: const Text(
                          'Are you sure you want to sign out?',
                          style: TextStyle(color: Colors.white70),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text(
                              'Cancel',
                              style: TextStyle(color: Colors.white70),
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () => Navigator.pop(context, true),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.redAccent,
                            ),
                            child: const Text('Sign Out'),
                          ),
                        ],
                      ),
                    );

                    if (confirm == true) {
                      try {
                        await authService.signOut();
                        if (context.mounted) {
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(builder: (context) => const LoginPage()),
                            (route) => false,
                          );
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Sign out failed: $e'),
                              backgroundColor: Colors.redAccent,
                            ),
                          );
                        }
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent.withAlpha((0.2 * 255).round()),
                    foregroundColor: Colors.redAccent,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: Colors.redAccent, width: 2),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.logout_rounded),
                      SizedBox(width: 8),
                      Text(
                        'Sign Out',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SliverToBoxAdapter(
              child: SizedBox(height: 20),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({required String title, required List<Widget> children}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white.withAlpha((0.7 * 255).round()),
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha((0.05 * 255).round()),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withAlpha((0.1 * 255).round()),
        ),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFF6C8EFF).withAlpha((0.2 * 255).round()),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: const Color(0xFF6C8EFF), size: 20),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            color: Colors.white.withAlpha((0.6 * 255).round()),
            fontSize: 12,
          ),
        ),
        trailing: trailing ??
            (onTap != null
                ? Icon(Icons.chevron_right_rounded, color: Colors.white.withAlpha((0.3 * 255).round()))
                : null),
        onTap: onTap,
      ),
    );
  }
}

