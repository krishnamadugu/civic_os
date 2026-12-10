part of 'main.dart';

const _demoEmail = 'demo@civicos.test';
const _demoPassword = 'CivicOS-demo-2026';
const _demoAdminEmail = 'admin@civicos.test';
const _demoOtp = '000000';
const _heroPhoto = 'assets/properties/courtyard-home.jpg';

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
    _Journey.build => 'assets/properties/garden-plot.jpg',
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
  late final registry = _ProviderRegistry(widget.api);
  String? role;
  bool loading = true;
  bool adminRules = false;
  _SampleListing? listing;
  bool addOwnedProperty = false;

  @override
  void initState() {
    super.initState();
    removeJourneyState(key: 'civicos.demo-session.v1');
    widget.api.onSessionExpired = clearSession;
    restoreSession();
  }

  @override
  void dispose() {
    widget.api.onSessionExpired = null;
    super.dispose();
  }

  Future<void> restoreSession() async {
    try {
      final session = await widget.api.call('session') as Json;
      if (!mounted) return;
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
      await widget.api.call('session/sign-out', method: 'POST');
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
    final accepted = await showDialog<String>(
      context: context,
      builder: (_) => _DemoSignIn(api: widget.api, admin: admin),
    );
    if (!mounted || accepted == null) return;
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
        api: widget.api,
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
      signInAsAdmin: signInAsAdmin,
    );
  }
}

class _MarketplaceHome extends StatefulWidget {
  const _MarketplaceHome({
    required this.registry,
    required this.signIn,
    required this.signInAsAdmin,
  });
  final _ProviderRegistry registry;
  final Future<void> Function({_SampleListing? selected, bool owned}) signIn;
  final VoidCallback signInAsAdmin;

  @override
  State<_MarketplaceHome> createState() => _MarketplaceHomeState();
}

class _MarketplaceHomeState extends State<_MarketplaceHome> {
  final listings = GlobalKey();
  final walkthrough = GlobalKey<_PublicWalkthroughState>();
  final plans = GlobalKey();

  double get sectionGap => MediaQuery.sizeOf(context).width >= 850 ? 56 : 30;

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
    walkthrough.currentState?.selectStage(stage);
    scrollTo(walkthrough);
  }

  Future<void> apply() async {
    final saved = await _applyAsPartner(context, widget.registry);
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
    color: paper,
    child: SafeArea(
      child: Column(
        children: [
          _homeWidth(_header()),
          const Divider(height: 1, color: line),
          Expanded(
            child: CustomScrollView(
              physics: const ClampingScrollPhysics(),
              slivers: [
                for (final section in [
                  _hero(),
                  SizedBox(height: sectionGap),
                  _ScrollReveal(
                    key: const ValueKey('demo-plans-reveal'),
                    child: _DemoPlans(key: plans, preview: previewStage),
                  ),
                  SizedBox(height: sectionGap),
                  _ScrollReveal(child: _PublicWalkthrough(key: walkthrough)),
                  SizedBox(height: sectionGap),
                  _ScrollReveal(
                    buildContent: (progress) => _PlotStudy(
                      progress: progress,
                      open: () => previewStage(_WalkthroughStage.preflight),
                    ),
                  ),
                  SizedBox(height: sectionGap),
                  _ScrollReveal(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Sample properties',
                          key: listings,
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w700,
                            color: ink,
                          ),
                        ),
                        _ListingBrowser(
                          api: widget.registry.api,
                          signInRequired: true,
                          onSelect: (listing) =>
                              widget.signIn(selected: listing),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: sectionGap),
                  _ScrollReveal(child: _PartnerBanner(apply: apply)),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: widget.signInAsAdmin,
                      child: const Text('Demo admin sign-in'),
                    ),
                  ),
                ])
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverToBoxAdapter(child: _homeWidth(section)),
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 40)),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _homeWidth(Widget child) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 1200),
      child: SizedBox(width: double.infinity, child: child),
    ),
  );

  Widget _header() => LayoutBuilder(
    builder: (context, constraints) {
      final wide = constraints.maxWidth >= 1040;
      final links = <(String, VoidCallback)>[
        ('How it works', () => scrollTo(walkthrough)),
        ('Sample listings', () => scrollTo(listings)),
        ('Demo plans', () => scrollTo(plans)),
        ('Become a partner', apply),
      ];
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 12, 10),
        child: Row(
          children: [
            const _IconTile(Icons.location_city_outlined, size: 32),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'CivicOS',
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 23,
                  height: 1.1,
                  fontWeight: FontWeight.w700,
                  color: ink,
                ),
              ),
            ),
            if (wide)
              for (final (label, action) in links) _HomeAction(label, action)
            else
              PopupMenuButton<VoidCallback>(
                tooltip: 'Explore CivicOS',
                onSelected: (action) => action(),
                itemBuilder: (_) => [
                  for (final (label, action) in links)
                    PopupMenuItem(value: action, child: Text(label)),
                ],
              ),
            const SizedBox(width: 8),
            _HomeAction('Sign in', () => widget.signIn(), primary: true),
          ],
        ),
      );
    },
  );

  Widget _hero() => LayoutBuilder(
    builder: (context, constraints) {
      final wide = MediaQuery.sizeOf(context).width > 800;
      final actions = [
        _HomeAction(
          'Add an existing property',
          () => widget.signIn(owned: true),
          primary: true,
        ),
        _HomeAction('Try the walkthrough', () => scrollTo(walkthrough)),
        _HomeAction('Browse demo listings', () => scrollTo(listings)),
      ];
      final copy = Padding(
        padding: wide
            ? const EdgeInsets.fromLTRB(32, 36, 18, 26)
            : const EdgeInsets.fromLTRB(20, 24, 16, 18),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.place_outlined, color: accentGreen, size: 17),
                SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'Guntur property demo',
                    style: TextStyle(
                      color: accentGreen,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'See what changes for your plot',
              style: TextStyle(
                fontSize: wide ? 54 : 36,
                fontFamily: 'Roboto',
                height: 1.07,
                letterSpacing: -1.5,
                fontWeight: FontWeight.w700,
                color: ink,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Compare property records, see how a rule applies to your plot, and plan your paperwork with a demo Captain.',
              style: TextStyle(
                fontFamily: 'Roboto',
                fontSize: 18,
                height: 1.5,
                color: muted,
              ),
            ),
            const SizedBox(height: 24),
            if (constraints.maxWidth < 420)
              SizedBox(
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (index, action) in actions.indexed) ...[
                      if (index > 0) const SizedBox(height: 6),
                      action,
                    ],
                  ],
                ),
              )
            else
              Wrap(spacing: 10, runSpacing: 8, children: actions),
          ],
        ),
      );
      const preview = _HeroPlot();
      return Container(
        padding: EdgeInsets.all(wide ? 18 : 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [cream, sageTint],
          ),
          border: Border.all(color: line),
          borderRadius: BorderRadius.circular(26),
        ),
        child: wide
            ? Row(
                children: [
                  Expanded(child: copy),
                  const Expanded(child: preview),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [copy, preview],
              ),
      );
    },
  );
}

