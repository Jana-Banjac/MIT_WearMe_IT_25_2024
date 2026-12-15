import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  const UserModel({
    required this.userId,
    required this.userName,
    required this.userImage,
    required this.userEmail,
    required this.createdAt,
    required this.userCart,
    required this.userWish,
    required this.userRole,
    required this.userAddress,
    this.isBlocked = false,
  });

  final String userId;
  final String userName;
  final String userImage;
  final String userEmail;
  final Timestamp createdAt;
  final List<dynamic> userCart;
  final List<dynamic> userWish;
  final String userRole;
  final String userAddress;
  final bool isBlocked;

  bool get isAdmin => userRole == 'admin';

  factory UserModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> document) {
    final data = document.data() ?? const <String, dynamic>{};
    return UserModel(
      userId: data['userId'] as String? ?? document.id,
      userName: data['userName'] as String? ?? '',
      userImage: data['userImage'] as String? ?? '',
      userEmail: data['userEmail'] as String? ?? '',
      createdAt: data['createdAt'] as Timestamp? ?? Timestamp.now(),
      userCart: data['userCart'] is List
          ? List<dynamic>.from(data['userCart'] as List)
          : <dynamic>[],
      userWish: data['userWish'] is List
          ? List<dynamic>.from(data['userWish'] as List)
          : <dynamic>[],
      userRole: data['userRole'] as String? ?? 'user',
      userAddress: data['userAddress'] as String? ?? '',
      isBlocked: data['isBlocked'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'userName': userName,
        'userImage': userImage,
        'userEmail': userEmail,
        'createdAt': createdAt,
        'userCart': userCart,
        'userWish': userWish,
        'userRole': userRole,
        'userAddress': userAddress,
        'isBlocked': isBlocked,
      };

  UserModel copyWith({
    String? userName,
    String? userImage,
    String? userAddress,
    bool? isBlocked,
  }) {
    return UserModel(
      userId: userId,
      userName: userName ?? this.userName,
      userImage: userImage ?? this.userImage,
      userEmail: userEmail,
      createdAt: createdAt,
      userCart: userCart,
      userWish: userWish,
      userRole: userRole,
      userAddress: userAddress ?? this.userAddress,
      isBlocked: isBlocked ?? this.isBlocked,
    );
  }
}
