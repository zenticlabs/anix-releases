// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String timeAgoMinutes(int minutes) {
    return 'há $minutes min';
  }

  @override
  String timeAgoHours(int hours) {
    return 'há ${hours}h';
  }

  @override
  String timeAgoDays(int days) {
    return 'há ${days}d';
  }

  @override
  String deleteActivitiesQuestion(int count) {
    return 'Excluir $count atividades?';
  }

  @override
  String get deleteActivityQuestion => 'Excluir atividade?';

  @override
  String get deleteActivitiesExplanation =>
      'Essa ação remove as atividades selecionadas no AniList.';

  @override
  String get deleteActivityExplanation =>
      'Essa ação remove sua atividade no AniList.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Excluir';

  @override
  String get deleteCommentQuestion => 'Excluir comentário?';

  @override
  String get deleteCommentExplanation =>
      'Essa ação remove seu comentário no AniList.';

  @override
  String get tryAgain => 'Tentar novamente';

  @override
  String get repliesEmptyTitle => 'Nenhum comentário ainda';

  @override
  String get repliesEmptyMessage =>
      'Seja o primeiro a responder nesta atividade.';

  @override
  String get loadMoreComments => 'Carregar mais comentários';

  @override
  String get repliesSignInPrompt =>
      'Entre com sua conta AniList para comentar.';

  @override
  String get replyHint => 'Escreva um comentário...';

  @override
  String get sendComment => 'Enviar comentário';

  @override
  String get feedStatusPosted => 'Status publicado no AniList!';

  @override
  String get activityNotificationsOn => 'Notificações da atividade ativadas.';

  @override
  String get activityNotificationsOff =>
      'Notificações da atividade desativadas.';

  @override
  String get deleteOneActivityFailed => 'Não foi possível excluir 1 atividade.';

  @override
  String deleteActivitiesFailed(int count) {
    return 'Não foi possível excluir $count atividades.';
  }

  @override
  String get feedTitle => 'Feed';

  @override
  String get feedGuestTitle => 'Feed Social';

  @override
  String get feedGuestMessage =>
      'Entre com sua conta AniList para acompanhar o que seus amigos estão vendo e comparar perfis.';

  @override
  String get signInWithAniList => 'Entrar com AniList';

  @override
  String get feedLoadError => 'Erro ao carregar feed';

  @override
  String get feedEmptyTitle => 'Nenhuma atividade recente';

  @override
  String get feedEmptyMessage =>
      'Quando quem você segue atualizar uma lista ou postar, aparece aqui.';

  @override
  String get searchUsersTitle => 'Procurar usuários';

  @override
  String get searchUsersHint => 'Digite um @username no AniList...';

  @override
  String get searchUsersIntro =>
      'Busque pelo nome de usuário para visitar o perfil, seguir ou comparar gostos.';

  @override
  String get noUsersFound => 'Nenhum usuário encontrado.';

  @override
  String get you => 'Você';

  @override
  String get following => 'Seguindo';

  @override
  String animeOnListCount(int count) {
    return '$count animes na lista';
  }

  @override
  String get compare => 'Comparar';

  @override
  String get oneComment => '1 comentário';

  @override
  String commentsCount(int count) {
    return '$count comentários';
  }

  @override
  String get deleteActivity => 'Excluir atividade';

  @override
  String get deleteComment => 'Excluir comentário';

  @override
  String get findPeople => 'Procurar';

  @override
  String get activities => 'Atividades';

  @override
  String get close => 'Fechar';

  @override
  String get status => 'Status';

  @override
  String get muteActivity => 'Silenciar atividade';

  @override
  String get followActivity => 'Receber notificações desta atividade';

  @override
  String feedDeckRowEp(String range) {
    return 'Ep. $range';
  }

  @override
  String feedDeckRowCh(String range) {
    return 'Cap. $range';
  }

  @override
  String feedDeckShowActivities(int count) {
    return 'Mostrar $count atividades';
  }

  @override
  String get collapse => 'Recolher';

  @override
  String get feedNoFollowing =>
      'Você ainda não segue ninguém. Toque em + para buscar perfis no AniList.';

  @override
  String get watchingNow => 'Acompanhando agora';

  @override
  String get tryLoadMore => 'Tentar carregar mais';

  @override
  String get loadMore => 'Carregar mais';

  @override
  String get notifications => 'Notificações';

  @override
  String get cancelSelection => 'Cancelar seleção';

  @override
  String get oneSelected => '1 selecionada';

  @override
  String selectedCount(int count) {
    return '$count selecionadas';
  }

  @override
  String get statusHint => 'Escrever um status...';

  @override
  String get statusMinLength => 'Mín. 5 caracteres';

  @override
  String get publish => 'Publicar';

  @override
  String get signInToEditList =>
      'Entre com sua conta AniList para adicionar ou editar títulos.';

  @override
  String get invalidLink => 'Link inválido.';

  @override
  String get openOnAniList => 'Abrir no AniList';

  @override
  String get favoriteAdd => 'Adicionar aos favoritos';

  @override
  String get favoriteRemove => 'Remover dos favoritos';

  @override
  String get signInToFavorite =>
      'Entre com sua conta AniList para salvar favoritos.';

  @override
  String get whereToWatch => 'Onde assistir';

  @override
  String get whereToRead => 'Onde ler';

  @override
  String get linkLanguageArabic => 'Árabe';

  @override
  String get linkLanguageChinese => 'Chinês';

  @override
  String get linkLanguageEnglish => 'Inglês';

  @override
  String get linkLanguageFrench => 'Francês';

  @override
  String get linkLanguageGerman => 'Alemão';

  @override
  String get linkLanguageItalian => 'Italiano';

  @override
  String get linkLanguageJapanese => 'Japonês';

  @override
  String get linkLanguageKorean => 'Coreano';

  @override
  String get linkLanguagePortuguese => 'Português';

  @override
  String get linkLanguageSpanish => 'Espanhol';

  @override
  String get linkLanguageIndonesian => 'Indonésio';

  @override
  String get linkLanguageRussian => 'Russo';

  @override
  String get linkLanguageThai => 'Tailandês';

  @override
  String get linkLanguageVietnamese => 'Vietnamita';

  @override
  String get addToList => 'Adicionar à Lista';

  @override
  String get detailLoadError => 'Erro ao carregar detalhes';

  @override
  String get detailFollowingTitle => 'Quem você segue';

  @override
  String detailNextEpisode(int episode, String countdown) {
    return 'Episódio $episode lança em $countdown';
  }

  @override
  String get staff => 'Staff';

  @override
  String get detailRelations => 'Relações';

  @override
  String get detailRecommendations => 'Recomendações';

  @override
  String get synopsis => 'Sinopse';

  @override
  String get seeLess => 'Ver menos';

  @override
  String get readMore => 'Ler tudo';

  @override
  String get navList => 'Lista';

  @override
  String get navExplore => 'Explorar';

  @override
  String get navFeed => 'Feed';

  @override
  String get navProfile => 'Perfil';

  @override
  String savedToYourList(String title) {
    return '$title salvo na sua lista.';
  }

  @override
  String addToListFailed(String error) {
    return 'Erro ao adicionar à lista: $error';
  }

  @override
  String get switchUser => 'Trocar usuário';

  @override
  String get duoLoadError => 'Erro ao carregar comparação';

  @override
  String get activity => 'Atividade';

  @override
  String duoTabShared(int count) {
    return 'Em Comum ($count)';
  }

  @override
  String duoTabExclusive(int count) {
    return 'Exclusivos ($count)';
  }

  @override
  String get onYourList => 'Na sua lista';

  @override
  String get duoNoExclusiveTitle => 'Nenhum título exclusivo';

  @override
  String get duoNoExclusiveMessage =>
      'Todos os títulos deste usuário já estão na sua lista.';

  @override
  String duoSearchExclusiveHint(String name) {
    return 'Buscar nos exclusivos de @$name...';
  }

  @override
  String get duoFilterExclusive => 'Filtrar exclusivos';

  @override
  String get nothingFound => 'Nada encontrado';

  @override
  String get nothingFoundHint => 'Tente limpar os filtros ou ajustar a busca.';

  @override
  String get save => 'Salvar';

  @override
  String duoAffinityTitle(int percent) {
    return 'Afinidade: $percent%';
  }

  @override
  String get duoAffinityExplanation =>
      'Compara as notas de vocês (descontando quem é mais exigente), os gêneros, os títulos em comum e os favoritos.';

  @override
  String get duoScoreAlignment => 'Alinhamento nas notas (45%)';

  @override
  String duoScoreAlignmentDetail(int relative, int direct) {
    return 'Relativo: $relative% • Direto: $direct%';
  }

  @override
  String get duoGenreProfile => 'Perfil de gêneros (25%)';

  @override
  String get noData => 'Sem dados';

  @override
  String get duoActiveOverlap => 'Sobreposição ativa (20%)';

  @override
  String duoActiveOverlapDetail(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos ativos em comum',
      one: '1 título ativo em comum',
      zero: '$count títulos ativos em comum',
    );
    return '$_temp0';
  }

  @override
  String get duoCommitmentFavorites => 'Compromisso & favoritos (10%)';

  @override
  String duoSharedFavorites(int count) {
    return '$count favorito(s) em comum';
  }

  @override
  String get duoClashes => 'Choques (nota alta vs dropou)';

  @override
  String get duoSharedMean => 'Média em comum (escala 0–10)';

  @override
  String scoreVsScore(String mine, String theirs) {
    return '$mine vs $theirs';
  }

  @override
  String get watchingTogether => 'Vendo juntos';

  @override
  String get readingTogether => 'Lendo juntos';

  @override
  String get affinity => 'Afinidade';

  @override
  String get inCommon => 'Em comum';

  @override
  String get inScores => 'Nas notas';

  @override
  String get duoMostWatchedTogether => 'Mais vistos juntos: ';

  @override
  String get clear => 'Limpar';

  @override
  String get format => 'Formato';

  @override
  String get all => 'Todos';

  @override
  String get genre => 'Gênero';

  @override
  String get duoNoFiltersAvailable =>
      'Nenhum formato ou gênero disponível para esta lista.';

  @override
  String get applyFilters => 'Aplicar filtros';

  @override
  String get viewMode => 'Visualização';

  @override
  String get noScore => 'Sem nota';

  @override
  String duoCompletedWithTotal(int total, String unit) {
    return 'Completou ($total $unit)';
  }

  @override
  String get completed => 'Completou';

  @override
  String get planning => 'Planejando';

  @override
  String pausedProgress(int progress, String unit) {
    return 'Pausado • $progress $unit';
  }

  @override
  String droppedProgress(int progress, String unit) {
    return 'Dropado • $progress $unit';
  }

  @override
  String get duoNoSharedTitle => 'Nenhum título em comum';

  @override
  String get duoNoSharedMessage =>
      'Nenhum título em comum encontrado entre as listas.';

  @override
  String get duoSearchSharedHint => 'Buscar em comum...';

  @override
  String get duoFilterShared => 'Filtrar em comum';

  @override
  String get today => 'Hoje';

  @override
  String get tomorrow => 'Amanhã';

  @override
  String get weekdayMonShort => 'Seg';

  @override
  String get weekdayTueShort => 'Ter';

  @override
  String get weekdayWedShort => 'Qua';

  @override
  String get weekdayThuShort => 'Qui';

  @override
  String get weekdayFriShort => 'Sex';

  @override
  String get weekdaySatShort => 'Sáb';

  @override
  String get weekdaySunShort => 'Dom';

  @override
  String get calendar => 'Calendário';

  @override
  String get myList => 'Minha Lista';

  @override
  String get calendarLoadError => 'Erro ao carregar calendário';

  @override
  String get calendarNoFilteredReleases => 'Sem lançamentos filtrados';

  @override
  String get calendarNothingFromList =>
      'Nenhum anime da sua lista lança episódio neste dia.';

  @override
  String get calendarNothingScheduled =>
      'Nenhum episódio programado para este dia.';

  @override
  String get refresh => 'Atualizar';

  @override
  String get exploreTitle => 'Explorar';

  @override
  String get searchAnimeHint => 'Buscar anime...';

  @override
  String get searchMangaHint => 'Buscar mangá...';

  @override
  String get searchTitlesHint => 'Buscar anime e mangá...';

  @override
  String get mediaType => 'Tipo';

  @override
  String get filters => 'Filtros';

  @override
  String get sortAndFilter => 'Ordenar e filtrar';

  @override
  String get clearSearch => 'Limpar busca';

  @override
  String get couldNotLoad => 'Não foi possível carregar';

  @override
  String get trendingNow => 'Em alta agora';

  @override
  String seasonTitle(String season, int year) {
    return 'Temporada: $season $year';
  }

  @override
  String seasonName(String season, int year) {
    return '$season $year';
  }

  @override
  String becauseYouLiked(String title) {
    return 'Porque você gostou de $title';
  }

  @override
  String get previousSeason => 'Temporada anterior';

  @override
  String get nextSeason => 'Próxima temporada';

  @override
  String get searchThisList => 'Buscar nesta lista';

  @override
  String premieresOn(String date) {
    return 'Estreia $date';
  }

  @override
  String get topRated => 'Melhores avaliados';

  @override
  String get searchError => 'Erro na busca';

  @override
  String get noResults => 'Nenhum resultado';

  @override
  String get noResultsHint =>
      'Tente mudar os termos de busca ou remover alguns filtros.';

  @override
  String get sortBy => 'Ordenar por';

  @override
  String get genres => 'Gêneros';

  @override
  String get year => 'Ano';

  @override
  String get anyYear => 'Todos';

  @override
  String get applyFiltersTitle => 'Aplicar Filtros';

  @override
  String welcomeHi(String name) {
    return 'Oi, $name!';
  }

  @override
  String welcomeList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Trouxe seus $count títulos. Como quer ver?',
      one: 'Trouxe seu título. Como quer ver?',
      zero: 'Trouxe seus $count títulos. Como quer ver?',
    );
    return '$_temp0';
  }

  @override
  String get welcomeKeep => 'Ficou bom';

  @override
  String welcomeNew(String name) {
    return 'Boas-vindas, $name!';
  }

  @override
  String get welcomeNewMessage =>
      'Achou um que você já viu?\nToque nele e sua Lista começa.';

  @override
  String get welcomeGotIt => 'Entendi';

  @override
  String get welcomeFromMal => 'Vim do MyAnimeList';

  @override
  String get welcomeBar => 'E a barra aqui embaixo?';

  @override
  String get welcomeBarMessage => 'Dá para mudar depois nas configurações.';

  @override
  String get welcomeAlerts => 'Quer receber avisos?';

  @override
  String get welcomeAlertsMessage => 'Desligue os que não quiser.';

  @override
  String get welcomeAlertsEpisodes => 'Novos episódios';

  @override
  String get welcomeAlertsSeasons => 'Novas temporadas';

  @override
  String get welcomeAlertsSocial => 'Respostas e curtidas';

  @override
  String get welcomeAlertsOn => 'Ativar avisos';

  @override
  String get welcomeAlertsNotNow => 'Agora não';

  @override
  String get welcomeAlertsNone => 'Continuar sem avisos';

  @override
  String get welcomeSkip => 'Pular';

  @override
  String get listLayoutHeader => 'MINHA LISTA';

  @override
  String get scoreStyleHeader => 'ESTILO DAS NOTAS';

  @override
  String get navStyleHeader => 'BARRA INFERIOR';

  @override
  String get navStyleFloating => 'Flutuante';

  @override
  String get navStyleFixed => 'Fixa';

  @override
  String get onboardingTrack => 'Acompanhar';

  @override
  String get onboardingEpisodes => 'Episódios';

  @override
  String get onboardingCompare => 'Comparar';

  @override
  String get onboardingTrackTitle => 'Saiba sempre onde você parou.';

  @override
  String get onboardingTrackMessage =>
      'Acompanhe animes e mangás e continue direto no próximo episódio ou capítulo.';

  @override
  String get onboardingEpisodesTitle => 'Fique sabendo na hora que sair.';

  @override
  String get onboardingEpisodesMessage =>
      'Receba um aviso quando sair um episódio do que você está assistindo.';

  @override
  String get onboardingCompareTitle => 'Veja o quanto vocês combinam.';

  @override
  String get onboardingCompareMessage =>
      'Compare sua lista com a de um amigo e veja o que vocês têm em comum.';

  @override
  String onboardingDemoEpisodeOut(int episode) {
    return 'Saiu o episódio $episode';
  }

  @override
  String get onboardingDemoPair => 'Você e mika';

  @override
  String onboardingDemoInCommon(int count) {
    return '$count títulos em comum';
  }

  @override
  String get onboardingContinue => 'Continuar com o AniList';

  @override
  String get onboardingCreateAccount => 'Criar conta';

  @override
  String get onboardingJustBrowsing => 'Só dar uma olhada';

  @override
  String get favoriteInCommon => 'Favorito em comum';

  @override
  String favoritesCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString favoritos';
  }

  @override
  String get about => 'Sobre';

  @override
  String get mainWorks => 'Principais obras';

  @override
  String get voicedBy => 'Dublagem original';

  @override
  String get voiceRoles => 'Personagens dublados';

  @override
  String get importFromMal => 'Importar do MyAnimeList';

  @override
  String get malProfile => 'Perfil do MAL';

  @override
  String get xmlFile => 'Arquivo XML';

  @override
  String get malUserHint => 'Usuário ou link do MAL';

  @override
  String get search => 'Buscar';

  @override
  String get overwriteExisting => 'Sobrescrever existentes';

  @override
  String get approximateDates => 'Datas aproximadas quando vazias';

  @override
  String importCountTo(int count, String username) {
    return 'Importar $count para @$username';
  }

  @override
  String get selectXmlFile => 'Selecionar .xml ou .xml.gz';

  @override
  String get importSectionList => 'Lista';

  @override
  String importFavoritesButton(int count) {
    return 'Importar $count favoritos';
  }

  @override
  String get back => 'Voltar';

  @override
  String malProfileSummary(int anime, int manga, int favorites) {
    return '$anime animes • $manga mangás • $favorites favoritos';
  }

  @override
  String get changeMalProfile => 'Trocar perfil';

  @override
  String get suriAdviceBigList =>
      'Lista grande! Vai pelo site, que entra tudo de uma vez.';

  @override
  String get suriAdviceSmallList =>
      'Lista pequena: dá para importar aqui mesmo.';

  @override
  String get importHowLabel => 'Como importar a lista';

  @override
  String get importPathSiteTitle => 'Pelo site do AniList';

  @override
  String get importPathSiteBody =>
      'Entra tudo de uma vez. Você salva os arquivos e envia no site.';

  @override
  String get importPathRecommended => 'Recomendado';

  @override
  String get importPathAppTitle => 'Pelo app';

  @override
  String get importPathAppBody => 'Importa aqui mesmo, sem sair do app.';

  @override
  String importPathAppLimit(int limit, int count) {
    return 'Só para listas de até $limit itens. Esta tem $count.';
  }

  @override
  String get approximateDatesHint => 'Usa quando você adicionou no MAL';

  @override
  String get favoritesImportedHere => 'Importados aqui pelo app';

  @override
  String get continueOnSite => 'Continuar no site';

  @override
  String suriSiteFavoritesDone(int count) {
    return '$count favoritos importados! Agora é só enviar os arquivos no site.';
  }

  @override
  String get suriSiteReady => 'Agora é só enviar os arquivos no site.';

  @override
  String get siteStepSaveFiles => '1. Salve os arquivos';

  @override
  String get siteStepUpload => '2. Envie no importador';

  @override
  String get siteStepUploadHint =>
      'Entre na conta e escolha o arquivo de animes em Anime e o de mangás em Manga.';

  @override
  String get siteFileAnime => 'XML de animes';

  @override
  String get siteFileManga => 'XML de mangás';

  @override
  String siteFileEntries(int count) {
    return '$count itens';
  }

  @override
  String get xmlSaved => 'Salvo';

  @override
  String favoritesNewSelected(int selected, int total) {
    return '$selected de $total novos';
  }

  @override
  String get favoritesNoneNew => 'Nenhum novo';

  @override
  String suriAdviceApi(int count) {
    return '$count itens: dá para importar aqui mesmo.';
  }

  @override
  String suriAdviceXmlSite(int count) {
    return '$count itens! Envie este arquivo no site do AniList: entra tudo de uma vez.';
  }

  @override
  String get suriAdviceNoList =>
      'Nenhuma lista pública aqui, mas eu trago seus favoritos.';

  @override
  String get malSiteOpenImporter => 'Abrir importador do AniList';

  @override
  String get malXmlSaved => 'XML salvo. Envie-o no site do AniList.';

  @override
  String get malXmlSaveFailed => 'Não foi possível salvar o arquivo XML.';

  @override
  String importAnimeLabel(int count) {
    return 'Animes: $count';
  }

  @override
  String importMangaLabel(int count) {
    return 'Mangás: $count';
  }

  @override
  String importMalUser(String username) {
    return 'MAL: $username';
  }

  @override
  String get imported => 'Importados';

  @override
  String get skipped => 'Pulados';

  @override
  String get noMatch => 'Sem match';

  @override
  String get failures => 'Falhas';

  @override
  String get importCancelled => 'Importação cancelada';

  @override
  String get importInterrupted => 'Importação interrompida';

  @override
  String get importFinished => 'Importação concluída';

  @override
  String get lists => 'Listas';

  @override
  String get favorites => 'Favoritos';

  @override
  String detailsCount(int count) {
    return 'Detalhes ($count)';
  }

  @override
  String importNoMatchItem(String name) {
    return '• Sem match: $name';
  }

  @override
  String importFailedItem(String name) {
    return '• Falhou: $name';
  }

  @override
  String get newImport => 'Nova importação';

  @override
  String get done => 'Concluir';

  @override
  String favoriteAlreadySaved(String label) {
    return '$label • Já salvo';
  }

  @override
  String favoriteNoMatch(String label) {
    return '$label • Sem match';
  }

  @override
  String get anime => 'Animes';

  @override
  String get manga => 'Mangás';

  @override
  String get characters => 'Personagens';

  @override
  String get studios => 'Estúdios';

  @override
  String get noRecentActivities => 'Sem atividades recentes';

  @override
  String get noPublicActivityInFilter =>
      'Nenhuma atividade pública neste filtro.';

  @override
  String get noAnimeStats => 'Sem estatísticas de anime';

  @override
  String get noMangaStats => 'Sem estatísticas de mangá';

  @override
  String get noAnimeStatsMessage =>
      'Adicione animes à sua lista para ver suas estatísticas.';

  @override
  String get noMangaStatsMessage =>
      'Adicione mangás à sua lista para ver suas estatísticas.';

  @override
  String get malImportSynced => 'Importação do MAL sincronizada!';

  @override
  String get couldNotOpenBrowser => 'Não foi possível abrir no navegador.';

  @override
  String get profileTitle => 'Perfil';

  @override
  String get settings => 'Configurações';

  @override
  String get profileLoadError => 'Erro ao carregar perfil';

  @override
  String get overview => 'Visão Geral';

  @override
  String get stats => 'Stats';

  @override
  String get appearance => 'Aparência';

  @override
  String get importFromMalSubtitle => 'Listas, datas, favoritos e XML';

  @override
  String aboutApp(String appName) {
    return 'Sobre o $appName';
  }

  @override
  String versionLabel(String version) {
    return 'Versão $version';
  }

  @override
  String get signOut => 'Sair da Conta';

  @override
  String get leaveGuestMode => 'Sair do modo visitante';

  @override
  String get guestMode => 'Modo Visitante';

  @override
  String get dynamicCoverColor => 'Cor dinâmica por capa';

  @override
  String get dynamicCoverColorSubtitle =>
      'Adapta as cores da tela do anime à capa';

  @override
  String get unofficialClient => 'Cliente não oficial para AniList.';

  @override
  String get openAniListInBrowser => 'Abrir AniList no navegador';

  @override
  String connectionsTitle(String username) {
    return 'Conexões de @$username';
  }

  @override
  String followersCount(int count) {
    return 'Seguidores ($count)';
  }

  @override
  String followingCount(int count) {
    return 'Seguindo ($count)';
  }

  @override
  String get profileNotFound => 'Perfil não encontrado';

  @override
  String get monthJanShort => 'Jan';

  @override
  String get monthFebShort => 'Fev';

  @override
  String get monthMarShort => 'Mar';

  @override
  String get monthAprShort => 'Abr';

  @override
  String get monthMayShort => 'Mai';

  @override
  String get monthJunShort => 'Jun';

  @override
  String get monthJulShort => 'Jul';

  @override
  String get monthAugShort => 'Ago';

  @override
  String get monthSepShort => 'Set';

  @override
  String get monthOctShort => 'Out';

  @override
  String get monthNovShort => 'Nov';

  @override
  String get monthDecShort => 'Dez';

  @override
  String get yesterday => 'Ontem';

  @override
  String get noActivity => 'sem atividade';

  @override
  String get oneActivity => '1 atividade';

  @override
  String activitiesCount(int count) {
    return '$count atividades';
  }

  @override
  String get activityHistory => 'Histórico de Atividades';

  @override
  String recentActionsCount(int count) {
    return '$count ações recentes';
  }

  @override
  String get less => 'Menos';

  @override
  String get more => 'Mais';

  @override
  String get common => 'Comum';

  @override
  String get topGenres => 'Gêneros Principais';

  @override
  String get viewStats => 'Ver stats';

  @override
  String get guest => 'Visitante';

  @override
  String get profileGuestMessage =>
      'Entre com sua conta AniList para ver seu perfil, estatísticas e sincronizar suas listas.';

  @override
  String get followsYou => 'Segue você';

  @override
  String get blockUser => 'Bloquear';

  @override
  String get unblockUser => 'Desbloquear';

  @override
  String get blocked => 'Bloqueado';

  @override
  String blockUserQuestion(String name) {
    return 'Bloquear $name?';
  }

  @override
  String unblockUserQuestion(String name) {
    return 'Desbloquear $name?';
  }

  @override
  String get blockOnSiteExplanation =>
      'Isso é feito no site do AniList, com sua conta conectada lá: no perfil da pessoa, toque na setinha no canto superior esquerdo da capa.';

  @override
  String get report => 'Denunciar';

  @override
  String get reportPostQuestion => 'Denunciar esta publicação?';

  @override
  String get reportOnSiteExplanation =>
      'Isso é feito no site do AniList, com sua conta conectada lá: toque no texto da publicação e depois no ponto de exclamação (!) que aparece nela. Quem lê a denúncia são os moderadores do AniList.';

  @override
  String sinceYear(int year) {
    return 'Desde $year';
  }

  @override
  String get follow => 'Seguir';

  @override
  String get showLess => 'Mostrar menos';

  @override
  String get readFullBio => 'Ler bio completa';

  @override
  String get noStatsYet => 'Sem estatísticas registradas ainda.';

  @override
  String titlesUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'títulos',
      one: 'título',
      zero: 'títulos',
    );
    return '$_temp0';
  }

  @override
  String chaptersUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'capítulos',
      one: 'capítulo',
      zero: 'capítulos',
    );
    return '$_temp0';
  }

  @override
  String get titlesLower => 'títulos';

  @override
  String daysWithEpisodes(String count) {
    return 'dias ($count eps)';
  }

  @override
  String chaptersWithVolumes(String count) {
    return 'caps. ($count vols)';
  }

  @override
  String get meanScoreLower => 'nota média';

  @override
  String get friendScore => 'Nota do amigo';

  @override
  String get score => 'Nota';

  @override
  String get clearAll => 'Limpar tudo';

  @override
  String get listLoadError => 'Erro ao carregar lista';

  @override
  String get emptyList => 'Lista vazia';

  @override
  String get noTitlesMatchFilters =>
      'Nenhum título corresponde aos filtros atuais.';

  @override
  String get noTitlesInStatus => 'Nenhum título neste status.';

  @override
  String get clearFilters => 'Limpar filtros';

  @override
  String removeFilter(String filter) {
    return 'Remover $filter';
  }

  @override
  String get formats => 'Formatos';

  @override
  String get iLikedMore => 'Eu gostei mais';

  @override
  String get mostLikedMore => 'Maioria gostou mais';

  @override
  String youScore(String score) {
    return 'Você $score';
  }

  @override
  String avgScore(String score) {
    return 'Méd $score';
  }

  @override
  String get releaseYears => 'Anos de Lançamento';

  @override
  String get meanScore => 'Nota média';

  @override
  String get scoreDistribution => 'Distribuição de Notas';

  @override
  String get details => 'Detalhes';

  @override
  String get total => 'Total';

  @override
  String titlesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos',
      one: '1 título',
      zero: '$count títulos',
    );
    return '$_temp0';
  }

  @override
  String daysWatched(String count) {
    return '$count dias assistidos';
  }

  @override
  String chaptersRead(String count) {
    return '$count capítulos lidos';
  }

  @override
  String hoursAndEpisodes(String hours, String episodes) {
    return '$hours horas • $episodes episódios';
  }

  @override
  String volumesCompleted(String count) {
    return '$count volumes concluídos';
  }

  @override
  String get meanPerAnime => 'Média / anime';

  @override
  String get meanPerManga => 'Média / mangá';

  @override
  String get listStatus => 'Status da Lista';

  @override
  String get chapters => 'Capítulos';

  @override
  String showMoreCount(int count) {
    return 'Ver mais (+$count)';
  }

  @override
  String savedTitle(String title) {
    return 'Salvo: $title';
  }

  @override
  String get removeFromListQuestion => 'Remover da lista?';

  @override
  String removeFromListConfirm(String title) {
    return 'Deseja remover \"$title\" da sua lista do AniList?';
  }

  @override
  String get remove => 'Remover';

  @override
  String get removedFromList => 'Removido da sua lista.';

  @override
  String get episodesWatched => 'Episódios assistidos';

  @override
  String get chaptersReadLabel => 'Capítulos lidos';

  @override
  String get setEpisode => 'Definir episódio';

  @override
  String get setChapter => 'Definir capítulo';

  @override
  String get volumesRead => 'Volumes lidos';

  @override
  String get setVolume => 'Definir volume';

  @override
  String get rewatches => 'Rewatches';

  @override
  String get rereads => 'Releituras';

  @override
  String get personalNotesHint => 'Anotações pessoais (opcional)';

  @override
  String get privateEntry => 'Entrada privada (não aparece no feed)';

  @override
  String get removeFromList => 'Remover da lista';

  @override
  String get saveChanges => 'Salvar Alterações';

  @override
  String get ascending => 'Crescente';

  @override
  String get descending => 'Decrescente';

  @override
  String showTitlesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mostrar $count títulos',
      one: 'Mostrar 1 título',
      zero: 'Mostrar $count títulos',
    );
    return '$_temp0';
  }

  @override
  String movedTo(String title, String status) {
    return '$title movido para $status.';
  }

  @override
  String finishedLeftTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos já terminados',
      one: '1 título já terminado',
      zero: '$count títulos já terminados',
    );
    return '$_temp0';
  }

  @override
  String finishedLeftMessage(int count, String status) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ainda estão em $status',
      one: 'Ainda está em $status',
      zero: 'Ainda estão em $status',
    );
    return '$_temp0';
  }

  @override
  String finishedLeftAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Marcar como completos',
      one: 'Marcar como completo',
      zero: 'Marcar como completos',
    );
    return '$_temp0';
  }

  @override
  String get finishedLeftSheetTitle => 'Já terminados';

  @override
  String finishedLeftSheetHint(String status) {
    return 'Toque para deixar algum em $status.';
  }

  @override
  String get finishedLeftSheetNote =>
      'A data de término fica vazia: nada vai contar como terminado hoje.';

  @override
  String finishedLeftConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Marcar $count como completos',
      one: 'Marcar 1 como completo',
      zero: 'Marcar $count como completos',
    );
    return '$_temp0';
  }

  @override
  String get pickAtLeastOne => 'Escolha pelo menos um';

  @override
  String get pickAll => 'Marcar todos';

  @override
  String get pickNone => 'Desmarcar todos';

  @override
  String titlesMovedTo(int count, String status) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos movidos para $status.',
      one: '1 título movido para $status.',
      zero: '$count títulos movidos para $status.',
    );
    return '$_temp0';
  }

  @override
  String get undo => 'Desfazer';

  @override
  String nothingFoundFor(String query) {
    return 'Nada encontrado para \"$query\".';
  }

  @override
  String get viewAnimePage => 'Ver página do anime';

  @override
  String get viewMangaPage => 'Ver página do mangá';

  @override
  String get releasing => 'Em lançamento';

  @override
  String get comingSoon => 'Em breve';

  @override
  String get hiatus => 'Hiato';

  @override
  String get cancelled => 'Cancelado';

  @override
  String volumesSuffix(int count) {
    return ' • $count vol';
  }

  @override
  String get premieresSoon => 'Estreia em breve';

  @override
  String get enterValue => 'Informe um valor.';

  @override
  String get invalidNumber => 'Valor numérico inválido.';

  @override
  String maxAllowed(int max) {
    return 'Máximo permitido: $max.';
  }

  @override
  String get set => 'Definir';

  @override
  String get start => 'Iniciar';

  @override
  String get notificationPreferencesTitle => 'Preferências de Notificações';

  @override
  String get preferencesLoadError => 'Erro ao carregar preferências';

  @override
  String get animeAndMangaHeader => 'ANIMES E MANGÁS';

  @override
  String get notifNewEpisodes => 'Novos episódios no ar';

  @override
  String get notifNewEpisodesSubtitle =>
      'Avisar quando sair episódio de anime da sua lista';

  @override
  String get notifRelated => 'Novas temporadas e relacionados';

  @override
  String get notifRelatedSubtitle =>
      'Avisar quando anunciarem continuação, filme ou OVA de algo da sua lista';

  @override
  String get notifReplies => 'Respostas nas suas atividades';

  @override
  String get notifSubscribed => 'Atividades que você acompanha';

  @override
  String get notifSubscribedSubtitle => 'Atividades com o sino ativado no Feed';

  @override
  String get notifLikes => 'Curtidas';

  @override
  String get notifMentions => 'Menções (@você)';

  @override
  String get notifNewFollowers => 'Novos seguidores';

  @override
  String get allNotificationsRead =>
      'Todas as notificações marcadas como lidas.';

  @override
  String get markAllRead => 'Marcar todas como lidas';

  @override
  String get notificationPreferences => 'Preferências de notificações';

  @override
  String get notificationsLoadError => 'Erro ao carregar notificações';

  @override
  String get allCaughtUp => 'Tudo em dia';

  @override
  String get notificationsEmptyMessage =>
      'Quando houver novos episódios, respostas, curtidas ou seguidores, tudo aparece aqui.';

  @override
  String get retryShort => 'Tentar';

  @override
  String get timeAgoNow => 'agora';

  @override
  String errorRateLimited(int seconds) {
    return 'Limite de requisições do AniList atingido. Aguarde ${seconds}s.';
  }

  @override
  String rateLimitWaiting(int seconds) {
    return 'O AniList limita os acessos por minuto. Continuando em ${seconds}s…';
  }

  @override
  String get offlineShowingSaved => 'Sem internet. Mostrando dados salvos.';

  @override
  String get errorOffline =>
      'Sem conexão com a internet. Verifique sua rede e tente novamente.';

  @override
  String get errorTimeout =>
      'O AniList demorou muito para responder. Tente novamente.';

  @override
  String get errorUnreachable =>
      'Não foi possível conectar ao AniList no momento.';

  @override
  String get errorSessionExpired =>
      'Sessão expirada ou token inválido. Faça login novamente nas configurações.';

  @override
  String errorUnexpectedResponse(int status) {
    return 'Resposta inesperada do servidor (HTTP $status).';
  }

  @override
  String errorHttp(int status) {
    return 'Erro HTTP $status ao consultar o AniList.';
  }

  @override
  String get errorEmptyData => 'O AniList retornou dados vazios.';

  @override
  String errorApi(String detail) {
    return 'Erro na API do AniList: $detail';
  }

  @override
  String get errorApiGeneric => 'Erro na API do AniList.';

  @override
  String get errorEmailNotVerified =>
      'Verifique o e-mail da sua conta no AniList para publicar status.';

  @override
  String get errorPostingTooFast =>
      'Aguarde um pouco antes de publicar outro status.';

  @override
  String get errorSecureStorage =>
      'Não foi possível salvar suas credenciais com segurança no dispositivo.';

  @override
  String get errorSignOut =>
      'Não foi possível encerrar a sessão com segurança.';

  @override
  String get errorInvalidToken => 'Cole um token válido do AniList.';

  @override
  String get errorTokenAuth => 'Não foi possível autenticar esse token.';

  @override
  String get errorInvalidAccount => 'Conta AniList inválida.';

  @override
  String get errorSignInRequired =>
      'Entre com sua conta AniList para continuar.';

  @override
  String get errorAuthBrowser =>
      'Não foi possível abrir o navegador para login.';

  @override
  String get errorAuthInvalidResponse =>
      'Resposta de autenticação inválida do AniList.';

  @override
  String errorAuthDenied(String reason) {
    return 'Login cancelado ou recusado: $reason';
  }

  @override
  String get errorSaveEntry => 'Falha ao salvar entrada no AniList.';

  @override
  String get errorEntryChanged =>
      'Este título mudou na sua lista. Confira o que há nela agora e salve de novo.';

  @override
  String get errorRemoveEntry => 'Não foi possível remover este título.';

  @override
  String get errorMediaNotFound => 'Título não encontrado no AniList.';

  @override
  String get errorRequestFailed => 'Falha inesperada na requisição ao AniList.';

  @override
  String errorUserNotFound(String username) {
    return 'Usuário \"$username\" não encontrado.';
  }

  @override
  String get errorFollow => 'Não foi possível atualizar follow.';

  @override
  String get errorStatusEmpty => 'Escreva algo antes de publicar.';

  @override
  String errorStatusTooShort(String min) {
    return 'O status precisa ter pelo menos $min caracteres.';
  }

  @override
  String get errorStatusPost => 'Não foi possível publicar o status.';

  @override
  String get errorDeleteActivity => 'Não foi possível excluir a atividade.';

  @override
  String get errorLikeActivity => 'Não foi possível curtir a atividade.';

  @override
  String get errorSubscribe =>
      'Não foi possível atualizar a inscrição da atividade.';

  @override
  String get errorReplyEmpty => 'Digite um comentário antes de enviar.';

  @override
  String get errorReplyPost => 'Não foi possível publicar o comentário.';

  @override
  String get errorDeleteReply => 'Não foi possível excluir o comentário.';

  @override
  String get errorLikeReply => 'Não foi possível curtir o comentário.';

  @override
  String get errorCharacterNotFound => 'Personagem não encontrado.';

  @override
  String get errorStaffNotFound => 'Pessoa não encontrada.';

  @override
  String get errorUnexpected => 'Algo deu errado. Tente novamente.';

  @override
  String get malErrorEmptyXml => 'Arquivo XML vazio.';

  @override
  String get malErrorGzip => 'Não foi possível descompactar o arquivo .xml.gz.';

  @override
  String get malErrorInvalidXml =>
      'Arquivo XML inválido. Selecione uma exportação oficial do MyAnimeList.';

  @override
  String get malErrorUnrecognizedXml =>
      'Formato XML não reconhecido como exportação do MyAnimeList.';

  @override
  String get malErrorNoXmlEntries =>
      'Nenhuma entrada de anime ou mangá encontrada no arquivo XML.';

  @override
  String get malErrorOffline =>
      'Sem conexão com a internet ao acessar o MyAnimeList.';

  @override
  String get malErrorTimeout => 'O MyAnimeList demorou muito para responder.';

  @override
  String get malErrorPrivateOrNotFound =>
      'Lista privada ou usuário não encontrado no MyAnimeList.';

  @override
  String get malErrorPrivateList => 'Lista privada ou inválida no MyAnimeList.';

  @override
  String get malErrorProfileNotFound => 'Perfil não encontrado no MyAnimeList.';

  @override
  String get malErrorRateLimited =>
      'Limite de requisições do MyAnimeList atingido. Tente novamente em instantes.';

  @override
  String malErrorHttp(int status) {
    return 'Erro HTTP $status ao buscar lista no MyAnimeList.';
  }

  @override
  String get malErrorUnexpectedResponse =>
      'Resposta inesperada do MyAnimeList.';

  @override
  String get malErrorFavoritesUnavailable =>
      'Favoritos indisponíveis ou perfil não encontrado.';

  @override
  String malErrorFavoritesHttp(int status) {
    return 'Não foi possível carregar os favoritos do MyAnimeList (HTTP $status).';
  }

  @override
  String get malErrorInvalidUsername =>
      'Informe um usuário ou link válido do MyAnimeList.';

  @override
  String malErrorNothingAccessible(String username) {
    return 'Não foi possível acessar as listas nem os favoritos de \"$username\".';
  }

  @override
  String get malErrorNothingSelected =>
      'Selecione ao menos um item para importar.';

  @override
  String get mediaTypeAnime => 'Anime';

  @override
  String get mediaTypeManga => 'Mangá';

  @override
  String get seasonWinter => 'Inverno';

  @override
  String get seasonSpring => 'Primavera';

  @override
  String get seasonSummer => 'Verão';

  @override
  String get seasonFall => 'Outono';

  @override
  String get airingNow => 'Disponível';

  @override
  String get roleMain => 'Principal';

  @override
  String get roleSupporting => 'Secundário';

  @override
  String get roleBackground => 'Figurante';

  @override
  String get relationSequel => 'Sequência';

  @override
  String get relationPrequel => 'Prequel';

  @override
  String get relationAdaptation => 'Adaptação';

  @override
  String get relationSource => 'Obra Original';

  @override
  String get relationSideStory => 'História Paralela';

  @override
  String get relationSpinOff => 'Spin-off';

  @override
  String get relationAlternative => 'Alternativo';

  @override
  String get relationParent => 'Principal';

  @override
  String get relationSummary => 'Resumo';

  @override
  String get relationCharacter => 'Personagem';

  @override
  String get relationOther => 'Outro';

  @override
  String get relationCompilation => 'Compilação';

  @override
  String get relationContains => 'Contém';

  @override
  String get unitEpisodeShort => 'ep';

  @override
  String get unitChapterShort => 'cap';

  @override
  String get noSynopsis => 'Sem sinopse disponível.';

  @override
  String get formatTvShort => 'Curta';

  @override
  String get formatMovie => 'Filme';

  @override
  String get formatSpecial => 'Especial';

  @override
  String get formatMusic => 'Música';

  @override
  String get formatNovel => 'Light Novel';

  @override
  String get formatOneShot => 'One-shot';

  @override
  String get sourceOriginal => 'Original';

  @override
  String get sourceWebNovel => 'Web Novel';

  @override
  String get sourceVisualNovel => 'Visual Novel';

  @override
  String get sourceGame => 'Game';

  @override
  String get sourceNovel => 'Novel';

  @override
  String get sourceComic => 'HQ';

  @override
  String get sourceDoujinshi => 'Doujinshi';

  @override
  String get sourceLiveAction => 'Live Action';

  @override
  String get sourceMultimedia => 'Multimídia';

  @override
  String get sourcePictureBook => 'Ilustrado';

  @override
  String get sourceGameVn => 'Game / VN';

  @override
  String get otherPlural => 'Outros';

  @override
  String get mediaStatusFinished => 'Finalizado';

  @override
  String get mediaStatusReleasing => 'Em lançamento';

  @override
  String get mediaStatusNotYetReleased => 'Não Lançado';

  @override
  String get mediaStatusCancelled => 'Cancelado';

  @override
  String get mediaStatusHiatus => 'Em Hiato';

  @override
  String get unknown => 'Desconhecido';

  @override
  String get listStatusWatching => 'Assistindo';

  @override
  String get listStatusReading => 'Lendo';

  @override
  String get listStatusPlanning => 'Planejando';

  @override
  String get listStatusCompleted => 'Completos';

  @override
  String get listStatusPaused => 'Pausados';

  @override
  String get listStatusDropped => 'Dropados';

  @override
  String get listStatusRewatching => 'Reassistindo';

  @override
  String get listStatusRereading => 'Relendo';

  @override
  String get sortRecommended => 'Recomendados';

  @override
  String get sortCompletion => 'Conclusão';

  @override
  String get sortRemaining => 'Restantes';

  @override
  String get onThisDeviceHeader => 'NESTE APARELHO';

  @override
  String get aniListAccountHeader => 'SUA CONTA ANILIST';

  @override
  String get dataHeader => 'DADOS';

  @override
  String get aboutHeader => 'SOBRE';

  @override
  String get orderHeader => 'ORDEM';

  @override
  String get appLanguage => 'Idioma do app';

  @override
  String get defaultOrderAppValue => 'Padrão do app';

  @override
  String get defaultOrderCustomValue => 'Personalizada';

  @override
  String get scoresHeader => 'NOTAS';

  @override
  String get scoringSystem => 'Sistema de notas';

  @override
  String get scoreFormat100 => '100 pontos (75/100)';

  @override
  String get scoreFormat10Decimal => '10 pontos decimais (7.5/10)';

  @override
  String get scoreFormat10 => '10 pontos (7/10)';

  @override
  String get scoreFormat5 => '5 estrelas';

  @override
  String get scoreFormat3 => '3 carinhas';

  @override
  String get savedInAniListNote =>
      'Fica salvo na sua conta e vale também no site do AniList.';

  @override
  String get animeMangaSettings => 'Anime e mangá';

  @override
  String get titlesHeader => 'TÍTULOS';

  @override
  String get titleLanguage => 'Idioma dos títulos';

  @override
  String get titleLanguageRomaji => 'Romaji (Shingeki no Kyojin)';

  @override
  String get titleLanguageEnglish => 'Inglês (Attack on Titan)';

  @override
  String get titleLanguageNative => 'Japonês (進撃の巨人)';

  @override
  String get staffNames => 'Nomes de pessoas';

  @override
  String get staffNameRomajiWestern => 'Nome e sobrenome (Eren Yeager)';

  @override
  String get staffNameRomaji => 'Sobrenome e nome (Yeager Eren)';

  @override
  String get staffNameNative => 'Japonês (エレン・イェーガー)';

  @override
  String get contentHeader => 'CONTEÚDO';

  @override
  String get adultContent => 'Conteúdo adulto';

  @override
  String get adultContentSubtitle =>
      'Mostra títulos 18+ em todo o app. Suas listas sempre os incluem';

  @override
  String get advancedScoring => 'Notas avançadas';

  @override
  String get advancedScoringSubtitle =>
      'Uma nota por categoria; a geral é a média delas';

  @override
  String get advancedScoringUnsupported =>
      'Não funciona com estrelas nem carinhas';

  @override
  String get scoringCategories => 'Categorias';

  @override
  String get addCategory => 'Adicionar categoria';

  @override
  String get categoryName => 'Nome da categoria';

  @override
  String removeCategory(String name) {
    return 'Remover $name';
  }

  @override
  String get scoreByCategory => 'NOTA POR CATEGORIA';

  @override
  String categoriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categorias',
      one: '1 categoria',
      zero: 'Nenhuma categoria',
    );
    return '$_temp0';
  }

  @override
  String get savedOnDeviceNote => 'Fica salvo neste aparelho.';

  @override
  String get appearanceSubtitle => 'Notas, lista, barra de baixo';

  @override
  String get notificationsSubtitle => 'Episódios, temporadas, social';

  @override
  String get listsSubtitle => 'Sistema de notas, ordem';

  @override
  String get animeMangaSubtitle => 'Idioma dos títulos, nomes, etc.';

  @override
  String get listsSettings => 'Listas';

  @override
  String get defaultOrder => 'Ordem padrão';

  @override
  String get sortUpdated => 'Atualizado';

  @override
  String get sortYourScore => 'Sua nota';

  @override
  String get sortScore => 'Nota';

  @override
  String get sortAniListScore => 'Nota AniList';

  @override
  String get sortTitle => 'Título';

  @override
  String get filterAll => 'Todos';

  @override
  String get filterNewEpisodes => 'Com ep novo';

  @override
  String get filterReleasing => 'Em lançamento';

  @override
  String get filterFinished => 'Finalizados';

  @override
  String get filterNotYetReleased => 'Em breve';

  @override
  String get filterHiatus => 'Em hiato';

  @override
  String get viewModeDetailed => 'Detalhada';

  @override
  String get viewModeCompact => 'Compacta';

  @override
  String get viewModeGrid => 'Grade';

  @override
  String get scoreStyleMinimal => 'Minimalista';

  @override
  String get scoreStyleCompact => 'Compacto';

  @override
  String get scoreStyleRank => 'Rank';

  @override
  String get notifCategoryAll => 'Todas';

  @override
  String get notifCategoryActivity => 'Atividades';

  @override
  String get notifCategoryAiring => 'Episódios';

  @override
  String get notifCategoryFollows => 'Seguidores';

  @override
  String get notifCategoryMedia => 'Catálogo';

  @override
  String get duoFilterBothWatching => 'Assistindo juntos';

  @override
  String get duoFilterBothCompleted => 'Completos juntos';

  @override
  String get duoSortAgreement => 'Maior afinidade';

  @override
  String get duoSortDisagreement => 'Maior divergência';

  @override
  String get duoSortFriendScore => 'Nota do amigo';

  @override
  String get duoFilterCompleted => 'Completos';

  @override
  String get duoFilterHighScore => 'Nota ≥ 8';

  @override
  String get duoFilterCurrent => 'Em andamento';

  @override
  String get duoSortTopScore => 'Maior nota';

  @override
  String duoConfidenceHigh(int count) {
    return 'Alta confiança ($count notas em comum)';
  }

  @override
  String duoConfidenceMedium(int count) {
    return 'Confiança média ($count notas em comum)';
  }

  @override
  String get duoConfidenceLowOne => 'Estimativa inicial (1 nota em comum)';

  @override
  String duoConfidenceLow(int count) {
    return 'Estimativa inicial ($count notas em comum)';
  }

  @override
  String activityWatchedEp(String range) {
    return 'Assistiu ep. $range de ';
  }

  @override
  String activityWatchedEps(String range) {
    return 'Assistiu eps. $range de ';
  }

  @override
  String get activityWatched => 'Assistiu ';

  @override
  String activityReadCh(String range) {
    return 'Leu cap. $range de ';
  }

  @override
  String activityReadChs(String range) {
    return 'Leu caps. $range de ';
  }

  @override
  String get activityRead => 'Leu ';

  @override
  String get activityCompleted => 'Completou ';

  @override
  String get activityPlansToRead => 'Planeja ler ';

  @override
  String get activityPlansToWatch => 'Planeja ver ';

  @override
  String get activityDropped => 'Dropou ';

  @override
  String get activityPaused => 'Pausou ';

  @override
  String youAndFriend(String name) {
    return 'Você e $name';
  }

  @override
  String get notStartedYet => 'Vai começar';

  @override
  String youAndCount(int count) {
    return 'Você e mais $count';
  }

  @override
  String friendsCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString amigos',
      one: '1 amigo',
      zero: '0 amigos',
    );
    return '$_temp0';
  }

  @override
  String get feedFilterAll => 'Tudo';

  @override
  String get feedFilterLists => 'Listas';

  @override
  String get feedFilterPosts => 'Posts';

  @override
  String notifEpisodeOf(int episode) {
    return 'Episódio $episode de ';
  }

  @override
  String get notifNewEpisodeOf => 'Novo episódio de ';

  @override
  String get notifAired => ' já foi ao ar.';

  @override
  String get notifFollowing => ' começou a seguir você.';

  @override
  String get notifFollowRequest => ' enviou um pedido para seguir você.';

  @override
  String get notifFollowAccepted => ' aceitou seu pedido para seguir.';

  @override
  String get notifActivityReply => ' comentou na sua atividade.';

  @override
  String get notifActivityReplySubscribed =>
      ' comentou em uma atividade que você acompanha.';

  @override
  String get notifActivityLike => ' curtiu sua atividade.';

  @override
  String get notifActivityReplyLike => ' curtiu seu comentário.';

  @override
  String get notifActivityMention => ' mencionou você em uma atividade.';

  @override
  String get notifActivityMessage => ' enviou uma mensagem no seu perfil.';

  @override
  String get notifThreadMention => ' mencionou você no fórum.';

  @override
  String get notifThreadReply => ' respondeu você no fórum.';

  @override
  String get notifThreadSubscribed => ' comentou em um tópico que você segue.';

  @override
  String get notifThreadCommentLike => ' curtiu seu comentário no fórum.';

  @override
  String get notifThreadLike => ' curtiu seu tópico no fórum.';

  @override
  String get notifRelatedAdded => ' foi adicionado como obra relacionada.';

  @override
  String get notifDataChanged => ' teve dados atualizados no AniList.';

  @override
  String get notifMerged => ' recebeu uma mesclagem no catálogo.';

  @override
  String get notifDeleted => ' foi removido do catálogo do AniList.';

  @override
  String get notifGeneric => ' gerou uma notificação.';

  @override
  String get sortTrending => 'Em Alta';

  @override
  String get sortPopularity => 'Mais Populares';

  @override
  String get sortTopScore => 'Melhor Nota';

  @override
  String get sortNewest => 'Mais Recentes';

  @override
  String get oneActiveDayHint => '1 dia ativo • toque em um dia';

  @override
  String activeDaysHint(int count) {
    return '$count dias ativos • toque em um dia';
  }

  @override
  String get oneTitleIn => '1 título em ';

  @override
  String titlesIn(int count) {
    return '$count títulos em ';
  }

  @override
  String episodesShortValue(String value) {
    return '$value eps';
  }

  @override
  String chaptersShortValue(String value) {
    return '$value caps';
  }

  @override
  String get malStepQueryingMal => 'Consultando MyAnimeList...';

  @override
  String malStepFetchingAnimeList(String username) {
    return 'Buscando lista de animes de $username...';
  }

  @override
  String malStepFetchingMangaList(String username) {
    return 'Buscando lista de mangás de $username...';
  }

  @override
  String malStepFetchingAnimeCount(int count) {
    return 'Buscando animes ($count carregados)...';
  }

  @override
  String malStepFetchingMangaCount(int count) {
    return 'Buscando mangás ($count carregados)...';
  }

  @override
  String malStepFetchingFavorites(String username) {
    return 'Buscando favoritos de $username...';
  }

  @override
  String get malStepMatchingFavorites =>
      'Correlacionando favoritos no AniList...';

  @override
  String get malStepStarting => 'Iniciando importação...';

  @override
  String get malStepCheckingAnime => 'Verificando lista atual de animes...';

  @override
  String get malStepCheckingManga => 'Verificando lista atual de mangás...';

  @override
  String malStepWaitingRateLimit(int seconds) {
    return 'Aguardando limite do AniList (${seconds}s)...';
  }

  @override
  String malStepMappingAnime(int count) {
    return 'Mapeando $count IDs de animes...';
  }

  @override
  String malStepMappingManga(int count) {
    return 'Mapeando $count IDs de mangás...';
  }

  @override
  String get malStepImportingAnime => 'Importando animes...';

  @override
  String get malStepImportingManga => 'Importando mangás...';

  @override
  String malStepImportingAnimeCount(int count, int total) {
    return 'Importando animes ($count/$total)...';
  }

  @override
  String malStepImportingMangaCount(int count, int total) {
    return 'Importando mangás ($count/$total)...';
  }

  @override
  String malStepImportingFavoritesCount(int count, int total) {
    return 'Importando favoritos ($count/$total)...';
  }

  @override
  String zeroToMax(int max) {
    return '0 a $max';
  }

  @override
  String get followerSingular => 'seguidor';

  @override
  String get followersPlural => 'seguidores';

  @override
  String get followingLower => 'seguindo';

  @override
  String get detailsSectionHeader => 'DETALHES';

  @override
  String get socialSectionHeader => 'SOCIAL';

  @override
  String get signingInTitle => 'Vinculando sua conta';

  @override
  String get signingInMessage =>
      'Buscando seu perfil e suas listas no AniList.';

  @override
  String get goToExplore => 'Ir para Explorar';

  @override
  String nextEpisodeIn(int episode, String countdown) {
    return 'Ep. $episode em $countdown';
  }

  @override
  String nextEpisodeInDays(int days, int episode) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Ep. $episode em $days dias',
      one: 'Ep. $episode em 1 dia',
      zero: 'Ep. $episode em $days dias',
    );
    return '$_temp0';
  }

  @override
  String episodesToWatch(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episódios para ver',
      one: '1 episódio para ver',
      zero: '$count episódios para ver',
    );
    return '$_temp0';
  }

  @override
  String chaptersToRead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capítulos para ler',
      one: '1 capítulo para ler',
      zero: '$count capítulos para ler',
    );
    return '$_temp0';
  }

  @override
  String episodeReached(int number) {
    return 'Ep. $number';
  }

  @override
  String chapterReached(int number) {
    return 'Cap. $number';
  }

  @override
  String get language => 'Idioma';

  @override
  String get languageSystem => 'Sistema';

  @override
  String get languageEnglish => 'English';

  @override
  String get languagePortuguese => 'Português (Brasil)';

  @override
  String get languageSpanish => 'Español';

  @override
  String get recentSearches => 'Buscas recentes';

  @override
  String get removeRecentSearch => 'Remover do histórico';

  @override
  String seeAllResultsFor(String query) {
    return 'Ver todos os resultados para \"$query\"';
  }

  @override
  String get noSuggestionsHint =>
      'Nenhuma sugestão ainda: o AniList busca palavras inteiras, então termine a palavra ou veja todos os resultados.';

  @override
  String get suggestionsPausedHint =>
      'As sugestões estão em pausa por um momento, para poupar o limite de pedidos do AniList. Veja todos os resultados para buscar agora.';

  @override
  String addedToList(String title, String status) {
    return '$title foi para $status.';
  }

  @override
  String get episodeAlertsChannel => 'Episódios novos';

  @override
  String get episodeAlertsChannelDescription =>
      'Quando sai episódio de um anime que você está assistindo.';

  @override
  String episodeAlertBody(int episode) {
    return 'Episódio $episode saiu';
  }

  @override
  String get activityAlertsChannel => 'Atividade do AniList';

  @override
  String get activityAlertsChannelDescription =>
      'Respostas, curtidas, menções, seguidores e lançamentos da sua conta AniList.';

  @override
  String get phoneNotificationsBlocked =>
      'As notificações do AniX estão desligadas neste celular, então nenhuma destas chega nele.';

  @override
  String get phoneNotificationsAllow => 'Permitir';

  @override
  String get phoneNotificationsBattery =>
      'O Android pode segurar ou descartar esses avisos para economizar bateria. Libere o AniX em segundo plano para que eles sempre cheguem.';

  @override
  String get updateAvailableTitle => 'Atualização disponível';

  @override
  String updateVersion(String version) {
    return 'Versão $version';
  }

  @override
  String updateVersionWithSize(String version, String sizeMb) {
    return 'Versão $version · $sizeMb MB';
  }

  @override
  String updateDownloading(int percent) {
    return 'Baixando… $percent%';
  }

  @override
  String get updateLater => 'Depois';

  @override
  String get updateNow => 'Atualizar';

  @override
  String get updateErrorDownload =>
      'Não foi possível baixar a atualização. Tente de novo daqui a pouco.';

  @override
  String get updateErrorCorrupt => 'O download veio corrompido. Tente de novo.';

  @override
  String get copyText => 'Copiar texto';

  @override
  String get textCopied => 'Texto copiado';

  @override
  String get moreOptions => 'Mais opções';

  @override
  String get season => 'Temporada';

  @override
  String get anySeason => 'Todas';

  @override
  String get decrease => 'Diminuir';

  @override
  String get increase => 'Aumentar';

  @override
  String get startDate => 'Data de início';

  @override
  String get endDate => 'Data de término';

  @override
  String get clearDate => 'Limpar data';

  @override
  String get sortOrder => 'Ordem';

  @override
  String get sortLatest => 'Recentes';

  @override
  String get sortOldest => 'Antigos';

  @override
  String get sortBestFirst => 'Melhores antes';

  @override
  String get sortBestLast => 'Melhores no fim';

  @override
  String get sortHighest => 'Maiores';

  @override
  String get sortLowest => 'Menores';

  @override
  String get sortMost => 'Mais';

  @override
  String get sortFewest => 'Menos';

  @override
  String get sortAToZ => 'A a Z';

  @override
  String get sortZToA => 'Z a A';

  @override
  String get sortNextEpisode => 'Próx. episódio';

  @override
  String get sortLength => 'Duração';

  @override
  String get sortAdded => 'Adicionado';

  @override
  String get sortReleaseDate => 'Lançamento';

  @override
  String get sortByPopularity => 'Popularidade';

  @override
  String get sortFinishDate => 'Término';

  @override
  String get sortAniListScoreShort => 'Nota AniList';

  @override
  String get sortSooner => 'Antes';

  @override
  String get sortLater => 'Depois';

  @override
  String get sortShortest => 'Curtos';

  @override
  String get sortLongest => 'Longos';

  @override
  String get sortLeast => 'Menos';

  @override
  String get pickInclude => 'Incluir';

  @override
  String get pickExclude => 'Excluir';

  @override
  String pickedOut(String name) {
    return 'Sem $name';
  }

  @override
  String get pickModeHint => 'O que um toque faz';

  @override
  String get listEndMessage => 'Você chegou ao fim';

  @override
  String milestoneAnimeCompleted(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString animes concluídos!';
  }

  @override
  String milestoneMangaCompleted(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString mangás concluídos!';
  }

  @override
  String milestoneEpisodesWatched(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString episódios assistidos!';
  }

  @override
  String milestoneChaptersRead(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString capítulos lidos!';
  }

  @override
  String get editProfileImagesTitle => 'Avatar e banner';

  @override
  String get editProfileImagesBody =>
      'O AniList só permite trocar essas imagens pelo site. Salve por lá e volte ao app: seu perfil se atualiza sozinho.';

  @override
  String get editProfileImagesAction => 'Abrir configurações do AniList';

  @override
  String get activityThisWeek => 'Esta semana';

  @override
  String get activityLastWeek => 'Semana passada';

  @override
  String get activityEarlier => 'Antes';

  @override
  String activityUpdatesCount(int count) {
    return '$count atualizações';
  }

  @override
  String get duoSameScore => 'Mesma nota';

  @override
  String duoScoresApart(String gap) {
    return 'Discordam por $gap';
  }

  @override
  String duoScoreGap(String gap) {
    return 'Diferença de $gap';
  }

  @override
  String duoYouAnd(String name) {
    return 'Você e $name';
  }

  @override
  String get duoAffinityLabel => 'de afinidade';

  @override
  String get duoHowCalculated => 'Como é calculado';

  @override
  String get duoHoldToSave => 'segure um para salvar';

  @override
  String notifEpisodeRange(int first, int last) {
    return 'Episódios $first a $last';
  }

  @override
  String notifEpisodeCount(int count) {
    return '$count episódios';
  }

  @override
  String get notifEpisodesOfJoin => ' de ';

  @override
  String get notifAiredMany => ' já foram ao ar.';

  @override
  String notifCount(int count) {
    return '$count avisos';
  }

  @override
  String get notifUnread => 'Não lida';

  @override
  String notifEpisodeNumber(int episode) {
    return 'Episódio $episode';
  }

  @override
  String calendarEpisodeIn(int episode, String time) {
    return 'Ep. $episode · em $time';
  }

  @override
  String calendarEpisodeAired(int episode) {
    return 'Ep. $episode · já saiu';
  }

  @override
  String get calendarOnMyList => 'Na minha lista';

  @override
  String get statsMostWatched => 'O que você mais vê';

  @override
  String get statsMostRead => 'O que você mais lê';

  @override
  String get statsMostSeenOther => 'O que mais aparece';

  @override
  String get statsYouVsMost => 'Você × a maioria';

  @override
  String statsNameVsMost(String name) {
    return '$name × a maioria';
  }

  @override
  String get statsLikedMore => 'Gostou mais';

  @override
  String get statsLikedLess => 'Gostou menos';

  @override
  String get statsStudios => 'Estúdios';

  @override
  String get statsSource => 'Origem';

  @override
  String get statsLegendWatched => 'Quanto você vê';

  @override
  String get statsLegendRead => 'Quanto você lê';

  @override
  String get statsLegendLiked => 'Quanto você gosta';

  @override
  String get statsShareOfTotal => 'Parte de cada um no total';

  @override
  String get statsBubbleSize => 'Tamanho: títulos';

  @override
  String get statsHighestMean => 'A maior nota média';

  @override
  String get statsLowestMean => 'A menor nota média';

  @override
  String statsRankByTitles(int rank) {
    return '$rankº em títulos';
  }

  @override
  String get duoTasteTitle => 'Gosto de vocês';

  @override
  String get duoTasteCaption => '% da lista de cada um';

  @override
  String get duoTasteSimilar => 'Parecidos aqui';

  @override
  String get duoTasteMoreYours => 'Mais presente na sua lista';

  @override
  String duoTasteMoreTheirs(String name) {
    return 'Mais presente na lista de $name';
  }

  @override
  String get duoSideBySide => 'Lado a lado';

  @override
  String get duoHoursWatched => 'Horas assistidas';

  @override
  String get duoEpisodes => 'Episódios';

  @override
  String get duoVolumes => 'Volumes';

  @override
  String get duoTitles => 'Títulos';

  @override
  String get duoScoresTitle => 'Como vocês dão notas';

  @override
  String get duoScoresCaption => '% das notas de cada um';

  @override
  String duoScoreName(int score) {
    return 'Nota $score';
  }

  @override
  String duoYouStricter(String mine, String name, String theirs) {
    return 'Você é mais exigente: sua média é $mine, a de $name é $theirs';
  }

  @override
  String duoNameStricter(String name, String theirs, String mine) {
    return '$name é mais exigente: média $theirs, a sua é $mine';
  }

  @override
  String duoSimilarStrictness(String mine, String name, String theirs) {
    return 'Exigência parecida: sua média é $mine, a de $name é $theirs';
  }

  @override
  String get duoDisagreeTitle => 'Onde vocês discordam';

  @override
  String get duoYouLikedMore => 'Você gostou mais';

  @override
  String duoNameLikedMore(String name) {
    return '$name gostou mais';
  }

  @override
  String statsShareOfList(int percent) {
    return '$percent% da lista';
  }

  @override
  String statsShareOfScores(int percent) {
    return '$percent% das notas';
  }

  @override
  String get statsPeakYear => 'O ano com mais títulos';

  @override
  String get statsHoursLower => 'horas';

  @override
  String get seeAll => 'Ver tudo';

  @override
  String get statsHours => 'Horas';

  @override
  String timeAgoDaysRange(int from, int to) {
    return 'há $from–${to}d';
  }

  @override
  String timeAgoHoursRange(int from, int to) {
    return 'há $from–${to}h';
  }

  @override
  String feedDeckAnimeCount(int count) {
    return '$count animes';
  }

  @override
  String feedDeckMangaCount(int count) {
    return '$count mangás';
  }

  @override
  String feedDeckTitleCount(int count) {
    return '$count títulos';
  }

  @override
  String feedDeckTitles(String first, String second, int count) {
    return '$first, $second e mais $count';
  }

  @override
  String get feedTabAll => 'Todos';

  @override
  String get feedTabFriends => 'Amigos';

  @override
  String get feedDeckWatched => 'Assistiu episódios de ';

  @override
  String get feedDeckRead => 'Leu capítulos de ';

  @override
  String get giveScore => 'Dar nota';

  @override
  String countToWatch(int count) {
    return '$count para ver';
  }

  @override
  String rewatchedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'revisto $count vezes',
      one: 'revisto 1 vez',
      zero: 'revisto $count vezes',
    );
    return '$_temp0';
  }

  @override
  String rereadTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'relido $count vezes',
      one: 'relido 1 vez',
      zero: 'relido $count vezes',
    );
    return '$_temp0';
  }

  @override
  String get markNextEpisode => 'Marcar o próximo episódio como visto';

  @override
  String get markNextChapter => 'Marcar o próximo capítulo como lido';

  @override
  String get viewModeSection => 'Exibição';

  @override
  String get pickTapHint => 'Toque para incluir, de novo para esconder';

  @override
  String get searchTagsHint => 'Buscar tag';

  @override
  String get loadingTags => 'Carregando…';

  @override
  String get searchGenresHint => 'Buscar gênero';

  @override
  String withoutGenre(String genre) {
    return 'sem $genre';
  }

  @override
  String get yearSingle => 'Um ano';

  @override
  String get yearSince => 'Desde';

  @override
  String get yearBetween => 'Entre';

  @override
  String get postingRulesTitle => 'Antes de publicar';

  @override
  String get postingRulesMessage =>
      'O que você escreve vai para o AniList e qualquer pessoa pode ver. Nada de assédio, ódio, ameaças, conteúdo sexual, spam ou algo ilegal.';

  @override
  String get acceptTerms => 'Aceitar os termos e continuar';

  @override
  String get termsOfUse => 'Termos de uso';

  @override
  String get privacyPolicy => 'Política de privacidade';

  @override
  String get contactDeveloper => 'Contato';

  @override
  String get malExportHint =>
      'Exporte sua lista no MyAnimeList (Settings > Export) e escolha o arquivo aqui.';

  @override
  String get duoShare => 'Compartilhar comparação';

  @override
  String get duoCardStyleSuri => 'Com a Suri';

  @override
  String get duoCardStyleFaces => 'Fotos';

  @override
  String get duoCardStyleCover => 'Capa';

  @override
  String get duoCardStyleScoreboard => 'Placar';

  @override
  String get shareImage => 'Compartilhar imagem';

  @override
  String get shareImageFailed =>
      'Não deu para compartilhar a imagem. Tente de novo.';

  @override
  String duoCardImageLabel(String me, String friend, int percent) {
    return '$me e $friend: $percent% de afinidade';
  }

  @override
  String duoCardNames(String me, String friend) {
    return '$me e $friend';
  }

  @override
  String duoCardInCommon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos em comum',
      one: '1 título em comum',
      zero: '$count títulos em comum',
    );
    return '$_temp0';
  }

  @override
  String get duoCardAffinity => 'Afinidade';

  @override
  String get duoTierSoulmates => 'Almas gêmeas';

  @override
  String get duoTierNearlySame => 'Gosto quase igual';

  @override
  String get duoTierGoodMatch => 'Combinam bem';

  @override
  String get duoTierHalfway => 'Meio a meio';

  @override
  String get duoTierApartAnime => 'Cada um no seu anime';

  @override
  String get duoTierApartManga => 'Cada um no seu mangá';

  @override
  String get duoCardLoved => 'Os dois amam';

  @override
  String get duoCardAgreed => 'Pelo menos nisto concordam';

  @override
  String get duoCardShared => 'Na lista dos dois';

  @override
  String duoCardSameScore(String score) {
    return 'Nota $score dos dois';
  }

  @override
  String duoCardScores(String mine, String friend) {
    return 'Notas $mine e $friend';
  }

  @override
  String get duoCardFight => 'Aqui dá briga';

  @override
  String duoCardGave(String me, String mine, String friend, String theirs) {
    return '$me deu $mine, $friend deu $theirs';
  }

  @override
  String get duoCardNoFight => 'Nenhuma nota para brigar';

  @override
  String get duoCardTagline => 'Comparação do AniList';

  @override
  String yearCardOpen(String year) {
    return 'Seu $year em imagens';
  }

  @override
  String get yearCardOpenHint => 'Veja e compartilhe o que você terminou';

  @override
  String get yearCardStylePoster => 'Pôster';

  @override
  String get yearCardStylePodium => 'Pódio';

  @override
  String get yearCardStyleMonths => 'Meses';

  @override
  String get yearCardStyleNumbers => 'Números';

  @override
  String yearCardMine(String year) {
    return 'Meu $year';
  }

  @override
  String yearCardPodium(String year) {
    return 'Meu pódio\nde $year';
  }

  @override
  String yearCardCovers(String year) {
    return '$year em capas';
  }

  @override
  String yearCardOf(String name, String year) {
    return 'O $year de $name';
  }

  @override
  String yearCardFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'títulos terminados',
      one: 'título terminado',
      zero: 'títulos terminados',
    );
    return '$_temp0';
  }

  @override
  String yearCardTitles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'títulos',
      one: 'título',
      zero: 'títulos',
    );
    return '$_temp0';
  }

  @override
  String get yearCardOfAnime => 'de anime';

  @override
  String yearCardHoursOfAnime(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'horas de anime',
      one: 'hora de anime',
      zero: 'horas de anime',
    );
    return '$_temp0';
  }

  @override
  String yearCardChapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'capítulos',
      one: 'capítulo',
      zero: 'capítulos',
    );
    return '$_temp0';
  }

  @override
  String yearCardInMonth(String month) {
    return 'em $month';
  }

  @override
  String yearCardAboutDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cerca de $count dias',
      one: 'cerca de um dia inteiro',
      zero: 'menos de um dia',
    );
    return '$_temp0';
  }

  @override
  String yearCardAnimeAndManga(int anime, int manga) {
    return '$anime de anime, $manga de mangá';
  }

  @override
  String get yearCardOnlyAnime => 'tudo anime';

  @override
  String get yearCardOnlyManga => 'tudo mangá';

  @override
  String get yearCardFavorite => 'O favorito do ano';

  @override
  String get yearCardHighlight => 'Um destaque do ano';

  @override
  String yearCardScore(String score) {
    return 'Nota $score';
  }

  @override
  String yearCardGenre(String genre) {
    return 'Gênero do ano: $genre';
  }

  @override
  String yearCardBusiest(String month) {
    return 'O mês mais cheio: $month';
  }

  @override
  String yearCardMoreChapters(String count) {
    return 'E mais $count capítulos lidos';
  }

  @override
  String yearCardNext(String year) {
    return 'Que venha $year';
  }

  @override
  String yearCardImageLabel(String name, int count, String year) {
    return '$name: $count títulos terminados em $year';
  }

  @override
  String get yearCardShowSuri => 'Mostrar a Suri';

  @override
  String seriesSeasons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count temporadas',
      one: '1 temporada',
      zero: '0 temporadas',
    );
    return '$_temp0';
  }

  @override
  String seriesEpisodes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episódios',
      one: '1 episódio',
      zero: '0 episódios',
    );
    return '$_temp0';
  }

  @override
  String seriesSeason(int number) {
    return '$numberª temporada';
  }

  @override
  String seriesSeasonPart(int number, int part) {
    return '$numberª temporada, parte $part';
  }

  @override
  String get seriesFavorite => 'Sua preferida';

  @override
  String seriesYears(int from, int to) {
    return '$from a $to';
  }

  @override
  String mediaYourScore(String score) {
    return 'Sua nota $score';
  }

  @override
  String get mediaNotStarted => 'Ainda não começou';

  @override
  String get mediaWatchedAll => 'Você viu tudo';

  @override
  String get mediaReadAll => 'Você leu tudo';

  @override
  String mediaFinishedOn(String date) {
    return 'Terminado em $date';
  }

  @override
  String premieresInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Estreia em $count dias',
      one: 'Estreia amanhã',
      zero: 'Estreia hoje',
    );
    return '$_temp0';
  }

  @override
  String episodesUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'episódios',
      one: 'episódio',
      zero: 'episódios',
    );
    return '$_temp0';
  }

  @override
  String get mediaAdd => 'Adicionar';

  @override
  String get mediaWantToWatch => 'Quero ver';

  @override
  String get mediaWantToRead => 'Quero ler';

  @override
  String get mediaRewatch => 'Rever';

  @override
  String get mediaReread => 'Reler';

  @override
  String get mediaStudio => 'Estúdio';

  @override
  String get entryEditAll => 'Editar tudo';

  @override
  String get entryEditAllHint => 'Datas, anotações, privacidade e remover';

  @override
  String get entryRemoveScore => 'Tirar a nota';

  @override
  String get seriesNotOnList => 'Fora da sua lista';

  @override
  String get seriesPlan => 'Planejar';

  @override
  String get seriesExtras => 'Mais desta série';

  @override
  String get reviews => 'Reviews';

  @override
  String reviewLikes(int likes, int total) {
    return '$likes de $total gostaram';
  }

  @override
  String get reviewSpoiler => 'Spoiler, toque para ver';

  @override
  String get reviewImage => 'Abrir imagem';

  @override
  String get reviewVideo => 'Abrir vídeo';

  @override
  String get reviewSortMostLiked => 'Mais curtidas';

  @override
  String get reviewSortNewest => 'Mais recentes';

  @override
  String get reviewQuestion => 'Você gostou desta review?';

  @override
  String get reviewLike => 'Gostei';

  @override
  String get reviewDislike => 'Não gostei';

  @override
  String get signInToVote =>
      'Entre com sua conta AniList para votar nas reviews.';

  @override
  String get reviewsLoadError => 'Não foi possível carregar as reviews';

  @override
  String get reviewLoadError => 'Não foi possível carregar a review';

  @override
  String get reviewsEmptyTitle => 'Nenhuma review ainda';

  @override
  String get reviewsEmptyMessage =>
      'Ninguém escreveu uma review deste título no AniList.';

  @override
  String get discussions => 'Discussões';

  @override
  String get discussion => 'Discussão';

  @override
  String get threadSortRecent => 'Últimas respostas';

  @override
  String get threadSortMostReplied => 'Mais comentadas';

  @override
  String threadLastReply(String when) {
    return 'Último comentário $when';
  }

  @override
  String get threadsLoadError => 'Não foi possível carregar as discussões';

  @override
  String get threadsEmptyTitle => 'Nenhuma discussão ainda';

  @override
  String get threadsEmptyMessage =>
      'Ninguém abriu uma discussão sobre este título no AniList.';

  @override
  String get errorThreadNotFound => 'Discussão não encontrada.';

  @override
  String get errorActivityNotFound =>
      'Atividade não encontrada. Ela pode ter sido apagada.';

  @override
  String get activityLoadError => 'Não foi possível carregar a atividade';

  @override
  String get threadLoadError => 'Não foi possível carregar a discussão';

  @override
  String get seeAllComments => 'Ver todos os comentários';

  @override
  String get like => 'Curtir';

  @override
  String get openInBrowser => 'Abrir no navegador';

  @override
  String get signInToLike =>
      'Entre com sua conta do AniList para curtir publicações.';

  @override
  String get comments => 'Comentários';

  @override
  String get mediaGenresAndTags => 'Gêneros e tags';

  @override
  String get mediaTags => 'Tags';

  @override
  String get mediaTagSpoilersTitle => 'Spoilers';

  @override
  String mediaTagSpoilers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mostrar $count spoilers',
      one: 'Mostrar 1 spoiler',
      zero: 'Mostrar 0 spoilers',
    );
    return '$_temp0';
  }

  @override
  String get mediaRankings => 'Ranking';

  @override
  String get mediaRankingAllTime => 'Geral';

  @override
  String get mediaHighestRated => 'Melhor nota';

  @override
  String get mediaMostPopular => 'Mais popular';

  @override
  String get mediaOnLists => 'Nas listas das pessoas';

  @override
  String mediaPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pessoas',
      one: 'pessoa',
      zero: 'pessoas',
    );
    return '$_temp0';
  }

  @override
  String get mediaPeopleHeader => 'Pessoas';

  @override
  String get mediaShare => 'Parte';

  @override
  String mediaShareOfScores(String percent) {
    return '$percent das notas';
  }

  @override
  String mediaShareOfLists(String percent) {
    return '$percent das listas';
  }

  @override
  String get mediaStatsEmptyTitle => 'Sem estatísticas ainda';

  @override
  String get mediaStatsEmptyMessage =>
      'Ninguém tem este título na lista no AniList.';

  @override
  String mediaScoreName(String score) {
    return 'Nota $score';
  }

  @override
  String get findPeopleAction => 'Achar pessoas';

  @override
  String get friendsSearchHint => 'Buscar pessoas...';

  @override
  String get discoverPeople => 'Descobrir';

  @override
  String get pinFriends => 'Fixar amigos';

  @override
  String get pinFriendsTitle => 'Escolha quem fica na frente';

  @override
  String get friendsPinned => 'Fixados';

  @override
  String get friendsPostedRecently => 'Postaram há pouco';

  @override
  String get friendsAllByName => 'Todos, de A a Z';

  @override
  String get friendsYours => 'Seus amigos';

  @override
  String get friendsOnAniList => 'No AniList';

  @override
  String get peopleLikeYou => 'Pessoas como você';

  @override
  String get peopleLikeYouHint => 'Acompanham os mesmos títulos que você';

  @override
  String get peopleLikeYouEmpty =>
      'Sem sugestões agora. Elas vêm dos títulos que você está assistindo ou lendo.';

  @override
  String titlesInCommon(String titles) {
    return 'Em comum: $titles';
  }

  @override
  String watchingTitleLine(String title) {
    return 'Assistindo $title';
  }

  @override
  String readingTitleLine(String title) {
    return 'Lendo $title';
  }

  @override
  String get mediaTabCast => 'Elenco';

  @override
  String get mediaTabSocial => 'Social';

  @override
  String seeAllOf(String section) {
    return 'Ver tudo: $section';
  }

  @override
  String get voiceLanguage => 'Idioma das vozes';

  @override
  String get mediaStudios => 'Estúdio e produtores';

  @override
  String get mediaAuthors => 'Autores';

  @override
  String get mediaInformation => 'Mais informações';

  @override
  String get mediaEpisodes => 'Episódios';

  @override
  String get mediaVolumes => 'Volumes';

  @override
  String get mediaAired => 'Exibição';

  @override
  String get mediaPublished => 'Publicação';

  @override
  String dateRangeOngoing(String start) {
    return '$start – agora';
  }

  @override
  String get titleRomajiShort => 'Romaji';

  @override
  String get titleNativeShort => 'Nativo';

  @override
  String minutesEach(int count) {
    return '$count min';
  }

  @override
  String get trailer => 'Trailer';

  @override
  String get showAsTable => 'Mostrar em tabela';

  @override
  String get showAsChart => 'Mostrar em gráfico';

  @override
  String get castEmptyTitle => 'Ainda sem elenco';

  @override
  String get castEmptyMessage =>
      'A AniList não tem personagens nem equipe deste título.';

  @override
  String threadEpisode(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Episódios',
      one: 'Episódio',
      zero: 'Episódios',
    );
    return '$_temp0';
  }

  @override
  String threadChapter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Capítulos',
      one: 'Capítulo',
      zero: 'Capítulos',
    );
    return '$_temp0';
  }

  @override
  String get forumTitle => 'Fórum';

  @override
  String get forumSearchHint => 'Buscar no fórum';

  @override
  String get forumShowNews => 'Ver novas respostas';

  @override
  String get forumEpisodes => 'Episódios da semana';

  @override
  String get forumConversations => 'Conversas';

  @override
  String forumLastReply(String when) {
    return 'Última resposta $when';
  }

  @override
  String forumReplies(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString respostas',
      one: '1 resposta',
      zero: 'Nenhuma resposta',
    );
    return '$_temp0';
  }

  @override
  String get forumLoadError => 'Não foi possível carregar o fórum';

  @override
  String get forumNoMatchTitle => 'Nenhuma discussão encontrada';

  @override
  String get forumNoMatchMessage => 'Tente outras palavras ou outra categoria.';

  @override
  String get threadSortNewest => 'Discussões novas';

  @override
  String get followThread => 'Receber avisos de novos comentários';

  @override
  String get unfollowThread => 'Parar os avisos desta discussão';

  @override
  String get threadFollowed => 'Você vai receber avisos de novos comentários';

  @override
  String get threadUnfollowed => 'Você não vai mais receber avisos';

  @override
  String get errorFollowThread =>
      'Não foi possível mudar os avisos desta discussão.';

  @override
  String get forumResults => 'Resultados';

  @override
  String forumMoreReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ver mais $count respostas',
      one: 'Ver mais 1 resposta',
      zero: 'Nenhuma resposta a mais',
    );
    return '$_temp0';
  }

  @override
  String get forumFollowedEmptyTitle => 'Você não segue nenhuma discussão';

  @override
  String get forumFollowedEmptyMessage =>
      'Toque no sino de uma discussão para receber avisos de novos comentários.';

  @override
  String get commentSortOldest => 'Mais antigos';

  @override
  String get commentSortNewest => 'Mais novos';

  @override
  String get threadOrder => 'Ordem';

  @override
  String get threadLocked => 'Trancada: não recebe novas respostas';

  @override
  String get forumCategoryAll => 'Todas';

  @override
  String get forumCategoryAnime => 'Anime';

  @override
  String get forumCategoryManga => 'Mangá';

  @override
  String get forumCategoryReleases => 'Episódios e capítulos';

  @override
  String get forumCategoryRecommendations => 'Recomendações';

  @override
  String get forumCategoryNews => 'Notícias';

  @override
  String get forumCategoryGeneral => 'Geral';

  @override
  String get forumCategoryLightNovels => 'Light novels';

  @override
  String get forumCategoryVisualNovels => 'Visual novels';

  @override
  String get forumCategoryGaming => 'Jogos';

  @override
  String get forumCategoryMusic => 'Música';

  @override
  String get forumCategoryForumGames => 'Brincadeiras do fórum';

  @override
  String get forumCategoryEvents => 'Eventos';

  @override
  String get forumCategoryApps => 'Apps do AniList';

  @override
  String get forumCategoryListCustomisation => 'Personalização de listas';

  @override
  String get forumCategorySiteFeedback => 'Sugestões para o site';

  @override
  String get forumCategoryBugReports => 'Problemas no site';

  @override
  String get forumCategoryAnnouncements => 'Avisos do AniList';

  @override
  String get reply => 'Responder';

  @override
  String get replyWriteHint => 'Escreva a sua resposta';

  @override
  String get replySend => 'Enviar';

  @override
  String get replyPreview => 'Prévia';

  @override
  String get replyKeepWriting => 'Editar';

  @override
  String get replyPosted => 'Resposta publicada no AniList!';

  @override
  String get signInToReply => 'Entre com sua conta do AniList para responder.';

  @override
  String get markBold => 'Negrito';

  @override
  String get markItalic => 'Itálico';

  @override
  String get markLink => 'Link';

  @override
  String get markSpoiler => 'Spoiler';

  @override
  String get aniXForumTitle => 'Fórum do AniX';

  @override
  String get aniXForumLine => 'Ajude a melhorar o app';

  @override
  String get aniXForumAsk => 'O que falta no AniX?';

  @override
  String get aniXWrite => 'Escrever';

  @override
  String get aniXSuggestions => 'Sugestões';

  @override
  String get aniXProblems => 'Problemas';

  @override
  String get aniXQuestions => 'Dúvidas';

  @override
  String get aniXCriticisms => 'Críticas';

  @override
  String get aniXOthers => 'Outros assuntos';

  @override
  String get aniXSuggestion => 'Sugestão';

  @override
  String get aniXProblem => 'Problema';

  @override
  String get aniXQuestion => 'Dúvida';

  @override
  String get aniXCriticism => 'Crítica';

  @override
  String get aniXOther => 'Outro assunto';

  @override
  String get aniXSuggestionHint => 'Algo novo ou diferente';

  @override
  String get aniXProblemHint => 'Algo quebrado';

  @override
  String get aniXQuestionHint => 'Como fazer alguma coisa';

  @override
  String get aniXCriticismHint => 'O que não está bom';

  @override
  String get aniXSuggest => 'Sugerir';

  @override
  String get aniXTellProblem => 'Avisar';

  @override
  String get aniXAskQuestion => 'Perguntar';

  @override
  String get aniXCriticize => 'Criticar';

  @override
  String get aniXMostVotedFirst => 'Mais votadas primeiro';

  @override
  String get aniXNewestFirst => 'Mais recentes primeiro';

  @override
  String get aniXLatest => 'Novidades';

  @override
  String get aniXMine => 'As suas';

  @override
  String get aniXMineOnlyHere => 'Só este celular abre esta lista';

  @override
  String aniXMineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count publicações',
      one: '1 publicação',
      zero: 'Nada ainda',
    );
    return '$_temp0';
  }

  @override
  String aniXMineNews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count com novidades do AniX',
      one: '1 com novidade do AniX',
      zero: 'Nenhuma novidade',
    );
    return '$_temp0';
  }

  @override
  String get aniXMineEmptyTitle => 'Nada seu por aqui';

  @override
  String get aniXMineEmptyMessage => 'O que você escrever aparece nesta lista.';

  @override
  String get aniXEmptyTitle => 'Nada por aqui ainda';

  @override
  String get aniXEmptyMessage =>
      'Seja a primeira pessoa a mandar uma ideia, dúvida ou crítica.';

  @override
  String get aniXEmptyTeam => 'O que você aprovar aparece aqui.';

  @override
  String get aniXProgressReceived => 'Recebida';

  @override
  String get aniXProgressPlanned => 'Planejada';

  @override
  String get aniXProgressStarted => 'Em andamento';

  @override
  String get aniXProgressDone => 'Concluída';

  @override
  String get aniXProgressDeclined => 'Não planejada';

  @override
  String get aniXProgressAnswered => 'Respondida';

  @override
  String get aniXProblemReceived => 'Recebido';

  @override
  String get aniXProblemStarted => 'Corrigindo';

  @override
  String get aniXProblemDone => 'Corrigido';

  @override
  String get aniXProblemDeclined => 'Não planejado';

  @override
  String get aniXWaiting => 'Aguardando aprovação';

  @override
  String get aniXRefused => 'Não publicada';

  @override
  String get aniXWaitingExplanation =>
      'Por enquanto só você vê. Avisamos quando aparecer para todos.';

  @override
  String get aniXRefusedTitle => 'Não foi publicada';

  @override
  String get aniXRefusalOffTopic => 'Este espaço é só para falar do app.';

  @override
  String get aniXRefusalDuplicate => 'Já existe uma igual.';

  @override
  String get aniXRefusalOffensive => 'Tem algo ofensivo ou spam.';

  @override
  String get aniXRefusalOther => 'Não combina com este espaço.';

  @override
  String get aniXTalk => 'Falar com o AniX';

  @override
  String get aniXAnswered => 'AniX respondeu';

  @override
  String get aniXReceivedTitle => 'Recebemos';

  @override
  String get aniXReceivedMessage =>
      'O AniX ainda não respondeu. Você vê aqui quando mudar.';

  @override
  String get aniXWantToo => 'Também quero';

  @override
  String get aniXHappensToo => 'Comigo também';

  @override
  String aniXPeopleToo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pessoas também',
      one: '1 pessoa também',
      zero: '',
    );
    return '$_temp0';
  }

  @override
  String get aniXReplies => 'Respostas';

  @override
  String get aniXNoReplies => 'Ninguém mais respondeu ainda.';

  @override
  String get aniXPrivateTalk => 'Conversa privada';

  @override
  String get aniXPrivateExplanation => 'Só você e o AniX veem esta conversa';

  @override
  String get aniXMessage => 'Mensagem';

  @override
  String get aniXAskType => 'O que você quer contar?';

  @override
  String get aniXTitleHint => 'Título';

  @override
  String get aniXTextHint => 'Conte mais';

  @override
  String get aniXWhoSees => 'Quem pode ver?';

  @override
  String get aniXEveryone => 'Todos';

  @override
  String get aniXEveryoneHint => 'Aparece depois da aprovação';

  @override
  String get aniXOnlyAniX => 'Só o AniX';

  @override
  String get aniXOnlyAniXHint => 'Uma conversa privada';

  @override
  String get aniXSentTitle => 'Recebemos!';

  @override
  String get aniXSentPublic =>
      'Aparece para todos depois da aprovação. Avisamos quando o AniX responder.';

  @override
  String get aniXSentPrivate =>
      'Só você e o AniX veem. Avisamos quando ele responder.';

  @override
  String get aniXSeeMine => 'Ver a minha';

  @override
  String get aniXShowsAfterApproval =>
      'Aparece para todos depois da aprovação.';

  @override
  String get aniXReportTitle => 'O que há de errado?';

  @override
  String get aniXReportSpam => 'Spam ou propaganda';

  @override
  String get aniXReportAbuse => 'Ofensa ou assédio';

  @override
  String get aniXReportSpoiler => 'Spoiler sem aviso';

  @override
  String get aniXReportOther => 'Outro motivo';

  @override
  String get aniXReported => 'Denúncia enviada';

  @override
  String get aniXBlock => 'Bloquear esta pessoa';

  @override
  String get aniXBlockHint => 'Você deixa de ver o que ela escreve aqui';

  @override
  String get aniXBlockedDone => 'Pessoa bloqueada';

  @override
  String get aniXBlockedPeople => 'Pessoas bloqueadas';

  @override
  String get aniXUnblock => 'Desbloquear';

  @override
  String get aniXDeleteQuestion => 'Excluir?';

  @override
  String get aniXDeleteExplanation =>
      'As respostas vão junto, e não dá para desfazer.';

  @override
  String get aniXDeleteReplyExplanation => 'Não dá para desfazer.';

  @override
  String get aniXDeleted => 'Excluída';

  @override
  String get aniXErase => 'Excluir meus dados do fórum';

  @override
  String get aniXEraseQuestion => 'Excluir tudo do fórum?';

  @override
  String get aniXEraseExplanation =>
      'O que foi escrito e votado neste celular, no fórum do AniX, some, e não dá para desfazer. A sua conta do AniList não muda.';

  @override
  String get aniXErased => 'Dados do fórum excluídos';

  @override
  String get aniXTermsMessage =>
      'O que você escreve no fórum do AniX aparece com o seu nome e a sua foto do AniList. Se for para todos, só depois da aprovação. Nada de assédio, ódio, ameaças, conteúdo sexual, spam ou algo ilegal.';

  @override
  String get aniXKeeps => 'O que o fórum guarda';

  @override
  String get aniXKeepsName => 'O seu nome e a sua foto do AniList';

  @override
  String get aniXKeepsPosts => 'O que você escrever e os seus votos';

  @override
  String get aniXKeepsNoAccess =>
      'Nunca o acesso à sua conta nem as suas listas';

  @override
  String get aniXKeepsOnlyHere =>
      '“As suas” só abre neste celular. Se trocar de aparelho ou reinstalar o app, você deixa de ver o que escreveu';

  @override
  String get aniXKeepsErase => 'Você exclui tudo quando quiser, em “As suas”';

  @override
  String get helpAndSuggestions => 'Ajuda e sugestões';

  @override
  String get helpAndSuggestionsSubtitle => 'Ideias, problemas e dúvidas';

  @override
  String get aniXErrorUnavailable =>
      'O fórum não respondeu agora. Tente mais tarde.';

  @override
  String get aniXErrorNotFound => 'Isto não está mais aqui.';

  @override
  String get aniXErrorLimit =>
      'Você já enviou bastante. Espere o AniX ver ou tente amanhã.';

  @override
  String get aniXErrorTooFast => 'Rápido demais. Tente de novo em um minuto.';

  @override
  String get aniXErrorTooLong => 'O texto está longo demais.';

  @override
  String get aniXErrorBanned => 'Você não pode mais escrever neste fórum.';

  @override
  String get aniXErrorLocked => 'Esta discussão não aceita mais respostas.';

  @override
  String get aniXErrorNotOpen => 'Isto ainda não foi publicado.';

  @override
  String get aniXErrorKey =>
      'O celular não conseguiu guardar o que abre as suas publicações. Tente de novo.';

  @override
  String get aniXSignIn => 'Entre com sua conta do AniList para participar.';

  @override
  String aniXPublicKind(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'suggestion': 'Sugestão pública',
      'problem': 'Problema público',
      'question': 'Dúvida pública',
      'criticism': 'Crítica pública',
      'other': 'Outro assunto, público',
    });
    return '$_temp0';
  }

  @override
  String aniXPrivateKind(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'suggestion': 'Sugestão privada',
      'problem': 'Problema privado',
      'question': 'Dúvida privada',
      'criticism': 'Crítica privada',
      'other': 'Outro assunto, privado',
    });
    return '$_temp0';
  }

  @override
  String get aniXSeen => 'Todos veem';

  @override
  String get aniXMoreOptions => 'Mais opções';

  @override
  String get aniXNewAnswer => 'Novidade do AniX';

  @override
  String get aniXModeration => 'Moderação';

  @override
  String aniXWaitingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count esperam',
      one: '1 espera',
      zero: 'Nada espera',
    );
    return '$_temp0';
  }

  @override
  String get aniXWaitsForYou => 'Algo espera por você';

  @override
  String get aniXQueueEmptyTitle => 'Tudo em dia';

  @override
  String get aniXQueueEmptyMessage => 'Nada espera por você agora.';

  @override
  String get aniXQueueNext => 'Depois desta';

  @override
  String get aniXQueueReply => 'Resposta';

  @override
  String aniXQueueIn(String title) {
    return 'Em “$title”';
  }

  @override
  String aniXQueueReport(String reasons) {
    return 'Denúncia: $reasons';
  }

  @override
  String get aniXApprove => 'Aprovar';

  @override
  String get aniXApproveOnly => 'Só aprovar';

  @override
  String get aniXApproveAndAnswer => 'Aprovar e responder';

  @override
  String get aniXRefuse => 'Recusar';

  @override
  String get aniXRefuseTitle => 'Por que recusar?';

  @override
  String get aniXRefuseExplanation =>
      'A pessoa vê o motivo e pode falar com o AniX.';

  @override
  String get aniXRefuseOffTopic => 'Fora do assunto';

  @override
  String get aniXRefuseDuplicate => 'Já existe uma igual';

  @override
  String get aniXRefuseOffensive => 'Ofensiva ou com spam';

  @override
  String get aniXRefuseOther => 'Outro motivo';

  @override
  String get aniXRefuseWrite => 'Você escreve';

  @override
  String get aniXRefuseHint => 'O que a pessoa vai ler';

  @override
  String get aniXKeep => 'Manter';

  @override
  String get aniXDeleteAndBan => 'Excluir e banir a pessoa';

  @override
  String get aniXBanQuestion => 'Banir esta pessoa?';

  @override
  String get aniXBanExplanation =>
      'Isto é excluído de vez, o resto que a pessoa escreveu some da vista, e ela não escreve mais no fórum do AniX.';

  @override
  String get aniXBan => 'Banir';

  @override
  String get aniXBanned => 'Pessoa banida';

  @override
  String get aniXLater => 'Depois';

  @override
  String get aniXNoAnswerNeeded => 'Não precisa de resposta';

  @override
  String get aniXAnswerAs => 'Responder como AniX';

  @override
  String get aniXProgress => 'Andamento';

  @override
  String get aniXChangeProgress => 'Mudar andamento';

  @override
  String get aniXPublishAndAnswer => 'Publicar e responder';

  @override
  String get aniXLock => 'Fechar para respostas';

  @override
  String get aniXUnlock => 'Abrir para respostas';

  @override
  String get aniXPublished => 'Publicada';

  @override
  String get aniXRefusedDone => 'Recusada';

  @override
  String get aniXKept => 'Mantida';

  @override
  String get aniXAnswerSent => 'Resposta enviada';

  @override
  String get aniXSaved => 'Alterada';

  @override
  String aniXPrivateWith(String name) {
    return 'Só $name e o AniX veem esta conversa';
  }

  @override
  String get aniXTeamOnly =>
      'Este celular fala como AniX, então não escreve, vota nem curte como pessoa.';

  @override
  String get aniXPaired => 'Este celular agora modera o fórum do AniX';

  @override
  String get aniXStopModerating => 'Parar de moderar neste celular';

  @override
  String get aniXStopExplanation =>
      'As respostas ficam. Para voltar a moderar é preciso outro QR.';

  @override
  String get aniXStop => 'Parar';

  @override
  String get aniXErrorCode =>
      'Este código não vale mais. Gere outro no computador.';

  @override
  String get aniXAlertsChannel => 'Fórum do AniX';

  @override
  String get aniXAlertsChannelDescription =>
      'Quando o AniX responde o que você escreveu';

  @override
  String get aniXAnnouncement => 'Anúncio';

  @override
  String get aniXAnnouncements => 'Anúncios';

  @override
  String get aniXAnnounceAsk => 'Novidade para contar?';

  @override
  String get aniXAnnounce => 'Anunciar';

  @override
  String get aniXAnnounceNew => 'Novo anúncio';

  @override
  String get aniXAnnounceCorrect => 'Corrigir anúncio';

  @override
  String get aniXAnnounceNote =>
      'Uma língua basta. Quem usa o app recebe uma notificação.';

  @override
  String get aniXAnnounceCorrectNote => 'Ninguém é avisado de novo.';

  @override
  String aniXAnnounceMissing(String language) {
    return 'Falta o título ou o texto em $language.';
  }

  @override
  String get aniXAnnouncePublish => 'Publicar';

  @override
  String get aniXAnnounced => 'Anúncio publicado';

  @override
  String get aniXAnnouncementsEmpty => 'Nenhum anúncio ainda';

  @override
  String get aniXAnnouncementsEmptyMessage =>
      'As novidades do app aparecem aqui.';

  @override
  String get aniXAnnouncementsError => 'Não foi possível carregar os anúncios';

  @override
  String get aniXDeleteAnnouncement =>
      'Ele some para todos, e não dá para desfazer.';

  @override
  String get aniXAnnouncementsChannel => 'Anúncios do AniX';

  @override
  String get aniXAnnouncementsChannelDescription =>
      'Novidades do app, de vez em quando';

  @override
  String get notifAnnouncements => 'Anúncios do AniX';

  @override
  String get notifAnnouncementsSubtitle => 'Novidades do app';

  @override
  String get aniXGuideTitle => 'Este fórum é sobre o app';

  @override
  String get aniXGuideMessage =>
      'O de animes e mangás é o do AniList, ao lado.';

  @override
  String get aniXGuideWrite => 'Escreva';

  @override
  String get aniXGuideWriteMessage => 'Sugestão, problema, dúvida ou crítica.';

  @override
  String get aniXGuideVote => 'Vote';

  @override
  String get aniXGuideVoteMessage =>
      'As sugestões mais votadas aparecem primeiro.';

  @override
  String get aniXGuideAnswer => 'Receba a resposta';

  @override
  String get aniXGuideAnswerMessage =>
      'O AniX responde aqui e avisa no celular.';

  @override
  String hoursCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString horas',
      one: '1 hora',
      zero: '$countString horas',
    );
    return '$_temp0';
  }

  @override
  String minutesCount(int count) {
    return '$count min';
  }

  @override
  String chaptersCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString capítulos',
      one: '1 capítulo',
      zero: '$countString capítulos',
    );
    return '$_temp0';
  }

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '1 dia',
      zero: '$count dias',
    );
    return '$_temp0';
  }

  @override
  String monthsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meses',
      one: '1 mês',
      zero: '$count meses',
    );
    return '$_temp0';
  }

  @override
  String yearsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anos',
      one: '1 ano',
      zero: '$count anos',
    );
    return '$_temp0';
  }

  @override
  String amountInSpan(String amount, String span) {
    return '$amount em $span';
  }

  @override
  String meanOf(String score) {
    return 'Média $score';
  }

  @override
  String sinceDate(String date) {
    return 'Desde $date';
  }

  @override
  String get noFinishDate => 'Sem data';

  @override
  String listEpisodesRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episódios restantes',
      one: '1 episódio restante',
      zero: '0 episódios restantes',
    );
    return '$_temp0';
  }

  @override
  String listHoursRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count horas restantes',
      one: '1 hora restante',
      zero: '0 horas restantes',
    );
    return '$_temp0';
  }

  @override
  String listHoursToWatch(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count horas para ver',
      one: '1 hora para ver',
      zero: '0 horas para ver',
    );
    return '$_temp0';
  }

  @override
  String listHoursToFinish(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count horas para terminar',
      one: '1 hora para terminar',
      zero: '0 horas para terminar',
    );
    return '$_temp0';
  }

  @override
  String listHoursWatched(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count horas vistas',
      one: '1 hora vista',
      zero: '0 horas vistas',
    );
    return '$_temp0';
  }

  @override
  String listEpisodeOf(String episode, int total) {
    return 'Episódio $episode de $total';
  }

  @override
  String listChapterOf(String chapter, int total) {
    return 'Capítulo $chapter de $total';
  }

  @override
  String listEpisode(String episode) {
    return 'Episódio $episode';
  }

  @override
  String listChapter(String chapter) {
    return 'Capítulo $chapter';
  }

  @override
  String listEpisodesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count episódios',
      one: 'Falta 1 episódio',
      zero: 'Nenhum episódio restante',
    );
    return '$_temp0';
  }

  @override
  String listChaptersLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count capítulos',
      one: 'Falta 1 capítulo',
      zero: 'Nenhum capítulo restante',
    );
    return '$_temp0';
  }

  @override
  String listNextToday(String time) {
    return 'Próximo hoje às $time';
  }

  @override
  String listNextInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Próximo em $days dias',
      one: 'Próximo amanhã',
      zero: 'Próximo hoje',
    );
    return '$_temp0';
  }

  @override
  String listNextInWeeks(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'Próximo em $weeks semanas',
      one: 'Próximo em 1 semana',
      zero: 'Próximo hoje',
    );
    return '$_temp0';
  }

  @override
  String get listBestPickToday => 'Sua melhor escolha hoje';

  @override
  String listNumberOf(String number, int total) {
    return '$number de $total';
  }

  @override
  String listEpisodeShort(String number) {
    return 'Ep $number';
  }

  @override
  String listChapterShort(String number) {
    return 'Cap $number';
  }

  @override
  String listEpisodesShort(int count) {
    return '$count ep';
  }

  @override
  String listChaptersShort(int count) {
    return '$count cap';
  }

  @override
  String get listSoon => 'Em breve';

  @override
  String get listDone => 'Fim';

  @override
  String listComesToday(String time) {
    return 'hoje, $time';
  }

  @override
  String listComesInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'em $days dias',
      one: 'amanhã',
      zero: 'hoje',
    );
    return '$_temp0';
  }

  @override
  String listComesInWeeks(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'em $weeks semanas',
      one: 'em 1 semana',
      zero: 'hoje',
    );
    return '$_temp0';
  }

  @override
  String get listStarted => 'Começou';

  @override
  String get listYourLists => 'Suas listas';

  @override
  String get friendsLists => 'Listas dos amigos';

  @override
  String get friendsListsHint => 'O que estão vendo agora';

  @override
  String friendsSearchAniList(String name) {
    return 'Buscar \"$name\" no AniList';
  }

  @override
  String get friendsNoneFound => 'Você não segue ninguém com esse nome.';

  @override
  String get friendsListsEmptyTitle => 'Você ainda não segue ninguém';

  @override
  String get friendsListsEmptyMessage =>
      'As listas de quem você segue aparecem aqui.';

  @override
  String inCommonWith(int count, String name) {
    return '$count em comum com $name';
  }

  @override
  String onYourListAs(String status) {
    return 'Na sua lista: $status';
  }

  @override
  String listStoppedAt(int number) {
    return 'Parou no $number';
  }

  @override
  String listStoppedAtOf(int number, int total) {
    return 'Parou no $number de $total';
  }

  @override
  String addToPlanningHint(String title) {
    return 'Pôr $title em Planejando';
  }

  @override
  String get sheetAllWatched => 'Tudo assistido';

  @override
  String get sheetAllRead => 'Tudo lido';

  @override
  String sheetFinishedOn(String date) {
    return 'Terminou em $date';
  }

  @override
  String get sheetDragToScore => 'Arraste para dar uma nota';

  @override
  String sheetSameScoreAs(String title) {
    return 'Igual a $title';
  }

  @override
  String get sheetFirstWithScore => 'A primeira com esta nota';

  @override
  String get sheetFirstScore => 'Sua primeira nota';

  @override
  String get sheetCompare => 'Em dúvida? Compare';

  @override
  String get sheetScoreByCategory => 'Nota por categoria';

  @override
  String get sheetMore => 'Datas, anotações e mais';

  @override
  String get sheetTapToRemove => 'Toque de novo para remover';

  @override
  String get duelQuestion => 'De qual você gostou mais?';

  @override
  String get duelSame => 'Mais ou menos igual';

  @override
  String duelBetween(String below, String above) {
    return 'Entre $below e $above';
  }

  @override
  String duelLevel(String title) {
    return 'No nível de $title';
  }

  @override
  String duelBest(String title) {
    return 'Acima de $title, sua melhor até agora';
  }

  @override
  String duelLowest(String title) {
    return 'Abaixo de $title, sua menor até agora';
  }

  @override
  String duelUse(String score) {
    return 'Usar $score';
  }

  @override
  String get duelAgain => 'Jogar de novo';

  @override
  String momentToGo(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $amount episódios',
      one: 'Falta $amount episódio',
      zero: 'Faltam $amount episódios',
    );
    return '$_temp0';
  }

  @override
  String momentChaptersToGo(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $amount capítulos',
      one: 'Falta $amount capítulo',
      zero: 'Faltam $amount capítulos',
    );
    return '$_temp0';
  }

  @override
  String get momentReached => 'Você chegou lá';

  @override
  String momentToFinish(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count episódios para terminar',
      one: 'Falta 1 episódio para terminar',
      zero: 'Faltam $count episódios para terminar',
    );
    return '$_temp0';
  }

  @override
  String get momentFinished => 'Você terminou';

  @override
  String get momentRemember => 'Lembra deste título?';

  @override
  String momentStoppedAt(String title, int episode) {
    return 'Episódio $episode, $title';
  }

  @override
  String get momentWelcomeBack => 'De volta a';

  @override
  String momentLastMonth(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Você terminou $count títulos',
      one: 'Você terminou 1 título',
      zero: 'Você terminou $count títulos',
    );
    return '$_temp0';
  }

  @override
  String momentInMonth(String month) {
    return 'em $month';
  }

  @override
  String momentHoursInAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count horas no total',
      one: '1 hora no total',
      zero: '$count horas no total',
    );
    return '$_temp0';
  }

  @override
  String momentAnniversary(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: 'Há $years anos, você terminou',
      one: 'Há um ano, você terminou',
      zero: 'Há $years anos, você terminou',
    );
    return '$_temp0';
  }

  @override
  String get momentLastTitle => 'Seus animes estão acabando';

  @override
  String momentPlanned(int count, String list) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos esperando em $list',
      one: '1 título esperando em $list',
      zero: '$count títulos esperando em $list',
    );
    return '$_temp0';
  }

  @override
  String get stateNothingInProgress => 'Nada em andamento';

  @override
  String stateStartPlanned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Comece um dos $count títulos que você planejou.',
      one: 'Comece o título que você planejou.',
      zero: 'Comece um dos $count títulos que você planejou.',
    );
    return '$_temp0';
  }

  @override
  String stateSeeAllPlanned(int count) {
    return 'Ver os $count planejados';
  }

  @override
  String get stateFindToWatch => 'Encontre algo para assistir em Explorar.';

  @override
  String get stateFindToRead => 'Encontre algo para ler em Explorar.';

  @override
  String get stateNothingPlanned => 'Nada planejado';

  @override
  String get stateNothingPlannedBody =>
      'Salve títulos em Explorar para começar depois.';

  @override
  String get stateNothingFinished => 'Nada terminado ainda';

  @override
  String get stateNothingFinishedBody =>
      'O que você terminar vem para cá, com o tempo que levou.';

  @override
  String get stateNothingPaused => 'Nada em pausa';

  @override
  String get stateNothingPausedBody =>
      'O que você pausar espera aqui, de onde parou.';

  @override
  String get stateNothingDropped => 'Nada abandonado';

  @override
  String get stateNothingDroppedBody => 'O que você abandonar fica aqui.';

  @override
  String get stateListEmpty => 'Sua lista está vazia';

  @override
  String get stateListEmptyBody =>
      'Encontre algo em Explorar ou traga sua lista do MyAnimeList.';

  @override
  String get stateNotOnList => 'Não está na sua lista';

  @override
  String get stateSearchInExplore => 'Buscar em Explorar';

  @override
  String stateNothingIn(String list) {
    return 'Nada em $list';
  }

  @override
  String stateFoundIn(String list) {
    return 'Em $list';
  }

  @override
  String get stateNoMatch => 'Nenhum título combina';

  @override
  String get stateNoMatchBody => 'Tire um filtro para ver mais títulos.';

  @override
  String get stateLoadError => 'Não deu para carregar sua lista';

  @override
  String get stateOffline =>
      'Você está sem internet. Confira a conexão e tente de novo.';

  @override
  String get stateAniListDown => 'O AniList não está respondendo agora.';

  @override
  String get stateAniListDownMine =>
      'O AniList não está respondendo agora. Sua lista está segura lá.';

  @override
  String get stateUpdating => 'Atualizando…';

  @override
  String get stateSignedOut => 'Suas listas ficam aqui';

  @override
  String get stateSignedOutBody =>
      'Entre com o AniList para acompanhar o que você assiste e lê.';

  @override
  String get newsTag => 'AniX atualizado';

  @override
  String get newsRework => 'Um novo AniX';

  @override
  String get newsReworkMessage =>
      'Rework feito na Lista. Faltam Explorar, Feed e Perfil.';

  @override
  String get newsList => 'Sua Lista de cara nova';

  @override
  String get newsListMessage => 'Menos caixas, mais capas.';

  @override
  String get newsDuel => 'Em dúvida na nota?';

  @override
  String get newsDuelMessage => 'Compare dois títulos e ela aparece.';

  @override
  String get newsAniXForum => 'Fale com o AniX';

  @override
  String get newsAniXForumMessage =>
      'Sugira, avise de problemas, diga o que achou.';

  @override
  String get newsStart => 'Começar';
}
