import 'dart:io';
import 'package:camera/camera.dart';
import 'package:campus_hazard_app/services/hazard_api_service.dart';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/image_utils.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  CameraController? _controller;
  bool _isCapturing = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();

      final camera = cameras.first;

      _controller = CameraController(
        camera,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await _controller!.initialize();

      if (mounted) setState(() {});
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _captureImage() async {
    final controller = _controller;

    if (controller == null || !controller.value.isInitialized || _isCapturing) {
      return;
    }

    setState(() => _isCapturing = true);

    try {
      // 📸 TAKE PHOTO (THIS IS THE LINE YOU ASKED ABOUT)
      final XFile file = await controller.takePicture();

      // convert to File
      final imageFile = File(file.path);

      //  2. COMPRESS IMAGE
      final compressed = await resizeImage(imageFile);

      // 3. SEND TO BACKEND (example)
      await HazardApiService().predict(compressed);

      if (mounted) {
        Navigator.pop(context, imageFile);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to capture photo: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isCapturing = false);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(child: _buildPreview()),
            _buildButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildPreview() {
    if (_errorMessage != null) {
      return Center(child: Text(_errorMessage!));
    }

    if (_controller == null || !_controller!.value.isInitialized) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    return CameraPreview(_controller!);
  }

  Widget _buildButton() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: GestureDetector(
        onTap: _isCapturing ? null : _captureImage,
        child: Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primaryGreen,
          ),
          child: _isCapturing
              ? const CircularProgressIndicator(color: Colors.white)
              : const Icon(Icons.camera_alt, color: Colors.white),
        ),
      ),
    );
  }
}
