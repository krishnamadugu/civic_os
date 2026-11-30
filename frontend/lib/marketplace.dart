part of 'main.dart';

const _demoEmail = 'demo@civicos.test';
const _demoPassword = 'CivicOS-demo-2026';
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
    this.photo,
  );

  final String title;
  final _Region region;
  final String district;
  final _Journey journey;
  final String details;
  final String price;
  final String photo;

  String get location => '${region.districts[district]}, ${region.title}';
}

const _sampleListings = [
  _SampleListing(
    'Garden Lane Plot',
    _Region.andhra,
    'guntur',
    _Journey.build,
    '120 sq yd residential plot',
    '₹24 lakh',
    'assets/properties/garden-plot.jpg',
  ),
  _SampleListing(
    'Deccan Terrace Flat',
    _Region.telangana,
    'hyderabad',
    _Journey.flat,
    '2 bedrooms · 1,180 sq ft',
    '₹68 lakh',
    'assets/properties/deccan-flat.jpg',
  ),
  _SampleListing(
    'Courtyard House',
    _Region.andhra,
    'guntur',
    _Journey.house,
    '3 bedrooms · 1,750 sq ft',
    '₹92 lakh',
    _heroPhoto,
  ),
];

class _MarketplaceShell extends StatefulWidget {
  const _MarketplaceShell({required this.api});
  final CivicApi api;

  @override
  State<_MarketplaceShell> createState() => _MarketplaceShellState();
}

class _MarketplaceShellState extends State<_MarketplaceShell> {
  final registry = _ProviderRegistry();
  bool signedIn = false;
  _SampleListing? listing;
  bool addOwnedProperty = false;

  Future<void> signIn({_SampleListing? selected, bool owned = false}) async {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (_) => const _DemoSignIn(),
    );
    if (mounted && accepted == true) {
      setState(() {
        listing = selected;
        addOwnedProperty = owned;
        signedIn = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) => signedIn
      ? _Workspace(
          api: widget.api,
          registry: registry,
          listing: listing,
          addOwnedProperty: addOwnedProperty,
          onSignOut: () => setState(() {
            signedIn = false;
            listing = null;
            addOwnedProperty = false;
          }),
        )
      : _MarketplaceHome(registry: registry, signIn: signIn);
}

class _MarketplaceHome extends StatefulWidget {
  const _MarketplaceHome({required this.registry, required this.signIn});
  final _ProviderRegistry registry;
  final Future<void> Function({_SampleListing? selected, bool owned}) signIn;

  @override
  State<_MarketplaceHome> createState() => _MarketplaceHomeState();
}

class _MarketplaceHomeState extends State<_MarketplaceHome> {
  final listings = GlobalKey();

  void browse() {
    final context = listings.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 350),
      );
    }
  }

  Future<void> apply() async {
    final saved = await _applyAsPartner(context, widget.registry);
    if (mounted && saved == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.registry.savedLocally
                ? 'Demo application saved and awaiting review.'
                : 'Demo application is awaiting review for this session.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xfff8f6f0),
    appBar: AppBar(
      backgroundColor: const Color(0xfff8f6f0),
      titleSpacing: 16,
      title: const Text(
        'CivicOS',
        style: TextStyle(fontWeight: FontWeight.w900, color: ink),
      ),
      actions: [
        if (MediaQuery.sizeOf(context).width < 480)
          IconButton(
            tooltip: 'Become a partner',
            onPressed: apply,
            icon: const Icon(Icons.badge_outlined),
          )
        else
          OutlinedButton.icon(
            onPressed: apply,
            icon: const Icon(Icons.badge_outlined),
            label: const Text('Become a partner'),
          ),
        Padding(
          padding: const EdgeInsets.only(right: 12, left: 4),
          child: FilledButton(
            onPressed: () => widget.signIn(),
            child: const Text('Sign in'),
          ),
        ),
      ],
    ),
    body: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1300),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _hero(),
              const SizedBox(height: 28),
              _ResponsiveGrid(
                minColumnWidth: 260,
                children: [
                  _homeService(
                    Icons.upload_file_outlined,
                    'Upload your property records',
                    'Start with a property you already own. Use fictional text records or enter the details manually in this demo.',
                  ),
                  _homeService(
                    Icons.support_agent_outlined,
                    'Choose a property captain',
                    'Compare demo captains, choose a pickup window and track the work through document return.',
                  ),
                  _homeService(
                    Icons.fact_check_outlined,
                    'Track paperwork and approvals',
                    'See the document checklist, approval steps and captain updates in one place.',
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Sample properties',
                key: listings,
                style: const TextStyle(
                  fontSize: 29,
                  fontWeight: FontWeight.w800,
                  color: ink,
                ),
              ),
              _ListingBrowser(
                signInRequired: true,
                onSelect: (listing) => widget.signIn(selected: listing),
              ),
              const SizedBox(height: 24),
              _PartnerBanner(apply: apply),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _hero() => LayoutBuilder(
    builder: (context, constraints) {
      final wide = constraints.maxWidth >= 830;
      final copy = Container(
        padding: const EdgeInsets.all(26),
        decoration: BoxDecoration(
          color: ink,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Get help with the paperwork for a property you own.',
              style: TextStyle(
                fontSize: wide ? 43 : 34,
                height: 1.06,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Add your existing property and upload its records. Choose a CivicOS Captain to coordinate the approval process and track each step from document pickup to return.',
              style: TextStyle(
                fontSize: 16,
                height: 1.45,
                color: Color(0xffd6e7de),
              ),
            ),
            const SizedBox(height: 22),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xffd9efbe),
                    foregroundColor: ink,
                  ),
                  onPressed: () => widget.signIn(owned: true),
                  child: const Text('Add an existing property'),
                ),
                TextButton(
                  style: TextButton.styleFrom(foregroundColor: Colors.white),
                  onPressed: browse,
                  child: const Text('Browse demo listings'),
                ),
              ],
            ),
          ],
        ),
      );
      final photo = _MarketplacePhoto(_heroPhoto, height: wide ? 350 : 230);
      if (wide) {
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: copy),
              const SizedBox(width: 16),
              Expanded(child: photo),
            ],
          ),
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [copy, const SizedBox(height: 16), photo],
      );
    },
  );

  Widget _homeService(IconData icon, String title, String details) =>
      panel(title, [
        _IconTile(icon),
        const SizedBox(height: 10),
        Text(details, style: const TextStyle(height: 1.45, color: muted)),
      ]);
}

