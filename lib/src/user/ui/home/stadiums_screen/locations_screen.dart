import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:logger/logger.dart';
import 'package:maydon_go/src/common/tools/price_formatter_extension.dart';
import 'package:permission_handler/permission_handler.dart'; // Add this import

import '../../../../common/service/location_service.dart';
import '../../../../common/style/app_colors.dart';
import '../../../../common/style/app_icons.dart';
import '../../../bloc/home_cubit/home_cubit.dart';
import '../../../bloc/home_cubit/home_state.dart';

class LocationsScreen extends StatefulWidget {
  const LocationsScreen({super.key});

  @override
  State<LocationsScreen> createState() => _LocationsScreenState();
}

class _LocationsScreenState extends State<LocationsScreen> {
  final TextEditingController _searchController = TextEditingController();

  Future<void> _showLocationPermissionDialog() async {
    await showDialog(
      context: context,
      barrierDismissible: true, // Foydalanuvchi dialogni bekor qilishi mumkin
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: const [
            Icon(Icons.location_on, color: AppColors.greenDark),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                "Lokatsiya ruxsati kerak",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: AppColors.greenDark,
                ),
              ),
            ),
          ],
        ),
        content: const Text(
          "Xaritani ko'rish va yaqin maydonlarni topish uchun lokatsiya ruxsatini yoqishingiz kerak. ",
          style: TextStyle(
            fontSize: 16,
            color: AppColors.main,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text(
              "Keyinroq",
              style: TextStyle(
                fontSize: 16,
                color: AppColors.blue,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.green,
              foregroundColor: AppColors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              Navigator.pop(context);
              _requestLocationPermission(); // App settings ochadi
            },
            child: const Text(
              "Ruxsat berish",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _requestLocationPermission() async {
    await openAppSettings();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    double floatingButtonIconSize = screenWidth * 0.1;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Padding(
        padding: const EdgeInsets.only(top: 20),
        child: BlocBuilder<HomeCubit, HomeState>(
          buildWhen: (previous, current) {
            if (previous is! HomeLoadedState || current is! HomeLoadedState) {
              return true;
            }
            final shouldRebuild = previous.markers != current.markers ||
                previous.stadiums != current.stadiums ||
                previous.currentLocation != current.currentLocation;

            return shouldRebuild;
          },
          builder: (context, state) {
            if (state is HomeInitialState) {
              return Center(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text(
                        "Maydonlar yuklanmoqda...",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (state is HomeLoadedState) {
              final currentLocation = state.currentLocation;

              return Stack(
                children: [
                  SizedBox.expand(
                    child: currentLocation == null
                        ? _buildLocationDeniedView()
                        : GoogleMap(
                            key: const PageStorageKey("googleMapKey"),
                            onMapCreated: (controller) {
                              final cubit = context.read<HomeCubit>();
                              cubit.onMapCreated(controller);
                            },
                            zoomControlsEnabled: false,
                            compassEnabled: true,
                            trafficEnabled: false,
                            initialCameraPosition: CameraPosition(
                              target: LatLng(currentLocation.latitude!,
                                  currentLocation.longitude!),
                              zoom: 13,
                            ),
                            myLocationEnabled: true,
                            markers: state.markers.map((marker) {
                              final stadium = state.stadiums.firstWhere((s) =>
                                  s.id.toString() == marker.markerId.value);
                              return marker.copyWith(
                                  infoWindowParam: InfoWindow(
                                title: stadium.name ?? "Noma'lum stadion",
                                snippet:
                                    "Soati: ${stadium.price?.formatWithSpace()} so'm",
                                onTap: () {
                                  final stadiumId =
                                      int.parse(marker.markerId.value);
                                  context
                                      .read<HomeCubit>()
                                      .onMarkerTap(stadiumId, context);
                                },
                              ));
                            }).toSet(),
                          ),
                  ),
                  Positioned(
                    top: 15,
                    left: 10,
                    right: 10,
                    child: Column(
                      children: [
                        SizedBox(
                          height: floatingButtonIconSize * 1.2,
                          child: SearchBar(
                            controller: _searchController,
                            hintText: "Maydonni qidirish...",
                            hintStyle: const WidgetStatePropertyAll(
                              TextStyle(
                                fontSize: 16.0,
                                color: AppColors.grey4,
                              ),
                            ),
                            backgroundColor: const WidgetStatePropertyAll(
                              AppColors.white,
                            ),
                            leading: Padding(
                              padding: const EdgeInsets.only(left: 10),
                              child: SvgPicture.asset(
                                AppIcons.searchIcon,
                                color: AppColors.grey4,
                              ),
                            ),
                            onChanged: (query) {
                              context.read<HomeCubit>().searchStadiums(query);
                            },
                          ),
                        ),
                        BlocBuilder<HomeCubit, HomeState>(
                          builder: (context, state) {
                            if (state is HomeLoadedState) {
                              final searchResults = state.searchResults;
                              if (searchResults.isNotEmpty) {
                                return Container(
                                  margin: const EdgeInsets.only(top: 10),
                                  decoration: BoxDecoration(
                                    color: AppColors.white,
                                    borderRadius: BorderRadius.circular(10),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.1),
                                        blurRadius: 5,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: ListView.builder(
                                    shrinkWrap: true,
                                    itemCount: searchResults.length,
                                    itemBuilder: (context, index) {
                                      final stadium = searchResults[index];
                                      return ListTile(
                                        title: Text(
                                          stadium.name ?? "Name is empty",
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 18),
                                        ),
                                        subtitle: Text(
                                            "Stadionlari soni  ${stadium.fields?.length} ta"),
                                        onTap: () {
                                          context.read<HomeCubit>().moveCamera(
                                              LatLng(
                                                stadium.location!.latitude ?? 0,
                                                stadium.location!.longitude ??
                                                    0,
                                              ),
                                              context: context,
                                              stadiumId: stadium.id);
                                          _searchController.clear();
                                          FocusScope.of(context).unfocus();
                                          context
                                              .read<HomeCubit>()
                                              .clearSearchResults();
                                        },
                                      );
                                    },
                                  ),
                                );
                              }
                            }
                            return const SizedBox();
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }

            return const Center(child: CircularProgressIndicator());
          },
        ),
      ),
      floatingActionButton: InkWell(
          child: FloatingActionButton(
        onPressed: () async {
          FocusScope.of(context).unfocus();
          final status = await Permission.location.status;
          if (status.isGranted) {
            context.read<HomeCubit>().goToCurrentLocation();
          } else {
            _showLocationPermissionDialog();
          }
        },
        backgroundColor: AppColors.white,
        shape: CircleBorder(),
        child: const Padding(
          padding: EdgeInsets.all(5),
          child: Icon(
            AppIcons.myLocation,
            color: AppColors.blue,
          ),
        ),
      )),
    );
  }

  Widget _buildLocationDeniedView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              decoration: BoxDecoration(
                color: AppColors.greenLight,
                shape: BoxShape.circle,
              ),
              padding: const EdgeInsets.all(20),
              child: const Icon(
                Icons.location_off,
                size: 64,
                color: AppColors.greenDark,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              "Lokatsiya ruxsati berilmagan",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.main,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              "Xaritani ko'rish uchun lokatsiya ruxsatini yoqing. Iloji boricha ruxsat bering, aks holda xaritadan to'liq foydalana olmaysiz.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: AppColors.grey4,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _showLocationPermissionDialog,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.green,
                foregroundColor: AppColors.white,
                padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 5,
                shadowColor: AppColors.green40,
              ),
              child: const Text(
                "Ruxsat so'rash",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

}
