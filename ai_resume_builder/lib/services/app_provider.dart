import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/resume_model.dart';
import '../services/storage_service.dart';

enum UserRole { user, admin, superAdmin }

class MockUser {
  final String id;
  final String username;
  UserRole role;

  MockUser(this.id, this.username, this.role);
}

class AppProvider extends ChangeNotifier {
  // Auth state
  bool _isLoggedIn = false;
  UserRole _currentUserRole = UserRole.user;
  MockUser? _currentUser;

  bool get isLoggedIn => _isLoggedIn;
  UserRole get currentUserRole => _currentUserRole;
  MockUser? get currentUser => _currentUser;

  // Mock DB for dashboard management
  final List<MockUser> _registeredUsers = [
    MockUser('1', 'superadmin', UserRole.superAdmin),
    MockUser('2', 'admin', UserRole.admin),
    MockUser('3', 'user', UserRole.user),
    MockUser('4', 'testuser', UserRole.user),
  ];

  List<MockUser> get allUsers => _registeredUsers;

  List<ResumeData> _resumes = [];
  ResumeData? _currentResume;
  bool _isDarkMode = false;
  bool _isLoading = true;
  int _currentFormStep = 0;
  int _currentNavIndex = 0;

  List<ResumeData> get resumes => _resumes;
  ResumeData? get currentResume => _currentResume;
  bool get isDarkMode => _isDarkMode;
  bool get isLoading => _isLoading;
  int get currentFormStep => _currentFormStep;
  int get currentNavIndex => _currentNavIndex;

  // Analytics getters
  int get totalDocuments => _resumes.length;
  int get totalResumes =>
      _resumes.where((r) => r.documentType == DocumentType.resume).length;
  int get totalCVs =>
      _resumes.where((r) => r.documentType == DocumentType.cv).length;
  int get totalDownloads =>
      _resumes.fold(0, (sum, r) => sum + r.downloadCount);
  double get averageScore {
    final scored = _resumes.where((r) => r.lastScore != null).toList();
    if (scored.isEmpty) return 0;
    return scored.fold(0, (sum, r) => sum + r.lastScore!) / scored.length;
  }

  Map<ResumeCategory, int> get categoryBreakdown {
    final map = <ResumeCategory, int>{};
    for (final r in _resumes) {
      map[r.category] = (map[r.category] ?? 0) + 1;
    }
    return map;
  }

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    _resumes = await StorageService.loadResumes();
    _isDarkMode = await StorageService.isDarkMode();

    _isLoading = false;
    notifyListeners();
  }

  void setNavIndex(int index) {
    _currentNavIndex = index;
    notifyListeners();
  }

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    StorageService.setDarkMode(_isDarkMode);
    notifyListeners();
  }

  // ─── Authentication ──────────────────────────────────────────────────
  Future<bool> login(String username, String password) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1)); // Simulate network

    try {
      final user = _registeredUsers.firstWhere(
        (u) => u.username.toLowerCase() == username.toLowerCase(),
      );
      _currentUser = user;
      _currentUserRole = user.role;
      _isLoggedIn = true;
    } catch (_) {
      // Create new user fallback for easy testing
      final newUser = MockUser(const Uuid().v4(), username, UserRole.user);
      _registeredUsers.add(newUser);
      _currentUser = newUser;
      _currentUserRole = UserRole.user;
      _isLoggedIn = true;
    }

    _isLoading = false;
    notifyListeners();
    return true;
  }

  void logout() {
    _isLoggedIn = false;
    _currentUser = null;
    _currentUserRole = UserRole.user;
    _currentNavIndex = 0;
    notifyListeners();
  }

  void updateUserRole(String userId, UserRole newRole) {
    if (_currentUserRole == UserRole.superAdmin) {
      final idx = _registeredUsers.indexWhere((u) => u.id == userId);
      if (idx != -1) {
        _registeredUsers[idx].role = newRole;
        notifyListeners();
      }
    }
  }

  // ─── Document Management ──────────────────────────────────────────

  void createNewResume({DocumentType type = DocumentType.resume}) {
    _currentResume = ResumeData(
      id: const Uuid().v4(),
      documentType: type,
      title: type == DocumentType.cv ? 'Untitled CV' : 'Untitled Resume',
    );
    _currentFormStep = 0;
    notifyListeners();
  }

  void setCurrentResume(ResumeData resume) {
    _currentResume = ResumeData.fromJson(resume.toJson()); // Deep copy
    _currentFormStep = 0;
    notifyListeners();
  }

  void setFormStep(int step) {
    _currentFormStep = step;
    notifyListeners();
  }

  void updateCurrentResume(ResumeData updated) {
    _currentResume = updated;
    _currentResume!.updatedAt = DateTime.now();
    notifyListeners();
  }

  void setTemplate(ResumeTemplateType type) {
    if (_currentResume != null) {
      _currentResume!.templateType = type;
      _currentResume!.updatedAt = DateTime.now();
      notifyListeners();
    }
  }

  // ─── Version Control ──────────────────────────────────────────────
  void createVersionSnapshot({String label = ''}) {
    if (_currentResume != null) {
      final snapshot = VersionSnapshot(
        id: const Uuid().v4(),
        timestamp: DateTime.now(),
        label: label.isEmpty
            ? 'v${_currentResume!.versionHistory.length + 1}'
            : label,
        jsonData: _currentResume!.toJsonString(),
      );
      _currentResume!.versionHistory.add(snapshot);
      notifyListeners();
    }
  }

  void restoreVersion(VersionSnapshot snapshot) {
    if (_currentResume != null) {
      final restored = ResumeData.fromJsonString(snapshot.jsonData);
      restored.id = _currentResume!.id; // Keep same ID
      restored.versionHistory = _currentResume!.versionHistory; // Keep history
      _currentResume = restored;
      _currentResume!.updatedAt = DateTime.now();
      notifyListeners();
    }
  }

  void incrementDownloadCount() {
    if (_currentResume != null) {
      _currentResume!.downloadCount++;
      notifyListeners();
    }
  }

  void setScore(int score) {
    if (_currentResume != null) {
      _currentResume!.lastScore = score;
      notifyListeners();
    }
  }

  Future<void> saveCurrentResume() async {
    if (_currentResume != null) {
      _currentResume!.updatedAt = DateTime.now();
      // Set title from name if untitled
      final isUntitled = _currentResume!.title == 'Untitled Resume' ||
          _currentResume!.title == 'Untitled CV';
      if (isUntitled &&
          _currentResume!.personalInfo.fullName.isNotEmpty) {
        final suffix = _currentResume!.documentType == DocumentType.cv
            ? 'CV'
            : 'Resume';
        _currentResume!.title =
            '${_currentResume!.personalInfo.fullName}\'s $suffix';
      }
      await StorageService.saveResume(_currentResume!);
      _resumes = await StorageService.loadResumes();
      notifyListeners();
    }
  }

  Future<void> deleteResume(String id) async {
    await StorageService.deleteResume(id);
    _resumes = await StorageService.loadResumes();
    if (_currentResume?.id == id) {
      _currentResume = null;
    }
    notifyListeners();
  }

  Future<void> duplicateResume(ResumeData resume) async {
    final copy = ResumeData.fromJson(resume.toJson());
    copy.id = const Uuid().v4();
    copy.title = '${resume.title} (Copy)';
    copy.createdAt = DateTime.now();
    copy.updatedAt = DateTime.now();
    copy.versionHistory = [];
    copy.downloadCount = 0;
    await StorageService.saveResume(copy);
    _resumes = await StorageService.loadResumes();
    notifyListeners();
  }
}
