import 'package:anix/domain/models/forum_category.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/utils/media_list_query.dart';
import 'package:flutter/widgets.dart';
import 'package:solar_icons_flutter/solar_icons_flutter.dart';

/// Every icon the app shows, by meaning, from the Solar set: Linear for
/// actions and idle states, Bold for filled/selected ones. Widgets take
/// icons from here, never from `Icons`, so the set stays consistent.
abstract final class AppIcons {
  static const IconData add = SolarIconsLinear.add;
  static const IconData anime = SolarIconsLinear.tv;
  static const IconData apps = SolarIconsLinear.widget;
  static const IconData arrowUp = SolarIconsLinear.arrowUp;
  static const IconData battery = SolarIconsLinear.batteryLow;
  static const IconData bell = SolarIconsLinear.bell;
  static const IconData bellOff = SolarIconsLinear.bellOff;
  static const IconData bellOffOutline = SolarIconsLinear.bellOff;
  static const IconData bellOutline = SolarIconsLinear.bell;

  /// Settings > Anime & manga (titles, names, adult content).
  static const IconData animeMangaSettings = SolarIconsLinear.videoLibrary;
  static const IconData bookmarkFilled = SolarIconsBold.bookmark;
  static const IconData bookmarkOutline = SolarIconsLinear.bookmark;
  static const IconData bold = SolarIconsLinear.textBold;
  static const IconData bug = SolarIconsLinear.bug;
  static const IconData brokenImage = SolarIconsLinear.galleryRemove;
  static const IconData calendar = SolarIconsLinear.calendar;
  static const IconData hourglass = SolarIconsLinear.hourglass;
  static const IconData addCircleOutline = SolarIconsLinear.addCircle;
  static const IconData clapperboard = SolarIconsLinear.clapperboard;
  static const IconData flame = SolarIconsLinear.flame;
  static const IconData criticism = SolarIconsLinear.chatRoundDots;
  static const IconData customList = SolarIconsLinear.list;
  static const IconData cancel = SolarIconsLinear.closeCircle;
  static const IconData check = SolarIconsLinear.unread;
  static const IconData checkAll = SolarIconsLinear.checkRead;
  static const IconData checkCircle = SolarIconsBold.checkCircle;
  static const IconData checkCircleOutline = SolarIconsLinear.checkCircle;
  static const IconData chevronDown = SolarIconsLinear.altArrowDown;
  static const IconData chevronLeft = SolarIconsLinear.altArrowLeft;
  static const IconData chevronRight = SolarIconsLinear.altArrowRight;
  static const IconData chevronUp = SolarIconsLinear.altArrowUp;
  static const IconData clock = SolarIconsLinear.clockCircle;
  static const IconData close = SolarIconsLinear.closeCircle;
  static const IconData comment = SolarIconsLinear.chatRound;
  static const IconData company = SolarIconsLinear.buildings;
  static const IconData compare = SolarIconsLinear.transferHorizontal;
  static const IconData delete = SolarIconsLinear.trashBinMinimalistic;
  static const IconData download = SolarIconsLinear.download;
  static const IconData edit = SolarIconsLinear.pen2;
  static const IconData editImage = SolarIconsLinear.galleryEdit;
  static const IconData error = SolarIconsLinear.dangerCircle;
  static const IconData filters = SolarIconsLinear.tuning2;
  static const IconData findPeople = SolarIconsLinear.userCheck;
  static const IconData folder = SolarIconsLinear.folderOpen;
  static const IconData follow = SolarIconsLinear.userPlus;
  static const IconData follow2 = SolarIconsLinear.userPlus;
  static const IconData happy = SolarIconsLinear.smileCircle;
  static const IconData like = SolarIconsLinear.like;
  static const IconData likeFilled = SolarIconsBold.like;
  static const IconData dislike = SolarIconsLinear.dislike;
  static const IconData dislikeFilled = SolarIconsBold.dislike;
  static const IconData heart = SolarIconsBold.heart;
  static const IconData heartOutline = SolarIconsLinear.heart;
  static const IconData help = SolarIconsLinear.questionCircle;
  static const IconData history = SolarIconsLinear.history;
  static const IconData idea = SolarIconsLinear.lightbulb;
  static const IconData info = SolarIconsLinear.infoCircle;
  static const IconData italic = SolarIconsLinear.textItalic;
  static const IconData language = SolarIconsLinear.global;
  static const IconData link = SolarIconsLinear.linkMinimalistic;
  static const IconData lock = SolarIconsLinear.lockKeyhole;
  static const IconData login = SolarIconsLinear.login2;
  static const IconData logout = SolarIconsLinear.logout2;
  static const IconData mail = SolarIconsLinear.letter;
  static const IconData manga = SolarIconsLinear.book2;
  static const IconData mention = SolarIconsLinear.mentionCircle;
  static const IconData minus = SolarIconsLinear.minus;
  static const IconData minusCircleFilled = SolarIconsBold.minusCircle;
  static const IconData more = SolarIconsLinear.menuDots;
  static const IconData copy = SolarIconsLinear.copy;
  static const IconData movie = SolarIconsLinear.videoFrame;
  static const IconData navExplore = SolarIconsBold.compass;
  static const IconData navExploreOutline = SolarIconsLinear.compass;
  static const IconData navFeed = SolarIconsBold.documents;
  static const IconData navFeedOutline = SolarIconsLinear.documents;
  static const IconData navList = SolarIconsBold.bookmarkSquareMinimalistic;
  static const IconData navListOutline =
      SolarIconsLinear.bookmarkSquareMinimalistic;
  static const IconData neutral = SolarIconsLinear.expressionlessCircle;
  static const IconData noImage = SolarIconsLinear.galleryRemove;
  static const IconData offline = SolarIconsLinear.wiFiOff;
  static const IconData openExternal = SolarIconsLinear.squareArrowRightUp;
  static const IconData palette = SolarIconsLinear.palette2;
  static const IconData pauseCircle = SolarIconsLinear.pauseCircle;
  static const IconData pin = SolarIconsLinear.pin;
  static const IconData pinned = SolarIconsBold.pin;
  static const IconData person = SolarIconsLinear.user;
  static const IconData personFilled = SolarIconsBold.user;
  static const IconData play = SolarIconsBold.play;
  static const IconData playOutline = SolarIconsLinear.play;
  static const IconData playCircle = SolarIconsLinear.playCircle;
  static const IconData privacy = SolarIconsLinear.shieldCheck;
  static const IconData public = SolarIconsLinear.global;
  static const IconData radioOff = SolarIconsLinear.record;
  static const IconData radioOff2 = SolarIconsLinear.record;
  static const IconData radioOn = SolarIconsBold.checkCircle;
  static const IconData refresh = SolarIconsLinear.refresh;
  static const IconData replay = SolarIconsLinear.restart;
  static const IconData report = SolarIconsLinear.flag;
  static const IconData sad = SolarIconsLinear.sadCircle;
  static const IconData search = SolarIconsLinear.magnifier;
  static const IconData send = SolarIconsLinear.plain;
  static const IconData settings = SolarIconsLinear.settings;
  static const IconData share = SolarIconsLinear.share;
  static const IconData sortAlpha = SolarIconsLinear.sort;
  static const IconData sort = SolarIconsLinear.sortVertical;
  static const IconData sparkle = SolarIconsLinear.stars;
  static const IconData spoiler = SolarIconsLinear.eyeClosed;
  static const IconData star = SolarIconsBold.star;
  static const IconData starOutline = SolarIconsLinear.star;
  static const IconData studio = SolarIconsLinear.clapperboardText;
  static const IconData switchAccount = SolarIconsLinear.usersGroupRounded;
  static const IconData swap = SolarIconsLinear.transferVertical;
  static const IconData sync = SolarIconsLinear.refresh;
  static const IconData terms = SolarIconsLinear.documentText;
  static const IconData timelapse = SolarIconsLinear.stopwatch;
  static const IconData undo = SolarIconsLinear.undoLeft;
  static const IconData unfollow = SolarIconsLinear.userMinus;
  static const IconData block = SolarIconsLinear.userBlock;
  static const IconData uploadFile = SolarIconsLinear.fileSend;
  static const IconData xmlFile = SolarIconsLinear.fileText;
  static const IconData announcement = SolarIconsLinear.volumeLoud;
  static const IconData event = SolarIconsLinear.confetti;
  static const IconData game = SolarIconsLinear.gamepadMinimalistic;
  static const IconData lightNovel = SolarIconsLinear.bookMinimalistic;
  static const IconData music = SolarIconsLinear.musicNote;
  static const IconData news = SolarIconsLinear.notebook;
  static const IconData app = SolarIconsLinear.smartphone;
}

