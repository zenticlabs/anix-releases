import 'package:anix/domain/models/anix_announcement.dart';
import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/domain/models/social_user.dart';
import 'package:anix/domain/utils/forum_comment_rows.dart';
import 'package:anix/domain/utils/json_reading.dart';
import 'package:anix/domain/utils/post_text.dart';
import 'package:anix/domain/utils/review_text.dart';

/// What someone tells AniX, by the server's names.
enum AniXThreadType {
  suggestion,
  problem,
  question,
  criticism,
  other;

  /// Whether it goes step by step until it is done; the rest is only answered.
  bool get hasSteps => steps.isNotEmpty;

  List<AniXProgress> get steps => switch (this) {
    suggestion => const [
      AniXProgress.received,
      AniXProgress.planned,
      AniXProgress.started,
      AniXProgress.done,
    ],
    problem => const [
      AniXProgress.received,
      AniXProgress.started,
      AniXProgress.done,
    ],
    question || criticism || other => const [],
  };

  /// Where AniX can take it: its steps, or out of the plans.
  List<AniXProgress> get choices =>
      hasSteps ? [...steps, AniXProgress.declined] : const [];
}

enum AniXPublication { waiting, published, refused }

enum AniXProgress { received, planned, started, done, declined, answered }

enum AniXRefusal {
  offTopic('off_topic'),
  duplicate('duplicate'),
  offensive('offensive'),
  other('other');

  const AniXRefusal(this.serverName);

  final String serverName;
}

enum AniXReportReason { spam, abuse, spoiler, other }

/// What someone is about to send; kept while they don't.
class AniXDraft {
  const AniXDraft({
    this.type = AniXThreadType.suggestion,
    this.title = '',
    this.text = '',
    this.isPrivate = false,
  });

  /// The longest the server takes.
  static const int titleLimit = 120;
  static const int textLimit = 4000;

  final AniXThreadType type;
  final String title;
  final String text;
  final bool isPrivate;

  bool get canSend => title.trim().isNotEmpty && text.trim().isNotEmpty;

  AniXDraft copyWith({
    AniXThreadType? type,
    String? title,
    String? text,
    bool? isPrivate,
  }) => AniXDraft(
    type: type ?? this.type,
    title: title ?? this.title,
    text: text ?? this.text,
    isPrivate: isPrivate ?? this.isPrivate,
  );
}

/// A thread of AniX's own forum. The lists leave [blocks] and [posts] out.
class AniXThread {
  const AniXThread({
    required this.id,
    required this.type,
    required this.title,
    required this.author,
    this.blocks = const [],
    this.isPrivate = false,
    this.publication = AniXPublication.published,
    this.refusal,
    this.refusalNote,
    this.progress = AniXProgress.received,
    this.isLocked = false,
    this.votes = 0,
    this.isVoted = false,
    this.isMine = false,
    this.isUnread = false,
    this.replyCount = 0,
    this.createdAt = 0,
    this.changedAt = 0,
    this.answerText = '',
    this.answer,
  });

  final int id;
  final AniXThreadType type;
  final String title;

  /// As they said when they wrote it: AniX's server checks no name.
  final SocialUserSummary author;
  final List<ReviewBlock> blocks;

  /// A conversation only its author and AniX see.
  final bool isPrivate;
  final AniXPublication publication;
  final AniXRefusal? refusal;
  final String? refusalNote;
  final AniXProgress progress;
  final bool isLocked;
  final int votes;
  final bool isVoted;
  final bool isMine;

  /// Something new its author hasn't seen.
  final bool isUnread;
  final int replyCount;
  final int createdAt;
  final int changedAt;

  /// The start of AniX's main answer, for a list.
  final String answerText;
  final AniXPost? answer;

  /// Whether it takes replies from who is not AniX.
  bool get isOpen => publication == AniXPublication.published && !isLocked;

  static AniXThread? tryParse(Map<String, dynamic> json) {
    final type = AniXThreadType.values.asNameMap()[json.text('type')];
    final publication = AniXPublication.values
        .asNameMap()[json.text('publication')];
    if (json.integer('id') <= 0 || type == null || publication == null) {
      return null;
    }
    final answer = json.objectOrNull('answer');
    return AniXThread(
      id: json.integer('id'),
      type: type,
      title: json.text('title'),
      author: _author(json),
      blocks: parsePostText(json.text('text')),
      isPrivate: json.flag('private'),
      publication: publication,
      refusal: _refusal(json),
      refusalNote: json.textOrNull('refusal_note'),
      progress:
          AniXProgress.values.asNameMap()[json.text('progress')] ??
          AniXProgress.received,
      isLocked: json.flag('locked'),
      votes: json.integer('votes'),
      isVoted: json.flag('voted'),
      isMine: json.flag('mine'),
      isUnread: json.flag('unread'),
      replyCount: json.integer('replies'),
      createdAt: json.integer('created_at'),
      changedAt: json.integer('changed_at'),
      answerText: plainReviewText(parsePostText(json.text('answer_text'))),
      answer: answer == null ? null : AniXPost.tryParse(answer),
    );
  }

  AniXThread withVote({required bool isVoted, required int votes}) =>
      AniXThread(
        id: id,
        type: type,
        title: title,
        author: author,
        blocks: blocks,
        isPrivate: isPrivate,
        publication: publication,
        refusal: refusal,
        refusalNote: refusalNote,
        progress: progress,
        isLocked: isLocked,
        votes: votes < 0 ? 0 : votes,
        isVoted: isVoted,
        isMine: isMine,
        isUnread: isUnread,
        replyCount: replyCount,
        createdAt: createdAt,
        changedAt: changedAt,
        answerText: answerText,
        answer: answer,
      );
}

