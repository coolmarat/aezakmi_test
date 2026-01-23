import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/services/image_service.dart';
import '../../../models/image_model.dart';

class GalleryProvider extends ChangeNotifier {
  final ImageService _imageService = ImageService();

  List<ImageModel> _images = [];
  bool _isLoading = false;
  String? _error;
  StreamSubscription? _subscription;

  List<ImageModel> get images => _images;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isEmpty => _images.isEmpty;

  Future<void> loadImages(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _subscription?.cancel();
      _subscription = _imageService.getUserImagesStream(userId).listen(
        (images) {
          _images = images;
          _isLoading = false;
          notifyListeners();
        },
        onError: (e) {
          _error = e.toString();
          _isLoading = false;
          notifyListeners();
        },
      );
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteImage(String imageId) async {
    try {
      await _imageService.deleteImage(imageId);
      _images.removeWhere((img) => img.id == imageId);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
