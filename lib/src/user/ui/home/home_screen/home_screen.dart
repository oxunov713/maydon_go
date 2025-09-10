import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../common/service/notification_service.dart';
import '../../../../common/style/app_colors.dart';
import '../../../../common/style/app_icons.dart';
import '../../../bloc/home_cubit/home_cubit.dart';
import '../../../bloc/home_cubit/home_state.dart';
import '../../../bloc/profile_cubit/profile_cubit.dart';
import '../../../bloc/profile_cubit/profile_state.dart';
import '../profile_screen/profile_screen.dart';
import '../stadiums_screen/all_stadiums_screen.dart';
import '../stadiums_screen/locations_screen.dart';
import '../stadiums_screen/saved_stadiums.dart';
import 'my_club_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    final profileState = context.read<ProfileCubit>().state;
    if (profileState is ProfileLoaded) {
      setupFcmToken(profileState.user.id ?? -1);
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;

    double floatingButtonOuterRadius = screenWidth * 0.09;
    double floatingButtonInnerRadius = screenWidth * 0.08;
    double floatingButtonIconSize = screenWidth * 0.08;

    return PopScope(
      canPop: false,
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: Column(
          children: [
            Expanded(
              child: BlocBuilder<HomeCubit, HomeState>(
                buildWhen: (previous, current) => previous != current,
                builder: (context, state) {
                  return IndexedStack(
                    index: context.read<HomeCubit>().selectedIndex,
                    children: [
                      const MyClubScreen(key: PageStorageKey('myClubScreen')),
                      // Index 0
                      const AllStadiumsScreen(),
                      const LocationsScreen(
                          key: PageStorageKey('locationsScreen')),
                      const SavedStadiums(key: PageStorageKey('savedStadiums')),
                      const ProfileScreen(key: PageStorageKey('profileScreen')),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
        floatingActionButton: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => context.read<HomeCubit>().updateIndex(2),
          onDoubleTap: () {
            // Faqat location screen active bo'lganda double tap ishlashi
            if (context.read<HomeCubit>().selectedIndex == 2) {
              context.read<HomeCubit>().goToCurrentLocation();
            } else {
              // Aks holda faqat location screenga o'tish
              context.read<HomeCubit>().updateIndex(2);
            }
          },
          child: Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: CircleAvatar(
              radius: floatingButtonOuterRadius,
              backgroundColor: AppColors.white,
              child: CircleAvatar(
                radius: floatingButtonInnerRadius,
                backgroundColor: AppColors.green,
                child: SvgPicture.asset(
                  AppIcons.locationIcon,
                  height: floatingButtonIconSize,
                ),
              ),
            ),
          ),
        ),
        floatingActionButtonLocation: CustomFloatingActionButtonLocation(),
        bottomNavigationBar: BlocBuilder<HomeCubit, HomeState>(
          buildWhen: (previous, current) => previous != current,
          builder: (context, state) {
            return Theme(
              data: Theme.of(context).copyWith(
                bottomNavigationBarTheme: BottomNavigationBarThemeData(
                  backgroundColor: AppColors.green,
                  unselectedItemColor: AppColors.white,
                  selectedItemColor: AppColors.white,
                  selectedIconTheme:
                      IconThemeData(size: floatingButtonIconSize * 0.75),
                  unselectedIconTheme:
                      IconThemeData(size: floatingButtonIconSize * 0.75),
                  selectedLabelStyle: const TextStyle(fontSize: 0),
                  unselectedLabelStyle: const TextStyle(fontSize: 0),
                ),
              ),
              child: SizedBox(
                height: 55,
                child: BottomNavigationBar(
                  type: BottomNavigationBarType.fixed,
                  currentIndex: context.read<HomeCubit>().selectedIndex,
                  onTap: (value) {
                    if (value != 2) {
                      context.read<HomeCubit>().updateIndex(value);
                    }
                  },
                  items: [
                    _buildNavItem(
                      icon: AppIcons.homeIcon,
                      isActive: context.read<HomeCubit>().selectedIndex == 0,
                    ),
                    _buildNavItem(
                      icon: AppIcons.stadionsIcon,
                      isActive: context.read<HomeCubit>().selectedIndex == 1,
                    ),
                    const BottomNavigationBarItem(
                      icon: SizedBox.shrink(),
                      label: '',
                    ),
                    _buildNavItem(
                      icon: Icons.bookmark_border,
                      isActive: context.read<HomeCubit>().selectedIndex == 3,
                      isSvg: false,
                    ),
                    _buildNavItem(
                      icon: AppIcons.profileIcon,
                      isActive: context.read<HomeCubit>().selectedIndex == 4,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

BottomNavigationBarItem _buildNavItem({
  required dynamic icon,
  required bool isActive,
  bool isSvg = true,
}) {
  return BottomNavigationBarItem(
    icon: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        isSvg
            ? SvgPicture.asset(
                icon,
                color: AppColors.white,
                height: 22,
              )
            : Icon(
                icon,
                color: AppColors.white,
                size: 24,
              ),
        const SizedBox(height: 4),
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 6,
          width: 6,
          decoration: BoxDecoration(
            color: isActive ? AppColors.white : Colors.transparent,
            shape: BoxShape.circle,
          ),
        ),
      ],
    ),
    label: '',
  );
}

class CustomFloatingActionButtonLocation extends FloatingActionButtonLocation {
  @override
  Offset getOffset(ScaffoldPrelayoutGeometry scaffoldGeometry) {
    final double fabX = (scaffoldGeometry.scaffoldSize.width -
            scaffoldGeometry.floatingActionButtonSize.width) /
        2;
    final double fabY = scaffoldGeometry.contentBottom -
        scaffoldGeometry.floatingActionButtonSize.height -
        -60;
    return Offset(fabX, fabY);
  }
}
