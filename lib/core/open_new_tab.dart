// Opens a URL in a new browser tab when the app runs on the web.
//
// On other platforms this is a no-op that returns `false`, so callers can
// fall back to normal in-app navigation.
export 'open_new_tab_stub.dart'
    if (dart.library.js_interop) 'open_new_tab_web.dart';
