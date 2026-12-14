part of 'main.dart';

const _recordIllustration = 'assets/properties/record-review.jpg';

class _HomeIllustration extends StatelessWidget {
  const _HomeIllustration(this.stage, {required this.height});

  final _WalkthroughStage stage;
  final double height;

  @override
  Widget build(BuildContext context) {
    final name = switch (stage) {
      _WalkthroughStage.records => 'records',
      _WalkthroughStage.preflight => 'preflight',
      _WalkthroughStage.concierge => 'pickup',
    };
    return SizedBox(
      height: height,
      child: RepaintBoundary(
        child: Stack(
          fit: StackFit.expand,
          children: [
            for (final asset in [name, '$name-detail'])
              SvgPicture.asset(
                'assets/illustrations/$asset.svg',
                excludeFromSemantics: true,
              ),
          ],
        ),
      ),
    );
  }
}
