part of 'main.dart';

const _demoEmail = 'demo@civicos.test';
const _demoPassword = 'CivicOS-demo-2026';
const _demoAdminEmail = 'admin@civicos.test';
const _demoOtp = '000000';
const _homePaper = Color(0xfff8f6ef);
const _homeRule = Color(0xffcdcbbd);
const _homeGreen = Color(0xff175444);
const _heroForest = Color(0xff142f28);
const _heroAccent = Color(0xffe6d2a4);
const _homeSage = Color(0xffe4ebe2);
const _homeClay = Color(0xff8e3928);
const _homeClayTint = Color(0xfff4e3d9);
const _homeHeading = TextStyle(
  color: ink,
  fontSize: 32,
  height: 1.12,
  letterSpacing: -0.9,
  fontWeight: FontWeight.w700,
);

const _heroPhoto = 'assets/properties/courtyard-home.jpg';
const _plotPhoto = 'assets/properties/garden-plot.jpg';

class _SampleListing {
  const _SampleListing(
    this.title,
    this.region,
    this.district,
    this.journey,
    this.details,
    this.price,
    this.summary,
  );

  factory _SampleListing.fromJson(Json data) => _SampleListing(
    data['title'] as String,
    _Region.values.byName(data['region'] as String),
    data['district'] as String,
    _Journey.values.byName(data['journey'] as String),
    data['details'] as String,
    data['price'] as String,
    data['summary'] as String,
  );

  final String title;
  final _Region region;
  final String district;
  final _Journey journey;
  final String details;
  final String price;
  final String summary;

  String get location => '${region.districts[district]}, ${region.title}';

  String get photo => switch (journey) {
    _Journey.build => _plotPhoto,
    _Journey.flat => 'assets/properties/deccan-flat.jpg',
    _ => _heroPhoto,
  };
}

class _MarketplaceShell extends StatefulWidget {
  const _MarketplaceShell({required this.api});
  final CivicApi api;

  @override
  State<_MarketplaceShell> createState() => _MarketplaceShellState();
}

class _MarketplaceShellState extends State<_MarketplaceShell> {
  late final api = _publicPreview ? _BrowserDemoApi() : widget.api;
  late final registry = _ProviderRegistry(api);
  String? role;
  Json? firebaseOptions;
  Uri? localDemoUrl;
  bool loading = true;
  bool adminRules = false;
  _SampleListing? listing;
  bool addOwnedProperty = false;

  @override
  void initState() {
    super.initState();
    removeJourneyState(key: 'civicos.demo-session.v1');
    api.onSessionExpired = clearSession;
    restoreSession().then((_) {
      if (mounted &&
          role == null &&
          firebaseOptions == null &&
          Uri.base.host == '127.0.0.1' &&
          Uri.base.queryParameters['demo'] == 'sign-in') {
        openSignIn();
      }
    });
  }

  @override
  void dispose() {
    api.onSessionExpired = null;
    super.dispose();
  }

