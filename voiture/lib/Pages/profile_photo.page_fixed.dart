import 'dart:async';
import 'dart:convert';
import 'dart:io';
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
      enableClassification: true,
      enableTracking: true,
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
    if (status.isGranted) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Permission caméra requise'),
            backgroundColor: Colors.red,
          ),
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
          builder: (_) => CameraPhotoPage(isProfileUpdate: true),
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
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red),
        );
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
          const SnackBar(
            content: Text('Permission galerie requise'),
            backgroundColor: Colors.red,
          ),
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
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Aucun visage détecté dans l\'image'),
              backgroundColor: Colors.red,
            ),
          );
        }
        setState(() => _isLoading = false);
        return;
      }

      final face = faces.first;
      if (face.boundingBox.width < 100 || face.boundingBox.height < 100) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Visage trop petit dans l\'image'),
              backgroundColor: Colors.red,
            ),
          );
        }
        setState(() => _isLoading = false);
        return;
      }

      final file = File(image.path);
      final bytes = await file.readAsBytes();
      final base64Image = base64Encode(bytes);
      final landmarks = _extractLandmarks(face);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('face_image_base64', base64Image);
      await prefs.setString('face_image_path', image.path);
      await prefs.setString('face_landmarks', jsonEncode(landmarks));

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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Map<String, dynamic> _extractLandmarks(Face face) {
    final landmarks = <String, dynamic>{};

    if (face.landmarks != null) {
      face.landmarks!.forEach((type, point) {
        if (point != null) {
          landmarks[type.name] = {'x': point.position.x, 'y': point.position.y};
        }
      });
    }

    landmarks['boundingBox'] = {
      'left': face.boundingBox.left,
      'top': face.boundingBox.top,
      'width': face.boundingBox.width,
      'height': face.boundingBox.height,
    };

    if (face.smilingProbability != null) {
      landmarks['smilingProbability'] = face.smilingProbability;
    }
    if (face.leftEyeOpenProbability != null) {
      landmarks['leftEyeOpenProbability'] = face.leftEyeOpenProbability;
    }
    if (face.rightEyeOpenProbability != null) {
      landmarks['rightEyeOpenProbability'] = face.rightEyeOpenProbability;
    }

    return landmarks;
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
                              'La photo doit contenir clairement votre visage pour la reconnaissance faciale lors de la connexion.',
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

// Page pour prendre une photo avec la caméra
class CameraPhotoPage extends StatefulWidget {
  final bool isProfileUpdate;

  const CameraPhotoPage({Key? key, this.isProfileUpdate = false})
    : super(key: key);

  @override
  State<CameraPhotoPage> createState() => _CameraPhotoPageState();
}

class _CameraPhotoPageState extends State<CameraPhotoPage> {
  CameraController? _cameraController;
  FaceDetector? _faceDetector;
  bool _isProcessing = false;
  bool _faceDetected = false;
  String _statusMessage = 'Positionnez votre visage dans le cadre';
  bool _photoTaken = false;
  Offset? _faceCenterOffset;

  // Compteur pour stabiliser la détection
  int _detectionStableCount = 0;
  static const int _requiredStableFrames = 3;

  @override
  void initState() {
    super.initState();
    _initCameraAndDetector();
  }

  Future<void> _initCameraAndDetector() async {
    final status = await Permission.camera.request();
    if (!status.isGranted) {
      if (mounted) {
        Navigator.pop(context, false);
      }
      return;
    }

    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) {
          Navigator.pop(context, false);
        }
        return;
      }

      _cameraController = CameraController(
        cameras.firstWhere(
          (c) => c.lensDirection == CameraLensDirection.front,
          orElse: () => cameras.first,
        ),
        ResolutionPreset.medium,
        enableAudio: false,
      );

      _faceDetector = GoogleMlKit.vision.faceDetector(
        FaceDetectorOptions(
          enableContours: true,
          enableLandmarks: true,
          enableClassification: true,
          enableTracking: true,
          minFaceSize: 0.15,
        ),
      );

      await _cameraController!.initialize();
      if (!mounted) return;

      setState(() {});
      _startFaceDetection();
    } catch (e) {
      debugPrint('Erreur init caméra: $e');
      if (mounted) {
        Navigator.pop(context, false);
      }
    }
  }

  void _startFaceDetection() {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    try {
      _cameraController!.startImageStream((image) async {
        if (_isProcessing || _photoTaken) return;
        _isProcessing = true;

        try {
          final inputImage = _convertCameraImage(image);
          if (inputImage == null) {
            _isProcessing = false;
            return;
          }

          final faces = await _faceDetector!.processImage(inputImage);

          if (mounted) {
            _processFaceDetection(faces, inputImage);
          }
        } catch (e) {
          debugPrint('Erreur détection faciale: $e');
        } finally {
          _isProcessing = false;
        }
      });
    } catch (e) {
      debugPrint('Erreur streaming: $e');
      if (mounted) {
        setState(() {
          _statusMessage = 'Erreur de streaming caméra';
        });
      }
    }
  }

  void _processFaceDetection(List<Face> faces, InputImage inputImage) {
    if (faces.isEmpty) {
      _detectionStableCount = 0;
      if (_faceDetected || _faceCenterOffset != null) {
        setState(() {
          _faceDetected = false;
          _faceCenterOffset = null;
          _statusMessage = 'Positionnez votre visage dans le cadre';
        });
      }
      return;
    }

    final face = faces.first;
    final boundingBox = face.boundingBox;

    // Dimensions de l'image
    double imageWidth = inputImage.metadata!.size.width;
    double imageHeight = inputImage.metadata!.size.height;

    final rotation = inputImage.metadata!.rotation;
    if (rotation == InputImageRotation.rotation90deg ||
        rotation == InputImageRotation.rotation270deg) {
      imageWidth = inputImage.metadata!.size.height;
      imageHeight = inputImage.metadata!.size.width;
    }

    // Centre du visage normalisé
    final double faceCenterX = boundingBox.center.dx;
    final double faceCenterY = boundingBox.center.dy;
    final double normalizedX = faceCenterX / imageWidth;
    final double normalizedY = faceCenterY / imageHeight;

    // Écart par rapport au centre
    final double dx = normalizedX - 0.5;
    final double dy = normalizedY - 0.5;

    // Critères de validation améliorés
    final bool isLargeEnough =
        boundingBox.width > 120 && boundingBox.height > 120;
    final bool isCentered = dx.abs() < 0.15 && dy.abs() < 0.15;
    final bool hasGoodQuality =
        face.headEulerAngleY != null && face.headEulerAngleY!.abs() < 20;

    if (isLargeEnough && isCentered && hasGoodQuality) {
      _detectionStableCount++;

      if (_detectionStableCount >= _requiredStableFrames && !_faceDetected) {
        setState(() {
          _faceDetected = true;
          _faceCenterOffset = null;
          _statusMessage = '✓ Visage détecté ! Vous pouvez prendre la photo';
        });
      }
    } else {
      _detectionStableCount = 0;

      setState(() {
        _faceDetected = false;
        _faceCenterOffset = Offset(dx * 100, dy * 100);

        if (!isLargeEnough) {
          _statusMessage = 'Rapprochez votre visage';
        } else if (!isCentered) {
          _statusMessage = 'Centrez votre visage dans l\'ovale';
        } else if (!hasGoodQuality) {
          _statusMessage = 'Regardez la caméra de face';
        }
      });
    }
  }

  InputImage? _convertCameraImage(CameraImage image) {
    try {
      final WriteBuffer allBytes = WriteBuffer();
      for (final Plane plane in image.planes) {
        allBytes.putUint8List(plane.bytes);
      }
      final bytes = allBytes.done().buffer.asUint8List();

      final imageSize = Size(image.width.toDouble(), image.height.toDouble());

      final InputImageRotation imageRotation =
          InputImageRotationValue.fromRawValue(
            _cameraController!.description.sensorOrientation,
          ) ??
          InputImageRotation.rotation90deg;

      final InputImageFormat inputImageFormat =
          InputImageFormatValue.fromRawValue(image.format.raw) ??
          InputImageFormat.yuv420;

      final inputImageData = InputImageMetadata(
        size: imageSize,
        rotation: imageRotation,
        format: inputImageFormat,
        bytesPerRow: image.planes[0].bytesPerRow,
      );

      return InputImage.fromBytes(bytes: bytes, metadata: inputImageData);
    } catch (e) {
      debugPrint('Erreur conversion image: $e');
      return null;
    }
  }

  Future<void> _capturePhoto() async {
    if (!_faceDetected || _cameraController == null || _photoTaken) return;

    try {
      setState(() {
        _photoTaken = true;
        _statusMessage = 'Capture en cours...';
      });

      if (_cameraController!.value.isStreamingImages) {
        await _cameraController!.stopImageStream();
        await Future.delayed(const Duration(milliseconds: 400));
      }

      final picture = await _cameraController!.takePicture();
      final file = File(picture.path);

      final inputImage = InputImage.fromFilePath(picture.path);
      final faces = await _faceDetector!.processImage(inputImage);

      if (faces.isEmpty) {
        if (mounted) {
          setState(() {
            _photoTaken = false;
            _statusMessage = 'Aucun visage détecté. Réessayez.';
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Aucun visage détecté sur la photo'),
              backgroundColor: Colors.red,
            ),
          );
          _startFaceDetection();
        }
        return;
      }

      final face = faces.first;
      final bytes = await file.readAsBytes();
      final base64Image = base64Encode(bytes);
      final landmarks = _extractLandmarks(face);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('face_image_base64', base64Image);
      await prefs.setString('face_image_path', picture.path);
      await prefs.setString('face_landmarks', jsonEncode(landmarks));

      if (widget.isProfileUpdate) {
        await prefs.setBool('face_scan_done', true);
      }

      await _cameraController?.dispose();

      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      debugPrint('Erreur capture photo: $e');
      if (mounted) {
        setState(() {
          _photoTaken = false;
          _statusMessage = 'Erreur lors de la capture. Réessayez.';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red),
        );
        _startFaceDetection();
      }
    }
  }

  Map<String, dynamic> _extractLandmarks(Face face) {
    final landmarks = <String, dynamic>{};

    if (face.landmarks != null) {
      face.landmarks!.forEach((type, point) {
        if (point != null) {
          landmarks[type.name] = {'x': point.position.x, 'y': point.position.y};
        }
      });
    }

    landmarks['boundingBox'] = {
      'left': face.boundingBox.left,
      'top': face.boundingBox.top,
      'width': face.boundingBox.width,
      'height': face.boundingBox.height,
    };

    if (face.smilingProbability != null) {
      landmarks['smilingProbability'] = face.smilingProbability;
    }
    if (face.leftEyeOpenProbability != null) {
      landmarks['leftEyeOpenProbability'] = face.leftEyeOpenProbability;
    }
    if (face.rightEyeOpenProbability != null) {
      landmarks['rightEyeOpenProbability'] = face.rightEyeOpenProbability;
    }

    return landmarks;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Prendre une photo'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () async {
            try {
              if (_cameraController?.value.isStreamingImages ?? false) {
                await _cameraController?.stopImageStream();
              }
            } catch (e) {
              debugPrint('Erreur arrêt stream: $e');
            }
            await _cameraController?.dispose();
            if (mounted) {
              Navigator.pop(context, false);
            }
          },
        ),
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.fromRGBO(4, 92, 165, 1),
              Color.fromRGBO(3, 155, 229, 1),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: _faceDetected
                              ? Colors.green.withOpacity(0.2)
                              : Colors.blue.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _faceDetected ? Icons.check_circle : Icons.face,
                          size: 32,
                          color: _faceDetected ? Colors.green : Colors.blue,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          _statusMessage,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: _faceDetected
                                ? Colors.green[800]
                                : Colors.grey[800],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _faceDetected ? Colors.green : Colors.white,
                      width: 3,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(17),
                    child:
                        _cameraController != null &&
                            _cameraController!.value.isInitialized
                        ? Stack(
                            children: [
                              CameraPreview(_cameraController!),
                              Positioned.fill(
                                child: CustomPaint(
                                  painter: FaceGuidePainter(
                                    isFaceDetected: _faceDetected,
                                    faceCenterOffset: _faceCenterOffset,
                                  ),
                                ),
                              ),
                            ],
                          )
                        : const Center(
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: AnimatedOpacity(
                  opacity: _faceDetected ? 1.0 : 0.5,
                  duration: const Duration(milliseconds: 300),
                  child: SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton.icon(
                      onPressed: _faceDetected ? _capturePhoto : null,
                      icon: const Icon(Icons.camera_alt, size: 28),
                      label: const Text(
                        'Prendre la photo',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _faceDetected
                            ? Colors.green
                            : Colors.grey[400],
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: _faceDetected ? 8 : 2,
                        shadowColor: _faceDetected
                            ? Colors.green.withOpacity(0.5)
                            : Colors.transparent,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _detectionStableCount = 0;
    try {
      if (_cameraController?.value.isStreamingImages ?? false) {
        _cameraController?.stopImageStream();
      }
    } catch (e) {
      debugPrint('Erreur dispose stream: $e');
    }
    _cameraController?.dispose();
    _faceDetector?.close();
    super.dispose();
  }
}

class FaceGuidePainter extends CustomPainter {
  final bool isFaceDetected;
  final Offset? faceCenterOffset;

  FaceGuidePainter({required this.isFaceDetected, this.faceCenterOffset});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final guideWidth = size.width * 0.65;
    final guideHeight = size.height * 0.55;

    final overlayPaint = Paint()
      ..color = Colors.black.withOpacity(0.5)
      ..style = PaintingStyle.fill;

    final path = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addOval(
        Rect.fromCenter(center: center, width: guideWidth, height: guideHeight),
      )
      ..fillType = PathFillType.evenOdd;

    canvas.drawPath(path, overlayPaint);

    final guidePaint = Paint()
      ..color = isFaceDetected ? Colors.green : Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0;

    canvas.drawOval(
      Rect.fromCenter(center: center, width: guideWidth, height: guideHeight),
      guidePaint,
    );

    final guideLinePaint = Paint()
      ..color = isFaceDetected
          ? Colors.green.withOpacity(0.5)
          : Colors.white.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas.drawLine(
      Offset(center.dx - guideWidth / 2, center.dy),
      Offset(center.dx + guideWidth / 2, center.dy),
      guideLinePaint,
    );

    canvas.drawLine(
      Offset(center.dx, center.dy - guideHeight / 2),
      Offset(center.dx, center.dy + guideHeight / 2),
      guideLinePaint,
    );

    if (!isFaceDetected && faceCenterOffset != null) {
      final arrowPaint = Paint()
        ..color = Colors.orange
        ..style = PaintingStyle.fill;

      final arrowSize = 20.0;

      if (faceCenterOffset!.dx.abs() > 10) {
        final arrowX = faceCenterOffset!.dx > 0
            ? center.dx + guideWidth / 2 + 20
            : center.dx - guideWidth / 2 - 20;

        final arrowPath = Path();
        if (faceCenterOffset!.dx > 0) {
          arrowPath.moveTo(arrowX, center.dy);
          arrowPath.lineTo(arrowX - arrowSize, center.dy - arrowSize / 2);
          arrowPath.lineTo(arrowX - arrowSize, center.dy + arrowSize / 2);
          arrowPath.close();
        } else {
          arrowPath.moveTo(arrowX, center.dy);
          arrowPath.lineTo(arrowX + arrowSize, center.dy - arrowSize / 2);
          arrowPath.lineTo(arrowX + arrowSize, center.dy + arrowSize / 2);
          arrowPath.close();
        }
        canvas.drawPath(arrowPath, arrowPaint);
      }

      if (faceCenterOffset!.dy.abs() > 10) {
        final arrowY = faceCenterOffset!.dy > 0
            ? center.dy + guideHeight / 2 + 20
            : center.dy - guideHeight / 2 - 20;

        final arrowPath = Path();
        if (faceCenterOffset!.dy > 0) {
          arrowPath.moveTo(center.dx, arrowY);
          arrowPath.lineTo(center.dx - arrowSize / 2, arrowY - arrowSize);
          arrowPath.lineTo(center.dx + arrowSize / 2, arrowY - arrowSize);
          arrowPath.close();
        } else {
          arrowPath.moveTo(center.dx, arrowY);
          arrowPath.lineTo(center.dx - arrowSize / 2, arrowY + arrowSize);
          arrowPath.lineTo(center.dx + arrowSize / 2, arrowY + arrowSize);
          arrowPath.close();
        }
        canvas.drawPath(arrowPath, arrowPaint);
      }
    }
  }

  @override
  bool shouldRepaint(FaceGuidePainter oldDelegate) {
    return oldDelegate.isFaceDetected != isFaceDetected ||
        oldDelegate.faceCenterOffset != faceCenterOffset;
  }
}
