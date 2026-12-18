import 'package:vector_math/vector_math.dart';

/// Immutable Pure Dart 6DoF spatial pose shared across physics, tracking, AR,
/// world streaming, multiplayer presence, and scene layers.
class VrPose3D {
  VrPose3D({
    Vector3? position,
    Quaternion? rotation,
    this.confidence = 1.0,
    this.timestampMicros = 0,
  }) : position = position?.clone() ?? Vector3.zero(),
       rotation = rotation?.clone() ?? Quaternion.identity();

  /// Identity pose at the origin with unit orientation.
  factory VrPose3D.identity() => VrPose3D();

  /// World-space position in meters (right-handed Y-up convention).
  final Vector3 position;

  /// World-space unit quaternion orientation.
  final Quaternion rotation;

  /// Tracking confidence in `[0.0, 1.0]`.
  final double confidence;

  /// Monotonic or epoch timestamp in microseconds.
  final int timestampMicros;

  /// Linearly interpolates position and normalizes quaternion orientation.
  VrPose3D lerp(VrPose3D other, double t) {
    final clamped = t.clamp(0.0, 1.0);
    final pos = position + (other.position - position) * clamped;
    final rot = Quaternion(
      rotation.x + (other.rotation.x - rotation.x) * clamped,
      rotation.y + (other.rotation.y - rotation.y) * clamped,
      rotation.z + (other.rotation.z - rotation.z) * clamped,
      rotation.w + (other.rotation.w - rotation.w) * clamped,
    )..normalize();
    return VrPose3D(
      position: pos,
      rotation: rot,
      confidence: confidence + (other.confidence - confidence) * clamped,
      timestampMicros: other.timestampMicros,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'px': position.x,
    'py': position.y,
    'pz': position.z,
    'qx': rotation.x,
    'qy': rotation.y,
    'qz': rotation.z,
    'qw': rotation.w,
    'confidence': confidence,
    'timestampMicros': timestampMicros,
  };

  factory VrPose3D.fromJson(Map<String, Object?> json) {
    return VrPose3D(
      position: Vector3(
        (json['px'] as num? ?? 0).toDouble(),
        (json['py'] as num? ?? 0).toDouble(),
        (json['pz'] as num? ?? 0).toDouble(),
      ),
      rotation: Quaternion(
        (json['qx'] as num? ?? 0).toDouble(),
        (json['qy'] as num? ?? 0).toDouble(),
        (json['qz'] as num? ?? 0).toDouble(),
        (json['qw'] as num? ?? 1).toDouble(),
      ),
      confidence: (json['confidence'] as num? ?? 1.0).toDouble(),
      timestampMicros: (json['timestampMicros'] as num? ?? 0).toInt(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VrPose3D &&
          position == other.position &&
          rotation == other.rotation &&
          confidence == other.confidence &&
          timestampMicros == other.timestampMicros;

  @override
  int get hashCode =>
      Object.hash(position, rotation, confidence, timestampMicros);
}
