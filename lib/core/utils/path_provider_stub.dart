class Directory {
  final String path = '';
}

Future<Directory> getApplicationDocumentsDirectory() async {
  throw UnsupportedError('path_provider is not supported on web');
}
