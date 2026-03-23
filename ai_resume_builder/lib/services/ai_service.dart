import 'dart:convert';
import 'package:http/http.dart' as http;
import 'storage_service.dart';

class AiService {
  static const _baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent';

  static Future<String?> _callGemini(String prompt) async {
    final storedKey = await StorageService.getApiKey();
    // Default API key fallback (as specified in your limit.js logic)
    const defaultApiKey = 'YOUR_DEFAULT_API_KEY_HERE';
    
    final apiKeyToUse = (storedKey != null && storedKey.isNotEmpty) 
        ? storedKey 
        : defaultApiKey;

    if (apiKeyToUse == 'YOUR_DEFAULT_API_KEY_HERE') {
      // NOTE: For safety during development, if it's the placeholder, we still abort
      // unless you replace it with an actual working default key.
      // return null; 
    }

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl?key=$apiKeyToUse'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': prompt}
              ]
            }
          ]
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['candidates']?[0]?['content']?['parts']?[0]?['text'];
      }
    } catch (e) {
      // Silently fail – AI is optional
    }
    return null;
  }

  // ─── Core AI Features ──────────────────────────────────────────────

  static Future<String?> generateSummary(String input) async {
    return _callGemini(
      'You are a professional resume writer. Generate a compelling professional summary based on the following input. Keep it concise (2-3 sentences), impactful, and in third person. Only return the summary text, nothing else.\n\nInput: $input',
    );
  }

  static Future<String?> enhanceExperience(String description) async {
    return _callGemini(
      'You are a professional resume writer. Enhance and improve the following work experience description to be more impactful and professional. Use action verbs and quantify results where possible. Only return the improved description, nothing else.\n\nOriginal: $description',
    );
  }

  static Future<List<String>?> suggestSkills(String context) async {
    final text = await _callGemini(
      'Based on the following resume context, suggest 10 relevant professional skills. Return only a JSON array of strings, nothing else. Example: ["Skill 1", "Skill 2"]\n\nContext: $context',
    );
    if (text == null) return null;
    try {
      final match = RegExp(r'\[.*\]', dotAll: true).firstMatch(text);
      if (match != null) {
        final list = jsonDecode(match.group(0)!) as List;
        return list.cast<String>();
      }
    } catch (_) {}
    return null;
  }

  static Future<int?> scoreResume(String resumeJson) async {
    final text = await _callGemini(
      'You are an ATS expert. Score this resume data on a scale of 0-100 based on completeness, keyword optimization, and professional quality. Return ONLY a single integer number, nothing else.\n\nResume Data: $resumeJson',
    );
    if (text == null) return null;
    final match = RegExp(r'\d+').firstMatch(text.trim());
    return match != null ? int.tryParse(match.group(0)!) : null;
  }

  static Future<String?> correctGrammar(String text) async {
    return _callGemini(
      'Correct the grammar, spelling, and punctuation in the following text. Maintain the original meaning. Return only the corrected text, nothing else.\n\nText: $text',
    );
  }

  // ─── Advanced AI Features ──────────────────────────────────────────

  static Future<String?> generateCoverLetter(
      String resumeJson, String jobDescription) async {
    return _callGemini(
      'You are a professional career coach. Write a compelling cover letter based on the candidate\'s resume and the job description. The letter should be formal, engaging, and highlight relevant qualifications. Return only the cover letter text.\n\nResume: $resumeJson\n\nJob Description: $jobDescription',
    );
  }

  static Future<List<String>?> generateInterviewQuestions(
      String resumeJson) async {
    final text = await _callGemini(
      'Based on this resume, generate 10 likely interview questions the candidate might face. Include a mix of technical, behavioral, and role-specific questions. Return as a JSON array of strings.\n\nResume: $resumeJson',
    );
    if (text == null) return null;
    try {
      final match = RegExp(r'\[.*\]', dotAll: true).firstMatch(text);
      if (match != null) {
        final list = jsonDecode(match.group(0)!) as List;
        return list.cast<String>();
      }
    } catch (_) {}
    return null;
  }

  static Future<Map<String, dynamic>?> analyzeKeywordDensity(
      String resumeText, String jobDescription) async {
    final text = await _callGemini(
      'Analyze keyword density between this resume and job description. Return a JSON object with: "matchPercentage" (int 0-100), "matchedKeywords" (array of strings), "missingKeywords" (array of strings). Return only valid JSON.\n\nResume: $resumeText\n\nJob Description: $jobDescription',
    );
    if (text == null) return null;
    try {
      final match = RegExp(r'\{.*\}', dotAll: true).firstMatch(text);
      if (match != null) {
        return jsonDecode(match.group(0)!) as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }

  static Future<Map<String, dynamic>?> analyzeSkillGap(
      List<String> skills, String jobDescription) async {
    final text = await _callGemini(
      'Compare these skills against the job description. Return a JSON object with: "matchedSkills" (array), "missingSkills" (array), "recommendedSkills" (array of 5 skills to learn), "matchScore" (int 0-100). Return only valid JSON.\n\nSkills: ${skills.join(", ")}\n\nJob Description: $jobDescription',
    );
    if (text == null) return null;
    try {
      final match = RegExp(r'\{.*\}', dotAll: true).firstMatch(text);
      if (match != null) {
        return jsonDecode(match.group(0)!) as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }

  static Future<List<String>?> getCareerRecommendations(
      String resumeJson) async {
    final text = await _callGemini(
      'Based on this resume, suggest 5 career paths and roles this candidate should explore. Return as a JSON array of strings. Each item should be a short role/career description.\n\nResume: $resumeJson',
    );
    if (text == null) return null;
    try {
      final match = RegExp(r'\[.*\]', dotAll: true).firstMatch(text);
      if (match != null) {
        final list = jsonDecode(match.group(0)!) as List;
        return list.cast<String>();
      }
    } catch (_) {}
    return null;
  }

  static Future<Map<String, dynamic>?> matchJobDescription(
      String resumeJson, String jobDescription) async {
    final text = await _callGemini(
      'Analyze how well this resume matches the job description. Return a JSON object with: "overallScore" (int 0-100), "strengths" (array of 3 strings), "weaknesses" (array of 3 strings), "suggestions" (array of 3 actionable improvements). Return only valid JSON.\n\nResume: $resumeJson\n\nJob Description: $jobDescription',
    );
    if (text == null) return null;
    try {
      final match = RegExp(r'\{.*\}', dotAll: true).firstMatch(text);
      if (match != null) {
        return jsonDecode(match.group(0)!) as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }

  static Future<Map<String, dynamic>?> detailedScoreResume(
      String resumeJson) async {
    final text = await _callGemini(
      'Score this resume on 6 criteria, each 0-100. Return a JSON object with: "overall" (int), "formatting" (int), "keywords" (int), "skillsMatch" (int), "experienceQuality" (int), "grammar" (int), "atsCompatibility" (int), "suggestions" (array of 3 improvement tips). Return only valid JSON.\n\nResume: $resumeJson',
    );
    if (text == null) return null;
    try {
      final match = RegExp(r'\{.*\}', dotAll: true).firstMatch(text);
      if (match != null) {
        return jsonDecode(match.group(0)!) as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }

  // ─── Chatbot ───────────────────────────────────────────────────────

  static Future<String?> chat(String message, {String? resumeContext}) async {
    final contextPart = resumeContext != null
        ? '\n\nThe user is working on this resume:\n$resumeContext'
        : '';
    return _callGemini(
      'You are a helpful AI assistant specializing in career guidance, resume building, and interview preparation. Be friendly, concise, and actionable. $contextPart\n\nUser: $message',
    );
  }
}
