import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/analysis.dart';
import '../models/packet.dart';

class ApiService {
  // Replace with your FastAPI base URL
  final String baseUrl;

  ApiService({required this.baseUrl});

  /// Upload CSV log to backend for analysis (expects FastAPI endpoint)
  Future<AnalysisEntry> uploadLogFile(File file) async {
    // Example endpoint: POST /analyze (multipart/form-data)
    final uri = Uri.parse('$baseUrl/analyze');
    final request = http.MultipartRequest('POST', uri);
    request.files.add(await http.MultipartFile.fromPath('file', file.path));
    final streamed = await request.send();
    final res = await http.Response.fromStream(streamed);
    if (res.statusCode != 200) {
      throw Exception('Upload failed: ${res.statusCode} ${res.body}');
    }
    final data = jsonDecode(res.body);
    return AnalysisEntry.fromJson(data);
  }

  /// (Optional) Get live packets from server (if backend exposes streaming or polling)
  Future<List<Packet>> fetchRecentPackets() async {
    final uri = Uri.parse('$baseUrl/recent_packets');
    final res = await http.get(uri);
    if (res.statusCode != 200) throw Exception('Failed to fetch packets');
    final items = jsonDecode(res.body) as List;
    return items.map((e) => Packet.fromJson(e)).toList();
  }

  /// (Optional) ping / health
  Future<bool> health() async {
    try {
      final uri = Uri.parse('$baseUrl/health');
      final res = await http.get(uri);
      return res.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
