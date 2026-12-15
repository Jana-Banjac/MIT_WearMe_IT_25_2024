import 'package:cloud_firestore/cloud_firestore.dart';

class PostModel {
  const PostModel({
    required this.postId,
    required this.userId,
    required this.userName,
    required this.userImage,
    required this.text,
    required this.imageUrl,
    required this.createdAt,
  });

  final String postId;
  final String userId;
  final String userName;
  final String userImage;
  final String text;
  final String imageUrl;
  final Timestamp createdAt;

  factory PostModel.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data() ?? const <String, dynamic>{};
    return PostModel(
      postId: data['postId'] as String? ?? document.id,
      userId: data['userId'] as String? ?? '',
      userName: data['userName'] as String? ?? '',
      userImage: data['userImage'] as String? ?? '',
      text: data['text'] as String? ?? '',
      imageUrl: data['imageUrl'] as String? ?? '',
      createdAt: data['createdAt'] as Timestamp? ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'postId': postId,
        'userId': userId,
        'userName': userName,
        'userImage': userImage,
        'text': text,
        'imageUrl': imageUrl,
        'createdAt': createdAt,
      };
}
