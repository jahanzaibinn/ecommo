import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:web/web.dart' as web;

const bool supportsLogoUpload = true;

/// Longest side of the stored logo, in pixels. A 4000 px photo becomes
/// 256 px, so it fits the navbar and stays small in the database.
const int _maxLogoSide = 256;

/// Opens the browser file picker and returns a PNG `data:` URL of the
/// picked image, shrunk so its longest side is at most 256 px.
///
/// Returns null when the user cancels. Throws [FormatException] when the
/// file is not an image that Flutter can decode.
Future<String?> pickLogoDataUrl() {
  final Object element = web.document.createElement('input');
  final web.HTMLInputElement input = element as web.HTMLInputElement;
  input.type = 'file';
  input.accept = 'image/png,image/jpeg,image/webp,image/gif,image/bmp';
  final Completer<String?> completer = Completer<String?>();

  input.onchange = ((web.Event _) {
    final web.File? file = input.files?.item(0);
    if (file == null) {
      if (!completer.isCompleted) completer.complete(null);
      return;
    }
    final web.FileReader reader = web.FileReader();
    reader.onload = ((web.Event _) {
      () async {
        try {
          final Object? raw = reader.result.dartify();
          final String dataUrl = raw is String ? raw : '';
          final String base64Part = dataUrl.contains(',')
              ? dataUrl.substring(dataUrl.indexOf(',') + 1)
              : '';
          final Uint8List bytes = base64Decode(base64Part);
          final String? resized = await _shrinkToPng(bytes);
          if (!completer.isCompleted) completer.complete(resized);
        } on FormatException catch (error) {
          if (!completer.isCompleted) completer.completeError(error);
        } catch (_) {
          if (!completer.isCompleted) {
            completer.completeError(
              const FormatException('Unsupported image file.'),
            );
          }
        }
      }();
    }).toJS;
    reader.onerror = ((web.Event _) {
      if (!completer.isCompleted) {
        completer.completeError(const FormatException('Could not read file.'));
      }
    }).toJS;
    reader.readAsDataURL(file);
  }).toJS;

  input.click();
  return completer.future;
}

/// Decodes [bytes] and scales the image down so the longest side is
/// [_maxLogoSide] px. Returns a PNG data URL.
Future<String?> _shrinkToPng(Uint8List bytes) async {
  final ui.ImmutableBuffer buffer = await ui.ImmutableBuffer.fromUint8List(
    bytes,
  );
  final ui.ImageDescriptor descriptor = await ui.ImageDescriptor.encoded(
    buffer,
  );
  final int width = descriptor.width;
  final int height = descriptor.height;
  if (width <= 0 || height <= 0) {
    throw const FormatException('Image has no size.');
  }
  final double scale = math.min(1.0, _maxLogoSide / math.max(width, height));
  final int targetWidth = math.max(1, (width * scale).round());
  final int targetHeight = math.max(1, (height * scale).round());

  final ui.Codec codec = await descriptor.instantiateCodec(
    targetWidth: targetWidth,
    targetHeight: targetHeight,
  );
  final ui.FrameInfo frame = await codec.getNextFrame();
  final ui.Image source = frame.image;
  final ui.PictureRecorder recorder = ui.PictureRecorder();
  final ui.Canvas canvas = ui.Canvas(recorder);
  canvas.drawImageRect(
    source,
    ui.Rect.fromLTWH(0, 0, source.width.toDouble(), source.height.toDouble()),
    ui.Rect.fromLTWH(0, 0, targetWidth.toDouble(), targetHeight.toDouble()),
    ui.Paint()..filterQuality = ui.FilterQuality.medium,
  );
  final ui.Picture picture = recorder.endRecording();
  final ui.Image output = await picture.toImage(targetWidth, targetHeight);
  final ByteData? png = await output.toByteData(format: ui.ImageByteFormat.png);
  source.dispose();
  output.dispose();
  if (png == null) {
    throw const FormatException('Could not encode the image.');
  }
  final String base64 = base64Encode(png.buffer.asUint8List());
  return 'data:image/png;base64,$base64';
}
