import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/image_service.dart';
import '../../../core/services/notification_service.dart';
import '../../../models/drawing_point.dart';
import '../../../models/image_model.dart';

enum EditorTool { brush, eraser }

class EditorProvider extends ChangeNotifier {
  final ImageService _imageService = ImageService();
  final NotificationService _notificationService = NotificationService();

  List<DrawingStroke> _strokes = [];
  DrawingStroke? _currentStroke;

  EditorTool _currentTool = EditorTool.brush;
  Color _brushColor = AppColors.defaultBrush;
  double _brushSize = AppConstants.defaultBrushSize;

  Uint8List? _backgroundImage;

  ImageModel? _currentImage;

  bool _isLoading = false;
  bool _isSaving = false;
  String? _error;

  List<DrawingStroke> get strokes => _strokes;
  DrawingStroke? get currentStroke => _currentStroke;
  EditorTool get currentTool => _currentTool;
  Color get brushColor => _brushColor;
  double get brushSize => _brushSize;
  Uint8List? get backgroundImage => _backgroundImage;
  ImageModel? get currentImage => _currentImage;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get error => _error;
  bool get hasChanges => _strokes.isNotEmpty || _backgroundImage != null;
  bool get isEditing => _currentImage != null;

  void initNewImage() {
    _strokes = [];
    _currentStroke = null;
    _backgroundImage = null;
    _currentImage = null;
    _currentTool = EditorTool.brush;
    _brushColor = AppColors.defaultBrush;
    _brushSize = AppConstants.defaultBrushSize;
    _error = null;
    notifyListeners();
  }

  Future<void> initExistingImage(ImageModel image) async {
    _isLoading = true;
    notifyListeners();

    try {
      _currentImage = image;
      _backgroundImage = _imageService.decodeBase64Image(image.imageData);
      _strokes = [];
      _currentStroke = null;
      _currentTool = EditorTool.brush;
      _brushColor = AppColors.defaultBrush;
      _brushSize = AppConstants.defaultBrushSize;
      _error = null;
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  void setTool(EditorTool tool) {
    _currentTool = tool;
    notifyListeners();
  }

  void setBrushColor(Color color) {
    _brushColor = color;
    notifyListeners();
  }

  void setBrushSize(double size) {
    _brushSize = size.clamp(
      AppConstants.minBrushSize,
      AppConstants.maxBrushSize,
    );
    notifyListeners();
  }

  void startStroke(Offset point) {
    final paint = _currentTool == EditorTool.eraser
        ? DrawingPoint.createEraserPaint(_brushSize)
        : DrawingPoint.createBrushPaint(_brushColor, _brushSize);

    _currentStroke = DrawingStroke(
      points: [point],
      paint: paint,
      isEraser: _currentTool == EditorTool.eraser,
    );
    notifyListeners();
  }

  void updateStroke(Offset point) {
    if (_currentStroke != null) {
      _currentStroke!.addPoint(point);
      notifyListeners();
    }
  }

  void endStroke() {
    if (_currentStroke != null) {
      _strokes.add(_currentStroke!);
      _currentStroke = null;
      notifyListeners();
    }
  }

  void clearStrokes() {
    _strokes = [];
    _currentStroke = null;
    notifyListeners();
  }

  void undoLastStroke() {
    if (_strokes.isNotEmpty) {
      _strokes.removeLast();
      notifyListeners();
    }
  }

  Future<void> importFromGallery() async {
    _isLoading = true;
    notifyListeners();

    try {
      final bytes = await _imageService.pickImageFromGallery();
      if (bytes != null) {
        _backgroundImage = bytes;
        _strokes = [];
      }
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> saveImage({
    required String userId,
    required String authorName,
    required String title,
    required Uint8List imageBytes,
  }) async {
    _isSaving = true;
    _error = null;
    notifyListeners();

    try {
      final savedImage = await _imageService.saveImage(
        userId: userId,
        authorName: authorName,
        title: title,
        imageBytes: imageBytes,
        existingId: _currentImage?.id,
      );

      await _imageService.saveToGallery(imageBytes, title);

      await _notificationService.showImageSavedNotification(title);

      _currentImage = savedImage;
      _isSaving = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isSaving = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> shareImage(Uint8List imageBytes, String title) async {
    try {
      await _imageService.shareImage(imageBytes, title);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