  Future<void> restoreSession() async {
    try {
      final session = await api.call('session') as Json;
      if (!mounted) return;
      firebaseOptions = session['firebase'] as Json?;
      final demoUrl = session['local_demo_url'] as String?;
      localDemoUrl = demoUrl == null ? null : Uri.tryParse(demoUrl);

      setJourneyStorageGeneration(session['workspace_generation'] as String?);
      final serverRole = session['role'] as String?;
      if (serverRole != null) await registry.load(admin: serverRole == 'admin');
      if (mounted) setState(() => role = serverRole);
    } catch (_) {
      if (mounted) clearSession();
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void clearSession() {
    if (!mounted) return;
    if (_publicPreview || firebaseOptions != null) {
      setJourneyStorageGeneration(null);
    }
    setState(() {
      role = null;
      adminRules = false;
      listing = null;
      addOwnedProperty = false;
      registry.applications.clear();
    });
  }

  Future<void> signOut() async {
    try {
      await api.call('session/sign-out', method: 'POST');
      clearSession();
    } catch (_) {
      if (mounted) {
        _showToast(context, 'Could not sign out. Try again.', error: true);
      }
    }
  }

  Future<void> signIn({_SampleListing? selected, bool owned = false}) =>
      openSignIn(selected: selected, owned: owned);

  Future<void> signInAsAdmin() => openSignIn(admin: true);

  Future<void> openSignIn({
    bool admin = false,
    _SampleListing? selected,
    bool owned = false,
  }) async {
    final options = firebaseOptions;
    final accepted = await showDialog<String>(
      context: context,
      barrierDismissible: options == null,
      builder: (context) => _publicPreview
          ? AlertDialog(
              title: const Text('Sign in to the demo'),
              content: const SizedBox(
                width: 400,
                child: Text(
                  'Open the CivicOS workspace with fictional properties and '
                  'reports. Changes last until you reload or sign out.',
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, 'user'),
                  child: const Text('Continue as demo visitor'),
                ),
              ],
            )
          : options == null
          ? _DemoSignIn(api: api, admin: admin)
          : _GoogleSignIn(api: api, options: options, demoUrl: localDemoUrl),
    );
    if (!mounted || accepted == null) return;
    if (_publicPreview) {
      try {
        await api.call('session/browser-demo', method: 'POST');
      } catch (_) {
        if (mounted) {
          _showToast(
            context,
            'Could not load the demo samples. Try again.',
            error: true,
          );
        }
        return;
      }
      if (!mounted) return;
    }
    setState(() {
      listing = selected;
      addOwnedProperty = owned;
      loading = true;
    });
    await restoreSession();
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (role == 'admin' && !adminRules) {
      return _PartnerAdminConsole(
        registry: registry,
        onSignOut: signOut,
        onRuleReview: () => setState(() => adminRules = true),
      );
    }
    if (role != null) {
      return _Workspace(
        api: api,
        registry: registry,
        listing: listing,
        addOwnedProperty: addOwnedProperty,
        admin: role == 'admin',
        onAdminQueue: role == 'admin'
            ? () => setState(() => adminRules = false)
            : null,
        onSignOut: signOut,
      );
    }
    return _MarketplaceHome(
      registry: registry,
      signIn: signIn,
      signInAsAdmin: !_publicPreview && firebaseOptions == null
          ? signInAsAdmin
          : null,
    );
  }
}

class _MarketplaceHome extends StatefulWidget {
  const _MarketplaceHome({this.registry, this.signIn, this.signInAsAdmin});
  final _ProviderRegistry? registry;
  final Future<void> Function({_SampleListing? selected, bool owned})? signIn;
  final VoidCallback? signInAsAdmin;

  @override
  State<_MarketplaceHome> createState() => _MarketplaceHomeState();
}

class _MarketplaceHomeState extends State<_MarketplaceHome> {
  final listings = GlobalKey();
  final pricing = GlobalKey();
  final scrollController = ScrollController();
  final partnerSection = GlobalKey();
  final walkthrough = GlobalKey();
  final walkthroughChapters = {
    for (final stage in _WalkthroughStage.values) stage: GlobalKey(),
  };
  final walkthroughStage = ValueNotifier(_WalkthroughStage.records);
  bool _walkthroughSyncScheduled = false;

  @override
  void initState() {
    super.initState();
    scrollController.addListener(_scheduleWalkthroughSync);
  }

