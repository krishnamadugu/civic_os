part of 'main.dart';

void _showToast(
  BuildContext context,
  String message, {
  String? title,
  bool error = false,
}) {
  context.findAncestorStateOfType<_ToastHostState>()?.show(
    message,
    title,
    error,
  );
}

class _ToastHost extends StatefulWidget {
  const _ToastHost({required this.child});

  final Widget child;

  @override
  State<_ToastHost> createState() => _ToastHostState();
}

class _ToastHostState extends State<_ToastHost> {
  String? message;
  String? heading;
  bool error = false;
  Timer? timer;

  void show(String text, String? title, bool isError) {
    timer?.cancel();
    setState(() {
      message = text;
      heading = title;
      error = isError;
    });
    if (!MediaQuery.accessibleNavigationOf(context)) {
      timer = Timer(const Duration(seconds: 7), dismiss);
    }
  }

  void dismiss() {
    timer?.cancel();
    setState(() => message = null);
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = message;
    final title = heading;
    final tone = error ? rust : accentGreen;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        Positioned(
          top: MediaQuery.paddingOf(context).top + 72,
          right: 16,
          width: math.min(420, MediaQuery.sizeOf(context).width - 32),
          child: AnimatedSwitcher(
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 240),
            transitionBuilder: (child, animation) => SlideTransition(
              position: Tween(begin: const Offset(1.08, 0), end: Offset.zero)
                  .animate(
                    animation.drive(CurveTween(curve: Curves.easeOutCubic)),
                  ),
              child: FadeTransition(opacity: animation, child: child),
            ),
            child: text == null
                ? const SizedBox.shrink()
                : Semantics(
                    key: ValueKey((title, text, error)),
                    liveRegion: true,
                    container: true,
                    child: Material(
                      color: tone,
                      elevation: 16,
                      shadowColor: ink.withValues(alpha: 0.52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 19,
                              backgroundColor: error
                                  ? const Color(0xffffe5df)
                                  : sageTint,
                              child: Icon(
                                error
                                    ? Icons.error_outline
                                    : Icons.check_rounded,
                                color: tone,
                                size: 23,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (title != null) ...[
                                    Text(
                                      title,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 17,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                  ],
                                  Text(
                                    text,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Semantics(
                              container: true,
                              label: 'Dismiss notification',
                              child: IconButton(
                                key: const ValueKey('dismiss-toast'),
                                onPressed: dismiss,
                                color: Colors.white,
                                icon: const Icon(Icons.close, size: 18),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}
