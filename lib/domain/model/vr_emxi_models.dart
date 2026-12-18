import 'dart:math' as math;

/// Reading entitlement state mirroring EMXI's official NUPALE freemium rules
/// (`BooksConstants.maxDurationTrial = 600s`, `samplePercentage = 0.40`,
/// `sampleQuantityPages = 40`).
enum VrEmxiReadingTrialStatus {
  /// Active EMXI Lecturas subscription, staff/author owner, or public domain.
  unlimited,

  /// Free reading inside the daily `600s` (10 min) NUPALE trial window.
  active,

  /// Daily `600s` free reading trial exhausted.
  timeExhausted,

  /// Reached the free sample page cap (`min(40, ceil(pages * 0.40))`).
  samplePageLimitReached,
}

/// Official EMXI NUPALE freemium reading policy returned by `getEmxiVrPortal`.
class VrEmxiNupalePolicy {
  const VrEmxiNupalePolicy({
    this.dailyFreeSeconds = 600,
    this.sampleMaxPages = 40,
    this.samplePercentage = 0.40,
    this.tickSeconds = 10,
    this.upgradeUrl = 'https://emxi.org/subscription/plans',
    this.subscriptionName = 'EMXI Lecturas',
    this.subscriptionPriceMxn = 59,
  });

  static const VrEmxiNupalePolicy emxiDefault = VrEmxiNupalePolicy();

  final int dailyFreeSeconds;
  final int sampleMaxPages;
  final double samplePercentage;
  final int tickSeconds;
  final String upgradeUrl;
  final String subscriptionName;
  final int subscriptionPriceMxn;

  /// Computes the free sample page limit (`min(sampleMaxPages, ceil(total * samplePercentage))`).
  int samplePageLimitFor(int totalPages) {
    if (totalPages <= 0) return sampleMaxPages;
    final byPct = (totalPages * samplePercentage).ceil();
    final cap = math.min(sampleMaxPages, byPct);
    return cap.clamp(1, totalPages);
  }

  factory VrEmxiNupalePolicy.fromJson(Map<String, Object?> json) {
    int readInt(String key, int fallback, int min, int max) {
      final raw = json[key];
      final parsed = raw is num
          ? raw.round()
          : int.tryParse(raw?.toString() ?? '');
      if (parsed == null) return fallback;
      return parsed.clamp(min, max);
    }

    double readDouble(String key, double fallback, double min, double max) {
      final raw = json[key];
      final parsed = raw is num
          ? raw.toDouble()
          : double.tryParse(raw?.toString() ?? '');
      if (parsed == null) return fallback;
      return parsed.clamp(min, max);
    }

    String readString(String key, String fallback) {
      final value = json[key]?.toString().trim() ?? '';
      return value.isEmpty ? fallback : value;
    }

    return VrEmxiNupalePolicy(
      dailyFreeSeconds: readInt('dailyFreeSeconds', 600, 30, 86400),
      sampleMaxPages: readInt('sampleMaxPages', 40, 1, 500),
      samplePercentage: readDouble('samplePercentage', 0.40, 0.05, 1.0),
      tickSeconds: readInt('tickSeconds', 10, 1, 60),
      upgradeUrl: readString('upgradeUrl', emxiDefault.upgradeUrl),
      subscriptionName: readString(
        'subscriptionName',
        emxiDefault.subscriptionName,
      ),
      subscriptionPriceMxn: readInt('subscriptionPriceMxn', 59, 0, 100000),
    );
  }

  Map<String, Object?> toJson() => {
    'dailyFreeSeconds': dailyFreeSeconds,
    'sampleMaxPages': sampleMaxPages,
    'samplePercentage': samplePercentage,
    'tickSeconds': tickSeconds,
    'upgradeUrl': upgradeUrl,
    'subscriptionName': subscriptionName,
    'subscriptionPriceMxn': subscriptionPriceMxn,
  };
}

/// Public digital book from EMXI's catalog ready for 3D VR lectern reading.
class VrEmxiBook {
  const VrEmxiBook({
    required this.id,
    required this.title,
    required this.author,
    required this.pdfUrl,
    this.description = '',
    this.coverUrl = '',
    this.pageCount = 0,
    this.genres = const <String>[],
    this.language = 'Español',
    this.publishedYear = 0,
    this.totalViews = 0,
    this.isPublicDomain = false,
    this.webUrl = 'https://emxi.org',
  });

