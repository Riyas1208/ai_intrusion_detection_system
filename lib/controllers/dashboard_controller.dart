import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import '../models/packet.dart';
import '../models/analysis.dart';
import '../services/api_service.dart';
import '../utils/mock_generator.dart';

class DashboardController extends ChangeNotifier {
  ApiService? api; // Optional, set via setApiService
  final MockGenerator _mock = MockGenerator();

  final List<Packet> _livePackets = [];
  final List<AnalysisEntry> _history = [];
  bool _attackDetected = false;
  StreamSubscription<int>? _simSub;

  DashboardController() {
    _startMockStream();
  }

  // Public getters
  List<Packet> get livePackets => List.unmodifiable(_livePackets);
  List<AnalysisEntry> get history => List.unmodifiable(_history);
  bool get attackDetected => _attackDetected;

  int get totalPackets => _livePackets.length;
  int get attackCount => _livePackets.where((p) => p.status == PacketStatus.attack).length;
  int get normalCount => _livePackets.where((p) => p.status == PacketStatus.normal).length;

  // Set the API service
  void setApiService(ApiService service) {
    api = service;
  }

  // Mock packet stream
  void _startMockStream() {
    if (api != null) return; // skip mock if real API is connected

    final stream = Stream.periodic(const Duration(milliseconds: 800), (i) => i);
    _simSub = stream.listen((i) {
      final pkt = _mock.generatePacket(i);
      _livePackets.insert(0, pkt);
      if (_livePackets.length > 400) _livePackets.removeLast();
      _attackDetected = pkt.status == PacketStatus.attack;
      notifyListeners();
    });
  }


  // Analyze CSV file
  Future<AnalysisEntry> analyzeFile(File file) async {
    AnalysisEntry entry;
    if (api != null) {
      // Real API
      entry = await api!.uploadLogFile(file);
    } else {
      // Mock analyze
      await Future.delayed(const Duration(seconds: 1));
      final attacks = DateTime.now().millisecondsSinceEpoch % 50;
      final normal = 100 + (DateTime.now().millisecondsSinceEpoch % 800);
      entry = AnalysisEntry(
        fileName: file.path.split('/').last,
        date: DateTime.now(),
        attackCount: attacks,
        normalCount: normal,
      );
      for (var i = 0; i < 6; i++) {
        _livePackets.insert(0, _mock.generatePacket(i));
      }
      if (_livePackets.length > 400) _livePackets.removeRange(400, _livePackets.length);
    }

    _history.insert(0, entry);
    _attackDetected = entry.attackCount > 0;
    notifyListeners();
    return entry; // Return entry so UI can show results
  }



  void clearHistory() {
    _history.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    _simSub?.cancel();
    super.dispose();
  }
}
