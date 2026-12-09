import 'dart:convert';

import 'package:http/http.dart' as http;

import '../format.dart';

/// GitHub par naya release aaya hai ya nahi — ye uski jaankari.
class AppUpdate {
  final String version;
  final String downloadUrl;

  const AppUpdate({required this.version, required this.downloadUrl});
}

/// App ke andar update checker (Safar jaisa hi system).
/// GitHub ki public latest-release API se naya version dhoondhta hai.
/// Internet na ho ya koi error ho to null wapas aata hai (chupchaap).
class UpdateService {
  static const _latestReleaseUrl =
      'https://api.github.com/repos/puchkamandal1-ship-it/khata/releases/latest';

  static Future<AppUpdate?> checkForUpdate(String currentVersion) async {
    try {
      final response = await http
          .get(
            Uri.parse(_latestReleaseUrl),
            headers: {
              'Accept': 'application/vnd.github+json',
              'User-Agent': 'HisabKhataApp',
            },
          )
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) return null;
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) return null;
      final tag = '${decoded['tag_name'] ?? ''}'.trim();
      if (tag.isEmpty || compareVersions(tag, currentVersion) <= 0) {
        return null;
      }
      final version = tag.startsWith('v') ? tag.substring(1) : tag;
      String? arm64Url;
      String? anyApkUrl;
      final assets = decoded['assets'];
      if (assets is List) {
        for (final asset in assets) {
          if (asset is! Map) continue;
          final name = '${asset['name'] ?? ''}';
          final url = '${asset['browser_download_url'] ?? ''}';
          if (url.isEmpty || !name.endsWith('.apk')) continue;
          anyApkUrl ??= url;
          if (name.contains('arm64')) arm64Url = url;
        }
      }
      final downloadUrl =
          arm64Url ?? anyApkUrl ?? '${decoded['html_url'] ?? ''}';
      if (downloadUrl.isEmpty) return null;
      return AppUpdate(version: version, downloadUrl: downloadUrl);
    } catch (_) {
      return null;
    }
  }
}
