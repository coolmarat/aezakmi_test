import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/rendering.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';

import '../../models/image_model.dart';

class ImageService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final ImagePicker _picker = ImagePicker();
  final Uuid _uuid = const Uuid();

  CollectionReference get _imagesCollection => _firestore.collection('images');

  Stream<List<ImageModel>> getUserImagesStream(String userId) {
    return _imagesCollection
        .where('userId', isEqualTo: userId)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ImageModel.fromFirestore(doc))
              .toList(),
        );
  }

  Future<List<ImageModel>> getUserImages(String userId) async {
    final snapshot = await _imagesCollection
        .where('userId', isEqualTo: userId)
        .orderBy('updatedAt', descending: true)
        .get();

    return snapshot.docs.map((doc) => ImageModel.fromFirestore(doc)).toList();
  }

  Future<ImageModel?> getImage(String imageId) async {
    final doc = await _imagesCollection.doc(imageId).get();
    if (doc.exists) {
      return ImageModel.fromFirestore(doc);
    }
    return null;
  }

  Future<ImageModel> saveImage({
    required String userId,
    required String authorName,
    required String title,
    required Uint8List imageBytes,
    String? existingId,
  }) async {
    final base64Image = base64Encode(imageBytes);
    final now = DateTime.now();

    final imageModel = ImageModel(
      id: existingId ?? _uuid.v4(),
      userId: userId,
      authorName: authorName,
      title: title,
      imageData: base64Image,
      createdAt: existingId != null ? now : now,
      updatedAt: now,
    );

    if (existingId != null) {
      await _imagesCollection.doc(existingId).update({
        'imageData': base64Image,
        'title': title,
        'updatedAt': Timestamp.fromDate(now),
      });
    } else {
      await _imagesCollection.doc(imageModel.id).set(imageModel.toFirestore());
    }

    return imageModel;
  }

  Future<void> deleteImage(String imageId) async {
    await _imagesCollection.doc(imageId).delete();
  }

  Future<Uint8List?> pickImageFromGallery() async {
    try {
      final XFile? file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 90,
      );

      if (file != null) {
        return await file.readAsBytes();
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<bool> saveToGallery(Uint8List imageBytes, String name) async {
    try {
      final result = await ImageGallerySaverPlus.saveImage(
        imageBytes,
        quality: 90,
        name: name,
      );
      return result['isSuccess'] == true;
    } catch (e) {
      return false;
    }
  }

  Future<void> shareImage(Uint8List imageBytes, String title) async {
    try {
      final directory = await getTemporaryDirectory();
      final filePath = '${directory.path}/$title.png';
      final file = File(filePath);
      await file.writeAsBytes(imageBytes);

      await SharePlus.instance.share(
        ShareParams(text: title, files: [XFile(filePath)]),
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<Uint8List?> captureWidget(RenderRepaintBoundary boundary) async {
    try {
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } catch (e) {
      return null;
    }
  }

  Uint8List decodeBase64Image(String base64String) {
    return base64Decode(base64String);
  }
}
