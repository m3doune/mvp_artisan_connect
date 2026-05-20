import 'dart:math';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

import 'constants.dart';

/// Result of image compression with metadata.
class ImageCompressionResult {
  final Uint8List compressedBytes;
  final int originalSize;
  final int compressedSize;
  final int width;
  final int height;

  const ImageCompressionResult({
    required this.compressedBytes,
    required this.originalSize,
    required this.compressedSize,
    required this.width,
    required this.height,
  });

  /// Compression ratio as a percentage (lower = better compression).
  double get compressionRatio =>
      originalSize > 0 ? (compressedSize / originalSize) * 100 : 0;
}

/// Compresses an image to JPEG with specified dimensions and quality.
///
/// Uses D-04 decision: max 800px, quality 80%.
/// Maintains aspect ratio while capping at maxWidth/maxHeight.
Future<ImageCompressionResult> compressImage({
  required Uint8List imageBytes,
  int maxWidth = KycConstants.maxImageWidth,
  int maxHeight = KycConstants.maxImageHeight,
  int quality = KycConstants.jpegQuality,
}) async {
  final originalSize = imageBytes.length;

  // Decode the source image.
  final decoded = img.decodeImage(imageBytes);
  if (decoded == null) {
    throw ArgumentError('Unable to decode image bytes');
  }

  final originalWidth = decoded.width;
  final originalHeight = decoded.height;

  // Calculate scale factor maintaining aspect ratio, capped at 1.0.
  final scaleWidth = maxWidth / originalWidth;
  final scaleHeight = maxHeight / originalHeight;
  final scale = min(1.0, min(scaleWidth, scaleHeight));

  final newWidth = (originalWidth * scale).round();
  final newHeight = (originalHeight * scale).round();

  // Resize and encode as JPEG.
  final resized = img.copyResize(decoded, width: newWidth, height: newHeight);
  final compressedBytes = img.encodeJpg(resized, quality: quality);

  return ImageCompressionResult(
    compressedBytes: Uint8List.fromList(compressedBytes),
    originalSize: originalSize,
    compressedSize: compressedBytes.length,
    width: newWidth,
    height: newHeight,
  );
}

/// Picks an image from camera or gallery and compresses it in one step.
Future<ImageCompressionResult> pickAndCompressImage({
  required ImageSource source,
}) async {
  final picker = ImagePicker();
  final pickedFile = await picker.pickImage(
    source: source,
    imageQuality: 90, // Let image_picker do a light compression first.
  );

  if (pickedFile == null) {
    throw StateError('No image selected');
  }

  final bytes = await pickedFile.readAsBytes();
  return compressImage(imageBytes: bytes);
}
