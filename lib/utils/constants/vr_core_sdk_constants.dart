/// Pure Dart technical constants shared across all VRlizate SDK layers.
abstract final class VrCoreSdkConstants {
  /// Canonical SDK release family.
  static const String sdkVersion = '1.0.0';

  /// Standard LAN UDP port for VRlizate remote joystick telemetry.
  static const int defaultJoystickUdpPort = 41234;

  /// Standard LAN UDP port for spatial avatar presence discovery/sync.
  static const int defaultPresenceUdpPort = 41236;

  /// Standard LAN UDP port for cinema Watch Party synchronization.
  static const int defaultWatchPartyUdpPort = 41238;

  /// Default target refresh rate for VR HUD VSync coalescing.
  static const int defaultDisplayRefreshHz = 60;

  /// Maximum safe sensor/telemetry sample rate before frame coalescing.
  static const int maxTelemetryHz = 256;

  /// Default fallback locale code.
  static const String defaultLocaleCode = 'es_ES';

  /// Secondary built-in locale code.
  static const String englishLocaleCode = 'en_US';
}
