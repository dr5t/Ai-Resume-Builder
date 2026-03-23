import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import '../services/app_provider.dart';
import '../services/ai_service.dart';
import '../services/pdf_service.dart';
import '../theme/app_theme.dart';

class PreviewScreen extends StatefulWidget {
  const PreviewScreen({super.key});

  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  int? _resumeScore;
  bool _scoreLoading = false;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final resume = provider.currentResume;

    if (resume == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Preview')),
        body: const Center(child: Text('No resume data')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Resume Preview'),
        actions: [
          if (_resumeScore != null)
            Container(
              margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              decoration: BoxDecoration(
                color: _scoreColor.withAlpha(30),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _scoreColor.withAlpha(80)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star_rounded, color: _scoreColor, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    '$_resumeScore/100',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: _scoreColor,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            )
                .animate()
                .fadeIn()
                .scale(begin: const Offset(0.8, 0.8)),
          if (_scoreLoading)
            Padding(
              padding: const EdgeInsets.all(12),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppTheme.gold,
                ),
              ),
            ),
          PopupMenuButton<String>(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 'score',
                child: Row(
                  children: [
                    Icon(Icons.analytics_rounded, size: 18),
                    SizedBox(width: 8),
                    Text('Score Resume (AI)'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'share',
                child: Row(
                  children: [
                    Icon(Icons.share_rounded, size: 18),
                    SizedBox(width: 8),
                    Text('Share PDF'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'print',
                child: Row(
                  children: [
                    Icon(Icons.print_rounded, size: 18),
                    SizedBox(width: 8),
                    Text('Print'),
                  ],
                ),
              ),
            ],
            onSelected: (val) async {
              switch (val) {
                case 'score':
                  await _scoreResume();
                  break;
                case 'share':
                  final pdfData =
                      await PdfService.generatePdf(resume);
                  await Printing.sharePdf(
                      bytes: pdfData,
                      filename: '${resume.title}.pdf');
                  break;
                case 'print':
                  final pdfData =
                      await PdfService.generatePdf(resume);
                  await Printing.layoutPdf(
                      onLayout: (_) async => pdfData);
                  break;
              }
            },
          ),
        ],
      ),
      body: PdfPreview(
        build: (_) => PdfService.generatePdf(resume),
        canChangeOrientation: false,
        canChangePageFormat: false,
        canDebug: false,
        pdfFileName: '${resume.title}.pdf',
        actions: [
          IconButton(
            onPressed: () async {
              final pdfData = await PdfService.generatePdf(resume);
              await Printing.sharePdf(
                  bytes: pdfData,
                  filename: '${resume.title}.pdf');
            },
            icon: const Icon(Icons.download_rounded),
            tooltip: 'Download PDF',
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          border: Border(
            top: BorderSide(
              color:
                  Theme.of(context).dividerTheme.color ?? Colors.grey,
            ),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () async {
                  await _scoreResume();
                },
                icon: Icon(
                  _scoreLoading
                      ? Icons.hourglass_top_rounded
                      : Icons.auto_awesome_rounded,
                  size: 18,
                ),
                label: Text(_scoreLoading ? 'Scoring...' : 'AI Score'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.gold,
                  side: BorderSide(color: AppTheme.gold.withAlpha(120)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () async {
                  final pdfData =
                      await PdfService.generatePdf(resume);
                  await Printing.sharePdf(
                      bytes: pdfData,
                      filename: '${resume.title}.pdf');
                },
                icon: const Icon(Icons.download_rounded, size: 18),
                label: const Text('Export PDF'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color get _scoreColor {
    if (_resumeScore == null) return AppTheme.accent;
    if (_resumeScore! >= 80) return AppTheme.teal;
    if (_resumeScore! >= 60) return AppTheme.gold;
    return AppTheme.coral;
  }

  Future<void> _scoreResume() async {
    final provider = context.read<AppProvider>();
    final resume = provider.currentResume;
    if (resume == null) return;

    setState(() => _scoreLoading = true);
    final score = await AiService.scoreResume(resume.toJsonString());
    setState(() {
      _scoreLoading = false;
      _resumeScore = score;
    });

    if (score == null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'AI scoring unavailable. Add your Gemini API key in Settings.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}
