## 1.0.0

* Initial stable release of `vrlizate_core` (100% Pure Dart, Dart `^3.14.0`).
* Added canonical Pure Dart spatial domain models (`VrPose3D`, `VrBounds3D`, `VrSpatialRayHit`, `VrGeoPoint`, `VrPresencePeer`, `VrTelemetrySample`, `VrExperienceDescriptor`).
* Added Pure Dart Clean Architecture contracts under `domain/repository/` and `domain/use_cases/` for dependency inversion across all 26 VRlizate SDK packages and `neom_core` hosts.
* Added shared enums (`VrCoreCapabilityTier`, `VrExperienceFormat`, `VrTrackingReadiness`) and canonical `VrCommonTranslationKeys`.