class _PartnerBanner extends StatelessWidget {
  const _PartnerBanner({required this.apply});
  final VoidCallback apply;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: cream,
      border: Border.all(color: line),
      borderRadius: BorderRadius.circular(22),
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
                    'Become a CivicOS partner',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: wide ? 30 : 24,
                      height: 1.12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Help property owners get their paperwork in order. Apply as a captain, agent, engineer or lending partner.',
                    style: TextStyle(color: sageTint, height: 1.45),
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: cream,
                      foregroundColor: ink,
                    ),
                    onPressed: apply,
                    icon: const Icon(Icons.badge_outlined),
                    label: const Text('Apply as a partner'),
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
              color: ink,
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
        const Padding(
          padding: EdgeInsets.all(20),
          child: _ResponsiveGrid(
            minColumnWidth: 230,
            children: [
              _PartnerStep(
                '1',
                'Choose your role',
                'Pick your service and state.',
              ),
              _PartnerStep(
                '2',
                'Add sample evidence',
                'Select the sample documents for your role.',
              ),
              _PartnerStep(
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
      CircleAvatar(
        radius: 15,
        foregroundColor: accentGreen,
        backgroundColor: sageTint,
        child: Text(number),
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
        borderRadius: BorderRadius.circular(16),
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

class _HomeAction extends StatefulWidget {
  const _HomeAction(this.label, this.onTap, {this.primary = false});
  final String label;
  final VoidCallback onTap;
  final bool primary;

  @override
  State<_HomeAction> createState() => _HomeActionState();
}

class _HomeActionState extends State<_HomeAction> {
  bool hovered = false;
  bool focused = false;

  @override
  Widget build(BuildContext context) {
    final active = hovered || focused;
    final animate = !MediaQuery.disableAnimationsOf(context);
    const radius = BorderRadius.all(Radius.circular(10));
    return MouseRegion(
      onEnter: (_) => setState(() => hovered = true),
      onExit: (_) => setState(() => hovered = false),
      child: AnimatedContainer(
        duration: animate ? const Duration(milliseconds: 160) : Duration.zero,
        curve: Curves.easeOut,
        transform: Matrix4.translationValues(0, animate && hovered ? -2 : 0, 0),
        decoration: BoxDecoration(
          borderRadius: radius,
          color: widget.primary
              ? (active ? ink : accentGreen)
              : (active ? sageTint : cream),
          border: Border.all(color: focused ? accentGreen : line),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radius,
            onTap: widget.onTap,
            onFocusChange: (value) => setState(() => focused = value),
            mouseCursor: SystemMouseCursors.click,
            child: Container(
              constraints: const BoxConstraints(minHeight: 46),
              padding: const EdgeInsets.fromLTRB(14, 10, 13, 9),

              child: Text(
                widget.label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 16,
                  height: 1.25,
                  fontWeight: FontWeight.w700,
                  color: widget.primary ? cream : accentGreen,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
