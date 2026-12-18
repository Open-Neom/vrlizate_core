import 'package:test/test.dart';
import 'package:vrlizate_core/vrlizate_core.dart';

void main() {
  group('VrEmxiModels', () {
    test('computes NUPALE sample page cap (40% up to 40 pages)', () {
      const policy = VrEmxiNupalePolicy.emxiDefault;
      expect(policy.dailyFreeSeconds, 600);
      expect(policy.samplePageLimitFor(20), 8); // ceil(8.0)
      expect(policy.samplePageLimitFor(50), 20);
      expect(policy.samplePageLimitFor(200), 40); // capped at 40
      expect(policy.samplePageLimitFor(1), 1);
    });

    test('parses VrEmxiBook and VrEmxiSocialPost cleanly', () {
      final book = VrEmxiBook.fromJson({
        'id': '33PRmoGZIhradNI4vFwm',
        'title': 'ARDE',
        'author': 'Quecha G',
        'pdfUrl': 'https://firebasestorage.googleapis.com/o/arde.pdf',
        'coverUrl': 'https://firebasestorage.googleapis.com/o/arde.jpg',
        'pageCount': 120,
        'genres': ['Poesía', 'Ficción'],
      });
      expect(book.title, 'ARDE');
      expect(book.genres, ['Poesía', 'Ficción']);

      final post = VrEmxiSocialPost.fromJson({
        'id': 'post1',
        'authorName': 'EMXI Lecturas',
        'caption': 'Reto Lector 2027',
        'mediaUrl': 'https://firebasestorage.googleapis.com/o/p.png',
        'likesCount': 12,
        'commentsCount': 4,
      });
      expect(post.displayImageUrl, post.mediaUrl);
      expect(post.likesCount, 12);

      const snap = VrEmxiPortalSnapshot(
        dailyReadSeconds: 125,
        policy: VrEmxiNupalePolicy.emxiDefault,
      );
      expect(snap.remainingSeconds, 475);
      expect(snap.formattedRemaining, '07:55');
      expect(snap.isTimeExhausted, isFalse);
    });
  });
}
