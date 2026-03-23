import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../models/resume_model.dart';
import '../services/app_provider.dart';
import '../theme/app_theme.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Dashboard',
                    style: Theme.of(context).textTheme.headlineMedium)
                .animate()
                .fadeIn(),
            const SizedBox(height: 20),

            // ─── Stat Cards ─────────────────────────────────────────
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.6,
              children: [
                _StatTile(
                  icon: Icons.description_rounded,
                  label: 'Total Documents',
                  value: '${provider.totalDocuments}',
                  color: AppTheme.accent,
                ),
                _StatTile(
                  icon: Icons.article_rounded,
                  label: 'Resumes',
                  value: '${provider.totalResumes}',
                  color: AppTheme.teal,
                ),
                _StatTile(
                  icon: Icons.assignment_rounded,
                  label: 'CVs',
                  value: '${provider.totalCVs}',
                  color: const Color(0xFF8B5CF6),
                ),
                _StatTile(
                  icon: Icons.download_rounded,
                  label: 'Downloads',
                  value: '${provider.totalDownloads}',
                  color: AppTheme.gold,
                ),
                _StatTile(
                  icon: Icons.star_rounded,
                  label: 'Avg Score',
                  value: provider.averageScore > 0
                      ? '${provider.averageScore.toStringAsFixed(0)}/100'
                      : '—',
                  color: AppTheme.coral,
                ),
                _StatTile(
                  icon: Icons.category_rounded,
                  label: 'Categories',
                  value: '${provider.categoryBreakdown.length}',
                  color: const Color(0xFF059669),
                ),
              ],
            ).animate().fadeIn(delay: 200.ms),

            const SizedBox(height: 28),

            // ─── Category Breakdown ─────────────────────────────────
            Text('Category Breakdown',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),

            if (provider.categoryBreakdown.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Center(
                  child: Text('No documents yet'),
                ),
              )
            else
              ...provider.categoryBreakdown.entries.map((entry) {
                final total = provider.totalDocuments;
                final pct = total > 0 ? entry.value / total : 0.0;
                return _CategoryBar(
                  label: entry.key.displayName,
                  emoji: entry.key.icon,
                  count: entry.value,
                  percentage: pct,
                );
              }),

            const SizedBox(height: 28),

            // ─── Recent Scores ──────────────────────────────────────
            Text('Recent Scores',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),

            ...provider.resumes
                .where((r) => r.lastScore != null)
                .take(5)
                .map((r) => _ScoreRow(resume: r)),

            if (provider.resumes.every((r) => r.lastScore == null))
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Center(
                  child: Text('No scores yet. Use AI Score in Preview.'),
                ),
              ),

            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withAlpha(15),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withAlpha(40)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 8),
          Text(value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: color,
                  )),
          Text(label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.color
                        ?.withAlpha(120),
                  )),
        ],
      ),
    );
  }
}

class _CategoryBar extends StatelessWidget {
  final String label;
  final String emoji;
  final int count;
  final double percentage;

  const _CategoryBar({
    required this.label,
    required this.emoji,
    required this.count,
    required this.percentage,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: percentage,
                      backgroundColor: AppTheme.accent.withAlpha(20),
                      valueColor: const AlwaysStoppedAnimation(AppTheme.accent),
                      minHeight: 6,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Text('$count',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

class _ScoreRow extends StatelessWidget {
  final ResumeData resume;

  const _ScoreRow({required this.resume});

  @override
  Widget build(BuildContext context) {
    final score = resume.lastScore ?? 0;
    final color = score >= 80
        ? AppTheme.teal
        : score >= 60
            ? AppTheme.gold
            : AppTheme.coral;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(Icons.article_rounded, color: color, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(resume.title,
                  style: Theme.of(context).textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
            ),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: color.withAlpha(20),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text('$score/100',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: color,
                    fontSize: 13,
                  )),
            ),
          ],
        ),
      ),
    );
  }
}