  void _scheduleWalkthroughSync() {
    if (_walkthroughSyncScheduled) return;
    _walkthroughSyncScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _walkthroughSyncScheduled = false;
      if (!mounted || !scrollController.hasClients) return;

      final readingLine = scrollController.offset + 24;
      for (final stage in _WalkthroughStage.values.reversed) {
        final offset = _walkthroughOffset(walkthroughChapters[stage]!);
        if (offset != null && offset <= readingLine) {
          walkthroughStage.value = stage;
          return;
        }
      }
      walkthroughStage.value = _WalkthroughStage.records;
    });
  }

  double? _walkthroughOffset(GlobalKey key) {
    final target = key.currentContext?.findRenderObject();
    if (target is! RenderBox || !target.hasSize) return null;
    // The reveal offset already accounts for the pinned tab bar.
    return RenderAbstractViewport.maybeOf(target)
        ?.getOffsetToReveal(target, 0)
        .offset;
  }

  double get sectionGap => MediaQuery.sizeOf(context).width >= 850 ? 40 : 28;

  @override
  void dispose() {
    scrollController.dispose();
    walkthroughStage.dispose();
    super.dispose();
  }

  void scrollHome() {
    if (!scrollController.hasClients) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      scrollController.jumpTo(0);
    } else {
      scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void scrollTo(GlobalKey section) {
    final context = section.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void previewStage(_WalkthroughStage stage) {
    final offset = _walkthroughOffset(walkthroughChapters[stage]!);
    if (offset == null || !scrollController.hasClients) return;
    final position = scrollController.position;
    final target = (offset - 8).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if (MediaQuery.disableAnimationsOf(context)) {
      position.jumpTo(target);
    } else {
      position.animateTo(
        target,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> apply() async {
    if (_publicPreview) {
      final destination = Uri.tryParse(
        const String.fromEnvironment('CIVICOS_PARTNER_APPLICATION_URL'),
      );
      final hasForm =
          destination != null &&
          destination.scheme == 'https' &&
          destination.host.isNotEmpty &&
          destination.userInfo.isEmpty;
      final hasInbox =
          destination != null &&
          destination.scheme == 'mailto' &&
          destination.path.contains('@') &&
          !destination.hasAuthority;
      if (hasForm || hasInbox) {
        final tryDemo = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Become a CivicOS partner'),
            content: const Text(
              'Apply for real or try the process here with fictional details.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Try the demo'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(
                  hasForm ? 'Open application form' : 'Apply by email',
                ),
              ),
            ],
          ),
        );
        if (!mounted || tryDemo == null) return;
        if (!tryDemo) {
          final opened = await launchUrl(
            destination,
            webOnlyWindowName: '_self',
          );
          if (!opened && mounted) {
            _showToast(
              context,
              'Could not open the application destination.',
              error: true,
            );
          }
          return;
        }
      }
      final completed = await showDialog<bool>(
        context: context,
        builder: (_) => const _PartnerApplication(),
      );
      if (mounted && completed == true) {
        _showToast(
          context,
          'You completed the sample application. No information was sent.',
          title: 'Demo application complete',
        );
      }
      return;
    }
    if (widget.signInAsAdmin == null) {
      await widget.signIn?.call();
      return;
    }
    final saved = await _applyAsPartner(context, widget.registry!);
    if (mounted && saved == true) {
      _showToast(
        context,
        'Your demo application is awaiting review.',
        title: 'Application saved',
      );
    }
  }

  @override
  Widget build(BuildContext context) => Material(
    color: _homePaper,
    child: SafeArea(
      child: Column(
        children: [
          _withHomeGutters(_header()),
          _scrollProgress(),
          Expanded(
            child: CustomScrollView(
              controller: scrollController,
              physics: const ClampingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [_heroForest, _homeGreen],
                      ),
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: sectionGap),
                      child: _withHomeGutters(_hero()),
                    ),
                  ),
                ),
                SliverToBoxAdapter(child: SizedBox(height: sectionGap)),
                SliverToBoxAdapter(
                  child: _withHomeGutters(
                    Semantics(
                      header: true,
                      child: Text(
                        'What you can do with CivicOS',
                        style: _homeHeading.copyWith(fontSize: 36),
                      ),
                    ),
                  ),
                ),
                if (MediaQuery.sizeOf(context).width >= 1100) ...[
                  const SliverToBoxAdapter(child: SizedBox(height: 16)),
                  _HomeSectionReveal(
                    featureMotion: true,
                    child: _withHomeGutters(
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 14,
                          children: [
                            for (final stage in _WalkthroughStage.values)
                              Expanded(
                                child: _HomeFeature(
                                  stage: stage,
                                  compact: true,
                                  open: () => previewStage(stage),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ] else
                  for (final stage in _WalkthroughStage.values) ...[
                    const SliverToBoxAdapter(child: SizedBox(height: 16)),
                    _HomeSectionReveal(
                      featureMotion: true,
                      child: _withHomeGutters(
                        _HomeFeature(
                          stage: stage,
                          open: () => previewStage(stage),
                        ),
                      ),
                    ),
                  ],
                SliverToBoxAdapter(child: SizedBox(height: sectionGap)),
                _walkthroughSliver(),
                if (widget.registry case final registry?) ...[
                  SliverToBoxAdapter(child: SizedBox(height: sectionGap)),
                  _HomeSectionReveal(
                    child: _withHomeGutters(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Sample properties',
                            key: listings,
                            style: _homeHeading,
                          ),
                          _ListingBrowser(
                            api: registry.api,
                            signInRequired: true,
                            onSelect: (listing) =>
                                widget.signIn?.call(selected: listing),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                SliverToBoxAdapter(child: SizedBox(height: sectionGap)),
                _HomeSectionReveal(
                  child: _withHomeGutters(
                    _DemoPlans(key: pricing, preview: previewStage),
                  ),
                ),
                if (_publicPreview || widget.signIn != null) ...[
                  SliverToBoxAdapter(child: SizedBox(height: sectionGap)),
                  _HomeSectionReveal(
                    child: _withHomeGutters(
                      _PartnerBanner(key: partnerSection, apply: apply),
                    ),
                  ),
                ],
                SliverToBoxAdapter(child: SizedBox(height: sectionGap)),
                SliverToBoxAdapter(
                  child: ColoredBox(
                    color: _homeGreen,
                    child: _withHomeGutters(
                      _PublicFooter(
                        walkthrough: () => scrollTo(walkthrough),
                        listings: widget.registry == null
                            ? null
                            : () => scrollTo(listings),
                        pricing: () => scrollTo(pricing),
                        partners: !_publicPreview && widget.signIn == null
                            ? null
                            : () => scrollTo(partnerSection),
                        adminSignIn: widget.signInAsAdmin,
                        home: scrollHome,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _walkthroughSliver() => SliverMainAxisGroup(
    slivers: [
      SliverToBoxAdapter(
        child: _withHomeGutters(
          Column(
            key: walkthrough,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Semantics(
                header: true,
                child: const Text('Demo walkthrough', style: _homeHeading),
              ),
              const Text(
                'Follow Riverstone Plot from record review to a simulated pickup. Scroll through the steps or choose one below.',
                style: TextStyle(color: muted),
              ),
            ],
          ),
        ),
      ),
      PinnedHeaderSliver(
        child: ColoredBox(
          color: _homePaper,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: _withHomeGutters(
              ValueListenableBuilder(
                valueListenable: walkthroughStage,
                builder: (context, stage, _) =>
                    _WalkthroughTabs(stage: stage, onSelect: previewStage),
              ),
            ),
          ),
        ),
      ),
      for (final stage in _WalkthroughStage.values)
        _HomeSectionReveal(
          child: _withHomeGutters(
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: _WalkthroughPreview(
                key: walkthroughChapters[stage],
                stage: stage,
                next: stage == _WalkthroughStage.values.last
                    ? null
                    : () => previewStage(
                        _WalkthroughStage.values[stage.index + 1],
                      ),
              ),
            ),
          ),
        ),
    ],
  );

  Widget _withHomeGutters(Widget child) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 1280),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: MediaQuery.sizeOf(context).width >= 850 ? 42 : 20,
        ),
        child: SizedBox(width: double.infinity, child: child),
      ),
    ),
  );

  Widget _header() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      children: [
        _PublicWordmark(onTap: scrollHome),
        if (_publicPreview || widget.signIn != null)
          Wrap(
            spacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              TextButton(
                onPressed: apply,
                child: const Text('Become a partner'),
              ),
              OutlinedButton(
                onPressed: () => widget.signIn?.call(),
                child: Text(_publicPreview ? 'Demo sign-in' : 'Sign in'),
              ),
            ],
          ),
      ],
    ),
  );

  Widget _scrollProgress() => ExcludeSemantics(
    child: ColoredBox(
      color: _homeRule,
      child: SizedBox(
        height: 3,
        width: double.infinity,
        child: ListenableBuilder(
          listenable: scrollController,
          child: const ColoredBox(color: _homeGreen),
          builder: (context, child) {
            final position = scrollController.hasClients
                ? scrollController.position
                : null;
            final progress =
                position != null &&
                    position.hasContentDimensions &&
                    position.maxScrollExtent > 0
                ? (position.pixels / position.maxScrollExtent).clamp(0.0, 1.0)
                : 0.0;
            return FractionallySizedBox(
              key: const ValueKey('home-scroll-progress'),
              alignment: Alignment.centerLeft,
              widthFactor: progress,
              child: child,
            );
          },
        ),
      ),
    ),
  );

  Widget _hero() => LayoutBuilder(
    builder: (context, constraints) {
      final wide = constraints.maxWidth >= 930;
      final heroLink = TextButton.styleFrom(
        foregroundColor: _homeSage,
        padding: const EdgeInsets.symmetric(horizontal: 8),
      );
      final copy = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _publicPreview
                ? 'Browser demo · Fictional Guntur plot'
                : 'Guntur, Andhra Pradesh · Fictional demo',
            style: const TextStyle(
              color: _heroAccent,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          Semantics(
            header: true,
            child: Text(
              'See what changes for your plot',
              style: _homeHeading.copyWith(
                color: cream,
                fontSize: wide ? 55 : 38,
                height: 1.05,
                letterSpacing: wide ? -2.8 : -1.7,
              ),
            ),
          ),
          const SizedBox(height: 16),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 415),
            child: const Text(
              'Check whether your deed and tax record agree. See how a change '
              'to a building rule affects your plans.',
              style: TextStyle(fontSize: 18, height: 1.5, color: _homeSage),
            ),
          ),
          const SizedBox(height: 24),
          if (widget.signIn == null)
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _heroAccent,
                foregroundColor: _heroForest,
              ),
              onPressed: () => scrollTo(walkthrough),
              child: const Text('Try the walkthrough'),
            )
          else ...[
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _heroAccent,
                foregroundColor: _heroForest,
              ),
              onPressed: () => widget.signIn?.call(owned: true),
              child: const Text('Add an existing property'),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              children: [
                TextButton(
                  style: heroLink,
                  onPressed: () => scrollTo(walkthrough),
                  child: const Text('Try the walkthrough'),
                ),
                TextButton(
                  style: heroLink,
                  onPressed: () => scrollTo(listings),
                  child: const Text('Browse demo listings'),
                ),
              ],
            ),
          ],
        ],
      );
      final reduceMotion = MediaQuery.disableAnimationsOf(context);
      final preview = TweenAnimationBuilder<double>(
        tween: Tween(begin: reduceMotion ? 1.0 : 0.0, end: 1.0),
        duration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
        builder: (context, progress, child) => Transform.translate(
          offset: Offset(0, reduceMotion ? 0 : 14 * (1 - progress)),
          child: Opacity(opacity: .72 + .28 * progress, child: child),
        ),
        child: const _HeroPlot(),
      );
      return wide
          ? Row(
              children: [
                Expanded(flex: 2, child: copy),
                const SizedBox(width: 32),
                Expanded(flex: 3, child: preview),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [copy, const SizedBox(height: 22), preview],
            );
    },
  );
}

