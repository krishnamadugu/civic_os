part of 'main.dart';

enum _PublicPage {
  about(
    'About',
    '/about',
    'We’re building CivicOS to make property records and planning rules easier to understand.',
    [
      (
        'Why CivicOS exists',
        'Before buying, building on, or registering a property, owners often have to piece together information from deeds, tax records, and planning documents. CivicOS is an independent initiative that brings those details together so people can spot a discrepancy and know what to check next.',
      ),
      (
        'The people behind CivicOS',
        'CivicOS brings together product design, software engineering, and regulatory research. The work includes turning property paperwork into clear steps, building checks that explain their results, and tracing those results back to the relevant rule and version.',
      ),
      (
        'The Riverstone project',
        'Our first release follows Riverstone, a fictional residential plot in Guntur, Andhra Pradesh. It shows how owners can compare records, test a proposal against sample building rules, and see what changes when a rule is updated.',
      ),
    ],
  ),
  careers(
    'Careers',
    '/careers',
    'Clearer property paperwork takes local knowledge and careful work.',
    [
      ('Open roles', 'There are no published job openings at CivicOS.'),
      (
        'What the project works on',
        'CivicOS brings together product design, software engineering, and property research. The work ranges from making checklist steps understandable to showing exactly which rule version a report uses.',
      ),
      (
        'Explore the partner programme',
        'The public homepage includes a simulated partner application for Captains, agents, engineers and lenders. Use the supplied sample evidence to see how the review works.',
      ),
    ],
  ),
  contact(
    'Contact us',
    '/contact',
    'Find help for the demo or prepare feedback for your organiser.',
    [
      (
        'Get help with a task',
        'The Help centre covers sign-in, opening sample properties, comparing records and reading a preflight result.',
      ),
      (
        'Tell your organiser what happened',
        'Share the page or tool name, the steps you took, what you expected, and what you saw. If it only happens on a particular device or browser, include that too.',
      ),
      (
        'Use sample details in feedback',
        'Refer to the fictional property name and the sample values shown in the demo. Keep real addresses, ownership documents and personal identifiers out of your report.',
      ),
    ],
  ),
  help(
    'Help centre',
    '/help',
    'Find the steps for the task you’re trying to finish.',
    [
      (
        'How can I explore without signing in?',
        'Choose Try the walkthrough on the homepage. You can compare two sample records, check a setback or see how a simulated pickup works.',
      ),
      (
        'How do I sign in to the demo?',
        'Choose Sign in on the homepage. The local demo displays sample credentials and accepts verification code 000000. A Firebase-enabled preview offers Google sign-in.',
      ),
      (
        'Where are saved properties and drafts?',
        'Open My properties to find saved sample plots. To resume an unfinished form, use the same browser profile and local address where you started it.',
      ),
      (
        'Why is a preflight check incomplete?',
        'Open the rule details to see which measurement is missing or conflicts with another value. Review the plot width, depth and declared area before running the report again.',
      ),
      (
        'What can I upload?',
        'Use the fictional plain-text examples for the document checker. Open Documents after saving a sample property to add records to that property.',
      ),
    ],
  ),
  privacy(
    'Privacy',
    '/privacy',
    'See what stays in this browser, what the local server saves, and how to clear drafts.',
    [
      (
        'Web browser',
        'This browser can remember unfinished forms, the selected property and checklist progress. A session cookie keeps the demo signed in.',
      ),
      (
        'Local demo server',
        'Saved sample properties, document summaries and simulated partner applications are stored in the local SQLite database. Uploaded sample text is processed by the local application.',
      ),
      (
        'Firebase-enabled preview',
        'If this preview offers Google sign-in, Google handles authentication and the server stores sample workspace records in Firestore under your account. Use fictional property information in either mode.',
      ),
      (
        'End the session and clear drafts',
        'Sign out to end the server session. Clearing site data for this address removes browser drafts and preferences. Saved sample workspace records are managed separately by the local demo server.',
      ),
      (
        'Use fictional information',
        'Use sample names and records. Keep real property documents, payment details and identity numbers outside this demo.',
      ),
    ],
  ),
  guidelines(
    'Demo guidelines',
    '/demo-guidelines',
    'Understand the scope of the fictional Guntur release before trying a report.',
    [
      (
        'Use a rectangular residential plot',
        'The preflight supports individual rectangular residential plots in the built-in example. Use fictional dimensions and documents from the demo.',
      ),
      (
        'Read the result and its source',
        'Open each rule detail to check the limit, your measurement and the source version. Address missing or conflicting facts before relying on a comparison within the demo.',
      ),
      (
        'Confirm real requirements with the authority',
        'For an actual property, check requirements with the relevant authority and a qualified professional. The demo does not file applications, verify ownership or assess structural safety.',
      ),
      (
        'Preview prices and pickup',
        'The plans show illustrative prices and their buttons open free walkthroughs. Captain pickup, return and provider review are simulated.',
      ),
    ],
  );

