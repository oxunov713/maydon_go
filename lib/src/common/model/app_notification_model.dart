import 'package:hive/hive.dart';

part 'app_notification_model.g.dart';

@HiveType(typeId: 0)
class AppNotification extends HiveObject {


  @HiveField(0)
  final String title;

  @HiveField(1)
  final String message;

  @HiveField(2)
  final String time; // formatted string (masalan "2 soat oldin")

  @HiveField(3)
   bool isRead;

  @HiveField(4)
  final String? imageUrl;

  AppNotification({

    required this.title,
    required this.message,
    required this.time,
    this.isRead = false,
    this.imageUrl,
  });

  AppNotification copyWith({

    String? title,
    String? message,
    String? time,
    bool? isRead,
    String? imageUrl,
  }) {
    return AppNotification(

      title: title ?? this.title,
      message: message ?? this.message,
      time: time ?? this.time,
      isRead: isRead ?? this.isRead,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}