/// The icon of each way to order a list.
IconData listSortIcon(ListSortOption option) => switch (option) {
  ListSortOption.updated => AppIcons.clock,
  ListSortOption.recommended => AppIcons.sparkle,
  ListSortOption.score => AppIcons.starOutline,
  ListSortOption.completion => AppIcons.checkCircleOutline,
  ListSortOption.remaining => AppIcons.timelapse,
  ListSortOption.communityScore => AppIcons.public,
  ListSortOption.title => AppIcons.sortAlpha,
  ListSortOption.nextEpisode => AppIcons.calendar,
  ListSortOption.length => AppIcons.hourglass,
  ListSortOption.added => AppIcons.addCircleOutline,
  ListSortOption.release => AppIcons.clapperboard,
  ListSortOption.popularity => AppIcons.flame,
};

/// The icon of each list (All when null).
IconData listStatusIcon(MediaListStatus? status) => switch (status) {
  null => AppIcons.apps,
  MediaListStatus.current => AppIcons.playCircle,
  MediaListStatus.completed => AppIcons.checkCircleOutline,
  MediaListStatus.paused => AppIcons.pauseCircle,
  MediaListStatus.dropped => AppIcons.cancel,
  MediaListStatus.planning => AppIcons.bookmarkOutline,
  MediaListStatus.repeating => AppIcons.replay,
};

/// The icon of each category of AniList's forum.
IconData forumCategoryIcon(ForumCategory category) => switch (category) {
  ForumCategory.releases || ForumCategory.anime => AppIcons.anime,
  ForumCategory.news => AppIcons.news,
  ForumCategory.recommendations => AppIcons.sparkle,
  ForumCategory.forumGames || ForumCategory.gaming => AppIcons.game,
  ForumCategory.events => AppIcons.event,
  ForumCategory.manga => AppIcons.manga,
  ForumCategory.general => AppIcons.comment,
  ForumCategory.lightNovels ||
  ForumCategory.visualNovels => AppIcons.lightNovel,
  ForumCategory.music => AppIcons.music,
  ForumCategory.apps => AppIcons.app,
  ForumCategory.listCustomisation => AppIcons.palette,
  ForumCategory.siteFeedback => AppIcons.idea,
  ForumCategory.bugReports => AppIcons.bug,
  ForumCategory.announcements => AppIcons.announcement,
};
