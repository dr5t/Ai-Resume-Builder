import 'dart:convert';

// ─── Document Type ────────────────────────────────────────────────────
enum DocumentType { resume, cv }

extension DocumentTypeExt on DocumentType {
  String get displayName {
    switch (this) {
      case DocumentType.resume:
        return 'Resume';
      case DocumentType.cv:
        return 'CV';
    }
  }
}

// ─── Category ─────────────────────────────────────────────────────────
enum ResumeCategory { sales, education, it, software, marketing, general }

extension ResumeCategoryExt on ResumeCategory {
  String get displayName {
    switch (this) {
      case ResumeCategory.sales:
        return 'Sales';
      case ResumeCategory.education:
        return 'Education';
      case ResumeCategory.it:
        return 'IT';
      case ResumeCategory.software:
        return 'Software';
      case ResumeCategory.marketing:
        return 'Marketing';
      case ResumeCategory.general:
        return 'General';
    }
  }

  String get icon {
    switch (this) {
      case ResumeCategory.sales:
        return '💼';
      case ResumeCategory.education:
        return '📚';
      case ResumeCategory.it:
        return '🖥️';
      case ResumeCategory.software:
        return '💻';
      case ResumeCategory.marketing:
        return '📈';
      case ResumeCategory.general:
        return '📄';
    }
  }
}

// ─── Personal Info ────────────────────────────────────────────────────
class PersonalInfo {
  String fullName;
  String email;
  String phone;
  String address;
  String linkedIn;
  String website;
  String? photoBase64;

  PersonalInfo({
    this.fullName = '',
    this.email = '',
    this.phone = '',
    this.address = '',
    this.linkedIn = '',
    this.website = '',
    this.photoBase64,
  });

  Map<String, dynamic> toJson() => {
    'fullName': fullName,
    'email': email,
    'phone': phone,
    'address': address,
    'linkedIn': linkedIn,
    'website': website,
    'photoBase64': photoBase64,
  };

  factory PersonalInfo.fromJson(Map<String, dynamic> json) => PersonalInfo(
    fullName: json['fullName'] ?? '',
    email: json['email'] ?? '',
    phone: json['phone'] ?? '',
    address: json['address'] ?? '',
    linkedIn: json['linkedIn'] ?? '',
    website: json['website'] ?? '',
    photoBase64: json['photoBase64'],
  );
}

// ─── Education ────────────────────────────────────────────────────────
class Education {
  String institution;
  String degree;
  String field;
  String startDate;
  String endDate;
  String grade;

  Education({
    this.institution = '',
    this.degree = '',
    this.field = '',
    this.startDate = '',
    this.endDate = '',
    this.grade = '',
  });

  Map<String, dynamic> toJson() => {
    'institution': institution,
    'degree': degree,
    'field': field,
    'startDate': startDate,
    'endDate': endDate,
    'grade': grade,
  };

  factory Education.fromJson(Map<String, dynamic> json) => Education(
    institution: json['institution'] ?? '',
    degree: json['degree'] ?? '',
    field: json['field'] ?? '',
    startDate: json['startDate'] ?? '',
    endDate: json['endDate'] ?? '',
    grade: json['grade'] ?? '',
  );
}

// ─── Work Experience ──────────────────────────────────────────────────
class WorkExperience {
  String company;
  String position;
  String startDate;
  String endDate;
  String description;
  bool isCurrentRole;

  WorkExperience({
    this.company = '',
    this.position = '',
    this.startDate = '',
    this.endDate = '',
    this.description = '',
    this.isCurrentRole = false,
  });

  Map<String, dynamic> toJson() => {
    'company': company,
    'position': position,
    'startDate': startDate,
    'endDate': endDate,
    'description': description,
    'isCurrentRole': isCurrentRole,
  };

  factory WorkExperience.fromJson(Map<String, dynamic> json) => WorkExperience(
    company: json['company'] ?? '',
    position: json['position'] ?? '',
    startDate: json['startDate'] ?? '',
    endDate: json['endDate'] ?? '',
    description: json['description'] ?? '',
    isCurrentRole: json['isCurrentRole'] ?? false,
  );
}

// ─── Project ──────────────────────────────────────────────────────────
class Project {
  String name;
  String description;
  String technologies;
  String link;

  Project({
    this.name = '',
    this.description = '',
    this.technologies = '',
    this.link = '',
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'description': description,
    'technologies': technologies,
    'link': link,
  };

  factory Project.fromJson(Map<String, dynamic> json) => Project(
    name: json['name'] ?? '',
    description: json['description'] ?? '',
    technologies: json['technologies'] ?? '',
    link: json['link'] ?? '',
  );
}

// ─── Certification ────────────────────────────────────────────────────
class Certification {
  String name;
  String issuer;
  String date;
  String link;

