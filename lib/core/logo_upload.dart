// Lets the admin pick a logo image from the computer (web only).
//
// `supportsLogoUpload` is false on other platforms. `pickLogoDataUrl`
// returns a PNG data URL of the picked image, already shrunk to fit the
// navbar, or null when the user cancels the file dialog.
export 'logo_upload_stub.dart'
    if (dart.library.js_interop) 'logo_upload_web.dart';
