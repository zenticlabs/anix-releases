import 'package:anix/domain/models/anix_queue_item.dart';
import 'package:anix/domain/models/anix_thread.dart';
import 'package:anix/l10n/app_localizations.dart';

/// Texts of AniX's own forum for its codes.
extension AniXThreadTypeLabels on AniXThreadType {
  String label(AppLocalizations l10n) => switch (this) {
    AniXThreadType.suggestion => l10n.aniXSuggestion,
    AniXThreadType.problem => l10n.aniXProblem,
    AniXThreadType.question => l10n.aniXQuestion,
    AniXThreadType.criticism => l10n.aniXCriticism,
    AniXThreadType.other => l10n.aniXOther,
  };

  /// For the list of them.
  String pluralLabel(AppLocalizations l10n) => switch (this) {
    AniXThreadType.suggestion => l10n.aniXSuggestions,
    AniXThreadType.problem => l10n.aniXProblems,
    AniXThreadType.question => l10n.aniXQuestions,
    AniXThreadType.criticism => l10n.aniXCriticisms,
    AniXThreadType.other => l10n.aniXOthers,
  };

  /// On the button that starts one.
  String verb(AppLocalizations l10n) => switch (this) {
    AniXThreadType.suggestion => l10n.aniXSuggest,
    AniXThreadType.problem => l10n.aniXTellProblem,
    AniXThreadType.question => l10n.aniXAskQuestion,
    AniXThreadType.criticism => l10n.aniXCriticize,
    AniXThreadType.other => l10n.aniXWrite,
  };

  /// "Private question".
  String kindLabel(AppLocalizations l10n, {required bool isPrivate}) =>
      isPrivate ? l10n.aniXPrivateKind(name) : l10n.aniXPublicKind(name);

  /// On the button that joins the ones who said the same.
  String tooLabel(AppLocalizations l10n) =>
      this == AniXThreadType.problem ? l10n.aniXHappensToo : l10n.aniXWantToo;
}

extension AniXThreadLabels on AniXThread {
  String stateLabel(AppLocalizations l10n) => switch (publication) {
    AniXPublication.waiting => l10n.aniXWaiting,
    AniXPublication.refused => l10n.aniXRefused,
    AniXPublication.published => progress.label(l10n, type),
  };

  String kindLabel(AppLocalizations l10n) =>
      type.kindLabel(l10n, isPrivate: isPrivate);

  String refusalText(AppLocalizations l10n) =>
      _refusalText(l10n, refusal, refusalNote);
}

extension AniXPostLabels on AniXPost {
  String refusalText(AppLocalizations l10n) =>
      _refusalText(l10n, refusal, refusalNote);
}

/// Why something was refused: what AniX wrote, or the reason it picked.
String _refusalText(
  AppLocalizations l10n,
  AniXRefusal? refusal,
  String? note,
) =>
    note ??
    switch (refusal) {
      AniXRefusal.offTopic => l10n.aniXRefusalOffTopic,
      AniXRefusal.duplicate => l10n.aniXRefusalDuplicate,
      AniXRefusal.offensive => l10n.aniXRefusalOffensive,
      AniXRefusal.other || null => l10n.aniXRefusalOther,
    };

extension AniXProgressLabels on AniXProgress {
  String label(AppLocalizations l10n, AniXThreadType type) {
    final isProblem = type == AniXThreadType.problem;
    return switch (this) {
      AniXProgress.received =>
        isProblem ? l10n.aniXProblemReceived : l10n.aniXProgressReceived,
      AniXProgress.planned => l10n.aniXProgressPlanned,
      AniXProgress.started =>
        isProblem ? l10n.aniXProblemStarted : l10n.aniXProgressStarted,
      AniXProgress.done =>
        isProblem ? l10n.aniXProblemDone : l10n.aniXProgressDone,
      AniXProgress.declined =>
        isProblem ? l10n.aniXProblemDeclined : l10n.aniXProgressDeclined,
      AniXProgress.answered => l10n.aniXProgressAnswered,
    };
  }
}

extension AniXRefusalLabels on AniXRefusal {
  /// For who refuses; its author reads [AniXThreadLabels.refusalText].
  String label(AppLocalizations l10n) => switch (this) {
    AniXRefusal.offTopic => l10n.aniXRefuseOffTopic,
    AniXRefusal.duplicate => l10n.aniXRefuseDuplicate,
    AniXRefusal.offensive => l10n.aniXRefuseOffensive,
    AniXRefusal.other => l10n.aniXRefuseOther,
  };
}

extension AniXQueueItemLabels on AniXQueueItem {
  /// "Public suggestion", "Reply" or "Reported: spam".
  String kindLabel(AppLocalizations l10n) => switch (kind) {
    AniXQueueKind.thread ||
    AniXQueueKind.message => type.kindLabel(l10n, isPrivate: isPrivate),
    AniXQueueKind.post => l10n.aniXQueueReply,
    AniXQueueKind.reportedThread ||
    AniXQueueKind.reportedPost => l10n.aniXQueueReport(
      reasons.map((reason) => reason.label(l10n)).join(', '),
    ),
  };
}

extension AniXReportReasonLabels on AniXReportReason {
  String label(AppLocalizations l10n) => switch (this) {
    AniXReportReason.spam => l10n.aniXReportSpam,
    AniXReportReason.abuse => l10n.aniXReportAbuse,
    AniXReportReason.spoiler => l10n.aniXReportSpoiler,
    AniXReportReason.other => l10n.aniXReportOther,
  };
}
