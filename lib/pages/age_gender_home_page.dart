import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../age_gender_api.dart';
import '../widgets/face_box_overlay.dart';

class AgeGenderHomePage extends StatefulWidget {
  const AgeGenderHomePage({super.key});

  @override
  State<AgeGenderHomePage> createState() => _AgeGenderHomePageState();
}

class _AgeGenderHomePageState extends State<AgeGenderHomePage>
    with SingleTickerProviderStateMixin {
  final ImagePicker _picker = ImagePicker();

  File? _selectedImage;
  AgeGenderResult? _result;
  bool _loading = false;
  String? _error;

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 90,
      );

      if (pickedFile == null) return;

      setState(() {
        _selectedImage = File(pickedFile.path);
        _result = null;
        _error = null;
      });
      _fadeController.forward(from: 0);
    } catch (e) {
      setState(() {
        _error = 'Image pick error: $e';
      });
    }
  }

  Future<void> _predict() async {
    if (_selectedImage == null) {
      setState(() {
        _error = 'Please select an image first.';
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
      _result = null;
    });
    _fadeController.reverse();

    try {
      final result = await AgeGenderApi.predict(_selectedImage!);

      setState(() {
        _result = result;
        _loading = false;
      });

      if (result.success && result.faceDetected) {
        _fadeController.forward(from: 0);
      }
    } catch (e) {
      setState(() {
        _error = 'Prediction error: $e';
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  Widget _buildFaceDetectionMessage() {
    final result = _result;
    if (result == null || !result.success || result.faceDetected) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFC49170).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFC49170).withValues(alpha: 0.2),
          width: 0.5,
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.face_retouching_off,
            size: 16,
            color: Color(0xFFC49170),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              result.message ?? 'No face detected',
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFFC49170),
                fontWeight: FontWeight.w300,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard() {
    final result = _result;
    if (result == null || !result.success || !result.faceDetected) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 24),
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
      decoration: BoxDecoration(
        color: const Color(0xFFFEFCF7),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFFE8E4DD),
          width: 0.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF5C5750).withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutBack,
            builder: (context, value, child) {
              return Transform.scale(
                scale: value,
                child: Text(
                  'Prediction Result',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w300,
                    color: const Color(0xFF5C5750),
                    letterSpacing: 1.0,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 1000),
            curve: Curves.easeOutBack,
            builder: (context, value, child) {
              return Transform.scale(
                scale: value,
                child: Text(
                  '${result.age!.toStringAsFixed(1)} years',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w300,
                    color: Color(0xFF5C5750),
                    letterSpacing: 1.0,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 1200),
            curve: Curves.easeOutBack,
            builder: (context, value, child) {
              return Transform.scale(
                scale: value,
                child: Text(
                  (result.femaleProbability! * 100 <=
                          result.maleProbability! * 100)
                      ? "Gender: Male (${(result.maleProbability! * 100).toStringAsFixed(1)}%)"
                      : "Gender: Female (${(result.femaleProbability! * 100).toStringAsFixed(1)}%)",
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    letterSpacing: 0.3,
                    color: (result.femaleProbability! * 100 <=
                            result.maleProbability! * 100)
                        ? Colors.green.withValues(alpha: 0.9)
                        : Colors.red.withValues(alpha: 0.9),
                    fontWeight: FontWeight.w400,
                  ),
                ),
              );
            },
          ),
          if (result.faceBox != null) ...[
            const SizedBox(height: 8),
            Text(
              'Face box: (${result.faceBox!.x}, ${result.faceBox!.y}) ${result.faceBox!.width}×${result.faceBox!.height}',
              style: TextStyle(
                fontSize: 11,
                color: const Color(0xFF5C5750).withValues(alpha: 0.5),
                fontWeight: FontWeight.w300,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final image = _selectedImage;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Age & Gender'),
        elevation: 0,
        centerTitle: true,
      ),
      backgroundColor: const Color(0xFFF5F0E6),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            children: [
              // Image Preview with animation
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 500),
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: child,
                  );
                },
                child: Container(
                  key: ValueKey(image?.path ?? 'empty'),
                  width: double.infinity,
                  height: 280,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEFCF7),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: const Color(0xFFE8E4DD),
                      width: 0.5,
                    ),
                  ),
                  child: image != null
                      ? Stack(
                          fit: StackFit.expand,
                          children: [
                            // Base image
                            ClipRRect(
                              borderRadius: BorderRadius.circular(28),
                              child: Image.file(
                                image,
                                fit: BoxFit.contain,
                                width: double.infinity,
                                height: double.infinity,
                              ),
                            ),
                            // Face box overlay (only if face detected)
                            if (_result != null &&
                                _result!.faceDetected &&
                                _result!.faceBox != null)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(28),
                                child: FaceBoxOverlay(
                                  imageFile: image,
                                  faceBox: _result!.faceBox!,
                                  containerHeight: 280,
                                ),
                              ),
                            // Non-human object overlay
                            if (_result != null &&
                                !_result!.faceDetected)
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(28),
                                  color:
                                      Colors.black.withValues(alpha: 0.3),
                                ),
                                child: Center(
                                  child: Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.no_accounts,
                                        size: 48,
                                        color: Colors.white
                                            .withValues(alpha: 0.9),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Not a human face',
                                        style: TextStyle(
                                          color: Colors.white
                                              .withValues(alpha: 0.9),
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.landscape_outlined,
                              size: 48,
                              color: const Color(0xFF5C5750)
                                  .withValues(alpha: 0.3),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Select an image to begin',
                              style: TextStyle(
                                fontSize: 14,
                                color: const Color(0xFF5C5750)
                                    .withValues(alpha: 0.5),
                                fontWeight: FontWeight.w300,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                ),
              ),

              const SizedBox(height: 20),

              // Image Pick Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _loading
                          ? null
                          : () => _pickImage(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_outlined, size: 18),
                      label: const Text('Gallery'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _loading
                          ? null
                          : () => _pickImage(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt, size: 18),
                      label: const Text('Camera'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Predict Button with animated loading
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _loading ? null : _predict,
                  icon: _loading
                      ? SizedBox(
                          height: 18,
                          width: 18,
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: 1),
                            duration: const Duration(seconds: 1),
                            builder: (context, value, child) {
                              return Transform.rotate(
                                angle: value * 2 * 3.14159,
                                child: const CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor:
                                      AlwaysStoppedAnimation<Color>(
                                          Colors.white),
                                ),
                              );
                            },
                          ),
                        )
                      : const Icon(Icons.psychology, size: 18),
                  label: Text(_loading ? 'Predicting...' : 'Predict'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              ),

              // Error Message with fade animation
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _error != null
                    ? Container(
                        key: ValueKey(_error),
                        margin: const EdgeInsets.only(top: 16),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFC49170)
                              .withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFC49170)
                                .withValues(alpha: 0.2),
                            width: 0.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.info_outline,
                              size: 14,
                              color: Color(0xFFC49170),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                _error!,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFFC49170),
                                  fontWeight: FontWeight.w300,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : const SizedBox.shrink(),
              ),

              // Face Detection Message (no face detected)
              FadeTransition(
                opacity: _fadeAnimation,
                child: _buildFaceDetectionMessage(),
              ),

              // Result Card with fade animation
              FadeTransition(
                opacity: _fadeAnimation,
                child: _buildResultCard(),
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
