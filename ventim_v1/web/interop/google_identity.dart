@JS('google.accounts.id')
library google_identity;

import 'package:js/js.dart';

@JS()
external void initialize(GoogleInitializeConfig config);

@JS()
external void renderButton(dynamic parent, GoogleButtonConfig config);

@JS()
@anonymous
class GoogleInitializeConfig {
  external String get client_id;
  external Function get callback;

  external factory GoogleInitializeConfig({
    String client_id,
    Function callback,
  });
}

@JS()
@anonymous
class GoogleButtonConfig {
  external String get theme;
  external String get size;

  external factory GoogleButtonConfig({
    String theme,
    String size,
  });
}
