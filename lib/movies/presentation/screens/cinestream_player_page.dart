import 'dart:async';
import 'dart:convert';

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:soundwave/movies/core/constants/cinestream_constants.dart';
import 'package:soundwave/movies/core/theme/cinestream_theme.dart';
import 'package:soundwave/movies/core/utils/cinestream_utils.dart';
import 'package:soundwave/movies/domain/entities/movie_entity.dart';
import 'package:soundwave/movies/domain/entities/tv_episode_entity.dart';
import 'package:soundwave/movies/presentation/providers/cinestream_providers.dart';
import 'package:soundwave/movies/routing/cinestream_routes.dart';
import 'package:soundwave/movies/services/cinesrc_service.dart';
import 'package:soundwave/movies/widgets/movie_poster_image.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

/// CineStream Full-Screen Video Player with CineSrc WebView Embed,
/// TV Episode Navigation, and Local Continue Watching Progress.
class CineStreamPlayerPage extends ConsumerStatefulWidget {
  const CineStreamPlayerPage({
    this.tmdbId,
    this.title = 'Interstellar',
    this.streamUrl,
    this.isTv = false,
    this.season = 1,
    this.episode = 1,
    this.movie,
    this.episodes = const [],
    super.key,
  });

  final int? tmdbId;
  final String title;
  final String? streamUrl;
  final bool isTv;
  final int season;
  final int episode;
  final MovieEntity? movie;
  final List<TvEpisodeEntity> episodes;

  @override
  ConsumerState<CineStreamPlayerPage> createState() => _CineStreamPlayerPageState();
}

class _CineStreamPlayerPageState extends ConsumerState<CineStreamPlayerPage> {
  WebViewController? _webViewController;
  late int _currentSeason;
  late int _currentEpisode;
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';
  bool _isLandscape = false;
  bool _showControls = true;
  bool _isPlaying = false;
  double _currentTime = 0;
  double _duration = 0;
  Timer? _progressTimer;

  int get _resolvedTmdbId =>
      widget.tmdbId ?? widget.movie?.id ?? 157336; // Fallback Interstellar

