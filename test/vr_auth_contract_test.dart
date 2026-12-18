import 'package:test/test.dart';
import 'package:vrlizate_core/vrlizate_core.dart';

void main() {
  group('VrAuth core contract models', () {
    test('VrAuthUser initials compute cleanly from name, username, or email', () {
      expect(
        const VrAuthUser(uid: '1', displayName: 'Emmanuel Montoya').initials,
        'EM',
      );
      expect(
        const VrAuthUser(uid: '2', displayName: '', username: 'serzen').initials,
        'SE',
      );
      expect(
        const VrAuthUser(uid: '3', displayName: '', email: 'vr@openneom.org').initials,
        'VR',
      );
      expect(
        const VrAuthUser(uid: '4', displayName: '').initials,
        'VR',
      );
    });

    test('VrAuthSessionSnapshot reflects authentication invariants', () {
      const guest = VrAuthSessionSnapshot.guest();
      expect(guest.isAuthenticated, isFalse);
      expect(guest.isGuest, isTrue);
      expect(guest.supports(VrAuthProvider.email), isTrue);

      const unconfigured = VrAuthSessionSnapshot.unconfigured(
        message: 'Offline mode',
      );
      expect(unconfigured.backendReady, isFalse);
      expect(unconfigured.isAuthenticated, isFalse);

      final signedIn = guest.copyWith(
        status: VrAuthStatus.authenticated,
        user: const VrAuthUser(
          uid: 'uid_42',
          displayName: 'Explorer',
          email: 'explorer@vrlizate.dev',
          provider: VrAuthProvider.google,
        ),
        revision: 1,
      );
      expect(signedIn.isAuthenticated, isTrue);
      expect(signedIn.isGuest, isFalse);
      expect(signedIn.user?.uid, 'uid_42');
    });

    test('VrAuthResult factories populate success and failure', () {
      const ok = VrAuthResult.ok(
        user: VrAuthUser(uid: 'u1', displayName: 'Neo'),
        message: 'Welcome',
      );
      expect(ok.success, isTrue);
      expect(ok.user?.displayName, 'Neo');

      const fail = VrAuthResult.failure('Invalid password', errorCode: 'wrong-password');
      expect(fail.success, isFalse);
      expect(fail.errorCode, 'wrong-password');
    });
  });
}
