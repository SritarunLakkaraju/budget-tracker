/// OAuth client IDs used to configure `google_sign_in`. These are public
/// identifiers embedded in every Google Sign-In app (not secrets like an
/// API key) — safe to commit.
///
/// Both values already exist in this project's Firebase config and were
/// read directly from there rather than invented:
///  - [iosClientId] is `CLIENT_ID` in `ios/Runner/GoogleService-Info.plist`.
///  - [serverClientId] is the `client_type: 3` (web) OAuth client in
///    `android/app/google-services.json` — Android needs this to obtain
///    an ID token Firebase will actually accept.
class AuthConstants {
  AuthConstants._();

  static const String iosClientId =
      '1181605814-h0dema8at9fej2a2d7f4g73b829fb05d.apps.googleusercontent.com';

  static const String serverClientId =
      '1181605814-eer1uve1njr87c2mmi807f1kg25iis8f.apps.googleusercontent.com';
}
