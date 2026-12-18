/// Shared hardware capability tiers used across the VRlizate SDK.
enum VrCoreCapabilityTier {
  low,
  medium,
  high,
  flagship,
}

/// Supported packaging formats for VRlizate experiences.
enum VrExperienceFormat {
  /// Packaged VRlizate experience bundle (`.vrlz`).
  vrlz,

  /// Streamable spatial world bundle (`.vrlw`).
  vrlw,

  /// Native Flutter/Dart experience compiled directly into a host app.
  nativeFlutter,
}

/// Generic tracking readiness reported by 3DoF, 6DoF, vision, or AR providers.
enum VrTrackingReadiness {
  uninitialized,
  limited,
  tracking,
  lost,
}