  const _PublicPage(this.title, this.path, this.lead, this.sections);

  final String title;
  final String path;
  final String lead;
  final List<(String, String)> sections;
}

class _PublicWordmark extends StatelessWidget {
  const _PublicWordmark({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: 'Go to homepage',
    child: TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: ink,
        padding: EdgeInsets.zero,
      ),
      child: const Text(
        'CivicOS',
        style: TextStyle(
          fontSize: 24,
          height: 1.1,
          letterSpacing: -0.9,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}

class _PublicFooter extends StatelessWidget {
  const _PublicFooter({
    required this.walkthrough,
    required this.listings,
    required this.pricing,
    required this.partners,
    required this.adminSignIn,
    required this.home,
  });

  final VoidCallback walkthrough;
  final VoidCallback? listings;
  final VoidCallback pricing;
  final VoidCallback? partners;
  final VoidCallback? adminSignIn;
  final VoidCallback home;

  @override
  Widget build(BuildContext context) {
    VoidCallback page(_PublicPage page) =>
        () => Navigator.of(context).pushNamed<void>(page.path, arguments: home);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 14,
            runSpacing: 12,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(
                    'Need help with the demo?',
                    style: TextStyle(
                      color: cream,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'Find answers about sign-in, property records and sample reports.',
                    style: TextStyle(color: _homeSage),
                  ),
                ],
              ),
              FilledButton.icon(
                onPressed: page(_PublicPage.help),
                style: FilledButton.styleFrom(
                  backgroundColor: cream,
                  foregroundColor: _homeGreen,
                ),
                icon: const Icon(Icons.arrow_forward, size: 17),
                iconAlignment: IconAlignment.end,
                label: const Text('Find an answer'),
              ),
            ],
          ),
          const Divider(height: 36, color: _homeRule),
          _ResponsiveGrid(
            minColumnWidth: 155,
            children: [
              _group('Product', [
                ('Walkthrough', walkthrough),
                if (listings case final open?) ('Sample listings', open),
                ('Compare plans', pricing),
              ]),
              _group('Company', [
                ('About', page(_PublicPage.about)),
                ('Careers', page(_PublicPage.careers)),
                ('Contact us', page(_PublicPage.contact)),
                if (partners case final open?) ('Partner programme', open),
              ]),
              _group('Resources', [
                ('Help centre', page(_PublicPage.help)),
                ('Privacy', page(_PublicPage.privacy)),
                ('Demo guidelines', page(_PublicPage.guidelines)),
              ]),
            ],
          ),
          const Divider(height: 24, color: _homeRule),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(
                    'CivicOS',
                    style: TextStyle(
                      color: cream,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'Independent demonstration · Fictional property data',
                    style: TextStyle(color: _homeSage, fontSize: 13),
                  ),
                ],
              ),
              if (adminSignIn case final signIn?)
                _link('Demo admin sign-in', signIn),
            ],
          ),
        ],
      ),
    );
  }

  Widget _group(String title, List<(String, VoidCallback)> links) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(color: cream, fontWeight: FontWeight.w700),
      ),
      for (final (label, open) in links) _link(label, open),
    ],
  );

  Widget _link(String label, VoidCallback open) => TextButton(
    onPressed: open,
    style: TextButton.styleFrom(
      foregroundColor: _homeSage,
      padding: EdgeInsets.zero,
    ),
    child: Text(
      label,
      style: const TextStyle(
        decoration: TextDecoration.underline,
        decorationColor: _homeSage,
      ),
    ),
  );
}

