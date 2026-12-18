import 'vr_auth_models.dart';

/// Pure-Dart validation policy mirroring `neom_auth` + `neom_core`'s
/// `Validator` and `CoreConstants` rules so 3D VR registration terminals
/// enforce identical field constraints before hitting the backend.
class VrAuthValidationPolicy {
  const VrAuthValidationPolicy({
    this.nameMinLength = 2,
    this.nameMaxLength = 20,
    this.usernameMinLength = 4,
    this.usernameMaxLength = 20,
    this.passwordMinLength = 6,
    this.passwordMaxLength = 16,
    this.maxEmailLength = 254,
    this.requireLastName = true,
    this.disallowDigitsInName = true,
    this.disallowNumericOnlyUsername = true,
    this.requireExplicitTermsConsent = true,
  });

  /// Canonical Open Neom (`neom_auth` / `CoreConstants`) validation policy.
  static const VrAuthValidationPolicy neomAuth = VrAuthValidationPolicy();

  final int nameMinLength;
  final int nameMaxLength;
  final int usernameMinLength;
  final int usernameMaxLength;
  final int passwordMinLength;
  final int passwordMaxLength;
  final int maxEmailLength;
  final bool requireLastName;
  final bool disallowDigitsInName;
  final bool disallowNumericOnlyUsername;
  final bool requireExplicitTermsConsent;
}

/// Machine-readable validation error codes matching `neom_core`'s
/// `ValidationError` semantics.
enum VrAuthValidationCode {
  none,
  emptyFirstName,
  invalidFirstName,
  firstNameTooShort,
  firstNameTooLong,
  emptyLastName,
  invalidLastName,
  lastNameTooShort,
  lastNameTooLong,
  emptyUsername,
  invalidUsername,
  usernameTooShort,
  usernameTooLong,
  emptyEmail,
  invalidEmail,
  emptyPassword,
  passwordTooShort,
  passwordTooLong,
  passwordsDoNotMatch,
  termsNotAccepted,
}

/// Structured validation result returned by [VrAuthValidator].
class VrAuthValidationResult {
  const VrAuthValidationResult({
    required this.code,
    this.message = '',
  });

  const VrAuthValidationResult.ok()
    : code = VrAuthValidationCode.none,
      message = '';

  final VrAuthValidationCode code;
  final String message;

  bool get isValid => code == VrAuthValidationCode.none;
}

/// Pure-Dart validator enforcing [VrAuthValidationPolicy] (`neom_auth` rules).
abstract final class VrAuthValidator {
  static bool _containsControlChars(String s) {
    for (var i = 0; i < s.length; i++) {
      final unit = s.codeUnitAt(i);
      if (unit < 0x20 || unit == 0x7F) return true;
    }
    return false;
  }

  static bool _containsDigit(String s) {
    for (var i = 0; i < s.length; i++) {
      final unit = s.codeUnitAt(i);
      if (unit >= 0x30 && unit <= 0x39) return true;
    }
    return false;
  }

  static bool _isNumericOnly(String s) {
    if (s.isEmpty) return false;
    for (var i = 0; i < s.length; i++) {
      final unit = s.codeUnitAt(i);
      if (unit < 0x30 || unit > 0x39) return false;
    }
    return true;
  }

  /// Linear-time RFC 5321/5322 email format check matching `neom_core` `Validator.isEmail`.
  static bool isValidEmail(String raw, {int maxLength = 254}) {
    final email = raw.trim();
    if (email.length < 3 || email.length > maxLength) return false;
    if (_containsControlChars(email)) return false;
    final at = email.lastIndexOf('@');
    if (at <= 0 || at >= email.length - 1) return false;
    final local = email.substring(0, at);
    final domain = email.substring(at + 1);
    if (local.isEmpty || local.length > 64 || domain.isEmpty || domain.length > 253) {
      return false;
    }
    if (local.startsWith('.') || local.endsWith('.') || local.contains('..')) {
      return false;
    }
    for (var i = 0; i < local.length; i++) {
      final u = local.codeUnitAt(i);
      if (u <= 0x20 || u == 0x7F) return false;
      if (u == 0x22 || u == 0x28 || u == 0x29 || u == 0x2C || u == 0x3A ||
          u == 0x3B || u == 0x3C || u == 0x3E || u == 0x40 || u == 0x5B ||
          u == 0x5C || u == 0x5D) {
        return false;
      }
    }
    if (domain.startsWith('.') || domain.endsWith('.')) return false;
    final labels = domain.split('.');
    if (labels.length < 2) return false;
    for (var i = 0; i < labels.length; i++) {
      final label = labels[i];
      if (label.isEmpty || label.length > 63) return false;
      if (label.startsWith('-') || label.endsWith('-')) return false;
      final isTld = i == labels.length - 1;
      if (isTld && label.length < 2) return false;
      for (var j = 0; j < label.length; j++) {
        final u = label.codeUnitAt(j);
        final isAlpha = (u >= 0x41 && u <= 0x5A) || (u >= 0x61 && u <= 0x7A);
        final isDigit = u >= 0x30 && u <= 0x39;
        final isHyphen = u == 0x2D;
        if (isTld ? !isAlpha : (!isAlpha && !isDigit && !isHyphen)) {
          return false;
        }
      }
    }
    return true;
  }