/// A reply in AniX's forum. AniX's own ([isTeam]) have no name or picture.
class AniXPost {
  const AniXPost({
    required this.id,
    required this.author,
    this.parentId,
    this.blocks = const [],
    this.isTeam = false,
    this.isMine = false,
    this.publication = AniXPublication.published,
    this.refusal,
    this.refusalNote,
    this.likeCount = 0,
    this.isLiked = false,
    this.createdAt = 0,
  });

  final int id;
  final int? parentId;
  final SocialUserSummary author;
  final List<ReviewBlock> blocks;
  final bool isTeam;
  final bool isMine;
  final AniXPublication publication;
  final AniXRefusal? refusal;
  final String? refusalNote;
  final int likeCount;
  final bool isLiked;
  final int createdAt;

  static AniXPost? tryParse(Map<String, dynamic> json) {
    final publication = AniXPublication.values
        .asNameMap()[json.text('publication')];
    if (json.integer('id') <= 0 || publication == null) return null;
    return AniXPost(
      id: json.integer('id'),
      parentId: json.integerOrNull('parent'),
      author: _author(json),
      blocks: parsePostText(json.text('text')),
      isTeam: json.flag('team'),
      isMine: json.flag('mine'),
      publication: publication,
      refusal: _refusal(json),
      refusalNote: json.textOrNull('refusal_note'),
      likeCount: json.integer('likes'),
      isLiked: json.flag('liked'),
      createdAt: json.integer('created_at'),
    );
  }

  AniXPost withLike({required bool isLiked, required int count}) => AniXPost(
    id: id,
    parentId: parentId,
    author: author,
    blocks: blocks,
    isTeam: isTeam,
    isMine: isMine,
    publication: publication,
    refusal: refusal,
    refusalNote: refusalNote,
    likeCount: count < 0 ? 0 : count,
    isLiked: isLiked,
    createdAt: createdAt,
  );
}

SocialUserSummary _author(Map<String, dynamic> json) => SocialUserSummary(
  id: 0,
  name: json.text('name'),
  avatarUrl: json.textOrNull('avatar'),
);

AniXRefusal? _refusal(Map<String, dynamic> json) {
  final name = json.text('refusal');
  return AniXRefusal.values
      .where((refusal) => refusal.serverName == name)
      .firstOrNull;
}

/// The first page of AniX's forum.
class AniXForumHome {
  const AniXForumHome({
    this.announcement,
    this.counts = const {},
    this.latest = const [],
    this.mineCount = 0,
    this.unreadCount = 0,
    this.waitingCount = 0,
  });

  /// The newest one.
  final AniXAnnouncement? announcement;

  /// How many public threads each type has.
  final Map<AniXThreadType, int> counts;

  /// The ones AniX published or moved on last.
  final List<AniXThread> latest;
  final int mineCount;
  final int unreadCount;

  /// How much waits for AniX; only a phone that moderates hears of it.
  final int waitingCount;

  bool get isEmpty =>
      announcement == null &&
      latest.isEmpty &&
      counts.values.every((count) => count == 0);

  factory AniXForumHome.fromJson(Map<String, dynamic> json) => AniXForumHome(
    announcement: AniXAnnouncement.tryParse(json.object('announcement')),
    counts: {
      for (final type in AniXThreadType.values)
        type: json.object('counts').integer(type.name),
    },
    latest: aniXThreads(json, 'latest'),
    mineCount: json.object('mine').integer('count'),
    unreadCount: json.object('mine').integer('unread'),
    waitingCount: json.integer('waiting'),
  );
}

List<AniXThread> aniXThreads(Map<String, dynamic> json, String key) => [
  for (final thread in json.objects(key)) ?AniXThread.tryParse(thread),
];

/// The replies as a thread shows them: each under the one it answers, or by
/// itself when that one isn't there.
List<ForumCommentRow> aniXReplyRows(List<AniXPost> posts) {
  final ids = {for (final post in posts) post.id};
  final under = <int, List<AniXPost>>{};
  final first = <AniXPost>[];
  for (final post in posts) {
    final parent = post.parentId;
    // An answer is always newer than what it answers.
    parent != null && parent < post.id && ids.contains(parent)
        ? (under[parent] ??= []).add(post)
        : first.add(post);
  }
  ForumComment comment(AniXPost post) => ForumComment(
    id: post.id,
    user: post.isTeam
        ? const SocialUserSummary(id: 0, name: 'AniX')
        : post.author,
    blocks: post.blocks,
    isLiked: post.isLiked,
    likeCount: post.likeCount,
    createdAt: post.createdAt,
    replies: [for (final reply in under[post.id] ?? const []) comment(reply)],
  );
  return [for (final post in first) ...ForumCommentRow.of(comment(post))];
}

/// Someone the viewer no longer wants to read.
typedef AniXBlock = ({int id, String name, String? avatarUrl});

/// A thread with a page of its replies, oldest first.
typedef AniXThreadPosts = ({AniXThread thread, AniListPage<AniXPost> posts});
typedef AniXThreadPage = AniListPage<AniXThread>;

/// The viewer's threads with something new, AniX's announcements the phone
/// doesn't know yet and, to moderate, how much waits.
typedef AniXForumNews = ({
  List<AniXThread> threads,
  List<AniXAnnouncement> announcements,
  int waiting,
});
