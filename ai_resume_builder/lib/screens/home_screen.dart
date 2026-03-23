import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/app_provider.dart';
import '../models/resume_model.dart';
import '../theme/app_theme.dart';
import 'resume_form_screen.dart';
import '../widgets/glass_container.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final resumes = provider.resumes;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ─── App Bar ──────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 140,
            floating: true,
            pinned: true,
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                'My Documents',
                style: Theme.of(context).appBarTheme.titleTextStyle,
              ),
              titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
            ),
            actions: [
              IconButton(
                icon: Icon(provider.isDarkMode
                    ? Icons.light_mode_rounded
                    : Icons.dark_mode_rounded),
                onPressed: provider.toggleTheme,
                tooltip: 'Toggle theme',
              ),
              const SizedBox(width: 8),
            ],
          ),

          // ─── Empty State ──────────────────────────────────────────
          if (resumes.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: AppTheme.accent.withAlpha(25),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(Icons.note_add_rounded,
                          size: 40, color: AppTheme.accent.withAlpha(180)),
                    )
                        .animate()
                        .scale(
                          begin: const Offset(0.8, 0.8),
                          duration: 400.ms,
                          curve: Curves.easeOut,
                        )
                        .fadeIn(),
                    const SizedBox(height: 20),
                    Text(
                      'No documents yet',
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ).animate().fadeIn(delay: 200.ms),
                    const SizedBox(height: 8),
                    Text(
                      'Tap the + button to create your first resume or CV',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.color
                                ?.withAlpha(120),
                          ),
                    ).animate().fadeIn(delay: 400.ms),
                  ],
                ),
              ),
            )
          else ...[
            // Stats bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Row(
                  children: [
                    _StatCard(
                      icon: Icons.description_rounded,
                      label: 'Total',
                      value: '${resumes.length}',
                      color: AppTheme.accent,
                    ),
                    const SizedBox(width: 8),
                    _StatCard(
                      icon: Icons.article_rounded,
                      label: 'Resumes',
                      value: '${provider.totalResumes}',
                      color: AppTheme.teal,
                    ),
                    const SizedBox(width: 8),
                    _StatCard(
                      icon: Icons.assignment_rounded,
                      label: 'CVs',
                      value: '${provider.totalCVs}',
                      color: const Color(0xFF8B5CF6),
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1),
            ),
            // Resume list
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final resume = resumes[index];
                    return _ResumeCard(
                      resume: resume,
                      onTap: () {
                        provider.setCurrentResume(resume);
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const ResumeFormScreen(),
                          ),
                        );
                      },
                      onDelete: () =>
                          _showDeleteDialog(context, provider, resume),
                      onDuplicate: () => provider.duplicateResume(resume),
                    )
                        .animate()
                        .fadeIn(
                          delay: Duration(milliseconds: 80 * index),
                          duration: 400.ms,
                        )
                        .slideX(begin: 0.05);
                  },
                  childCount: resumes.length,
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 80)),
          ],
        ],
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: AppTheme.accent.withAlpha(80),
              blurRadius: 15,
              spreadRadius: 2,
            ),
          ],
        ),
        child: FloatingActionButton.extended(
          heroTag: 'homeCreate',
          onPressed: () => _showCreateDialog(context, provider),
          icon: const Icon(Icons.add_rounded),
          label: const Text('New'),
        ),
      )
          .animate()
          .scale(
            begin: const Offset(0, 0),
            delay: 300.ms,
            duration: 400.ms,
            curve: Curves.elasticOut,
          )
          .fadeIn(),
    );
  }

  void _showCreateDialog(BuildContext context, AppProvider provider) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Create New Document',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _CreateOption(
                    icon: Icons.article_rounded,
                    label: 'Resume',
                    subtitle: '1-2 pages, concise',
                    color: AppTheme.accent,
                    onTap: () {
                      Navigator.pop(ctx);
                      provider.createNewResume(type: DocumentType.resume);
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const ResumeFormScreen(),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _CreateOption(
                    icon: Icons.assignment_rounded,
                    label: 'CV',
                    subtitle: 'Detailed, academic',
                    color: const Color(0xFF8B5CF6),
                    onTap: () {
                      Navigator.pop(ctx);
                      provider.createNewResume(type: DocumentType.cv);
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const ResumeFormScreen(),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteDialog(
      BuildContext context, AppProvider provider, ResumeData resume) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Document?'),
        content: Text('Are you sure you want to delete "${resume.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              provider.deleteResume(resume.id);
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.coral,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _CreateOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _CreateOption({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: GlassContainer(
          padding: const EdgeInsets.all(16),
          borderRadius: BorderRadius.circular(14),
          color: color,
          opacity: 0.1,
          border: Border.all(color: color.withAlpha(60)),
          child: Column(
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 8),
              Text(label,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: color,
                  )),
              const SizedBox(height: 2),
              Text(subtitle,
                  style: Theme.of(context).textTheme.bodySmall,
                  textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GlassContainer(
        padding: const EdgeInsets.all(12),
        color: color,
        opacity: 0.1,
        border: Border.all(color: color.withAlpha(40)),
        borderRadius: BorderRadius.circular(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 6),
            Text(value,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: color,
                    )),
            Text(label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.color
                          ?.withAlpha(120),
                      fontSize: 11,
                    )),
          ],
        ),
      ),
    );
  }
}

