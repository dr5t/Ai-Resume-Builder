import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../services/app_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_container.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isSuperAdmin = provider.currentUserRole == UserRole.superAdmin;

    return Scaffold(
      backgroundColor: Colors.transparent, // Let MainShell gradient show through
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: Colors.transparent,
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: GlassContainer(
                padding: const EdgeInsets.all(20),
                borderRadius: BorderRadius.circular(16),
                color: Theme.of(context).cardTheme.color,
                opacity: 0.1,
                border: Border.all(color: AppTheme.coral.withAlpha(50)),
                child: Row(
                  children: [
                    Icon(
                      isSuperAdmin ? Icons.shield_rounded : Icons.admin_panel_settings_rounded,
                      color: AppTheme.coral,
                      size: 40,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isSuperAdmin ? 'Super Admin Mode' : 'Admin Mode',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  color: AppTheme.coral,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          Text(
                            isSuperAdmin
                                ? 'You have full access to manage user roles.'
                                : 'You can view users but cannot change roles.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn().slideY(begin: -0.1),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final user = provider.allUsers[index];
                  // Hide current user from being edited by themselves slightly
                  final isSelf = user.id == provider.currentUser?.id;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: GlassContainer(
                      padding: const EdgeInsets.all(16),
                      borderRadius: BorderRadius.circular(16),
                      color: Theme.of(context).cardTheme.color,
                      opacity: 0.05,
                      border: Border.all(color: Colors.white.withAlpha(20)),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: AppTheme.accent.withAlpha(50),
                            child: const Icon(Icons.person, color: AppTheme.accent),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user.username,
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                Row(
                                  children: [
                                    _RoleBadge(role: user.role),
                                    if (isSelf) ...[
                                      const SizedBox(width: 6),
                                      const Text('(You)', style: TextStyle(fontSize: 10, color: Colors.grey)),
                                    ]
                                  ],
                                ),
                              ],
                            ),
                          ),
                          if (isSuperAdmin && !isSelf)
                            PopupMenuButton<UserRole>(
                              icon: const Icon(Icons.more_vert),
                              onSelected: (newRole) {
                                provider.updateUserRole(user.id, newRole);
                              },
                              itemBuilder: (context) => [
                                const PopupMenuItem(
                                  value: UserRole.user,
                                  child: Text('Demote to User'),
                                ),
                                const PopupMenuItem(
                                  value: UserRole.admin,
                                  child: Text('Promote to Admin'),
                                ),
                                const PopupMenuItem(
                                  value: UserRole.superAdmin,
                                  child: Text('Promote to Super Admin'),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ).animate().fadeIn(delay: Duration(milliseconds: 50 * index)).slideX(begin: 0.05),
                  );
                },
                childCount: provider.allUsers.length,
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }
}

class _RoleBadge extends StatelessWidget {
  final UserRole role;

  const _RoleBadge({required this.role});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;
    switch (role) {
      case UserRole.superAdmin:
        color = AppTheme.coral;
        label = 'SUPER ADMIN';
        break;
      case UserRole.admin:
        color = AppTheme.teal;
        label = 'ADMIN';
        break;
      case UserRole.user:
        color = Colors.grey;
        label = 'USER';
        break;
    }

    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withAlpha(60)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}
