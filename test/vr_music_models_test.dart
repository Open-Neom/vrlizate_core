import 'package:test/test.dart';
import 'package:vrlizate_core/vrlizate_core.dart';

void main() {
  group('VrMusicModels', () {
    test('parses VrMusicFreemiumPolicy with defaults and bounds', () {
      final policy = VrMusicFreemiumPolicy.fromJson({
        'guestDailyLimitSec': 300,
        'freemiumDailyLimitSec': 3000,
        'tickSeconds': 8,
        'upgradeUrl': 'https://www.gigmeout.com/planes-de-suscripcion',
        'subscriptionName': 'Gig Music',
        'subscriptionPriceMxn': 80,
      });

      expect(policy.guestDailyLimitSec, 300);
      expect(policy.freemiumDailyLimitSec, 3000);
      expect(policy.tickSeconds, 8);
      expect(policy.subscriptionName, 'Gig Music');
      expect(policy.subscriptionPriceMxn, 80);
    });

    test('parses VrMusicTrack from Cloud Function payload and formats duration', () {
      final track = VrMusicTrack.fromJson({
        'id': 'bbyEzAjHFqu5WBjgTtxl',
        'title': 'Arena estelar',
        'artist': 'Serzen Montoya',
        'audioUrl': 'https://firebasestorage.googleapis.com/v0/b/gig-me-out.appspot.com/o/arena.mp3',
        'coverUrl': 'https://firebasestorage.googleapis.com/v0/b/gig-me-out.appspot.com/o/arena.jpg',
        'durationSec': 244,
        'genres': ['Ambient', 'Folk'],
        'isPublicDomain': false,
        'caseteEligible': true,
      });

      expect(track.displayDuration, '4:04');
      expect(track.genres, ['Ambient', 'Folk']);
      expect(track.toJson()['audioUrl'], track.audioUrl);
    });

    test('computes remaining countdown and progress fraction accurately', () {
      const track = VrMusicTrack(
        id: 't1',
        title: 'Cumbia del oriente',
        artist: 'GUARRO cumbia',
        audioUrl: 'https://example.com/cumbia.mp3',
        durationSec: 200,
      );

      final snapshot = const VrMusicDeckSnapshot(
        tracks: [track],
        currentIndex: 0,
        isPlaying: true,
        position: Duration(seconds: 50),
        duration: Duration(seconds: 200),
        trialStatus: VrMusicTrialStatus.guestActive,
        dailyUsedSeconds: 65,
        dailyLimitSeconds: 300,
      );

      expect(snapshot.currentTrack?.id, 't1');
      expect(snapshot.remainingSeconds, 235);
      expect(snapshot.formattedRemaining, '03:55');
      expect(snapshot.progressFraction, closeTo(0.25, 0.001));
      expect(snapshot.isTrialExhausted, isFalse);

      final exhausted = snapshot.copyWith(
        trialStatus: VrMusicTrialStatus.guestExhausted,
        dailyUsedSeconds: 310,
      );
      expect(exhausted.remainingSeconds, 0);
      expect(exhausted.formattedRemaining, '00:00');
      expect(exhausted.isTrialExhausted, isTrue);

      final unlimited = snapshot.copyWith(
        trialStatus: VrMusicTrialStatus.unlimited,
      );
      expect(unlimited.formattedRemaining, 'Ilimitado');
    });
  });
}
