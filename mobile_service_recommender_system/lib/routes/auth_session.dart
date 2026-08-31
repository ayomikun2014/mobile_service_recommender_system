import 'package:flutter/foundation.dart';

/// The signed-in state the router redirects on.
///
/// [GoRouter] is built once, at import time, so its redirect closure cannot
/// read Riverpod. This holder is what bridges the two: the auth stream pushes
/// changes in here, and the router listens to it via `refreshListenable` and
/// re-evaluates its redirect. Before this existed the router was built with a
/// permanently unauthenticated placeholder gate, so every protected route
/// bounced straight back to /login — signing in appeared to do nothing.
class AuthSession extends ChangeNotifier {
  AuthSession._();

  static final AuthSession instance = AuthSession._();

  bool _isAuthenticated = false;
  String? _userRole;

  bool get isAuthenticated => _isAuthenticated;
  String? get userRole => _userRole;

  /// Called on every auth-state change, and directly by the login and register
  /// screens so navigation does not have to wait for the stream to catch up.
  void update({required bool isAuthenticated, String? userRole}) {
    if (_isAuthenticated == isAuthenticated && _userRole == userRole) return;
    _isAuthenticated = isAuthenticated;
    _userRole = userRole;
    notifyListeners();
  }

  void clear() => update(isAuthenticated: false, userRole: null);
}

/// Shorthand for the single instance.
final AuthSession authSession = AuthSession.instance;
