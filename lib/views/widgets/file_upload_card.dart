import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import '../../controllers/dashboard_controller.dart';
import '../../models/analysis.dart';

class FileUploadCard extends StatefulWidget {
  const FileUploadCard({super.key});

  @override
  State<FileUploadCard> createState() => _FileUploadCardState();
}

class _FileUploadCardState extends State<FileUploadCard> {
  bool _loading = false;
  List<List<String>> _preview = [];
  String? _analysisResult;

  @override
  Widget build(BuildContext context) {
    final ctrl = context.read<DashboardController>();

    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text(
            'Upload Network Log',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          const Text('CSV format supported. Upload to analyze via Random Forest model.'),
          const SizedBox(height: 12),
          Row(children: [
            ElevatedButton.icon(
              icon: const Icon(Icons.upload_file),
              label: const Text('Pick CSV'),
              onPressed: _loading ? null : () => _pickFile(ctrl),
            ),
            const SizedBox(width: 12),
            if (_loading) const CircularProgressIndicator(),
            const Spacer(),
            ElevatedButton.icon(
              icon: const Icon(Icons.cloud_upload),
              label: const Text('Analyze'),
              onPressed: _preview.isNotEmpty && !_loading
                  ? () async {
                setState(() => _loading = true);
                try {
                  File? file;
                  if (!kIsWeb) {
                    file = await _createTempCsv(_preview);
                  }

                  if (file != null) {
                    // Call analyzeFile, now returns AnalysisEntry
                    final AnalysisEntry result = await ctrl.analyzeFile(file);

                    setState(() => _analysisResult =
                    'File: ${result.fileName}\n'
                        'Date: ${result.date}\n'
                        'Total: ${result.attackCount + result.normalCount}, '
                        'Attack: ${result.attackCount}, '
                        'Normal: ${result.normalCount}');
                  }
                } catch (e) {
                  setState(() => _analysisResult = 'Analysis failed: $e');
                } finally {
                  setState(() => _loading = false);
                }
              }
                  : null,
            ),
          ]),
          const SizedBox(height: 12),
          if (_preview.isNotEmpty) _buildPreview(),
          if (_analysisResult != null) ...[
            const SizedBox(height: 12),
            Text(_analysisResult!, style: const TextStyle(fontWeight: FontWeight.bold)),
          ]
        ]),
      ),
    );
  }

  Future<void> _pickFile(DashboardController ctrl) async {
    setState(() => _loading = true);
    try {
      final res = await FilePicker.platform.pickFiles(
        allowMultiple: false,
        type: FileType.custom,
        allowedExtensions: ['csv'],
        withData: true,
      );
      if (res == null) return;

      if (kIsWeb) {
        final bytes = res.files.first.bytes;
        if (bytes != null) {
          final content = String.fromCharCodes(bytes);
          setState(() => _preview = _parseCsv(content));
        }
      } else {
        final path = res.files.first.path;
        if (path != null) {
          final file = File(path);
          final content = await file.readAsString();
          setState(() => _preview = _parseCsv(content));
        }
      }
    } finally {
      setState(() => _loading = false);
    }
  }

  List<List<String>> _parseCsv(String content) {
    final lines = content
        .replaceAll('\r\n', '\n')
        .split('\n')
        .where((l) => l.trim().isNotEmpty)
        .toList();
    final rows = <List<String>>[];
    for (var i = 0; i < (lines.length < 10 ? lines.length : 10); i++) {
      rows.add(lines[i].split(',').map((c) => c.trim()).toList());
    }
    return rows;
  }

  Widget _buildPreview() {
    final header = _preview.first;
    final rows = _preview.skip(1).take(5).toList();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: header
            .map((c) => DataColumn(
          label: Text(c, style: const TextStyle(fontWeight: FontWeight.bold)),
        ))
            .toList(),
        rows: rows
            .map((r) => DataRow(cells: r.map((c) => DataCell(Text(c))).toList()))
            .toList(),
      ),
    );
  }

  Future<File> _createTempCsv(List<List<String>> rows) async {
    final content = rows
        .map((r) => r.map((c) => '"${c.replaceAll('"', '""')}"').join(','))
        .join('\n');
    final tmp = File(
        '${Directory.systemTemp.path}/ids_preview_${DateTime.now().millisecondsSinceEpoch}.csv');
    return tmp.writeAsString(content);
  }
}
