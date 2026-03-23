import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../services/ai_service.dart';
import '../services/app_provider.dart';
import '../theme/app_theme.dart';

class AiToolsScreen extends StatefulWidget {
  const AiToolsScreen({super.key});

  @override
  State<AiToolsScreen> createState() => _AiToolsScreenState();
}

class _AiToolsScreenState extends State<AiToolsScreen> {
  final _jobDescController = TextEditingController();
  final _textController = TextEditingController();
  bool _loading = false;
  String? _result;
  String _activeTool = '';

  @override
  void dispose() {
    _jobDescController.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Tools'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('AI-Powered Tools',
                    style: Theme.of(context).textTheme.headlineMedium)
                .animate()
                .fadeIn(),
            const SizedBox(height: 4),
            Text(
              'Select a resume first, then use these tools',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.color
                        ?.withAlpha(120),
                  ),
            ),
            const SizedBox(height: 20),

            // ─── Tool Grid ──────────────────────────────────────────
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.3,
              children: [
                _ToolCard(
                  icon: Icons.mail_rounded,
                  title: 'Cover Letter',
                  subtitle: 'Generate from resume',
                  color: AppTheme.accent,
                  onTap: () => _showJobDescDialog('cover_letter'),
                ),
                _ToolCard(
                  icon: Icons.quiz_rounded,
                  title: 'Interview Prep',
                  subtitle: 'Generate questions',
                  color: AppTheme.teal,
                  onTap: () => _runTool('interview'),
                ),
                _ToolCard(
                  icon: Icons.key_rounded,
                  title: 'Keyword Check',
                  subtitle: 'Match job description',
                  color: AppTheme.gold,
                  onTap: () => _showJobDescDialog('keywords'),
                ),
                _ToolCard(
                  icon: Icons.trending_up_rounded,
                  title: 'Skill Gap',
                  subtitle: 'Find missing skills',
                  color: AppTheme.coral,
                  onTap: () => _showJobDescDialog('skill_gap'),
                ),
                _ToolCard(
                  icon: Icons.route_rounded,
                  title: 'Career Path',
                  subtitle: 'Get recommendations',
                  color: const Color(0xFF8B5CF6),
                  onTap: () => _runTool('career'),
                ),
                _ToolCard(
                  icon: Icons.spellcheck_rounded,
                  title: 'Grammar Fix',
                  subtitle: 'Correct text',
                  color: const Color(0xFF059669),
                  onTap: () => _showGrammarDialog(),
                ),
              ],
            ).animate().fadeIn(delay: 200.ms),

            // ─── Results ────────────────────────────────────────────
            if (_loading) ...[
              const SizedBox(height: 24),
              Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(color: AppTheme.accent),
                    const SizedBox(height: 12),
                    Text('AI is working on $_activeTool...',
                        style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
            ],

            if (_result != null) ...[
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppTheme.accent.withAlpha(40),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.auto_awesome_rounded,
                            color: AppTheme.accent, size: 18),
                        const SizedBox(width: 8),
                        Text('Result',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700)),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () => setState(() => _result = null),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SelectableText(
                      _result!,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ).animate().fadeIn().slideY(begin: 0.05),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _runTool(String tool) async {
    final provider = context.read<AppProvider>();
    final resume = provider.currentResume;
    if (resume == null) {
      _showNoResumeSnackbar();
      return;
    }

    setState(() {
      _loading = true;
      _result = null;
      _activeTool = tool;
    });

    switch (tool) {
      case 'interview':
        final questions =
            await AiService.generateInterviewQuestions(resume.toJsonString());
        setState(() {
          _loading = false;
          _result = questions?.asMap().entries.map((e) =>
              '${e.key + 1}. ${e.value}').join('\n\n') ??
              'AI unavailable. Check your API key in Settings.';
        });
        break;

      case 'career':
        final recommendations =
            await AiService.getCareerRecommendations(resume.toJsonString());
        setState(() {
          _loading = false;
          _result = recommendations?.asMap().entries.map((e) =>
              '${e.key + 1}. ${e.value}').join('\n\n') ??
              'AI unavailable. Check your API key in Settings.';
        });
        break;
    }
  }

  void _showJobDescDialog(String tool) {
    final provider = context.read<AppProvider>();
    if (provider.currentResume == null) {
      _showNoResumeSnackbar();
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Enter Job Description'),
        content: TextField(
          controller: _jobDescController,
          maxLines: 6,
          decoration: const InputDecoration(
            hintText: 'Paste the job description here...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _runJobTool(tool);
            },
            child: const Text('Analyze'),
          ),
        ],
      ),
    );
  }

  Future<void> _runJobTool(String tool) async {
    final provider = context.read<AppProvider>();
    final resume = provider.currentResume!;
    final jobDesc = _jobDescController.text.trim();
    if (jobDesc.isEmpty) return;

    setState(() {
      _loading = true;
      _result = null;
      _activeTool = tool;
    });

    switch (tool) {
      case 'cover_letter':
        final letter =
            await AiService.generateCoverLetter(resume.toJsonString(), jobDesc);
        setState(() {
          _loading = false;
          _result = letter ?? 'AI unavailable. Check your API key.';
        });
        break;

      case 'keywords':
        final result = await AiService.analyzeKeywordDensity(
            resume.toJsonString(), jobDesc);
        if (result != null) {
          final matched = (result['matchedKeywords'] as List?)?.join(', ') ?? '';
          final missing = (result['missingKeywords'] as List?)?.join(', ') ?? '';
          setState(() {
            _loading = false;
            _result =
                '📊 Match: ${result['matchPercentage']}%\n\n✅ Matched Keywords:\n$matched\n\n❌ Missing Keywords:\n$missing';
          });
        } else {
          setState(() {
            _loading = false;
            _result = 'AI unavailable. Check your API key.';
          });
        }
        break;

      case 'skill_gap':
        final result =
            await AiService.analyzeSkillGap(resume.skills, jobDesc);
        if (result != null) {
          final matched = (result['matchedSkills'] as List?)?.join(', ') ?? '';
          final missing = (result['missingSkills'] as List?)?.join(', ') ?? '';
          final recommended =
              (result['recommendedSkills'] as List?)?.join(', ') ?? '';
          setState(() {
            _loading = false;
            _result =
                '📊 Match Score: ${result['matchScore']}%\n\n✅ Matched Skills:\n$matched\n\n❌ Missing Skills:\n$missing\n\n📚 Recommended to Learn:\n$recommended';
          });
        } else {
          setState(() {
            _loading = false;
            _result = 'AI unavailable. Check your API key.';
          });
        }
        break;
    }
    _jobDescController.clear();
  }

  void _showGrammarDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Grammar Correction'),
        content: TextField(
          controller: _textController,
          maxLines: 6,
          decoration: const InputDecoration(
            hintText: 'Paste text to correct...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              setState(() {
                _loading = true;
                _result = null;
                _activeTool = 'grammar';
              });
              final corrected =
                  await AiService.correctGrammar(_textController.text);
              setState(() {
                _loading = false;
                _result = corrected ?? 'AI unavailable. Check your API key.';
              });
              _textController.clear();
            },
            child: const Text('Fix Grammar'),
          ),
        ],
      ),
    );
  }

  void _showNoResumeSnackbar() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
            'No resume selected. Create or edit a resume first.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

class _ToolCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _ToolCard({
    required this.icon,
    required this.title,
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
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: color.withAlpha(15),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withAlpha(40)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withAlpha(25),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(height: 10),
              Text(title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      )),
              const SizedBox(height: 2),
              Text(subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.color
                            ?.withAlpha(120),
                      )),
            ],
          ),
        ),
      ),
    );
  }
}
