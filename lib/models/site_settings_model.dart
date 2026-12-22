import 'json_helpers.dart';

/// Brand settings for the storefront: site name, slogan and logo.
///
/// Stored as one row (`id = 'default'`) in the `site_settings` table. The
/// storefront listens to it live, so a change in the admin panel updates
/// every open page at once.
class SiteSettingsModel {
  const SiteSettingsModel({
    this.id = defaultId,
    this.siteName = defaultSiteName,
    this.slogan = defaultSlogan,
    this.logoUrl = '',
  });

  /// Fixed row id for the single settings row.
  static const String defaultId = 'default';

  /// Brand name before the admin changes it.
  static const String defaultSiteName = 'Resha';

  /// Slogan shown under the site name in the navbar and footer.
  static const String defaultSlogan = "Made from what's left behind";

  final String id;
  final String siteName;
  final String slogan;

  /// Image URL, bundled asset path, or `data:` URL from an upload.
  /// Empty means "use the default letter badge".
  final String logoUrl;

  factory SiteSettingsModel.fromJson(Map<String, dynamic> json) {
    return SiteSettingsModel(
      id: readString(json['id'], fallback: defaultId),
      siteName: readString(json['site_name'], fallback: defaultSiteName),
      slogan: readString(json['slogan'], fallback: defaultSlogan),
      logoUrl: readString(json['logo_url']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'site_name': siteName,
      'slogan': slogan,
      'logo_url': logoUrl,
    };
  }

  SiteSettingsModel copyWith({
    String? siteName,
    String? slogan,
    String? logoUrl,
  }) {
    return SiteSettingsModel(
      id: id,
      siteName: siteName ?? this.siteName,
      slogan: slogan ?? this.slogan,
      logoUrl: logoUrl ?? this.logoUrl,
    );
  }
}
