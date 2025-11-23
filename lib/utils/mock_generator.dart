import 'dart:math';
import '../models/packet.dart';

class MockGenerator {
  final Random _rnd = Random();

  Packet generatePacket(int idSuffix) {
    final isAttack = _rnd.nextDouble() < 0.14;
    return Packet(
      id: 'pkt-${DateTime.now().millisecondsSinceEpoch % 100000}-$idSuffix',
      timestamp: DateTime.now(),
      srcIp: '192.168.${_rnd.nextInt(255)}.${_rnd.nextInt(255)}',
      dstIp: '10.0.${_rnd.nextInt(255)}.${_rnd.nextInt(255)}',
      status: isAttack ? PacketStatus.attack : PacketStatus.normal,
      meta: {
        'size': 60 + _rnd.nextInt(1400),
        'proto': _rnd.nextBool() ? 'TCP' : 'UDP',
        'score': _rnd.nextDouble(),
      },
    );
  }
}
