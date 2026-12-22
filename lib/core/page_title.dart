// Updates the browser tab title (web only). No-op on other platforms.
export 'page_title_stub.dart'
    if (dart.library.js_interop) 'page_title_web.dart';
