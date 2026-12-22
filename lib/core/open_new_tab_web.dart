import 'dart:js_interop';

@JS('window.open')
external JSAny? _windowOpen(String url, String target);

/// Opens [url] in a new browser tab.
bool openInNewTab(String url) {
  _windowOpen(url, '_blank');
  return true;
}
