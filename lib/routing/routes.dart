/// All 22 screen paths in one place.
abstract final class Routes {
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const register = '/register';
  static const forgot = '/forgot';
  static const home = '/home';
  static const chat = '/chat';
  static const voice = '/voice';
  static const vision = '/vision';
  static const document = '/document';
  static const translator = '/translator';
  static const writing = '/writing';
  static const memory = '/memory';
  static const history = '/history';
  static const searchHistory = '/search-history';
  static const files = '/files';
  static const profile = '/profile';
  static const settings = '/settings';
  static const subscription = '/subscription';
  static const usage = '/usage';
  static const privacy = '/privacy';
  static const notifications = '/notifications';

  /// Name -> path for every screen (used by tests and the status docs).
  static const all = <String, String>{
    'Splash': splash,
    'Onboarding': onboarding,
    'Login': login,
    'Register': register,
    'Forgot Password': forgot,
    'Home Dashboard': home,
    'AI Chat': chat,
    'AI Voice': voice,
    'AI Vision': vision,
    'AI Document': document,
    'AI Translator': translator,
    'AI Writing': writing,
    'AI Memory': memory,
    'Chat History': history,
    'Search History': searchHistory,
    'File Manager': files,
    'User Profile': profile,
    'Settings': settings,
    'Subscription': subscription,
    'Usage Statistics': usage,
    'Privacy Settings': privacy,
    'Notification Center': notifications,
  };
}
