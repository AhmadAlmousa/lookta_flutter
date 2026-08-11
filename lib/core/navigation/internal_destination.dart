/// Validates destinations that may be opened inside the Lookta application.
String? validInternalDestination(String? value) {
  if (value == null || !value.startsWith('/') || value.startsWith('//')) {
    return null;
  }
  final uri = Uri.tryParse(value);
  if (uri == null || uri.hasAuthority || uri.scheme.isNotEmpty) {
    return null;
  }
  return value;
}

/// The private scheme Lookta registers with the platform.
///
/// Its whole purpose is to reach the app when nothing else can: an App Link
/// depends on `assetlinks.json` being served and verified from the public
/// origin, so the moment that origin is down or its reverse proxy is
/// misconfigured, every verified link falls back to a browser that cannot
/// help. `lookta://` has no such dependency.
const looktaScheme = 'lookta';

/// Where the AliExpress Dropshipping authorization redirect lands.
///
/// Registered with the provider as `https://<site>/auth/ali/callback`, and
/// reachable as `lookta://auth/ali/callback` when the site is not. Both carry
/// the `code` query parameter the grant exchange needs.
const aliCallbackPath = '/auth/ali/callback';

/// Turns whatever the platform handed us into an internal location.
///
/// Android delivers the intent's whole URI as the route — `data.toString()`,
/// scheme and authority included — so a verified App Link arrives as
/// `https://lookta.example/en/product/x` and the custom scheme as
/// `lookta://auth/ali/callback?code=…`. Neither is a location any router in
/// this app can match, which is why they are reduced to one here rather than
/// at each of the two places the platform speaks to.
///
/// [siteUrl] is this build's own public origin, from `AppConfig`. Only that
/// origin is unwrapped: an `https://` address belonging to anyone else is not
/// a destination inside Lookta and is refused, which is what keeps a shared
/// AliExpress link from being read as one of our own routes.
///
/// A `lookta://` URI is accepted with or without an authority, because both
/// spellings are things an operator will type: `lookta://auth/ali/callback`
/// parses the first segment as a host, and `lookta:///auth/ali/callback` as
/// part of the path. They mean the same thing here.
String? inboundDestination(String? value, {String? siteUrl}) {
  final trimmed = value?.trim();
  if (trimmed == null || trimmed.isEmpty) {
    return null;
  }
  final uri = Uri.tryParse(trimmed);
  if (uri == null) {
    return null;
  }
  if (uri.scheme.isEmpty) {
    return validInternalDestination(trimmed);
  }

  final String path;
  if (uri.scheme == looktaScheme) {
    path = uri.host.isEmpty ? uri.path : '/${uri.host}${uri.path}';
  } else if (uri.scheme == 'https' && _isSiteHost(uri.host, siteUrl)) {
    path = uri.path;
  } else {
    return null;
  }

  final normalized = path.isEmpty ? '/' : path;
  return validInternalDestination(
    uri.hasQuery
        ? Uri(path: normalized, queryParameters: uri.queryParameters).toString()
        : normalized,
  );
}

bool _isSiteHost(String host, String? siteUrl) {
  if (siteUrl == null || host.isEmpty) {
    return false;
  }
  final site = Uri.tryParse(siteUrl);
  return site != null &&
      site.host.isNotEmpty &&
      site.host.toLowerCase() == host.toLowerCase();
}