class _PartnerBanner extends StatelessWidget {
  const _PartnerBanner({required this.apply});
  final VoidCallback apply;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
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
                      fontSize: wide ? 34 : 28,
                      height: 1.12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Help property owners get their paperwork in order. Apply as a captain, agent, engineer or lending partner.',
                    style: TextStyle(color: Color(0xffd6e7de), height: 1.45),
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xffd9efbe),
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
                'Select identity, credentials and past work.',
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
        foregroundColor: teal,
        backgroundColor: const Color(0xffe0efe8),
        child: Text(number),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(color: ink, fontWeight: FontWeight.w800),
            ),
            Text(detail, style: const TextStyle(color: muted, height: 1.4)),
          ],
        ),
      ),
    ],
  );
}

class _ListingBrowser extends StatefulWidget {
  const _ListingBrowser({required this.onSelect, this.signInRequired = false});

  final ValueChanged<_SampleListing> onSelect;
  final bool signInRequired;

  @override
  State<_ListingBrowser> createState() => _ListingBrowserState();
}

class _ListingBrowserState extends State<_ListingBrowser> {
  _Journey? filter;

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
      const Text('Fictional listings and prices for the local demonstration.'),
      const SizedBox(height: 12),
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
      const SizedBox(height: 14),
      _ResponsiveGrid(
        minColumnWidth: 275,
        columnSlots: 3,
        children: [
          for (final listing in _sampleListings)
            if (filter == null || filter == listing.journey)
              _listingCard(listing),
        ],
      ),
    ],
  );

  Widget _listingCard(_SampleListing listing) => Card(
    color: Colors.white,
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: line),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _MarketplacePhoto(listing.photo, height: 170, radius: 0),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                listing.title,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(listing.location),
              Text(listing.details),
              const SizedBox(height: 8),
              Text(
                listing.price,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: teal,
                ),
              ),
              TextButton(
                onPressed: () => showListing(listing),
                child: Text('View ${listing.title}'),
              ),
            ],
          ),
        ),
      ],
    ),
  );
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
            color: teal,
            fontSize: 30,
            fontWeight: FontWeight.w800,
          ),
        ),
        const Text('Example asking price', style: TextStyle(color: muted)),
        const SizedBox(height: 14),
        _listingFact(Icons.place_outlined, listing.location),
        const SizedBox(height: 8),
        _listingFact(Icons.home_work_outlined, listing.details),
        const SizedBox(height: 16),
        const _Notice(
          icon: Icons.checklist_outlined,
          text:
              'Open the property checklist to review documents, approvals and captain support.',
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
      Icon(icon, size: 18, color: teal),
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
  const _DemoSignIn();

  @override
  State<_DemoSignIn> createState() => _DemoSignInState();
}

class _DemoSignInState extends State<_DemoSignIn> {
  final email = TextEditingController();
  final password = TextEditingController();
  final otp = TextEditingController();
  bool verify = false;
  String? error;

  void submit() {
    if (verify) {
      if (otp.text.trim() == _demoOtp) {
        Navigator.pop(context, true);
      } else {
        setState(() => error = 'Enter the six-digit demo code.');
      }
    } else if (email.text.trim().toLowerCase() == _demoEmail &&
        password.text == _demoPassword) {
      password.clear();
      setState(() {
        verify = true;
        error = null;
      });
    } else {
      setState(() => error = 'Use the test email and password shown below.');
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
      verify ? 'Verify demo sign-in' : 'Sign in to CivicOS',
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
              decoration: const InputDecoration(labelText: 'Demo email'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: password,
              obscureText: true,
              onSubmitted: (_) => submit(),
              decoration: const InputDecoration(labelText: 'Demo password'),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
              decoration: BoxDecoration(
                color: const Color(0xffedf7f1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SelectableText('$_demoEmail\n$_demoPassword'),
                  TextButton.icon(
                    onPressed: () {
                      email.text = _demoEmail;
                      password.text = _demoPassword;
                    },
                    icon: const Icon(Icons.edit_note_outlined),
                    label: const Text('Use test credentials'),
                  ),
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
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: submit,
        child: Text(
          verify ? 'Verify and continue' : 'Continue to verification',
        ),
      ),
    ],
  );
}
