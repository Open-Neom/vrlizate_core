/// Freemium & subscription listening status for persistent VR audio playback.
///
/// Mirrors Gigmeout's official `PlaybackAccessPolicy` / `AudioPlayerConstants`:
/// - Guest (unauthenticated): `300s` (5 min/day)
/// - Signed-in freemium: `3000s` (50 min/day)
/// - Paid subscriber (`Gig Music`) / artist owner / staff: unlimited
/// - Public-domain tracks: always unlimited and never decrement daily quota
enum VrMusicTrialStatus {
  /// Unlimited listening (active subscription, staff/owner, or public domain).
  unlimited,

  /// Guest user listening inside the daily `300s` (5 min) window.
  guestActive,

  /// Registered freemium user listening inside the daily `3000s` (50 min) window.
  freemiumActive,

  /// Guest daily quota reached (`>= 300s`). Prompt 3D sign-in for 50 min/day.
  guestExhausted,

  /// Signed-in freemium quota reached (`>= 3000s`). Prompt Gig Music upgrade.
  freemiumExhausted,
}

/// Official freemium timing & upgrade policy returned by the Gigmeout catalog
/// Cloud Function (or defaults matching `AudioPlayerConstants`).
class VrMusicFreemiumPolicy {
  const VrMusicFreemiumPolicy({
    this.guestDailyLimitSec = 300,
    this.freemiumDailyLimitSec = 3000,
    this.tickSeconds = 8,
    this.upgradeUrl = 'https://www.gigmeout.com/planes-de-suscripcion',
    this.subscriptionName = 'Gig Music',
    this.subscriptionPriceMxn = 80,
  });

  /// Default policy mirroring `AudioPlayerConstants.guestTrialDuration` (300s)
  /// and `AudioPlayerConstants.trialDuration` (3000s).
  static const VrMusicFreemiumPolicy gigmeoutDefault = VrMusicFreemiumPolicy();

  final int guestDailyLimitSec;
  final int freemiumDailyLimitSec;
  final int tickSeconds;
  final String upgradeUrl;
  final String subscriptionName;
  final int subscriptionPriceMxn;

  factory VrMusicFreemiumPolicy.fromJson(Map<String, Object?> json) {
    int readInt(String key, int fallback, int min, int max) {
      final raw = json[key];
      final parsed = raw is num
          ? raw.round()
          : int.tryParse(raw?.toString() ?? '');
      if (parsed == null) return fallback;
      return parsed.clamp(min, max);
    }

    String readString(String key, String fallback) {
      final value = json[key]?.toString().trim() ?? '';
      return value.isEmpty ? fallback : value;
    }

    return VrMusicFreemiumPolicy(
      guestDailyLimitSec: readInt('guestDailyLimitSec', 300, 15, 86400),
      freemiumDailyLimitSec: readInt('freemiumDailyLimitSec', 3000, 60, 86400),
      tickSeconds: readInt('tickSeconds', 8, 1, 60),
      upgradeUrl: readString(
        'upgradeUrl',
        gigmeoutDefault.upgradeUrl,
      ),
      subscriptionName: readString(
        'subscriptionName',
        gigmeoutDefault.subscriptionName,
      ),
      subscriptionPriceMxn: readInt('subscriptionPriceMxn', 80, 0, 100000),
    );
  }

  Map<String, Object?> toJson() => {
    'guestDailyLimitSec': guestDailyLimitSec,
    'freemiumDailyLimitSec': freemiumDailyLimitSec,
    'tickSeconds': tickSeconds,
    'upgradeUrl': upgradeUrl,
    'subscriptionName': subscriptionName,
    'subscriptionPriceMxn': subscriptionPriceMxn,
  };
}

