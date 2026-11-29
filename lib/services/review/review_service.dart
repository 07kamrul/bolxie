import 'package:bloxie/core/constants/review_config.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:share_plus/share_plus.dart';

/// Asks the store for a rating. Implementations must never throw.
abstract interface class ReviewService {
  Future<void> requestReview();
}

/// Shares a score message. Implementations must never throw.
abstract interface class ShareService {
  Future<void> shareScore(int score);
}

class StoreReviewService implements ReviewService {
  @override
  Future<void> requestReview() async {
    try {
      final review = InAppReview.instance;
      if (await review.isAvailable()) await review.requestReview();
    } on Object {
      // A failed rating prompt must never affect gameplay.
    }
  }
}

class NoopReviewService implements ReviewService {
  @override
  Future<void> requestReview() async {}
}

class SharePlusShareService implements ShareService {
  @override
  Future<void> shareScore(int score) async {
    try {
      await SharePlus.instance.share(
        ShareParams(
          text:
              'I scored $score in Bloxie, the free block puzzle game! '
              'Can you beat it? ${ReviewConfig.shareUrl}',
        ),
      );
    } on Object {
      // Sharing is best-effort.
    }
  }
}

class NoopShareService implements ShareService {
  @override
  Future<void> shareScore(int score) async {}
}
