part of 'main.dart';

class _GoogleSignIn extends StatefulWidget {
  const _GoogleSignIn({required this.api, required this.options});

  final CivicApi api;
  final Json options;

  @override
  State<_GoogleSignIn> createState() => _GoogleSignInState();
}

class _GoogleSignInState extends State<_GoogleSignIn> {
  late final Future<firebase_auth.FirebaseAuth> auth = _initialize();
  bool busy = false;
  String? error;

  Future<firebase_auth.FirebaseAuth> _initialize() async {
    final options = widget.options;
    final apps = firebase_core.Firebase.apps;
    final app = apps.isEmpty
        ? await firebase_core.Firebase.initializeApp(
            options: firebase_core.FirebaseOptions(
              apiKey: options['apiKey'] as String,
              appId: options['appId'] as String,
              authDomain: options['authDomain'] as String,
              projectId: options['projectId'] as String,
              messagingSenderId: (options['appId'] as String).split(':')[1],
            ),
          )
        : firebase_core.Firebase.app();
    final instance = firebase_auth.FirebaseAuth.instanceFor(app: app);
    await instance.setPersistence(firebase_auth.Persistence.NONE);
    return instance;
  }

  Future<void> signIn(firebase_auth.FirebaseAuth instance) async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final credential = await instance.signInWithPopup(
        firebase_auth.GoogleAuthProvider(),
      );
      final token = await credential.user?.getIdToken();
      if (!mounted) return;
      if (token == null) {
        throw StateError('Google sign-in did not return a token.');
      }
      await widget.api.call(
        'session/google',
        method: 'POST',
        body: {'id_token': token},
      );
      if (mounted) Navigator.of(context).pop('user');
    } on firebase_auth.FirebaseAuthException catch (failure) {
      if (mounted) {
        setState(() {
          error = switch (failure.code) {
            'popup-blocked' => 'Allow pop-ups for this site and try again.',
            'unauthorized-domain' =>
              'This address is not enabled for Google sign-in.',
            'operation-not-allowed' =>
              'Google sign-in is not enabled in Firebase.',
            'popup-closed-by-user' => 'The sign-in window was closed.',
            _ => 'Google sign-in was unavailable. Try again.',
          };
        });
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => error = 'Could not start your workspace session. Try again.',
        );
      }
    } finally {
      try {
        // The API session cookie owns the workspace after the exchange.
        await instance.signOut();
      } catch (_) {
        // Firebase auth persistence is disabled for this temporary session.
      }
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: auth,
    builder: (context, snapshot) => AlertDialog(
      title: const Text('Sign in to CivicOS'),
      content: Text(
        error ??
            (snapshot.hasError
                ? 'Firebase sign-in is unavailable.'
                : 'Use Google to open your own fictional demo workspace.'),
      ),
      actions: [
        TextButton(
          onPressed: busy ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: busy || !snapshot.hasData
              ? null
              : () => signIn(snapshot.requireData),
          child: Text(busy ? 'Signing in…' : 'Continue with Google'),
        ),
      ],
    ),
  );
}