  static VrAuthValidationResult validateFirstName(
    String raw, {
    VrAuthValidationPolicy policy = VrAuthValidationPolicy.neomAuth,
  }) {
    final name = raw.trim();
    if (name.isEmpty) {
      return const VrAuthValidationResult(
        code: VrAuthValidationCode.emptyFirstName,
        message: 'Escribe tu nombre.',
      );
    }
    if (_containsControlChars(name) ||
        (policy.disallowDigitsInName && _containsDigit(name))) {
      return const VrAuthValidationResult(
        code: VrAuthValidationCode.invalidFirstName,
        message: 'El nombre solo debe contener letras (sin números).',
      );
    }
    if (name.length < policy.nameMinLength) {
      return VrAuthValidationResult(
        code: VrAuthValidationCode.firstNameTooShort,
        message: 'El nombre debe tener al menos ${policy.nameMinLength} letras.',
      );
    }
    if (name.length > policy.nameMaxLength) {
      return VrAuthValidationResult(
        code: VrAuthValidationCode.firstNameTooLong,
        message: 'El nombre no puede superar ${policy.nameMaxLength} caracteres.',
      );
    }
    return const VrAuthValidationResult.ok();
  }

  static VrAuthValidationResult validateLastName(
    String raw, {
    VrAuthValidationPolicy policy = VrAuthValidationPolicy.neomAuth,
  }) {
    final name = raw.trim();
    if (name.isEmpty) {
      if (!policy.requireLastName) return const VrAuthValidationResult.ok();
      return const VrAuthValidationResult(
        code: VrAuthValidationCode.emptyLastName,
        message: 'Escribe tu apellido.',
      );
    }
    if (_containsControlChars(name) ||
        (policy.disallowDigitsInName && _containsDigit(name))) {
      return const VrAuthValidationResult(
        code: VrAuthValidationCode.invalidLastName,
        message: 'El apellido solo debe contener letras (sin números).',
      );
    }
    if (name.length < policy.nameMinLength) {
      return VrAuthValidationResult(
        code: VrAuthValidationCode.lastNameTooShort,
        message:
            'El apellido debe tener al menos ${policy.nameMinLength} letras.',
      );
    }
    if (name.length > policy.nameMaxLength) {
      return VrAuthValidationResult(
        code: VrAuthValidationCode.lastNameTooLong,
        message:
            'El apellido no puede superar ${policy.nameMaxLength} caracteres.',
      );
    }
    return const VrAuthValidationResult.ok();
  }

  static VrAuthValidationResult validateUsername(
    String raw, {
    VrAuthValidationPolicy policy = VrAuthValidationPolicy.neomAuth,
  }) {
    final username = raw.trim();
    if (username.isEmpty) {
      return const VrAuthValidationResult(
        code: VrAuthValidationCode.emptyUsername,
        message: 'Escribe tu nombre de usuario.',
      );
    }
    if (_containsControlChars(username) ||
        (policy.disallowNumericOnlyUsername && _isNumericOnly(username))) {
      return const VrAuthValidationResult(
        code: VrAuthValidationCode.invalidUsername,
        message: 'El usuario no puede ser solo números.',
      );
    }
    if (username.length < policy.usernameMinLength) {
      return VrAuthValidationResult(
        code: VrAuthValidationCode.usernameTooShort,
        message:
            'El usuario debe tener al menos ${policy.usernameMinLength} caracteres.',
      );
    }
    if (username.length > policy.usernameMaxLength) {
      return VrAuthValidationResult(
        code: VrAuthValidationCode.usernameTooLong,
        message:
            'El usuario no puede superar ${policy.usernameMaxLength} caracteres.',
      );
    }
    return const VrAuthValidationResult.ok();
  }

