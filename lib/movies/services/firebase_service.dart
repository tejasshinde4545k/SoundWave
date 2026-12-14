/// CineStream Open-Access Architecture.
///
/// Firebase Authentication is explicitly NOT required and NOT used.
/// CineStream is an open-access movie streaming application where user profiles,
/// watchlists, and continue-watching state are stored locally without accounts.
abstract class CineStreamFirebaseService {
  /// CineStream operates in open-access mode without authentication.
  static const bool isAuthenticationRequired = false;

  bool get isInitialized;
  String? get currentUserId;
}

/// Open-access stub implementation.
class CineStreamFirebaseServiceImpl implements CineStreamFirebaseService {
  const CineStreamFirebaseServiceImpl();

  @override
  bool get isInitialized => false;

  @override
  String? get currentUserId => null;
}
