import 'package:web/web.dart' as web;

/// Changes the text shown in the browser tab.
void setPageTitle(String title) {
  web.document.title = title;
}
