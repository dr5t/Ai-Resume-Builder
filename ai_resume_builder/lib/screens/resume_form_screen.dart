import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/resume_model.dart';
import '../services/ai_service.dart';
import '../services/app_provider.dart';
import '../theme/app_theme.dart';
import 'template_selection_screen.dart';

class ResumeFormScreen extends StatefulWidget {
  const ResumeFormScreen({super.key});

  @override
  State<ResumeFormScreen> createState() => _ResumeFormScreenState();
}

class _ResumeFormScreenState extends State<ResumeFormScreen> {
  late ResumeData _resume;
  bool _aiLoading = false;

  final _formKeys = List.generate(12, (_) => GlobalKey<FormState>());

  final _sectionLabels = [
    'Type & Category',
    'Personal Info',
    'Summary',
    'Education',
    'Skills',
    'Projects',
    'Experience',
    'Certifications',
    'Languages',
    'Achievements',
    'Research',
    'References',
  ];

  final _sectionIcons = [
    Icons.category_rounded,
    Icons.person_rounded,
    Icons.short_text_rounded,
    Icons.school_rounded,
    Icons.psychology_rounded,
    Icons.code_rounded,
    Icons.work_rounded,
    Icons.workspace_premium_rounded,
    Icons.language_rounded,
    Icons.emoji_events_rounded,
    Icons.science_rounded,
    Icons.people_rounded,
  ];

  @override
  void initState() {
    super.initState();
    final provider = context.read<AppProvider>();
    _resume = provider.currentResume ?? ResumeData(id: '');
  }

