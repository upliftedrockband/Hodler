import 'dart:html' as html;
import 'dart:typed_data';

void downloadFile(Uint8List bytes, String fileName) {
  final blob = html.Blob(<dynamic>[bytes]);
  final url = html.Url.createObjectUrl(blob);
  final anchor = html.AnchorElement()
    ..href = url
    ..download = fileName
    ..style.display = 'none';
  html.document.body!.append(anchor);
  anchor.click();
  anchor.remove();
  html.Url.revokeObjectUrl(url);
}
