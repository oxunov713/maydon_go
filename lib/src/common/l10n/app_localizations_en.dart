// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get chooseLanguage => 'Choose language';

  @override
  String get appName => 'Maydon Go';

  @override
  String get uzbek => 'Uzbek';

  @override
  String get russian => 'Russian';

  @override
  String get english => 'English';

  @override
  String get continueBt => 'Continue';

  @override
  String get roleUserTitle => 'Find a Field';

  @override
  String get roleUserSubTitle => 'I want to search for a field';

  @override
  String get roleOwnerTitle => 'Enter a Field';

  @override
  String get roleOwnerSubTitle => 'I want to enter a field';

  @override
  String get signUp => 'Sign Up';

  @override
  String get login => 'Login';

  @override
  String get firstName => 'First Name';

  @override
  String get lastName => 'Last Name';

  @override
  String get phone => 'Phone number';

  @override
  String get password => 'Password';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get signupSuccess => 'Signup Successful!';

  @override
  String get phoneFormatError => 'Please enter a valid phone number format.';

  @override
  String get passwordMinLengthError =>
      'Password must be at least 6 characters long!';

  @override
  String get passwordMatchError => 'Passwords must match!';

  @override
  String get firstNameError => 'Please enter your first name!';

  @override
  String get lastNameError => 'Please enter your last name!';

  @override
  String get phoneError => 'Please enter your phone number!';

  @override
  String get passwordError => 'Please create a password';

  @override
  String get confirmPasswordError => 'Please confirm your password!';

  @override
  String get signupInProgress => 'Signup in progress...';

  @override
  String get signupButtonText => 'Sign Up';

  @override
  String get loginPasswordEmpty => 'Please enter the password';

  @override
  String get otp_verification_title => 'OTP Verification';

  @override
  String otp_verification_subtitle(Object last2numbers) {
    return 'We sent an OTP code to your phone number --- --- ---99. Enter the OTP code below to continue.';
  }

  @override
  String otp_verification_resend_timer(Object remaining_seconds) {
    return 'You can resend the code in $remaining_seconds seconds';
  }

  @override
  String get otp_verification_button => 'Verify';

  @override
  String get forgot_password => 'Forgot your password?';

  @override
  String get resend_code => 'Resend Code';

  @override
  String get stadiums => 'Stadiums';

  @override
  String get saved => 'Saved';

  @override
  String get myClub => 'My Club';

  @override
  String get profile => 'Profile';

  @override
  String get all_stadiums => 'All stadiums';

  @override
  String get search_placeholder => 'Stadium name';

  @override
  String get rating => 'Rating';

  @override
  String get price => 'Price';

  @override
  String get empty_slots => 'Today\'s available slots';

  @override
  String get all_slots_booked => 'All slots are booked';

  @override
  String get location => 'Location';

  @override
  String get noData => 'No data available';

  @override
  String get appTitle => 'Fields';

  @override
  String get noFieldsFound => 'No fields found';

  @override
  String get addField => 'Add field';

  @override
  String get dataLoadError => 'Failed to load data';

  @override
  String get retry => 'Retry';

  @override
  String get booked => 'Booked';

  @override
  String get available => 'Available';

  @override
  String get manage => 'Manage';

  @override
  String get unknownField => 'Unknown field';

  @override
  String get addStadiumTitle => 'Add Stadium';

  @override
  String get stadiumAddedSuccess => 'Stadium added successfully!';

  @override
  String get nameLabel => 'Name';

  @override
  String get nameHint => 'e.g., Novza Stadium';

  @override
  String get nameRequired => 'Name is required';

  @override
  String get descriptionLabel => 'Description';

  @override
  String get descriptionHint => 'e.g., A stadium with all amenities';

  @override
  String get descriptionRequired => 'Description is required';

  @override
  String get priceLabel => 'Price';

  @override
  String get priceHint => 'e.g., 200,000 UZS';

  @override
  String get priceRequired => 'Price is required';

  @override
  String get stadiumCountLabel => 'Stadium count';

  @override
  String get stadiumCountHint => 'e.g., Number of side-by-side stadiums';

  @override
  String get stadiumCountRequired => 'Count must be greater than 0';

  @override
  String get selectLocation => 'Select Location from Google Maps';

  @override
  String get hasUniforms => 'Uniforms available?';

  @override
  String get hasBathroom => 'Bathroom available?';

  @override
  String get isIndoor => 'Indoor stadium available?';

  @override
  String get submit => 'Submit';

  @override
  String get submitting => 'Submitting...';

  @override
  String get bookingListTitle => 'Booking List';

  @override
  String get noBookingsAvailable => 'No bookings available';

  @override
  String get errorOccurred => 'An error occurred';

  @override
  String get unknownStadium => 'Unknown stadium';

  @override
  String get noNameAvailable => 'No name available';

  @override
  String get call => 'Call';

  @override
  String get close => 'Close';

  @override
  String get selectLocationTitle => 'Select Location';

  @override
  String get confirmLocation => 'Confirm Location';

  @override
  String get currentLocation => 'Current Location';

  @override
  String get loadingLocation => 'Loading location...';

  @override
  String get locationError => 'Failed to load location';

  @override
  String get bookingsLabel => 'Bookings';

  @override
  String get profileLabel => 'Profile';

  @override
  String get profileTitle => 'Profile';

  @override
  String get noName => 'No name';

  @override
  String get notification => 'Notification';

  @override
  String get subscription => 'Subscription';

  @override
  String get addImage => 'Add image';

  @override
  String get aboutApp => 'About app';

  @override
  String get imagesUploadedSuccess => 'Images uploaded successfully!';

  @override
  String imageUploadError(Object error) {
    return 'Error uploading images: $error';
  }

  @override
  String get noImagesSelected => 'No images selected';

  @override
  String get subscriptionPackages => 'Subscription Packages';

  @override
  String get active => 'Active';

  @override
  String get inactive => 'Inactive';

  @override
  String subscriptionSelected(String price) {
    return 'You have selected the $price subscription!';
  }

  @override
  String get errorLoading => 'Error loading subscriptions';

  @override
  String get loading => 'Loading...';

  @override
  String get noBookings => 'No bookings available on the selected day';

  @override
  String get client => 'Client';

  @override
  String get bookingsTitle => 'Substadium Bookings';

  @override
  String get noMessages => 'You don’t have any messages yet.';

  @override
  String get changeWallpaper => 'Change Wallpaper';

  @override
  String get removeFriend => 'Remove Friend';

  @override
  String get historyClear => 'Clear History';

  @override
  String get lastSeenRecently => 'last seen recently';

  @override
  String get leaveClubQuestion => 'Do you want to leave the club?';

  @override
  String get leaveClubWarning => 'This action cannot be undone.';

  @override
  String get cancel => 'Cancel';

  @override
  String get leave => 'Leave';

  @override
  String selectPlayer(Object position) {
    return 'Select player for $position';
  }

  @override
  String errorText(Object errorMessage) {
    return 'Error: $errorMessage';
  }

  @override
  String get noFriendsLeft => 'No friends left to add to the team';

  @override
  String get clubMembers => 'Club members';

  @override
  String get noMembers => 'No members available yet';

  @override
  String get you => 'You';

  @override
  String get removeMember => 'Remove member';

  @override
  String removeConfirm(Object username) {
    return 'Are you sure you want to remove $username from your team?';
  }

  @override
  String get delete => 'Delete';

  @override
  String get createNewClub => 'Create New Club';

  @override
  String get clubName => 'Club Name';

  @override
  String get pleaseEnterClubName => 'Please enter club name';

  @override
  String get nameTooShort => 'Name too short (min 3 chars)';

  @override
  String get yourPosition => 'Your Position';

  @override
  String get selectYourPosition => 'Select your position';

  @override
  String get createClub => 'CREATE CLUB';

  @override
  String get noClubsYet => 'You don\'t have any clubs yet\nCreate a new club';

  @override
  String get bookings => 'Bookings';

  @override
  String get history => 'History';

  @override
  String get tournament => 'Tournaments';

  @override
  String get quizzes => 'Quizzes';

  @override
  String get donation => 'Donation';

  @override
  String get findTeam => 'Find a team for the game';

  @override
  String get contact => 'Contact';

  @override
  String get logout => 'Logout';

  @override
  String get logoutConfirmation => 'Logout Confirmation';

  @override
  String get logoutQuestion =>
      'Are you sure you want to logout from your account?';

  @override
  String get logoutBtn => 'Logout';

  @override
  String get comingSoon => 'Coming Soon';

  @override
  String get comingSoonDescription => 'This feature will be available soon.';

  @override
  String get ok => 'OK';

  @override
  String get supportUs => 'Support Us!';

  @override
  String get donationHelps => 'Your donation helps us keep going.\nThank you!';

  @override
  String get everyLittleHelps => 'Every little bit helps. Thank you!';

  @override
  String cardType(Object type) {
    return 'Card type: $type';
  }

  @override
  String get aboutAppTitle => 'Contact Us';

  @override
  String get rateUs => 'Rate Us';

  @override
  String appVersion(Object version) {
    return 'App version $version';
  }

  @override
  String get bronLimitTitle => 'You have exceeded the limit!';

  @override
  String get bronLimitDescription =>
      'You are booking too many stadium slots. If this continues, your account may be temporarily blocked.';

  @override
  String get bronLimitButton => 'Got it';

  @override
  String get successTitle => 'Booking Successful!';

  @override
  String get successMessage =>
      'You have successfully booked the stadium.\nGood luck in the game! ⚽';
}
