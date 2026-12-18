import 'package:test/test.dart';
import 'package:vector_math/vector_math.dart';
import 'package:vrlizate_core/vrlizate_core.dart';

final class _FakeAudioService implements VrSpatialAudioService {
  @override
  (double gain, double pan) evaluateAttenuation({
    required Vector3 source,
    required Vector3 listener,
    required double listenerYaw,
    double minDistance = 1.0,
    double maxDistance = 24.0,
    double rolloff = 1.0,
  }) {
    final distance = (source - listener).length;
    final gain = (1.0 - (distance / maxDistance)).clamp(0.0, 1.0);
    return (gain, 0.0);
  }
}

void main() {
  group('VrPose3D', () {
    test('round-trips JSON and interpolates cleanly', () {
      final a = VrPose3D(position: Vector3(0, 1.6, 0), confidence: 0.5);
      final b = VrPose3D(position: Vector3(2, 1.6, -4), confidence: 1.0);

      final mid = a.lerp(b, 0.5);
      expect(mid.position.x, closeTo(1.0, 1e-6));
      expect(mid.position.z, closeTo(-2.0, 1e-6));
      expect(mid.confidence, closeTo(0.75, 1e-6));

      final restored = VrPose3D.fromJson(mid.toJson());
      expect(restored.position.x, closeTo(mid.position.x, 1e-6));
      expect(restored.position.y, closeTo(mid.position.y, 1e-6));
      expect(restored.position.z, closeTo(mid.position.z, 1e-6));
    });
  });

  group('VrBounds3D', () {
    test('checks containment and intersection', () {
      final room = VrBounds3D(min: Vector3(-2, 0, -2), max: Vector3(2, 3, 2));
      final table = VrBounds3D(min: Vector3(0, 0, 0), max: Vector3(1, 1, 1));
      final outside = VrBounds3D(min: Vector3(5, 0, 5), max: Vector3(6, 1, 6));

      expect(room.containsPoint(Vector3(0, 1.5, 0)), isTrue);
      expect(room.containsPoint(Vector3(3, 1.5, 0)), isFalse);
      expect(room.intersects(table), isTrue);
      expect(room.intersects(outside), isFalse);
    });
  });

  group('Pure Dart contracts', () {
    test('implementable without Flutter or SINT', () {
      final VrSpatialAudioService audio = _FakeAudioService();
      final (gain, pan) = audio.evaluateAttenuation(
        source: Vector3(0, 1.6, -6),
        listener: Vector3(0, 1.6, 0),
        listenerYaw: 0,
      );
      expect(gain, closeTo(0.75, 1e-6));
      expect(pan, 0.0);
      expect(VrCommonTranslationKeys.connect, 'vr_common_connect');
    });
  });
}
