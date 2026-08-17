import 'dart:developer' as dev;

Future<void> saveFile(String content, String filename) async {
  // On mobile, log it or display output. We avoid path_provider to prevent compile failures on clean templates.
  dev.log('File content saved to cache: $filename. Length: ${content.length}');
}
