import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:camera/camera.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class ProfilePhotoPage extends StatefulWidget {
  const ProfilePhotoPage({Key? key}) : super(key: key);

  @override
  State<ProfilePhotoPage> createState() => _ProfilePhotoPageState();
}

class _ProfilePhotoPageState extends State<ProfilePhotoPage> {
  String? _profileImageBase64;
  String? _profileImagePath;
  bool _isLoading = false;
  final FaceDetector _faceDetector = GoogleMlKit.vision.faceDetector(
    FaceDetectorOptions(
      enableContours: true,
      enableLandmarks: true,
      minFaceSize: 0.1,
    ),
  );

  @override
  void initState() {
    super.initState();
    _loadProfileImage();
  }

  Future<void> _loadProfileImage() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _profileImageBase64 = prefs.getString('face_image_base64');
      _profileImagePath = prefs.getString('face_image_path');
    });
  }

  Future<void> _takePhotoWithCamera() async {
    final status = await Permission.camera.request();
    if (!status.isGranted) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Permission caméra requise')),
        );
      }
      return;
    }

    try {
      setState(() => _isLoading = true);

      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Aucune caméra disponible')),
          );
        }
        setState(() => _isLoading = false);
        return;
      }

      final result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => SimpleCameraPage(
            camera: cameras.firstWhere(
              (c) => c.lensDirection == CameraLensDirection.front,
              orElse: () => cameras.first,
            ),
            faceDetector: _faceDetector,
          ),
        ),
      );

      if (result == true && mounted) {
        await _loadProfileImage();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Photo mise à jour avec succès'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      debugPrint('Erreur: $e');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Erreur: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _pickPhotoFromGallery() async {
    final status = await Permission.photos.request();
    if (!status.isGranted) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Permission galerie requise')),
        );
      }
      return;
    }

    try {
      setState(() => _isLoading = true);

      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image == null) {
        setState(() => _isLoading = false);
        return;
      }

      final inputImage = InputImage.fromFilePath(image.path);
      final faces = await _faceDetector.processImage(inputImage);

      if (faces.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Aucun visage détecté')));
        }
        setState(() => _isLoading = false);
        return;
      }

      final file = File(image.path);
      final bytes = await file.readAsBytes();
      final base64Image = base64Encode(bytes);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('face_image_base64', base64Image);
      await prefs.setString('face_image_path', image.path);

      await _loadProfileImage();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Photo mise à jour avec succès'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Erreur: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Photo de profil'),
        backgroundColor: const Color.fromRGBO(4, 92, 165, 1),
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color.fromRGBO(4, 92, 165, 1),
              const Color.fromRGBO(3, 155, 229, 1),
            ],
          ),
        ),
        child: SafeArea(
          child: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const SizedBox(height: 20),
                      // Photo de profil
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: CircleAvatar(
                          radius: 100,
                          backgroundColor: Colors.grey[200],
                          backgroundImage: _getProfileImage(),
                          child: _getProfileImage() == null
                              ? const Icon(
                                  Icons.person,
                                  size: 100,
                                  color: Colors.grey,
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(height: 40),
                      // Bouton caméra
                      SizedBox(
                        width: double.infinity,
                        height: 60,
                        child: ElevatedButton.icon(
                          onPressed: _takePhotoWithCamera,
                          icon: const Icon(Icons.camera_alt, size: 28),
                          label: const Text(
                            'Prendre une photo',
                            style: TextStyle(fontSize: 18),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color.fromRGBO(
                              4,
                              92,
                              165,
                              1,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            elevation: 5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Bouton galerie
                      SizedBox(
                        width: double.infinity,
                        height: 60,
                        child: ElevatedButton.icon(
                          onPressed: _pickPhotoFromGallery,
                          icon: const Icon(Icons.photo_library, size: 28),
                          label: const Text(
                            'Choisir depuis la galerie',
                            style: TextStyle(fontSize: 18),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color.fromRGBO(
                              4,
                              92,
                              165,
                              1,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            elevation: 5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),
                      // Info
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.info_outline,
                              color: Colors.blue,
                              size: 32,
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Note importante',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'La photo doit contenir clairement votre visage pour la reconnaissance faciale.',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[700],
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  ImageProvider? _getProfileImage() {
    if (_profileImageBase64 != null) {
      try {
        final bytes = base64Decode(_profileImageBase64!);
        return MemoryImage(bytes);
      } catch (e) {
        debugPrint('Erreur décodage image: $e');
      }
    }
    if (_profileImagePath != null) {
      final file = File(_profileImagePath!);
      if (file.existsSync()) {
        return FileImage(file);
      }
    }
    return null;
  }

  @override
  void dispose() {
    _faceDetector.close();
    super.dispose();
  }
}

// Page caméra simplifiée
class SimpleCameraPage extends StatefulWidget {
  final CameraDescription camera;
  final FaceDetector faceDetector;

  const SimpleCameraPage({
    Key? key,
    required this.camera,
    required this.faceDetector,
  }) : super(key: key);

  @override
  State<SimpleCameraPage> createState() => _SimpleCameraPageState();
}

class _SimpleCameraPageState extends State<SimpleCameraPage> {
  CameraController? _controller;
  bool _isDetecting = false;
  bool _faceDetected = false;
  String _statusMessage = 'Positionnez votre visage dans le cadre';
  Rect? _faceRect;
  Size? _imageSize;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    _controller = CameraController(
      widget.camera,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.yuv420,
    );

    await _controller!.initialize();
    if (!mounted) return;

    setState(() {});
    _controller!.startImageStream(_processCameraImage);
  }

  void _processCameraImage(CameraImage image) async {
    if (_isDetecting) return;
    _isDetecting = true;

    try {
      final inputImage = _convertToInputImage(image);
      if (inputImage != null) {
        final faces = await widget.faceDetector.processImage(inputImage);

        if (mounted) {
          setState(() {
            _imageSize = Size(image.width.toDouble(), image.height.toDouble());

            if (faces.isNotEmpty) {
              final face = faces.first;
              final box = face.boundingBox;
              _faceRect = box;
              _faceDetected = box.width > 120 && box.height > 120;

              if (_faceDetected) {
                _statusMessage = '✓ Visage détecté ! Appuyez pour capturer';
              } else {
                _statusMessage = 'Rapprochez votre visage';
              }
            } else {
              _faceRect = null;
              _faceDetected = false;
              _statusMessage = 'Positionnez votre visage dans le cadre';
            }
          });
        }
      }
    } catch (e) {
      debugPrint('Erreur détection: $e');
    } finally {
      _isDetecting = false;
    }
  }

  InputImage? _convertToInputImage(CameraImage image) {
    try {
      // Afficher le format brut pour debug
      debugPrint('🎥 Format caméra brut: ${image.format.raw}');

      // Convertir les bytes
      final bytes = <int>[];
      for (final plane in image.planes) {
        bytes.addAll(plane.bytes);
      }

      // Forcer NV21 pour Android (format le mieux supporté par ML Kit)
      final InputImageFormat format = InputImageFormat.nv21;

      // Obtenir la rotation
      final sensorOrientation = _controller!.description.sensorOrientation;
      InputImageRotation rotation;

      switch (sensorOrientation) {
        case 0:
          rotation = InputImageRotation.rotation0deg;
          break;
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

      debugPrint('📐 Rotation: ${sensorOrientation}° -> $rotation');
      debugPrint('📊 Format utilisé: $format');

      final inputImageData = InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: image.planes.isNotEmpty ? image.planes[0].bytesPerRow : 0,
      );

      final inputImage = InputImage.fromBytes(
        bytes: Uint8List.fromList(bytes),
        metadata: inputImageData,
      );

      debugPrint('✅ Image convertie avec succès');
      return inputImage;
    } catch (e) {
      debugPrint('❌ Erreur conversion: $e');
      return null;
    }
  }

  Future<void> _takePicture() async {
    if (!_faceDetected || _controller == null) return;

    try {
      await _controller!.stopImageStream();
      await Future.delayed(const Duration(milliseconds: 300));

      final picture = await _controller!.takePicture();
      final file = File(picture.path);
      final bytes = await file.readAsBytes();
      final base64Image = base64Encode(bytes);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('face_image_base64', base64Image);
      await prefs.setString('face_image_path', picture.path);

      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      debugPrint('Erreur capture: $e');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Erreur: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_controller == null || !_controller!.value.isInitialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          CameraPreview(_controller!),
          // Face overlay
          if (_imageSize != null)
            CustomPaint(
              painter: FaceOverlayPainter(
                faceRect: _faceRect,
                imageSize: _imageSize!,
                isFaceDetected: _faceDetected,
              ),
            ),
          // Status
          Positioned(
            top: 60,
            left: 0,
            right: 0,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _statusMessage,
                style: TextStyle(
                  color: _faceDetected ? Colors.green : Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          // Bouton capture
          Positioned(
            bottom: 50,
            left: 0,
            right: 0,
            child: Center(
              child: FloatingActionButton.large(
                onPressed: _faceDetected ? _takePicture : null,
                backgroundColor: _faceDetected ? Colors.green : Colors.grey,
                child: const Icon(Icons.camera_alt, size: 40),
              ),
            ),
          ),
          // Bouton retour
          Positioned(
            top: 40,
            left: 20,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white, size: 30),
              onPressed: () => Navigator.pop(context, false),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }
}

// Custom Painter pour dessiner le cadre autour du visage
class FaceOverlayPainter extends CustomPainter {
  final Rect? faceRect;
  final Size imageSize;
  final bool isFaceDetected;

  FaceOverlayPainter({
    required this.faceRect,
    required this.imageSize,
    required this.isFaceDetected,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (faceRect == null) return;

    // Calculer le ratio pour adapter le rectangle à la taille de l'écran
    final scaleX = size.width / imageSize.width;
    final scaleY = size.height / imageSize.height;

    // Transformer le rectangle du visage
    final rect = Rect.fromLTRB(
      faceRect!.left * scaleX,
      faceRect!.top * scaleY,
      faceRect!.right * scaleX,
      faceRect!.bottom * scaleY,
    );

    // Dessiner le cadre
    final paint = Paint()
      ..color = isFaceDetected ? Colors.green : Colors.orange
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0;

    // Rectangle arrondi
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(12));
    canvas.drawRRect(rrect, paint);

    // Coins du cadre (design plus moderne)
    final cornerPaint = Paint()
      ..color = isFaceDetected ? Colors.green : Colors.orange
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0;

    const cornerLength = 30.0;

    // Coin haut-gauche
    canvas.drawLine(
      Offset(rect.left, rect.top + cornerLength),
      Offset(rect.left, rect.top),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(rect.left, rect.top),
      Offset(rect.left + cornerLength, rect.top),
      cornerPaint,
    );

    // Coin haut-droit
    canvas.drawLine(
      Offset(rect.right - cornerLength, rect.top),
      Offset(rect.right, rect.top),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(rect.right, rect.top),
      Offset(rect.right, rect.top + cornerLength),
      cornerPaint,
    );

    // Coin bas-gauche
    canvas.drawLine(
      Offset(rect.left, rect.bottom - cornerLength),
      Offset(rect.left, rect.bottom),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(rect.left, rect.bottom),
      Offset(rect.left + cornerLength, rect.bottom),
      cornerPaint,
    );

    // Coin bas-droit
    canvas.drawLine(
      Offset(rect.right - cornerLength, rect.bottom),
      Offset(rect.right, rect.bottom),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(rect.right, rect.bottom - cornerLength),
      Offset(rect.right, rect.bottom),
      cornerPaint,
    );
  }

  @override
  bool shouldRepaint(FaceOverlayPainter oldDelegate) {
    return oldDelegate.faceRect != faceRect ||
        oldDelegate.isFaceDetected != isFaceDetected;
  }
}
