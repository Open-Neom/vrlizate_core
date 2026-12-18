/// Canonical localization keys shared across VRlizate SDK modules.
///
/// Consumed directly with SINT's `.tr` / `.trParams` in Flutter layers via
/// `vrlizate_commons`, while staying 100% Pure Dart so headless services and
/// Layer 1 packages can emit typed localization keys without importing Flutter.
abstract final class VrCommonTranslationKeys {
  static const String ok = 'vr_common_ok';
  static const String cancel = 'vr_common_cancel';
  static const String close = 'vr_common_close';
  static const String back = 'vr_common_back';
  static const String home = 'vr_common_home';
  static const String retry = 'vr_common_retry';
  static const String connect = 'vr_common_connect';
  static const String disconnect = 'vr_common_disconnect';
  static const String connected = 'vr_common_connected';
  static const String disconnected = 'vr_common_disconnected';
  static const String connecting = 'vr_common_connecting';
  static const String calibrate = 'vr_common_calibrate';
  static const String recenter = 'vr_common_recenter';
  static const String settings = 'vr_common_settings';
  static const String loading = 'vr_common_loading';
  static const String ready = 'vr_common_ready';
  static const String error = 'vr_common_error';
  static const String save = 'vr_common_save';
  static const String reset = 'vr_common_reset';
  static const String search = 'vr_common_search';
  static const String noResults = 'vr_common_no_results';
  static const String trackingActive = 'vr_tracking_active';
  static const String trackingLost = 'vr_tracking_lost';
  static const String joystickConnected = 'vr_joystick_connected';
  static const String joystickDisconnected = 'vr_joystick_disconnected';
  static const String castActive = 'vr_cast_active';
  static const String castStopped = 'vr_cast_stopped';
  static const String watchPartySynced = 'vr_watch_party_synced';
  static const String roomPeersCount = 'vr_presence_peers_count';
  static const String pageOfTotal = 'vr_reader_page_of_total';
}