  String get _currentEmbedUrl {
    final url = widget.streamUrl != null && widget.streamUrl!.isNotEmpty
        ? widget.streamUrl!
        : CineSrcService.buildEmbedUrl(
            tmdbId: _resolvedTmdbId,
            isTv: widget.isTv,
            season: _currentSeason,
            episode: _currentEpisode,
          );
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.host.contains('cinesrc')) return url;
    return uri.replace(
      queryParameters: {...uri.queryParameters, 'controls': 'false'},
    ).toString();
  }

  MovieEntity get _resolvedMovie {
    if (widget.movie != null) return widget.movie!;
    return MovieEntity(
      id: _resolvedTmdbId,
      title: widget.title,
      overview: 'CineStream playback stream',
      posterPath: '/gEU2QniE6E77NI6lCU6MxlNBvIx.jpg',
      backdropPath: '/xJHokMbljvjADYdit5fK5VQsXEG.jpg',
      releaseDate: '2024',
      rating: 8.5,
      mediaType: widget.isTv ? 'tv' : 'movie',
    );
  }

  @override
  void initState() {
    super.initState();
    _currentSeason = widget.season > 0 ? widget.season : 1;
    _currentEpisode = widget.episode > 0 ? widget.episode : 1;

    _initPlayer();
    _saveProgress();

  }

  void _initPlayer() {
    final isMobile = !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);

    if (isMobile) {
      try {
        final controller = WebViewController()
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..setBackgroundColor(Colors.black)
          ..addJavaScriptChannel(
            'CineStreamBridge',
            onMessageReceived: _handlePlayerMessage,
          )
          ..setNavigationDelegate(
            NavigationDelegate(
              onNavigationRequest: (request) {
                final host = Uri.tryParse(request.url)?.host.toLowerCase() ?? '';
                // Allow CineSrc domains and essential media subresources
                if (host.contains('cinesrc') ||
                    host.contains('stream') ||
                    !request.isMainFrame ||
                    host.isEmpty) {
                  return NavigationDecision.navigate;
                }
                // Prevent top-frame redirects to arbitrary third-party pages
                return NavigationDecision.prevent;
              },
              onPageStarted: (_) {
                if (mounted) {
                  setState(() {
                    _isLoading = true;
                    _hasError = false;
                  });
                }
              },
              onPageFinished: (_) {
                if (mounted) {
                  setState(() {
                    _isLoading = false;
                    _isPlaying = true;
                  });
                }
                unawaited(_installPlayerBridge());
                _progressTimer?.cancel();
                _progressTimer = Timer.periodic(
                  const Duration(seconds: 1),
                  (_) => _requestPlayerTime(),
                );
              },
              onWebResourceError: (error) {
                if (error.isForMainFrame != true) return;
                if (mounted) {
                  setState(() {
                    _hasError = true;
                    _errorMessage = error.description;
                    _isLoading = false;
                  });
                }
              },
            ),
          )
          ..loadRequest(Uri.parse(_currentEmbedUrl));
        if (controller.platform is AndroidWebViewController) {
          (controller.platform as AndroidWebViewController)
              .setMediaPlaybackRequiresUserGesture(false);
        }
        _webViewController = controller;
      } catch (e) {
        _hasError = true;
        _errorMessage = e.toString();
        _isLoading = false;
      }
    } else {
      // Desktop / Web preview simulation
      _isLoading = false;
    }
  }

  Future<void> _installPlayerBridge() async {
    final controller = _webViewController;
    if (controller == null) return;

    await controller.runJavaScript('''
      (() => {
        if (window.__soundwaveBridgeInstalled) return;
        window.__soundwaveBridgeInstalled = true;
        window.addEventListener('message', (event) => {
          if (event.data && event.data.type) {
            CineStreamBridge.postMessage(JSON.stringify(event.data));
          }
        });
      })();
    ''');
  }

  void _handlePlayerMessage(JavaScriptMessage message) {
    final dynamic decoded;
    try {
      decoded = jsonDecode(message.message);
    } on FormatException {
      return;
    }
    if (decoded is! Map) return;
    final data = Map<String, dynamic>.from(decoded);
    final type = data['type'];
    if (type == 'cinesrc:play') {
      if (mounted) setState(() => _isPlaying = true);
    } else if (type == 'cinesrc:pause') {
      if (mounted) setState(() => _isPlaying = false);
    } else if (type == 'cinesrc:timeupdate' ||
        type == 'cinesrc:seeking' ||
        type == 'cinesrc:seeked') {
      _updateTime(data['currentTime'], data['duration']);
    } else if (type == 'cinesrc:loadedmetadata') {
      _updateTime(null, data['duration']);
    } else if (type == 'cinesrc:response') {
      final command = data['command'];
      final result = data['result'];
      if (command == 'getCurrentTime') {
        _updateTime(result, null);
      } else if (command == 'getDuration') {
        _updateTime(null, result);
      } else if (command == 'getPaused' && result is bool && mounted) {
        setState(() => _isPlaying = !result);
      }
    }
  }

  void _updateTime(Object? currentTime, Object? duration) {
    final current = double.tryParse('$currentTime');
    final total = double.tryParse('$duration');
    if (!mounted) return;
    setState(() {
      if (current != null && current.isFinite) _currentTime = current;
      if (total != null && total.isFinite && total > 0) _duration = total;
    });
  }

  void _requestPlayerTime() {
    _sendPlayerCommand('getCurrentTime');
    _sendPlayerCommand('getDuration');
    _sendPlayerCommand('getPaused');
  }

  Future<void> _sendPlayerCommand(
    String command, [
    List<Object> args = const [],
  ]) async {
    final controller = _webViewController;
    if (controller == null) return;
    await controller.runJavaScript(
      'window.postMessage(${jsonEncode({
        'type': 'cinesrc:command',
        'command': command,
        'args': args,
      })}, "*");',
    );
  }

  void _togglePlayback() {
    final shouldPlay = !_isPlaying;
    if (mounted) setState(() => _isPlaying = shouldPlay);
    unawaited(_sendPlayerCommand(shouldPlay ? 'play' : 'pause'));
  }

  void _seekBy(double seconds) {
    final target = (_currentTime + seconds).clamp(0, _duration);
    setState(() => _currentTime = target.toDouble());
    _sendPlayerCommand('seek', [target]);
  }

  String _formatTime(double seconds) {
    final duration = Duration(seconds: seconds.round());
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final secs = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return hours > 0 ? '$hours:$minutes:$secs' : '$minutes:$secs';
  }

  void _saveProgress({double progress = 0.1}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(continueWatchingProvider.notifier).recordProgress(
            movie: _resolvedMovie,
            progress: progress,
            position: Duration(minutes: (progress * 100).toInt()),
            duration: const Duration(hours: 1, minutes: 40),
          );
    });
  }

  void _toggleOrientation() {
    setState(() => _isLandscape = !_isLandscape);
    if (_isLandscape) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    } else {
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
  }

  void _nextEpisode() {
    setState(() {
      _currentEpisode++;
      _isLoading = true;
      _hasError = false;
    });
    _webViewController?.loadRequest(Uri.parse(_currentEmbedUrl));
    _saveProgress(progress: 0.05);
  }

  void _previousEpisode() {
    if (_currentEpisode <= 1) return;
    setState(() {
      _currentEpisode--;
      _isLoading = true;
      _hasError = false;
    });
    _webViewController?.loadRequest(Uri.parse(_currentEmbedUrl));
    _saveProgress(progress: 0.05);
  }

  @override
  void dispose() {
    _progressTimer?.cancel();
    // Stop playback and unload WebView to prevent background audio leaks
    try {
      _webViewController?.loadRequest(Uri.parse('about:blank'));
    } catch (_) {}
    // Restore portrait and standard UI on exit
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isKids = ref.watch(isKidsModeProvider);
    if (isKids &&
        !CineStreamUtils.isSuitableForKids(
          adult: _resolvedMovie.adult,
          genreIds: _resolvedMovie.genreIds,
        )) {
      return Theme(
        data: CineStreamTheme.darkTheme,
        child: Scaffold(
          backgroundColor: Colors.black,
          appBar: _isLandscape
              ? null
              : AppBar(
            backgroundColor: Colors.black,
            leading: IconButton(
              icon: const Icon(FluentIcons.chevron_left_24_regular),
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(CineStreamRoutes.home);
                }
              },
            ),
          ),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    FluentIcons.shield_error_24_regular,
                    size: 64,
                    color: CineStreamTheme.primary,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Playback Restricted in Kids Mode',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'This title is not permitted for viewing while Kids Mode is active on this profile.',
                    style: TextStyle(
                      fontSize: 14,
                      color: CineStreamTheme.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: CineStreamTheme.primary,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go(CineStreamRoutes.home);
                      }
                    },
                    child: const Text('Back to Home'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final title = widget.isTv
        ? '${widget.title} • S$_currentSeason:E$_currentEpisode'
        : widget.title;
    final isLandscape =
        _isLandscape || MediaQuery.orientationOf(context) == Orientation.landscape;

    return Theme(
      data: CineStreamTheme.darkTheme,
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: isLandscape
            ? null
            : AppBar(
          backgroundColor: Colors.black.withValues(alpha: 0.8),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(FluentIcons.chevron_left_24_regular),
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(CineStreamRoutes.home);
              }
            },
          ),
          title: Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          actions: [
            IconButton(
              tooltip: isLandscape ? 'Portrait' : 'Fullscreen / Landscape',
              icon: Icon(
                isLandscape
                    ? FluentIcons.arrow_minimize_24_regular
                    : FluentIcons.arrow_maximize_24_regular,
              ),
              onPressed: _toggleOrientation,
            ),
          ],
        ),
        body: SafeArea(
          child: ListView(
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Embed Player View
                    if (_webViewController != null && !_hasError)
                      WebViewWidget(controller: _webViewController!)
                    else
                      _buildDesktopOrFallbackPlayer(),

                    // Loading Spinner
                    if (_isLoading)
                      const ColoredBox(
                        color: Colors.black87,
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircularProgressIndicator(
                                color: CineStreamTheme.primary,
                              ),
                              SizedBox(height: 16),
                              Text(
                                'Loading CineSrc stream...',
                                style: TextStyle(
                                  color: CineStreamTheme.textSecondary,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                    // Error View
                    if (_hasError)
                      Container(
                        color: Colors.black,
                        padding: const EdgeInsets.all(24),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                FluentIcons.error_circle_24_regular,
                                size: 48,
                                color: CineStreamTheme.primary,
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'Playback Failed',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _errorMessage.isNotEmpty
                                    ? _errorMessage
                                    : 'Unable to connect to streaming embed. Check connection.',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: CineStreamTheme.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 16),
                              FilledButton.icon(
                                onPressed: () {
                                  setState(() {
                                    _hasError = false;
                                    _isLoading = true;
                                  });
                                  _webViewController
                                      ?.loadRequest(Uri.parse(_currentEmbedUrl));
                                },
                                icon: const Icon(FluentIcons.arrow_clockwise_24_regular),
                                label: const Text('Retry'),
                                style: FilledButton.styleFrom(
                                  backgroundColor: CineStreamTheme.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (!_isLoading && !_hasError)
                      Positioned.fill(child: _buildCustomControls()),
                  ],
                ),
              ),

              if (!isLandscape) _buildNetflixInfo(),

              // Bottom TV Episode Navigation Controls
              if (!isLandscape && widget.isTv)
                Container(
                  color: CineStreamTheme.surface,
                  padding: const EdgeInsets.symmetric(
                    horizontal: CineStreamConstants.spacing16,
                    vertical: CineStreamConstants.spacing8,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton.icon(
                        onPressed: _currentEpisode > 1 ? _previousEpisode : null,
                        icon: const Icon(FluentIcons.previous_24_regular, size: 16),
                        label: const Text('Prev Episode'),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          disabledForegroundColor: Colors.white24,
                        ),
                      ),
                      Text(
                        'Episode $_currentEpisode',
                        style: const TextStyle(
                          color: CineStreamTheme.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _nextEpisode,
                        icon: const Icon(FluentIcons.next_24_regular, size: 16),
                        label: const Text('Next Episode'),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNetflixInfo() {
    final year = _resolvedMovie.releaseDate.length >= 4
        ? _resolvedMovie.releaseDate.substring(0, 4)
        : _resolvedMovie.releaseDate;
    final metadata = <String>[
      if (year.isNotEmpty) year,
      if (_resolvedMovie.isTv) 'TV Series' else 'Movie',
      if (_resolvedMovie.rating > 0) '${_resolvedMovie.rating.toStringAsFixed(1)} rating',
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _resolvedMovie.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            metadata.join('  •  '),
            style: const TextStyle(
              color: CineStreamTheme.textSecondary,
              fontSize: 13,
            ),
          ),
          if (_resolvedMovie.overview.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              _resolvedMovie.overview,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: CineStreamTheme.textSecondary,
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCustomControls() {
    final progress = _duration > 0
        ? (_currentTime / _duration).clamp(0.0, 1.0)
        : 0.0;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => setState(() => _showControls = !_showControls),
      child: AnimatedOpacity(
        opacity: _showControls ? 1 : 0,
        duration: const Duration(milliseconds: 180),
        child: IgnorePointer(
          ignoring: !_showControls,
          child: Stack(
            children: [
              Align(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: () => _seekBy(-10),
                      icon: const Icon(
                        FluentIcons.arrow_undo_16_regular,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 20),
                    IconButton(
                      onPressed: _togglePlayback,
                      icon: Icon(
                        _isPlaying
                            ? FluentIcons.pause_24_filled
                            : FluentIcons.play_24_filled,
                        color: Colors.white,
                        size: 48,
                      ),
                    ),
                    const SizedBox(width: 20),
                    IconButton(
                      onPressed: () => _seekBy(10),
                      icon: const Icon(
                        FluentIcons.arrow_redo_16_regular,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 8,
                child: Row(
                  children: [
                    Expanded(
                      child: SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: 3,
                          thumbShape: const RoundSliderThumbShape(
                            enabledThumbRadius: 5,
                          ),
                          overlayShape: SliderComponentShape.noOverlay,
                          activeTrackColor: Colors.white,
                          inactiveTrackColor: Colors.white38,
                          thumbColor: CineStreamTheme.primary,
                        ),
                        child: Slider(
                          value: progress,
                          onChanged: _duration > 0
                              ? (value) => setState(
                                    () => _currentTime = value * _duration,
                                  )
                              : null,
                          onChangeEnd: _duration > 0
                              ? (value) => _sendPlayerCommand(
                                    'seek',
                                    [value * _duration],
                                  )
                              : null,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${_formatTime(_currentTime)} / -${_formatTime((_duration - _currentTime).clamp(0, _duration))}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopOrFallbackPlayer() {
    final backdrop =
        CineStreamUtils.resolveBackdropUrl(_resolvedMovie.backdropPath) ??
            CineStreamUtils.resolvePosterUrl(_resolvedMovie.posterPath) ??
            CineStreamConstants.fallbackMovieImages.first;

    return Stack(
      fit: StackFit.expand,
      children: [
        MoviePosterImage(
          imageUrl: backdrop,
          borderRadius: BorderRadius.zero,
        ),
        ColoredBox(color: Colors.black.withValues(alpha: 0.6)),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                FluentIcons.play_circle_24_filled,
                size: 72,
                color: CineStreamTheme.primary,
              ),
              const SizedBox(height: 12),
              Text(
                _resolvedMovie.title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  'CineSrc Stream Embed: $_currentEmbedUrl',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11,
                    color: CineStreamTheme.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
