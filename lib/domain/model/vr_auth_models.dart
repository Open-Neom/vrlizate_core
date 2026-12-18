/// Authentication lifecycle state exposed by any [VrAuthService] implementation.
enum VrAuthStatus {
  /// Initial state before the provider finishes checking persisted credentials.
  unknown,

  /// Exploring without a signed-in account.
  guest,

  /// An authentication or account-loading request is currently in flight.
  loading,

  /// Verified account & active profile ready for protected VR spaces.
  authenticated,

  /// No backend is configured on this host; guest exploration stays available.
  unconfigured,
}

/// Supported identity providers across VRlizate SDK hosts.
enum VrAuthProvider {
  email,
  google,
  apple,
  guest,
  custom,
}

/// Active screen/panel flow inside a 3D VR authentication sanctuary.
enum VrAuthScreenMode {
  signIn,
  signUp,
  forgotPassword,
  profile,
}

/// Immutable authenticated account snapshot decoupled from any specific backend
/// SDK (Firebase, Open Neom `neom_auth`, Supabase, Auth0, or custom JWT).
class VrAuthUser {
  const VrAuthUser({
    required this.uid,
    required this.displayName,
    this.email = '',
    this.username = '',
    this.photoUrl = '',
    this.bio = '',
    this.profileId = '',
    this.provider = VrAuthProvider.email,
    this.postsCount = 0,
    this.followersCount = 0,
    this.followingCount = 0,
    this.metadata = const <String, Object?>{},
  });

  final String uid;
  final String displayName;
  final String email;
  final String username;
  final String photoUrl;
  final String bio;
  final String profileId;
  final VrAuthProvider provider;
  final int postsCount;
  final int followersCount;
  final int followingCount;
  final Map<String, Object?> metadata;

  String get initials {
    final source = displayName.trim().isNotEmpty
        ? displayName.trim()
        : (username.trim().isNotEmpty ? username.trim() : email.trim());
    if (source.isEmpty) return 'VR';
    final parts = source.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
    }
    return source.substring(0, source.length >= 2 ? 2 : 1).toUpperCase();
  }

  VrAuthUser copyWith({
    String? uid,
    String? displayName,
    String? email,
    String? username,
    String? photoUrl,
    String? bio,
    String? profileId,
    VrAuthProvider? provider,
    int? postsCount,
    int? followersCount,
    int? followingCount,
    Map<String, Object?>? metadata,
  }) => VrAuthUser(
    uid: uid ?? this.uid,
    displayName: displayName ?? this.displayName,
    email: email ?? this.email,
    username: username ?? this.username,
    photoUrl: photoUrl ?? this.photoUrl,
    bio: bio ?? this.bio,
    profileId: profileId ?? this.profileId,
    provider: provider ?? this.provider,
    postsCount: postsCount ?? this.postsCount,
    followersCount: followersCount ?? this.followersCount,
    followingCount: followingCount ?? this.followingCount,
    metadata: metadata ?? this.metadata,
  );
}

/// Immutable snapshot of the current authentication session.
class VrAuthSessionSnapshot {
  const VrAuthSessionSnapshot({
    required this.status,
    required this.backendReady,
    this.user,
    this.supportedProviders = const <VrAuthProvider>{
      VrAuthProvider.email,
      VrAuthProvider.guest,
    },
    this.statusMessage,
    this.revision = 0,
  });

  const VrAuthSessionSnapshot.unconfigured({String? message})
    : status = VrAuthStatus.unconfigured,
      backendReady = false,
      user = null,
      supportedProviders = const <VrAuthProvider>{VrAuthProvider.guest},
      statusMessage = message,
      revision = 0;

  const VrAuthSessionSnapshot.guest({
    this.backendReady = true,
    this.supportedProviders = const <VrAuthProvider>{
      VrAuthProvider.email,
      VrAuthProvider.guest,
    },
    String? message,
    this.revision = 0,
  }) : status = VrAuthStatus.guest,
       user = null,
       statusMessage = message;

  final VrAuthStatus status;
  final bool backendReady;
  final VrAuthUser? user;
  final Set<VrAuthProvider> supportedProviders;
  final String? statusMessage;
  final int revision;

  bool get isAuthenticated =>
      backendReady && status == VrAuthStatus.authenticated && user != null;

  bool get isGuest => !isAuthenticated;

  bool get isLoading => status == VrAuthStatus.loading;

  bool supports(VrAuthProvider provider) =>
      supportedProviders.contains(provider);

  VrAuthSessionSnapshot copyWith({
    VrAuthStatus? status,
    bool? backendReady,
    VrAuthUser? user,
    bool clearUser = false,
    Set<VrAuthProvider>? supportedProviders,
    String? statusMessage,
    bool clearStatusMessage = false,
    int? revision,
  }) => VrAuthSessionSnapshot(
    status: status ?? this.status,
    backendReady: backendReady ?? this.backendReady,
    user: clearUser ? null : (user ?? this.user),
    supportedProviders: supportedProviders ?? this.supportedProviders,
    statusMessage: clearStatusMessage
        ? null
        : (statusMessage ?? this.statusMessage),
    revision: revision ?? this.revision,
  );
}

/// Payload submitted by a 3D Sign-Up terminal to the injected [VrAuthService].
class VrAuthSignUpRequest {
  const VrAuthSignUpRequest({
    required this.firstName,
    required this.lastName,
    required this.username,
    required this.email,
    required this.password,
    required this.confirmPassword,
    this.acceptedTerms = true,
  });

  final String firstName;
  final String lastName;
  final String username;
  final String email;
  final String password;
  final String confirmPassword;
  final bool acceptedTerms;
}

/// Structured outcome returned by every [VrAuthService] operation.
class VrAuthResult {
  const VrAuthResult({
    required this.success,
    this.user,
    this.message,
    this.errorCode,
    this.requiresProfileSetup = false,
  });

  const VrAuthResult.ok({
    VrAuthUser? user,
    String? message,
    bool requiresProfileSetup = false,
  }) : this(
         success: true,
         user: user,
         message: message,
         requiresProfileSetup: requiresProfileSetup,
       );

  const VrAuthResult.failure(
    String message, {
    String? errorCode,
  }) : this(
         success: false,
         message: message,
         errorCode: errorCode,
       );

  final bool success;
  final VrAuthUser? user;
  final String? message;
  final String? errorCode;
  final bool requiresProfileSetup;
}
