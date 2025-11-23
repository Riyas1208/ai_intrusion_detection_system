enum PacketStatus { normal, attack }

class Packet {
  final String id;
  final DateTime timestamp;
  final String srcIp;
  final String dstIp;
  final PacketStatus status;
  final Map<String, dynamic> meta;

  Packet({
    required this.id,
    required this.timestamp,
    required this.srcIp,
    required this.dstIp,
    required this.status,
    required this.meta,
  });

  factory Packet.fromJson(Map<String, dynamic> j) => Packet(
    id: j['id'],
    timestamp: DateTime.parse(j['timestamp']),
    srcIp: j['src'],
    dstIp: j['dst'],
    status: j['status'] == 'attack' ? PacketStatus.attack : PacketStatus.normal,
    meta: Map<String, dynamic>.from(j['meta'] ?? {}),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'timestamp': timestamp.toIso8601String(),
    'src': srcIp,
    'dst': dstIp,
    'status': status == PacketStatus.attack ? 'attack' : 'normal',
    'meta': meta,
  };
}
