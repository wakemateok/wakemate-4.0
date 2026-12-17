import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:google_sign_in_web/web_only.dart' as web;
import 'package:my_app/utils/auth_text.dart';

class GoogleSignInButton extends StatefulWidget {
  const GoogleSignInButton({
    super.key,
    required this.clientId,
    required this.onPressed,
    this.linking = false,
    this.busy = false,
  });

  final String clientId;
  final ValueChanged<String?>? onPressed;
  final bool linking;
  final bool busy;

  @override
  State<GoogleSignInButton> createState() => _GoogleSignInButtonState();
}

class _GoogleSignInButtonState extends State<GoogleSignInButton> {
  // The web plugin allows one initialization per browser page, including after logout.
  static Future<void>? _initialization;
  static String? _clientId;
  StreamSubscription<GoogleSignInAuthenticationEvent>? _events;
  late final Future<void> _ready;

  @override
  void initState() {
    super.initState();
    _ready = _prepare();
  }

  Future<void> _prepare() async {
    final google = GoogleSignIn.instance;
    _clientId ??= widget.clientId;
    if (_clientId != widget.clientId) {
      throw StateError('google_configuration_changed');
    }
    _initialization ??= google.initialize(clientId: widget.clientId);
    await _initialization!.timeout(const Duration(seconds: 12));
    if (!mounted) return;
    _events = google.authenticationEvents.listen(
      (event) {
        if (!_active || event is! GoogleSignInAuthenticationEventSignIn) return;
        final token = event.user.authentication.idToken;
        if (token == null || token.isEmpty) {
          _showError('invalid_google_token');
          return;
        }
        widget.onPressed!(token);
      },
      onError: (Object error) {
        if (!_active) return;
        if (error is GoogleSignInException &&
            error.code == GoogleSignInExceptionCode.canceled) {
          return;
        }
        _showError('google_temporarily_unavailable');
      },
    );
  }

  bool get _active =>
      mounted &&
      !widget.busy &&
      widget.onPressed != null &&
      ModalRoute.isCurrentOf(context) == true;

  void _showError(String key) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          authText(key, Localizations.localeOf(context).languageCode),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _events?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    return FutureBuilder<void>(
      future: _ready,
      builder: (context, snapshot) {
        if (snapshot.hasError || _clientId != widget.clientId) {
          return Text(
            authText(
              _clientId != widget.clientId
                  ? 'google_configuration_changed'
                  : 'google_temporarily_unavailable',
              locale.languageCode,
            ),
            textAlign: TextAlign.center,
          );
        }
        if (snapshot.connectionState != ConnectionState.done ||
            widget.busy ||
            widget.onPressed == null) {
          return const SizedBox(
            height: 48,
            child: Center(
              child: SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }
        return LayoutBuilder(
          builder: (context, constraints) {
            final width =
                constraints.maxWidth.clamp(1.0, 400.0).floorToDouble();
            return Center(
              child: SizedBox(
                height: 48,
                width: width,
                child: web.renderButton(
                  configuration: web.GSIButtonConfiguration(
                    type:
                        width < 200
                            ? web.GSIButtonType.icon
                            : web.GSIButtonType.standard,
                    size: web.GSIButtonSize.large,
                    text:
                        widget.linking
                            ? web.GSIButtonText.continueWith
                            : web.GSIButtonText.signinWith,
                    minimumWidth: width >= 200 ? width : null,
                    locale: locale.toLanguageTag(),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
