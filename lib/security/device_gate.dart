import 'dart:async';

import 'package:local_auth/local_auth.dart';
import 'package:material_ui/material_ui.dart';

Future<bool> unlockDevice() => LocalAuthentication().authenticate(
  localizedReason: 'Unlock Milky Way with your fingerprint or phone lock',
  biometricOnly: false,
  persistAcrossBackgrounding: true,
);

/// The shield sits above the entire navigator, including sheets and dialogs.
/// Keep the protected tree alive across interruptions to preserve an order.
class DeviceGate extends StatefulWidget {
  const DeviceGate({
    super.key,
    required this.child,
    required this.initialize,
    this.authenticate = unlockDevice,
  });
  final Widget child;
  final Future<void> Function() initialize;
  final Future<bool> Function() authenticate;

  @override
  State<DeviceGate> createState() => _DeviceGateState();
}

class _DeviceGateState extends State<DeviceGate> with WidgetsBindingObserver {
  bool _unlocked = false, _initialized = false, _busy = false;
  bool _inBackground = false;
  int _session = 0;
  String? _message;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_inBackground) unawaited(_request());
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      if (!_inBackground) {
        _inBackground = true;
        _session++;
        FocusManager.instance.primaryFocus?.unfocus();
        setState(() => _unlocked = false);
      }
    } else if (state == AppLifecycleState.resumed) {
      final wasAway = _inBackground;
      _inBackground = false;
      if (wasAway && !_busy) {
        unawaited(_request());
      }
    }
  }

  Future<void> _request() async {
    if (_busy || _unlocked || _inBackground) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    var initializing = false;
    try {
      final granted = await widget.authenticate();
      if (!mounted || _inBackground) return;
      if (!granted) {
        _message = 'Your shop is locked. Try again when you’re ready.';
        return;
      }
      // Some platforms briefly leave the activity for device credentials.
      // Never expose content while the app is in the background.
      final session = _session;
      if (!_initialized) {
        initializing = true;
        await widget.initialize();
        if (!mounted) return;
        _initialized = true;
      }
      if (session != _session) return;
      _unlocked = true;
    } on LocalAuthException catch (e) {
      _message = switch (e.code) {
        LocalAuthExceptionCode.noCredentialsSet => 'Set a screen lock in your phone settings, then return to unlock your shop.',
        LocalAuthExceptionCode.temporaryLockout ||
        LocalAuthExceptionCode.biometricLockout => 'Biometrics are locked. Unlock your phone with its passcode, then try again.',
        LocalAuthExceptionCode.userCanceled ||
        LocalAuthExceptionCode.systemCanceled =>
          'Your shop is locked. Try again when you’re ready.',
        _ => 'Phone authentication is unavailable. Check your screen lock and try again.',
      };
    } catch (e, stack) {
      // Device log only: without it a locked-out shop cannot be diagnosed.
      debugPrint('Milky Way unlock failed: $e\n$stack');
      _message = initializing
          ? 'Could not open your shop. Check device storage and try again.'
          : 'Could not verify your phone lock. Please try again.';
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Stack(
    textDirection: TextDirection.ltr,
    fit: StackFit.expand,
    children: [
      Offstage(
        offstage: !_unlocked,
        child: ExcludeFocus(
          excluding: !_unlocked,
          child: TickerMode(
            enabled: _unlocked,
            child: _initialized ? widget.child : const SizedBox.shrink(),
          ),
        ),
      ),
      if (!_unlocked)
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            fontFamily: 'Manrope',
            colorSchemeSeed: const Color(0xff163d32),
            scaffoldBackgroundColor: const Color(0xfff8f9f5),
          ),
          darkTheme: ThemeData(
            fontFamily: 'Manrope',
            brightness: Brightness.dark,
            colorSchemeSeed: const Color(0xff163d32),
          ),
          home: Scaffold(
            body: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.fingerprint_rounded, size: 66),
                      const SizedBox(height: 20),
                      const Text(
                        'Milky Way',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          _message ?? 'Use your phone lock to open your shop.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 28),
                      FilledButton.icon(
                        onPressed: _busy ? null : _request,
                        icon: const Icon(Icons.lock_outline),
                        label: Text(_busy ? 'Unlocking…' : 'Unlock Milky Way'),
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
