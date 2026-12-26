import 'dart:convert';
import 'dart:io';

Future<String?> fetchHolidayJson(String url) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
  try {
    final req = await client.getUrl(Uri.parse(url));
    req.headers.set(HttpHeaders.acceptHeader, 'application/json');
    final res = await req.close().timeout(const Duration(seconds: 10));
    if (res.statusCode != 200) return null;
    return await res.transform(utf8.decoder).join().timeout(const Duration(seconds: 10));
  } finally {
    client.close(force: true);
  }
}