class _HomeSectionReveal extends StatefulWidget {
  const _HomeSectionReveal({required this.child, this.featureMotion = false});

  final Widget child;
  final bool featureMotion;

  @override
  State<_HomeSectionReveal> createState() => _HomeSectionRevealState();
}

class _HomeSectionRevealState extends State<_HomeSectionReveal> {
  bool revealed = false;
  bool featureEntered = false;

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        if (widget.featureMotion) {
          final narrow = constraints.crossAxisExtent < 760;
          final threshold = math.min(
            narrow ? 350.0 : 240.0,
            constraints.viewportMainAxisExtent * (narrow ? .48 : .32),
          );
          final visible = constraints.remainingPaintExtent;
          if (visible <= 0) featureEntered = false;
          if (visible >= threshold && visible > 0) featureEntered = true;
          return SliverToBoxAdapter(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: featureEntered ? 1 : 0),
              duration: reducedMotion || !featureEntered
                  ? Duration.zero
                  : const Duration(milliseconds: 520),
              curve: Curves.easeOutCubic,
              builder: (context, progress, child) => _FeatureReveal(
                progress: reducedMotion ? 1 : progress,
                child: child!,
              ),
              child: widget.child,
            ),
          );
        }
        // A sliver can be laid out in the scroll cache before it can paint.
        revealed |= constraints.remainingPaintExtent > 0;
        return SliverToBoxAdapter(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: revealed ? 1 : 0),
            duration: reducedMotion
                ? Duration.zero
                : const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            builder: (context, progress, child) {
              final visibility = reducedMotion ? 1.0 : progress;
              return Transform.translate(
                offset: Offset(0, 8 * (1 - visibility)),
                child: Opacity(opacity: .84 + .16 * visibility, child: child),
              );
            },
            child: widget.child,
          ),
        );
      },
    );
  }
}