  static VrAuthValidationResult validateEmail(
    String raw, {
    VrAuthValidationPolicy policy = VrAuthValidationPolicy.neomAuth,
  }) {
    final email = raw.trim();
    if (email.isEmpty) {
      return const VrAuthValidationResult(
        code: VrAuthValidationCode.emptyEmail,
        message: 'Escribe tu correo electrónico.',
      );
    }
    if (!isValidEmail(email, maxLength: policy.maxEmailLength)) {
      return const VrAuthValidationResult(
        code: VrAuthValidationCode.invalidEmail,
        message: 'Escribe un correo electrónico con formato válido.',
      );
    }
    return const VrAuthValidationResult.ok();
  }

  static VrAuthValidationResult validatePassword(
    String password, {
    String? confirmPassword,
    VrAuthValidationPolicy policy = VrAuthValidationPolicy.neomAuth,
  }) {
    if (password.isEmpty) {
      return const VrAuthValidationResult(
        code: VrAuthValidationCode.emptyPassword,
        message: 'Escribe tu contraseña.',
      );
    }
    if (password.length < policy.passwordMinLength) {
      return VrAuthValidationResult(
        code: VrAuthValidationCode.passwordTooShort,
        message:
            'La contraseña debe tener al menos ${policy.passwordMinLength} caracteres.',
      );
    }
    if (password.length > policy.passwordMaxLength) {
      return VrAuthValidationResult(
        code: VrAuthValidationCode.passwordTooLong,
        message:
            'La contraseña debe tener máximo ${policy.passwordMaxLength} caracteres.',
      );
    }
    if (confirmPassword != null && password != confirmPassword) {
      return const VrAuthValidationResult(
        code: VrAuthValidationCode.passwordsDoNotMatch,
        message: 'Las contraseñas no coinciden.',
      );
    }
    return const VrAuthValidationResult.ok();
  }

  /// Validates a complete [VrAuthSignUpRequest] in the exact order enforced by
  /// `neom_auth`'s `SignUpController.validateInfo()`.
  static VrAuthValidationResult validateSignUp(
    VrAuthSignUpRequest request, {
    VrAuthValidationPolicy policy = VrAuthValidationPolicy.neomAuth,
  }) {
    final first = validateFirstName(request.firstName, policy: policy);
    if (!first.isValid) return first;

    final last = validateLastName(request.lastName, policy: policy);
    if (!last.isValid) return last;

    final user = validateUsername(request.username, policy: policy);
    if (!user.isValid) return user;

    final email = validateEmail(request.email, policy: policy);
    if (!email.isValid) return email;

    final pass = validatePassword(
      request.password,
      confirmPassword: request.confirmPassword,
      policy: policy,
    );
    if (!pass.isValid) return pass;

    if (policy.requireExplicitTermsConsent && !request.acceptedTerms) {
      return const VrAuthValidationResult(
        code: VrAuthValidationCode.termsNotAccepted,
        message: 'Debes aceptar los Términos y Condiciones para registrarte.',
      );
    }
    return const VrAuthValidationResult.ok();
  }

  /// Validates email & non-empty password for Sign-In.
  static VrAuthValidationResult validateSignIn({
    required String email,
    required String password,
    VrAuthValidationPolicy policy = VrAuthValidationPolicy.neomAuth,
  }) {
    final emailCheck = validateEmail(email, policy: policy);
    if (!emailCheck.isValid) return emailCheck;
    if (password.isEmpty) {
      return const VrAuthValidationResult(
        code: VrAuthValidationCode.emptyPassword,
        message: 'Escribe tu contraseña.',
      );
    }
    return const VrAuthValidationResult.ok();
  }
}

/// Configuration for the timed Guest-to-Registered-Account transition gate.
///
/// Users start in frictionless Guest Mode and explore freely; once
/// [gracePeriod] of active exploration elapses, the 3D Auth Modal prompts them
/// to register or sign in so their avatar, progress, and preferences persist.
class VrGuestTrialConfig {
  const VrGuestTrialConfig({
    this.gracePeriod = const Duration(minutes: 5),
    this.warningThreshold = const Duration(seconds: 60),
    this.enforceRegistrationOnExpiry = true,
    this.enabled = true,
    this.title = 'Guarda tu progreso en VRlizate',
    this.reasonMessage =
        'Tu sesión de invitado terminó. Crea tu cuenta o inicia sesión para '
            'guardar tu avatar, mundos visitados, progreso y preferencias.',
  });

  /// Active foreground guest time allowed before requiring registration.
  final Duration gracePeriod;

  /// Shows a subtle countdown pill when remaining guest time is at or below
  /// this threshold.
  final Duration warningThreshold;

  /// When `true` and the backend is ready, the 3D Auth Modal cannot be
  /// dismissed as guest once [gracePeriod] expires.
  final bool enforceRegistrationOnExpiry;

  /// Allows disabling the timer in benchmark/automated test runs.
  final bool enabled;

  final String title;
  final String reasonMessage;
}