  final String id;
  final String title;
  final String author;
  final String description;
  final String coverUrl;
  final String pdfUrl;
  final int pageCount;
  final List<String> genres;
  final String language;
  final int publishedYear;
  final int totalViews;
  final bool isPublicDomain;
  final String webUrl;

  factory VrEmxiBook.fromJson(Map<String, Object?> json) {
    final rawGenres = json['genres'];
    final genres = rawGenres is List
        ? List<String>.unmodifiable(
            rawGenres
                .map((e) => e?.toString().trim() ?? '')
                .where((e) => e.isNotEmpty),
          )
        : const <String>[];

    int readInt(String key) {
      final raw = json[key];
      final v = raw is num ? raw.round() : int.tryParse(raw?.toString() ?? '');
      return (v ?? 0) < 0 ? 0 : (v ?? 0);
    }

    return VrEmxiBook(
      id: json['id']?.toString().trim() ?? '',
      title: json['title']?.toString().trim() ?? '',
      author: json['author']?.toString().trim().isNotEmpty == true
          ? json['author'].toString().trim()
          : 'Autor EMXI',
      description: json['description']?.toString().trim() ?? '',
      coverUrl: json['coverUrl']?.toString().trim() ?? '',
      pdfUrl: json['pdfUrl']?.toString().trim() ?? '',
      pageCount: readInt('pageCount'),
      genres: genres,
      language: json['language']?.toString().trim().isNotEmpty == true
          ? json['language'].toString().trim()
          : 'Español',
      publishedYear: readInt('publishedYear'),
      totalViews: readInt('totalViews'),
      isPublicDomain: json['isPublicDomain'] == true,
      webUrl: json['webUrl']?.toString().trim().isNotEmpty == true
          ? json['webUrl'].toString().trim()
          : 'https://emxi.org',
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'author': author,
    'description': description,
    'coverUrl': coverUrl,
    'pdfUrl': pdfUrl,
    'pageCount': pageCount,
    'genres': genres,
    'language': language,
    'publishedYear': publishedYear,
    'totalViews': totalViews,
    'isPublicDomain': isPublicDomain,
    'webUrl': webUrl,
  };
}

/// Public literary social post from EMXI's community feed.
class VrEmxiSocialPost {
  const VrEmxiSocialPost({
    required this.id,
    required this.authorName,
    this.authorAvatarUrl = '',
    this.caption = '',
    this.mediaUrl = '',
    this.thumbnailUrl = '',
    this.postType = 'image',
    this.hashtags = const <String>[],
    this.likesCount = 0,
    this.commentsCount = 0,
    this.createdTime = 0,
    this.webUrl = 'https://emxi.org',
  });

  final String id;
  final String authorName;
  final String authorAvatarUrl;
  final String caption;
  final String mediaUrl;
  final String thumbnailUrl;
  final String postType;
  final List<String> hashtags;
  final int likesCount;
  final int commentsCount;
  final int createdTime;
  final String webUrl;

  String get displayImageUrl =>
      thumbnailUrl.startsWith('https://') ? thumbnailUrl : mediaUrl;

  factory VrEmxiSocialPost.fromJson(Map<String, Object?> json) {
    final rawTags = json['hashtags'];
    final tags = rawTags is List
        ? List<String>.unmodifiable(
            rawTags
                .map((e) => e?.toString().trim() ?? '')
                .where((e) => e.isNotEmpty),
          )
        : const <String>[];

    int readInt(String key) {
      final raw = json[key];
      final v = raw is num ? raw.round() : int.tryParse(raw?.toString() ?? '');
      return (v ?? 0) < 0 ? 0 : (v ?? 0);
    }

    return VrEmxiSocialPost(
      id: json['id']?.toString().trim() ?? '',
      authorName: json['authorName']?.toString().trim().isNotEmpty == true
          ? json['authorName'].toString().trim()
          : 'Comunidad EMXI',
      authorAvatarUrl: json['authorAvatarUrl']?.toString().trim() ?? '',
      caption: json['caption']?.toString().trim() ?? '',
      mediaUrl: json['mediaUrl']?.toString().trim() ?? '',
      thumbnailUrl: json['thumbnailUrl']?.toString().trim() ?? '',
      postType: json['postType']?.toString().trim().isNotEmpty == true
          ? json['postType'].toString().trim()
          : 'image',
      hashtags: tags,
      likesCount: readInt('likesCount'),
      commentsCount: readInt('commentsCount'),
      createdTime: readInt('createdTime'),
      webUrl: json['webUrl']?.toString().trim().isNotEmpty == true
          ? json['webUrl'].toString().trim()
          : 'https://emxi.org',
    );
  }
}

/// Public EMXI literary event (open mic, book launch, reading club).
class VrEmxiEvent {
  const VrEmxiEvent({
    required this.id,
    required this.title,
    this.hostName = 'EMXI',
    this.description = '',
    this.coverUrl = '',
    this.eventDate = 0,
    this.isOnline = false,
    this.placeName = '',
    this.webUrl = 'https://emxi.org',
  });

