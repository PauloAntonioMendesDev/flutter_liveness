import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_liveness/camera/converter.dart';
import 'package:flutter_liveness/camera/face_detector_service.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

class CameraPage extends StatefulWidget {
  const CameraPage({super.key});

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  CameraController? controller;
  bool isProcessing = false;
  final faceDetector = FaceDetectorService();

  bool eyesPreviouslyOpen = true;
  bool blinkDetected = false;

  @override
  void initState() {
    super.initState();
    initializeCamera();
  }

  Future<void> initializeCamera() async {
    final cameras = await availableCameras();

    final front = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.front,
    );

    controller = CameraController(
      front,
      ResolutionPreset.medium,
      enableAudio: false,
    );

    await controller!.initialize();
    if (mounted) {
      setState(() {});
    }

    controller?.startImageStream((CameraImage image) async {
      if (isProcessing) return;

      isProcessing = true;

      InputImageRotation rotation;

      final sensorOrientation = controller!.description.sensorOrientation;

      switch (sensorOrientation) {
        case 90:
          rotation = InputImageRotation.rotation90deg;
          break;

        case 180:
          rotation = InputImageRotation.rotation180deg;
          break;

        case 270:
          rotation = InputImageRotation.rotation270deg;
          break;

        default:
          rotation = InputImageRotation.rotation0deg;
      }

      try {
        final bytes = convertYUV420ToNV21(image);
        final inputImage = InputImage.fromBytes(
          bytes: bytes,
          metadata: InputImageMetadata(
            size: Size(image.width.toDouble(), image.height.toDouble()),
            rotation: rotation,
            format: InputImageFormat.nv21,
            bytesPerRow: image.planes.first.bytesPerRow,
          ),
        );

        final faces = await faceDetector.detectFaces(inputImage);
        print("Faces detectadas: ${faces.length}");
        for (final face in faces) {
          final leftEye = face.leftEyeOpenProbability ?? 1.0;
          final rightEye = face.rightEyeOpenProbability ?? 1.0;

          final eyesOpen = leftEye > 0.8 && rightEye > 0.8;

          final eyesClosed = leftEye < 0.3 && rightEye < 0.3;

          if (eyesPreviouslyOpen && eyesClosed) {
            print("Olhos fecharam");
          }

          if (!eyesPreviouslyOpen && eyesOpen) {
            print("PISCADA DETECTADA 🔥");

            blinkDetected = true;
          }

          eyesPreviouslyOpen = eyesOpen;
          print("Rosto encontrado");
          print("BoundingBox: ${face.boundingBox}");
          print("Head Euler Angle Y: ${face.headEulerAngleY}");
          print("Left eye Open: ${face.leftEyeOpenProbability}");
          print("Right eye Open: ${face.rightEyeOpenProbability}");
          if (face.headEulerAngleY != null && face.headEulerAngleY! > 15) {
            print("Cabeça virada para direita!");
          } else {
            print("Cabeça virada para esquerda!");
          }
        }
      } catch (e) {
        print(e);
      }

      isProcessing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Builder(
        builder: (context) {
          if (controller == null || !controller!.value.isInitialized) {
            return Center(child: CircularProgressIndicator());
          }
          return Scaffold(
            body: Center(
              child: Container(
                width: 400,
                height: 400,
                decoration: BoxDecoration(),
                child: CameraPreview(controller!),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
    controller?.dispose();
  }
}
