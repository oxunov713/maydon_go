import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logger/logger.dart';
import 'package:maydon_go/src/common/service/api/api_client.dart';
import 'package:maydon_go/src/common/service/api/user_service.dart';
import '../../../common/model/main_model.dart';
import '../../../common/model/time_slot_model.dart';

part 'booking_history_state.dart';

class BookingHistoryCubit extends Cubit<BookingHistoryState> {
  BookingHistoryCubit() : super(BookingHistoryInitial());

  Future<void> fetchBookings(String status) async {
    emit(BookingHistoryLoading());
    try {
      final histories =
          await UserService(ApiClient().dio).getBookingsByStatus(status);
      Logger().d(histories.map((e) => e.toJson()).toList());
      // Profilni alohida olib kelamiz
      final profile = await UserService(ApiClient().dio).getUser();
      Logger().d(profile);
      // Har bir bron modelga userni qo‘shamiz
      final enriched =
          histories.map((bron) => bron.copyWith(user: profile)).toList();

      emit(BookingHistoryLoaded(enriched));
    } catch (e) {
      emit(BookingHistoryError("Failed to fetch $status bookings: $e"));
    }
  }
}