  Certification({
    this.name = '',
    this.issuer = '',
    this.date = '',
    this.link = '',
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'issuer': issuer,
    'date': date,
    'link': link,
  };

  factory Certification.fromJson(Map<String, dynamic> json) => Certification(
    name: json['name'] ?? '',
    issuer: json['issuer'] ?? '',
    date: json['date'] ?? '',
    link: json['link'] ?? '',
  );
}

// ─── Research Publication (NEW) ───────────────────────────────────────
class ResearchPublication {
  String title;
  String journal;
  String date;
  String link;
  String coAuthors;
  String description;

  ResearchPublication({
    this.title = '',
    this.journal = '',
    this.date = '',
    this.link = '',
    this.coAuthors = '',
    this.description = '',
  });

  Map<String, dynamic> toJson() => {
    'title': title,
    'journal': journal,
    'date': date,
    'link': link,
    'coAuthors': coAuthors,
    'description': description,
  };

  factory ResearchPublication.fromJson(Map<String, dynamic> json) =>
      ResearchPublication(
        title: json['title'] ?? '',
        journal: json['journal'] ?? '',
        date: json['date'] ?? '',
        link: json['link'] ?? '',
        coAuthors: json['coAuthors'] ?? '',
        description: json['description'] ?? '',
      );
}

// ─── Reference (NEW) ─────────────────────────────────────────────────
class Reference {
  String name;
  String position;
  String company;
  String email;
  String phone;
  String relationship;

  Reference({
    this.name = '',
    this.position = '',
    this.company = '',
    this.email = '',
    this.phone = '',
    this.relationship = '',
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'position': position,
    'company': company,
    'email': email,
    'phone': phone,
    'relationship': relationship,
  };

  factory Reference.fromJson(Map<String, dynamic> json) => Reference(
    name: json['name'] ?? '',
    position: json['position'] ?? '',
    company: json['company'] ?? '',
    email: json['email'] ?? '',
    phone: json['phone'] ?? '',
    relationship: json['relationship'] ?? '',
  );
}

// ─── Version Snapshot ─────────────────────────────────────────────────
class VersionSnapshot {
  String id;
  DateTime timestamp;
  String label;
  String jsonData;

  VersionSnapshot({
    required this.id,
    required this.timestamp,
    this.label = '',
    required this.jsonData,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'timestamp': timestamp.toIso8601String(),
    'label': label,
    'jsonData': jsonData,
  };

  factory VersionSnapshot.fromJson(Map<String, dynamic> json) =>
      VersionSnapshot(
        id: json['id'] ?? '',
        timestamp: DateTime.parse(json['timestamp']),
        label: json['label'] ?? '',
        jsonData: json['jsonData'] ?? '{}',
      );
}

// ─── Template Type ────────────────────────────────────────────────────
enum ResumeTemplateType {
  modern,
  minimal,
  professional,
  creative,
  atsFriendly,
}

extension ResumeTemplateTypeExt on ResumeTemplateType {
  String get displayName {
    switch (this) {
      case ResumeTemplateType.modern:
        return 'Modern';
      case ResumeTemplateType.minimal:
        return 'Minimal';
      case ResumeTemplateType.professional:
        return 'Professional';
      case ResumeTemplateType.creative:
        return 'Creative';
      case ResumeTemplateType.atsFriendly:
        return 'ATS Friendly';
    }
  }

  String get description {
    switch (this) {
      case ResumeTemplateType.modern:
        return 'Clean layout with accent colors and modern typography';
      case ResumeTemplateType.minimal:
        return 'Simple, elegant design focused on content';
      case ResumeTemplateType.professional:
        return 'Traditional format with structured sections';
      case ResumeTemplateType.creative:
        return 'Bold design with creative color palette';
      case ResumeTemplateType.atsFriendly:
        return 'Optimized for Applicant Tracking Systems';
    }
  }
}

// ─── Main Resume/CV Data ──────────────────────────────────────────────
class ResumeData {
  String id;
  String title;
  DocumentType documentType;
  ResumeCategory category;
  PersonalInfo personalInfo;
  String professionalSummary;
  List<Education> education;
  List<String> skills;
  List<Project> projects;
  List<WorkExperience> workExperience;
  List<Certification> certifications;
  List<String> languages;
  List<String> achievements;
  List<ResearchPublication> researchPublications;
  List<Reference> references;
  ResumeTemplateType templateType;
  List<VersionSnapshot> versionHistory;
  bool isPublic;
  int downloadCount;
  int? lastScore;
  DateTime createdAt;
  DateTime updatedAt;