class _PublicInformation extends StatefulWidget {
  const _PublicInformation({required this.page, this.home});

  final _PublicPage page;
  final VoidCallback? home;

  @override
  State<_PublicInformation> createState() => _PublicInformationState();
}

class _PublicInformationState extends State<_PublicInformation> {
  String query = '';

  _PublicPage get page => widget.page;

  void open(_PublicPage other) =>
      Navigator.of(context).pushNamed<void>(other.path, arguments: widget.home);

  Future<void> copyFeedback() async {
    try {
      await Clipboard.setData(
        const ClipboardData(
          text:
              'CivicOS demo feedback\nPage or tool:\nSample property:\n'
              'Steps to reproduce:\nExpected result:\nActual result:\nDevice and browser:',
        ),
      );
      if (mounted) _showToast(context, 'Feedback template copied.');
    } on PlatformException {
      if (mounted) {
        _showToast(context, 'Could not copy the template.', error: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _homePaper,
      appBar: AppBar(
        backgroundColor: _homePaper,
        titleSpacing: 0,
        centerTitle: false,
        title: _inColumn(
          Align(
            alignment: Alignment.centerLeft,
            child: _PublicWordmark(
              onTap: () {
                Navigator.of(context).popUntil((route) => route.isFirst);
                widget.home?.call();
              },
            ),
          ),
        ),
        automaticallyImplyLeading: false,
      ),
      body: CustomScrollView(
        slivers: [
          const SliverToBoxAdapter(child: SizedBox(height: 12)),
          _HomeSectionReveal(child: _inColumn(_hero())),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
          for (final section in _sections(context))
            _PublicScrollLift(
              key: section.key,
              child: _inColumn(
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: section,
                ),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 20)),
          SliverLayoutBuilder(
            builder: (context, constraints) => SliverToBoxAdapter(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: math.max(
                    0.0,
                    constraints.viewportMainAxisExtent -
                        constraints.precedingScrollExtent,
                  ),
                ),
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: ColoredBox(
                    color: _heroForest,
                    child: _inColumn(_directory()),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _sections(BuildContext context) {
    final width = math.min(1040.0, MediaQuery.sizeOf(context).width) - 40;
    List<Widget> cards(double minWidth, List<Widget> children) =>
        width >= minWidth * 2 + 12
        ? [
            _ResponsiveGrid(
              minColumnWidth: minWidth,
              gap: 12,
              children: children,
            ),
          ]
        : children;

    final sections = page.sections;
    switch (page) {
      case _PublicPage.about:
        return [
          _card(sections[0], Icons.business_outlined, highlighted: true),
          ...cards(330, [
            _card(
              sections[1],
              Icons.groups_outlined,
              action: _link('Contact CivicOS', _PublicPage.contact),
            ),
            _card(
              sections[2],
              Icons.location_on_outlined,
              action: _link('Read the demo guidelines', _PublicPage.guidelines),
            ),
          ]),
        ];
      case _PublicPage.careers:
        return [
          _card(sections[0], Icons.work_outline, highlighted: true),
          ...cards(330, [
            _card(sections[1], Icons.groups_outlined),
            if (!_publicPreview) _card(sections[2], Icons.handshake_outlined),
          ]),
        ];
      case _PublicPage.contact:
        return [
          ...cards(330, [
            _card(
              sections[0],
              Icons.help_outline,
              action: _link('Open help centre', _PublicPage.help),
            ),
            _card(
              sections[1],
              Icons.edit_note,
              action: OutlinedButton.icon(
                onPressed: copyFeedback,
                icon: const Icon(Icons.copy_outlined, size: 17),
                label: const Text('Copy feedback template'),
              ),
            ),
          ]),
          _card(sections[2], Icons.privacy_tip_outlined, highlighted: true),
        ];
      case _PublicPage.help:
        final helpSections = _publicPreview
            ? [
                sections[0],
                (
                  'Can I sign in or save property data here?',
                  'Use Demo sign-in on the homepage to start a fictional session. The public site does not upload documents or save property records.',
                ),
                sections[3],
              ]
            : sections;
        final articles = helpSections.where(
          (section) =>
              '${section.$1} ${section.$2}'.toLowerCase().contains(query),
        );
        return [
          _heading(query.isEmpty ? 'Common questions' : 'Search results'),
          if (articles.isEmpty)
            const Text('No matching topics. Try “sign in” or “plot”.'),
          for (final (title, body) in articles)
            KeyedSubtree(key: ValueKey(title), child: _question(title, body)),
          Align(
            alignment: Alignment.centerLeft,
            child: _link('Contact us for more help', _PublicPage.contact),
          ),
        ];
      case _PublicPage.privacy:
        return [
          _heading('Where information is stored'),
          if (_publicPreview)
            _card((
              'Public walkthrough',
              'The demo session and sample application stay in memory until you reload or close the page. The public demo accepts no uploads and saves no property records. If a real application link is provided, its destination handles the information you submit there.',
            ), Icons.shield_outlined)
          else ...[
            ...cards(265, [
              _card(sections[0], Icons.devices_outlined),
              _card(sections[1], Icons.dns_outlined),
              _card(sections[2], Icons.cloud_outlined),
            ]),
            _card(sections[3], Icons.logout, highlighted: true),
            _card(sections[4], Icons.shield_outlined),
          ],
        ];
      case _PublicPage.guidelines:
        return [
          _heading('Before you run a preflight'),
          ...cards(265, [
            _card(sections[0], Icons.square_foot),
            _card(sections[1], Icons.fact_check_outlined),
            _card(sections[2], Icons.account_balance_outlined),
          ]),
          _card(sections[3], Icons.event_available_outlined, highlighted: true),
        ];
    }
  }

  Widget _heading(String title, {double size = 24}) => Semantics(
    header: true,
    child: Text(title, style: _homeHeading.copyWith(fontSize: size)),
  );

  Widget _link(String label, _PublicPage target) => TextButton.icon(
    onPressed: () => open(target),
    iconAlignment: IconAlignment.end,
    icon: const Icon(Icons.arrow_forward, size: 17),
    label: Text(label),
  );

  Widget _directory() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 24),
    child: _ResponsiveGrid(
      minColumnWidth: 220,
      children: [
        for (final (label, pages) in const [
          (
            'Company',
            [_PublicPage.about, _PublicPage.careers, _PublicPage.contact],
          ),
          (
            'Resources',
            [_PublicPage.help, _PublicPage.privacy, _PublicPage.guidelines],
          ),
        ])
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: cream,
                  fontWeight: FontWeight.w700,
                ),
              ),
              for (final other in pages)
                if (other != page)
                  TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: _homeSage,
                      padding: EdgeInsets.zero,
                    ),
                    onPressed: () => open(other),
                    child: Text(other.title),
                  ),
            ],
          ),
      ],
    ),
  );

  Widget _inColumn(Widget child) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 1040),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: SizedBox(width: double.infinity, child: child),
      ),
    ),
  );

  Widget _hero() {
    final photo = switch (page) {
      _PublicPage.about => _plotPhoto,
      _PublicPage.careers => 'assets/properties/document-handoff.jpg',
      _PublicPage.help => _recordIllustration,
      _PublicPage.guidelines => null,
      _PublicPage.contact => null,
      _PublicPage.privacy => null,
    };
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 720;
        final resource = page.index >= _PublicPage.help.index;
        final accent = resource ? _homeGreen : _heroForest;
        final icon = switch (page) {
          _PublicPage.contact => Icons.forum_outlined,
          _PublicPage.privacy => Icons.shield_outlined,
          _PublicPage.guidelines => Icons.map_outlined,
          _ => null,
        };
        final copy = Padding(
          padding: EdgeInsets.all(wide ? 32 : 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                resource ? 'Resources' : 'Company',
                style: const TextStyle(
                  color: _heroAccent,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Semantics(
                header: true,
                child: Text(
                  page.title,
                  style: _homeHeading.copyWith(
                    color: cream,
                    fontSize: wide ? 54 : 38,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                page.lead,
                style: const TextStyle(
                  color: _homeSage,
                  fontSize: 18,
                  height: 1.4,
                ),
              ),
              if (page == _PublicPage.help) ...[
                const SizedBox(height: 18),
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'Search help topics',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (value) =>
                      setState(() => query = value.trim().toLowerCase()),
                ),
              ],
            ],
          ),
        );
        final artwork = photo == null
            ? null
            : ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: Image.asset(
                  photo,
                  width: double.infinity,
                  height: wide ? 228 : 154,
                  fit: page == _PublicPage.about
                      ? BoxFit.cover
                      : BoxFit.contain,
                  excludeFromSemantics: true,
                ),
              );
        return Container(
          decoration: BoxDecoration(
            color: accent,
            borderRadius: BorderRadius.circular(18),
          ),
          child: wide
              ? Row(
                  children: [
                    Expanded(flex: 5, child: copy),
                    if (artwork != null)
                      Expanded(
                        flex: 4,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: artwork,
                        ),
                      )
                    else if (icon != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 44),
                        child: Icon(icon, size: 76, color: _heroAccent),
                      ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    copy,
                    if (artwork != null && page != _PublicPage.help)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                        child: artwork,
                      ),
                  ],
                ),
        );
      },
    );
  }

  Widget _card(
    (String, String) section,
    IconData icon, {
    bool highlighted = false,
    Widget? action,
  }) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: highlighted ? _homeSage : cream,
      border: Border.all(color: _homeRule),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Icon(icon, color: _homeGreen, size: 24),
        _heading(section.$1, size: 20),
        Text(section.$2, style: const TextStyle(color: muted, height: 1.45)),
        ?action,
      ],
    ),
  );

  Widget _question(String title, String body) => DecoratedBox(
    decoration: BoxDecoration(
      color: cream,
      border: Border.all(color: _homeRule),
      borderRadius: BorderRadius.circular(12),
    ),
    child: ExpansionTile(
      key: ValueKey(title),
      expansionAnimationStyle: MediaQuery.disableAnimationsOf(context)
          ? AnimationStyle.noAnimation
          : const AnimationStyle(
              duration: Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
            ),
      shape: const Border(),
      collapsedShape: const Border(),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      children: [
        Text(body, style: const TextStyle(color: muted, height: 1.45)),
      ],
    ),
  );
}

class _PublicScrollLift extends StatelessWidget {
  const _PublicScrollLift({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return SliverToBoxAdapter(child: child);
    }
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        // The remaining paint extent is the distance from this section to the
        // bottom of the viewport. Keep layout and scroll targets stationary.
        final distance = math.min(
          220.0,
          constraints.viewportMainAxisExtent * .45,
        );
        final progress = distance == 0
            ? 1.0
            : (constraints.remainingPaintExtent / distance).clamp(0.0, 1.0);
        final lift = 28 * (1 - Curves.easeOut.transform(progress));
        return SliverToBoxAdapter(
          child: Transform.translate(
            offset: Offset(0, lift),
            transformHitTests: true,
            child: RepaintBoundary(child: child),
          ),
        );
      },
    );
  }
}
