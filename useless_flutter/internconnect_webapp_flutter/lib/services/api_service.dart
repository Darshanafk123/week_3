// lib/services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Candidate base URLs tried in order. For web, Uri.base.host is attempted first.
  static List<String> get _candidates {
    final List<String> list = [];
    try {
      // In web builds, Uri.base provides the page origin/host
      final host = Uri.base.host;
      final scheme = Uri.base.scheme.isNotEmpty ? Uri.base.scheme : 'http';
      if (host.isNotEmpty && host != 'null') {
        list.add('$scheme://$host:5000'); // common local backend port
      }
    } catch (_) {}
    // Common local addresses
    list.add('http://localhost:5000');
    list.add('http://127.0.0.1:5000');
    // Android emulator localhost mapping
    list.add('http://10.0.2.2:5000');
    // Final fallback (original)
    list.add('http://127.0.0.1:5000');
    // Remove duplicates while preserving order
    final seen = <String>{};
    return list.where((e) => seen.add(e)).toList();
  }

  // Try POST to path on each candidate until one returns valid JSON
  static Future<http.Response> _tryPost(String path, Map<String, dynamic> body) async {
    for (final base in _candidates) {
      final url = Uri.parse('$base$path');
      try {
        final res = await http.post(url,
            headers: {"Content-Type": "application/json"},
            body: jsonEncode(body)).timeout(const Duration(seconds: 5));
        // Treat any valid JSON response as success (status code may still be 4xx/5xx)
        // but we return the response so caller can handle status code / body
        return res;
      } catch (_) {
        // try next candidate
        continue;
      }
    }
    // If none worked, throw to caller
    throw Exception('All backend candidates failed: ${_candidates.join(', ')}');
  }

  static Future<http.Response> _tryGet(String path) async {
    for (final base in _candidates) {
      final url = Uri.parse('$base$path');
      try {
        final res = await http.get(url).timeout(const Duration(seconds: 5));
        return res;
      } catch (_) {
        continue;
      }
    }
    throw Exception('All backend candidates failed: ${_candidates.join(', ')}');
  }

  static Future<Map<String, dynamic>> _decodeResponse(http.Response res) async {
    try {
      final body = jsonDecode(res.body);
      if (body is Map<String, dynamic>) return body;
      // if server returned a bare list, wrap it
      if (body is List) return {"success": true, "count": body.length, "results": body};
      return {"success": false, "message": "Invalid server response"};
    } catch (e) {
      return {"success": false, "message": "Invalid JSON response: $e"};
    }
  }

  // LOGIN -> returns Map { "success": bool, "message": "...", "user": {...} }
  static Future<Map<String, dynamic>> loginUser(String email, String password) async {
    try {
      final res = await _tryPost('/login', {"email": email, "password": password});
      return await _decodeResponse(res);
    } catch (e) {
      return {"success": false, "message": "Network error: $e"};
    }
  }

  // REGISTER -> returns Map { "success": bool, "message": "..." }
  static Future<Map<String, dynamic>> registerUser(String username, String email, String phone, String password) async {
    try {
      final res = await _tryPost('/register', {"username": username, "email": email, "phone": phone, "password": password});
      return await _decodeResponse(res);
    } catch (e) {
      return {"success": false, "message": "Network error: $e"};
    }
  }

  // GET ALL INTERNSHIPS -> returns Map { "success": true, "count": N, "results": [...] }
  static Future<Map<String, dynamic>> getAllInternships() async {
    try {
      final res = await _tryGet('/internships');
      return await _decodeResponse(res);
    } catch (e) {
      return {"success": false, "message": "Network error: $e"};
    }
  }

  // SEARCH -> accepts filters, returns Map { success, count, results }
  static Future<Map<String, dynamic>> searchInternships(Map<String, dynamic> filters) async {
    try {
      final res = await _tryPost('/internships/search', filters);
      return await _decodeResponse(res);
    } catch (e) {
      return {"success": false, "message": "Network error: $e"};
    }
  }

  // GET by ID -> returns Map { success, internship }
  static Future<Map<String, dynamic>> getInternshipById(int id) async {
    try {
      final res = await _tryGet('/internships/$id');
      return await _decodeResponse(res);
    } catch (e) {
      return {"success": false, "message": "Network error: $e"};
    }
  }

  // APPLY -> returns Map { success, message }
  static Future<Map<String, dynamic>> applyForInternship(Map<String, dynamic> data) async {
    try {
      final res = await _tryPost('/apply', data);
      return await _decodeResponse(res);
    } catch (e) {
      return {"success": false, "message": "Network error: $e"};
    }
  }

  // GET applications for user -> returns Map { success, results: [...] }
  static Future<Map<String, dynamic>> getUserApplications(int userId) async {
    try {
      final res = await _tryGet('/applications/$userId');
      return await _decodeResponse(res);
    } catch (e) {
      return {"success": false, "message": "Network error: $e"};
    }
  }
}