  ResumeData({
    required this.id,
    this.title = 'Untitled Resume',
    this.documentType = DocumentType.resume,
    this.category = ResumeCategory.general,
    PersonalInfo? personalInfo,
    this.professionalSummary = '',
    List<Education>? education,
    List<String>? skills,
    List<Project>? projects,
    List<WorkExperience>? workExperience,
    List<Certification>? certifications,
    List<String>? languages,
    List<String>? achievements,
    List<ResearchPublication>? researchPublications,
    List<Reference>? references,
    this.templateType = ResumeTemplateType.modern,
    List<VersionSnapshot>? versionHistory,
    this.isPublic = false,
    this.downloadCount = 0,
    this.lastScore,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : personalInfo = personalInfo ?? PersonalInfo(),
        education = education ?? [],
        skills = skills ?? [],
        projects = projects ?? [],
        workExperience = workExperience ?? [],
        certifications = certifications ?? [],
        languages = languages ?? [],
        achievements = achievements ?? [],
        researchPublications = researchPublications ?? [],
        references = references ?? [],
        versionHistory = versionHistory ?? [],
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'documentType': documentType.index,
    'category': category.index,
    'personalInfo': personalInfo.toJson(),
    'professionalSummary': professionalSummary,
    'education': education.map((e) => e.toJson()).toList(),
    'skills': skills,
    'projects': projects.map((e) => e.toJson()).toList(),
    'workExperience': workExperience.map((e) => e.toJson()).toList(),
    'certifications': certifications.map((e) => e.toJson()).toList(),
    'languages': languages,
    'achievements': achievements,
    'researchPublications':
        researchPublications.map((e) => e.toJson()).toList(),
    'references': references.map((e) => e.toJson()).toList(),
    'templateType': templateType.index,
    'versionHistory': versionHistory.map((e) => e.toJson()).toList(),
    'isPublic': isPublic,
    'downloadCount': downloadCount,
    'lastScore': lastScore,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory ResumeData.fromJson(Map<String, dynamic> json) => ResumeData(
    id: json['id'] ?? '',
    title: json['title'] ?? 'Untitled Resume',
    documentType: DocumentType.values[json['documentType'] ?? 0],
    category: ResumeCategory.values[json['category'] ?? 5],
    personalInfo: PersonalInfo.fromJson(json['personalInfo'] ?? {}),
    professionalSummary: json['professionalSummary'] ?? '',
    education: (json['education'] as List?)
            ?.map((e) => Education.fromJson(e))
            .toList() ??
        [],
    skills: (json['skills'] as List?)?.cast<String>() ?? [],
    projects: (json['projects'] as List?)
            ?.map((e) => Project.fromJson(e))
            .toList() ??
        [],
    workExperience: (json['workExperience'] as List?)
            ?.map((e) => WorkExperience.fromJson(e))
            .toList() ??
        [],
    certifications: (json['certifications'] as List?)
            ?.map((e) => Certification.fromJson(e))
            .toList() ??
        [],
    languages: (json['languages'] as List?)?.cast<String>() ?? [],
    achievements: (json['achievements'] as List?)?.cast<String>() ?? [],
    researchPublications: (json['researchPublications'] as List?)
            ?.map((e) => ResearchPublication.fromJson(e))
            .toList() ??
        [],
    references: (json['references'] as List?)
            ?.map((e) => Reference.fromJson(e))
            .toList() ??
        [],
    templateType: ResumeTemplateType.values[json['templateType'] ?? 0],
    versionHistory: (json['versionHistory'] as List?)
            ?.map((e) => VersionSnapshot.fromJson(e))
            .toList() ??
        [],
    isPublic: json['isPublic'] ?? false,
    downloadCount: json['downloadCount'] ?? 0,
    lastScore: json['lastScore'],
    createdAt: json['createdAt'] != null
        ? DateTime.parse(json['createdAt'])
        : DateTime.now(),
    updatedAt: json['updatedAt'] != null
        ? DateTime.parse(json['updatedAt'])
        : DateTime.now(),
  );

  String toJsonString() => jsonEncode(toJson());

  factory ResumeData.fromJsonString(String jsonString) =>
      ResumeData.fromJson(jsonDecode(jsonString));
}
