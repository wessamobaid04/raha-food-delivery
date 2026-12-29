import 'package:flutter/foundation.dart';

import '../data/models/app_user.dart';
import '../data/services/local_store.dart';

class SessionController extends ChangeNotifier {
  SessionController(this._store) : _user = _store.readUser();

  final LocalStore _store;
  AppUser? _user;

  /// The signed-in person, or null while browsing as a guest.
  AppUser? get user => _user;
  bool get isSignedIn => _user != null;

  Future<void> signIn(AppUser user) async {
    _user = user;
    notifyListeners();
    await _store.writeUser(user);
  }

  Future<void> signOut() async {
    _user = null;
    notifyListeners();
    await _store.writeUser(null);
  }
}
