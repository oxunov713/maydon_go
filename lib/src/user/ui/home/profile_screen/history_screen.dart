import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:maydon_go/src/common/model/time_slot_model.dart';
import 'package:maydon_go/src/common/style/app_colors.dart';
import 'package:maydon_go/src/user/bloc/booking_cubit/booking_cubit.dart';
import 'package:maydon_go/src/user/bloc/booking_history/booking_history_cubit.dart';


class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.green,
          title: const Text("Booking History",
              style: TextStyle(color: Colors.white)),
          bottom: const TabBar(
            indicatorColor: AppColors.white,
            labelColor: AppColors.white,
            unselectedLabelColor: AppColors.lightGrey,
            tabs: [
              Tab(text: "Active"),
              Tab(text: "History"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _BookingList(status: "active"),
            _BookingList(status: "history"),
          ],
        ),
      ),
    );
  }
}

class _BookingList extends StatelessWidget {
  final String status;
  const _BookingList({required this.status});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
      BookingHistoryCubit()..fetchBookings(status),
      child: BlocBuilder<BookingHistoryCubit, BookingHistoryState>(
        builder: (context, state) {
          if (state is BookingHistoryLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is BookingHistoryError) {
            return Center(child: Text(state.message));
          } else if (state is BookingHistoryLoaded) {
            if (state.bookings.isEmpty) {
              return const Center(child: Text("Hech qanday bron topilmadi"));
            }
            return ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: state.bookings.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final bron = state.bookings[index];
                return _BookingCard(bron: bron, status: status);
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final BronModel bron;
  final String status;

  const _BookingCard({required this.bron, required this.status});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.white,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          radius: 28,
          backgroundColor: AppColors.greenLight,
          child: Icon(Icons.sports_soccer,
              color: AppColors.greenDark, size: 28),
        ),
        title: Text(
          bron.user!.fullName ?? "Noma’lum foydalanuvchi",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(bron.user!.phoneNumber ?? "Telefon raqami yo‘q",
                style: const TextStyle(color: AppColors.darkGrey)),
            const SizedBox(height: 6),
            Text(
              "${DateFormat('dd MMMM, HH:mm').format(bron.timeSlot.startTime!)} - "
                  "${DateFormat('HH:mm').format(bron.timeSlot.endTime!)}",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: status == "active" ? AppColors.green : AppColors.red,
              ),
            ),
          ],
        ),
        trailing: Icon(
          status == "active" ? Icons.access_time : Icons.history,
          color: status == "active" ? AppColors.green : AppColors.red,
        ),
      ),
    );
  }
}