class _PartnerBanner extends StatelessWidget {
  const _PartnerBanner({super.key, required this.apply});
  final VoidCallback apply;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: cream,
      border: Border.all(color: line),
      borderRadius: BorderRadius.circular(4),
    ),
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 730;
            final pitch = Padding(
              padding: EdgeInsets.all(wide ? 32 : 22),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _publicPreview
                        ? 'Try the partner application'
                        : 'Become a CivicOS partner',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: wide ? 30 : 24,
                      height: 1.12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _publicPreview
                        ? 'Explore the application as a sample captain, agent, engineer or lender. Use fictional details.'
                        : 'Help property owners get their paperwork in order. Apply as a captain, agent, engineer or lending partner.',
                    style: const TextStyle(color: sageTint, height: 1.45),
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: cream,
                      foregroundColor: ink,
                    ),
                    onPressed: apply,
                    icon: const Icon(Icons.badge_outlined),
                    label: Text(
                      _publicPreview
                          ? 'Try a demo application'
                          : 'Apply as a partner',
                    ),
                  ),
                ],
              ),
            );
            final photo = _MarketplacePhoto(
              'assets/properties/captain-pickup.jpg',
              height: wide ? 290 : 204,
              radius: 0,
              alignment: const Alignment(0, -0.65),
            );
            return ColoredBox(
              color: _homeGreen,
              child: wide
                  ? IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: pitch),
                          Expanded(child: photo),
                        ],
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [pitch, photo],
                    ),
            );
          },
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: _ResponsiveGrid(
            minColumnWidth: 230,
            children: [
              const _PartnerStep(
                '1',
                'Choose your role',
                'Pick your service and state.',
              ),
              const _PartnerStep(
                '2',
                'Add sample evidence',
                'Select the sample documents for your role.',
              ),
              if (_publicPreview)
                const _PartnerStep(
                  '3',
                  'Finish the demo',
                  'See a confirmation in your browser.',
                )
              else
                const _PartnerStep(
                  '3',
                  'Review your status',
                  'See the demo decision in Property partners.',
                ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _PartnerStep extends StatelessWidget {
  const _PartnerStep(this.number, this.title, this.detail);
  final String number;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        number,
        style: const TextStyle(color: accentGreen, fontWeight: FontWeight.w700),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(color: ink, fontWeight: FontWeight.w700),
            ),
            Text(detail, style: const TextStyle(color: muted, height: 1.4)),
          ],
        ),
      ),
    ],
  );
}