  final String id;
  final String title;
  final String hostName;
  final String description;
  final String coverUrl;
  final int eventDate;
  final bool isOnline;
  final String placeName;
  final String webUrl;

  factory VrEmxiEvent.fromJson(Map<String, Object?> json) {
    final rawDate = json['eventDate'];
    final date = rawDate is num
        ? rawDate.round()
        : int.tryParse(rawDate?.toString() ?? '') ?? 0;

    return VrEmxiEvent(
      id: json['id']?.toString().trim() ?? '',
      title: json['title']?.toString().trim() ?? '',
      hostName: json['hostName']?.toString().trim().isNotEmpty == true
          ? json['hostName'].toString().trim()
          : 'EMXI',
      description: json['description']?.toString().trim() ?? '',
      coverUrl: json['coverUrl']?.toString().trim() ?? '',
      eventDate: date < 0 ? 0 : date,
      isOnline: json['isOnline'] == true,
      placeName: json['placeName']?.toString().trim() ?? '',
      webUrl: json['webUrl']?.toString().trim().isNotEmpty == true
          ? json['webUrl'].toString().trim()
          : 'https://emxi.org',
    );
  }
}

/// Immutable snapshot of EMXI's VR portal (books + social feed + NUPALE timer).
class VrEmxiPortalSnapshot {
  const VrEmxiPortalSnapshot({
    this.books = const <VrEmxiBook>[],
    this.posts = const <VrEmxiSocialPost>[],
    this.events = const <VrEmxiEvent>[],
    this.availableGenres = const <String>[],
    this.isLoading = false,
    this.policy = VrEmxiNupalePolicy.emxiDefault,
    this.dailyReadSeconds = 0,
    this.trialStatus = VrEmxiReadingTrialStatus.active,
    this.isUnlimited = false,
    this.errorMessage,
    this.sourceLabel = 'EMXI Cloud',
  });

  final List<VrEmxiBook> books;
  final List<VrEmxiSocialPost> posts;
  final List<VrEmxiEvent> events;
  final List<String> availableGenres;
  final bool isLoading;
  final VrEmxiNupalePolicy policy;
  final int dailyReadSeconds;
  final VrEmxiReadingTrialStatus trialStatus;
  final bool isUnlimited;
  final String? errorMessage;
  final String sourceLabel;

  int get remainingSeconds {
    if (isUnlimited) return policy.dailyFreeSeconds;
    final diff = policy.dailyFreeSeconds - dailyReadSeconds;
    return diff < 0 ? 0 : diff;
  }

  bool get isTimeExhausted =>
      !isUnlimited &&
      (trialStatus == VrEmxiReadingTrialStatus.timeExhausted ||
          dailyReadSeconds >= policy.dailyFreeSeconds);

  String get formattedRemaining {
    if (isUnlimited) return 'Ilimitado';
    final secs = remainingSeconds;
    final m = secs ~/ 60;
    final s = secs % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  VrEmxiPortalSnapshot copyWith({
    List<VrEmxiBook>? books,
    List<VrEmxiSocialPost>? posts,
    List<VrEmxiEvent>? events,
    List<String>? availableGenres,
    bool? isLoading,
    VrEmxiNupalePolicy? policy,
    int? dailyReadSeconds,
    VrEmxiReadingTrialStatus? trialStatus,
    bool? isUnlimited,
    String? errorMessage,
    bool clearError = false,
    String? sourceLabel,
  }) {
    return VrEmxiPortalSnapshot(
      books: books ?? this.books,
      posts: posts ?? this.posts,
      events: events ?? this.events,
      availableGenres: availableGenres ?? this.availableGenres,
      isLoading: isLoading ?? this.isLoading,
      policy: policy ?? this.policy,
      dailyReadSeconds: dailyReadSeconds ?? this.dailyReadSeconds,
      trialStatus: trialStatus ?? this.trialStatus,
      isUnlimited: isUnlimited ?? this.isUnlimited,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      sourceLabel: sourceLabel ?? this.sourceLabel,
    );
  }
}
