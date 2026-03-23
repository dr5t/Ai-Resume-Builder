import 'dart:convert';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/resume_model.dart';

class PdfService {
  static Future<Uint8List> generatePdf(ResumeData resume) async {
    switch (resume.templateType) {
      case ResumeTemplateType.modern:
        return _generateModern(resume);
      case ResumeTemplateType.minimal:
        return _generateMinimal(resume);
      case ResumeTemplateType.professional:
        return _generateProfessional(resume);
      case ResumeTemplateType.creative:
        return _generateCreative(resume);
      case ResumeTemplateType.atsFriendly:
        return _generateAtsFriendly(resume);
    }
  }

  // ─── Modern Template ─────────────────────────────────────────────────
  static Future<Uint8List> _generateModern(ResumeData resume) async {
    final pdf = pw.Document();
    final accentColor = PdfColor.fromHex('#6C63FF');

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (context) => [
          // Header
          _modernHeader(resume, accentColor),
          pw.SizedBox(height: 20),
          if (resume.professionalSummary.isNotEmpty) ...[
            _sectionTitle('Professional Summary', accentColor),
            pw.Text(resume.professionalSummary,
                style: const pw.TextStyle(fontSize: 10, lineSpacing: 4)),
            pw.SizedBox(height: 16),
          ],
          if (resume.workExperience.isNotEmpty) ...[
            _sectionTitle('Work Experience', accentColor),
            ...resume.workExperience.map((e) => _experienceItem(e, accentColor)),
            pw.SizedBox(height: 16),
          ],
          if (resume.education.isNotEmpty) ...[
            _sectionTitle('Education', accentColor),
            ...resume.education.map((e) => _educationItem(e, accentColor)),
            pw.SizedBox(height: 16),
          ],
          if (resume.skills.isNotEmpty) ...[
            _sectionTitle('Skills', accentColor),
            _skillChips(resume.skills, accentColor),
            pw.SizedBox(height: 16),
          ],
          if (resume.projects.isNotEmpty) ...[
            _sectionTitle('Projects', accentColor),
            ...resume.projects.map((p) => _projectItem(p, accentColor)),
            pw.SizedBox(height: 16),
          ],
          if (resume.certifications.isNotEmpty) ...[
            _sectionTitle('Certifications', accentColor),
            ...resume.certifications.map((c) => _certItem(c)),
            pw.SizedBox(height: 16),
          ],
          if (resume.languages.isNotEmpty) ...[
            _sectionTitle('Languages', accentColor),
            pw.Wrap(
              spacing: 10,
              children: resume.languages
                  .map((l) => pw.Text('• $l',
                      style: const pw.TextStyle(fontSize: 10)))
                  .toList(),
            ),
            pw.SizedBox(height: 16),
          ],
          if (resume.achievements.isNotEmpty) ...[
            _sectionTitle('Achievements', accentColor),
            ...resume.achievements.map((a) => pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 4),
                  child: pw.Text('• $a',
                      style: const pw.TextStyle(fontSize: 10)),
                )),
          ],
        ],
      ),
    );
    return pdf.save();
  }

  static pw.Widget _modernHeader(ResumeData resume, PdfColor accent) {
    final info = resume.personalInfo;
    pw.Widget? photoWidget;
    if (info.photoBase64 != null && info.photoBase64!.isNotEmpty) {
      try {
        final bytes = base64Decode(info.photoBase64!);
        final image = pw.MemoryImage(bytes);
        photoWidget = pw.ClipOval(
          child: pw.Image(image, width: 60, height: 60, fit: pw.BoxFit.cover),
        );
      } catch (_) {}
    }

    return pw.Container(
      padding: const pw.EdgeInsets.all(20),
      decoration: pw.BoxDecoration(
        color: accent,
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          if (photoWidget != null) ...[photoWidget, pw.SizedBox(width: 16)],
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(info.fullName,
                    style: pw.TextStyle(
                        fontSize: 22,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.white)),
                pw.SizedBox(height: 6),
                pw.Wrap(
                  spacing: 12,
                  children: [
                    if (info.email.isNotEmpty)
                      pw.Text(info.email,
                          style: const pw.TextStyle(
                              fontSize: 9, color: PdfColors.white)),
                    if (info.phone.isNotEmpty)
                      pw.Text(info.phone,
                          style: const pw.TextStyle(
                              fontSize: 9, color: PdfColors.white)),
                    if (info.address.isNotEmpty)
                      pw.Text(info.address,
                          style: const pw.TextStyle(
                              fontSize: 9, color: PdfColors.white)),
                    if (info.linkedIn.isNotEmpty)
                      pw.Text(info.linkedIn,
                          style: const pw.TextStyle(
                              fontSize: 9, color: PdfColors.white)),
                    if (info.website.isNotEmpty)
                      pw.Text(info.website,
                          style: const pw.TextStyle(
                              fontSize: 9, color: PdfColors.white)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Minimal Template ────────────────────────────────────────────────
  static Future<Uint8List> _generateMinimal(ResumeData resume) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(50),
        build: (context) => [
          pw.Center(
            child: pw.Text(resume.personalInfo.fullName,
                style: pw.TextStyle(
                    fontSize: 26, fontWeight: pw.FontWeight.bold)),
          ),
          pw.SizedBox(height: 6),
          pw.Center(
            child: pw.Text(
              [
                resume.personalInfo.email,
                resume.personalInfo.phone,
                resume.personalInfo.address,
              ].where((s) => s.isNotEmpty).join('  •  '),
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
            ),
          ),
          if (resume.personalInfo.linkedIn.isNotEmpty ||
              resume.personalInfo.website.isNotEmpty) ...[
            pw.SizedBox(height: 3),
            pw.Center(
              child: pw.Text(
                [
                  resume.personalInfo.linkedIn,
                  resume.personalInfo.website,
                ].where((s) => s.isNotEmpty).join('  •  '),
                style:
                    const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
              ),
            ),
          ],
          pw.SizedBox(height: 16),
          pw.Divider(thickness: 0.5),
          pw.SizedBox(height: 12),
          if (resume.professionalSummary.isNotEmpty) ...[
            _minimalSection('SUMMARY'),
            pw.Text(resume.professionalSummary,
                style: const pw.TextStyle(fontSize: 10, lineSpacing: 4)),
            pw.SizedBox(height: 14),
          ],
          if (resume.workExperience.isNotEmpty) ...[
            _minimalSection('EXPERIENCE'),
            ...resume.workExperience
                .map((e) => _experienceItem(e, PdfColors.black)),
            pw.SizedBox(height: 14),
          ],
          if (resume.education.isNotEmpty) ...[
            _minimalSection('EDUCATION'),
            ...resume.education
                .map((e) => _educationItem(e, PdfColors.black)),
            pw.SizedBox(height: 14),
          ],
          if (resume.skills.isNotEmpty) ...[
            _minimalSection('SKILLS'),
            pw.Text(resume.skills.join('  •  '),
                style: const pw.TextStyle(fontSize: 10)),
            pw.SizedBox(height: 14),
          ],
          if (resume.projects.isNotEmpty) ...[
            _minimalSection('PROJECTS'),
            ...resume.projects
                .map((p) => _projectItem(p, PdfColors.black)),
            pw.SizedBox(height: 14),
          ],
          if (resume.certifications.isNotEmpty) ...[
            _minimalSection('CERTIFICATIONS'),
            ...resume.certifications.map((c) => _certItem(c)),
          ],
          if (resume.languages.isNotEmpty) ...[
            _minimalSection('LANGUAGES'),
            pw.Text(resume.languages.join('  •  '),
                style: const pw.TextStyle(fontSize: 10)),
          ],
          if (resume.achievements.isNotEmpty) ...[
            pw.SizedBox(height: 14),
            _minimalSection('ACHIEVEMENTS'),
            ...resume.achievements.map((a) => pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 3),
                  child: pw.Text('• $a',
                      style: const pw.TextStyle(fontSize: 10)),
                )),
          ],
        ],
      ),
    );
    return pdf.save();
  }

  static pw.Widget _minimalSection(String title) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(title,
              style: pw.TextStyle(
                  fontSize: 11,
                  fontWeight: pw.FontWeight.bold,
                  letterSpacing: 2)),
          pw.Divider(thickness: 0.3),
          pw.SizedBox(height: 6),
        ],
      );

  // ─── Professional Template ───────────────────────────────────────────
  static Future<Uint8List> _generateProfessional(ResumeData resume) async {
    final pdf = pw.Document();
    final navyBlue = PdfColor.fromHex('#1B2A4A');

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(0),
        build: (context) => [
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Left sidebar
              pw.Container(
                width: 180,
                padding: const pw.EdgeInsets.all(20),
                color: navyBlue,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    if (resume.personalInfo.photoBase64 != null) ...[
                      _tryBuildPhoto(resume.personalInfo.photoBase64!, 70),
                      pw.SizedBox(height: 14),
                    ],
                    pw.Text('CONTACT',
                        style: pw.TextStyle(
                            fontSize: 10,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.white,
                            letterSpacing: 2)),
                    pw.SizedBox(height: 8),
                    if (resume.personalInfo.email.isNotEmpty)
                      _sidebarItem('Email', resume.personalInfo.email),
                    if (resume.personalInfo.phone.isNotEmpty)
                      _sidebarItem('Phone', resume.personalInfo.phone),
                    if (resume.personalInfo.address.isNotEmpty)
                      _sidebarItem('Address', resume.personalInfo.address),
                    if (resume.personalInfo.linkedIn.isNotEmpty)
                      _sidebarItem('LinkedIn', resume.personalInfo.linkedIn),
                    if (resume.personalInfo.website.isNotEmpty)
                      _sidebarItem('Website', resume.personalInfo.website),
                    pw.SizedBox(height: 16),
                    if (resume.skills.isNotEmpty) ...[
                      pw.Text('SKILLS',
                          style: pw.TextStyle(
                              fontSize: 10,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColors.white,
                              letterSpacing: 2)),
                      pw.SizedBox(height: 8),
                      ...resume.skills.map((s) => pw.Padding(
                            padding: const pw.EdgeInsets.only(bottom: 4),
                            child: pw.Text('• $s',
                                style: const pw.TextStyle(
                                    fontSize: 9, color: PdfColors.white)),
                          )),
                    ],
                    if (resume.languages.isNotEmpty) ...[
                      pw.SizedBox(height: 16),
                      pw.Text('LANGUAGES',
                          style: pw.TextStyle(
                              fontSize: 10,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColors.white,
                              letterSpacing: 2)),
                      pw.SizedBox(height: 8),
                      ...resume.languages.map((l) => pw.Padding(
                            padding: const pw.EdgeInsets.only(bottom: 4),
                            child: pw.Text('• $l',
                                style: const pw.TextStyle(
                                    fontSize: 9, color: PdfColors.white)),
                          )),
                    ],
                  ],
                ),
              ),
              // Right main content
              pw.Expanded(
                child: pw.Padding(
                  padding: const pw.EdgeInsets.all(24),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(resume.personalInfo.fullName,
                          style: pw.TextStyle(
                              fontSize: 24,
                              fontWeight: pw.FontWeight.bold,
                              color: navyBlue)),
                      pw.SizedBox(height: 12),
                      if (resume.professionalSummary.isNotEmpty) ...[
                        _sectionTitle('Profile', navyBlue),
                        pw.Text(resume.professionalSummary,
                            style: const pw.TextStyle(
                                fontSize: 10, lineSpacing: 4)),
                        pw.SizedBox(height: 14),
                      ],
                      if (resume.workExperience.isNotEmpty) ...[
                        _sectionTitle('Experience', navyBlue),
                        ...resume.workExperience
                            .map((e) => _experienceItem(e, navyBlue)),
                        pw.SizedBox(height: 14),
                      ],
                      if (resume.education.isNotEmpty) ...[
                        _sectionTitle('Education', navyBlue),
                        ...resume.education
                            .map((e) => _educationItem(e, navyBlue)),
                        pw.SizedBox(height: 14),
                      ],
                      if (resume.projects.isNotEmpty) ...[
                        _sectionTitle('Projects', navyBlue),
                        ...resume.projects
                            .map((p) => _projectItem(p, navyBlue)),
                        pw.SizedBox(height: 14),
                      ],
                      if (resume.certifications.isNotEmpty) ...[
                        _sectionTitle('Certifications', navyBlue),
                        ...resume.certifications.map((c) => _certItem(c)),
                      ],
                      if (resume.achievements.isNotEmpty) ...[
                        pw.SizedBox(height: 14),
                        _sectionTitle('Achievements', navyBlue),
                        ...resume.achievements.map((a) => pw.Padding(
                              padding: const pw.EdgeInsets.only(bottom: 3),
                              child: pw.Text('• $a',
                                  style: const pw.TextStyle(fontSize: 10)),
                            )),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    return pdf.save();
  }

  static pw.Widget _sidebarItem(String label, String value) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 6),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(label,
                style: pw.TextStyle(
                    fontSize: 7,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.grey400)),
            pw.Text(value,
                style:
                    const pw.TextStyle(fontSize: 8, color: PdfColors.white)),
          ],
        ),
      );

  // ─── Creative Template ───────────────────────────────────────────────
  static Future<Uint8List> _generateCreative(ResumeData resume) async {
    final pdf = pw.Document();
    final coral = PdfColor.fromHex('#FF6B6B');
    final teal = PdfColor.fromHex('#00BFA6');

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        build: (context) => [
          // Creative header with gradient bar
          pw.Container(
            height: 6,
            decoration: const pw.BoxDecoration(
              color: PdfColors.deepOrange,
            ),
          ),
          pw.SizedBox(height: 16),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              if (resume.personalInfo.photoBase64 != null) ...[
                _tryBuildPhoto(resume.personalInfo.photoBase64!, 65),
                pw.SizedBox(width: 16),
              ],
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(resume.personalInfo.fullName,
                        style: pw.TextStyle(
                            fontSize: 28,
                            fontWeight: pw.FontWeight.bold,
                            color: coral)),
                    pw.SizedBox(height: 6),
                    pw.Wrap(
                      spacing: 8,
                      children: [
                        if (resume.personalInfo.email.isNotEmpty)
                          _creativeContact(resume.personalInfo.email, teal),
                        if (resume.personalInfo.phone.isNotEmpty)
                          _creativeContact(resume.personalInfo.phone, teal),
                        if (resume.personalInfo.address.isNotEmpty)
                          _creativeContact(resume.personalInfo.address, teal),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 16),
          if (resume.professionalSummary.isNotEmpty) ...[
            _creativeSectionTitle('About Me', coral),
            pw.Text(resume.professionalSummary,
                style: const pw.TextStyle(fontSize: 10, lineSpacing: 4)),
            pw.SizedBox(height: 14),
          ],
          if (resume.skills.isNotEmpty) ...[
            _creativeSectionTitle('Skills', coral),
            _skillChips(resume.skills, coral),
            pw.SizedBox(height: 14),
          ],
          if (resume.workExperience.isNotEmpty) ...[
            _creativeSectionTitle('Experience', coral),
            ...resume.workExperience
                .map((e) => _experienceItem(e, coral)),
            pw.SizedBox(height: 14),
          ],
          if (resume.education.isNotEmpty) ...[
            _creativeSectionTitle('Education', coral),
            ...resume.education.map((e) => _educationItem(e, coral)),
            pw.SizedBox(height: 14),
          ],
          if (resume.projects.isNotEmpty) ...[
            _creativeSectionTitle('Projects', coral),
            ...resume.projects.map((p) => _projectItem(p, coral)),
            pw.SizedBox(height: 14),
          ],
          if (resume.certifications.isNotEmpty) ...[
            _creativeSectionTitle('Certifications', coral),
            ...resume.certifications.map((c) => _certItem(c)),
          ],
          if (resume.achievements.isNotEmpty) ...[
            pw.SizedBox(height: 14),
            _creativeSectionTitle('Achievements', coral),
            ...resume.achievements.map((a) => pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 3),
                  child:
                      pw.Text('★ $a', style: const pw.TextStyle(fontSize: 10)),
                )),
          ],
        ],
      ),
    );
    return pdf.save();
  }

  static pw.Widget _creativeContact(String value, PdfColor color) =>
      pw.Container(
        padding:
            const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: pw.BoxDecoration(
          color: color,
          borderRadius: pw.BorderRadius.circular(12),
        ),
        child: pw.Text(value,
            style: const pw.TextStyle(
                fontSize: 8, color: PdfColors.white)),
      );

  static pw.Widget _creativeSectionTitle(String title, PdfColor color) =>
      pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 8),
        child: pw.Row(
          children: [
            pw.Container(width: 4, height: 16, color: color),
            pw.SizedBox(width: 8),
            pw.Text(title,
                style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                    color: color)),
          ],
        ),
      );

  // ─── ATS-Friendly Template ──────────────────────────────────────────
  static Future<Uint8List> _generateAtsFriendly(ResumeData resume) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(50),
        build: (context) => [
          // Plain text header - ATS optimized
          pw.Text(resume.personalInfo.fullName,
              style: pw.TextStyle(
                  fontSize: 20, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 4),
          pw.Text(
            [
              resume.personalInfo.email,
              resume.personalInfo.phone,
              resume.personalInfo.address,
              resume.personalInfo.linkedIn,
              resume.personalInfo.website,
            ].where((s) => s.isNotEmpty).join(' | '),
            style: const pw.TextStyle(fontSize: 9),
          ),
          pw.Divider(thickness: 1),
          pw.SizedBox(height: 10),
          if (resume.professionalSummary.isNotEmpty) ...[
            _atsSection('PROFESSIONAL SUMMARY'),
            pw.Text(resume.professionalSummary,
                style: const pw.TextStyle(fontSize: 10, lineSpacing: 4)),
            pw.SizedBox(height: 12),
          ],
          if (resume.skills.isNotEmpty) ...[
            _atsSection('TECHNICAL SKILLS'),
            pw.Text(resume.skills.join(', '),
                style: const pw.TextStyle(fontSize: 10)),
            pw.SizedBox(height: 12),
          ],
          if (resume.workExperience.isNotEmpty) ...[
            _atsSection('WORK EXPERIENCE'),
            ...resume.workExperience.map((e) => pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 10),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('${e.position} — ${e.company}',
                          style: pw.TextStyle(
                              fontSize: 11,
                              fontWeight: pw.FontWeight.bold)),
                      pw.Text(
                          '${e.startDate} - ${e.isCurrentRole ? "Present" : e.endDate}',
                          style: const pw.TextStyle(
                              fontSize: 9, color: PdfColors.grey700)),
                      pw.SizedBox(height: 3),
                      pw.Text(e.description,
                          style: const pw.TextStyle(
                              fontSize: 10, lineSpacing: 3)),
                    ],
                  ),
                )),
            pw.SizedBox(height: 12),
          ],
          if (resume.education.isNotEmpty) ...[
            _atsSection('EDUCATION'),
            ...resume.education.map((e) => pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 8),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('${e.degree} in ${e.field}',
                          style: pw.TextStyle(
                              fontSize: 11,
                              fontWeight: pw.FontWeight.bold)),
                      pw.Text('${e.institution} | ${e.startDate} - ${e.endDate}',
                          style: const pw.TextStyle(fontSize: 9)),
                      if (e.grade.isNotEmpty)
                        pw.Text('Grade: ${e.grade}',
                            style: const pw.TextStyle(fontSize: 9)),
                    ],
                  ),
                )),
          ],
          if (resume.projects.isNotEmpty) ...[
            _atsSection('PROJECTS'),
            ...resume.projects.map((p) => pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 8),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(p.name,
                          style: pw.TextStyle(
                              fontSize: 11,
                              fontWeight: pw.FontWeight.bold)),
                      pw.Text(p.description,
                          style: const pw.TextStyle(fontSize: 10)),
                      if (p.technologies.isNotEmpty)
                        pw.Text('Technologies: ${p.technologies}',
                            style: const pw.TextStyle(
                                fontSize: 9, color: PdfColors.grey700)),
                    ],
                  ),
                )),
          ],
          if (resume.certifications.isNotEmpty) ...[
            _atsSection('CERTIFICATIONS'),
            ...resume.certifications.map((c) => pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 4),
                  child: pw.Text('${c.name} — ${c.issuer} (${c.date})',
                      style: const pw.TextStyle(fontSize: 10)),
                )),
          ],
          if (resume.languages.isNotEmpty) ...[
            pw.SizedBox(height: 12),
            _atsSection('LANGUAGES'),
            pw.Text(resume.languages.join(', '),
                style: const pw.TextStyle(fontSize: 10)),
          ],
          if (resume.achievements.isNotEmpty) ...[
            pw.SizedBox(height: 12),
            _atsSection('ACHIEVEMENTS'),
            ...resume.achievements.map((a) => pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 3),
                  child:
                      pw.Text('• $a', style: const pw.TextStyle(fontSize: 10)),
                )),
          ],
        ],
      ),
    );
    return pdf.save();
  }

  static pw.Widget _atsSection(String title) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(title,
              style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                  letterSpacing: 1)),
          pw.Divider(thickness: 0.5),
          pw.SizedBox(height: 6),
        ],
      );

  // ─── Shared Helpers ──────────────────────────────────────────────────
  static pw.Widget _sectionTitle(String title, PdfColor color) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 8),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(title,
                style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                    color: color)),
            pw.Container(
                margin: const pw.EdgeInsets.only(top: 3),
                width: 40,
                height: 2,
                color: color),
          ],
        ),
      );

  static pw.Widget _experienceItem(WorkExperience exp, PdfColor accent) =>
      pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 10),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(exp.position,
                    style: pw.TextStyle(
                        fontSize: 11, fontWeight: pw.FontWeight.bold)),
                pw.Text(
                    '${exp.startDate} - ${exp.isCurrentRole ? "Present" : exp.endDate}',
                    style: const pw.TextStyle(
                        fontSize: 9, color: PdfColors.grey700)),
              ],
            ),
            pw.Text(exp.company,
                style: pw.TextStyle(fontSize: 10, color: accent)),
            pw.SizedBox(height: 3),
            pw.Text(exp.description,
                style: const pw.TextStyle(fontSize: 10, lineSpacing: 3)),
          ],
        ),
      );

  static pw.Widget _educationItem(Education edu, PdfColor accent) =>
      pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 8),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Expanded(
                  child: pw.Text('${edu.degree} in ${edu.field}',
                      style: pw.TextStyle(
                          fontSize: 11, fontWeight: pw.FontWeight.bold)),
                ),
                pw.Text('${edu.startDate} - ${edu.endDate}',
                    style: const pw.TextStyle(
                        fontSize: 9, color: PdfColors.grey700)),
              ],
            ),
            pw.Text(edu.institution,
                style: pw.TextStyle(fontSize: 10, color: accent)),
            if (edu.grade.isNotEmpty)
              pw.Text('Grade: ${edu.grade}',
                  style: const pw.TextStyle(fontSize: 9)),
          ],
        ),
      );

  static pw.Widget _projectItem(Project proj, PdfColor accent) =>
      pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 8),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(proj.name,
                style: pw.TextStyle(
                    fontSize: 11, fontWeight: pw.FontWeight.bold)),
            pw.Text(proj.description,
                style: const pw.TextStyle(fontSize: 10, lineSpacing: 3)),
            if (proj.technologies.isNotEmpty)
              pw.Text('Tech: ${proj.technologies}',
                  style: pw.TextStyle(
                      fontSize: 9, color: accent, fontStyle: pw.FontStyle.italic)),
            if (proj.link.isNotEmpty)
              pw.Text(proj.link,
                  style: const pw.TextStyle(
                      fontSize: 8, color: PdfColors.blue700)),
          ],
        ),
      );

  static pw.Widget _certItem(Certification cert) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 6),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(cert.name,
                style: pw.TextStyle(
                    fontSize: 10, fontWeight: pw.FontWeight.bold)),
            pw.Text('${cert.issuer} — ${cert.date}',
                style:
                    const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
          ],
        ),
      );

  static pw.Widget _skillChips(List<String> skills, PdfColor color) =>
      pw.Wrap(
        spacing: 6,
        runSpacing: 6,
        children: skills
            .map((s) => pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: color, width: 0.5),
                    borderRadius: pw.BorderRadius.circular(12),
                  ),
                  child: pw.Text(s, style: pw.TextStyle(fontSize: 9, color: color)),
                ))
            .toList(),
      );

  static pw.Widget _tryBuildPhoto(String base64Str, double size) {
    try {
      final bytes = base64Decode(base64Str);
      final image = pw.MemoryImage(bytes);
      return pw.ClipOval(
        child:
            pw.Image(image, width: size, height: size, fit: pw.BoxFit.cover),
      );
    } catch (_) {
      return pw.SizedBox();
    }
  }
}
