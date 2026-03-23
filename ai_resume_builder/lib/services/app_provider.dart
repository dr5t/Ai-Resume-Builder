import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/resume_model.dart';
import '../services/storage_service.dart';

enum UserRole { user, admin, superAdmin }

class UserModel {
  final String id;
  final String email;
  UserRole role;

  UserModel(this.id, this.email, this.role);
}

class AppProvider extends ChangeNotifier {
  // Auth state
  User? _firebaseUser;
  UserModel? _currentUser;
  List<UserModel> _allUsers = [];

  bool get isLoggedIn => _firebaseUser != null;
  UserRole get currentUserRole => _currentUser?.role ?? UserRole.user;
  UserModel? get currentUser => _currentUser;
  List<UserModel> get allUsers => _allUsers;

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
      _resumes.fold(0, (total, r) => total + r.downloadCount);
  double get averageScore {
    final scored = _resumes.where((r) => r.lastScore != null).toList();
    if (scored.isEmpty) return 0;
    return scored.fold(0, (total, r) => total + r.lastScore!) / scored.length;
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

    FirebaseAuth.instance.authStateChanges().listen((User? user) async {
      _firebaseUser = user;
      if (user != null) {
        await _fetchUserRole(user.uid, user.email ?? '');
      } else {
        _currentUser = null;
        _allUsers = [];
      }
      notifyListeners();
    });

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _fetchUserRole(String uid, String email) async {
    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
      if (doc.exists) {
        final roleStr = doc.data()?['role'] ?? 'user';
        final role = roleStr == 'superAdmin' 
            ? UserRole.superAdmin 
            : (roleStr == 'admin' ? UserRole.admin : UserRole.user);
        _currentUser = UserModel(uid, email, role);
      } else {
        _currentUser = UserModel(uid, email, UserRole.user);
        await FirebaseFirestore.instance.collection('users').doc(uid).set({
          'email': email,
          'role': 'user',
        });
      }
      
      if (_currentUser!.role != UserRole.user) {
        _fetchAllUsers();
      }
    } catch (e) {
      debugPrint("Error fetching role: $e");
    }
  }

  Future<void> _fetchAllUsers() async {
    try {
      final snap = await FirebaseFirestore.instance.collection('users').get();
      _allUsers = snap.docs.map((doc) {
        final data = doc.data();
        final roleStr = data['role'] ?? 'user';
        final role = roleStr == 'superAdmin' 
            ? UserRole.superAdmin 
            : (roleStr == 'admin' ? UserRole.admin : UserRole.user);
        return UserModel(doc.id, data['email'] ?? '', role);
      }).toList();
      notifyListeners();
    } catch (_) {}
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
  Future<String?> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      _isLoading = false;
      notifyListeners();
      return null;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      notifyListeners();
      return e.message;
    }
  }

  Future<String?> signup(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (cred.user != null) {
        final assignedRole = email == 'superadmin@airesume.com' ? 'superAdmin' : 'user';
        await FirebaseFirestore.instance.collection('users').doc(cred.user!.uid).set({
          'email': email,
          'role': assignedRole,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      _isLoading = false;
      notifyListeners();
      return null;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      notifyListeners();
      return e.message;
    }
  }

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
    _currentNavIndex = 0;
    notifyListeners();
  }

  Future<void> updateUserRole(String userId, UserRole newRole) async {
    if (currentUserRole == UserRole.superAdmin) {
      try {
        final roleStr = newRole == UserRole.superAdmin 
            ? 'superAdmin' 
            : (newRole == UserRole.admin ? 'admin' : 'user');
        await FirebaseFirestore.instance.collection('users').doc(userId).update({
          'role': roleStr,
        });
        await _fetchAllUsers();
      } catch (_) {}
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
