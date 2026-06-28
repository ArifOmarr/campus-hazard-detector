import 'dart:io';

import 'package:flutter/material.dart';

import '../models/hazard_detection_result.dart';
import '../services/hazard_api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/hazard_image_with_box.dart';
import '../widgets/severity_badge.dart';

class ResultScreen extends StatefulWidget {
  final File imageFile;

  const ResultScreen({
    super.key,
    required this.imageFile,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  final HazardApiService _apiService = HazardApiService();

  bool _isLoading = true;
  String? _errorMessage;
  HazardPrediction? _prediction;

  @override
  void initState() {
    super.initState();
    _runPrediction();
  }

  Future<void> _runPrediction() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await _apiService.predict(widget.imageFile);

      if (!mounted) return;

      setState(() {
        _prediction = result;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = error.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Detection Result'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Retry analysis',
            onPressed: _isLoading ? null : _runPrediction,
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_isLoading) _buildLoadingImage(),
              if (!_isLoading) _buildImageWithBox(),
              const SizedBox(height: 24),
              if (_isLoading) _buildLoading(),
              if (!_isLoading && _errorMessage != null) _buildError(),
              if (!_isLoading && _errorMessage == null && _prediction != null)
                _buildResultCard(_prediction!),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingImage() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 280,
        color: AppColors.surface,
        child: Image.file(
          widget.imageFile,
          fit: BoxFit.contain,
        ),
      ),
    );
  }

  Widget _buildImageWithBox() {
    return HazardImageWithBoundingBox(
      imageFile: widget.imageFile,
      severity: _prediction?.severity ?? HazardSeverity.unknown,
      boundingBox: _prediction?.boundingBox,
    );
  }

  Widget _buildLoading() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          CircularProgressIndicator(
            color: AppColors.primaryGreen,
          ),
          SizedBox(height: 16),
          Text(
            'Analyzing image for hazards...',
            style: TextStyle(
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(
              Icons.error_outline,
              color: AppColors.severityHigh,
              size: 44,
            ),
            const SizedBox(height: 12),
            Text(
              _errorMessage ?? 'An unknown error occurred.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.severityHigh,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _runPrediction,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard(HazardPrediction prediction) {
    final confidence = prediction.confidence.clamp(0.0, 1.0).toDouble();
    final severityStyle = styleForSeverity(prediction.severity);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    prediction.displayLabel,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                      height: 1.2,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                SeverityBadge(severity: prediction.severity),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(
                  Icons.insights,
                  size: 18,
                  color: AppColors.textMuted,
                ),
                const SizedBox(width: 6),
                const Text(
                  'Confidence',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 14,
                  ),
                ),
                const Spacer(),
                Text(
                  '${(confidence * 100).toStringAsFixed(1)}%',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: AppColors.textDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: confidence,
                minHeight: 8,
                backgroundColor: AppColors.surface,
                color: severityStyle.color,
              ),
            ),
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primaryGreenLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.task_alt,
                        size: 18,
                        color: AppColors.primaryGreen,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Recommended Action',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryGreen,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    prediction.action,
                    style: const TextStyle(
                      color: AppColors.textDark,
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
