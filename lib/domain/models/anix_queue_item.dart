import 'package:anix/domain/models/anix_thread.dart';
import 'package:anix/domain/models/social_user.dart';
import 'package:anix/domain/utils/json_reading.dart';
import 'package:anix/domain/utils/post_text.dart';
import 'package:anix/domain/utils/review_text.dart';

enum AniXQueueKind {
  /// A public thread to approve.
  thread('thread'),

  /// A reply to approve.
  post('post'),

  /// A private thread whose last word is not AniX's.
  message('message'),
  reportedThread('reported_thread'),
  reportedPost('reported_post');

  const AniXQueueKind(this.serverName);

  final String serverName;

  bool get isReport => this == reportedThread || this == reportedPost;
}

/// Something that waits for AniX, for who moderates.
class AniXQueueItem {
  const AniXQueueItem({
    required this.kind,
    required this.threadId,
    required this.title,
    required this.author,
    this.postId,
    this.type = AniXThreadType.other,
    this.isPrivate = false,
    this.blocks = const [],
    this.since = 0,
    this.reportId = 0,
    this.reasons = const [],
    this.notes = '',
  });

  final AniXQueueKind kind;
  final int threadId;

  /// The thread's.
  final String title;
  final SocialUserSummary author;

  /// The reply it is about; null when it is the thread.
  final int? postId;

  /// Of the thread; a reply doesn't say it.
  final AniXThreadType type;
  final bool isPrivate;
  final List<ReviewBlock> blocks;
  final int since;

  /// One of its reports, which answers for all of them.
  final int reportId;
  final List<AniXReportReason> reasons;

  /// What the ones who reported it wrote.
  final String notes;

  /// Tells it apart from the others that wait.
  String get key => '${kind.name}-${postId ?? threadId}';

  static AniXQueueItem? tryParse(Map<String, dynamic> json) {
    final kind = AniXQueueKind.values
        .where((kind) => kind.serverName == json.text('kind'))
        .firstOrNull;
    final id = json.integer('id');
    if (kind == null || id <= 0) return null;
    final isPost =
        kind == AniXQueueKind.post || kind == AniXQueueKind.reportedPost;
    final reasons = json.text('reasons').split(',');
    return AniXQueueItem(
      kind: kind,
      threadId: isPost ? json.integer('thread') : id,
      postId: isPost ? id : null,
      title: json.text(isPost ? 'thread_title' : 'title'),
      author: SocialUserSummary(
        id: 0,
        name: json.text('name'),
        avatarUrl: json.textOrNull('avatar'),
      ),
      type:
          AniXThreadType.values.asNameMap()[json.text('type')] ??
          AniXThreadType.other,
      isPrivate: json.flag('private'),
      blocks: parsePostText(json.text('text')),
      since: json.integer('since'),
      reportId: json.integer('report'),
      reasons: [
        for (final reason in AniXReportReason.values)
          if (reasons.contains(reason.name)) reason,
      ],
      notes: json.text('notes'),
    );
  }
}
