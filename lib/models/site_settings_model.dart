import 'json_helpers.dart';

/// Brand settings for the storefront: site name and logo.
///
/// Stored as one row (`id = 'default'`) in the `site_settings` table. The
/// storefront listens to it live, so a change in the admin panel updates
/// every open page at once.
class SiteSettingsModel {
  const SiteSettingsModel({
    this.id = defaultId,
    this.siteName = defaultSiteName,
    this.logoUrl = '',
  });

  /// Fixed row id for the single settings row.
  static const String defaultId = 'default';

  /// Brand name before the admin changes it.
  static const String defaultSiteName = 'Resha';

  final String id;
  final String siteName;

  /// Image URL, bundled asset path, or `data:` URL from an upload.
  /// Empty means "use the default letter badge".
  final String logoUrl;

  factory SiteSettingsModel.fromJson(Map<String, dynamic> json) {
    return SiteSettingsModel(
      id: readString(json['id'], fallback: defaultId),
      siteName: readString(json['site_name'], fallback: defaultSiteName),
      logoUrl: readString(json['logo_url']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'site_name': siteName,
      'logo_url': logoUrl,
    };
  }

  SiteSettingsModel copyWith({String? siteName, String? logoUrl}) {
    return SiteSettingsModel(
      id: id,
      siteName: siteName ?? this.siteName,
      logoUrl: logoUrl ?? this.logoUrl,
    );
  }
}