  void _autoSave() {
    final provider = context.read<AppProvider>();
    provider.updateCurrentResume(_resume);
    provider.saveCurrentResume();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final step = provider.currentFormStep;

    return Scaffold(
      appBar: AppBar(
        title: Text(_resume.title == 'Untitled Resume' || _resume.title == 'Untitled CV'
            ? 'New ${_resume.documentType.displayName}'
            : _resume.title),
        actions: [
          if (_aiLoading)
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
          IconButton(
            icon: const Icon(Icons.palette_rounded),
            tooltip: 'Choose Template',
            onPressed: () {
              _autoSave();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const TemplateSelectionScreen(),
                ),
              );
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          // ─── Step indicator ──────────────────────────────────────
          SizedBox(
            height: 48,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: _sectionLabels.length,
              itemBuilder: (_, i) {
                final isActive = i == step;
                final isCompleted = i < step;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    selected: isActive,
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isCompleted)
                          const Icon(Icons.check_circle, size: 14, color: AppTheme.teal)
                        else
                          Icon(_sectionIcons[i], size: 14),
                        const SizedBox(width: 4),
                        Text(_sectionLabels[i],
                            style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                    selectedColor: AppTheme.accent.withAlpha(40),
                    onSelected: (_) {
                      _autoSave();
                      provider.setFormStep(i);
                    },
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),

          // ─── Form Content ────────────────────────────────────────
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Form(
                key: _formKeys[step],
                child: _buildSection(step),
              ),
            ),
          ),

          // ─── Navigation ──────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              border: Border(
                top: BorderSide(
                  color: Theme.of(context).dividerTheme.color ?? Colors.grey,
                ),
              ),
            ),
            child: Row(
              children: [
                if (step > 0)
                  OutlinedButton.icon(
                    onPressed: () {
                      _autoSave();
                      provider.setFormStep(step - 1);
                    },
                    icon: const Icon(Icons.arrow_back_rounded, size: 18),
                    label: const Text('Back'),
                  ),
                const Spacer(),
                if (step < _sectionLabels.length - 1)
                  ElevatedButton.icon(
                    onPressed: () {
                      _autoSave();
                      provider.setFormStep(step + 1);
                    },
                    icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                    label: const Text('Next'),
                  )
                else
                  ElevatedButton.icon(
                    onPressed: () {
                      _autoSave();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const TemplateSelectionScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.palette_rounded, size: 18),
                    label: const Text('Choose Template'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.teal,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Build each section ──────────────────────────────────────────────
  Widget _buildSection(int step) {
    switch (step) {
      case 0:
        return _documentTypeSection();
      case 1:
        return _personalInfoSection();
      case 2:
        return _summarySection();
      case 3:
        return _educationSection();
      case 4:
        return _skillsSection();
      case 5:
        return _projectsSection();
      case 6:
        return _experienceSection();
      case 7:
        return _certificationsSection();
      case 8:
        return _languagesSection();
      case 9:
        return _achievementsSection();
      case 10:
        return _researchSection();
      case 11:
        return _referencesSection();
      default:
        return const SizedBox();
    }
  }

  // ─── 0. Document Type & Category ─────────────────────────────────────
  Widget _documentTypeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('Document Type & Category', Icons.category_rounded),
        const SizedBox(height: 20),

        // Document Type
        Text('What are you creating?',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 10),
        Row(
          children: DocumentType.values.map((type) {
            final isSelected = _resume.documentType == type;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: type == DocumentType.resume ? 8 : 0),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => setState(() => _resume.documentType = type),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppTheme.accent.withAlpha(20)
                            : Theme.of(context).cardTheme.color,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected
                              ? AppTheme.accent
                              : Theme.of(context).dividerTheme.color ?? Colors.grey,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            type == DocumentType.resume
                                ? Icons.article_rounded
                                : Icons.assignment_rounded,
                            color: isSelected ? AppTheme.accent : null,
                            size: 28,
                          ),
                          const SizedBox(height: 6),
                          Text(type.displayName,
                              style: TextStyle(
                                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                color: isSelected ? AppTheme.accent : null,
                              )),
                          const SizedBox(height: 2),
                          Text(
                            type == DocumentType.resume
                                ? '1-2 pages, concise'
                                : 'Detailed, academic',
                            style: Theme.of(context).textTheme.bodySmall,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),

        const SizedBox(height: 24),

        // Category
        Text('Category / Industry',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: ResumeCategory.values.map((cat) {
            final isSelected = _resume.category == cat;
            return ChoiceChip(
              selected: isSelected,
              label: Text('${cat.icon} ${cat.displayName}'),
              selectedColor: AppTheme.accent.withAlpha(40),
              onSelected: (_) => setState(() => _resume.category = cat),
            );
          }).toList(),
        ),
      ],
    ).animate().fadeIn();
  }

  // ─── 1. Personal Info ────────────────────────────────────────────────
  Widget _personalInfoSection() {
    final info = _resume.personalInfo;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('Personal Information', Icons.person_rounded),
        const SizedBox(height: 16),
        // Photo
        Center(
          child: GestureDetector(
            onTap: _pickPhoto,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppTheme.accent.withAlpha(20),
                borderRadius: BorderRadius.circular(50),
                border: Border.all(color: AppTheme.accent.withAlpha(60), width: 2),
              ),
              child: info.photoBase64 != null && info.photoBase64!.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(50),
                      child: Image.memory(
                        base64Decode(info.photoBase64!),
                        fit: BoxFit.cover,
                        width: 100,
                        height: 100,
                      ),
                    )
                  : const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.camera_alt_rounded, color: AppTheme.accent),
                        SizedBox(height: 4),
                        Text('Add Photo',
                            style: TextStyle(fontSize: 10, color: AppTheme.accent)),
                      ],
                    ),
            ),
          ),
        ).animate().fadeIn().scale(begin: const Offset(0.9, 0.9)),
        const SizedBox(height: 20),
        _buildTextField('Full Name', info.fullName, (v) => info.fullName = v,
            icon: Icons.badge_rounded),
        _buildTextField('Email', info.email, (v) => info.email = v,
            icon: Icons.email_rounded, keyboardType: TextInputType.emailAddress),
        _buildTextField('Phone', info.phone, (v) => info.phone = v,
            icon: Icons.phone_rounded, keyboardType: TextInputType.phone),
        _buildTextField('Address', info.address, (v) => info.address = v,
            icon: Icons.location_on_rounded),
        _buildTextField('LinkedIn URL', info.linkedIn, (v) => info.linkedIn = v,
            icon: Icons.link_rounded),
        _buildTextField('Website / Portfolio', info.website, (v) => info.website = v,
            icon: Icons.language_rounded),
      ],
    );
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery, maxWidth: 400);
    if (image != null) {
      final bytes = await image.readAsBytes();
      setState(() {
        _resume.personalInfo.photoBase64 = base64Encode(bytes);
      });
    }
  }

  // ─── 2. Professional Summary ─────────────────────────────────────────
  Widget _summarySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('Professional Summary', Icons.short_text_rounded),
        const SizedBox(height: 16),
        TextFormField(
          initialValue: _resume.professionalSummary,
          maxLines: 5,
          decoration: const InputDecoration(
            hintText: 'Write a brief professional summary...',
            alignLabelWithHint: true,
          ),
          onChanged: (v) => _resume.professionalSummary = v,
        ),
        const SizedBox(height: 12),
        _aiButton(
          'Generate with AI ✨',
          () async {
            setState(() => _aiLoading = true);
            final context = '${_resume.personalInfo.fullName}, Skills: ${_resume.skills.join(", ")}, '
                'Experience in: ${_resume.workExperience.map((e) => e.position).join(", ")}';
            final result = await AiService.generateSummary(
                context.isEmpty ? 'General professional' : context);
            if (result != null && mounted) {
              setState(() {
                _resume.professionalSummary = result;
                _aiLoading = false;
              });
            } else {
              setState(() => _aiLoading = false);
              if (mounted) {
                ScaffoldMessenger.of(this.context).showSnackBar(
                  const SnackBar(
                    content: Text('AI unavailable. Add your Gemini API key in Settings.'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            }
          },
        ),
      ],
    );
  }

  // ─── 3. Education ────────────────────────────────────────────────────
  Widget _educationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('Education', Icons.school_rounded),
        const SizedBox(height: 12),
        ..._resume.education.asMap().entries.map((entry) {
          final i = entry.key;
          final edu = entry.value;
          return _removableCard(
            index: i,
            onRemove: () => setState(() => _resume.education.removeAt(i)),
            child: Column(
              children: [
                _buildTextField('Institution', edu.institution, (v) => edu.institution = v),
                _buildTextField('Degree', edu.degree, (v) => edu.degree = v),
                _buildTextField('Field of Study', edu.field, (v) => edu.field = v),
                Row(
                  children: [
                    Expanded(child: _buildTextField('Start Date', edu.startDate, (v) => edu.startDate = v)),
                    const SizedBox(width: 12),
                    Expanded(child: _buildTextField('End Date', edu.endDate, (v) => edu.endDate = v)),
                  ],
                ),
                _buildTextField('Grade / GPA', edu.grade, (v) => edu.grade = v),
              ],
            ),
          );
        }),
        _addButton('Add Education', () {
          setState(() => _resume.education.add(Education()));
        }),
      ],
    );
  }

  // ─── 4. Skills ───────────────────────────────────────────────────────
  Widget _skillsSection() {
    final controller = TextEditingController();
    return StatefulBuilder(builder: (context, setLocalState) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader('Skills', Icons.psychology_rounded),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  decoration: const InputDecoration(hintText: 'Add a skill...'),
                  onSubmitted: (v) {
                    if (v.trim().isNotEmpty) {
                      setState(() => _resume.skills.add(v.trim()));
                      controller.clear();
                    }
                  },
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () {
                  if (controller.text.trim().isNotEmpty) {
                    setState(() => _resume.skills.add(controller.text.trim()));
                    controller.clear();
                  }
                },
                icon: const Icon(Icons.add_circle_rounded),
                color: AppTheme.accent,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _resume.skills.asMap().entries.map((entry) {
              return Chip(
                label: Text(entry.value),
                deleteIcon: const Icon(Icons.close, size: 16),
                onDeleted: () {
                  setState(() => _resume.skills.removeAt(entry.key));
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          _aiButton('Suggest Skills with AI ✨', () async {
            setState(() => _aiLoading = true);
            final context =
                'Summary: ${_resume.professionalSummary}. Experience: ${_resume.workExperience.map((e) => "${e.position} at ${e.company}").join(", ")}';
            final suggestions = await AiService.suggestSkills(context);
            setState(() => _aiLoading = false);
            if (suggestions != null && mounted) {
              _showSkillSuggestions(suggestions);
            } else if (mounted) {
              ScaffoldMessenger.of(this.context).showSnackBar(
                const SnackBar(
                  content: Text('AI unavailable. Add your Gemini API key in Settings.'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          }),
        ],
      );
    });
  }

  void _showSkillSuggestions(List<String> suggestions) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('AI Suggested Skills ✨',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text('Tap to add to your resume',
                style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: suggestions.map((s) {
                final alreadyAdded = _resume.skills.contains(s);
                return ActionChip(
                  label: Text(s),
                  avatar: Icon(
                    alreadyAdded ? Icons.check : Icons.add,
                    size: 16,
                    color: alreadyAdded ? AppTheme.teal : AppTheme.accent,
                  ),
                  onPressed: alreadyAdded
                      ? null
                      : () {
                          setState(() => _resume.skills.add(s));
                          Navigator.pop(ctx);
                          _showSkillSuggestions(suggestions);
                        },
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  // ─── 5. Projects ─────────────────────────────────────────────────────
  Widget _projectsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('Projects', Icons.code_rounded),
        const SizedBox(height: 12),
        ..._resume.projects.asMap().entries.map((entry) {
          final i = entry.key;
          final proj = entry.value;
          return _removableCard(
            index: i,
            onRemove: () => setState(() => _resume.projects.removeAt(i)),
            child: Column(
              children: [
                _buildTextField('Project Name', proj.name, (v) => proj.name = v),
                _buildTextField('Description', proj.description, (v) => proj.description = v, maxLines: 3),
                _buildTextField('Technologies', proj.technologies, (v) => proj.technologies = v),
                _buildTextField('Link (optional)', proj.link, (v) => proj.link = v),
              ],
            ),
          );
        }),
        _addButton('Add Project', () {
          setState(() => _resume.projects.add(Project()));
        }),
      ],
    );
  }

  // ─── 6. Work Experience ──────────────────────────────────────────────
  Widget _experienceSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('Work Experience', Icons.work_rounded),
        const SizedBox(height: 12),
        ..._resume.workExperience.asMap().entries.map((entry) {
          final i = entry.key;
          final exp = entry.value;
          return _removableCard(
            index: i,
            onRemove: () => setState(() => _resume.workExperience.removeAt(i)),
            child: Column(
              children: [
                _buildTextField('Company', exp.company, (v) => exp.company = v),
                _buildTextField('Position', exp.position, (v) => exp.position = v),
                Row(
                  children: [
                    Expanded(child: _buildTextField('Start Date', exp.startDate, (v) => exp.startDate = v)),
                    const SizedBox(width: 12),
                    Expanded(child: _buildTextField('End Date', exp.endDate, (v) => exp.endDate = v)),
                  ],
                ),
                SwitchListTile(
                  title: const Text('Currently working here'),
                  value: exp.isCurrentRole,
                  onChanged: (v) => setState(() => exp.isCurrentRole = v),
                  activeTrackColor: AppTheme.accent,
                  contentPadding: EdgeInsets.zero,
                ),
                _buildTextField('Description', exp.description, (v) => exp.description = v, maxLines: 4),
                _aiButton('Enhance with AI ✨', () async {
                  if (exp.description.isEmpty) return;
                  setState(() => _aiLoading = true);
                  final result = await AiService.enhanceExperience(exp.description);
                  setState(() => _aiLoading = false);
                  if (result != null) {
                    setState(() => exp.description = result);
                  } else if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('AI unavailable. Check Settings.'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                }),
              ],
            ),
          );
        }),
        _addButton('Add Experience', () {
          setState(() => _resume.workExperience.add(WorkExperience()));
        }),
      ],
    );
  }

  // ─── 7. Certifications ──────────────────────────────────────────────
  Widget _certificationsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('Certifications', Icons.workspace_premium_rounded),
        const SizedBox(height: 12),
        ..._resume.certifications.asMap().entries.map((entry) {
          final i = entry.key;
          final cert = entry.value;
          return _removableCard(
            index: i,
            onRemove: () => setState(() => _resume.certifications.removeAt(i)),
            child: Column(
              children: [
                _buildTextField('Certification Name', cert.name, (v) => cert.name = v),
                _buildTextField('Issuer', cert.issuer, (v) => cert.issuer = v),
                _buildTextField('Date', cert.date, (v) => cert.date = v),
                _buildTextField('Link (optional)', cert.link, (v) => cert.link = v),
              ],
            ),
          );
        }),
        _addButton('Add Certification', () {
          setState(() => _resume.certifications.add(Certification()));
        }),
      ],
    );
  }

  // ─── 8. Languages ───────────────────────────────────────────────────
  Widget _languagesSection() {
    final controller = TextEditingController();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('Languages', Icons.language_rounded),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                decoration: const InputDecoration(hintText: 'Add a language...'),
                onSubmitted: (v) {
                  if (v.trim().isNotEmpty) {
                    setState(() => _resume.languages.add(v.trim()));
                    controller.clear();
                  }
                },
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: () {
                if (controller.text.trim().isNotEmpty) {
                  setState(() => _resume.languages.add(controller.text.trim()));
                  controller.clear();
                }
              },
              icon: const Icon(Icons.add_circle_rounded),
              color: AppTheme.accent,
            ),
          ],
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _resume.languages.asMap().entries.map((entry) {
            return Chip(
              label: Text(entry.value),
              deleteIcon: const Icon(Icons.close, size: 16),
              onDeleted: () {
                setState(() => _resume.languages.removeAt(entry.key));
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  // ─── 9. Achievements ────────────────────────────────────────────────
  Widget _achievementsSection() {
    final controller = TextEditingController();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('Achievements', Icons.emoji_events_rounded),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                decoration: const InputDecoration(hintText: 'Add an achievement...'),
                onSubmitted: (v) {
                  if (v.trim().isNotEmpty) {
                    setState(() => _resume.achievements.add(v.trim()));
                    controller.clear();
                  }
                },
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: () {
                if (controller.text.trim().isNotEmpty) {
                  setState(() => _resume.achievements.add(controller.text.trim()));
                  controller.clear();
                }
              },
              icon: const Icon(Icons.add_circle_rounded),
              color: AppTheme.accent,
            ),
          ],
        ),
        const SizedBox(height: 14),
        ...(_resume.achievements.asMap().entries.map((entry) {
          return ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.star_rounded, color: AppTheme.gold, size: 20),
            title: Text(entry.value),
            trailing: IconButton(
              icon: const Icon(Icons.delete_rounded, size: 18),
              color: AppTheme.coral,
              onPressed: () {
                setState(() => _resume.achievements.removeAt(entry.key));
              },
            ),
          );
        })),
      ],
    );
  }

  // ─── 10. Research & Publications (NEW) ───────────────────────────────
  Widget _researchSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('Research & Publications', Icons.science_rounded),
        const SizedBox(height: 8),
        Text(
          'For CVs and academic profiles. Add your papers, publications, and research.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).textTheme.bodySmall?.color?.withAlpha(120),
              ),
        ),
        const SizedBox(height: 12),
        ..._resume.researchPublications.asMap().entries.map((entry) {
          final i = entry.key;
          final pub = entry.value;
          return _removableCard(
            index: i,
            onRemove: () => setState(() => _resume.researchPublications.removeAt(i)),
            child: Column(
              children: [
                _buildTextField('Title', pub.title, (v) => pub.title = v),
                _buildTextField('Journal / Conference', pub.journal, (v) => pub.journal = v),
                _buildTextField('Date', pub.date, (v) => pub.date = v),
                _buildTextField('Co-Authors', pub.coAuthors, (v) => pub.coAuthors = v),
                _buildTextField('Description', pub.description, (v) => pub.description = v, maxLines: 3),
                _buildTextField('Link (optional)', pub.link, (v) => pub.link = v),
              ],
            ),
          );
        }),
        _addButton('Add Publication', () {
          setState(() => _resume.researchPublications.add(ResearchPublication()));
        }),
      ],
    ).animate().fadeIn();
  }

  // ─── 11. References (NEW) ────────────────────────────────────────────
  Widget _referencesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('References', Icons.people_rounded),
        const SizedBox(height: 8),
        Text(
          'Add professional references who can vouch for your work.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).textTheme.bodySmall?.color?.withAlpha(120),
              ),
        ),
        const SizedBox(height: 12),
        ..._resume.references.asMap().entries.map((entry) {
          final i = entry.key;
          final ref = entry.value;
          return _removableCard(
            index: i,
            onRemove: () => setState(() => _resume.references.removeAt(i)),
            child: Column(
              children: [
                _buildTextField('Full Name', ref.name, (v) => ref.name = v, icon: Icons.person_rounded),
                _buildTextField('Position / Title', ref.position, (v) => ref.position = v),
                _buildTextField('Company', ref.company, (v) => ref.company = v),
                _buildTextField('Email', ref.email, (v) => ref.email = v,
                    icon: Icons.email_rounded, keyboardType: TextInputType.emailAddress),
                _buildTextField('Phone', ref.phone, (v) => ref.phone = v,
                    icon: Icons.phone_rounded, keyboardType: TextInputType.phone),
                _buildTextField('Relationship', ref.relationship, (v) => ref.relationship = v),
              ],
            ),
          );
        }),
        _addButton('Add Reference', () {
          setState(() => _resume.references.add(Reference()));
        }),
      ],
    ).animate().fadeIn();
  }

  // ─── Helper Widgets ──────────────────────────────────────────────────
  Widget _sectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.accent.withAlpha(20),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppTheme.accent, size: 22),
        ),
        const SizedBox(width: 12),
        Text(title, style: Theme.of(context).textTheme.headlineMedium),
      ],
    ).animate().fadeIn(duration: 300.ms);
  }

  Widget _buildTextField(
    String label,
    String initialValue,
    Function(String) onChanged, {
    IconData? icon,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        initialValue: initialValue,
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: icon != null ? Icon(icon, size: 20) : null,
        ),
        onChanged: onChanged,
      ),
    );
  }

  Widget _removableCard({
    required int index,
    required VoidCallback onRemove,
    required Widget child,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Theme.of(context).dividerTheme.color ?? Colors.grey,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('#${index + 1}',
                  style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.accent.withAlpha(180))),
              IconButton(
                icon: const Icon(Icons.delete_rounded, size: 20),
                color: AppTheme.coral,
                onPressed: onRemove,
              ),
            ],
          ),
          child,
        ],
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.05);
  }

  Widget _addButton(String label, VoidCallback onTap) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: const Icon(Icons.add_rounded),
      label: Text(label),
    );
  }

  Widget _aiButton(String label, VoidCallback onPressed) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: OutlinedButton.icon(
        onPressed: _aiLoading ? null : onPressed,
        icon: const Icon(Icons.auto_awesome_rounded, size: 18),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppTheme.gold,
          side: BorderSide(color: AppTheme.gold.withAlpha(120)),
        ),
      ),
    );
  }
}
