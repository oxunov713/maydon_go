import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logger/logger.dart';
import 'package:maydon_go/src/common/service/api/api_client.dart';
import 'package:maydon_go/src/common/service/shared_preference_service.dart';
import '../../../common/service/api/auth_service.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final apiService = AuthService(ApiClient().dio);

  AuthCubit() : super(AuthInitial());

  // 📌 1️⃣ ROLE SELECTION (Foydalanuvchi rolini tanlash)
  UserRole selectedRole = UserRole.none;

  void onRoleSelect(UserRole role) async {
    selectedRole = role;
    await ShPService.saveRole(role);
    emit(AuthRoleSelected(selectedRole));
  }

  String _chosenRole() {
    return (selectedRole == UserRole.user) ? "CLIENT" : "OWNER";
  }

  bool isContinueButtonEnabled() {
    return selectedRole != UserRole.none;
  }

  // 📌 2️⃣ PASSWORD TOGGLE (Parolni ko'rsatish yoki yashirish)
  bool obscurePassword = true;
  bool obscureConfirmPassword = true;
  bool obscureLoginPassword = true;

  void togglePassword({required int type}) {
    if (type == 1) obscurePassword = !obscurePassword;
    if (type == 2) obscureConfirmPassword = !obscureConfirmPassword;
    if (type == 3) obscureLoginPassword = !obscureLoginPassword;

    emit(AuthPasswordToggled(
      isPasswordVisible: obscurePassword,
      isConfirmPasswordVisible: obscureConfirmPassword,
      isLoginPasswordVisible: obscureLoginPassword,
    ));
  }

  // 📌 3️⃣ SIGN UP (Ro'yxatdan o'tish)
  bool isLoadingSignUp = false;

  Future<void> signUp({
    required String name,
    required String phone,
    required String password,
    required String language,
  }) async {
    isLoadingSignUp = true;
    emit(AuthLoading());
    try {
      final response = await apiService.signUp(
        name: name,
        phoneNumber: phone,
        password: password,
        role: _chosenRole(),
      );

      Logger().d('SignUp Response: $response');
      Logger().d('Response Type: ${response.runtimeType}');

      // Response null check
      if (response == null) {
        emit(AuthError('Server response is empty'));
        return;
      }

      // Response type check va parsing
      Map<String, dynamic> responseData;
      if (response is Map<String, dynamic>) {
        responseData = response;
      } else if (response is Map) {
        responseData = Map<String, dynamic>.from(response);
      } else {
        Logger().e('Unexpected response type: ${response.runtimeType}');
        emit(AuthError('Invalid server response format'));
        return;
      }

      // Token check
      if (responseData.containsKey('token') &&
          responseData['token'] != null &&
          responseData['token'].toString().isNotEmpty) {

        Logger().d('SignUp successful with token: ${responseData['token']}');
        emit(AuthSignUpSuccess());

      } else {
        // Error message parsing
        String errorMessage = 'Registration failed';

        if (responseData.containsKey('message') && responseData['message'] != null) {
          errorMessage = responseData['message'].toString();
        } else if (responseData.containsKey('error') && responseData['error'] != null) {
          errorMessage = responseData['error'].toString();
        }

        Logger().e('SignUp failed: $errorMessage');
        emit(AuthError(errorMessage));
      }

    } catch (e, stackTrace) {
      Logger().e('SignUp Exception: $e');
      Logger().e('Stack Trace: $stackTrace');

      String errorMessage = 'Registration failed. Please try again.';

      // Specific error handling
      if (e.toString().contains('SocketException') ||
          e.toString().contains('TimeoutException')) {
        errorMessage = 'Connection failed. Check your internet connection.';
      } else if (e.toString().contains('FormatException')) {
        errorMessage = 'Invalid server response format.';
      } else if (e.toString().contains('400')) {
        errorMessage = 'Invalid registration data. Please check your information.';
      } else if (e.toString().contains('409')) {
        errorMessage = 'Phone number already exists. Please use a different number.';
      } else if (e.toString().contains('500')) {
        errorMessage = 'Server error. Please try again later.';
      }

      emit(AuthError(errorMessage));
    } finally {
      isLoadingSignUp = false;
    }
  }

  // 📌 4️⃣ LOGIN (Tizimga kirish)
  bool isLoadingLogIn = false;

  Future<void> login({
    required String phone,
    required String password,
  }) async {
    isLoadingLogIn = true;
    emit(AuthLoading());

    try {
      final response = await apiService.login(
        phoneNumber: phone,
        password: password,
      );

      Logger().d('Login Response: $response');
      Logger().d('Response Type: ${response.runtimeType}');

      // Response null check
      if (response == null) {
        emit(AuthError('Server response is empty'));
        return;
      }

      // Response type check va parsing
      Map<String, dynamic> responseData;
      if (response is Map<String, dynamic>) {
        responseData = response;
      } else if (response is Map) {
        responseData = Map<String, dynamic>.from(response);
      } else {
        Logger().e('Unexpected response type: ${response.runtimeType}');
        emit(AuthError('Invalid server response format'));
        return;
      }

      // Token va user check
      if (responseData.containsKey('token') &&
          responseData['token'] != null &&
          responseData['token'].toString().isNotEmpty &&
          responseData.containsKey('user') &&
          responseData['user'] != null) {

        final userData = responseData['user'];
        Logger().d('User data: $userData');

        // Role parsing
        if (userData is Map && userData.containsKey('role')) {
          final userRole = userData['role'].toString();

          if (userRole == "OWNER") {
            selectedRole = UserRole.owner;
            onRoleSelect(UserRole.owner);
          } else if (userRole == "CLIENT") {
            selectedRole = UserRole.user;
            onRoleSelect(UserRole.user);
          } else {
            Logger().w('Unknown user role: $userRole');
            selectedRole = UserRole.user; // Default role
            onRoleSelect(UserRole.user);
          }

          Logger().d('Selected Role: $selectedRole');
          emit(AuthLoginSuccess());

        } else {
          Logger().e('User role not found in response');
          emit(AuthError('User role information is missing'));
        }

      } else {
        // Error message parsing
        String errorMessage = 'Login failed';

        if (responseData.containsKey('message') && responseData['message'] != null) {
          errorMessage = responseData['message'].toString();
        } else if (responseData.containsKey('error') && responseData['error'] != null) {
          errorMessage = responseData['error'].toString();
        }

        Logger().e('Login failed: $errorMessage');
        emit(AuthError(errorMessage));
      }

    } catch (e, stackTrace) {
      Logger().e('Login Exception: $e');
      Logger().e('Stack Trace: $stackTrace');

      String errorMessage = 'Login failed. Please try again.';

      // Specific error handling
      if (e.toString().contains('SocketException') ||
          e.toString().contains('TimeoutException')) {
        errorMessage = 'Connection failed. Check your internet connection.';
      } else if (e.toString().contains('FormatException')) {
        errorMessage = 'Invalid server response format.';
      } else if (e.toString().contains('401')) {
        errorMessage = 'Incorrect phone number or password.';
      } else if (e.toString().contains('404')) {
        errorMessage = 'User not found. Please register first.';
      } else if (e.toString().contains('500')) {
        errorMessage = 'Server error. Please try again later.';
      }

      emit(AuthError(errorMessage));
    } finally {
      isLoadingLogIn = false;
    }
  }

  // 📌 5️⃣ SMS CODE VERIFY (SMS kodni tekshirish va taymer)
  Timer? _timer; // Timer ni nullable qilamiz
  int remainingSeconds = 60;
  bool isResendEnabled = false;

  void startTimer() {
    _timer?.cancel();

    remainingSeconds = 60;
    isResendEnabled = false;
    emit(AuthTimerUpdated(remainingSeconds, isResendEnabled));

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingSeconds > 0) {
        remainingSeconds--;
        emit(AuthTimerUpdated(remainingSeconds, isResendEnabled));
      } else {
        isResendEnabled = true;
        _timer?.cancel();
        emit(AuthTimerUpdated(remainingSeconds, isResendEnabled));
      }
    });
  }

  void resendCode() {
    if (isResendEnabled) {
      startTimer(); // Timer ni qayta boshlash
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel(); // Timer ni to'xtatish
    return super.close();
  }

  // 📌 6️⃣ SMS CODE LENGTH CHECK (SMS kod tugmasini yoqish)
  bool isSmsCodeValid = false;
  final int smsCodeLength = 6;

  void validateSmsCode(String smsCode) {
    isSmsCodeValid = smsCode.length == smsCodeLength;
    emit(AuthSmsCodeUpdated(isSmsCodeValid));
  }
}