part of 'booking_history_cubit.dart';

sealed class BookingHistoryState {}

class BookingHistoryInitial extends BookingHistoryState {}

class BookingHistoryLoading extends BookingHistoryState {}

class BookingHistoryLoaded extends BookingHistoryState {
  final List<BronModel> bookings;
  BookingHistoryLoaded(this.bookings);
}

class BookingHistoryError extends BookingHistoryState {
  final String message;
  BookingHistoryError(this.message);
}