class _ResumeCard extends StatelessWidget {
  final ResumeData resume;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback onDuplicate;

  const _ResumeCard({
    required this.resume,
    required this.onTap,
    required this.onDelete,
    required this.onDuplicate,
  });

  @override
  Widget build(BuildContext context) {
    final templateColors = {
      ResumeTemplateType.modern: AppTheme.accent,
      ResumeTemplateType.minimal: Colors.grey,
      ResumeTemplateType.professional: const Color(0xFF1B2A4A),
      ResumeTemplateType.creative: AppTheme.coral,
      ResumeTemplateType.atsFriendly: AppTheme.teal,
    };

    final color = templateColors[resume.templateType] ?? AppTheme.accent;
    final typeColor = resume.documentType == DocumentType.cv
        ? const Color(0xFF8B5CF6)
        : AppTheme.teal;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: GlassContainer(
            padding: const EdgeInsets.all(16),
            borderRadius: BorderRadius.circular(16),
            color: Theme.of(context).cardTheme.color,
            border: Border.all(
              color: color.withAlpha(80),
              width: 1,
            ),
            child: Row(
              children: [
                // Template indicator
                Container(
                  width: 46,
                  height: 60,
                  decoration: BoxDecoration(
                    color: color.withAlpha(25),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: color.withAlpha(60)),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        resume.documentType == DocumentType.cv
                            ? Icons.assignment_rounded
                            : Icons.article_rounded,
                        size: 20,
                        color: color,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        resume.templateType.displayName.split(' ')[0],
                        style: TextStyle(fontSize: 7, color: color),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        resume.title,
                        style: Theme.of(context).textTheme.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          // Document type badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(
                              color: typeColor.withAlpha(20),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              resume.documentType.displayName,
                              style: TextStyle(
                                  fontSize: 9,
                                  color: typeColor,
                                  fontWeight: FontWeight.w600),
                            ),
                          ),
                          const SizedBox(width: 6),
                          // Category badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(
                              color: AppTheme.accent.withAlpha(15),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '${resume.category.icon} ${resume.category.displayName}',
                              style: TextStyle(
                                  fontSize: 9,
                                  color: AppTheme.accent,
                                  fontWeight: FontWeight.w500),
                            ),
                          ),
                          if (resume.lastScore != null) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 1),
                              decoration: BoxDecoration(
                                color: AppTheme.gold.withAlpha(20),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                '⭐ ${resume.lastScore}',
                                style: TextStyle(
                                    fontSize: 9,
                                    color: AppTheme.gold,
                                    fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Updated ${DateFormat('MMM d, yyyy').format(resume.updatedAt)}',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(
                              color: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.color
                                  ?.withAlpha(100),
                              fontSize: 11,
                            ),
                      ),
                    ],
                  ),
                ),
                // Actions
                PopupMenuButton<String>(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit_rounded, size: 18),
                            SizedBox(width: 8),
                            Text('Edit'),
                          ],
                        )),
                    const PopupMenuItem(
                        value: 'duplicate',
                        child: Row(
                          children: [
                            Icon(Icons.copy_rounded, size: 18),
                            SizedBox(width: 8),
                            Text('Duplicate'),
                          ],
                        )),
                    const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_rounded,
                                size: 18, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Delete',
                                style: TextStyle(color: Colors.red)),
                          ],
                        )),
                  ],
                  onSelected: (val) {
                    switch (val) {
                      case 'edit':
                        onTap();
                        break;
                      case 'duplicate':
                        onDuplicate();
                        break;
                      case 'delete':
                        onDelete();
                        break;
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
