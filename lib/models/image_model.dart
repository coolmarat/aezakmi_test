import 'package:cloud_firestore/cloud_firestore.dart';

class ImageModel {
  final String id;
  final String userId;
  final String authorName;
  final String title;
  final String imageData;
  final DateTime createdAt;
  final DateTime updatedAt;

  ImageModel({
    required this.id,
    required this.userId,
    required this.authorName,
    required this.title,
    required this.imageData,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ImageModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ImageModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      authorName: data['authorName'] ?? '',
      title: data['title'] ?? 'Без названия',
      imageData: data['imageData'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'authorName': authorName,
      'title': title,
      'imageData': imageData,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  ImageModel copyWith({
    String? id,
    String? userId,
    String? authorName,
    String? title,
    String? imageData,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ImageModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      authorName: authorName ?? this.authorName,
      title: title ?? this.title,
      imageData: imageData ?? this.imageData,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