class _ListingBrowser extends StatefulWidget {
  const _ListingBrowser({
    required this.api,
    required this.onSelect,
    this.signInRequired = false,
  });

  final CivicApi api;
  final ValueChanged<_SampleListing> onSelect;
  final bool signInRequired;

  @override
  State<_ListingBrowser> createState() => _ListingBrowserState();
}

class _ListingBrowserState extends State<_ListingBrowser> {
  _Journey? filter;
  final search = TextEditingController();
  String query = '';

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  late Future<List<_SampleListing>> listings = loadListings();

  Future<List<_SampleListing>> loadListings() async {
    final data = await widget.api.call('listings') as Json;
    return (data['listings'] as List)
        .cast<Json>()
        .map(_SampleListing.fromJson)
        .toList();
  }

  Future<void> showListing(_SampleListing listing) async {
    final start = await showDialog<bool>(
      context: context,
      builder: (_) => _ListingPreview(
        listing: listing,
        signInRequired: widget.signInRequired,
      ),
    );
    if (mounted && start == true) widget.onSelect(listing);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(height: 4),
      const Text(
        'Fictional listings and example prices. Open one to see its paperwork checklist.',
      ),
      const SizedBox(height: 14),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: cream,
          border: Border.all(color: line),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: search,
              onChanged: (value) =>
                  setState(() => query = value.toLowerCase().trim()),
              decoration: InputDecoration(
                labelText: 'Search sample properties',
                hintText: 'Property name or district',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear property search',
                        onPressed: () {
                          search.clear();
                          setState(() => query = '');
                        },
                        icon: const Icon(Icons.close),
                      ),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final (title, journey) in const [
                  ('All properties', null),
                  ('Land', _Journey.build),
                  ('Flats', _Journey.flat),
                  ('Houses', _Journey.house),
                ])
                  ChoiceChip(
                    label: Text(title),
                    selected: filter == journey,
                    onSelected: (_) => setState(() => filter = journey),
                  ),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      FutureBuilder<List<_SampleListing>>(
        future: listings,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const LinearProgressIndicator(
              semanticsLabel: 'Loading sample properties',
            );
          }
          if (snapshot.hasError) {
            return panel('Could not load sample properties', [
              const Text('The listing catalog is temporarily unavailable.'),
              TextButton(
                onPressed: () => setState(() => listings = loadListings()),
                child: const Text('Retry'),
              ),
            ]);
          }
          final visible = snapshot.requireData.where((listing) {
            final searchable =
                '${listing.title} ${listing.location} ${listing.details}'
                    .toLowerCase();
            return (filter == null || filter == listing.journey) &&
                searchable.contains(query);
          }).toList();
          if (visible.isEmpty) {
            return panel('No matching sample properties', [
              const Text(
                'Try a different name or district, or clear the filters.',
              ),
              TextButton(
                onPressed: () {
                  search.clear();
                  setState(() {
                    query = '';
                    filter = null;
                  });
                },
                child: const Text('Clear filters'),
              ),
            ]);
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${visible.length} sample ${visible.length == 1 ? 'property' : 'properties'}',
                style: const TextStyle(color: muted),
              ),
              const SizedBox(height: 8),
              _ResponsiveGrid(
                minColumnWidth: 275,
                columnSlots: 3,
                children: [
                  for (final listing in visible)
                    _ListingCard(
                      key: ValueKey(listing.title),
                      listing: listing,
                      open: () => showListing(listing),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    ],
  );
}

class _ListingCard extends StatefulWidget {
  const _ListingCard({super.key, required this.listing, required this.open});

