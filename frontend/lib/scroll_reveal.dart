part of 'main.dart';

/// Runs once when a section enters its own Flutter scroll viewport.
class _ScrollReveal extends StatefulWidget {
  const _ScrollReveal({super.key, this.child, this.buildContent})
    : assert((child == null) != (buildContent == null));

  final Widget? child;
  final Widget Function(double progress)? buildContent;

  @override
  State<_ScrollReveal> createState() => _ScrollRevealState();
}

class _ScrollRevealState extends State<_ScrollReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController animation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );
  ScrollPosition? position;
  bool scheduled = false;
  bool started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = Scrollable.maybeOf(context)?.position;
    if (!identical(position, next)) {
      position?.removeListener(scheduleCheck);
      position = next;
      if (!started) position?.addListener(scheduleCheck);
    }
    if (MediaQuery.disableAnimationsOf(context) || next == null) {
      reveal(immediate: true);
    } else {
      scheduleCheck();
    }
  }

  void scheduleCheck() {
    if (scheduled || started) return;
    scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      scheduled = false;
      final scroll = position;
      if (!mounted ||
          started ||
          scroll == null ||
          !scroll.hasContentDimensions) {
        return;
      }
      final render = context.findRenderObject();
      if (render == null || !render.attached) return;
      final viewport = RenderAbstractViewport.maybeOf(render);
      if (viewport == null) {
        reveal(immediate: true);
        return;
      }
      final top = viewport.getOffsetToReveal(render, 0).offset;
      final bottom =
          viewport.getOffsetToReveal(render, 1).offset +
          scroll.viewportDimension;
      if (top <= scroll.pixels + scroll.viewportDimension * .88 &&
          bottom > scroll.pixels) {
        reveal();
      }
    });
  }

  void reveal({bool immediate = false}) {
    if (started && !immediate) return;
    started = true;
    position?.removeListener(scheduleCheck);
    if (immediate) {
      animation.value = 1;
    } else {
      animation.forward();
    }
  }

  @override
  void dispose() {
    position?.removeListener(scheduleCheck);
    animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    onFocusChange: (focused) {
      if (focused) reveal(immediate: true);
    },
    child: AnimatedBuilder(
      animation: animation,
      child: widget.child,
      builder: (context, child) {
        final progress = Curves.easeOutCubic.transform(animation.value);
        return Opacity(
          opacity: .12 + .88 * progress,
          alwaysIncludeSemantics: true,
          child: Transform.translate(
            offset: Offset(0, 32 * (1 - progress)),
            transformHitTests: false,
            child: child ?? widget.buildContent!(progress),
          ),
        );
      },
    ),
  );
}
