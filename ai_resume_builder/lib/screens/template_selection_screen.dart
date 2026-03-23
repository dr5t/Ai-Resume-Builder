import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../models/resume_model.dart';
import '../services/app_provider.dart';
import '../theme/app_theme.dart';
import 'preview_screen.dart';

class TemplateSelectionScreen extends StatelessWidget {
  const TemplateSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final current = provider.currentResume?.templateType ?? ResumeTemplateType.modern;

    final templates = ResumeTemplateType.values;

    final templateColors = {
      ResumeTemplateType.modern: AppTheme.accent,
      ResumeTemplateType.minimal: Colors.grey.shade600,
      ResumeTemplateType.professional: const Color(0xFF1B2A4A),
      ResumeTemplateType.creative: AppTheme.coral,
      ResumeTemplateType.atsFriendly: AppTheme.teal,
    };

    final templateIcons = {
      ResumeTemplateType.modern: Icons.auto_awesome_rounded,
      ResumeTemplateType.minimal: Icons.text_snippet_rounded,
      ResumeTemplateType.professional: Icons.business_center_rounded,
      ResumeTemplateType.creative: Icons.palette_rounded,
      ResumeTemplateType.atsFriendly: Icons.search_rounded,
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose Template'),
        actions: [
          TextButton.icon(
            onPressed: () {
              provider.saveCurrentResume();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const PreviewScreen(),
                ),
              );
            },
            icon: const Icon(Icons.visibility_rounded, size: 18),
            label: const Text('Preview'),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select a Template',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Choose a style that best represents you',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.color
                        ?.withAlpha(120),
                  ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.72,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                ),
                itemCount: templates.length,
                itemBuilder: (_, index) {
                  final template = templates[index];
                  final isSelected = template == current;
                  final color = templateColors[template] ?? AppTheme.accent;
                  final icon = templateIcons[template] ?? Icons.article;

                  return GestureDetector(
                    onTap: () => provider.setTemplate(template),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardTheme.color,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected ? color : Colors.transparent,
                          width: 2.5,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: color.withAlpha(40),
                                  blurRadius: 12,
                                  spreadRadius: 2,
                                ),
                              ]
                            : null,
                      ),
                      child: Column(
                        children: [
                          Expanded(
                            child: Container(
                              margin: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: color.withAlpha(15),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Center(
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.center,
                                  children: [
                                    // Template preview mockup
                                    Container(
                                      width: 60,
                                      height: 80,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius:
                                            BorderRadius.circular(4),
                                        boxShadow: [
                                          BoxShadow(
                                            color:
                                                Colors.black.withAlpha(25),
                                            blurRadius: 8,
                                          ),
                                        ],
                                      ),
                                      child: Column(
                                        children: [
                                          Container(
                                            height: 16,
                                            decoration: BoxDecoration(
                                              color: color,
                                              borderRadius:
                                                  const BorderRadius
                                                      .vertical(
                                                top: Radius.circular(4),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          ...List.generate(
                                            4,
                                            (i) => Container(
                                              height: 3,
                                              margin:
                                                  const EdgeInsets
                                                      .symmetric(
                                                horizontal: 6,
                                                vertical: 2,
                                              ),
                                              decoration: BoxDecoration(
                                                color: Colors
                                                    .grey.shade300,
                                                borderRadius:
                                                    BorderRadius
                                                        .circular(2),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                                12, 0, 12, 12),
                            child: Row(
                              children: [
                                Icon(icon, color: color, size: 18),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        template.displayName,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall
                                            ?.copyWith(
                                              fontWeight:
                                                  FontWeight.w700,
                                            ),
                                      ),
                                      Text(
                                        template.description,
                                        style:
                                            Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                                  fontSize: 10,
                                                  color: Theme.of(
                                                          context)
                                                      .textTheme
                                                      .bodySmall
                                                      ?.color
                                                      ?.withAlpha(100),
                                                ),
                                        maxLines: 2,
                                      ),
                                    ],
                                  ),
                                ),
                                if (isSelected)
                                  Container(
                                    padding: const EdgeInsets.all(2),
                                    decoration: BoxDecoration(
                                      color: color,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.check,
                                        color: Colors.white,
                                        size: 14),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                      .animate()
                      .fadeIn(
                        delay: Duration(milliseconds: 80 * index),
                        duration: 400.ms,
                      )
                      .scale(begin: const Offset(0.95, 0.95));
                },
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  provider.saveCurrentResume();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const PreviewScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.visibility_rounded),
                label: const Text('Preview & Export'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
