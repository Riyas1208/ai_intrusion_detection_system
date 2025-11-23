class AnalysisEntry {
  final String fileName;
  final DateTime date;
  final int attackCount;
  final int normalCount;

  AnalysisEntry({
    required this.fileName,
    required this.date,
    required this.attackCount,
    required this.normalCount,
  });

  factory AnalysisEntry.fromJson(Map<String, dynamic> j) => AnalysisEntry(
    fileName: j['file'],                     // map backend `file` -> `fileName`
    date: DateTime.parse(j['timestamp']),    // map `timestamp` -> `date`
    attackCount: j['attack_count'],          // map `attack_count` -> `attackCount`
    normalCount: j['normal_count'],          // map `normal_count` -> `normalCount`
  );

  Map<String, dynamic> toJson() => {
    'fileName': fileName,
    'date': date.toIso8601String(),
    'attackCount': attackCount,
    'normalCount': normalCount,
  };
}
