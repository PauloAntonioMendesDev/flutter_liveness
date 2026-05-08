import 'dart:typed_data';

import 'package:camera/camera.dart';

Uint8List convertYUV420ToNV21(CameraImage image) {
  final width = image.width;
  final height = image.height;

  final yPlane = image.planes[0];
  final uPlane = image.planes[1];
  final vPlane = image.planes[2];

  final nv21 = Uint8List((width * height * 3) ~/ 2);

  int index = 0;

  // Copy Y plane, skipping padding
  final yRowStride = yPlane.bytesPerRow;
  for (int y = 0; y < height; y++) {
    for (int x = 0; x < width; x++) {
      nv21[index++] = yPlane.bytes[y * yRowStride + x];
    }
  }

  // Interleave V and U planes, skipping padding
  final uvRowStride = uPlane.bytesPerRow;
  final uvHeight = height ~/ 2;
  final uvWidth = width ~/ 2;
  for (int y = 0; y < uvHeight; y++) {
    for (int x = 0; x < uvWidth; x++) {
      nv21[index++] = vPlane.bytes[y * uvRowStride + x];
      nv21[index++] = uPlane.bytes[y * uvRowStride + x];
    }
  }

  return nv21;
}