/// Public audio track descriptor served by Gigmeout (or any compatible catalog)
/// for persistent VR playback across worlds.
class VrMusicTrack {
  const VrMusicTrack({
    required this.id,
    required this.title,
    required this.artist,
    required this.audioUrl,
    this.album = '',
    this.description = '',
    this.coverUrl = '',
    this.durationSec = 0,
    this.genres = const <String>[],
    this.lyrics = '',
    this.lyricsLrc = '',
    this.publishedYear = 0,
    this.isPublicDomain = false,
    this.caseteEligible = true,
    this.provider = 'gigmeout',
    this.webUrl = 'https://gigmeout.com',
  });

  final String id;
  final String title;
  final String artist;
  final String album;
  final String description;
  final String coverUrl;
  final String audioUrl;
  final int durationSec;
  final List<String> genres;
  final String lyrics;
  final String lyricsLrc;
  final int publishedYear;
  final bool isPublicDomain;
  final bool caseteEligible;
  final String provider;
  final String webUrl;

  Duration get duration => Duration(seconds: durationSec < 0 ? 0 : durationSec);

  String get displayDuration {
    if (durationSec <= 0) return '';
    final m = durationSec ~/ 60;
    final s = durationSec % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  bool get hasLyrics => lyrics.trim().isNotEmpty || lyricsLrc.trim().isNotEmpty;

  factory VrMusicTrack.fromJson(Map<String, Object?> json) {
    final rawGenres = json['genres'];
    final genres = rawGenres is List
        ? List<String>.unmodifiable(
            rawGenres
                .map((e) => e?.toString().trim() ?? '')
                .where((e) => e.isNotEmpty),
          )
        : const <String>[];

    final rawDuration = json['durationSec'] ?? json['duration'];
    final parsedDuration = rawDuration is num
        ? rawDuration.round()
        : int.tryParse(rawDuration?.toString() ?? '') ?? 0;

    final rawYear = json['publishedYear'];
    final parsedYear = rawYear is num
        ? rawYear.round()
        : int.tryParse(rawYear?.toString() ?? '') ?? 0;

    return VrMusicTrack(
      id: json['id']?.toString().trim() ?? '',
      title: json['title']?.toString().trim() ?? '',
      artist: json['artist']?.toString().trim() ?? 'Artista Gigmeout',
      album: json['album']?.toString().trim() ?? '',
      description: json['description']?.toString().trim() ?? '',
      coverUrl: json['coverUrl']?.toString().trim() ?? '',
      audioUrl: json['audioUrl']?.toString().trim() ?? '',
      durationSec: parsedDuration < 0 ? 0 : parsedDuration,
      genres: genres,
      lyrics: json['lyrics']?.toString().trim() ?? '',
      lyricsLrc: json['lyricsLrc']?.toString().trim() ?? '',
      publishedYear: parsedYear < 0 ? 0 : parsedYear,
      isPublicDomain: json['isPublicDomain'] == true,
      caseteEligible: json['caseteEligible'] != false,
      provider: json['provider']?.toString().trim().isNotEmpty == true
          ? json['provider'].toString().trim()
          : 'gigmeout',
      webUrl: json['webUrl']?.toString().trim().isNotEmpty == true
          ? json['webUrl'].toString().trim()
          : 'https://gigmeout.com',
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'artist': artist,
    'album': album,
    'description': description,
    'coverUrl': coverUrl,
    'audioUrl': audioUrl,
    'durationSec': durationSec,
    'genres': genres,
    'lyrics': lyrics,
    'lyricsLrc': lyricsLrc,
    'publishedYear': publishedYear,
    'isPublicDomain': isPublicDomain,
    'caseteEligible': caseteEligible,
    'provider': provider,
    'webUrl': webUrl,
  };
}

/// Immutable snapshot of the persistent VR music deck & freemium timer state.
class VrMusicDeckSnapshot {
  const VrMusicDeckSnapshot({
    this.tracks = const <VrMusicTrack>[],
    this.availableGenres = const <String>[],
    this.currentIndex = -1,
    this.isPlaying = false,
    this.isBuffering = false,
    this.isLoadingCatalog = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.shuffle = false,
    this.repeatAll = true,
    this.isMiniPlayerVisible = true,
    this.trialStatus = VrMusicTrialStatus.guestActive,
    this.dailyUsedSeconds = 0,
    this.dailyLimitSeconds = 300,
    this.policy = VrMusicFreemiumPolicy.gigmeoutDefault,
    this.errorMessage,
    this.catalogSourceLabel = 'Gigmeout Cloud',
  });

  final List<VrMusicTrack> tracks;
  final List<String> availableGenres;
  final int currentIndex;
  final bool isPlaying;
  final bool isBuffering;
  final bool isLoadingCatalog;
  final Duration position;
  final Duration duration;
  final bool shuffle;
  final bool repeatAll;
  final bool isMiniPlayerVisible;
  final VrMusicTrialStatus trialStatus;
  final int dailyUsedSeconds;
  final int dailyLimitSeconds;
  final VrMusicFreemiumPolicy policy;
  final String? errorMessage;
  final String catalogSourceLabel;

  VrMusicTrack? get currentTrack =>
      currentIndex >= 0 && currentIndex < tracks.length
          ? tracks[currentIndex]
          : null;

  bool get hasTracks => tracks.isNotEmpty;

  bool get isTrialUnlimited => trialStatus == VrMusicTrialStatus.unlimited;

  bool get isTrialExhausted =>
      trialStatus == VrMusicTrialStatus.guestExhausted ||
      trialStatus == VrMusicTrialStatus.freemiumExhausted;

  int get remainingSeconds {
    if (isTrialUnlimited) return dailyLimitSeconds;
    final diff = dailyLimitSeconds - dailyUsedSeconds;
    return diff < 0 ? 0 : diff;
  }

  /// Formatted countdown string (`MM:SS`) for HUD badges.
  String get formattedRemaining {
    if (isTrialUnlimited) return 'Ilimitado';
    final secs = remainingSeconds;
    final m = secs ~/ 60;
    final s = secs % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  double get progressFraction {
    final totalMs = duration.inMilliseconds > 0
        ? duration.inMilliseconds
        : (currentTrack?.duration.inMilliseconds ?? 0);
    if (totalMs <= 0) return 0.0;
    return (position.inMilliseconds / totalMs).clamp(0.0, 1.0);
  }

  VrMusicDeckSnapshot copyWith({
    List<VrMusicTrack>? tracks,
    List<String>? availableGenres,
    int? currentIndex,
    bool? isPlaying,
    bool? isBuffering,
    bool? isLoadingCatalog,
    Duration? position,
    Duration? duration,
    bool? shuffle,
    bool? repeatAll,
    bool? isMiniPlayerVisible,
    VrMusicTrialStatus? trialStatus,
    int? dailyUsedSeconds,
    int? dailyLimitSeconds,
    VrMusicFreemiumPolicy? policy,
    String? errorMessage,
    bool clearError = false,
    String? catalogSourceLabel,
  }) {
    return VrMusicDeckSnapshot(
      tracks: tracks ?? this.tracks,
      availableGenres: availableGenres ?? this.availableGenres,
      currentIndex: currentIndex ?? this.currentIndex,
      isPlaying: isPlaying ?? this.isPlaying,
      isBuffering: isBuffering ?? this.isBuffering,
      isLoadingCatalog: isLoadingCatalog ?? this.isLoadingCatalog,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      shuffle: shuffle ?? this.shuffle,
      repeatAll: repeatAll ?? this.repeatAll,
      isMiniPlayerVisible: isMiniPlayerVisible ?? this.isMiniPlayerVisible,
      trialStatus: trialStatus ?? this.trialStatus,
      dailyUsedSeconds: dailyUsedSeconds ?? this.dailyUsedSeconds,
      dailyLimitSeconds: dailyLimitSeconds ?? this.dailyLimitSeconds,
      policy: policy ?? this.policy,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      catalogSourceLabel: catalogSourceLabel ?? this.catalogSourceLabel,
    );
  }
}
