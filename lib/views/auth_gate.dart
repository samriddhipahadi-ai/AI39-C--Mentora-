import 'package:flutter/material.dart';

import '../models/user_profile.dart';
import '../services/profile_store.dart';
import '../services/session_service.dart';
import '../theme/app_colors.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({
    super.key,
    required this.signedOut,
    required this.signedIn,
    this.restoreSession = SessionService.restore,
  });

  final Widget signedOut;
  final Widget signedIn;
  final Future<UserProfile?> Function() restoreSession;

  static bool _checked = false;

  @visibleForTesting
  static void reset() => _checked = false;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

enum _Gate { checking, signedIn, signedOut }

class _AuthGateState extends State<AuthGate> {
  late _Gate _state =
      AuthGate._checked ? _Gate.signedOut : _Gate.checking;

  @override
  void initState() {
    super.initState();

    if (_state == _Gate.checking) {
      _restore();
    }
  }

  Future<void> _restore() async {
    UserProfile? profile;

    try {
      profile = await widget.restoreSession();
    } catch (_) {
      profile = null;
    }

    AuthGate._checked = true;

    if (!mounted) return;

    if (profile != null) {
      ProfileStore.instance.signIn(profile);
    }

    setState(() {
      _state = profile == null ? _Gate.signedOut : _Gate.signedIn;
    });
  }

  @override
  Widget build(BuildContext context) {
    switch (_state) {
      case _Gate.checking:
        return const Scaffold(
          backgroundColor: AppColors.pale,
          body: Center(
            child: CircularProgressIndicator(
              color: AppColors.navy,
            ),
          ),
        );

      case _Gate.signedIn:
        return widget.signedIn;

      case _Gate.signedOut:
        return widget.signedOut;
    }
  }
}
