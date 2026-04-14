import 'dart:io';
import 'dart:math';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class FaceDetectorService {
  Interpreter? _interpreter;

  final FaceDetector _faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      enableLandmarks: true,
      enableClassification: false,
      performanceMode: FaceDetectorMode.accurate,
      minFaceSize: 0.1,
    ),
  );

  Future<void> loadModel() async {
    if (_interpreter != null) return;
    try {
      _interpreter = await Interpreter.fromAsset('assets/mobilefacenet.tflite');
      print('✅ Model loaded | shape: ${_interpreter!.getOutputTensor(0).shape}');
    } catch (e) {
      print('❌ Model load failed: $e');
    }
  }

  Future<List<Face>> detectFaces(File imageFile) async {
    return await _faceDetector.processImage(InputImage.fromFile(imageFile));
  }

  Future<img.Image?> alignFace(File imageFile, Face face) async {
    final bytes = await imageFile.readAsBytes();
    final src = img.decodeImage(bytes);
    if (src == null) return null;

    final leftEye = face.landmarks[FaceLandmarkType.leftEye]?.position;
    final rightEye = face.landmarks[FaceLandmarkType.rightEye]?.position;

    if (leftEye == null || rightEye == null) {
      return _paddedCrop(src, face);
    }

    final dx = rightEye.x - leftEye.x;
    final dy = rightEye.y - leftEye.y;
    final angle = atan2(dy.toDouble(), dx.toDouble());

    final rotated = img.copyRotate(src, angle: -angle * 180 / pi);

    final box = face.boundingBox;
    final cx = box.left + box.width / 2;
    final cy = box.top + box.height / 2;

    final size = (max(box.width, box.height) * 1.4).toInt();
    final x = (cx - size / 2).clamp(0, rotated.width - 1).toInt();
    final y = (cy - size / 2).clamp(0, rotated.height - 1).toInt();
    final w = size.clamp(1, rotated.width - x);
    final h = size.clamp(1, rotated.height - y);

    final cropped = img.copyCrop(rotated, x: x, y: y, width: w, height: h);

    return img.copyResize(
      cropped,
      width: 112,
      height: 112,
      interpolation: img.Interpolation.cubic,
    );
  }

  img.Image _paddedCrop(img.Image src, Face face) {
    final box = face.boundingBox;
    final pad = (box.width * 0.3).toInt();
    final x = (box.left - pad).clamp(0, src.width - 1).toInt();
    final y = (box.top - pad).clamp(0, src.height - 1).toInt();
    final w = (box.width + pad * 2).clamp(1, src.width - x).toInt();
    final h = (box.height + pad * 2).clamp(1, src.height - y).toInt();
    final cropped = img.copyCrop(src, x: x, y: y, width: w, height: h);
    return img.copyResize(
      cropped,
      width: 112,
      height: 112,
      interpolation: img.Interpolation.cubic,
    );
  }

  List<List<List<List<double>>>> _preprocessImage(img.Image face112) {
    const means = [0.485, 0.456, 0.406];
    const stds = [0.229, 0.224, 0.225];

    return List.generate(
      1,
          (_) => List.generate(
        112,
            (y) => List.generate(
          112,
              (x) {
            final pixel = face112.getPixel(x, y);
            return [
              ((pixel.r / 255.0) - means[0]) / stds[0],
              ((pixel.g / 255.0) - means[1]) / stds[1],
              ((pixel.b / 255.0) - means[2]) / stds[2],
            ];
          },
        ),
      ),
    );
  }

  int _getOutputSize() {
    if (_interpreter == null) return 128;
    final shape = _interpreter!.getOutputTensor(0).shape;
    return shape.length >= 2 ? shape[1] : 128;
  }

  Future<List<double>?> getFaceEmbedding(File imageFile, Face face) async {
    await loadModel();
    if (_interpreter == null) return null;

    final aligned = await alignFace(imageFile, face);
    if (aligned == null) return null;

    final input = _preprocessImage(aligned);
    final outputSize = _getOutputSize();
    final output = List.generate(1, (_) => List.filled(outputSize, 0.0));

    try {
      _interpreter!.run(input, output);
    } catch (e) {
      print('❌ Inference error: $e');
      return null;
    }

    return _l2Normalize(output[0]);
  }

  List<double> _l2Normalize(List<double> v) {
    final norm = sqrt(v.fold(0.0, (s, x) => s + x * x));
    if (norm < 1e-10) return v;
    return v.map((x) => x / norm).toList();
  }

  FaceMatchResult compareEmbeddings(List<double> emb1, List<double> emb2) {
    final similarity = emb1
        .asMap()
        .entries
        .fold(0.0, (s, e) => s + e.value * emb2[e.key]);

    final bool matched = similarity >= 0.60;
    final String level = similarity >= 0.65
        ? 'High confidence'
        : similarity >= 0.55
        ? 'Low confidence'
        : 'No match';

    return FaceMatchResult(
      matched: matched,
      message: '$level — similarity ${(similarity * 100).toStringAsFixed(1)}%',
      confidence: similarity.clamp(0.0, 1.0),
      similarityScore: similarity,
    );
  }

  // ✅ Returns FaceEmbeddingResult — used by FaceVerificationScreen
  Future<FaceEmbeddingResult> processImage(File imageFile) async {
    try {
      final faces = await detectFaces(imageFile);

      if (faces.isEmpty) {
        return FaceEmbeddingResult(
          faces: [],
          embedding: null,
          error: 'No face detected',
        );
      }

      final mainFace = faces.reduce(
            (a, b) => a.boundingBox.width > b.boundingBox.width ? a : b,
      );

      final embedding = await getFaceEmbedding(imageFile, mainFace);

      return FaceEmbeddingResult(
        faces: faces,
        embedding: embedding,
        error: embedding == null ? 'Embedding failed' : null,
      );
    } catch (e) {
      return FaceEmbeddingResult(
        faces: [],
        embedding: null,
        error: 'Processing error: $e',
      );
    }
  }

  void dispose() {
    _faceDetector.close();
    _interpreter?.close();
  }
}

// ✅ Used by FaceVerificationScreen — has hasError, error, embedding
class FaceEmbeddingResult {
  final List<Face> faces;
  final List<double>? embedding;
  final String? error;

  FaceEmbeddingResult({
    required this.faces,
    required this.embedding,
    this.error,
  });

  bool get hasError => error != null;
  bool get hasFace => faces.isNotEmpty && embedding != null;
}

// ✅ Used by compareEmbeddings — has matched, confidence, message, similarityScore
class FaceMatchResult {
  final bool matched;
  final String message;
  final double confidence;
  final double similarityScore;

  FaceMatchResult({
    required this.matched,
    required this.message,
    required this.confidence,
    required this.similarityScore,
  });
}