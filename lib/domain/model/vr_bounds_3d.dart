import 'package:vector_math/vector_math.dart';

/// Pure Dart axis-aligned 3D bounding box.
class VrBounds3D {
  VrBounds3D({required Vector3 min, required Vector3 max})
    : min = min.clone(),
      max = max.clone();

  final Vector3 min;
  final Vector3 max;

  Vector3 get center => (min + max) * 0.5;
  Vector3 get extents => max - min;

  bool containsPoint(Vector3 point) =>
      point.x >= min.x &&
      point.x <= max.x &&
      point.y >= min.y &&
      point.y <= max.y &&
      point.z >= min.z &&
      point.z <= max.z;

  bool intersects(VrBounds3D other) =>
      min.x <= other.max.x &&
      max.x >= other.min.x &&
      min.y <= other.max.y &&
      max.y >= other.min.y &&
      min.z <= other.max.z &&
      max.z >= other.min.z;
}

/// Generic Pure Dart raycast hit returned by physics, scene, or AR contracts.
class VrSpatialRayHit {
  VrSpatialRayHit({
    required this.targetId,
    required Vector3 point,
    required Vector3 normal,
    required this.distance,
  }) : point = point.clone(),
       normal = normal.clone();

  final String targetId;
  final Vector3 point;
  final Vector3 normal;
  final double distance;
}
