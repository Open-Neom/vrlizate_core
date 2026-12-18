import 'dart:async';
import 'dart:typed_data';

import 'package:vector_math/vector_math.dart';

import '../../utils/enums/vr_core_enums.dart';
import '../model/vr_auth_models.dart';
import '../model/vr_bounds_3d.dart';
import '../model/vr_emxi_models.dart';
import '../model/vr_music_models.dart';
import '../model/vr_pose_3d.dart';
import '../model/vr_shared_models.dart';

/// Use-case contract for fixed-step physics evaluation (`vrlizate_physics`).
abstract interface class VrPhysicsService {
  void update(double elapsedSeconds);
  void resetAccumulator();
  VrSpatialRayHit? raycast(
    Vector3 origin,
    Vector3 direction, {
    double maxDistance = 100.0,
  });
}

/// Use-case contract for decoding `.vrlw` / `.vrlz` chunk payloads (`vrlizate_world`).
abstract interface class VrWorldDecoderService {
  FutureOr<int> decodeChunkPayload({
    required String worldId,
    required String chunkId,
    required Uint8List packedBytes,
  });
}

/// Use-case contract for WGS84 geodesic computations (`vrlizate_earth`).
abstract interface class VrEarthGeodesicService {
  double haversineDistanceMeters(VrGeoPoint from, VrGeoPoint to);
  double initialBearingDegrees(VrGeoPoint from, VrGeoPoint to);
}

/// Use-case contract for 3D spatial audio gain/pan evaluation (`vrlizate_spatial_audio`).
abstract interface class VrSpatialAudioService {
  (double gain, double pan) evaluateAttenuation({
    required Vector3 source,
    required Vector3 listener,
    required double listenerYaw,
    double minDistance = 1.0,
    double maxDistance = 24.0,
    double rolloff = 1.0,
  });
}

/// Use-case contract for AR session and room measurement (`vrlizate_ar`).
abstract interface class VrArMeasurementUseCase {
  double measureDistanceMeters(Vector3 pointA, Vector3 pointB);
  bool get isRoomComplete;
  void clear();
}

/// Use-case contract for 3DoF/6DoF spatial tracking providers (`vrlizate_tracking`).
abstract interface class VrSpatialTrackingUseCase {
  VrTrackingReadiness get readiness;
  VrPose3D get currentPose;
  Stream<VrPose3D> get poseStream;
  void recenter();
  Future<void> start();
  Future<void> stop();
}

/// Use-case contract for gamepad, remote phone joystick, BLE, and vMudras input.
abstract interface class VrInputSessionUseCase {
  bool get isConnected;
  Vector2 get primaryAxis;
  Vector2 get secondaryAxis;
  Future<void> triggerHaptic({double intensity = 0.5, int durationMs = 40});
}

/// Use-case contract for Wi-Fi / WebRTC VR screen casting (`vrlizate_cast`).
abstract interface class VrCastUseCase {
  bool get isCasting;
  String? get activeEndpoint;
  Future<void> startCast();
  Future<void> stopCast();
}

/// Use-case contract for voice/text VR AI assistants (`vrlizate_assistant` / `neom_core`).
abstract interface class VrAssistantUseCase {
  bool get isBusy;
  Future<String> ask(String prompt);
  void cancel();
}

/// Use-case contract for navigation across the SDK without direct `Navigator` calls.
///
/// Implemented in `vrlizate_commons` via SINT (`Sint.toNamed`, `Sint.pop`,
/// `Sint.maybePop`, `Sint.canPop`, `Sint.back`).
abstract interface class VrNavigationService {
  Future<T?>? toNamed<T>(String routeName, {Object? arguments});
  Future<T?>? offNamed<T>(String routeName, {Object? arguments});
  void pop<T>([T? result]);
  Future<bool> maybePop<T>([T? result]);
  bool canPop();
  void back<T>({T? result});
}

/// Use-case contract for 3D PDF/document reading sessions (`vrlizate_reader`).
abstract interface class VrReadingSessionUseCase {
  int get currentPage;
  int get totalPages;
  double get zoomFactor;
  void nextPage();
  void previousPage();
  void goToPage(int pageIndex);
  void setZoom(double factor);
}

/// Use-case contract for BYOR multi-console retro runtime (`vrlizate_retro`).
abstract interface class VrRetroRuntimeUseCase {
  bool get isRunning;
  Future<void> loadRom(Uint8List romBytes, {required String extension});
  void setButtonMask(int mask12Bit);
  void reset();
  Future<void> stop();
}

