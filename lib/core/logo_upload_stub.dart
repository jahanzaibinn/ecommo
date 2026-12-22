// Fallback for non-web platforms: no file picker.

const bool supportsLogoUpload = false;

Future<String?> pickLogoDataUrl() async => null;
