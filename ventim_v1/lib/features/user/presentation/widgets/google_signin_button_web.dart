@JS()
library google_identity;

import 'dart:html' as html;
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:js/js.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:ventim_v1/features/user/data/services/user_firestore_service.dart';

@JS('google.accounts.id.initialize')
external void gsiInit(GSIConfig config);

@JS('google.accounts.id.renderButton')
external void gsiRenderButton(html.Element parent, GSIButtonConfig config);

@JS()
@anonymous
class GSIConfig {
  external String get client_id;
  external Function(GSIResponse) get callback;

  external factory GSIConfig({
    required String client_id,
    required Function(GSIResponse) callback,
  });
}

@JS()
@anonymous
class GSIResponse {
  external String get credential;
}

@JS()
@anonymous
class GSIButtonConfig {
  external String get theme;
  external String get size;

  external factory GSIButtonConfig({String theme, String size});
}

class GoogleSignInButtonWeb extends StatelessWidget {
  final VoidCallback onSuccess;

  const GoogleSignInButtonWeb({super.key, required this.onSuccess});

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) return const SizedBox.shrink();

    // 🔁 Register HTML View
    const viewType = 'google-signin-button';
    // ignore: undefined_prefixed_name
    ui.platformViewRegistry.registerViewFactory(
      viewType,
      (int viewId) {
        final div = html.DivElement();

        gsiInit(
          GSIConfig(
            client_id: html.document
                    .querySelector('meta[name="google-signin-client_id"]')
                    ?.getAttribute('content') ??
                '',
            callback: allowInterop((GSIResponse response) async {
              final credential = GoogleAuthProvider.credential(
                idToken: response.credential,
              );
              final userCredential =
                  await FirebaseAuth.instance.signInWithCredential(credential);

              // 🔥 Firestore-Profil anlegen
              final user = userCredential.user;
              if (user != null) {
                final service = UserFirestoreService();
                final exists = await service.userExists(user.uid);
                if (!exists) {
                  await service.createUserProfile(
                    name: user.displayName ?? 'Unbekannt',
                    age: 0,
                    description: '',
                  );
                }
              }

              onSuccess();
            }),
          ),
        );

        gsiRenderButton(
          div,
          GSIButtonConfig(theme: 'outline', size: 'large'),
        );

        return div;
      },
    );

    return const SizedBox(
      height: 50,
      child: HtmlElementView(viewType: viewType),
    );
  }
}
