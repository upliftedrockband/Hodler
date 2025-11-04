// Stub for path_provider on web platform
// Web doesn't need path_provider functionality

class Directory {
  final String path = '';
}

Future<Directory> getApplicationDocumentsDirectory() async {
  throw UnsupportedError('path_provider is not supported on web');
}
