import 'package:cloud_firestore/cloud_firestore.dart';

class CommentModel {
  const CommentModel({
    required this.commentId,
    required this.postId,
    required this.userId,
    required this.userName,
    required this.text,
    required this.createdAt,
  });

  final String commentId;
  final String postId;
  final String userId;
  final String userName;
  final String text;
  final Timestamp createdAt;

  factory CommentModel.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data() ?? const <String, dynamic>{};
    return CommentModel(
      commentId: data['commentId'] as String? ?? document.id,
      postId: data['postId'] as String? ?? '',
      userId: data['userId'] as String? ?? '',
      userName: data['userName'] as String? ?? '',
      text: data['text'] as String? ?? '',
      createdAt: data['createdAt'] as Timestamp? ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'commentId': commentId,
        'postId': postId,
        'userId': userId,
        'userName': userName,
        'text': text,
        'createdAt': createdAt,
      };
}
