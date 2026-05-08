import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

class FaceDetectorService {
  final detector = FaceDetector(
    options: FaceDetectorOptions(
      enableContours: true,
      enableClassification: true,
      enableTracking: true,
    ),
  );

  Future<List<Face>> detectFaces(InputImage image) {
    return detector.processImage(image);
  }

  void dispose() {
    detector.close();
  }
}
