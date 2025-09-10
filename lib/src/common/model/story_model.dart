import 'dart:convert';

List<StoryUserModel> storyUsersFromJson(String str) =>
    List<StoryUserModel>.from(
        json.decode(str).map((x) => StoryUserModel.fromMap(x)));

String storyUsersToJson(List<StoryUserModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toMap())));

class StoryUserModel {
  final int id;
  final String phoneNumber;
  final String fullName;
  final String? imageUrl;
  final int? chatId;
  final List<StoryModel> stories;

  StoryUserModel({
    required this.id,
    required this.phoneNumber,
    required this.fullName,
    this.imageUrl,
    this.chatId,
    List<StoryModel>? stories,
  }) : stories = stories ?? [];

  factory StoryUserModel.fromMap(Map<String, dynamic> map) {
    return StoryUserModel(
      id: map['id'] ?? 0,
      phoneNumber: map['phone_number'] ?? '',
      fullName: map['full_name'] ?? '',
      imageUrl: map['image_url'],
      chatId: map['chat_id'],
      stories: (map['stories'] as List? ?? [])
          .map((x) => StoryModel.fromMap(x))
          .toList(),
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'phone_number': phoneNumber,
    'full_name': fullName,
    'image_url': imageUrl,
    'chat_id': chatId,
    'stories': stories.map((x) => x.toMap()).toList(),
  };
}

class StoryModel {
  final int id;
  final String content;
  final DateTime createdAt;
  final int? userId;
  final int? chatId;
  final List<ViewerModel> viewers;

  StoryModel({
    required this.id,
    required this.content,
    required this.createdAt,
    this.userId,
    this.chatId,
    List<ViewerModel>? viewers,
  }) : viewers = viewers ?? [];

  factory StoryModel.fromMap(Map<String, dynamic> map) {
    return StoryModel(
      id: map['id'] ?? 0,
      content: map['content'] ?? '',
      createdAt: DateTime.tryParse(map['created_at'] ?? '') ?? DateTime.now(),
      userId: map['userId'],
      chatId: map['chat_id'],
      viewers: (map['viewers'] as List? ?? [])
          .map((x) => ViewerModel.fromMap(x))
          .toList(),
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'content': content,
    'created_at': createdAt.toIso8601String(),
    'userId': userId,
    'chat_id': chatId,
    'viewers': viewers.map((x) => x.toMap()).toList(),
  };
}

class ViewerModel {
  final int id;
  final String phoneNumber;
  final String fullName;
  final String? imageUrl;

  ViewerModel({
    required this.id,
    required this.phoneNumber,
    required this.fullName,
    this.imageUrl,
  });

  factory ViewerModel.fromMap(Map<String, dynamic> map) {
    return ViewerModel(
      id: map['id'] ?? 0,
      phoneNumber: map['phone_number'] ?? '',
      fullName: map['full_name'] ?? '',
      imageUrl: map['image_url'],
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'phone_number': phoneNumber,
    'full_name': fullName,
    'image_url': imageUrl,
  };
}
