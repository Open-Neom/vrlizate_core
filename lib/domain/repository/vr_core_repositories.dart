import 'dart:typed_data';

import 'package:vector_math/vector_math.dart';

import '../model/vr_bounds_3d.dart';
import '../model/vr_pose_3d.dart';
import '../model/vr_shared_models.dart';

/// Repository contract for bounded fixed-step physics worlds (`vrlizate_physics`).
abstract interface class VrPhysicsWorldRepository {
  int get bodyCount;
  double get fixedTimeStep;
  double get droppedTime;
  int get lastStepCount;
  void resetAccumulator();
  void step(double elapsedSeconds);
  VrSpatialRayHit? raycastClosest(
    Vector3 origin,
    Vector3 direction, {
    double maxDistance = 100.0,
  });
}

/// Repository contract for random-access `.vrlw` / `.vrlz` byte streams (`vrlizate_world`).
abstract interface class VrWorldByteRepository {
  int? get length;
  Future<Uint8List> readRange(int offset, int length);
  Future<void> close();
}

/// Repository contract for georeferenced Points of Interest (`vrlizate_earth`).
abstract interface class VrEarthPoiRepository {
  int get length;
  List<VrGeoPoiSummary> queryWithinMeters({
    required VrGeoPoint center,
    required double radiusMeters,
    String? category,
  });
  bool remove(String id);
  void clear();
}

/// Repository contract for spatial audio attenuation profiles (`vrlizate_spatial_audio`).
abstract interface class VrAcousticProfileRepository {
  (double minDistance, double maxDistance, double rolloff) resolveProfile(
    String environmentId,
  );
}

/// Repository contract for detected AR planes and markers (`vrlizate_ar`).
abstract interface class VrArPlaneRepository {
  Future<bool> isSupported();
  Future<void> clearMarkers();
  Future<void> dispose();
}

/// Repository contract for LAN UDP or cloud (`neom_core`/Firestore) spatial presence.
abstract interface class VrPresenceRepository {
  Stream<List<VrCorePresencePeer>> get peersStream;
  Future<void> joinRoom({
    required String roomId,
    required String peerId,
    required String displayName,
  });
  Future<void> publishPose(VrPose3D pose);
  Future<void> leaveRoom();
  Future<void> dispose();
}

/// Repository contract for paginated documents rendered in 3D (`vrlizate_reader`).
abstract interface class VrDocumentRepository {
  int get pageCount;
  Future<Uint8List?> loadPageBytes(int pageIndex);
  Future<void> close();
}

/// Repository contract for BYOR console SRAM / save-state persistence (`vrlizate_retro`).
abstract interface class VrRetroSaveRepository {
  Future<Uint8List?> loadSave(String cartridgeKey);
  Future<void> writeSave(String cartridgeKey, Uint8List bytes);
  Future<void> deleteSave(String cartridgeKey);
}

/// Repository contract for `.vrlz` / `.vrlw` / Flutter experience discovery.
abstract interface class VrExperienceCatalogRepository {
  Future<List<VrExperienceDescriptor>> listExperiences({String? category});
  Future<VrExperienceDescriptor?> findById(String id);
  Future<List<VrExperienceDescriptor>> search(String query);
}

/// Repository contract for cinema Watch Party synchronization (`vrlizate_cinema`).
abstract interface class VrWatchPartyRepository {
  Stream<Map<String, Object?>> get syncEvents;
  Future<void> broadcastState({
    required String mediaId,
    required int positionMillis,
    required bool isPlaying,
  });
  Future<void> dispose();
}
