import '../../utils/enums/vr_core_enums.dart';
import 'vr_pose_3d.dart';

/// Pure Dart descriptor for an experience registered in the VRlizate catalog.
class VrExperienceDescriptor {
  const VrExperienceDescriptor({
    required this.id,
    required this.title,
    required this.format,
    this.category = 'general',
    this.entryRoute,
    this.minTier = VrCoreCapabilityTier.low,
    this.supportsMultiplayer = false,
  });

  final String id;
  final String title;
  final VrExperienceFormat format;
  final String category;
  final String? entryRoute;
  final VrCoreCapabilityTier minTier;
  final bool supportsMultiplayer;
}

/// Pure Dart WGS84 coordinate summary for geospatial contracts.
class VrGeoPoint {
  const VrGeoPoint({
    required this.latitudeDegrees,
    required this.longitudeDegrees,
    this.altitudeMeters = 0.0,
  });

  final double latitudeDegrees;
  final double longitudeDegrees;
  final double altitudeMeters;
}

/// Pure Dart Point-of-Interest summary shared across geospatial repositories.
class VrGeoPoiSummary {
  const VrGeoPoiSummary({
    required this.id,
    required this.label,
    required this.coordinate,
    this.category = 'general',
  });

  final String id;
  final String label;
  final VrGeoPoint coordinate;
  final String category;
}

/// Pure Dart multiplayer peer snapshot shared by LAN UDP and cloud repositories.
class VrCorePresencePeer {
  VrCorePresencePeer({
    required this.peerId,
    required this.displayName,
    required this.roomId,
    required this.pose,
    this.avatarSeed = '',
    this.updatedAtMicros = 0,
  });

  final String peerId;
  final String displayName;
  final String roomId;
  final VrPose3D pose;
  final String avatarSeed;
  final int updatedAtMicros;
}

/// Pure Dart high-frequency telemetry sample (joystick, BLE, tracking, Cast).
class VrTelemetrySample {
  const VrTelemetrySample({
    required this.source,
    required this.metric,
    required this.value,
    this.timestampMicros = 0,
  });

  final String source;
  final String metric;
  final double value;
  final int timestampMicros;
}
