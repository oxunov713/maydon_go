import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:maydon_go/src/common/router/app_routes.dart';
import 'package:maydon_go/src/common/service/url_launcher_service.dart';
import 'package:maydon_go/src/common/style/app_icons.dart';
import 'package:maydon_go/src/common/tools/language_extension.dart';
import 'package:maydon_go/src/user/bloc/profile_cubit/profile_state.dart';
import 'package:maydon_go/src/user/bloc/quizzes_cubit/quizzes_cubit.dart';

import '../../../../common/service/shared_preference_service.dart';
import '../../../../common/style/app_colors.dart';
import '../../../../common/widgets/custom_coin.dart';
import '../../../bloc/profile_cubit/profile_cubit.dart';
import '../../../bloc/quizzes_cubit/quizzes_state.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    context.read<ProfileCubit>().loadUserData();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    return Scaffold(
      appBar: AppBar(
        title: Text(context.lan.profile),
        automaticallyImplyLeading: false,
      ),
      backgroundColor: Color(0xffF2F3F5),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: RefreshIndicator(
          onRefresh: () => context.read<ProfileCubit>().loadUserData(),
          color: AppColors.green,
          child: ListView(
            children: [
              BlocBuilder<ProfileCubit, ProfileState>(
                  builder: (context, state) {
                if (state is ProfileLoaded) {
                  return GestureDetector(
                    onTap: () => context.pushNamed(AppRoutes.profileView),
                    child: SizedBox(
                      height: height * 0.2,
                      child: Card(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                              boxShadow: [
                                BoxShadow(
                                  blurRadius: 5,
                                  color: AppColors.secondary,
                                  offset: Offset(0, 2),
                                )
                              ],
                              borderRadius: BorderRadius.all(
                                Radius.circular(15),
                              ),
                              color: AppColors.white),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              CircleAvatar(
                                radius: 35,
                                backgroundColor: AppColors.green2,
                                backgroundImage: state.user.imageUrl != null &&
                                        state.user.imageUrl!.isNotEmpty
                                    ? NetworkImage(state.user.imageUrl!)
                                        as ImageProvider
                                    : null,
                                child: (state.user.imageUrl == null ||
                                        state.user.imageUrl!.isEmpty)
                                    ? Text(
                                        state.user.fullName!.isNotEmpty
                                            ? state.user.fullName![0]
                                                .toUpperCase()
                                            : '?',
                                        style: const TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.white,
                                        ),
                                      )
                                    : null,
                              ),
                              SizedBox(width: 5),
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    "${state.user.fullName}",
                                    style: TextStyle(fontSize: height * 0.03),
                                  ),
                                  Row(
                                    spacing: 10,
                                    children: [
                                      Text(
                                        NumberFormat.decimalPattern('en')
                                            .format(state.user.point ?? 0),
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: height * 0.03,
                                        ),
                                      ),
                                      CustomPaint(
                                        size: const Size(35, 35),
                                        painter: CoinPainter(),
                                      ),
                                    ],
                                  ),
                                ],
                              )
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }
                return Container(
                  height: height * 0.2,
                  decoration: BoxDecoration(
                      boxShadow: [
                        BoxShadow(blurRadius: 5, color: AppColors.secondary)
                      ],
                      borderRadius: BorderRadius.all(
                        Radius.circular(15),
                      ),
                      color: AppColors.white),
                );
              }),
              SizedBox(height: 15),
              _listTile(
                icon: AppIcons.notificationIcon,
                title: context.lan.notification,
                onTap: () {
                  context.pushNamed(AppRoutes.notification);
                },
                isActive: true,
              ),
              SizedBox(height: 10),
              _listTile(
                icon: AppIcons.stadionsIcon,
                title: context.lan.bookings,
                isActive: false,
                onTap: () => context.pushNamed(AppRoutes.history),
              ),

              SizedBox(height: 10),
              _listTile(
                icons: Icons.emoji_events_outlined,
                title: context.lan.tournament,
                isSvg: false,
                isActive: false,
                onTap: () => context.pushNamed(AppRoutes.tournament),
              ),
              SizedBox(height: 10),

              _listTile(
                icons: Icons.lightbulb_outline,
                title: context.lan.quizzes,
                isActive: true,
                isSvg: false,
                onTap: () => context.pushNamed(AppRoutes.quizzes),
              ),

              SizedBox(height: 10),
              _listTile(
                icons: CupertinoIcons.money_dollar_circle,
                title: context.lan.donation,
                isActive: false,
                isSvg: false,
                onTap: () => context.pushNamed(AppRoutes.donation),
              ),
              SizedBox(height: 10),
              // _listTile(
              //   icons: Icons.subscriptions,
              //   isSvg: false,
              //   title: "Subscription",
              //   isActive: false,
              //   onTap: () => context.pushNamed(AppRoutes.subscription),
              // ),
              // SizedBox(height: 10),
              GestureDetector(
                onTap: () => UrlLauncherService.openTelegram("maydon_go"),
                child: SizedBox(
                  height: 60,
                  width: double.infinity,
                  child: Card(
                    color: AppColors.white,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        spacing: 15,
                        children: [
                          Row(
                            spacing: 10,
                            children: [
                              Icon(Icons.group_add),
                              Text(context.lan.findTeam),
                            ],
                          ),
                          Icon(Icons.telegram)
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 10),
              _listTile(
                isSvg: false,
                icons: Icons.support_agent,
                title: context.lan.contact,
                isActive: false,
                onTap: () => context.pushNamed(AppRoutes.about),
              ),
              SizedBox(height: 10),
              _listTile(
                isSvg: false,
                icons: Icons.logout,
                title: context.lan.logout,
                isActive: false,
                onTap: () => showLogoutDialog(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void showLogoutDialog(BuildContext context) {
  final isIOS = defaultTargetPlatform == TargetPlatform.iOS;

  if (isIOS) {
    showCupertinoDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => CupertinoAlertDialog(
        title: Text(context.lan.logoutConfirmation),
        content: Text(context.lan.logoutQuestion),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context),
            child: Text(context.lan.cancel),
          ),
          CupertinoDialogAction(
            onPressed: () async {
              await ShPService.removeToken();
              await ShPService.clearAllData();
              context.pushReplacementNamed(AppRoutes.splash);
            },
            isDestructiveAction: true,
            child: Text(context.lan.logoutBtn),
          ),
        ],
      ),
    );
  } else {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          context.lan.logoutConfirmation,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(
          context.lan.logoutQuestion,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              context.lan.cancel,
              style: TextStyle(color: AppColors.grey4),
            ),
          ),
          TextButton(
            onPressed: () async {
              await ShPService.removeToken();
              await ShPService.clearAllData();
              context.pushReplacementNamed(AppRoutes.splash);
            },
            child: Text(
              context.lan.logoutBtn,
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}

Widget _listTile({
  String? icon,
  required String title,
  required Function() onTap,
  required bool isActive,
  bool isSvg = true,
  IconData? icons,
}) {
  return GestureDetector(
    onTap: onTap,
    child: SizedBox(
      height: 60,
      width: double.infinity,
      child: Card(
        color: AppColors.white,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            spacing: 15,
            children: [
              Row(
                spacing: 10,
                children: [
                  isSvg ? SvgPicture.asset(icon!) : Icon(icons),
                  Text(title),
                ],
              ),
              Row(
                children: [
                  isActive
                      ? CircleAvatar(
                          radius: 4,
                          backgroundColor: AppColors.red,
                        )
                      : SizedBox(),
                  Icon(Icons.navigate_next),
                ],
              )
            ],
          ),
        ),
      ),
    ),
  );
}

Future<void> showComingSoonDialog(BuildContext context) async {
  if (Platform.isIOS) {
    // iOS uchun Cupertino style dialog
    return showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(
          context.lan.comingSoon,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Padding(
          padding: EdgeInsets.only(top: 8.0),
          child: Text(context.lan.comingSoonDescription),
        ),
        actions: [
          CupertinoDialogAction(
            isDefaultAction: true,
            child: Text(
              context.lan.ok,
              style: TextStyle(color: AppColors.green),
            ),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  } else {
    // Android (Material) uchun dialog
    return showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 12,
                spreadRadius: 2,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.lan.comingSoon,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.main,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                context.lan.comingSoonDescription,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: AppColors.secondary),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.green,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    context.lan.ok,
                    style: TextStyle(
                      color: AppColors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
