import 'package:flutter/material.dart';
import 'package:soundwave/movies/presentation/screens/cinestream_details_page.dart';
import 'package:soundwave/movies/presentation/screens/cinestream_downloads_page.dart';
import 'package:soundwave/movies/presentation/screens/cinestream_episodes_page.dart';
import 'package:soundwave/movies/presentation/screens/cinestream_onboarding_page.dart';
import 'package:soundwave/movies/presentation/screens/cinestream_player_page.dart';
import 'package:soundwave/movies/presentation/screens/cinestream_profiles_page.dart';
import 'package:soundwave/movies/presentation/screens/cinestream_sign_in_page.dart';

export 'presentation/screens/cinestream_details_page.dart';
export 'presentation/screens/cinestream_downloads_page.dart';
export 'presentation/screens/cinestream_episodes_page.dart';
export 'presentation/screens/cinestream_onboarding_page.dart';
export 'presentation/screens/cinestream_player_page.dart';
export 'presentation/screens/cinestream_profiles_page.dart';
export 'presentation/screens/cinestream_sign_in_page.dart';
export 'widgets/close_button.dart';

/// Backward compatibility wrapper for [CineStreamOnboardingPage].
class MovieOnboardingPage extends StatelessWidget {
  const MovieOnboardingPage({super.key});

  @override
  Widget build(BuildContext context) => const CineStreamOnboardingPage();
}

/// Backward compatibility wrapper for [CineStreamSignInPage].
class MovieSignInPage extends StatelessWidget {
  const MovieSignInPage({super.key});

  @override
  Widget build(BuildContext context) => const CineStreamSignInPage();
}

/// Backward compatibility wrapper for [CineStreamProfilesPage].
class MovieProfilesPage extends StatelessWidget {
  const MovieProfilesPage({super.key});

  @override
  Widget build(BuildContext context) => const CineStreamProfilesPage();
}

/// Backward compatibility wrapper for [CineStreamDetailsPage].
class MovieDetailsPage extends StatelessWidget {
  const MovieDetailsPage({super.key});

  @override
  Widget build(BuildContext context) => const CineStreamDetailsPage();
}

/// Backward compatibility wrapper for [CineStreamPlayerPage].
class MoviePlayerPage extends StatelessWidget {
  const MoviePlayerPage({super.key});

  @override
  Widget build(BuildContext context) => const CineStreamPlayerPage();
}

/// Backward compatibility wrapper for [CineStreamEpisodesPage].
class MovieEpisodesPage extends StatelessWidget {
  const MovieEpisodesPage({super.key});

  @override
  Widget build(BuildContext context) => const CineStreamEpisodesPage();
}

/// Backward compatibility wrapper for [CineStreamDownloadsPage].
class MovieDownloadsPage extends StatelessWidget {
  const MovieDownloadsPage({super.key});

  @override
  Widget build(BuildContext context) => const CineStreamDownloadsPage();
}
