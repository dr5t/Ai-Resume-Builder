import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/resume_model.dart';

class StorageService {
  static const String _resumesKey = 'saved_resumes';
  static const String _apiKeyKey = 'gemini_api_key';
  static const String _themeKey = 'is_dark_mode';

  static Future<List<ResumeData>> loadResumes() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_resumesKey);
    if (jsonString == null) return [];

    final List<dynamic> jsonList = jsonDecode(jsonString);
    return jsonList.map((e) => ResumeData.fromJson(e)).toList();
  }

  static Future<void> saveResumes(List<ResumeData> resumes) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(resumes.map((e) => e.toJson()).toList());
    await prefs.setString(_resumesKey, jsonString);
  }

  static Future<void> saveResume(ResumeData resume) async {
    final resumes = await loadResumes();
    final index = resumes.indexWhere((r) => r.id == resume.id);
    if (index >= 0) {
      resumes[index] = resume;
    } else {
      resumes.add(resume);
    }
    await saveResumes(resumes);
  }

  static Future<void> deleteResume(String id) async {
    final resumes = await loadResumes();
    resumes.removeWhere((r) => r.id == id);
    await saveResumes(resumes);
  }

  static Future<String?> getApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_apiKeyKey);
  }

  static Future<void> setApiKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_apiKeyKey, key);
  }

  static Future<bool> isDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_themeKey) ?? false;
  }

  static Future<void> setDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeKey, value);
  }
}
