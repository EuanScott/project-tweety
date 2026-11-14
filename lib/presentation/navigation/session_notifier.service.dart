import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:project_tweety/data/repositories/auth/auth.repository.dart';
import 'package:project_tweety/data/repositories/auth/session.model.dart';

/// The router's view of the Session: the current value for the launch gate's
/// redirect, and a notification each time it changes so the gate re-runs.
///
/// Whoever owns the router owns this too, and disposes it with the router.
class SessionNotifier extends ChangeNotifier {
  new(AuthRepository repository)
    : _repository = repository,
      _wasSignedIn = repository.session is SignedIn {
    _subscription = repository.sessionChanges.listen((session) {
      _isAfterSignOut = switch (session) {
        SignedIn() => false,
        SignedOut() => _isAfterSignOut || _wasSignedIn,
      };
      _wasSignedIn = session is SignedIn;
      notifyListeners();
    });
  }

  final AuthRepository _repository;
  late final StreamSubscription<Session> _subscription;
  bool _wasSignedIn;
  bool _isAfterSignOut = false;

  Session get session => _repository.session;

  /// Whether the current signed-out Session followed a sign-out in this run,
  /// rather than a launch that found no Session. The gate does not hand the
  /// ended Session's location to the next sign-in.
  bool get isAfterSignOut => _isAfterSignOut;

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