  final _SampleListing listing;
  final VoidCallback open;

  @override
  State<_ListingCard> createState() => _ListingCardState();
}

class _ListingCardState extends State<_ListingCard> {
  bool hovered = false;
  bool focused = false;

  @override
  Widget build(BuildContext context) {
    final listing = widget.listing;
    final active = hovered || focused;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Card(
      color: Colors.white,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(4),
        side: BorderSide(color: active ? accentGreen : line),
      ),
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: widget.open,
          onHover: (value) => setState(() => hovered = value),
          onFocusChange: (value) => setState(() => focused = value),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRect(
                child: AnimatedScale(
                  scale: active && !reduceMotion ? 1.04 : 1,
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  child: _MarketplacePhoto(
                    listing.photo,
                    height: 170,
                    radius: 0,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            listing.title,
                            style: const TextStyle(
                              color: ink,
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          color: accentGreen,
                          size: 19,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      listing.location,
                      style: const TextStyle(color: muted),
                    ),
                    Text(listing.details),
                    const SizedBox(height: 12),
                    Text(
                      listing.price,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: accentGreen,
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
}

class _ListingPreview extends StatelessWidget {
  const _ListingPreview({required this.listing, required this.signInRequired});

  final _SampleListing listing;
  final bool signInRequired;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 720;
    final photo = _MarketplacePhoto(
      listing.photo,
      height: wide ? 290 : 170,
      radius: 14,
    );
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _StatusTag('Sample listing', tone: muted),
        const SizedBox(height: 10),
        Text(
          listing.price,
          style: const TextStyle(
            color: accentGreen,
            fontSize: 30,
            fontWeight: FontWeight.w700,
          ),
        ),
        const Text('Example asking price', style: TextStyle(color: muted)),
        const SizedBox(height: 14),
        _listingFact(Icons.place_outlined, listing.location),
        const SizedBox(height: 8),
        _listingFact(Icons.home_work_outlined, listing.details),
        const SizedBox(height: 12),
        Text(listing.summary, style: const TextStyle(color: muted)),
        const SizedBox(height: 16),
        const _Notice(
          icon: Icons.checklist_outlined,
          text: 'Open the property checklist to review documents, approvals and captain support.',
        ),
      ],
    );
    return AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      title: Row(
        children: [
          Expanded(child: Text(listing.title)),
          IconButton(
            tooltip: 'Close property preview',
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close),
          ),
        ],
      ),
      content: SizedBox(
        width: 780,

        child: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 5, child: photo),
                  const SizedBox(width: 20),
                  Expanded(flex: 4, child: details),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [photo, const SizedBox(height: 16), details],
              ),
      ),
      actions: [
        FilledButton.icon(
          onPressed: () => Navigator.pop(context, true),
          icon: const Icon(Icons.arrow_forward),
          iconAlignment: IconAlignment.end,
          label: Text(
            signInRequired
                ? 'Sign in to plan this property'
                : 'Plan this property',
          ),
        ),
      ],
    );
  }

  Widget _listingFact(IconData icon, String text) => Row(
    children: [
      Icon(icon, size: 18, color: accentGreen),
      const SizedBox(width: 8),
      Expanded(
        child: Text(text, style: const TextStyle(color: ink)),
      ),
    ],
  );
}

