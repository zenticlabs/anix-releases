// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String timeAgoMinutes(int minutes) {
    return 'hace $minutes min';
  }

  @override
  String timeAgoHours(int hours) {
    return 'hace $hours h';
  }

  @override
  String timeAgoDays(int days) {
    return 'hace $days d';
  }

  @override
  String deleteActivitiesQuestion(int count) {
    return '¿Eliminar $count actividades?';
  }

  @override
  String get deleteActivityQuestion => '¿Eliminar actividad?';

  @override
  String get deleteActivitiesExplanation =>
      'Esto elimina las actividades seleccionadas de AniList.';

  @override
  String get deleteActivityExplanation =>
      'Esto elimina tu actividad de AniList.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Eliminar';

  @override
  String get deleteCommentQuestion => '¿Eliminar comentario?';

  @override
  String get deleteCommentExplanation =>
      'Esto elimina tu comentario de AniList.';

  @override
  String get tryAgain => 'Reintentar';

  @override
  String get repliesEmptyTitle => 'Aún no hay comentarios';

  @override
  String get repliesEmptyMessage =>
      'Sé el primero en responder a esta actividad.';

  @override
  String get loadMoreComments => 'Cargar más comentarios';

  @override
  String get repliesSignInPrompt =>
      'Inicia sesión con tu cuenta de AniList para comentar.';

  @override
  String get replyHint => 'Escribe un comentario...';

  @override
  String get sendComment => 'Enviar comentario';

  @override
  String get feedStatusPosted => '¡Estado publicado en AniList!';

  @override
  String get activityNotificationsOn =>
      'Notificaciones de la actividad activadas.';

  @override
  String get activityNotificationsOff =>
      'Notificaciones de la actividad desactivadas.';

  @override
  String get deleteOneActivityFailed => 'No se pudo eliminar 1 actividad.';

  @override
  String deleteActivitiesFailed(int count) {
    return 'No se pudieron eliminar $count actividades.';
  }

  @override
  String get feedTitle => 'Feed';

  @override
  String get feedGuestTitle => 'Feed social';

  @override
  String get feedGuestMessage =>
      'Inicia sesión con tu cuenta de AniList para seguir lo que ven tus amigos y comparar perfiles.';

  @override
  String get signInWithAniList => 'Iniciar sesión con AniList';

  @override
  String get feedLoadError => 'No se pudo cargar el feed';

  @override
  String get feedEmptyTitle => 'No hay actividad reciente';

  @override
  String get feedEmptyMessage =>
      'Cuando quienes sigues actualicen una lista o publiquen, aparecerá aquí.';

  @override
  String get searchUsersTitle => 'Buscar usuarios';

  @override
  String get searchUsersHint => 'Escribe un @usuario de AniList...';

  @override
  String get searchUsersIntro =>
      'Busca por nombre de usuario para ver un perfil, seguirlo o comparar gustos.';

  @override
  String get noUsersFound => 'No se encontraron usuarios.';

  @override
  String get you => 'Tú';

  @override
  String get following => 'Siguiendo';

  @override
  String animeOnListCount(int count) {
    return '$count animes en la lista';
  }

  @override
  String get compare => 'Comparar';

  @override
  String get oneComment => '1 comentario';

  @override
  String commentsCount(int count) {
    return '$count comentarios';
  }

  @override
  String get deleteActivity => 'Eliminar actividad';

  @override
  String get deleteComment => 'Eliminar comentario';

  @override
  String get findPeople => 'Buscar';

  @override
  String get activities => 'Actividades';

  @override
  String get close => 'Cerrar';

  @override
  String get status => 'Estado';

  @override
  String get muteActivity => 'Silenciar actividad';

  @override
  String get followActivity => 'Recibir notificaciones de esta actividad';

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
    return 'Mostrar $count actividades';
  }

  @override
  String get collapse => 'Contraer';

  @override
  String get feedNoFollowing =>
      'Aún no sigues a nadie. Toca + para buscar perfiles en AniList.';

  @override
  String get watchingNow => 'Viendo ahora';

  @override
  String get tryLoadMore => 'Intentar cargar más';

  @override
  String get loadMore => 'Cargar más';

  @override
  String get notifications => 'Notificaciones';

  @override
  String get cancelSelection => 'Cancelar selección';

  @override
  String get oneSelected => '1 seleccionada';

  @override
  String selectedCount(int count) {
    return '$count seleccionadas';
  }

  @override
  String get statusHint => 'Escribe un estado...';

  @override
  String get statusMinLength => 'Mín. 5 caracteres';

  @override
  String get publish => 'Publicar';

  @override
  String get signInToEditList =>
      'Inicia sesión con tu cuenta de AniList para añadir o editar títulos.';

  @override
  String get invalidLink => 'Enlace no válido.';

  @override
  String get openOnAniList => 'Abrir en AniList';

  @override
  String get favoriteAdd => 'Añadir a favoritos';

  @override
  String get favoriteRemove => 'Quitar de favoritos';

  @override
  String get signInToFavorite =>
      'Inicia sesión con tu cuenta de AniList para marcar favoritos.';

  @override
  String get whereToWatch => 'Dónde ver';

  @override
  String get whereToRead => 'Dónde leer';

  @override
  String get linkLanguageArabic => 'Árabe';

  @override
  String get linkLanguageChinese => 'Chino';

  @override
  String get linkLanguageEnglish => 'Inglés';

  @override
  String get linkLanguageFrench => 'Francés';

  @override
  String get linkLanguageGerman => 'Alemán';

  @override
  String get linkLanguageItalian => 'Italiano';

  @override
  String get linkLanguageJapanese => 'Japonés';

  @override
  String get linkLanguageKorean => 'Coreano';

  @override
  String get linkLanguagePortuguese => 'Portugués';

  @override
  String get linkLanguageSpanish => 'Español';

  @override
  String get linkLanguageIndonesian => 'Indonesio';

  @override
  String get linkLanguageRussian => 'Ruso';

  @override
  String get linkLanguageThai => 'Tailandés';

  @override
  String get linkLanguageVietnamese => 'Vietnamita';

  @override
  String get addToList => 'Añadir a la lista';

  @override
  String get detailLoadError => 'No se pudieron cargar los detalles';

  @override
  String get detailFollowingTitle => 'Personas que sigues';

  @override
  String detailNextEpisode(int episode, String countdown) {
    return 'El episodio $episode se estrena en $countdown';
  }

  @override
  String get staff => 'Equipo';

  @override
  String get detailRelations => 'Relaciones';

  @override
  String get detailRecommendations => 'Recomendaciones';

  @override
  String get synopsis => 'Sinopsis';

  @override
  String get seeLess => 'Ver menos';

  @override
  String get readMore => 'Leer todo';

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
    return '$title guardado en tu lista.';
  }

  @override
  String addToListFailed(String error) {
    return 'Error al añadir a la lista: $error';
  }

  @override
  String get switchUser => 'Cambiar usuario';

  @override
  String get duoLoadError => 'No se pudo cargar la comparación';

  @override
  String get activity => 'Actividad';

  @override
  String duoTabShared(int count) {
    return 'En común ($count)';
  }

  @override
  String duoTabExclusive(int count) {
    return 'Exclusivos ($count)';
  }

  @override
  String get onYourList => 'En tu lista';

  @override
  String get duoNoExclusiveTitle => 'Sin títulos exclusivos';

  @override
  String get duoNoExclusiveMessage =>
      'Todos los títulos de este usuario ya están en tu lista.';

  @override
  String duoSearchExclusiveHint(String name) {
    return 'Buscar en los exclusivos de @$name...';
  }

  @override
  String get duoFilterExclusive => 'Filtrar exclusivos';

  @override
  String get nothingFound => 'No se encontró nada';

  @override
  String get nothingFoundHint =>
      'Prueba a quitar los filtros o cambiar la búsqueda.';

  @override
  String get save => 'Guardar';

  @override
  String duoAffinityTitle(int percent) {
    return 'Afinidad: $percent%';
  }

  @override
  String get duoAffinityExplanation =>
      'Compara sus notas (descontando quién es más exigente), los géneros, los títulos en común y los favoritos.';

  @override
  String get duoScoreAlignment => 'Alineación de notas (45%)';

  @override
  String duoScoreAlignmentDetail(int relative, int direct) {
    return 'Relativa: $relative% • Directa: $direct%';
  }

  @override
  String get duoGenreProfile => 'Perfil de géneros (25%)';

  @override
  String get noData => 'Sin datos';

  @override
  String get duoActiveOverlap => 'Coincidencia activa (20%)';

  @override
  String duoActiveOverlapDetail(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos activos en común',
      one: '1 título activo en común',
    );
    return '$_temp0';
  }

  @override
  String get duoCommitmentFavorites => 'Compromiso y favoritos (10%)';

  @override
  String duoSharedFavorites(int count) {
    return '$count favorito(s) en común';
  }

  @override
  String get duoClashes => 'Choques (nota alta vs abandonado)';

  @override
  String get duoSharedMean => 'Media en común (escala 0–10)';

  @override
  String scoreVsScore(String mine, String theirs) {
    return '$mine vs $theirs';
  }

  @override
  String get watchingTogether => 'Viendo juntos';

  @override
  String get readingTogether => 'Leyendo juntos';

  @override
  String get affinity => 'Afinidad';

  @override
  String get inCommon => 'En común';

  @override
  String get inScores => 'En notas';

  @override
  String get duoMostWatchedTogether => 'Más vistos juntos: ';

  @override
  String get clear => 'Limpiar';

  @override
  String get format => 'Formato';

  @override
  String get all => 'Todos';

  @override
  String get genre => 'Género';

  @override
  String get duoNoFiltersAvailable =>
      'No hay formatos ni géneros disponibles para esta lista.';

  @override
  String get applyFilters => 'Aplicar filtros';

  @override
  String get viewMode => 'Vista';

  @override
  String get noScore => 'Sin nota';

  @override
  String duoCompletedWithTotal(int total, String unit) {
    return 'Completado ($total $unit)';
  }

  @override
  String get completed => 'Completado';

  @override
  String get planning => 'Planeado';

  @override
  String pausedProgress(int progress, String unit) {
    return 'En pausa • $progress $unit';
  }

  @override
  String droppedProgress(int progress, String unit) {
    return 'Abandonado • $progress $unit';
  }

  @override
  String get duoNoSharedTitle => 'Sin títulos en común';

  @override
  String get duoNoSharedMessage =>
      'No se encontraron títulos en común entre las listas.';

  @override
  String get duoSearchSharedHint => 'Buscar en común...';

  @override
  String get duoFilterShared => 'Filtrar en común';

  @override
  String get today => 'Hoy';

  @override
  String get tomorrow => 'Mañana';

  @override
  String get weekdayMonShort => 'Lun';

  @override
  String get weekdayTueShort => 'Mar';

  @override
  String get weekdayWedShort => 'Mié';

  @override
  String get weekdayThuShort => 'Jue';

  @override
  String get weekdayFriShort => 'Vie';

  @override
  String get weekdaySatShort => 'Sáb';

  @override
  String get weekdaySunShort => 'Dom';

  @override
  String get calendar => 'Calendario';

  @override
  String get myList => 'Mi lista';

  @override
  String get calendarLoadError => 'No se pudo cargar el calendario';

  @override
  String get calendarNoFilteredReleases => 'Sin estrenos filtrados';

  @override
  String get calendarNothingFromList =>
      'Ningún anime de tu lista estrena episodio este día.';

  @override
  String get calendarNothingScheduled =>
      'No hay episodios programados para este día.';

  @override
  String get refresh => 'Actualizar';

  @override
  String get exploreTitle => 'Explorar';

  @override
  String get searchAnimeHint => 'Buscar anime...';

  @override
  String get searchMangaHint => 'Buscar manga...';

  @override
  String get searchTitlesHint => 'Buscar anime y manga...';

  @override
  String get mediaType => 'Tipo';

  @override
  String get filters => 'Filtros';

  @override
  String get sortAndFilter => 'Ordenar y filtrar';

  @override
  String get clearSearch => 'Limpiar búsqueda';

  @override
  String get couldNotLoad => 'No se pudo cargar';

  @override
  String get trendingNow => 'Tendencias ahora';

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
    return 'Porque te gustó $title';
  }

  @override
  String get previousSeason => 'Temporada anterior';

  @override
  String get nextSeason => 'Temporada siguiente';

  @override
  String get searchThisList => 'Buscar en esta lista';

  @override
  String premieresOn(String date) {
    return 'Estreno $date';
  }

  @override
  String get topRated => 'Mejor valorados';

  @override
  String get searchError => 'Error en la búsqueda';

  @override
  String get noResults => 'Sin resultados';

  @override
  String get noResultsHint =>
      'Prueba otros términos de búsqueda o quita algunos filtros.';

  @override
  String get sortBy => 'Ordenar por';

  @override
  String get genres => 'Géneros';

  @override
  String get year => 'Año';

  @override
  String get anyYear => 'Todos';

  @override
  String get applyFiltersTitle => 'Aplicar filtros';

  @override
  String welcomeHi(String name) {
    return '¡Hola, $name!';
  }

  @override
  String welcomeList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Traje tus $count títulos. ¿Cómo quieres verlos?',
      one: 'Traje tu título. ¿Cómo quieres verlo?',
    );
    return '$_temp0';
  }

  @override
  String get welcomeKeep => 'Me gusta así';

  @override
  String welcomeNew(String name) {
    return '¡Te damos la bienvenida, $name!';
  }

  @override
  String get welcomeNewMessage =>
      '¿Encontraste uno que ya viste?\nTócalo y empieza tu lista.';

  @override
  String get welcomeGotIt => 'Entendido';

  @override
  String get welcomeFromMal => 'Uso MyAnimeList';

  @override
  String get welcomeBar => '¿Y la barra de aquí abajo?';

  @override
  String get welcomeBarMessage => 'Puedes cambiarla después en los ajustes.';

  @override
  String get welcomeAlerts => '¿Quieres recibir avisos?';

  @override
  String get welcomeAlertsMessage => 'Desactiva los que no quieras.';

  @override
  String get welcomeAlertsEpisodes => 'Nuevos episodios';

  @override
  String get welcomeAlertsSeasons => 'Nuevas temporadas';

  @override
  String get welcomeAlertsSocial => 'Respuestas y me gusta';

  @override
  String get welcomeAlertsOn => 'Activar avisos';

  @override
  String get welcomeAlertsNotNow => 'Ahora no';

  @override
  String get welcomeAlertsNone => 'Seguir sin avisos';

  @override
  String get welcomeSkip => 'Omitir';

  @override
  String get listLayoutHeader => 'MI LISTA';

  @override
  String get scoreStyleHeader => 'ESTILO DE NOTAS';

  @override
  String get navStyleHeader => 'BARRA INFERIOR';

  @override
  String get navStyleFloating => 'Flotante';

  @override
  String get navStyleFixed => 'Fija';

  @override
  String get onboardingTrack => 'Seguir';

  @override
  String get onboardingEpisodes => 'Episodios';

  @override
  String get onboardingCompare => 'Comparar';

  @override
  String get onboardingTrackTitle => 'Recuerda siempre dónde lo dejaste.';

  @override
  String get onboardingTrackMessage =>
      'Sigue animes y mangas y continúa justo en el próximo episodio o capítulo.';

  @override
  String get onboardingEpisodesTitle => 'Entérate en cuanto se estrene.';

  @override
  String get onboardingEpisodesMessage =>
      'Recibe un aviso cuando salga un episodio de lo que estás viendo.';

  @override
  String get onboardingCompareTitle => 'Descubre cuánto coinciden.';

  @override
  String get onboardingCompareMessage =>
      'Compara tu lista con la de un amigo y mira qué tienen en común.';

  @override
  String onboardingDemoEpisodeOut(int episode) {
    return 'Ya salió el episodio $episode';
  }

  @override
  String get onboardingDemoPair => 'Tú y mika';

  @override
  String onboardingDemoInCommon(int count) {
    return '$count títulos en común';
  }

  @override
  String get onboardingContinue => 'Continuar con AniList';

  @override
  String get onboardingCreateAccount => 'Crear cuenta';

  @override
  String get onboardingJustBrowsing => 'Solo mirar';

  @override
  String get favoriteInCommon => 'Favorito en común';

  @override
  String favoritesCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString favoritos';
  }

  @override
  String get about => 'Acerca de';

  @override
  String get mainWorks => 'Obras principales';

  @override
  String get voicedBy => 'Voz original';

  @override
  String get voiceRoles => 'Personajes doblados';

  @override
  String get importFromMal => 'Importar de MyAnimeList';

  @override
  String get malProfile => 'Perfil de MAL';

  @override
  String get xmlFile => 'Archivo XML';

  @override
  String get malUserHint => 'Usuario o enlace de MAL';

  @override
  String get search => 'Buscar';

  @override
  String get overwriteExisting => 'Sobrescribir existentes';

  @override
  String get approximateDates => 'Fechas aproximadas si están vacías';

  @override
  String importCountTo(int count, String username) {
    return 'Importar $count a @$username';
  }

  @override
  String get selectXmlFile => 'Seleccionar .xml o .xml.gz';

  @override
  String get importSectionList => 'Lista';

  @override
  String importFavoritesButton(int count) {
    return 'Importar $count favoritos';
  }

  @override
  String get back => 'Atrás';

  @override
  String malProfileSummary(int anime, int manga, int favorites) {
    return '$anime animes • $manga mangas • $favorites favoritos';
  }

  @override
  String get changeMalProfile => 'Cambiar perfil';

  @override
  String get suriAdviceBigList =>
      '¡Lista grande! Ve por el sitio: entra todo de una vez.';

  @override
  String get suriAdviceSmallList =>
      'Lista pequeña: puedes importarla aquí mismo.';

  @override
  String get importHowLabel => 'Cómo importar la lista';

  @override
  String get importPathSiteTitle => 'En el sitio de AniList';

  @override
  String get importPathSiteBody =>
      'Entra todo de una vez. Guardas los archivos y los subes en el sitio.';

  @override
  String get importPathRecommended => 'Recomendado';

  @override
  String get importPathAppTitle => 'En la app';

  @override
  String get importPathAppBody => 'Importa aquí mismo, sin salir de la app.';

  @override
  String importPathAppLimit(int limit, int count) {
    return 'Solo para listas de hasta $limit elementos. Esta tiene $count.';
  }

  @override
  String get approximateDatesHint => 'Usa cuándo la agregaste en MAL';

  @override
  String get favoritesImportedHere => 'Se importan aquí, por la app';

  @override
  String get continueOnSite => 'Continuar en el sitio';

  @override
  String suriSiteFavoritesDone(int count) {
    return '¡$count favoritos importados! Ahora solo sube los archivos en el sitio.';
  }

  @override
  String get suriSiteReady => 'Ahora solo sube los archivos en el sitio.';

  @override
  String get siteStepSaveFiles => '1. Guarda los archivos';

  @override
  String get siteStepUpload => '2. Súbelos en el importador';

  @override
  String get siteStepUploadHint =>
      'Inicia sesión y elige el archivo de anime en Anime y el de manga en Manga.';

  @override
  String get siteFileAnime => 'XML de anime';

  @override
  String get siteFileManga => 'XML de manga';

  @override
  String siteFileEntries(int count) {
    return '$count elementos';
  }

  @override
  String get xmlSaved => 'Guardado';

  @override
  String favoritesNewSelected(int selected, int total) {
    return '$selected de $total nuevos';
  }

  @override
  String get favoritesNoneNew => 'Ninguno nuevo';

  @override
  String suriAdviceApi(int count) {
    return '$count elementos: se puede importar aquí mismo.';
  }

  @override
  String suriAdviceXmlSite(int count) {
    return '¡$count elementos! Sube este archivo en el sitio de AniList: entra todo de una vez.';
  }

  @override
  String get suriAdviceNoList =>
      'No hay listas públicas aquí, pero traigo tus favoritos.';

  @override
  String get malSiteOpenImporter => 'Abrir importador de AniList';

  @override
  String get malXmlSaved => 'XML guardado. Súbelo en el sitio de AniList.';

  @override
  String get malXmlSaveFailed => 'No se pudo guardar el archivo XML.';

  @override
  String importAnimeLabel(int count) {
    return 'Animes: $count';
  }

  @override
  String importMangaLabel(int count) {
    return 'Mangas: $count';
  }

  @override
  String importMalUser(String username) {
    return 'MAL: $username';
  }

  @override
  String get imported => 'Importados';

  @override
  String get skipped => 'Omitidos';

  @override
  String get noMatch => 'Sin coincidencia';

  @override
  String get failures => 'Fallos';

  @override
  String get importCancelled => 'Importación cancelada';

  @override
  String get importInterrupted => 'Importación interrumpida';

  @override
  String get importFinished => 'Importación completada';

  @override
  String get lists => 'Listas';

  @override
  String get favorites => 'Favoritos';

  @override
  String detailsCount(int count) {
    return 'Detalles ($count)';
  }

  @override
  String importNoMatchItem(String name) {
    return '• Sin coincidencia: $name';
  }

  @override
  String importFailedItem(String name) {
    return '• Falló: $name';
  }

  @override
  String get newImport => 'Nueva importación';

  @override
  String get done => 'Listo';

  @override
  String favoriteAlreadySaved(String label) {
    return '$label • Ya guardado';
  }

  @override
  String favoriteNoMatch(String label) {
    return '$label • Sin coincidencia';
  }

  @override
  String get anime => 'Animes';

  @override
  String get manga => 'Mangas';

  @override
  String get characters => 'Personajes';

  @override
  String get studios => 'Estudios';

  @override
  String get noRecentActivities => 'Sin actividades recientes';

  @override
  String get noPublicActivityInFilter =>
      'No hay actividad pública en este filtro.';

  @override
  String get noAnimeStats => 'Sin estadísticas de anime';

  @override
  String get noMangaStats => 'Sin estadísticas de manga';

  @override
  String get noAnimeStatsMessage =>
      'Añade animes a tu lista para ver tus estadísticas.';

  @override
  String get noMangaStatsMessage =>
      'Añade mangas a tu lista para ver tus estadísticas.';

  @override
  String get malImportSynced => '¡Importación de MAL sincronizada!';

  @override
  String get couldNotOpenBrowser => 'No se pudo abrir en el navegador.';

  @override
  String get profileTitle => 'Perfil';

  @override
  String get settings => 'Ajustes';

  @override
  String get profileLoadError => 'No se pudo cargar el perfil';

  @override
  String get overview => 'Resumen';

  @override
  String get stats => 'Estadísticas';

  @override
  String get appearance => 'Apariencia';

  @override
  String get importFromMalSubtitle => 'Listas, fechas, favoritos y XML';

  @override
  String aboutApp(String appName) {
    return 'Acerca de $appName';
  }

  @override
  String versionLabel(String version) {
    return 'Versión $version';
  }

  @override
  String get signOut => 'Cerrar sesión';

  @override
  String get leaveGuestMode => 'Salir del modo invitado';

  @override
  String get guestMode => 'Modo invitado';

  @override
  String get dynamicCoverColor => 'Color dinámico según la portada';

  @override
  String get dynamicCoverColorSubtitle =>
      'Adapta los colores de la pantalla del anime a su portada';

  @override
  String get unofficialClient => 'Cliente no oficial de AniList.';

  @override
  String get openAniListInBrowser => 'Abrir AniList en el navegador';

  @override
  String connectionsTitle(String username) {
    return 'Conexiones de @$username';
  }

  @override
  String followersCount(int count) {
    return 'Seguidores ($count)';
  }

  @override
  String followingCount(int count) {
    return 'Siguiendo ($count)';
  }

  @override
  String get profileNotFound => 'Perfil no encontrado';

  @override
  String get monthJanShort => 'Ene';

  @override
  String get monthFebShort => 'Feb';

  @override
  String get monthMarShort => 'Mar';

  @override
  String get monthAprShort => 'Abr';

  @override
  String get monthMayShort => 'May';

  @override
  String get monthJunShort => 'Jun';

  @override
  String get monthJulShort => 'Jul';

  @override
  String get monthAugShort => 'Ago';

  @override
  String get monthSepShort => 'Sep';

  @override
  String get monthOctShort => 'Oct';

  @override
  String get monthNovShort => 'Nov';

  @override
  String get monthDecShort => 'Dic';

  @override
  String get yesterday => 'Ayer';

  @override
  String get noActivity => 'sin actividad';

  @override
  String get oneActivity => '1 actividad';

  @override
  String activitiesCount(int count) {
    return '$count actividades';
  }

  @override
  String get activityHistory => 'Historial de actividad';

  @override
  String recentActionsCount(int count) {
    return '$count acciones recientes';
  }

  @override
  String get less => 'Menos';

  @override
  String get more => 'Más';

  @override
  String get common => 'Común';

  @override
  String get topGenres => 'Géneros principales';

  @override
  String get viewStats => 'Ver estadísticas';

  @override
  String get guest => 'Invitado';

  @override
  String get profileGuestMessage =>
      'Inicia sesión con tu cuenta de AniList para ver tu perfil y estadísticas y sincronizar tus listas.';

  @override
  String get followsYou => 'Te sigue';

  @override
  String get blockUser => 'Bloquear';

  @override
  String get unblockUser => 'Desbloquear';

  @override
  String get blocked => 'Bloqueado';

  @override
  String blockUserQuestion(String name) {
    return '¿Bloquear a $name?';
  }

  @override
  String unblockUserQuestion(String name) {
    return '¿Desbloquear a $name?';
  }

  @override
  String get blockOnSiteExplanation =>
      'Esto se hace en el sitio de AniList, con tu sesión iniciada allí: en el perfil de la persona, toca la flechita en la esquina superior izquierda de la portada.';

  @override
  String get report => 'Denunciar';

  @override
  String get reportPostQuestion => '¿Denunciar esta publicación?';

  @override
  String get reportOnSiteExplanation =>
      'Esto se hace en el sitio de AniList, con tu sesión iniciada allí: toca el texto de la publicación y luego el signo de exclamación (!) que aparece en ella. La denuncia la leen los moderadores de AniList.';

  @override
  String sinceYear(int year) {
    return 'Desde $year';
  }

  @override
  String get follow => 'Seguir';

  @override
  String get showLess => 'Mostrar menos';

  @override
  String get readFullBio => 'Leer biografía completa';

  @override
  String get noStatsYet => 'Aún no hay estadísticas registradas.';

  @override
  String titlesUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'títulos',
      one: 'título',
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
    );
    return '$_temp0';
  }

  @override
  String get titlesLower => 'títulos';

  @override
  String daysWithEpisodes(String count) {
    return 'días ($count eps)';
  }

  @override
  String chaptersWithVolumes(String count) {
    return 'caps. ($count vols)';
  }

  @override
  String get meanScoreLower => 'nota media';

  @override
  String get friendScore => 'Nota del amigo';

  @override
  String get score => 'Nota';

  @override
  String get clearAll => 'Limpiar todo';

  @override
  String get listLoadError => 'No se pudo cargar la lista';

  @override
  String get emptyList => 'Lista vacía';

  @override
  String get noTitlesMatchFilters =>
      'Ningún título coincide con los filtros actuales.';

  @override
  String get noTitlesInStatus => 'No hay títulos en este estado.';

  @override
  String get clearFilters => 'Limpiar filtros';

  @override
  String removeFilter(String filter) {
    return 'Quitar $filter';
  }

  @override
  String get formats => 'Formatos';

  @override
  String get iLikedMore => 'Me gustó más';

  @override
  String get mostLikedMore => 'A la mayoría le gustó más';

  @override
  String youScore(String score) {
    return 'Tú $score';
  }

  @override
  String avgScore(String score) {
    return 'Media $score';
  }

  @override
  String get releaseYears => 'Años de estreno';

  @override
  String get meanScore => 'Nota media';

  @override
  String get scoreDistribution => 'Distribución de notas';

  @override
  String get details => 'Detalles';

  @override
  String get total => 'Total';

  @override
  String titlesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos',
      one: '1 título',
    );
    return '$_temp0';
  }

  @override
  String daysWatched(String count) {
    return '$count días vistos';
  }

  @override
  String chaptersRead(String count) {
    return '$count capítulos leídos';
  }

  @override
  String hoursAndEpisodes(String hours, String episodes) {
    return '$hours horas • $episodes episodios';
  }

  @override
  String volumesCompleted(String count) {
    return '$count volúmenes completados';
  }

  @override
  String get meanPerAnime => 'Media / anime';

  @override
  String get meanPerManga => 'Media / manga';

  @override
  String get listStatus => 'Estado de la lista';

  @override
  String get chapters => 'Capítulos';

  @override
  String showMoreCount(int count) {
    return 'Ver más (+$count)';
  }

  @override
  String savedTitle(String title) {
    return 'Guardado: $title';
  }

  @override
  String get removeFromListQuestion => '¿Quitar de la lista?';

  @override
  String removeFromListConfirm(String title) {
    return '¿Quitar \"$title\" de tu lista de AniList?';
  }

  @override
  String get remove => 'Quitar';

  @override
  String get removedFromList => 'Quitado de tu lista.';

  @override
  String get episodesWatched => 'Episodios vistos';

  @override
  String get chaptersReadLabel => 'Capítulos leídos';

  @override
  String get setEpisode => 'Definir episodio';

  @override
  String get setChapter => 'Definir capítulo';

  @override
  String get volumesRead => 'Volúmenes leídos';

  @override
  String get setVolume => 'Definir volumen';

  @override
  String get rewatches => 'Revisionados';

  @override
  String get rereads => 'Relecturas';

  @override
  String get personalNotesHint => 'Notas personales (opcional)';

  @override
  String get privateEntry => 'Entrada privada (no aparece en el feed)';

  @override
  String get removeFromList => 'Quitar de la lista';

  @override
  String get saveChanges => 'Guardar cambios';

  @override
  String get ascending => 'Ascendente';

  @override
  String get descending => 'Descendente';

  @override
  String showTitlesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mostrar $count títulos',
      one: 'Mostrar 1 título',
    );
    return '$_temp0';
  }

  @override
  String movedTo(String title, String status) {
    return '$title movido a $status.';
  }

  @override
  String finishedLeftTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos ya terminados',
      one: '1 título ya terminado',
    );
    return '$_temp0';
  }

  @override
  String finishedLeftMessage(int count, String status) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Todavía están en $status',
      one: 'Todavía está en $status',
    );
    return '$_temp0';
  }

  @override
  String finishedLeftAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Marcar como completados',
      one: 'Marcar como completado',
    );
    return '$_temp0';
  }

  @override
  String get finishedLeftSheetTitle => 'Ya terminados';

  @override
  String finishedLeftSheetHint(String status) {
    return 'Toca para dejar alguno en $status.';
  }

  @override
  String get finishedLeftSheetNote =>
      'La fecha de finalización queda vacía: nada contará como terminado hoy.';

  @override
  String finishedLeftConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Marcar $count como completados',
      one: 'Marcar 1 como completado',
    );
    return '$_temp0';
  }

  @override
  String get pickAtLeastOne => 'Elige al menos uno';

  @override
  String get pickAll => 'Marcar todos';

  @override
  String get pickNone => 'Desmarcar todos';

  @override
  String titlesMovedTo(int count, String status) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos movidos a $status.',
      one: '1 título movido a $status.',
    );
    return '$_temp0';
  }

  @override
  String get undo => 'Deshacer';

  @override
  String nothingFoundFor(String query) {
    return 'No se encontró nada para \"$query\".';
  }

  @override
  String get viewAnimePage => 'Ver página del anime';

  @override
  String get viewMangaPage => 'Ver página del manga';

  @override
  String get releasing => 'En emisión';

  @override
  String get comingSoon => 'Próximamente';

  @override
  String get hiatus => 'En pausa';

  @override
  String get cancelled => 'Cancelado';

  @override
  String volumesSuffix(int count) {
    return ' • $count vol';
  }

  @override
  String get premieresSoon => 'Se estrena pronto';

  @override
  String get enterValue => 'Introduce un valor.';

  @override
  String get invalidNumber => 'Número no válido.';

  @override
  String maxAllowed(int max) {
    return 'Máximo permitido: $max.';
  }

  @override
  String get set => 'Definir';

  @override
  String get start => 'Empezar';

  @override
  String get notificationPreferencesTitle => 'Preferencias de notificaciones';

  @override
  String get preferencesLoadError => 'No se pudieron cargar las preferencias';

  @override
  String get animeAndMangaHeader => 'ANIMES Y MANGAS';

  @override
  String get notifNewEpisodes => 'Nuevos episodios en emisión';

  @override
  String get notifNewEpisodesSubtitle =>
      'Avisar cuando salga un episodio de un anime de tu lista';

  @override
  String get notifRelated => 'Nuevas temporadas y relacionados';

  @override
  String get notifRelatedSubtitle =>
      'Avisar cuando anuncien una continuación, película u OVA de algo de tu lista';

  @override
  String get notifReplies => 'Respuestas a tus actividades';

  @override
  String get notifSubscribed => 'Actividades que sigues';

  @override
  String get notifSubscribedSubtitle =>
      'Actividades con la campana activada en el Feed';

  @override
  String get notifLikes => 'Me gusta';

  @override
  String get notifMentions => 'Menciones (@tú)';

  @override
  String get notifNewFollowers => 'Nuevos seguidores';

  @override
  String get allNotificationsRead =>
      'Todas las notificaciones marcadas como leídas.';

  @override
  String get markAllRead => 'Marcar todas como leídas';

  @override
  String get notificationPreferences => 'Preferencias de notificaciones';

  @override
  String get notificationsLoadError =>
      'No se pudieron cargar las notificaciones';

  @override
  String get allCaughtUp => 'Todo al día';

  @override
  String get notificationsEmptyMessage =>
      'Los nuevos episodios, respuestas, me gusta y seguidores aparecerán aquí.';

  @override
  String get retryShort => 'Reintentar';

  @override
  String get timeAgoNow => 'ahora';

  @override
  String errorRateLimited(int seconds) {
    return 'Se alcanzó el límite de solicitudes de AniList. Espera $seconds s.';
  }

  @override
  String rateLimitWaiting(int seconds) {
    return 'AniList limita las solicitudes por minuto. Continuamos en $seconds s…';
  }

  @override
  String get offlineShowingSaved => 'Sin internet. Mostrando datos guardados.';

  @override
  String get errorOffline =>
      'Sin conexión a internet. Revisa tu red e inténtalo de nuevo.';

  @override
  String get errorTimeout =>
      'AniList tardó demasiado en responder. Inténtalo de nuevo.';

  @override
  String get errorUnreachable =>
      'No se pudo conectar con AniList en este momento.';

  @override
  String get errorSessionExpired =>
      'Sesión caducada o token no válido. Vuelve a iniciar sesión desde Ajustes.';

  @override
  String errorUnexpectedResponse(int status) {
    return 'Respuesta inesperada del servidor (HTTP $status).';
  }

  @override
  String errorHttp(int status) {
    return 'Error HTTP $status al consultar AniList.';
  }

  @override
  String get errorEmptyData => 'AniList devolvió datos vacíos.';

  @override
  String errorApi(String detail) {
    return 'Error de la API de AniList: $detail';
  }

  @override
  String get errorApiGeneric => 'Error de la API de AniList.';

  @override
  String get errorEmailNotVerified =>
      'Verifica el correo de tu cuenta de AniList para publicar estados.';

  @override
  String get errorPostingTooFast =>
      'Espera un poco antes de publicar otro estado.';

  @override
  String get errorSecureStorage =>
      'No se pudieron guardar tus credenciales de forma segura en el dispositivo.';

  @override
  String get errorSignOut => 'No se pudo cerrar la sesión de forma segura.';

  @override
  String get errorInvalidToken => 'Pega un token válido de AniList.';

  @override
  String get errorTokenAuth => 'No se pudo autenticar este token.';

  @override
  String get errorInvalidAccount => 'Cuenta de AniList no válida.';

  @override
  String get errorSignInRequired =>
      'Inicia sesión con tu cuenta de AniList para continuar.';

  @override
  String get errorAuthBrowser =>
      'No se pudo abrir el navegador para iniciar sesión.';

  @override
  String get errorAuthInvalidResponse =>
      'Respuesta de autenticación no válida de AniList.';

  @override
  String errorAuthDenied(String reason) {
    return 'Inicio de sesión cancelado o rechazado: $reason';
  }

  @override
  String get errorSaveEntry => 'No se pudo guardar la entrada en AniList.';

  @override
  String get errorEntryChanged =>
      'Este título ha cambiado en tu lista. Revisa lo que tiene ahora y guarda de nuevo.';

  @override
  String get errorRemoveEntry => 'No se pudo quitar este título.';

  @override
  String get errorMediaNotFound => 'Título no encontrado en AniList.';

  @override
  String get errorRequestFailed => 'Fallo inesperado al consultar AniList.';

  @override
  String errorUserNotFound(String username) {
    return 'Usuario \"$username\" no encontrado.';
  }

  @override
  String get errorFollow => 'No se pudo actualizar el seguimiento.';

  @override
  String get errorStatusEmpty => 'Escribe algo antes de publicar.';

  @override
  String errorStatusTooShort(String min) {
    return 'El estado necesita al menos $min caracteres.';
  }

  @override
  String get errorStatusPost => 'No se pudo publicar el estado.';

  @override
  String get errorDeleteActivity => 'No se pudo eliminar la actividad.';

  @override
  String get errorLikeActivity => 'No se pudo dar me gusta a la actividad.';

  @override
  String get errorSubscribe =>
      'No se pudo actualizar la suscripción a la actividad.';

  @override
  String get errorReplyEmpty => 'Escribe un comentario antes de enviar.';

  @override
  String get errorReplyPost => 'No se pudo publicar el comentario.';

  @override
  String get errorDeleteReply => 'No se pudo eliminar el comentario.';

  @override
  String get errorLikeReply => 'No se pudo dar me gusta al comentario.';

  @override
  String get errorCharacterNotFound => 'Personaje no encontrado.';

  @override
  String get errorStaffNotFound => 'Persona no encontrada.';

  @override
  String get errorUnexpected => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get malErrorEmptyXml => 'Archivo XML vacío.';

  @override
  String get malErrorGzip => 'No se pudo descomprimir el archivo .xml.gz.';

  @override
  String get malErrorInvalidXml =>
      'Archivo XML no válido. Selecciona una exportación oficial de MyAnimeList.';

  @override
  String get malErrorUnrecognizedXml =>
      'Formato XML no reconocido como exportación de MyAnimeList.';

  @override
  String get malErrorNoXmlEntries =>
      'No se encontraron entradas de anime o manga en el archivo XML.';

  @override
  String get malErrorOffline =>
      'Sin conexión a internet al acceder a MyAnimeList.';

  @override
  String get malErrorTimeout => 'MyAnimeList tardó demasiado en responder.';

  @override
  String get malErrorPrivateOrNotFound =>
      'Lista privada o usuario no encontrado en MyAnimeList.';

  @override
  String get malErrorPrivateList => 'Lista privada o no válida en MyAnimeList.';

  @override
  String get malErrorProfileNotFound => 'Perfil no encontrado en MyAnimeList.';

  @override
  String get malErrorRateLimited =>
      'Se alcanzó el límite de solicitudes de MyAnimeList. Inténtalo en unos instantes.';

  @override
  String malErrorHttp(int status) {
    return 'Error HTTP $status al obtener la lista de MyAnimeList.';
  }

  @override
  String get malErrorUnexpectedResponse =>
      'Respuesta inesperada de MyAnimeList.';

  @override
  String get malErrorFavoritesUnavailable =>
      'Favoritos no disponibles o perfil no encontrado.';

  @override
  String malErrorFavoritesHttp(int status) {
    return 'No se pudieron cargar los favoritos de MyAnimeList (HTTP $status).';
  }

  @override
  String get malErrorInvalidUsername =>
      'Introduce un usuario o enlace válido de MyAnimeList.';

  @override
  String malErrorNothingAccessible(String username) {
    return 'No se pudo acceder a las listas ni a los favoritos de \"$username\".';
  }

  @override
  String get malErrorNothingSelected =>
      'Selecciona al menos un elemento para importar.';

  @override
  String get mediaTypeAnime => 'Anime';

  @override
  String get mediaTypeManga => 'Manga';

  @override
  String get seasonWinter => 'Invierno';

  @override
  String get seasonSpring => 'Primavera';

  @override
  String get seasonSummer => 'Verano';

  @override
  String get seasonFall => 'Otoño';

  @override
  String get airingNow => 'Disponible';

  @override
  String get roleMain => 'Principal';

  @override
  String get roleSupporting => 'Secundario';

  @override
  String get roleBackground => 'Extra';

  @override
  String get relationSequel => 'Secuela';

  @override
  String get relationPrequel => 'Precuela';

  @override
  String get relationAdaptation => 'Adaptación';

  @override
  String get relationSource => 'Obra original';

  @override
  String get relationSideStory => 'Historia paralela';

  @override
  String get relationSpinOff => 'Spin-off';

  @override
  String get relationAlternative => 'Alternativa';

  @override
  String get relationParent => 'Principal';

  @override
  String get relationSummary => 'Resumen';

  @override
  String get relationCharacter => 'Personaje';

  @override
  String get relationOther => 'Otro';

  @override
  String get relationCompilation => 'Compilación';

  @override
  String get relationContains => 'Contiene';

  @override
  String get unitEpisodeShort => 'ep';

  @override
  String get unitChapterShort => 'cap';

  @override
  String get noSynopsis => 'Sin sinopsis disponible.';

  @override
  String get formatTvShort => 'Corto';

  @override
  String get formatMovie => 'Película';

  @override
  String get formatSpecial => 'Especial';

  @override
  String get formatMusic => 'Música';

  @override
  String get formatNovel => 'Novela ligera';

  @override
  String get formatOneShot => 'One-shot';

  @override
  String get sourceOriginal => 'Original';

  @override
  String get sourceWebNovel => 'Novela web';

  @override
  String get sourceVisualNovel => 'Novela visual';

  @override
  String get sourceGame => 'Videojuego';

  @override
  String get sourceNovel => 'Novela';

  @override
  String get sourceComic => 'Cómic';

  @override
  String get sourceDoujinshi => 'Doujinshi';

  @override
  String get sourceLiveAction => 'Live action';

  @override
  String get sourceMultimedia => 'Multimedia';

  @override
  String get sourcePictureBook => 'Libro ilustrado';

  @override
  String get sourceGameVn => 'Juego / VN';

  @override
  String get otherPlural => 'Otros';

  @override
  String get mediaStatusFinished => 'Finalizado';

  @override
  String get mediaStatusReleasing => 'En emisión';

  @override
  String get mediaStatusNotYetReleased => 'Sin estrenar';

  @override
  String get mediaStatusCancelled => 'Cancelado';

  @override
  String get mediaStatusHiatus => 'En pausa';

  @override
  String get unknown => 'Desconocido';

  @override
  String get listStatusWatching => 'Viendo';

  @override
  String get listStatusReading => 'Leyendo';

  @override
  String get listStatusPlanning => 'Planeados';

  @override
  String get listStatusCompleted => 'Completados';

  @override
  String get listStatusPaused => 'En pausa';

  @override
  String get listStatusDropped => 'Abandonados';

  @override
  String get listStatusRewatching => 'Reviendo';

  @override
  String get listStatusRereading => 'Releyendo';

  @override
  String get sortRecommended => 'Recomendados';

  @override
  String get sortCompletion => 'Finalización';

  @override
  String get sortRemaining => 'Restantes';

  @override
  String get onThisDeviceHeader => 'EN ESTE DISPOSITIVO';

  @override
  String get aniListAccountHeader => 'TU CUENTA DE ANILIST';

  @override
  String get dataHeader => 'DATOS';

  @override
  String get aboutHeader => 'ACERCA DE';

  @override
  String get orderHeader => 'ORDEN';

  @override
  String get appLanguage => 'Idioma de la app';

  @override
  String get defaultOrderAppValue => 'Predeterminado';

  @override
  String get defaultOrderCustomValue => 'Personalizado';

  @override
  String get scoresHeader => 'PUNTUACIONES';

  @override
  String get scoringSystem => 'Sistema de puntuación';

  @override
  String get scoreFormat100 => '100 puntos (75/100)';

  @override
  String get scoreFormat10Decimal => '10 puntos con decimales (7.5/10)';

  @override
  String get scoreFormat10 => '10 puntos (7/10)';

  @override
  String get scoreFormat5 => '5 estrellas';

  @override
  String get scoreFormat3 => '3 caritas';

  @override
  String get savedInAniListNote =>
      'Se guarda en tu cuenta y también vale en el sitio de AniList.';

  @override
  String get animeMangaSettings => 'Anime y manga';

  @override
  String get titlesHeader => 'TÍTULOS';

  @override
  String get titleLanguage => 'Idioma de los títulos';

  @override
  String get titleLanguageRomaji => 'Romaji (Shingeki no Kyojin)';

  @override
  String get titleLanguageEnglish => 'Inglés (Attack on Titan)';

  @override
  String get titleLanguageNative => 'Japonés (進撃の巨人)';

  @override
  String get staffNames => 'Nombres de personas';

  @override
  String get staffNameRomajiWestern => 'Nombre y apellido (Eren Yeager)';

  @override
  String get staffNameRomaji => 'Apellido y nombre (Yeager Eren)';

  @override
  String get staffNameNative => 'Japonés (エレン・イェーガー)';

  @override
  String get contentHeader => 'CONTENIDO';

  @override
  String get adultContent => 'Contenido adulto';

  @override
  String get adultContentSubtitle =>
      'Muestra títulos +18 en toda la app. Tus listas siempre los incluyen';

  @override
  String get advancedScoring => 'Puntuación avanzada';

  @override
  String get advancedScoringSubtitle =>
      'Una nota por categoría; la general es su media';

  @override
  String get advancedScoringUnsupported =>
      'No funciona con estrellas ni caritas';

  @override
  String get scoringCategories => 'Categorías';

  @override
  String get addCategory => 'Añadir categoría';

  @override
  String get categoryName => 'Nombre de la categoría';

  @override
  String removeCategory(String name) {
    return 'Quitar $name';
  }

  @override
  String get scoreByCategory => 'NOTA POR CATEGORÍA';

  @override
  String categoriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categorías',
      one: '1 categoría',
    );
    return '$_temp0';
  }

  @override
  String get savedOnDeviceNote => 'Se guarda en este dispositivo.';

  @override
  String get appearanceSubtitle => 'Notas, lista, barra inferior';

  @override
  String get notificationsSubtitle => 'Episodios, temporadas, social';

  @override
  String get listsSubtitle => 'Sistema de puntuación, orden';

  @override
  String get animeMangaSubtitle => 'Idioma de los títulos, nombres, etc.';

  @override
  String get listsSettings => 'Listas';

  @override
  String get defaultOrder => 'Orden predeterminado';

  @override
  String get sortUpdated => 'Actualizado';

  @override
  String get sortYourScore => 'Tu nota';

  @override
  String get sortScore => 'Nota';

  @override
  String get sortAniListScore => 'Nota de AniList';

  @override
  String get sortTitle => 'Título';

  @override
  String get filterAll => 'Todos';

  @override
  String get filterNewEpisodes => 'Con ep nuevo';

  @override
  String get filterReleasing => 'En emisión';

  @override
  String get filterFinished => 'Finalizados';

  @override
  String get filterNotYetReleased => 'Próximamente';

  @override
  String get filterHiatus => 'En pausa';

  @override
  String get viewModeDetailed => 'Detallada';

  @override
  String get viewModeCompact => 'Compacta';

  @override
  String get viewModeGrid => 'Cuadrícula';

  @override
  String get scoreStyleMinimal => 'Minimalista';

  @override
  String get scoreStyleCompact => 'Compacto';

  @override
  String get scoreStyleRank => 'Rango';

  @override
  String get notifCategoryAll => 'Todas';

  @override
  String get notifCategoryActivity => 'Actividad';

  @override
  String get notifCategoryAiring => 'Episodios';

  @override
  String get notifCategoryFollows => 'Seguidores';

  @override
  String get notifCategoryMedia => 'Catálogo';

  @override
  String get duoFilterBothWatching => 'Viendo juntos';

  @override
  String get duoFilterBothCompleted => 'Completados juntos';

  @override
  String get duoSortAgreement => 'Mayor afinidad';

  @override
  String get duoSortDisagreement => 'Mayor divergencia';

  @override
  String get duoSortFriendScore => 'Nota del amigo';

  @override
  String get duoFilterCompleted => 'Completados';

  @override
  String get duoFilterHighScore => 'Nota ≥ 8';

  @override
  String get duoFilterCurrent => 'En curso';

  @override
  String get duoSortTopScore => 'Mayor nota';

  @override
  String duoConfidenceHigh(int count) {
    return 'Confianza alta ($count notas en común)';
  }

  @override
  String duoConfidenceMedium(int count) {
    return 'Confianza media ($count notas en común)';
  }

  @override
  String get duoConfidenceLowOne => 'Estimación inicial (1 nota en común)';

  @override
  String duoConfidenceLow(int count) {
    return 'Estimación inicial ($count notas en común)';
  }

  @override
  String activityWatchedEp(String range) {
    return 'Vio el ep. $range de ';
  }

  @override
  String activityWatchedEps(String range) {
    return 'Vio los eps. $range de ';
  }

  @override
  String get activityWatched => 'Vio ';

  @override
  String activityReadCh(String range) {
    return 'Leyó el cap. $range de ';
  }

  @override
  String activityReadChs(String range) {
    return 'Leyó los caps. $range de ';
  }

  @override
  String get activityRead => 'Leyó ';

  @override
  String get activityCompleted => 'Completó ';

  @override
  String get activityPlansToRead => 'Planea leer ';

  @override
  String get activityPlansToWatch => 'Planea ver ';

  @override
  String get activityDropped => 'Abandonó ';

  @override
  String get activityPaused => 'Pausó ';

  @override
  String youAndFriend(String name) {
    return 'Tú y $name';
  }

  @override
  String get notStartedYet => 'Va a empezar';

  @override
  String youAndCount(int count) {
    return 'Tú y $count más';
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
    );
    return '$_temp0';
  }

  @override
  String get feedFilterAll => 'Todo';

  @override
  String get feedFilterLists => 'Listas';

  @override
  String get feedFilterPosts => 'Publicaciones';

  @override
  String notifEpisodeOf(int episode) {
    return 'Episodio $episode de ';
  }

  @override
  String get notifNewEpisodeOf => 'Nuevo episodio de ';

  @override
  String get notifAired => ' ya se emitió.';

  @override
  String get notifFollowing => ' empezó a seguirte.';

  @override
  String get notifFollowRequest => ' te envió una solicitud para seguirte.';

  @override
  String get notifFollowAccepted => ' aceptó tu solicitud para seguirle.';

  @override
  String get notifActivityReply => ' comentó en tu actividad.';

  @override
  String get notifActivityReplySubscribed =>
      ' comentó en una actividad que sigues.';

  @override
  String get notifActivityLike => ' le gustó tu actividad.';

  @override
  String get notifActivityReplyLike => ' le gustó tu comentario.';

  @override
  String get notifActivityMention => ' te mencionó en una actividad.';

  @override
  String get notifActivityMessage => ' envió un mensaje a tu perfil.';

  @override
  String get notifThreadMention => ' te mencionó en el foro.';

  @override
  String get notifThreadReply => ' te respondió en el foro.';

  @override
  String get notifThreadSubscribed => ' comentó en un tema que sigues.';

  @override
  String get notifThreadCommentLike => ' le gustó tu comentario en el foro.';

  @override
  String get notifThreadLike => ' le gustó tu tema en el foro.';

  @override
  String get notifRelatedAdded => ' se añadió como obra relacionada.';

  @override
  String get notifDataChanged => ' tuvo sus datos actualizados en AniList.';

  @override
  String get notifMerged => ' se fusionó en el catálogo.';

  @override
  String get notifDeleted => ' se eliminó del catálogo de AniList.';

  @override
  String get notifGeneric => ' generó una notificación.';

  @override
  String get sortTrending => 'Tendencia';

  @override
  String get sortPopularity => 'Más populares';

  @override
  String get sortTopScore => 'Mejor nota';

  @override
  String get sortNewest => 'Más recientes';

  @override
  String get oneActiveDayHint => '1 día activo • toca un día';

  @override
  String activeDaysHint(int count) {
    return '$count días activos • toca un día';
  }

  @override
  String get oneTitleIn => '1 título en ';

  @override
  String titlesIn(int count) {
    return '$count títulos en ';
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
    return 'Obteniendo la lista de animes de $username...';
  }

  @override
  String malStepFetchingMangaList(String username) {
    return 'Obteniendo la lista de mangas de $username...';
  }

  @override
  String malStepFetchingAnimeCount(int count) {
    return 'Obteniendo animes ($count cargados)...';
  }

  @override
  String malStepFetchingMangaCount(int count) {
    return 'Obteniendo mangas ($count cargados)...';
  }

  @override
  String malStepFetchingFavorites(String username) {
    return 'Obteniendo los favoritos de $username...';
  }

  @override
  String get malStepMatchingFavorites => 'Relacionando favoritos en AniList...';

  @override
  String get malStepStarting => 'Iniciando importación...';

  @override
  String get malStepCheckingAnime => 'Revisando tu lista actual de animes...';

  @override
  String get malStepCheckingManga => 'Revisando tu lista actual de mangas...';

  @override
  String malStepWaitingRateLimit(int seconds) {
    return 'Esperando el límite de AniList ($seconds s)...';
  }

  @override
  String malStepMappingAnime(int count) {
    return 'Asignando $count IDs de animes...';
  }

  @override
  String malStepMappingManga(int count) {
    return 'Asignando $count IDs de mangas...';
  }

  @override
  String get malStepImportingAnime => 'Importando animes...';

  @override
  String get malStepImportingManga => 'Importando mangas...';

  @override
  String malStepImportingAnimeCount(int count, int total) {
    return 'Importando animes ($count/$total)...';
  }

  @override
  String malStepImportingMangaCount(int count, int total) {
    return 'Importando mangas ($count/$total)...';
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
  String get followingLower => 'siguiendo';

  @override
  String get detailsSectionHeader => 'DETALLES';

  @override
  String get socialSectionHeader => 'SOCIAL';

  @override
  String get signingInTitle => 'Vinculando tu cuenta';

  @override
  String get signingInMessage =>
      'Obteniendo tu perfil y tus listas de AniList.';

  @override
  String get goToExplore => 'Ir a Explorar';

  @override
  String nextEpisodeIn(int episode, String countdown) {
    return 'Ep. $episode en $countdown';
  }

  @override
  String nextEpisodeInDays(int days, int episode) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Ep. $episode en $days días',
      one: 'Ep. $episode en 1 día',
    );
    return '$_temp0';
  }

  @override
  String episodesToWatch(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episodios por ver',
      one: '1 episodio por ver',
    );
    return '$_temp0';
  }

  @override
  String chaptersToRead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capítulos por leer',
      one: '1 capítulo por leer',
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
  String get recentSearches => 'Búsquedas recientes';

  @override
  String get removeRecentSearch => 'Quitar del historial';

  @override
  String seeAllResultsFor(String query) {
    return 'Ver todos los resultados de \"$query\"';
  }

  @override
  String get noSuggestionsHint =>
      'Aún no hay sugerencias: AniList busca palabras completas, así que termina la palabra o mira todos los resultados.';

  @override
  String get suggestionsPausedHint =>
      'Las sugerencias están en pausa un momento, para no agotar el límite de peticiones de AniList. Mira todos los resultados para buscar ahora.';

  @override
  String addedToList(String title, String status) {
    return '$title añadida a $status.';
  }

  @override
  String get episodeAlertsChannel => 'Episodios nuevos';

  @override
  String get episodeAlertsChannelDescription =>
      'Cuando sale un episodio de un anime que estás viendo.';

  @override
  String episodeAlertBody(int episode) {
    return 'Salió el episodio $episode';
  }

  @override
  String get activityAlertsChannel => 'Actividad de AniList';

  @override
  String get activityAlertsChannelDescription =>
      'Respuestas, me gusta, menciones, seguidores y lanzamientos de tu cuenta de AniList.';

  @override
  String get phoneNotificationsBlocked =>
      'Las notificaciones de AniX están desactivadas en este teléfono, así que ninguna de estas llega.';

  @override
  String get phoneNotificationsAllow => 'Permitir';

  @override
  String get phoneNotificationsBattery =>
      'Android puede retener o descartar estos avisos para ahorrar batería. Deja que AniX funcione en segundo plano para que siempre lleguen.';

  @override
  String get updateAvailableTitle => 'Actualización disponible';

  @override
  String updateVersion(String version) {
    return 'Versión $version';
  }

  @override
  String updateVersionWithSize(String version, String sizeMb) {
    return 'Versión $version · $sizeMb MB';
  }

  @override
  String updateDownloading(int percent) {
    return 'Descargando… $percent%';
  }

  @override
  String get updateLater => 'Más tarde';

  @override
  String get updateNow => 'Actualizar';

  @override
  String get updateErrorDownload =>
      'No se pudo descargar la actualización. Inténtalo de nuevo en un momento.';

  @override
  String get updateErrorCorrupt =>
      'La descarga llegó dañada. Inténtalo de nuevo.';

  @override
  String get copyText => 'Copiar texto';

  @override
  String get textCopied => 'Texto copiado';

  @override
  String get moreOptions => 'Más opciones';

  @override
  String get season => 'Temporada';

  @override
  String get anySeason => 'Todas';

  @override
  String get decrease => 'Disminuir';

  @override
  String get increase => 'Aumentar';

  @override
  String get startDate => 'Fecha de inicio';

  @override
  String get endDate => 'Fecha de fin';

  @override
  String get clearDate => 'Borrar fecha';

  @override
  String get sortOrder => 'Orden';

  @override
  String get sortLatest => 'Recientes';

  @override
  String get sortOldest => 'Antiguos';

  @override
  String get sortBestFirst => 'Mejores antes';

  @override
  String get sortBestLast => 'Mejores al final';

  @override
  String get sortHighest => 'Mayores';

  @override
  String get sortLowest => 'Menores';

  @override
  String get sortMost => 'Más';

  @override
  String get sortFewest => 'Menos';

  @override
  String get sortAToZ => 'A a Z';

  @override
  String get sortZToA => 'Z a A';

  @override
  String get sortNextEpisode => 'Próx. episodio';

  @override
  String get sortLength => 'Duración';

  @override
  String get sortAdded => 'Añadido';

  @override
  String get sortReleaseDate => 'Estreno';

  @override
  String get sortByPopularity => 'Popularidad';

  @override
  String get sortFinishDate => 'Final';

  @override
  String get sortAniListScoreShort => 'Nota AniList';

  @override
  String get sortSooner => 'Antes';

  @override
  String get sortLater => 'Después';

  @override
  String get sortShortest => 'Cortos';

  @override
  String get sortLongest => 'Largos';

  @override
  String get sortLeast => 'Menos';

  @override
  String get pickInclude => 'Incluir';

  @override
  String get pickExclude => 'Excluir';

  @override
  String pickedOut(String name) {
    return 'Sin $name';
  }

  @override
  String get pickModeHint => 'Qué hace un toque';

  @override
  String get listEndMessage => 'Llegaste al final';

  @override
  String milestoneAnimeCompleted(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '¡$countString animes completados!';
  }

  @override
  String milestoneMangaCompleted(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '¡$countString mangas completados!';
  }

  @override
  String milestoneEpisodesWatched(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '¡$countString episodios vistos!';
  }

  @override
  String milestoneChaptersRead(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '¡$countString capítulos leídos!';
  }

  @override
  String get editProfileImagesTitle => 'Avatar y banner';

  @override
  String get editProfileImagesBody =>
      'AniList solo permite cambiar estas imágenes en su sitio web. Guárdalas allí y vuelve a la app: tu perfil se actualiza solo.';

  @override
  String get editProfileImagesAction => 'Abrir ajustes de AniList';

  @override
  String get activityThisWeek => 'Esta semana';

  @override
  String get activityLastWeek => 'La semana pasada';

  @override
  String get activityEarlier => 'Antes';

  @override
  String activityUpdatesCount(int count) {
    return '$count actualizaciones';
  }

  @override
  String get duoSameScore => 'Misma nota';

  @override
  String duoScoresApart(String gap) {
    return 'Discrepan por $gap';
  }

  @override
  String duoScoreGap(String gap) {
    return 'Diferencia de $gap';
  }

  @override
  String duoYouAnd(String name) {
    return 'Tú y $name';
  }

  @override
  String get duoAffinityLabel => 'de afinidad';

  @override
  String get duoHowCalculated => 'Cómo se calcula';

  @override
  String get duoHoldToSave => 'mantén uno para guardarlo';

  @override
  String notifEpisodeRange(int first, int last) {
    return 'Episodios $first a $last';
  }

  @override
  String notifEpisodeCount(int count) {
    return '$count episodios';
  }

  @override
  String get notifEpisodesOfJoin => ' de ';

  @override
  String get notifAiredMany => ' ya se emitieron.';

  @override
  String notifCount(int count) {
    return '$count avisos';
  }

  @override
  String get notifUnread => 'No leída';

  @override
  String notifEpisodeNumber(int episode) {
    return 'Episodio $episode';
  }

  @override
  String calendarEpisodeIn(int episode, String time) {
    return 'Ep. $episode · en $time';
  }

  @override
  String calendarEpisodeAired(int episode) {
    return 'Ep. $episode · ya salió';
  }

  @override
  String get calendarOnMyList => 'En mi lista';

  @override
  String get statsMostWatched => 'Lo que más ves';

  @override
  String get statsMostRead => 'Lo que más lees';

  @override
  String get statsMostSeenOther => 'Lo que más aparece';

  @override
  String get statsYouVsMost => 'Tú frente a la mayoría';

  @override
  String statsNameVsMost(String name) {
    return '$name frente a la mayoría';
  }

  @override
  String get statsLikedMore => 'Le gustó más';

  @override
  String get statsLikedLess => 'Le gustó menos';

  @override
  String get statsStudios => 'Estudios';

  @override
  String get statsSource => 'Origen';

  @override
  String get statsLegendWatched => 'Cuánto ves';

  @override
  String get statsLegendRead => 'Cuánto lees';

  @override
  String get statsLegendLiked => 'Cuánto te gusta';

  @override
  String get statsShareOfTotal => 'Parte de cada uno en el total';

  @override
  String get statsBubbleSize => 'Tamaño: títulos';

  @override
  String get statsHighestMean => 'La nota media más alta';

  @override
  String get statsLowestMean => 'La nota media más baja';

  @override
  String statsRankByTitles(int rank) {
    return 'N.º $rank en títulos';
  }

  @override
  String get duoTasteTitle => 'Sus gustos';

  @override
  String get duoTasteCaption => '% de la lista de cada uno';

  @override
  String get duoTasteSimilar => 'Parecidos aquí';

  @override
  String get duoTasteMoreYours => 'Más presente en tu lista';

  @override
  String duoTasteMoreTheirs(String name) {
    return 'Más presente en la lista de $name';
  }

  @override
  String get duoSideBySide => 'Lado a lado';

  @override
  String get duoHoursWatched => 'Horas vistas';

  @override
  String get duoEpisodes => 'Episodios';

  @override
  String get duoVolumes => 'Volúmenes';

  @override
  String get duoTitles => 'Títulos';

  @override
  String get duoScoresTitle => 'Cómo puntúan';

  @override
  String get duoScoresCaption => '% de las notas de cada uno';

  @override
  String duoScoreName(int score) {
    return 'Nota $score';
  }

  @override
  String duoYouStricter(String mine, String name, String theirs) {
    return 'Tú exiges más: tu media es $mine, la de $name es $theirs';
  }

  @override
  String duoNameStricter(String name, String theirs, String mine) {
    return '$name exige más: media $theirs, la tuya es $mine';
  }

  @override
  String duoSimilarStrictness(String mine, String name, String theirs) {
    return 'Exigencia parecida: tu media es $mine, la de $name es $theirs';
  }

  @override
  String get duoDisagreeTitle => 'Dónde no coinciden';

  @override
  String get duoYouLikedMore => 'A ti te gustó más';

  @override
  String duoNameLikedMore(String name) {
    return 'A $name le gustó más';
  }

  @override
  String statsShareOfList(int percent) {
    return '$percent% de la lista';
  }

  @override
  String statsShareOfScores(int percent) {
    return '$percent% de las notas';
  }

  @override
  String get statsPeakYear => 'El año con más títulos';

  @override
  String get statsHoursLower => 'horas';

  @override
  String get seeAll => 'Ver todo';

  @override
  String get statsHours => 'Horas';

  @override
  String timeAgoDaysRange(int from, int to) {
    return 'hace $from–$to d';
  }

  @override
  String timeAgoHoursRange(int from, int to) {
    return 'hace $from–$to h';
  }

  @override
  String feedDeckAnimeCount(int count) {
    return '$count animes';
  }

  @override
  String feedDeckMangaCount(int count) {
    return '$count mangas';
  }

  @override
  String feedDeckTitleCount(int count) {
    return '$count títulos';
  }

  @override
  String feedDeckTitles(String first, String second, int count) {
    return '$first, $second y $count más';
  }

  @override
  String get feedTabAll => 'Todos';

  @override
  String get feedTabFriends => 'Amigos';

  @override
  String get feedDeckWatched => 'Vio episodios de ';

  @override
  String get feedDeckRead => 'Leyó capítulos de ';

  @override
  String get giveScore => 'Puntuar';

  @override
  String countToWatch(int count) {
    return '$count por ver';
  }

  @override
  String rewatchedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'revisto $count veces',
      one: 'revisto 1 vez',
    );
    return '$_temp0';
  }

  @override
  String rereadTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'releído $count veces',
      one: 'releído 1 vez',
    );
    return '$_temp0';
  }

  @override
  String get markNextEpisode => 'Marcar el próximo episodio como visto';

  @override
  String get markNextChapter => 'Marcar el próximo capítulo como leído';

  @override
  String get viewModeSection => 'Vista';

  @override
  String get pickTapHint => 'Toca para incluir, otra vez para ocultar';

  @override
  String get searchTagsHint => 'Buscar etiqueta';

  @override
  String get loadingTags => 'Cargando…';

  @override
  String get searchGenresHint => 'Buscar género';

  @override
  String withoutGenre(String genre) {
    return 'sin $genre';
  }

  @override
  String get yearSingle => 'Un año';

  @override
  String get yearSince => 'Desde';

  @override
  String get yearBetween => 'Entre';

  @override
  String get postingRulesTitle => 'Antes de publicar';

  @override
  String get postingRulesMessage =>
      'Lo que escribes va a AniList y cualquiera puede verlo. Nada de acoso, odio, amenazas, contenido sexual, spam o algo ilegal.';

  @override
  String get acceptTerms => 'Aceptar los términos y continuar';

  @override
  String get termsOfUse => 'Términos de uso';

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String get contactDeveloper => 'Contacto';

  @override
  String get malExportHint =>
      'Exporta tu lista en MyAnimeList (Settings > Export) y elige el archivo aquí.';

  @override
  String get duoShare => 'Compartir comparación';

  @override
  String get duoCardStyleSuri => 'Con Suri';

  @override
  String get duoCardStyleFaces => 'Fotos';

  @override
  String get duoCardStyleCover => 'Portada';

  @override
  String get duoCardStyleScoreboard => 'Marcador';

  @override
  String get shareImage => 'Compartir imagen';

  @override
  String get shareImageFailed =>
      'No se pudo compartir la imagen. Inténtalo de nuevo.';

  @override
  String duoCardImageLabel(String me, String friend, int percent) {
    return '$me y $friend: $percent% de afinidad';
  }

  @override
  String duoCardNames(String me, String friend) {
    return '$me y $friend';
  }

  @override
  String duoCardInCommon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos en común',
      one: '1 título en común',
    );
    return '$_temp0';
  }

  @override
  String get duoCardAffinity => 'Afinidad';

  @override
  String get duoTierSoulmates => 'Almas gemelas';

  @override
  String get duoTierNearlySame => 'Gustos casi iguales';

  @override
  String get duoTierGoodMatch => 'Combinan bien';

  @override
  String get duoTierHalfway => 'Mitad y mitad';

  @override
  String get duoTierApartAnime => 'Cada uno con su anime';

  @override
  String get duoTierApartManga => 'Cada uno con su manga';

  @override
  String get duoCardLoved => 'A los dos les encanta';

  @override
  String get duoCardAgreed => 'Al menos coinciden en esto';

  @override
  String get duoCardShared => 'En la lista de ambos';

  @override
  String duoCardSameScore(String score) {
    return 'Los dos le dieron $score';
  }

  @override
  String duoCardScores(String mine, String friend) {
    return 'Notas $mine y $friend';
  }

  @override
  String get duoCardFight => 'Aquí hay pelea';

  @override
  String duoCardGave(String me, String mine, String friend, String theirs) {
    return '$me le dio $mine, $friend le dio $theirs';
  }

  @override
  String get duoCardNoFight => 'Ninguna nota por la que pelear';

  @override
  String get duoCardTagline => 'Comparación de AniList';

  @override
  String yearCardOpen(String year) {
    return 'Tu $year en imágenes';
  }

  @override
  String get yearCardOpenHint => 'Mira y comparte lo que terminaste';

  @override
  String get yearCardStylePoster => 'Póster';

  @override
  String get yearCardStylePodium => 'Podio';

  @override
  String get yearCardStyleMonths => 'Meses';

  @override
  String get yearCardStyleNumbers => 'Números';

  @override
  String yearCardMine(String year) {
    return 'Mi $year';
  }

  @override
  String yearCardPodium(String year) {
    return 'Mi podio\nde $year';
  }

  @override
  String yearCardCovers(String year) {
    return '$year en portadas';
  }

  @override
  String yearCardOf(String name, String year) {
    return 'El $year de $name';
  }

  @override
  String yearCardFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'títulos terminados',
      one: 'título terminado',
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
    );
    return '$_temp0';
  }

  @override
  String yearCardInMonth(String month) {
    return 'en $month';
  }

  @override
  String yearCardAboutDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cerca de $count días',
      one: 'cerca de un día entero',
    );
    return '$_temp0';
  }

  @override
  String yearCardAnimeAndManga(int anime, int manga) {
    return '$anime de anime, $manga de manga';
  }

  @override
  String get yearCardOnlyAnime => 'todo anime';

  @override
  String get yearCardOnlyManga => 'todo manga';

  @override
  String get yearCardFavorite => 'El favorito del año';

  @override
  String get yearCardHighlight => 'Uno del año';

  @override
  String yearCardScore(String score) {
    return 'Nota $score';
  }

  @override
  String yearCardGenre(String genre) {
    return 'Género del año: $genre';
  }

  @override
  String yearCardBusiest(String month) {
    return 'El mes más lleno: $month';
  }

  @override
  String yearCardMoreChapters(String count) {
    return 'Y $count capítulos leídos';
  }

  @override
  String yearCardNext(String year) {
    return 'Que venga $year';
  }

  @override
  String yearCardImageLabel(String name, int count, String year) {
    return '$name: $count títulos terminados en $year';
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
    );
    return '$_temp0';
  }

  @override
  String seriesEpisodes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episodios',
      one: '1 episodio',
    );
    return '$_temp0';
  }

  @override
  String seriesSeason(int number) {
    return 'Temporada $number';
  }

  @override
  String seriesSeasonPart(int number, int part) {
    return 'Temporada $number, parte $part';
  }

  @override
  String get seriesFavorite => 'Tu preferida';

  @override
  String seriesYears(int from, int to) {
    return '$from a $to';
  }

  @override
  String mediaYourScore(String score) {
    return 'Tu nota $score';
  }

  @override
  String get mediaNotStarted => 'Aún sin empezar';

  @override
  String get mediaWatchedAll => 'Lo has visto todo';

  @override
  String get mediaReadAll => 'Lo has leído todo';

  @override
  String mediaFinishedOn(String date) {
    return 'Terminado: $date';
  }

  @override
  String premieresInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se estrena en $count días',
      one: 'Se estrena mañana',
      zero: 'Se estrena hoy',
    );
    return '$_temp0';
  }

  @override
  String episodesUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'episodios',
      one: 'episodio',
    );
    return '$_temp0';
  }

  @override
  String get mediaAdd => 'Añadir';

  @override
  String get mediaWantToWatch => 'Quiero verlo';

  @override
  String get mediaWantToRead => 'Quiero leerlo';

  @override
  String get mediaRewatch => 'Volver a ver';

  @override
  String get mediaReread => 'Releer';

  @override
  String get mediaStudio => 'Estudio';

  @override
  String get entryEditAll => 'Editar todo';

  @override
  String get entryEditAllHint => 'Fechas, notas, privacidad y quitarlo';

  @override
  String get entryRemoveScore => 'Quitar la nota';

  @override
  String get seriesNotOnList => 'Fuera de tu lista';

  @override
  String get seriesPlan => 'Planear';

  @override
  String get seriesExtras => 'Más de esta serie';

  @override
  String get reviews => 'Reseñas';

  @override
  String reviewLikes(int likes, int total) {
    return 'Les gustó a $likes de $total';
  }

  @override
  String get reviewSpoiler => 'Spoiler, toca para ver';

  @override
  String get reviewImage => 'Abrir imagen';

  @override
  String get reviewVideo => 'Abrir vídeo';

  @override
  String get reviewSortMostLiked => 'Más gustadas';

  @override
  String get reviewSortNewest => 'Más recientes';

  @override
  String get reviewQuestion => '¿Te gustó esta reseña?';

  @override
  String get reviewLike => 'Me gustó';

  @override
  String get reviewDislike => 'No me gustó';

  @override
  String get signInToVote =>
      'Inicia sesión con tu cuenta de AniList para votar en las reseñas.';

  @override
  String get reviewsLoadError => 'No se pudieron cargar las reseñas';

  @override
  String get reviewLoadError => 'No se pudo cargar la reseña';

  @override
  String get reviewsEmptyTitle => 'Aún no hay reseñas';

  @override
  String get reviewsEmptyMessage => 'Nadie ha reseñado este título en AniList.';

  @override
  String get discussions => 'Discusiones';

  @override
  String get discussion => 'Discusión';

  @override
  String get threadSortRecent => 'Últimas respuestas';

  @override
  String get threadSortMostReplied => 'Más comentadas';

  @override
  String threadLastReply(String when) {
    return 'Último comentario $when';
  }

  @override
  String get threadsLoadError => 'No se pudieron cargar las discusiones';

  @override
  String get threadsEmptyTitle => 'Aún no hay discusiones';

  @override
  String get threadsEmptyMessage =>
      'Nadie ha abierto una discusión sobre este título en AniList.';

  @override
  String get errorThreadNotFound => 'Discusión no encontrada.';

  @override
  String get errorActivityNotFound =>
      'Actividad no encontrada. Puede que se haya eliminado.';

  @override
  String get activityLoadError => 'No se pudo cargar la actividad';

  @override
  String get threadLoadError => 'No se pudo cargar la discusión';

  @override
  String get seeAllComments => 'Ver todos los comentarios';

  @override
  String get like => 'Me gusta';

  @override
  String get openInBrowser => 'Abrir en el navegador';

  @override
  String get signInToLike =>
      'Inicia sesión con tu cuenta de AniList para dar me gusta.';

  @override
  String get comments => 'Comentarios';

  @override
  String get mediaGenresAndTags => 'Géneros y etiquetas';

  @override
  String get mediaTags => 'Etiquetas';

  @override
  String get mediaTagSpoilersTitle => 'Spoilers';

  @override
  String mediaTagSpoilers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mostrar $count spoilers',
      one: 'Mostrar 1 spoiler',
    );
    return '$_temp0';
  }

  @override
  String get mediaRankings => 'Ranking';

  @override
  String get mediaRankingAllTime => 'Histórico';

  @override
  String get mediaHighestRated => 'Mejor nota';

  @override
  String get mediaMostPopular => 'Más popular';

  @override
  String get mediaOnLists => 'En las listas de la gente';

  @override
  String mediaPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'personas',
      one: 'persona',
    );
    return '$_temp0';
  }

  @override
  String get mediaPeopleHeader => 'Personas';

  @override
  String get mediaShare => 'Parte';

  @override
  String mediaShareOfScores(String percent) {
    return '$percent de las notas';
  }

  @override
  String mediaShareOfLists(String percent) {
    return '$percent de las listas';
  }

  @override
  String get mediaStatsEmptyTitle => 'Sin estadísticas todavía';

  @override
  String get mediaStatsEmptyMessage =>
      'Nadie tiene este título en su lista en AniList.';

  @override
  String mediaScoreName(String score) {
    return 'Nota $score';
  }

  @override
  String get findPeopleAction => 'Buscar personas';

  @override
  String get friendsSearchHint => 'Buscar personas...';

  @override
  String get discoverPeople => 'Descubrir';

  @override
  String get pinFriends => 'Fijar amigos';

  @override
  String get pinFriendsTitle => 'Elige quién va primero';

  @override
  String get friendsPinned => 'Fijados';

  @override
  String get friendsPostedRecently => 'Publicaron hace poco';

  @override
  String get friendsAllByName => 'Todos, de A a Z';

  @override
  String get friendsYours => 'Tus amigos';

  @override
  String get friendsOnAniList => 'En AniList';

  @override
  String get peopleLikeYou => 'Personas como tú';

  @override
  String get peopleLikeYouHint => 'Siguen los mismos títulos que tú';

  @override
  String get peopleLikeYouEmpty =>
      'Sin sugerencias ahora. Vienen de los títulos que estás viendo o leyendo.';

  @override
  String titlesInCommon(String titles) {
    return 'En común: $titles';
  }

  @override
  String watchingTitleLine(String title) {
    return 'Viendo $title';
  }

  @override
  String readingTitleLine(String title) {
    return 'Leyendo $title';
  }

  @override
  String get mediaTabCast => 'Reparto';

  @override
  String get mediaTabSocial => 'Social';

  @override
  String seeAllOf(String section) {
    return 'Ver todo: $section';
  }

  @override
  String get voiceLanguage => 'Idioma de las voces';

  @override
  String get mediaStudios => 'Estudio y productores';

  @override
  String get mediaAuthors => 'Autores';

  @override
  String get mediaInformation => 'Más información';

  @override
  String get mediaEpisodes => 'Episodios';

  @override
  String get mediaVolumes => 'Volúmenes';

  @override
  String get mediaAired => 'Emisión';

  @override
  String get mediaPublished => 'Publicación';

  @override
  String dateRangeOngoing(String start) {
    return '$start – ahora';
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
  String get trailer => 'Tráiler';

  @override
  String get showAsTable => 'Mostrar en tabla';

  @override
  String get showAsChart => 'Mostrar en gráfico';

  @override
  String get castEmptyTitle => 'Aún sin reparto';

  @override
  String get castEmptyMessage =>
      'AniList no tiene personajes ni equipo de este título.';

  @override
  String threadEpisode(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Episodios',
      one: 'Episodio',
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
    );
    return '$_temp0';
  }

  @override
  String get forumTitle => 'Foro';

  @override
  String get forumSearchHint => 'Buscar en el foro';

  @override
  String get forumShowNews => 'Ver respuestas nuevas';

  @override
  String get forumEpisodes => 'Episodios de la semana';

  @override
  String get forumConversations => 'Conversaciones';

  @override
  String forumLastReply(String when) {
    return 'Última respuesta $when';
  }

  @override
  String forumReplies(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString respuestas',
      one: '1 respuesta',
      zero: 'Sin respuestas',
    );
    return '$_temp0';
  }

  @override
  String get forumLoadError => 'No se pudo cargar el foro';

  @override
  String get forumNoMatchTitle => 'No se encontró ninguna discusión';

  @override
  String get forumNoMatchMessage =>
      'Prueba con otras palabras u otra categoría.';

  @override
  String get threadSortNewest => 'Discusiones nuevas';

  @override
  String get followThread => 'Recibir avisos de nuevos comentarios';

  @override
  String get unfollowThread => 'Dejar de recibir avisos de esta discusión';

  @override
  String get threadFollowed => 'Recibirás avisos de nuevos comentarios';

  @override
  String get threadUnfollowed => 'Ya no recibirás avisos';

  @override
  String get errorFollowThread =>
      'No se pudieron cambiar los avisos de esta discusión.';

  @override
  String get forumResults => 'Resultados';

  @override
  String forumMoreReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ver $count respuestas más',
      one: 'Ver 1 respuesta más',
    );
    return '$_temp0';
  }

  @override
  String get forumFollowedEmptyTitle => 'No sigues ninguna discusión';

  @override
  String get forumFollowedEmptyMessage =>
      'Toca la campana en una discusión para recibir avisos de nuevos comentarios.';

  @override
  String get commentSortOldest => 'Más antiguos';

  @override
  String get commentSortNewest => 'Más nuevos';

  @override
  String get threadOrder => 'Orden';

  @override
  String get threadLocked => 'Cerrada: no admite nuevas respuestas';

  @override
  String get forumCategoryAll => 'Todas';

  @override
  String get forumCategoryAnime => 'Anime';

  @override
  String get forumCategoryManga => 'Manga';

  @override
  String get forumCategoryReleases => 'Episodios y capítulos';

  @override
  String get forumCategoryRecommendations => 'Recomendaciones';

  @override
  String get forumCategoryNews => 'Noticias';

  @override
  String get forumCategoryGeneral => 'General';

  @override
  String get forumCategoryLightNovels => 'Novelas ligeras';

  @override
  String get forumCategoryVisualNovels => 'Novelas visuales';

  @override
  String get forumCategoryGaming => 'Videojuegos';

  @override
  String get forumCategoryMusic => 'Música';

  @override
  String get forumCategoryForumGames => 'Juegos del foro';

  @override
  String get forumCategoryEvents => 'Eventos';

  @override
  String get forumCategoryApps => 'Apps de AniList';

  @override
  String get forumCategoryListCustomisation => 'Personalización de listas';

  @override
  String get forumCategorySiteFeedback => 'Sugerencias para el sitio';

  @override
  String get forumCategoryBugReports => 'Errores del sitio';

  @override
  String get forumCategoryAnnouncements => 'Avisos de AniList';

  @override
  String get reply => 'Responder';

  @override
  String get replyWriteHint => 'Escribe tu respuesta';

  @override
  String get replySend => 'Enviar';

  @override
  String get replyPreview => 'Vista previa';

  @override
  String get replyKeepWriting => 'Editar';

  @override
  String get replyPosted => '¡Respuesta publicada en AniList!';

  @override
  String get signInToReply =>
      'Inicia sesión con tu cuenta de AniList para responder.';

  @override
  String get markBold => 'Negrita';

  @override
  String get markItalic => 'Cursiva';

  @override
  String get markLink => 'Enlace';

  @override
  String get markSpoiler => 'Spoiler';

  @override
  String get aniXForumTitle => 'Foro de AniX';

  @override
  String get aniXForumLine => 'Ayuda a mejorar la app';

  @override
  String get aniXForumAsk => '¿Qué le falta a AniX?';

  @override
  String get aniXWrite => 'Escribir';

  @override
  String get aniXSuggestions => 'Sugerencias';

  @override
  String get aniXProblems => 'Problemas';

  @override
  String get aniXQuestions => 'Dudas';

  @override
  String get aniXCriticisms => 'Críticas';

  @override
  String get aniXOthers => 'Otros temas';

  @override
  String get aniXSuggestion => 'Sugerencia';

  @override
  String get aniXProblem => 'Problema';

  @override
  String get aniXQuestion => 'Duda';

  @override
  String get aniXCriticism => 'Crítica';

  @override
  String get aniXOther => 'Otro tema';

  @override
  String get aniXSuggestionHint => 'Algo nuevo o diferente';

  @override
  String get aniXProblemHint => 'Algo que no funciona';

  @override
  String get aniXQuestionHint => 'Cómo hacer algo';

  @override
  String get aniXCriticismHint => 'Lo que no está bien';

  @override
  String get aniXSuggest => 'Sugerir';

  @override
  String get aniXTellProblem => 'Avisar';

  @override
  String get aniXAskQuestion => 'Preguntar';

  @override
  String get aniXCriticize => 'Criticar';

  @override
  String get aniXMostVotedFirst => 'Más votadas primero';

  @override
  String get aniXNewestFirst => 'Más recientes primero';

  @override
  String get aniXLatest => 'Novedades';

  @override
  String get aniXMine => 'Las tuyas';

  @override
  String get aniXMineOnlyHere => 'Solo este teléfono abre esta lista';

  @override
  String aniXMineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count publicaciones',
      one: '1 publicación',
      zero: 'Nada todavía',
    );
    return '$_temp0';
  }

  @override
  String aniXMineNews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count con novedades de AniX',
      one: '1 con novedades de AniX',
      zero: 'Sin novedades',
    );
    return '$_temp0';
  }

  @override
  String get aniXMineEmptyTitle => 'Nada tuyo por aquí';

  @override
  String get aniXMineEmptyMessage => 'Lo que escribas aparece en esta lista.';

  @override
  String get aniXEmptyTitle => 'Nada por aquí todavía';

  @override
  String get aniXEmptyMessage =>
      'Sé la primera persona en enviar una idea, duda o crítica.';

  @override
  String get aniXEmptyTeam => 'Lo que apruebes aparece aquí.';

  @override
  String get aniXProgressReceived => 'Recibida';

  @override
  String get aniXProgressPlanned => 'Planeada';

  @override
  String get aniXProgressStarted => 'En curso';

  @override
  String get aniXProgressDone => 'Completada';

  @override
  String get aniXProgressDeclined => 'No planeada';

  @override
  String get aniXProgressAnswered => 'Respondida';

  @override
  String get aniXProblemReceived => 'Recibido';

  @override
  String get aniXProblemStarted => 'En corrección';

  @override
  String get aniXProblemDone => 'Corregido';

  @override
  String get aniXProblemDeclined => 'No planeado';

  @override
  String get aniXWaiting => 'Esperando aprobación';

  @override
  String get aniXRefused => 'No publicada';

  @override
  String get aniXWaitingExplanation =>
      'Por ahora solo tú lo ves. Te avisamos cuando aparezca para todos.';

  @override
  String get aniXRefusedTitle => 'No se publicó';

  @override
  String get aniXRefusalOffTopic =>
      'Este espacio es solo para hablar de la app.';

  @override
  String get aniXRefusalDuplicate => 'Ya existe una igual.';

  @override
  String get aniXRefusalOffensive => 'Tiene algo ofensivo o spam.';

  @override
  String get aniXRefusalOther => 'No encaja en este espacio.';

  @override
  String get aniXTalk => 'Hablar con AniX';

  @override
  String get aniXAnswered => 'AniX respondió';

  @override
  String get aniXReceivedTitle => 'Lo recibimos';

  @override
  String get aniXReceivedMessage =>
      'AniX todavía no respondió. Lo verás aquí cuando cambie.';

  @override
  String get aniXWantToo => 'Yo también';

  @override
  String get aniXHappensToo => 'A mí también';

  @override
  String aniXPeopleToo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas también',
      one: '1 persona también',
      zero: '',
    );
    return '$_temp0';
  }

  @override
  String get aniXReplies => 'Respuestas';

  @override
  String get aniXNoReplies => 'Nadie más ha respondido todavía.';

  @override
  String get aniXPrivateTalk => 'Conversación privada';

  @override
  String get aniXPrivateExplanation => 'Solo tú y AniX ven esta conversación';

  @override
  String get aniXMessage => 'Mensaje';

  @override
  String get aniXAskType => '¿Qué quieres contarnos?';

  @override
  String get aniXTitleHint => 'Título';

  @override
  String get aniXTextHint => 'Cuéntanos más';

  @override
  String get aniXWhoSees => '¿Quién puede verlo?';

  @override
  String get aniXEveryone => 'Todos';

  @override
  String get aniXEveryoneHint => 'Aparece después de la aprobación';

  @override
  String get aniXOnlyAniX => 'Solo AniX';

  @override
  String get aniXOnlyAniXHint => 'Una conversación privada';

  @override
  String get aniXSentTitle => '¡Lo recibimos!';

  @override
  String get aniXSentPublic =>
      'Aparece para todos después de la aprobación. Te avisamos cuando AniX responda.';

  @override
  String get aniXSentPrivate =>
      'Solo tú y AniX lo ven. Te avisamos cuando responda.';

  @override
  String get aniXSeeMine => 'Ver la mía';

  @override
  String get aniXShowsAfterApproval =>
      'Aparece para todos después de la aprobación.';

  @override
  String get aniXReportTitle => '¿Qué está mal?';

  @override
  String get aniXReportSpam => 'Spam o publicidad';

  @override
  String get aniXReportAbuse => 'Ofensa o acoso';

  @override
  String get aniXReportSpoiler => 'Spoiler sin aviso';

  @override
  String get aniXReportOther => 'Otro motivo';

  @override
  String get aniXReported => 'Denuncia enviada';

  @override
  String get aniXBlock => 'Bloquear a esta persona';

  @override
  String get aniXBlockHint => 'Dejas de ver lo que escribe aquí';

  @override
  String get aniXBlockedDone => 'Persona bloqueada';

  @override
  String get aniXBlockedPeople => 'Personas bloqueadas';

  @override
  String get aniXUnblock => 'Desbloquear';

  @override
  String get aniXDeleteQuestion => '¿Eliminar?';

  @override
  String get aniXDeleteExplanation =>
      'Las respuestas se van con ella y no se puede deshacer.';

  @override
  String get aniXDeleteReplyExplanation => 'No se puede deshacer.';

  @override
  String get aniXDeleted => 'Eliminada';

  @override
  String get aniXErase => 'Eliminar mis datos del foro';

  @override
  String get aniXEraseQuestion => '¿Eliminar todo del foro?';

  @override
  String get aniXEraseExplanation =>
      'Lo que se escribió y votó en este teléfono, en el foro de AniX, desaparece y no se puede deshacer. Tu cuenta de AniList no cambia.';

  @override
  String get aniXErased => 'Datos del foro eliminados';

  @override
  String get aniXTermsMessage =>
      'Lo que escribes en el foro de AniX aparece con tu nombre y tu foto de AniList. Si es para todos, solo después de la aprobación. Nada de acoso, odio, amenazas, contenido sexual, spam o algo ilegal.';

  @override
  String get aniXKeeps => 'Lo que guarda el foro';

  @override
  String get aniXKeepsName => 'Tu nombre y tu foto de AniList';

  @override
  String get aniXKeepsPosts => 'Lo que escribas y tus votos';

  @override
  String get aniXKeepsNoAccess => 'Nunca el acceso a tu cuenta ni tus listas';

  @override
  String get aniXKeepsOnlyHere =>
      '“Las tuyas” solo se abre en este teléfono. Si cambias de aparato o reinstalas la app, dejas de ver lo que escribiste';

  @override
  String get aniXKeepsErase => 'Eliminas todo cuando quieras, en “Las tuyas”';

  @override
  String get helpAndSuggestions => 'Ayuda y sugerencias';

  @override
  String get helpAndSuggestionsSubtitle => 'Ideas, problemas y dudas';

  @override
  String get aniXErrorUnavailable =>
      'El foro no responde ahora. Inténtalo más tarde.';

  @override
  String get aniXErrorNotFound => 'Esto ya no está aquí.';

  @override
  String get aniXErrorLimit =>
      'Ya enviaste bastante. Espera a que AniX lo vea o inténtalo mañana.';

  @override
  String get aniXErrorTooFast => 'Demasiado rápido. Inténtalo en un minuto.';

  @override
  String get aniXErrorTooLong => 'El texto es demasiado largo.';

  @override
  String get aniXErrorBanned => 'Ya no puedes escribir en este foro.';

  @override
  String get aniXErrorLocked => 'Esta discusión ya no acepta respuestas.';

  @override
  String get aniXErrorNotOpen => 'Esto aún no se publicó.';

  @override
  String get aniXErrorKey =>
      'El teléfono no pudo guardar lo que abre tus publicaciones. Inténtalo de nuevo.';

  @override
  String get aniXSignIn =>
      'Inicia sesión con tu cuenta de AniList para participar.';

  @override
  String aniXPublicKind(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'suggestion': 'Sugerencia pública',
      'problem': 'Problema público',
      'question': 'Duda pública',
      'criticism': 'Crítica pública',
      'other': 'Otro tema, público',
    });
    return '$_temp0';
  }

  @override
  String aniXPrivateKind(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'suggestion': 'Sugerencia privada',
      'problem': 'Problema privado',
      'question': 'Duda privada',
      'criticism': 'Crítica privada',
      'other': 'Otro tema, privado',
    });
    return '$_temp0';
  }

  @override
  String get aniXSeen => 'Todos lo ven';

  @override
  String get aniXMoreOptions => 'Más opciones';

  @override
  String get aniXNewAnswer => 'Novedad de AniX';

  @override
  String get aniXModeration => 'Moderación';

  @override
  String aniXWaitingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count en espera',
      one: '1 en espera',
      zero: 'Nada en espera',
    );
    return '$_temp0';
  }

  @override
  String get aniXWaitsForYou => 'Algo te espera';

  @override
  String get aniXQueueEmptyTitle => 'Todo al día';

  @override
  String get aniXQueueEmptyMessage => 'Nada te espera ahora.';

  @override
  String get aniXQueueNext => 'Después de esta';

  @override
  String get aniXQueueReply => 'Respuesta';

  @override
  String aniXQueueIn(String title) {
    return 'En “$title”';
  }

  @override
  String aniXQueueReport(String reasons) {
    return 'Denuncia: $reasons';
  }

  @override
  String get aniXApprove => 'Aprobar';

  @override
  String get aniXApproveOnly => 'Solo aprobar';

  @override
  String get aniXApproveAndAnswer => 'Aprobar y responder';

  @override
  String get aniXRefuse => 'Rechazar';

  @override
  String get aniXRefuseTitle => '¿Por qué rechazarla?';

  @override
  String get aniXRefuseExplanation =>
      'La persona ve el motivo y puede hablar con AniX.';

  @override
  String get aniXRefuseOffTopic => 'Fuera de tema';

  @override
  String get aniXRefuseDuplicate => 'Ya existe una igual';

  @override
  String get aniXRefuseOffensive => 'Ofensiva o con spam';

  @override
  String get aniXRefuseOther => 'Otro motivo';

  @override
  String get aniXRefuseWrite => 'Tú lo escribes';

  @override
  String get aniXRefuseHint => 'Lo que la persona leerá';

  @override
  String get aniXKeep => 'Mantener';

  @override
  String get aniXDeleteAndBan => 'Eliminar y expulsar a la persona';

  @override
  String get aniXBanQuestion => '¿Expulsar a esta persona?';

  @override
  String get aniXBanExplanation =>
      'Esto se elimina para siempre, lo demás que escribió deja de verse, y ya no podrá escribir en el foro de AniX.';

  @override
  String get aniXBan => 'Expulsar';

  @override
  String get aniXBanned => 'Persona expulsada';

  @override
  String get aniXLater => 'Después';

  @override
  String get aniXNoAnswerNeeded => 'No necesita respuesta';

  @override
  String get aniXAnswerAs => 'Responder como AniX';

  @override
  String get aniXProgress => 'Progreso';

  @override
  String get aniXChangeProgress => 'Cambiar el progreso';

  @override
  String get aniXPublishAndAnswer => 'Publicar y responder';

  @override
  String get aniXLock => 'Cerrar a respuestas';

  @override
  String get aniXUnlock => 'Abrir a respuestas';

  @override
  String get aniXPublished => 'Publicada';

  @override
  String get aniXRefusedDone => 'Rechazada';

  @override
  String get aniXKept => 'Mantenida';

  @override
  String get aniXAnswerSent => 'Respuesta enviada';

  @override
  String get aniXSaved => 'Cambiada';

  @override
  String aniXPrivateWith(String name) {
    return 'Solo $name y AniX ven esta conversación';
  }

  @override
  String get aniXTeamOnly =>
      'Este teléfono habla como AniX, así que no escribe, vota ni da me gusta como persona.';

  @override
  String get aniXPaired => 'Este teléfono ahora modera el foro de AniX';

  @override
  String get aniXStopModerating => 'Dejar de moderar en este teléfono';

  @override
  String get aniXStopExplanation =>
      'Las respuestas quedan. Para volver a moderar hace falta otro QR.';

  @override
  String get aniXStop => 'Dejar';

  @override
  String get aniXErrorCode =>
      'Este código ya no sirve. Genera otro en el ordenador.';

  @override
  String get aniXAlertsChannel => 'Foro de AniX';

  @override
  String get aniXAlertsChannelDescription =>
      'Cuando AniX responde lo que escribiste';

  @override
  String get aniXAnnouncement => 'Anuncio';

  @override
  String get aniXAnnouncements => 'Anuncios';

  @override
  String get aniXAnnounceAsk => '¿Una novedad para contar?';

  @override
  String get aniXAnnounce => 'Anunciar';

  @override
  String get aniXAnnounceNew => 'Nuevo anuncio';

  @override
  String get aniXAnnounceCorrect => 'Corregir el anuncio';

  @override
  String get aniXAnnounceNote =>
      'Un idioma basta. Quien usa la app recibe una notificación.';

  @override
  String get aniXAnnounceCorrectNote => 'No se avisa a nadie otra vez.';

  @override
  String aniXAnnounceMissing(String language) {
    return 'Falta el título o el texto en $language.';
  }

  @override
  String get aniXAnnouncePublish => 'Publicar';

  @override
  String get aniXAnnounced => 'Anuncio publicado';

  @override
  String get aniXAnnouncementsEmpty => 'Aún no hay anuncios';

  @override
  String get aniXAnnouncementsEmptyMessage =>
      'Las novedades de la app aparecen aquí.';

  @override
  String get aniXAnnouncementsError => 'No se pudieron cargar los anuncios';

  @override
  String get aniXDeleteAnnouncement =>
      'Desaparece para todos y no se puede deshacer.';

  @override
  String get aniXAnnouncementsChannel => 'Anuncios de AniX';

  @override
  String get aniXAnnouncementsChannelDescription =>
      'Novedades de la app, de vez en cuando';

  @override
  String get notifAnnouncements => 'Anuncios de AniX';

  @override
  String get notifAnnouncementsSubtitle => 'Novedades de la app';

  @override
  String get aniXGuideTitle => 'Este foro es sobre la app';

  @override
  String get aniXGuideMessage =>
      'El de anime y manga es el de AniList, al lado.';

  @override
  String get aniXGuideWrite => 'Escribe';

  @override
  String get aniXGuideWriteMessage =>
      'Una sugerencia, un problema, una duda o una crítica.';

  @override
  String get aniXGuideVote => 'Vota';

  @override
  String get aniXGuideVoteMessage =>
      'Las sugerencias más votadas aparecen primero.';

  @override
  String get aniXGuideAnswer => 'Recibe la respuesta';

  @override
  String get aniXGuideAnswerMessage =>
      'AniX responde aquí y te avisa en el teléfono.';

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
      other: '$count días',
      one: '1 día',
      zero: '$count días',
    );
    return '$_temp0';
  }

  @override
  String monthsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meses',
      one: '1 mes',
      zero: '$count meses',
    );
    return '$_temp0';
  }

  @override
  String yearsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count años',
      one: '1 año',
      zero: '$count años',
    );
    return '$_temp0';
  }

  @override
  String amountInSpan(String amount, String span) {
    return '$amount en $span';
  }

  @override
  String meanOf(String score) {
    return 'Media $score';
  }

  @override
  String sinceDate(String date) {
    return 'Desde $date';
  }

  @override
  String get noFinishDate => 'Sin fecha';

  @override
  String listEpisodesRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episodios restantes',
      one: '1 episodio restante',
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
    );
    return '$_temp0';
  }

  @override
  String listHoursToWatch(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count horas por ver',
      one: '1 hora por ver',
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
    );
    return '$_temp0';
  }

  @override
  String listEpisodeOf(String episode, int total) {
    return 'Episodio $episode de $total';
  }

  @override
  String listChapterOf(String chapter, int total) {
    return 'Capítulo $chapter de $total';
  }

  @override
  String listEpisode(String episode) {
    return 'Episodio $episode';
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
      other: 'Quedan $count episodios',
      one: 'Queda 1 episodio',
    );
    return '$_temp0';
  }

  @override
  String listChaptersLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count capítulos',
      one: 'Queda 1 capítulo',
    );
    return '$_temp0';
  }

  @override
  String listNextToday(String time) {
    return 'Próximo hoy a las $time';
  }

  @override
  String listNextInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Próximo en $days días',
      one: 'Próximo mañana',
    );
    return '$_temp0';
  }

  @override
  String listNextInWeeks(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'Próximo en $weeks semanas',
      one: 'Próximo en 1 semana',
    );
    return '$_temp0';
  }

  @override
  String get listBestPickToday => 'Tu mejor opción de hoy';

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
  String get listSoon => 'Pronto';

  @override
  String get listDone => 'Fin';

  @override
  String listComesToday(String time) {
    return 'hoy, $time';
  }

  @override
  String listComesInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'en $days días',
      one: 'mañana',
    );
    return '$_temp0';
  }

  @override
  String listComesInWeeks(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'en $weeks semanas',
      one: 'en 1 semana',
    );
    return '$_temp0';
  }

  @override
  String get listStarted => 'Empezado';

  @override
  String get listYourLists => 'Tus listas';

  @override
  String get friendsLists => 'Listas de amigos';

  @override
  String get friendsListsHint => 'Lo que están viendo ahora';

  @override
  String friendsSearchAniList(String name) {
    return 'Buscar \"$name\" en AniList';
  }

  @override
  String get friendsNoneFound => 'No sigues a nadie con ese nombre.';

  @override
  String get friendsListsEmptyTitle => 'Todavía no sigues a nadie';

  @override
  String get friendsListsEmptyMessage =>
      'Aquí aparecen las listas de quienes sigues.';

  @override
  String inCommonWith(int count, String name) {
    return '$count en común con $name';
  }

  @override
  String onYourListAs(String status) {
    return 'En tu lista: $status';
  }

  @override
  String listStoppedAt(int number) {
    return 'Parado en el $number';
  }

  @override
  String listStoppedAtOf(int number, int total) {
    return 'Parado en el $number de $total';
  }

  @override
  String addToPlanningHint(String title) {
    return 'Añadir $title a Planeado';
  }

  @override
  String get sheetAllWatched => 'Todo visto';

  @override
  String get sheetAllRead => 'Todo leído';

  @override
  String sheetFinishedOn(String date) {
    return 'Terminado el $date';
  }

  @override
  String get sheetDragToScore => 'Desliza para dar una nota';

  @override
  String sheetSameScoreAs(String title) {
    return 'Igual que $title';
  }

  @override
  String get sheetFirstWithScore => 'La primera con esta nota';

  @override
  String get sheetFirstScore => 'Tu primera nota';

  @override
  String get sheetCompare => '¿Dudas? Compara';

  @override
  String get sheetScoreByCategory => 'Nota por categoría';

  @override
  String get sheetMore => 'Fechas, apuntes y más';

  @override
  String get sheetTapToRemove => 'Toca otra vez para quitar';

  @override
  String get duelQuestion => '¿Cuál te gustó más?';

  @override
  String get duelSame => 'Más o menos igual';

  @override
  String duelBetween(String below, String above) {
    return 'Entre $below y $above';
  }

  @override
  String duelLevel(String title) {
    return 'Al nivel de $title';
  }

  @override
  String duelBest(String title) {
    return 'Por encima de $title, tu mejor hasta ahora';
  }

  @override
  String duelLowest(String title) {
    return 'Por debajo de $title, tu más baja hasta ahora';
  }

  @override
  String duelUse(String score) {
    return 'Usar $score';
  }

  @override
  String get duelAgain => 'Jugar otra vez';

  @override
  String momentToGo(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltan $amount episodios',
      one: 'Falta $amount episodio',
    );
    return '$_temp0';
  }

  @override
  String momentChaptersToGo(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltan $amount capítulos',
      one: 'Falta $amount capítulo',
    );
    return '$_temp0';
  }

  @override
  String get momentReached => 'Lo lograste';

  @override
  String momentToFinish(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltan $count episodios para terminar',
      one: 'Falta 1 episodio para terminar',
    );
    return '$_temp0';
  }

  @override
  String get momentFinished => 'Terminaste';

  @override
  String get momentRemember => '¿Te acuerdas de este título?';

  @override
  String momentStoppedAt(String title, int episode) {
    return 'Episodio $episode, $title';
  }

  @override
  String get momentWelcomeBack => 'De vuelta a';

  @override
  String momentLastMonth(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Terminaste $count títulos',
      one: 'Terminaste 1 título',
    );
    return '$_temp0';
  }

  @override
  String momentInMonth(String month) {
    return 'en $month';
  }

  @override
  String momentHoursInAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count horas en total',
      one: '1 hora en total',
    );
    return '$_temp0';
  }

  @override
  String momentAnniversary(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: 'Hace $years años terminaste',
      one: 'Hace un año terminaste',
    );
    return '$_temp0';
  }

  @override
  String get momentLastTitle => 'Casi te quedas sin anime';

  @override
  String momentPlanned(int count, String list) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count títulos esperan en $list',
      one: '1 título espera en $list',
    );
    return '$_temp0';
  }

  @override
  String get stateNothingInProgress => 'Nada en curso';

  @override
  String stateStartPlanned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Empieza uno de los $count títulos que planeaste.',
      one: 'Empieza el título que planeaste.',
    );
    return '$_temp0';
  }

  @override
  String stateSeeAllPlanned(int count) {
    return 'Ver los $count planeados';
  }

  @override
  String get stateFindToWatch => 'Encuentra algo para ver en Explorar.';

  @override
  String get stateFindToRead => 'Encuentra algo para leer en Explorar.';

  @override
  String get stateNothingPlanned => 'Nada planeado';

  @override
  String get stateNothingPlannedBody =>
      'Guarda títulos en Explorar para empezar después.';

  @override
  String get stateNothingFinished => 'Nada terminado todavía';

  @override
  String get stateNothingFinishedBody =>
      'Lo que termines vendrá aquí, con el tiempo que te llevó.';

  @override
  String get stateNothingPaused => 'Nada en pausa';

  @override
  String get stateNothingPausedBody =>
      'Lo que pauses espera aquí, donde lo dejaste.';

  @override
  String get stateNothingDropped => 'Nada abandonado';

  @override
  String get stateNothingDroppedBody => 'Lo que abandones se queda aquí.';

  @override
  String get stateListEmpty => 'Tu lista está vacía';

  @override
  String get stateListEmptyBody =>
      'Encuentra algo en Explorar o trae tu lista de MyAnimeList.';

  @override
  String get stateNotOnList => 'No está en tu lista';

  @override
  String get stateSearchInExplore => 'Buscar en Explorar';

  @override
  String stateNothingIn(String list) {
    return 'Nada en $list';
  }

  @override
  String stateFoundIn(String list) {
    return 'En $list';
  }

  @override
  String get stateNoMatch => 'Ningún título coincide';

  @override
  String get stateNoMatchBody => 'Quita un filtro para ver más títulos.';

  @override
  String get stateLoadError => 'No se pudo cargar tu lista';

  @override
  String get stateOffline =>
      'No tienes conexión. Revísala e inténtalo de nuevo.';

  @override
  String get stateAniListDown => 'AniList no responde en este momento.';

  @override
  String get stateAniListDownMine =>
      'AniList no responde en este momento. Tu lista está a salvo allí.';

  @override
  String get stateUpdating => 'Actualizando…';

  @override
  String get stateSignedOut => 'Aquí viven tus listas';

  @override
  String get stateSignedOutBody =>
      'Inicia sesión con AniList para seguir lo que ves y lees.';

  @override
  String get newsTag => 'AniX actualizado';

  @override
  String get newsRework => 'Un nuevo AniX';

  @override
  String get newsReworkMessage =>
      'Rework hecho en la Lista. Faltan Explorar, Feed y Perfil.';

  @override
  String get newsList => 'Tu Lista, como nueva';

  @override
  String get newsListMessage => 'Menos cajas, más portadas.';

  @override
  String get newsDuel => '¿Dudas con la nota?';

  @override
  String get newsDuelMessage => 'Compara dos títulos y aparece.';

  @override
  String get newsAniXForum => 'Habla con AniX';

  @override
  String get newsAniXForumMessage =>
      'Sugiere, avisa de problemas, di qué te parece.';

  @override
  String get newsStart => 'Empezar';
}
