import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import '../../../common/model/app_notification_model.dart';

part 'notification_state.dart';

class NotificationCubit extends Cubit<NotificationState> {
  static const String _boxName = "notificationsBox";
  NotificationCubit() : super(NotificationLoading());

  late Box<AppNotification> _box;

  Future<void> init() async {
    _box = await Hive.openBox<AppNotification>(_boxName);
    fetchNotifications();
  }

  void fetchNotifications() {
    final notifications = _box.values.toList().reversed.toList();
    emit(NotificationLoaded(notifications));
  }

  Future<void> addNotification(AppNotification notification) async {
    await _box.add(notification);
    fetchNotifications();
  }

  Future<void> markAsRead(int index) async {
    final notif = _box.getAt(index);
    if (notif != null && !notif.isRead) {
      notif.isRead = true;
      await notif.save();
      fetchNotifications();
    }
  }

  Future<void> clearAll() async {
    await _box.clear();
    fetchNotifications();
  }
}
