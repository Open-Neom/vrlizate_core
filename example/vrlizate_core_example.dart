import 'package:vector_math/vector_math.dart';
import 'package:vrlizate_core/vrlizate_core.dart';

/// Pure Dart example implementing `vrlizate_core` contracts without Flutter.
final class SimpleAudioContractImpl implements VrSpatialAudioService {
  @override
  (double gain, double pan) evaluateAttenuation({
    required Vector3 source,
    required Vector3 listener,
    required double listenerYaw,
    double minDistance = 1.0,
    double maxDistance = 24.0,
    double rolloff = 1.0,
  }) {
    final dist = (source - listener).length;
    final gain = (1.0 - dist / maxDistance).clamp(0.0, 1.0);
    return (gain, (source.x - listener.x).clamp(-1.0, 1.0));
  }
}

void main() {
  // 1. Pose 6DoF compartida (Pure Dart, apta para isolates / CLI / servidor)
  final headStart = VrPose3D(position: Vector3(0, 1.65, 0));
  final headTarget = VrPose3D(position: Vector3(1.2, 1.65, -2.4));
  final blended = headStart.lerp(headTarget, 0.5);
  print('Pose interpolada: ${blended.position}');

  // 2. Contrato de caso de uso resuelto por interfaz
  final VrSpatialAudioService audio = SimpleAudioContractImpl();
  final (gain, pan) = audio.evaluateAttenuation(
    source: Vector3(1.5, 1.65, -3.0),
    listener: blended.position,
    listenerYaw: 0.0,
  );
  print('Audio espacial -> gain=${gain.toStringAsFixed(2)}, pan=${pan.toStringAsFixed(2)}');

  // 3. Descriptor de experiencia .vrlz / .vrlw
  const descriptor = VrExperienceDescriptor(
    id: 'cinema_360',
    title: 'Auditorio VR 360',
    format: VrExperienceFormat.vrlz,
    category: 'cinema',
    minTier: VrCoreCapabilityTier.medium,
    supportsMultiplayer: true,
  );
  print('Experiencia: ${descriptor.title} (${descriptor.format.name})');
}