class _MarketplacePhoto extends StatelessWidget {
  const _MarketplacePhoto(
    this.path, {
    required this.height,
    this.radius = 20,
    this.alignment = Alignment.center,
  });
  final String path;
  final double height;
  final double radius;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: Image.asset(
      path,
      height: height,
      width: double.infinity,
      fit: BoxFit.cover,
      alignment: alignment,
      excludeFromSemantics: true,
    ),
  );
}

class _DemoSignIn extends StatefulWidget {
  const _DemoSignIn({required this.api, this.admin = false});
  final CivicApi api;
  final bool admin;

  @override
  State<_DemoSignIn> createState() => _DemoSignInState();
}

class _DemoSignInState extends State<_DemoSignIn> {
  final email = TextEditingController();
  final password = TextEditingController();
  final otp = TextEditingController();
  bool verify = false;
  String? error;

  String get accountEmail => widget.admin ? _demoAdminEmail : _demoEmail;
  bool busy = false;

  Future<void> submit() async {
    if (busy) return;
    if (!verify) {
      if (email.text.trim().toLowerCase() != accountEmail ||
          password.text.isEmpty) {
        setState(
          () => error = widget.admin
              ? 'Enter the demo admin email and the password configured on the server.'
              : 'Enter the demo email and password.',
        );
        return;
      }
      setState(() {
        verify = true;
        error = null;
      });
      return;
    }
    if (otp.text.trim().length != _demoOtp.length) {
      setState(() => error = 'Enter the six-digit demo code.');
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final result = await widget.api.call(
        'session/sign-in',
        method: 'POST',
        body: {
          'email': email.text.trim(),
          'password': password.text,
          'code': otp.text.trim(),
        },
      ) as Json;
      if (!mounted) return;
      password.clear();
      Navigator.pop(context, result['role'] as String?);
    } catch (exception) {
      if (!mounted) return;
      setState(() {
        busy = false;
        verify = false;
        otp.clear();
        error = exception.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    otp.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: _DialogHeading(
      verify
          ? 'Verify demo sign-in'
          : widget.admin
          ? 'Sign in as demo admin'
          : 'Sign in to CivicOS',
      verify ? Icons.verified_user_outlined : Icons.lock_outline,
    ),
    content: SizedBox(
      width: 400,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (verify) ...[
            const _StatusTag(
              'Step 2 of 2 · Verification',
              icon: Icons.verified_user_outlined,
            ),
            const SizedBox(height: 10),
            const Text('Use demo code $_demoOtp.'),
            const SizedBox(height: 12),
            SizedBox(
              width: 180,
              child: TextField(
                controller: otp,
                autofocus: true,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(_demoOtp.length),
                ],
                onSubmitted: (_) => submit(),
                decoration: const InputDecoration(labelText: 'One-time code'),
              ),
            ),
          ] else ...[
            const _StatusTag(
              'Step 1 of 2 · Demo account',
              icon: Icons.key_outlined,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: email,
              keyboardType: TextInputType.emailAddress,
              inputFormatters: [LengthLimitingTextInputFormatter(254)],
              decoration: const InputDecoration(labelText: 'Demo email'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: password,
              obscureText: true,
              inputFormatters: [LengthLimitingTextInputFormatter(128)],
              onSubmitted: (_) => submit(),
              decoration: const InputDecoration(labelText: 'Demo password'),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
              decoration: BoxDecoration(
                color: sageTint,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.admin)
                    const Text(
                      'Use admin@civicos.test and the admin password set on the server.',
                    )
                  else ...[
                    const SelectableText('$_demoEmail\n$_demoPassword'),
                    TextButton.icon(
                      onPressed: () {
                        email.text = accountEmail;
                        password.text = _demoPassword;
                      },
                      icon: const Icon(Icons.edit_note_outlined),
                      label: const Text('Use test credentials'),
                    ),
                  ],
                ],
              ),
            ),
          ],
          if (error != null)
            _Notice(icon: Icons.error_outline, text: error!, tone: rust),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: busy ? null : () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: busy ? null : submit,
        child: Text(
          verify ? 'Verify and continue' : 'Continue to verification',
        ),
      ),
    ],
  );
}
