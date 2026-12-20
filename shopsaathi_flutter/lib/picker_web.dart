import 'dart:typed_data';
// ignore: deprecated_member_use
import 'dart:html' as html;

Future<String> jpeg(Uint8List bytes) async {
  final url = html.Url.createObjectUrlFromBlob(html.Blob([bytes]));
  try {
    final img = html.ImageElement();
    final done = img.onLoad.first;
    img.src = url;
    await done.timeout(Duration(seconds: 10));
    final size = img.naturalWidth > img.naturalHeight
        ? img.naturalWidth
        : img.naturalHeight;
    final scale = size > 1500 ? 1500 / size : 1.0;
    final w = (img.naturalWidth * scale).round(),
        h = (img.naturalHeight * scale).round();
    final canvas = html.CanvasElement(width: w, height: h);
    canvas.context2D.drawImageScaled(img, 0, 0, w, h);
    for (final quality in [0.91, 0.78, 0.62, 0.45]) {
      final photo = canvas.toDataUrl('image/jpeg', quality);
      if (photo.length < 480000) return photo;
    }
    throw FormatException('Crop to just the paper and try again.');
  } finally {
    html.Url.revokeObjectUrl(url);
  }
}

Future<Uint8List?> pick(bool camera) async {
  final input = html.FileUploadInputElement()
    ..accept = 'image/png,image/jpeg,image/webp';
  if (camera) input.setAttribute('capture', 'environment');
  final change = input.onChange.first;
  input.click();
  await change;
  final files = input.files;
  if (files == null || files.isEmpty) return null;
  if (files.first.size > 12582912) throw Exception('Too large');
  final reader = html.FileReader();
  final done = reader.onLoadEnd.first;
  reader.readAsArrayBuffer(files.first);
  await done;
  return reader.result as Uint8List;
}

void email(String subject, String body) {
  html.window.location.href =
      'mailto:?subject=${Uri.encodeComponent(subject)}&body=${Uri.encodeComponent(body)}';
}