/// Use-case contract for backend-agnostic 3D/VR authentication (`vrlizate_auth`).
///
/// Hosts bind a concrete implementation once at startup via SINT
/// (`VrDependencyBinder.putContract<VrAuthService, ...>`). For Open Neom apps,
/// `NeomVrAuthService` (in `neom_vr`) delegates to the injected `neom_auth`
/// services (`LoginService`, `SignUpService`, `ForgotPasswordService`,
/// `GoogleAuthService`) and `UserService` without duplicating auth logic.
abstract interface class VrAuthService {
  VrAuthSessionSnapshot get currentSession;
  Stream<VrAuthSessionSnapshot> get sessionStream;
  bool get isBackendReady;
  bool get isAuthenticated;
  Set<VrAuthProvider> get supportedProviders;

  Future<VrAuthResult> signInWithEmail({
    required String email,
    required String password,
  });

  Future<VrAuthResult> signUpWithEmail(VrAuthSignUpRequest request);

  Future<VrAuthResult> sendPasswordResetEmail(String email);

  Future<VrAuthResult> signInWithProvider(VrAuthProvider provider);

  Future<VrAuthResult> continueAsGuest();

  Future<VrAuthResult> signOut();

  Future<VrAuthSessionSnapshot> refreshSession();
}

/// Use-case contract for persistent background/spatial music playback across
/// VRlizate worlds (e.g., Gigmeout Cloud Catalog + freemium listening timer).
///
/// Hosts bind a concrete implementation once at startup via SINT
/// (`VrDependencyBinder.putContract<VrMusicDeckService, ...>`). For Open Neom
/// apps, `NeomVrGigmeoutDeckService` (in `neom_vr`) fetches the live Gigmeout
/// catalog Cloud Function, enforces Gigmeout's daily freemium timer (`300s`
/// guest / `3000s` registered free / unlimited Gig Music), and delegates
/// playback to `neom_audio_player` (`AudioPlayerInvokerService`) so audio
/// survives across every VR room, mall, and `.vrlw`/`.vrlz` experience.
abstract interface class VrMusicDeckService {
  VrMusicDeckSnapshot get currentSnapshot;
  Stream<VrMusicDeckSnapshot> get snapshotStream;

  /// Emits whenever playback pauses because the guest (`300s`) or registered
  /// freemium (`3000s`) daily listening window has been exhausted.
  Stream<VrMusicTrialStatus> get trialExhaustedStream;

  /// Loads (or refreshes) the playable music catalog.
  Future<List<VrMusicTrack>> loadCatalog({
    bool forceRefresh = false,
    String? query,
    String? genre,
  });

  /// Loads the catalog if needed and starts continuous playback when allowed
  /// by the current freemium/subscription window.
  Future<bool> ensureContinuousPlayback();

  Future<bool> playTrackAt(int index, {List<VrMusicTrack>? queue});
  Future<bool> playTrackById(String trackId);
  Future<bool> togglePlayPause();
  Future<bool> play();
  Future<void> pause();
  Future<void> stop();
  Future<bool> next();
  Future<bool> previous();
  Future<void> seek(Duration position);
  void toggleShuffle();
  void toggleRepeatAll();
  void setMiniPlayerVisible(bool visible);
  Future<void> refreshEntitlement();
  void dispose();
}

/// Use-case contract for EMXI's VR library, literary social feed, and NUPALE
/// freemium reading timer (`600s/day` + `40%`/max 40 pages sample).
///
/// Hosts bind a concrete implementation once at startup via SINT
/// (`VrDependencyBinder.putContract<VrEmxiPortalService, ...>`). For Open Neom
/// apps, `NeomVrEmxiPortalService` (in `neom_vr`) consumes `getEmxiVrPortal`
/// from EMXI (`emxi-9c5b5`) and enforces EMXI's official NUPALE rules.
abstract interface class VrEmxiPortalService {
  VrEmxiPortalSnapshot get currentSnapshot;
  Stream<VrEmxiPortalSnapshot> get snapshotStream;

  Future<VrEmxiPortalSnapshot> loadPortal({
    bool forceRefresh = false,
    String? query,
    String? genre,
  });

  /// Returns the maximum readable page count for [book] given [totalPages]
  /// under the active NUPALE entitlement (full book when unlimited or public
  /// domain; `min(40, ceil(total * 0.40))` under freemium).
  int allowedMaxPagesForBook(VrEmxiBook book, {required int totalPages});

  /// Records active VR reading seconds against EMXI's daily NUPALE quota and
  /// returns the updated [VrEmxiReadingTrialStatus].
  Future<VrEmxiReadingTrialStatus> recordReadingSeconds(
    int seconds, {
    required VrEmxiBook book,
  });

  Future<void> refreshEntitlement();
  void dispose();
}
