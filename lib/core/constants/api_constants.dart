class ApiConstants {
  static const String baseUrl = 'https://api.tarixiykinolar.uz';

  static const String signIn = '/auth/sign-in';
  static const String logout = '/auth/logout';
  static const String refresh = '/auth/refresh';
  static const String telegramStart = '/auth/telegram/start';
  static const String telegramCheck = '/auth/telegram/check';
  static const String telegramLinkStart = '/account/telegram/link/start';
  static const String telegramLinkCheck = '/account/telegram/link/check';
  static const String googleLink = '/account/google/link';
  static const String telegramUnlink = '/account/telegram/unlink';
  static const String googleUnlink = '/account/google/unlink';
  static const String telegramSync = '/account/telegram/sync';
  static const String home = '/home';
  static const String seriesAll = '/series/all';
  static const String seriesLiked = '/series/liked';
  static const String mySubscription = '/account/subscription';
  static const String continueWatching = '/series/continue-watching';

  static const String subscriptionPlans = '/subscription/plans';
  static String planSeries(int planId) => '/subscription/plans/$planId/series';
  static String seriesOptions(int seriesId) => '/subscription/series/$seriesId/options';
  static const String createPayment = '/api/payment/create';
  static const String checkPromo = '/api/payment/promo/check';
  static const String deleteAccount = '/account/me';
  static const String fcmToken = '/account/fcm-token';
  static const String notifications = '/api/notifications/me';
  static const String notificationsUnread = '/api/notifications/unread-count';
  static const String notificationsReadAll = '/api/notifications/read-all';
  static String notificationRead(int id) => '/api/notifications/$id/read';

  static String getEpisodes(int seriesId) => '/series/$seriesId/episodes';
  static String seriesDetails(int seriesId) => '/series/$seriesId';
  static String toggleLike(int seriesId) => '/series/$seriesId/like';
  static String toggleReminder(int seriesId) => '/series/$seriesId/remind';
  static String seriesComments(int seriesId) => '/series/$seriesId/comments';
  static String comment(int id) => '/comments/$id';
  static String commentReport(int id) => '/comments/$id/report';
  static String saveProgress(int seriesId, int episodeId) =>
      '/series/$seriesId/episode/$episodeId/progress';
  static String toggleEpisodeReminder(int seriesId, int episodeId) =>
      '/series/$seriesId/episode/$episodeId/remind';
}
