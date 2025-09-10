import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:logger/logger.dart';
import 'package:lottie/lottie.dart';
import 'package:maydon_go/src/common/service/shared_preference_service.dart';
import 'package:maydon_go/src/common/tools/language_extension.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../user/bloc/auth_cubit/auth_cubit.dart';
import '../../user/bloc/auth_cubit/auth_state.dart';
import '../router/app_routes.dart';
import '../style/app_colors.dart';
import '../style/app_icons.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final Logger _logger = Logger();
  bool _isNavigationInProgress = false;
  bool _permissionsRequested = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initNavigation();
    });
  }

  Future<void> _initNavigation() async {
    await _handlePermissions();
    await _checkAppVersion();
    await _navigateBasedOnAuthState();
  }

  Future<void> _handlePermissions() async {
    if (_permissionsRequested) return;
    _permissionsRequested = true;

    try {
      // Request permissions only once, but don't block navigation if denied
      final locationStatus = await Permission.location.request();
      final notificationStatus = await Permission.notification.request();

      if (!locationStatus.isGranted || !notificationStatus.isGranted) {
        _logger.w("Permissions not granted, continue anyway...");
      }
    } catch (e) {
      _logger.e('Permission error: $e');
    }
  }

  Future<void> _checkAppVersion() async {
    try {
      final token = await ShPService.getToken();
      if (token == null) return;

      final dio = Dio(BaseOptions(
        baseUrl: "https://python.maydongo.uz",
        headers: {"Authorization": "Bearer $token"},
      ));

      final response = await dio.get("/version/get");
      if (response.statusCode == 200) {
        final data = response.data;

        final String minRequired = data["min_required_version"];
        final String androidUrl = data["android_url"];
        final String iosUrl = data["ios_url"];

        // Get version from pubspec.yaml
        final packageInfo = await PackageInfo.fromPlatform();
        final String currentVersion = packageInfo.version;

        if (_isVersionLower(currentVersion, minRequired)) {
          await _showForceUpdateDialog(androidUrl, iosUrl);

          return;
        }
      }
    } catch (e) {
      _logger.e("Version check failed: $e");
    }
  }

  bool _isVersionLower(String current, String target) {
    List<int> parseVersion(String v) {
      // + bo‘limini olib tashlaymiz
      final mainPart = v.split('+')[0];
      return mainPart.split('.').map(int.parse).toList();
    }

    List<int> c = parseVersion(current);
    List<int> t = parseVersion(target);

    for (int i = 0; i < c.length; i++) {
      if (i >= t.length) break; // target qisqa bo‘lsa
      if (c[i] < t[i]) return true;
      if (c[i] > t[i]) return false;
    }

    return false;
  }

  Future<void> _showForceUpdateDialog(String androidUrl, String iosUrl) async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        // Platformga qarab dizayn tanlash
        if (Platform.isIOS) {
          return AlertDialog(
            backgroundColor: AppColors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Text(
              "Yangilash kerak",
              style: TextStyle(
                color: AppColors.greenDark,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            content: Text(
              "Ilovani davom ettirish uchun yangilash zarur.",
              style: TextStyle(
                color: AppColors.grey4,
                fontSize: 16,
              ),
            ),
            actions: [
              Center(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 40, vertical: 12),
                  ),
                  onPressed: () => _launchUpdateUrl(androidUrl, iosUrl),
                  child: const Text(
                    "Update",
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          );
        } else {
          // Android dizayni
          return AlertDialog(
            backgroundColor: AppColors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                Icon(Icons.update, color: AppColors.greenDark),
                const SizedBox(width: 8),
                Text(
                  "Yangilanish",
                  style: TextStyle(
                    color: AppColors.greenDark,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
            content: Text(
              "Ilovani davom ettirish uchun yangilash zarur.",
              style: TextStyle(
                color: AppColors.main,
                fontSize: 16,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => _launchUpdateUrl(androidUrl, iosUrl),
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.green,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  "Update",
                  style: TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          );
        }
      },
    );
  }

  void _launchUpdateUrl(String androidUrl, String iosUrl) async {
    final url = Platform.isAndroid ? androidUrl : iosUrl;
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _navigateBasedOnAuthState() async {
    if (_isNavigationInProgress) return;
    _isNavigationInProgress = true;

    try {
      // Add timeout to prevent infinite waiting
      await Future.any([
        _performNavigation(),
        Future.delayed(const Duration(seconds: 5), () {
          throw TimeoutException('Navigation timed out');
        }),
      ]);
    } on TimeoutException catch (e) {
      _logger.e('Navigation timeout: $e');
      _safeNavigateTo(AppRoutes.chooseLanguage);
    } catch (e) {
      _logger.e('Navigation error: $e');
      _safeNavigateTo(AppRoutes.chooseLanguage);
    } finally {
      _isNavigationInProgress = false;
    }
  }

  Future<void> _performNavigation() async {
    final String? token = await ShPService.getToken();
    final String? roleString = await ShPService.getRole();

    if (!mounted) return;

    // Debug logs
    _logger.d('Token: $token');
    _logger.d('Role: $roleString');

    if (token == null || token.isEmpty) {
      _safeNavigateTo(AppRoutes.chooseLanguage);
      return;
    }

    // Convert role string to enum
    try {
      final role = UserRole.values.firstWhere(
        (e) => e.toString() == roleString,
        orElse: () => UserRole.none,
      );

      _navigateBasedOnRole(role);
    } catch (e) {
      _logger.e('Role conversion error: $e');
      _safeNavigateTo(AppRoutes.chooseLanguage);
    }
  }

  void _navigateBasedOnRole(UserRole role) {
    if (!mounted) return;

    switch (role) {
      case UserRole.user:
        _safeNavigateTo(AppRoutes.home);
        break;
      case UserRole.owner:
        _safeNavigateTo(AppRoutes.ownerDashboard);
        break;
      case UserRole.none:
        _safeNavigateTo(AppRoutes.chooseLanguage);
        break;
    }
  }

  void _safeNavigateTo(String routeName) {
    if (!mounted) return;
    context.goNamed(routeName);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: const Image(
              image: AssetImage(AppIcons.splashScreen),
              fit: BoxFit.cover,
            ),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  context.lan.appName,
                  style: TextStyle(
                    color: AppColors.main,
                    fontWeight: FontWeight.w700,
                    fontSize: 40,
                  ),
                ),
                const Text(
                  "Futbol maydonlarini qidirish ilovasi",
                  style: TextStyle(
                    color: AppColors.secondary,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 20),
                Lottie.asset(
                  AppIcons.downloadLottie,
                  fit: BoxFit.fill,
                  height: 90,
                ),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
