import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_uz.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
    Locale('uz')
  ];

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose language'**
  String get chooseLanguage;

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Maydon Go'**
  String get appName;

  /// No description provided for @uzbek.
  ///
  /// In en, this message translates to:
  /// **'Uzbek'**
  String get uzbek;

  /// No description provided for @russian.
  ///
  /// In en, this message translates to:
  /// **'Russian'**
  String get russian;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @continueBt.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueBt;

  /// No description provided for @roleUserTitle.
  ///
  /// In en, this message translates to:
  /// **'Find a Field'**
  String get roleUserTitle;

  /// No description provided for @roleUserSubTitle.
  ///
  /// In en, this message translates to:
  /// **'I want to search for a field'**
  String get roleUserSubTitle;

  /// No description provided for @roleOwnerTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter a Field'**
  String get roleOwnerTitle;

  /// No description provided for @roleOwnerSubTitle.
  ///
  /// In en, this message translates to:
  /// **'I want to enter a field'**
  String get roleOwnerSubTitle;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @firstName.
  ///
  /// In en, this message translates to:
  /// **'First Name'**
  String get firstName;

  /// No description provided for @lastName.
  ///
  /// In en, this message translates to:
  /// **'Last Name'**
  String get lastName;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phone;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @signupSuccess.
  ///
  /// In en, this message translates to:
  /// **'Signup Successful!'**
  String get signupSuccess;

  /// No description provided for @phoneFormatError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid phone number format.'**
  String get phoneFormatError;

  /// No description provided for @passwordMinLengthError.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters long!'**
  String get passwordMinLengthError;

  /// No description provided for @passwordMatchError.
  ///
  /// In en, this message translates to:
  /// **'Passwords must match!'**
  String get passwordMatchError;

  /// No description provided for @firstNameError.
  ///
  /// In en, this message translates to:
  /// **'Please enter your first name!'**
  String get firstNameError;

  /// No description provided for @lastNameError.
  ///
  /// In en, this message translates to:
  /// **'Please enter your last name!'**
  String get lastNameError;

  /// No description provided for @phoneError.
  ///
  /// In en, this message translates to:
  /// **'Please enter your phone number!'**
  String get phoneError;

  /// No description provided for @passwordError.
  ///
  /// In en, this message translates to:
  /// **'Please create a password'**
  String get passwordError;

  /// No description provided for @confirmPasswordError.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password!'**
  String get confirmPasswordError;

  /// No description provided for @signupInProgress.
  ///
  /// In en, this message translates to:
  /// **'Signup in progress...'**
  String get signupInProgress;

  /// No description provided for @signupButtonText.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signupButtonText;

  /// No description provided for @loginPasswordEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please enter the password'**
  String get loginPasswordEmpty;

  /// No description provided for @otp_verification_title.
  ///
  /// In en, this message translates to:
  /// **'OTP Verification'**
  String get otp_verification_title;

  /// No description provided for @otp_verification_subtitle.
  ///
  /// In en, this message translates to:
  /// **'We sent an OTP code to your phone number --- --- ---99. Enter the OTP code below to continue.'**
  String otp_verification_subtitle(Object last2numbers);

  /// No description provided for @otp_verification_resend_timer.
  ///
  /// In en, this message translates to:
  /// **'You can resend the code in {remaining_seconds} seconds'**
  String otp_verification_resend_timer(Object remaining_seconds);

  /// No description provided for @otp_verification_button.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get otp_verification_button;

  /// No description provided for @forgot_password.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get forgot_password;

  /// No description provided for @resend_code.
  ///
  /// In en, this message translates to:
  /// **'Resend Code'**
  String get resend_code;

  /// No description provided for @stadiums.
  ///
  /// In en, this message translates to:
  /// **'Stadiums'**
  String get stadiums;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @myClub.
  ///
  /// In en, this message translates to:
  /// **'My Club'**
  String get myClub;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @all_stadiums.
  ///
  /// In en, this message translates to:
  /// **'All stadiums'**
  String get all_stadiums;

  /// No description provided for @search_placeholder.
  ///
  /// In en, this message translates to:
  /// **'Stadium name'**
  String get search_placeholder;

  /// No description provided for @rating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get rating;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// No description provided for @empty_slots.
  ///
  /// In en, this message translates to:
  /// **'Today\'s available slots'**
  String get empty_slots;

  /// No description provided for @all_slots_booked.
  ///
  /// In en, this message translates to:
  /// **'All slots are booked'**
  String get all_slots_booked;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No data available'**
  String get noData;

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Fields'**
  String get appTitle;

  /// No description provided for @noFieldsFound.
  ///
  /// In en, this message translates to:
  /// **'No fields found'**
  String get noFieldsFound;

  /// No description provided for @addField.
  ///
  /// In en, this message translates to:
  /// **'Add field'**
  String get addField;

  /// No description provided for @dataLoadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load data'**
  String get dataLoadError;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @booked.
  ///
  /// In en, this message translates to:
  /// **'Booked'**
  String get booked;

  /// No description provided for @available.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get available;

  /// No description provided for @manage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get manage;

  /// No description provided for @unknownField.
  ///
  /// In en, this message translates to:
  /// **'Unknown field'**
  String get unknownField;

  /// No description provided for @addStadiumTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Stadium'**
  String get addStadiumTitle;

  /// No description provided for @stadiumAddedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Stadium added successfully!'**
  String get stadiumAddedSuccess;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @nameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Novza Stadium'**
  String get nameHint;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get nameRequired;

  /// No description provided for @descriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get descriptionLabel;

  /// No description provided for @descriptionHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., A stadium with all amenities'**
  String get descriptionHint;

  /// No description provided for @descriptionRequired.
  ///
  /// In en, this message translates to:
  /// **'Description is required'**
  String get descriptionRequired;

  /// No description provided for @priceLabel.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get priceLabel;

  /// No description provided for @priceHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., 200,000 UZS'**
  String get priceHint;

  /// No description provided for @priceRequired.
  ///
  /// In en, this message translates to:
  /// **'Price is required'**
  String get priceRequired;

  /// No description provided for @stadiumCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Stadium count'**
  String get stadiumCountLabel;

  /// No description provided for @stadiumCountHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Number of side-by-side stadiums'**
  String get stadiumCountHint;

  /// No description provided for @stadiumCountRequired.
  ///
  /// In en, this message translates to:
  /// **'Count must be greater than 0'**
  String get stadiumCountRequired;

  /// No description provided for @selectLocation.
  ///
  /// In en, this message translates to:
  /// **'Select Location from Google Maps'**
  String get selectLocation;

  /// No description provided for @hasUniforms.
  ///
  /// In en, this message translates to:
  /// **'Uniforms available?'**
  String get hasUniforms;

  /// No description provided for @hasBathroom.
  ///
  /// In en, this message translates to:
  /// **'Bathroom available?'**
  String get hasBathroom;

  /// No description provided for @isIndoor.
  ///
  /// In en, this message translates to:
  /// **'Indoor stadium available?'**
  String get isIndoor;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @submitting.
  ///
  /// In en, this message translates to:
  /// **'Submitting...'**
  String get submitting;

  /// No description provided for @bookingListTitle.
  ///
  /// In en, this message translates to:
  /// **'Booking List'**
  String get bookingListTitle;

  /// No description provided for @noBookingsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No bookings available'**
  String get noBookingsAvailable;

  /// No description provided for @errorOccurred.
  ///
  /// In en, this message translates to:
  /// **'An error occurred'**
  String get errorOccurred;

  /// No description provided for @unknownStadium.
  ///
  /// In en, this message translates to:
  /// **'Unknown stadium'**
  String get unknownStadium;

  /// No description provided for @noNameAvailable.
  ///
  /// In en, this message translates to:
  /// **'No name available'**
  String get noNameAvailable;

  /// No description provided for @call.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get call;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @selectLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Location'**
  String get selectLocationTitle;

  /// No description provided for @confirmLocation.
  ///
  /// In en, this message translates to:
  /// **'Confirm Location'**
  String get confirmLocation;

  /// No description provided for @currentLocation.
  ///
  /// In en, this message translates to:
  /// **'Current Location'**
  String get currentLocation;

  /// No description provided for @loadingLocation.
  ///
  /// In en, this message translates to:
  /// **'Loading location...'**
  String get loadingLocation;

  /// No description provided for @locationError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load location'**
  String get locationError;

  /// No description provided for @bookingsLabel.
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get bookingsLabel;

  /// No description provided for @profileLabel.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileLabel;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @noName.
  ///
  /// In en, this message translates to:
  /// **'No name'**
  String get noName;

  /// No description provided for @notification.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get notification;

  /// No description provided for @subscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get subscription;

  /// No description provided for @addImage.
  ///
  /// In en, this message translates to:
  /// **'Add image'**
  String get addImage;

  /// No description provided for @aboutApp.
  ///
  /// In en, this message translates to:
  /// **'About app'**
  String get aboutApp;

  /// No description provided for @imagesUploadedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Images uploaded successfully!'**
  String get imagesUploadedSuccess;

  /// No description provided for @imageUploadError.
  ///
  /// In en, this message translates to:
  /// **'Error uploading images: {error}'**
  String imageUploadError(Object error);

  /// No description provided for @noImagesSelected.
  ///
  /// In en, this message translates to:
  /// **'No images selected'**
  String get noImagesSelected;

  /// No description provided for @subscriptionPackages.
  ///
  /// In en, this message translates to:
  /// **'Subscription Packages'**
  String get subscriptionPackages;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @inactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactive;

  /// Message shown when a subscription is selected
  ///
  /// In en, this message translates to:
  /// **'You have selected the {price} subscription!'**
  String subscriptionSelected(String price);

  /// No description provided for @errorLoading.
  ///
  /// In en, this message translates to:
  /// **'Error loading subscriptions'**
  String get errorLoading;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @noBookings.
  ///
  /// In en, this message translates to:
  /// **'No bookings available on the selected day'**
  String get noBookings;

  /// No description provided for @client.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get client;

  /// No description provided for @bookingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Substadium Bookings'**
  String get bookingsTitle;

  /// No description provided for @noMessages.
  ///
  /// In en, this message translates to:
  /// **'You don’t have any messages yet.'**
  String get noMessages;

  /// No description provided for @changeWallpaper.
  ///
  /// In en, this message translates to:
  /// **'Change Wallpaper'**
  String get changeWallpaper;

  /// No description provided for @removeFriend.
  ///
  /// In en, this message translates to:
  /// **'Remove Friend'**
  String get removeFriend;

  /// No description provided for @historyClear.
  ///
  /// In en, this message translates to:
  /// **'Clear History'**
  String get historyClear;

  /// No description provided for @lastSeenRecently.
  ///
  /// In en, this message translates to:
  /// **'last seen recently'**
  String get lastSeenRecently;

  /// No description provided for @leaveClubQuestion.
  ///
  /// In en, this message translates to:
  /// **'Do you want to leave the club?'**
  String get leaveClubQuestion;

  /// No description provided for @leaveClubWarning.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone.'**
  String get leaveClubWarning;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @leave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leave;

  /// No description provided for @selectPlayer.
  ///
  /// In en, this message translates to:
  /// **'Select player for {position}'**
  String selectPlayer(Object position);

  /// No description provided for @errorText.
  ///
  /// In en, this message translates to:
  /// **'Error: {errorMessage}'**
  String errorText(Object errorMessage);

  /// No description provided for @noFriendsLeft.
  ///
  /// In en, this message translates to:
  /// **'No friends left to add to the team'**
  String get noFriendsLeft;

  /// No description provided for @clubMembers.
  ///
  /// In en, this message translates to:
  /// **'Club members'**
  String get clubMembers;

  /// No description provided for @noMembers.
  ///
  /// In en, this message translates to:
  /// **'No members available yet'**
  String get noMembers;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @removeMember.
  ///
  /// In en, this message translates to:
  /// **'Remove member'**
  String get removeMember;

  /// No description provided for @removeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to remove {username} from your team?'**
  String removeConfirm(Object username);

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @createNewClub.
  ///
  /// In en, this message translates to:
  /// **'Create New Club'**
  String get createNewClub;

  /// No description provided for @clubName.
  ///
  /// In en, this message translates to:
  /// **'Club Name'**
  String get clubName;

  /// No description provided for @pleaseEnterClubName.
  ///
  /// In en, this message translates to:
  /// **'Please enter club name'**
  String get pleaseEnterClubName;

  /// No description provided for @nameTooShort.
  ///
  /// In en, this message translates to:
  /// **'Name too short (min 3 chars)'**
  String get nameTooShort;

  /// No description provided for @yourPosition.
  ///
  /// In en, this message translates to:
  /// **'Your Position'**
  String get yourPosition;

  /// No description provided for @selectYourPosition.
  ///
  /// In en, this message translates to:
  /// **'Select your position'**
  String get selectYourPosition;

  /// No description provided for @createClub.
  ///
  /// In en, this message translates to:
  /// **'CREATE CLUB'**
  String get createClub;

  /// No description provided for @noClubsYet.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have any clubs yet\nCreate a new club'**
  String get noClubsYet;

  /// No description provided for @bookings.
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get bookings;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @tournament.
  ///
  /// In en, this message translates to:
  /// **'Tournaments'**
  String get tournament;

  /// No description provided for @quizzes.
  ///
  /// In en, this message translates to:
  /// **'Quizzes'**
  String get quizzes;

  /// No description provided for @donation.
  ///
  /// In en, this message translates to:
  /// **'Donation'**
  String get donation;

  /// No description provided for @findTeam.
  ///
  /// In en, this message translates to:
  /// **'Find a team for the game'**
  String get findTeam;

  /// No description provided for @contact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contact;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @logoutConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Logout Confirmation'**
  String get logoutConfirmation;

  /// No description provided for @logoutQuestion.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout from your account?'**
  String get logoutQuestion;

  /// No description provided for @logoutBtn.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logoutBtn;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming Soon'**
  String get comingSoon;

  /// No description provided for @comingSoonDescription.
  ///
  /// In en, this message translates to:
  /// **'This feature will be available soon.'**
  String get comingSoonDescription;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @supportUs.
  ///
  /// In en, this message translates to:
  /// **'Support Us!'**
  String get supportUs;

  /// No description provided for @donationHelps.
  ///
  /// In en, this message translates to:
  /// **'Your donation helps us keep going.\nThank you!'**
  String get donationHelps;

  /// No description provided for @everyLittleHelps.
  ///
  /// In en, this message translates to:
  /// **'Every little bit helps. Thank you!'**
  String get everyLittleHelps;

  /// No description provided for @cardType.
  ///
  /// In en, this message translates to:
  /// **'Card type: {type}'**
  String cardType(Object type);

  /// No description provided for @aboutAppTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get aboutAppTitle;

  /// No description provided for @rateUs.
  ///
  /// In en, this message translates to:
  /// **'Rate Us'**
  String get rateUs;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'App version {version}'**
  String appVersion(Object version);

  /// No description provided for @bronLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'You have exceeded the limit!'**
  String get bronLimitTitle;

  /// No description provided for @bronLimitDescription.
  ///
  /// In en, this message translates to:
  /// **'You are booking too many stadium slots. If this continues, your account may be temporarily blocked.'**
  String get bronLimitDescription;

  /// No description provided for @bronLimitButton.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get bronLimitButton;

  /// No description provided for @successTitle.
  ///
  /// In en, this message translates to:
  /// **'Booking Successful!'**
  String get successTitle;

  /// No description provided for @successMessage.
  ///
  /// In en, this message translates to:
  /// **'You have successfully booked the stadium.\nGood luck in the game! ⚽'**
  String get successMessage;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ru', 'uz'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
    case 'uz':
      return AppLocalizationsUz();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
