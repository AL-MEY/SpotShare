///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:slang/generated.dart';
import 'strings.g.dart';

// Path: <root>
class TranslationsEn extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsEn({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.en,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <en>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	@override dynamic operator[](String key) => _meta.getTranslation(key) ?? super[key];

	late final TranslationsEn _root = this; // ignore: unused_field

	@override 
	TranslationsEn $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsEn(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$app$en app = _Translations$app$en._(_root);
	@override late final _Translations$welcome$en welcome = _Translations$welcome$en._(_root);
	@override late final _Translations$auth$en auth = _Translations$auth$en._(_root);
	@override late final _Translations$forgotPassword$en forgotPassword = _Translations$forgotPassword$en._(_root);
	@override late final _Translations$onboarding$en onboarding = _Translations$onboarding$en._(_root);
	@override late final _Translations$profile$en profile = _Translations$profile$en._(_root);
	@override late final _Translations$settings$en settings = _Translations$settings$en._(_root);
	@override late final _Translations$common$en common = _Translations$common$en._(_root);
	@override late final _Translations$errors$en errors = _Translations$errors$en._(_root);
	@override late final _Translations$map$en map = _Translations$map$en._(_root);
	@override late final _Translations$feed$en feed = _Translations$feed$en._(_root);
	@override late final _Translations$spot$en spot = _Translations$spot$en._(_root);
	@override late final _Translations$network$en network = _Translations$network$en._(_root);
	@override late final _Translations$spotEditor$en spotEditor = _Translations$spotEditor$en._(_root);
	@override late final _Translations$share$en share = _Translations$share$en._(_root);
}

// Path: app
class _Translations$app$en extends Translations$app$fr {
	_Translations$app$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'SpotShare';
}

// Path: welcome
class _Translations$welcome$en extends Translations$welcome$fr {
	_Translations$welcome$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'The spots only locals know about.';
	@override String get tagline => 'Discover, share and keep your favourite places on a single map.';
	@override String get start => 'Get started';
	@override String get sampleViewpoint => 'Riverside Lookout';
	@override String get sampleCafe => 'Tanners’ Café';
	@override String cardReviews({required Object rating, required Object n}) => '${rating} · ${n} reviews';
}

// Path: auth
class _Translations$auth$en extends Translations$auth$fr {
	_Translations$auth$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get back => 'Back';
	@override String get email => 'Email';
	@override String get emailHint => 'camille@example.com';
	@override String get passwordHint => '••••••••';
	@override String get password => 'Password';
	@override String get showPassword => 'Show password';
	@override String get hidePassword => 'Hide password';
	@override String get invalidEmail => 'Enter a valid email.';
	@override String get passwordRequired => 'Enter your password.';
	@override String get continueWithGoogle => 'Continue with Google';
	@override String get or => 'or';
	@override late final _Translations$auth$emailStep$en emailStep = _Translations$auth$emailStep$en._(_root);
	@override late final _Translations$auth$passwordStep$en passwordStep = _Translations$auth$passwordStep$en._(_root);
	@override late final _Translations$auth$requirements$en requirements = _Translations$auth$requirements$en._(_root);
}

// Path: forgotPassword
class _Translations$forgotPassword$en extends Translations$forgotPassword$fr {
	_Translations$forgotPassword$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Forgot password';
	@override String get hint => 'Enter your email and we’ll send you a link to choose a new password.';
	@override String get submit => 'Send the link';
	@override String get sent => 'If an account exists for this email, a link has just been sent.';
}

// Path: onboarding
class _Translations$onboarding$en extends Translations$onboarding$fr {
	_Translations$onboarding$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get header => 'Welcome!';
	@override String get skip => 'Skip';
	@override late final _Translations$onboarding$steps$en steps = _Translations$onboarding$steps$en._(_root);
	@override late final _Translations$onboarding$tastes$en tastes = _Translations$onboarding$tastes$en._(_root);
	@override late final _Translations$onboarding$location$en location = _Translations$onboarding$location$en._(_root);
}

// Path: profile
class _Translations$profile$en extends Translations$profile$fr {
	_Translations$profile$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get setupTitle => 'What should we call you?';
	@override String get setupHint => 'This is what others will see on your spots.';
	@override String get setupSubmit => 'Continue';
	@override String get displayName => 'First name or nickname';
	@override String get displayNameHint => 'Camille';
	@override String displayNameTooShort({required Object min}) => 'At least ${min} characters.';
	@override String tooLong({required Object max}) => '${max} characters max.';
	@override String get username => 'Username';
	@override String get usernameHint => 'camille.spots';
	@override String usernameInvalid({required Object min, required Object max}) => '${min} to ${max} characters, lowercase letters, digits, dots or underscores.';
	@override String get usernameAvailable => 'Available';
	@override String get usernameTaken => 'Already taken';
	@override String get usernameChecking => 'Checking…';
	@override String get bio => 'Bio';
	@override String get bioHint => 'A few words about you (optional)';
	@override String get addAvatar => 'Add a photo';
	@override String get changeAvatar => 'Change profile photo';
	@override String get signOut => 'Sign out';
	@override String get title => 'Profile';
	@override String get edit => 'Edit profile';
	@override String get save => 'Save';
	@override String get saved => 'Profile saved';
	@override String get settings => 'Settings';
	@override String get close => 'Close';
	@override late final _Translations$profile$stats$en stats = _Translations$profile$stats$en._(_root);
	@override late final _Translations$profile$tabs$en tabs = _Translations$profile$tabs$en._(_root);
	@override late final _Translations$profile$empty$en empty = _Translations$profile$empty$en._(_root);
	@override String get spotsError => 'Couldn’t load the spots.';
	@override String get unavailableSpot => 'Spot unavailable';
}

// Path: settings
class _Translations$settings$en extends Translations$settings$fr {
	_Translations$settings$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Settings';
	@override String get theme => 'Theme';
	@override String get themeSystem => 'System';
	@override String get themeLight => 'Light';
	@override String get themeDark => 'Dark';
	@override String get language => 'Language';
	@override String get languageSystem => 'System';
	@override String get languageFrench => 'Français';
	@override String get languageEnglish => 'English';
	@override String get photoDownload => 'Offline photos';
	@override String get photoDownloadHint => 'Downloads the first photo of the spots saved on your device ahead of time.';
	@override String get photoDownloadWifi => 'Wi-Fi only';
	@override String get photoDownloadAlways => 'Always';
	@override String get photoDownloadNever => 'Never';
	@override String get mapDownload => 'Offline map';
	@override String get mapDownloadHint => 'On Wi-Fi, the map can offer to download the area you are viewing. Nothing is downloaded without your approval.';
	@override String get mapDownloadSuggest => 'Ask me';
	@override String get mapDownloadNever => 'Never';
	@override String get mapZones => 'Downloaded areas';
	@override String get account => 'Account';
	@override String get debug => 'Debug';
	@override String get crashTest => 'Trigger a test error';
	@override String get crashTestDone => 'Test error triggered. Restart the app if the report doesn’t show up in Crashlytics.';
}

// Path: common
class _Translations$common$en extends Translations$common$fr {
	_Translations$common$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get takePhoto => 'Take a photo';
	@override String get chooseFromGallery => 'Choose from gallery';
}

// Path: errors
class _Translations$errors$en extends Translations$errors$fr {
	_Translations$errors$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override late final _Translations$errors$network$en network = _Translations$errors$network$en._(_root);
	@override late final _Translations$errors$notLoaded$en notLoaded = _Translations$errors$notLoaded$en._(_root);
	@override late final _Translations$errors$unauthenticated$en unauthenticated = _Translations$errors$unauthenticated$en._(_root);
	@override late final _Translations$errors$permissionDenied$en permissionDenied = _Translations$errors$permissionDenied$en._(_root);
	@override late final _Translations$errors$notFound$en notFound = _Translations$errors$notFound$en._(_root);
	@override late final _Translations$errors$invalidCredentials$en invalidCredentials = _Translations$errors$invalidCredentials$en._(_root);
	@override late final _Translations$errors$emailAlreadyUsed$en emailAlreadyUsed = _Translations$errors$emailAlreadyUsed$en._(_root);
	@override late final _Translations$errors$usernameTaken$en usernameTaken = _Translations$errors$usernameTaken$en._(_root);
	@override late final _Translations$errors$weakPassword$en weakPassword = _Translations$errors$weakPassword$en._(_root);
	@override late final _Translations$errors$locationDenied$en locationDenied = _Translations$errors$locationDenied$en._(_root);
	@override late final _Translations$errors$locationUnavailable$en locationUnavailable = _Translations$errors$locationUnavailable$en._(_root);
	@override late final _Translations$errors$unknown$en unknown = _Translations$errors$unknown$en._(_root);
	@override String get retry => 'Try again';
	@override String get close => 'Close';
	@override String get backHome => 'Back to home';
}

// Path: map
class _Translations$map$en extends Translations$map$fr {
	_Translations$map$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get searchHint => 'Search a spot, a tag…';
	@override String get all => 'All';
	@override String get recenter => 'Recenter on my position';
	@override String get tab => 'Map';
	@override String get addSpot => 'Add a spot';
	@override String get view2d => '2D';
	@override String get view3d => '3D';
	@override String get switchTo2d => 'Switch to 2D view';
	@override String get switchTo3d => 'Switch to 3D view';
	@override String get profile => 'Profile';
	@override String get feed => 'Feed';
	@override String nearbyCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		zero: 'No spots around you',
		one: '${n} spot around you',
		other: '${n} spots around you',
	);
	@override String areaCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		zero: 'No spots in this area',
		one: '${n} spot in this area',
		other: '${n} spots in this area',
	);
	@override late final _Translations$map$zones$en zones = _Translations$map$zones$en._(_root);
	@override String get noMatch => 'No spot matches your search.';
	@override String cluster({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} grouped spot',
		other: '${n} grouped spots',
	);
	@override late final _Translations$map$place$en place = _Translations$map$place$en._(_root);
	@override String meters({required Object n}) => '${n} m';
	@override String kilometers({required Object n}) => '${n} km';
	@override String get defaultCenter => 'Map centred on Paris until we get your position.';
	@override String get empty => 'No spots around here yet. Add the first one!';
	@override String get noReviews => 'No reviews yet';
	@override String reviewCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} review',
		other: '${n} reviews',
	);
}

// Path: feed
class _Translations$feed$en extends Translations$feed$fr {
	_Translations$feed$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Feed';
	@override late final _Translations$feed$tabs$en tabs = _Translations$feed$tabs$en._(_root);
	@override late final _Translations$feed$zone$en zone = _Translations$feed$zone$en._(_root);
	@override late final _Translations$feed$actions$en actions = _Translations$feed$actions$en._(_root);
	@override late final _Translations$feed$video$en video = _Translations$feed$video$en._(_root);
	@override late final _Translations$feed$media$en media = _Translations$feed$media$en._(_root);
	@override String away({required Object distance}) => '${distance} away';
	@override late final _Translations$feed$empty$en empty = _Translations$feed$empty$en._(_root);
	@override String get choosePlace => 'Pick a place on the map';
}

// Path: spot
class _Translations$spot$en extends Translations$spot$fr {
	_Translations$spot$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get backToMap => 'Back to the map';
	@override late final _Translations$spot$category$en category = _Translations$spot$category$en._(_root);
	@override String get separator => ' · ';
	@override String get noRating => 'No rating yet';
	@override String ratingCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} review',
		other: '${n} reviews',
	);
	@override String by({required Object name}) => 'by ${name}';
	@override String get unknownAuthor => 'Unknown author';
	@override String get copyAddress => 'Copy address';
	@override String get addressCopied => 'Address copied';
	@override String get openPost => 'Open the full-screen post';
	@override String get go => 'Go there';
	@override String goWithTime({required Object n}) => 'Go there · ${n} min';
	@override late final _Translations$spot$favorite$en favorite = _Translations$spot$favorite$en._(_root);
	@override late final _Translations$spot$sections$en sections = _Translations$spot$sections$en._(_root);
	@override late final _Translations$spot$overview$en overview = _Translations$spot$overview$en._(_root);
	@override late final _Translations$spot$place$en place = _Translations$spot$place$en._(_root);
	@override late final _Translations$spot$highlights$en highlights = _Translations$spot$highlights$en._(_root);
	@override String rateTooltip({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Give ${n} star',
		other: 'Give ${n} stars',
	);
	@override late final _Translations$spot$relativeTime$en relativeTime = _Translations$spot$relativeTime$en._(_root);
	@override late final _Translations$spot$reviews$en reviews = _Translations$spot$reviews$en._(_root);
	@override late final _Translations$spot$composer$en composer = _Translations$spot$composer$en._(_root);
	@override late final _Translations$spot$media$en media = _Translations$spot$media$en._(_root);
}

// Path: network
class _Translations$network$en extends Translations$network$fr {
	_Translations$network$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get offline => 'Offline';
}

// Path: spotEditor
class _Translations$spotEditor$en extends Translations$spotEditor$fr {
	_Translations$spotEditor$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get published => 'Spot published!';
	@override String get createTitle => 'New spot';
	@override String get editTitle => 'Edit spot';
	@override String get publish => 'Publish';
	@override String get save => 'Save';
	@override String get close => 'Close without saving';
	@override String get back => 'Back';
	@override String get next => 'Continue';
	@override late final _Translations$spotEditor$steps$en steps = _Translations$spotEditor$steps$en._(_root);
	@override late final _Translations$spotEditor$sections$en sections = _Translations$spotEditor$sections$en._(_root);
	@override late final _Translations$spotEditor$info$en info = _Translations$spotEditor$info$en._(_root);
	@override String get title => 'Title';
	@override String get titleHint => 'The name of the place';
	@override String get description => 'Description';
	@override String get descriptionHint => 'What makes this place special (optional)';
	@override late final _Translations$spotEditor$issues$en issues = _Translations$spotEditor$issues$en._(_root);
	@override late final _Translations$spotEditor$tags$en tags = _Translations$spotEditor$tags$en._(_root);
	@override late final _Translations$spotEditor$discard$en discard = _Translations$spotEditor$discard$en._(_root);
	@override late final _Translations$spotEditor$photos$en photos = _Translations$spotEditor$photos$en._(_root);
	@override late final _Translations$spotEditor$annotation$en annotation = _Translations$spotEditor$annotation$en._(_root);
	@override late final _Translations$spotEditor$location$en location = _Translations$spotEditor$location$en._(_root);
	@override late final _Translations$spotEditor$menu$en menu = _Translations$spotEditor$menu$en._(_root);
	@override late final _Translations$spotEditor$deleteDialog$en deleteDialog = _Translations$spotEditor$deleteDialog$en._(_root);
	@override late final _Translations$spotEditor$offline$en offline = _Translations$spotEditor$offline$en._(_root);
}

// Path: share
class _Translations$share$en extends Translations$share$fr {
	_Translations$share$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get tooltip => 'Share';
	@override String spot({required Object title, required Object url}) => 'Check out ${title} on SpotShare: ${url}';
	@override String profile({required Object name, required Object url}) => 'Check out ${name}\'s profile on SpotShare: ${url}';
	@override String profileUnnamed({required Object url}) => 'Check out this profile on SpotShare: ${url}';
}

// Path: auth.emailStep
class _Translations$auth$emailStep$en extends Translations$auth$emailStep$fr {
	_Translations$auth$emailStep$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Welcome to SpotShare';
	@override String get subtitle => 'Enter your email to sign in or create your account.';
	@override String get submit => 'Continue';
	@override String get legalPrefix => 'By continuing, you accept the ';
	@override String get terms => 'Terms of use';
	@override String get legalMiddle => ' and the ';
	@override String get privacy => 'Privacy policy';
	@override String get legalSuffix => '.';
}

// Path: auth.passwordStep
class _Translations$auth$passwordStep$en extends Translations$auth$passwordStep$fr {
	_Translations$auth$passwordStep$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get edit => 'Edit';
	@override String get forgot => 'Forgot password?';
	@override String get signInTitle => 'Welcome back!';
	@override String get signInSubtitle => 'Enter your password to get back to your spots.';
	@override String get signIn => 'Sign in';
	@override String get signUpTitle => 'Create your account';
	@override String get signUpSubtitle => 'This email is new here. Choose a password to get started.';
	@override String get signUp => 'Create my account';
}

// Path: auth.requirements
class _Translations$auth$requirements$en extends Translations$auth$requirements$fr {
	_Translations$auth$requirements$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String minLength({required Object min}) => 'At least ${min} characters';
	@override String get digit => 'At least one digit';
	@override String get special => 'A special character (optional)';
	@override late final _Translations$auth$requirements$strength$en strength = _Translations$auth$requirements$strength$en._(_root);
}

// Path: onboarding.steps
class _Translations$onboarding$steps$en extends Translations$onboarding$steps$fr {
	_Translations$onboarding$steps$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get label => 'Steps';
	@override String get profile => 'Profile';
	@override String get tastes => 'Tastes';
	@override String get location => 'Location';
}

// Path: onboarding.tastes
class _Translations$onboarding$tastes$en extends Translations$onboarding$tastes$fr {
	_Translations$onboarding$tastes$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'What gets you out?';
	@override String subtitle({required Object min}) => 'Pick at least ${min} themes, we’ll tailor the map for you.';
	@override String get group => 'Themes';
	@override String submit({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		zero: 'Continue',
		one: 'Continue · ${n} theme',
		other: 'Continue · ${n} themes',
	);
}

// Path: onboarding.location
class _Translations$onboarding$location$en extends Translations$onboarding$location$fr {
	_Translations$onboarding$location$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Discover what’s around you';
	@override String get subtitle => 'Turn on location to see spots near you and add new ones in one tap.';
	@override String get enable => 'Turn on location';
	@override String get later => 'Later';
}

// Path: profile.stats
class _Translations$profile$stats$en extends Translations$profile$stats$fr {
	_Translations$profile$stats$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String spots({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Spot',
		other: 'Spots',
	);
	@override String get favorites => 'Favorites received';
	@override String get reviews => 'Reviews received';
}

// Path: profile.tabs
class _Translations$profile$tabs$en extends Translations$profile$tabs$fr {
	_Translations$profile$tabs$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get label => 'Profile content';
	@override String get spots => 'Spots';
	@override String get favorites => 'Favorites';
}

// Path: profile.empty
class _Translations$profile$empty$en extends Translations$profile$empty$fr {
	_Translations$profile$empty$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get mySpots => 'You haven’t shared a spot yet. Tap + to add one.';
	@override String get spots => 'No spot shared yet.';
	@override String get favorites => 'Tap the heart on a spot to find it here.';
}

// Path: errors.network
class _Translations$errors$network$en extends Translations$errors$network$fr {
	_Translations$errors$network$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'No connection';
	@override String get message => 'Can’t connect. Check your network.';
}

// Path: errors.notLoaded
class _Translations$errors$notLoaded$en extends Translations$errors$notLoaded$fr {
	_Translations$errors$notLoaded$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get area => 'You’re offline, no spot from this area is saved on your device.';
	@override String get spots => 'You’re offline, none of these spots are saved on your device.';
	@override String get spot => 'You’re offline, this spot isn’t saved on your device';
}

// Path: errors.unauthenticated
class _Translations$errors$unauthenticated$en extends Translations$errors$unauthenticated$fr {
	_Translations$errors$unauthenticated$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Sign-in required';
	@override String get message => 'Sign in to continue.';
}

// Path: errors.permissionDenied
class _Translations$errors$permissionDenied$en extends Translations$errors$permissionDenied$fr {
	_Translations$errors$permissionDenied$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Not allowed';
	@override String get message => 'You’re not allowed to do this.';
}

// Path: errors.notFound
class _Translations$errors$notFound$en extends Translations$errors$notFound$fr {
	_Translations$errors$notFound$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Not found';
	@override String get message => 'Content not found.';
}

// Path: errors.invalidCredentials
class _Translations$errors$invalidCredentials$en extends Translations$errors$invalidCredentials$fr {
	_Translations$errors$invalidCredentials$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Wrong credentials';
	@override String get message => 'Check your email and password.';
}

// Path: errors.emailAlreadyUsed
class _Translations$errors$emailAlreadyUsed$en extends Translations$errors$emailAlreadyUsed$fr {
	_Translations$errors$emailAlreadyUsed$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Email already in use';
	@override String get message => 'An account already exists with this email. Sign in instead.';
}

// Path: errors.usernameTaken
class _Translations$errors$usernameTaken$en extends Translations$errors$usernameTaken$fr {
	_Translations$errors$usernameTaken$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Username taken';
	@override String get message => 'Someone just picked it. Try another one.';
}

// Path: errors.weakPassword
class _Translations$errors$weakPassword$en extends Translations$errors$weakPassword$fr {
	_Translations$errors$weakPassword$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Password too weak';
	@override String get message => 'At least 8 characters, including a digit.';
}

// Path: errors.locationDenied
class _Translations$errors$locationDenied$en extends Translations$errors$locationDenied$fr {
	_Translations$errors$locationDenied$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Location denied';
	@override String get message => 'Allow location access to see the spots around you.';
}

// Path: errors.locationUnavailable
class _Translations$errors$locationUnavailable$en extends Translations$errors$locationUnavailable$fr {
	_Translations$errors$locationUnavailable$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Position not found';
	@override String get message => 'Can’t get your position. Check that location is turned on.';
}

// Path: errors.unknown
class _Translations$errors$unknown$en extends Translations$errors$unknown$fr {
	_Translations$errors$unknown$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Oops';
	@override String get message => 'Something went wrong. Try again.';
}

// Path: map.zones
class _Translations$map$zones$en extends Translations$map$zones$fr {
	_Translations$map$zones$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get suggest => 'Keep this area offline';
	@override String get sheetTitle => 'Download this area?';
	@override String sheetHint({required Object radius, required Object size}) => 'The map will stay visible without a network up to ${radius} around the point shown. Allow about ${size} MB in a big city, less elsewhere.';
	@override String get mobileData => 'You are not on Wi-Fi, the download will use your mobile data.';
	@override String radius({required Object radius}) => 'Radius: ${radius}';
	@override String get name => 'Area name';
	@override String defaultName({required Object n}) => 'Area ${n}';
	@override String get download => 'Download';
	@override String get neverSuggest => 'Don’t ask again';
	@override String downloading({required Object percent}) => 'Downloading ${percent}%';
	@override String get failed => 'Area not downloaded';
	@override String get done => 'Area saved, visible offline.';
	@override String get empty => 'No downloaded areas.';
	@override String get downloadViewed => 'Download the area shown';
	@override String details({required Object radius, required Object size, required Object date}) => '${radius} · ${size} MB · ${date}';
	@override String delete({required Object name}) => 'Delete ${name}';
	@override String get deleteTitle => 'Delete this area?';
	@override String get deleteMessage => 'You can download it again later.';
	@override String get cancel => 'Cancel';
	@override String get confirmDelete => 'Delete';
}

// Path: map.place
class _Translations$map$place$en extends Translations$map$place$fr {
	_Translations$map$place$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String title({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} spot at this place',
		other: '${n} spots at this place',
	);
	@override String get sort => 'Sort the spots';
	@override String get sortRecent => 'Most recent';
	@override String get sortLiked => 'Most liked';
	@override String get search => 'Search these spots';
	@override String favorites({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		zero: 'No favorites',
		one: '${n} favorite',
		other: '${n} favorites',
	);
}

// Path: feed.tabs
class _Translations$feed$tabs$en extends Translations$feed$tabs$fr {
	_Translations$feed$tabs$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get forYou => 'For you';
	@override String get nearby => 'Nearby';
}

// Path: feed.zone
class _Translations$feed$zone$en extends Translations$feed$zone$fr {
	_Translations$feed$zone$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get aroundMe => 'Around me';
	@override String get chosenPlace => 'Chosen place';
	@override String label({required Object place, required Object radius}) => '${place} · ${radius}';
	@override String get edit => 'Change the feed area';
	@override String get title => 'Feed area';
	@override String get center => 'Area center';
	@override String get radius => 'Radius';
	@override String get pickHint => 'Drag the map to place the center.';
	@override String get done => 'Show spots';
}

// Path: feed.actions
class _Translations$feed$actions$en extends Translations$feed$actions$fr {
	_Translations$feed$actions$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get favoriteAdd => 'Add to favorites';
	@override String get favoriteRemove => 'Remove from favorites';
	@override String get rate => 'Rate';
	@override String get reviews => 'See reviews';
	@override String get go => 'Go';
	@override String get mute => 'Mute';
	@override String get unmute => 'Unmute';
	@override String openSpot({required Object title}) => 'Open spot ${title}';
	@override String get expandDescription => 'Show the full description';
	@override String get collapseDescription => 'Collapse the description';
}

// Path: feed.video
class _Translations$feed$video$en extends Translations$feed$video$fr {
	_Translations$feed$video$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get play => 'Play the video';
	@override String get pause => 'Pause the video';
	@override String get error => 'This video can’t be played.';
}

// Path: feed.media
class _Translations$feed$media$en extends Translations$feed$media$fr {
	_Translations$feed$media$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String position({required Object n, required Object total}) => 'Media ${n} of ${total}';
}

// Path: feed.empty
class _Translations$feed$empty$en extends Translations$feed$empty$fr {
	_Translations$feed$empty$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get forYou => 'No spots yet. Add the first one!';
	@override String get nearby => 'No spots in this area. Widen the radius or pick another place.';
	@override String get category => 'No spots of this category here.';
}

// Path: spot.category
class _Translations$spot$category$en extends Translations$spot$category$fr {
	_Translations$spot$category$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get cafe => 'Café';
	@override String get viewpoint => 'Viewpoint';
	@override String get streetArt => 'Street art';
	@override String get restaurant => 'Restaurant';
	@override String get park => 'Park';
	@override String get other => 'Other';
}

// Path: spot.favorite
class _Translations$spot$favorite$en extends Translations$spot$favorite$fr {
	_Translations$spot$favorite$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get add => 'Add to favorites';
	@override String get remove => 'Remove from favorites';
}

// Path: spot.sections
class _Translations$spot$sections$en extends Translations$spot$sections$fr {
	_Translations$spot$sections$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get overview => 'Overview';
	@override String get place => 'Place';
	@override String get reviews => 'Reviews';
}

// Path: spot.overview
class _Translations$spot$overview$en extends Translations$spot$overview$fr {
	_Translations$spot$overview$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get openPhotos => 'View photos full screen';
	@override String mediaCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '1 / ${n} photo',
		other: '1 / ${n} photos',
	);
	@override String meta({required Object category, required Object distance, required Object minutes}) => '${category} · ${distance} · ${minutes} min';
}

// Path: spot.place
class _Translations$spot$place$en extends Translations$spot$place$fr {
	_Translations$spot$place$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Where it is';
	@override String walk({required Object n}) => '${n} min walk';
	@override String fromYou({required Object distance}) => '${distance} from you';
	@override String otherModes({required Object bike, required Object car}) => '${bike} min by bike · ${car} min by car';
	@override String get estimate => 'Straight-line estimate';
	@override String get openInMaps => 'Open in Maps';
	@override String get mapsUnavailable => 'Couldn’t open the maps app.';
}

// Path: spot.highlights
class _Translations$spot$highlights$en extends Translations$spot$highlights$fr {
	_Translations$spot$highlights$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get calm => 'Quiet';
	@override String get welcome => 'Friendly staff';
	@override String get goodValue => 'Good value';
	@override String get terrace => 'Terrace';
	@override String get goodCoffee => 'Great coffee';
	@override String get workFriendly => 'Good for working';
	@override String get goodFood => 'Great food';
	@override String get view => 'Nice view';
	@override String get sunset => 'Sunset';
	@override String get photogenic => 'Photogenic';
	@override String get nature => 'Nature';
	@override String get familyFriendly => 'Family friendly';
	@override String get original => 'Original';
	@override String get easyAccess => 'Easy to reach';
}

// Path: spot.relativeTime
class _Translations$spot$relativeTime$en extends Translations$spot$relativeTime$fr {
	_Translations$spot$relativeTime$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get justNow => 'Just now';
	@override String minutesAgo({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} minute ago',
		other: '${n} minutes ago',
	);
	@override String hoursAgo({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} hour ago',
		other: '${n} hours ago',
	);
	@override String daysAgo({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} day ago',
		other: '${n} days ago',
	);
}

// Path: spot.reviews
class _Translations$spot$reviews$en extends Translations$spot$reviews$fr {
	_Translations$spot$reviews$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String seeAll({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'See the review',
		other: 'See all ${n} reviews',
	);
	@override String get write => 'Write a review';
	@override String get editMine => 'Edit my review';
	@override String get you => 'You';
	@override String get published => 'Thanks, your review is live!';
	@override String get backToSpot => 'Back to the spot';
	@override String openPhoto({required Object n}) => 'Enlarge photo ${n}';
	@override String distribution({required Object stars, required Object n}) => '${stars} stars: ${n} reviews';
	@override late final _Translations$spot$reviews$filters$en filters = _Translations$spot$reviews$filters$en._(_root);
	@override late final _Translations$spot$reviews$sort$en sort = _Translations$spot$reviews$sort$en._(_root);
	@override String get noMatch => 'No reviews with this rating.';
	@override String get edit => 'Edit';
	@override String get cancel => 'Cancel';
	@override String get delete => 'Delete';
	@override String get deleteTitle => 'Delete your review?';
	@override String get deleteMessage => 'Replies to your review will be deleted too.';
	@override String get edited => '(edited)';
	@override String tooLong({required Object max}) => '${max} characters max.';
	@override String get ownSpot => 'This is your spot: you can’t review it, but you can reply to reviews.';
	@override String get none => 'No reviews yet. Be the first!';
	@override String get noneForAuthor => 'No reviews yet.';
	@override late final _Translations$spot$reviews$offline$en offline = _Translations$spot$reviews$offline$en._(_root);
	@override String get showMore => 'Show more reviews';
	@override String get reply => 'Reply';
	@override String showReplies({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Show reply',
		other: 'Show ${n} replies',
	);
	@override String get hideReplies => 'Hide replies';
	@override String get replyHint => 'Your reply';
	@override String get send => 'Send';
	@override String get replyEmpty => 'Write something before sending.';
	@override String get showMoreReplies => 'Show more replies';
	@override String get deleteReplyTitle => 'Delete this reply?';
	@override String get deleteReplyMessage => 'This can’t be undone.';
}

// Path: spot.composer
class _Translations$spot$composer$en extends Translations$spot$composer$fr {
	_Translations$spot$composer$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Your review';
	@override String get close => 'Close without posting';
	@override String get ratingQuestion => 'How would you rate it?';
	@override String get ratingHint => 'Tap a star to rate';
	@override late final _Translations$spot$composer$ratingLabels$en ratingLabels = _Translations$spot$composer$ratingLabels$en._(_root);
	@override String get highlights => 'What you liked';
	@override String get story => 'Tell us about it';
	@override String get storyHint => 'Vibe, service, good to know…';
	@override String counter({required Object n, required Object max}) => '${n} / ${max} · optional';
	@override String get photos => 'Your photos';
	@override String get addPhotos => 'Add photos';
	@override String get removePhoto => 'Remove photo';
	@override String get publish => 'Post my review';
	@override String get update => 'Save my review';
	@override String get delete => 'Delete my review';
}

// Path: spot.media
class _Translations$spot$media$en extends Translations$spot$media$fr {
	_Translations$spot$media$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String position({required Object current, required Object total}) => '${current} / ${total}';
	@override String get play => 'Play video';
	@override String get pause => 'Pause';
	@override String get mute => 'Mute';
	@override String get unmute => 'Unmute';
	@override String get videoError => 'This video can’t be played.';
	@override String get close => 'Close';
	@override String photoBy({required Object name}) => 'Photo by ${name}';
	@override String inReview({required Object time}) => 'In their review · ${time}';
	@override String get spotPhoto => 'Spot photo';
	@override String get seeReview => 'See the review';
	@override String thumbnail({required Object n}) => 'Photo ${n}';
}

// Path: spotEditor.steps
class _Translations$spotEditor$steps$en extends Translations$spotEditor$steps$fr {
	_Translations$spotEditor$steps$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get label => 'Steps';
	@override String step({required Object n, required Object total, required Object name}) => 'Step ${n} of ${total}: ${name}';
}

// Path: spotEditor.sections
class _Translations$spotEditor$sections$en extends Translations$spotEditor$sections$fr {
	_Translations$spotEditor$sections$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get photos => 'Photos';
	@override String get info => 'Info';
	@override String get category => 'Category';
	@override String get location => 'Location';
	@override String get tags => 'Tags';
}

// Path: spotEditor.info
class _Translations$spotEditor$info$en extends Translations$spotEditor$info$fr {
	_Translations$spotEditor$info$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Tell us about the spot';
}

// Path: spotEditor.issues
class _Translations$spotEditor$issues$en extends Translations$spotEditor$issues$fr {
	_Translations$spotEditor$issues$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String titleTooShort({required Object min}) => 'At least ${min} characters.';
	@override String titleTooLong({required Object max}) => '${max} characters maximum.';
	@override String descriptionTooLong({required Object max}) => '${max} characters maximum.';
	@override String get categoryMissing => 'Pick a category.';
	@override String get addressMissing => 'Enter the address of the place.';
	@override String addressTooLong({required Object max}) => '${max} characters maximum.';
	@override String get locationMissing => 'Move the map to place the pin, or search for an address.';
	@override String get mediaMissing => 'Add at least one photo.';
	@override String tooManyMedia({required Object max}) => '${max} photos maximum.';
	@override String tooManyTags({required Object max}) => '${max} tags maximum.';
}

// Path: spotEditor.tags
class _Translations$spotEditor$tags$en extends Translations$spotEditor$tags$fr {
	_Translations$spotEditor$tags$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Final details';
	@override String get hint => 'Add a tag';
	@override String get add => 'Add the tag';
	@override String remove({required Object tag}) => 'Remove the tag ${tag}';
	@override String get suggestions => 'Suggestions';
	@override String get preview => 'Preview on the map';
	@override late final _Translations$spotEditor$tags$suggested$en suggested = _Translations$spotEditor$tags$suggested$en._(_root);
}

// Path: spotEditor.discard
class _Translations$spotEditor$discard$en extends Translations$spotEditor$discard$fr {
	_Translations$spotEditor$discard$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Leave without saving?';
	@override String get message => 'Your changes will be lost.';
	@override String get confirm => 'Leave';
	@override String get cancel => 'Stay';
}

// Path: spotEditor.photos
class _Translations$spotEditor$photos$en extends Translations$spotEditor$photos$fr {
	_Translations$spotEditor$photos$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Your photos';
	@override String get subtitle => 'The first photo is the cover on the map.';
	@override String get cover => 'Cover';
	@override String get camera => 'Camera';
	@override String get gallery => 'Gallery';
	@override String get add => 'Add a photo';
	@override String get addShort => 'Add';
	@override String get reorderHint => 'Hold to reorder';
	@override String moveEarlier({required Object n}) => 'Move photo ${n} earlier';
	@override String moveLater({required Object n}) => 'Move photo ${n} later';
	@override String remove({required Object n}) => 'Remove photo ${n}';
	@override String annotate({required Object n}) => 'Annotate photo ${n}';
	@override String counter({required Object count, required Object max}) => '${count} / ${max}';
	@override String get video => 'Video';
	@override String get unreadable => 'Preview unavailable';
}

// Path: spotEditor.annotation
class _Translations$spotEditor$annotation$en extends Translations$spotEditor$annotation$fr {
	_Translations$spotEditor$annotation$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Annotate';
	@override String get hint => 'Draw on the photo with your finger.';
	@override String get done => 'Done';
	@override String get undo => 'Undo the last stroke';
	@override String get clear => 'Clear all';
	@override String color({required Object n}) => 'Color ${n}';
	@override String get canvas => 'Photo to annotate';
}

// Path: spotEditor.location
class _Translations$spotEditor$location$en extends Translations$spotEditor$location$fr {
	_Translations$spotEditor$location$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Where is the spot?';
	@override String get useMyPosition => 'My position';
	@override String get mapHint => 'Move the map to place the pin';
	@override String get address => 'Address';
	@override String get addressHint => 'Search for an address or type it';
	@override String get searching => 'Searching…';
	@override String get noSuggestion => 'No address found.';
	@override String get searchUnavailable => 'Search unavailable, type the address by hand.';
	@override String positioned({required Object latitude, required Object longitude}) => '${latitude}, ${longitude}';
	@override String get notPositioned => 'No position yet';
	@override String get noAddress => 'Address to be specified';
}

// Path: spotEditor.menu
class _Translations$spotEditor$menu$en extends Translations$spotEditor$menu$fr {
	_Translations$spotEditor$menu$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get tooltip => 'Spot actions';
	@override String get edit => 'Edit';
	@override String get delete => 'Delete';
}

// Path: spotEditor.deleteDialog
class _Translations$spotEditor$deleteDialog$en extends Translations$spotEditor$deleteDialog$fr {
	_Translations$spotEditor$deleteDialog$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Delete this spot?';
	@override String get message => 'Its reviews and photos will be deleted too. This cannot be undone.';
	@override String get confirm => 'Delete';
	@override String get cancel => 'Cancel';
}

// Path: spotEditor.offline
class _Translations$spotEditor$offline$en extends Translations$spotEditor$offline$fr {
	_Translations$spotEditor$offline$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get saveOffline => 'Save offline';
	@override String get queued => 'Spot saved. It will be published when the network is back.';
	@override String get editUnavailable => 'A spot cannot be edited offline. Try again with a connection.';
	@override String banner({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} spot waiting',
		other: '${n} spots waiting',
	);
	@override String get sheetTitle => 'Spots waiting to be published';
	@override String get sheetHint => 'They are kept on this device and sent as soon as the network is back.';
	@override String get waiting => 'Waiting for the network';
	@override String get failed => 'Publication refused';
	@override String retry({required Object title}) => 'Try publishing ${title} again';
	@override String remove({required Object title}) => 'Remove ${title} from the queue';
	@override String get needsLocation => 'Address to confirm';
	@override String confirm({required Object title}) => 'Confirm the address of ${title}';
	@override String confirmTitle({required Object title}) => 'Where is ${title}?';
	@override String get confirmHint => 'Complete the address if needed, then pick the right place.';
}

// Path: auth.requirements.strength
class _Translations$auth$requirements$strength$en extends Translations$auth$requirements$strength$fr {
	_Translations$auth$requirements$strength$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get weak => 'Weak';
	@override String get good => 'Good';
	@override String get strong => 'Strong';
}

// Path: spot.reviews.filters
class _Translations$spot$reviews$filters$en extends Translations$spot$reviews$filters$fr {
	_Translations$spot$reviews$filters$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get all => 'All';
	@override String get fiveStars => '5 ★';
	@override String get fourStars => '4 ★';
	@override String get threeOrLess => '3 ★ and below';
}

// Path: spot.reviews.sort
class _Translations$spot$reviews$sort$en extends Translations$spot$reviews$sort$fr {
	_Translations$spot$reviews$sort$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get label => 'Sort reviews';
	@override String get recent => 'Most recent';
	@override String get best => 'Highest rated';
}

// Path: spot.reviews.offline
class _Translations$spot$reviews$offline$en extends Translations$spot$reviews$offline$fr {
	_Translations$spot$reviews$offline$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get queued => 'Review saved. It will be published once you’re back online.';
	@override String get reviewLater => 'You’re offline, your review will be published once you’re back online.';
	@override String get photosBlocked => 'You’re offline, a new photo can’t be sent. Remove it or try again with a connection.';
	@override String get replyHint => 'Your reply will be sent once you’re back online';
	@override String get notLoaded => 'You’re offline, no review of this spot is saved on your device.';
	@override String get repliesNotLoaded => 'You’re offline, no reply to this review is saved on your device.';
}

// Path: spot.composer.ratingLabels
class _Translations$spot$composer$ratingLabels$en extends Translations$spot$composer$ratingLabels$fr {
	_Translations$spot$composer$ratingLabels$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get poor => 'Disappointing';
	@override String get meh => 'Meh';
	@override String get okay => 'Okay';
	@override String get good => 'Very good';
	@override String get excellent => 'Excellent';
}

// Path: spotEditor.tags.suggested
class _Translations$spotEditor$tags$suggested$en extends Translations$spotEditor$tags$suggested$fr {
	_Translations$spotEditor$tags$suggested$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override List<String> get cafe => [
		'cosy',
		'terrace',
		'brunch',
		'wifi',
	];
	@override List<String> get viewpoint => [
		'panorama',
		'sunset',
		'photo',
		'walk',
	];
	@override List<String> get streetArt => [
		'mural',
		'graffiti',
		'photo',
		'urban',
	];
	@override List<String> get restaurant => [
		'terrace',
		'family',
		'vegetarian',
		'cheap',
	];
	@override List<String> get park => [
		'nature',
		'walk',
		'picnic',
		'quiet',
	];
	@override List<String> get other => [
		'nature',
		'walk',
		'photo',
		'unusual',
	];
}

/// The flat map containing all translations for locale <en>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsEn {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'app.title' => 'SpotShare',
			'welcome.title' => 'The spots only locals know about.',
			'welcome.tagline' => 'Discover, share and keep your favourite places on a single map.',
			'welcome.start' => 'Get started',
			'welcome.sampleViewpoint' => 'Riverside Lookout',
			'welcome.sampleCafe' => 'Tanners’ Café',
			'welcome.cardReviews' => ({required Object rating, required Object n}) => '${rating} · ${n} reviews',
			'auth.back' => 'Back',
			'auth.email' => 'Email',
			'auth.emailHint' => 'camille@example.com',
			'auth.passwordHint' => '••••••••',
			'auth.password' => 'Password',
			'auth.showPassword' => 'Show password',
			'auth.hidePassword' => 'Hide password',
			'auth.invalidEmail' => 'Enter a valid email.',
			'auth.passwordRequired' => 'Enter your password.',
			'auth.continueWithGoogle' => 'Continue with Google',
			'auth.or' => 'or',
			'auth.emailStep.title' => 'Welcome to SpotShare',
			'auth.emailStep.subtitle' => 'Enter your email to sign in or create your account.',
			'auth.emailStep.submit' => 'Continue',
			'auth.emailStep.legalPrefix' => 'By continuing, you accept the ',
			'auth.emailStep.terms' => 'Terms of use',
			'auth.emailStep.legalMiddle' => ' and the ',
			'auth.emailStep.privacy' => 'Privacy policy',
			'auth.emailStep.legalSuffix' => '.',
			'auth.passwordStep.edit' => 'Edit',
			'auth.passwordStep.forgot' => 'Forgot password?',
			'auth.passwordStep.signInTitle' => 'Welcome back!',
			'auth.passwordStep.signInSubtitle' => 'Enter your password to get back to your spots.',
			'auth.passwordStep.signIn' => 'Sign in',
			'auth.passwordStep.signUpTitle' => 'Create your account',
			'auth.passwordStep.signUpSubtitle' => 'This email is new here. Choose a password to get started.',
			'auth.passwordStep.signUp' => 'Create my account',
			'auth.requirements.minLength' => ({required Object min}) => 'At least ${min} characters',
			'auth.requirements.digit' => 'At least one digit',
			'auth.requirements.special' => 'A special character (optional)',
			'auth.requirements.strength.weak' => 'Weak',
			'auth.requirements.strength.good' => 'Good',
			'auth.requirements.strength.strong' => 'Strong',
			'forgotPassword.title' => 'Forgot password',
			'forgotPassword.hint' => 'Enter your email and we’ll send you a link to choose a new password.',
			'forgotPassword.submit' => 'Send the link',
			'forgotPassword.sent' => 'If an account exists for this email, a link has just been sent.',
			'onboarding.header' => 'Welcome!',
			'onboarding.skip' => 'Skip',
			'onboarding.steps.label' => 'Steps',
			'onboarding.steps.profile' => 'Profile',
			'onboarding.steps.tastes' => 'Tastes',
			'onboarding.steps.location' => 'Location',
			'onboarding.tastes.title' => 'What gets you out?',
			'onboarding.tastes.subtitle' => ({required Object min}) => 'Pick at least ${min} themes, we’ll tailor the map for you.',
			'onboarding.tastes.group' => 'Themes',
			'onboarding.tastes.submit' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, zero: 'Continue', one: 'Continue · ${n} theme', other: 'Continue · ${n} themes', ), 
			'onboarding.location.title' => 'Discover what’s around you',
			'onboarding.location.subtitle' => 'Turn on location to see spots near you and add new ones in one tap.',
			'onboarding.location.enable' => 'Turn on location',
			'onboarding.location.later' => 'Later',
			'profile.setupTitle' => 'What should we call you?',
			'profile.setupHint' => 'This is what others will see on your spots.',
			'profile.setupSubmit' => 'Continue',
			'profile.displayName' => 'First name or nickname',
			'profile.displayNameHint' => 'Camille',
			'profile.displayNameTooShort' => ({required Object min}) => 'At least ${min} characters.',
			'profile.tooLong' => ({required Object max}) => '${max} characters max.',
			'profile.username' => 'Username',
			'profile.usernameHint' => 'camille.spots',
			'profile.usernameInvalid' => ({required Object min, required Object max}) => '${min} to ${max} characters, lowercase letters, digits, dots or underscores.',
			'profile.usernameAvailable' => 'Available',
			'profile.usernameTaken' => 'Already taken',
			'profile.usernameChecking' => 'Checking…',
			'profile.bio' => 'Bio',
			'profile.bioHint' => 'A few words about you (optional)',
			'profile.addAvatar' => 'Add a photo',
			'profile.changeAvatar' => 'Change profile photo',
			'profile.signOut' => 'Sign out',
			'profile.title' => 'Profile',
			'profile.edit' => 'Edit profile',
			'profile.save' => 'Save',
			'profile.saved' => 'Profile saved',
			'profile.settings' => 'Settings',
			'profile.close' => 'Close',
			'profile.stats.spots' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Spot', other: 'Spots', ), 
			'profile.stats.favorites' => 'Favorites received',
			'profile.stats.reviews' => 'Reviews received',
			'profile.tabs.label' => 'Profile content',
			'profile.tabs.spots' => 'Spots',
			'profile.tabs.favorites' => 'Favorites',
			'profile.empty.mySpots' => 'You haven’t shared a spot yet. Tap + to add one.',
			'profile.empty.spots' => 'No spot shared yet.',
			'profile.empty.favorites' => 'Tap the heart on a spot to find it here.',
			'profile.spotsError' => 'Couldn’t load the spots.',
			'profile.unavailableSpot' => 'Spot unavailable',
			'settings.title' => 'Settings',
			'settings.theme' => 'Theme',
			'settings.themeSystem' => 'System',
			'settings.themeLight' => 'Light',
			'settings.themeDark' => 'Dark',
			'settings.language' => 'Language',
			'settings.languageSystem' => 'System',
			'settings.languageFrench' => 'Français',
			'settings.languageEnglish' => 'English',
			'settings.photoDownload' => 'Offline photos',
			'settings.photoDownloadHint' => 'Downloads the first photo of the spots saved on your device ahead of time.',
			'settings.photoDownloadWifi' => 'Wi-Fi only',
			'settings.photoDownloadAlways' => 'Always',
			'settings.photoDownloadNever' => 'Never',
			'settings.mapDownload' => 'Offline map',
			'settings.mapDownloadHint' => 'On Wi-Fi, the map can offer to download the area you are viewing. Nothing is downloaded without your approval.',
			'settings.mapDownloadSuggest' => 'Ask me',
			'settings.mapDownloadNever' => 'Never',
			'settings.mapZones' => 'Downloaded areas',
			'settings.account' => 'Account',
			'settings.debug' => 'Debug',
			'settings.crashTest' => 'Trigger a test error',
			'settings.crashTestDone' => 'Test error triggered. Restart the app if the report doesn’t show up in Crashlytics.',
			'common.takePhoto' => 'Take a photo',
			'common.chooseFromGallery' => 'Choose from gallery',
			'errors.network.title' => 'No connection',
			'errors.network.message' => 'Can’t connect. Check your network.',
			'errors.notLoaded.area' => 'You’re offline, no spot from this area is saved on your device.',
			'errors.notLoaded.spots' => 'You’re offline, none of these spots are saved on your device.',
			'errors.notLoaded.spot' => 'You’re offline, this spot isn’t saved on your device',
			'errors.unauthenticated.title' => 'Sign-in required',
			'errors.unauthenticated.message' => 'Sign in to continue.',
			'errors.permissionDenied.title' => 'Not allowed',
			'errors.permissionDenied.message' => 'You’re not allowed to do this.',
			'errors.notFound.title' => 'Not found',
			'errors.notFound.message' => 'Content not found.',
			'errors.invalidCredentials.title' => 'Wrong credentials',
			'errors.invalidCredentials.message' => 'Check your email and password.',
			'errors.emailAlreadyUsed.title' => 'Email already in use',
			'errors.emailAlreadyUsed.message' => 'An account already exists with this email. Sign in instead.',
			'errors.usernameTaken.title' => 'Username taken',
			'errors.usernameTaken.message' => 'Someone just picked it. Try another one.',
			'errors.weakPassword.title' => 'Password too weak',
			'errors.weakPassword.message' => 'At least 8 characters, including a digit.',
			'errors.locationDenied.title' => 'Location denied',
			'errors.locationDenied.message' => 'Allow location access to see the spots around you.',
			'errors.locationUnavailable.title' => 'Position not found',
			'errors.locationUnavailable.message' => 'Can’t get your position. Check that location is turned on.',
			'errors.unknown.title' => 'Oops',
			'errors.unknown.message' => 'Something went wrong. Try again.',
			'errors.retry' => 'Try again',
			'errors.close' => 'Close',
			'errors.backHome' => 'Back to home',
			'map.searchHint' => 'Search a spot, a tag…',
			'map.all' => 'All',
			'map.recenter' => 'Recenter on my position',
			'map.tab' => 'Map',
			'map.addSpot' => 'Add a spot',
			'map.view2d' => '2D',
			'map.view3d' => '3D',
			'map.switchTo2d' => 'Switch to 2D view',
			'map.switchTo3d' => 'Switch to 3D view',
			'map.profile' => 'Profile',
			'map.feed' => 'Feed',
			'map.nearbyCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, zero: 'No spots around you', one: '${n} spot around you', other: '${n} spots around you', ), 
			'map.areaCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, zero: 'No spots in this area', one: '${n} spot in this area', other: '${n} spots in this area', ), 
			'map.zones.suggest' => 'Keep this area offline',
			'map.zones.sheetTitle' => 'Download this area?',
			'map.zones.sheetHint' => ({required Object radius, required Object size}) => 'The map will stay visible without a network up to ${radius} around the point shown. Allow about ${size} MB in a big city, less elsewhere.',
			'map.zones.mobileData' => 'You are not on Wi-Fi, the download will use your mobile data.',
			'map.zones.radius' => ({required Object radius}) => 'Radius: ${radius}',
			'map.zones.name' => 'Area name',
			'map.zones.defaultName' => ({required Object n}) => 'Area ${n}',
			'map.zones.download' => 'Download',
			'map.zones.neverSuggest' => 'Don’t ask again',
			'map.zones.downloading' => ({required Object percent}) => 'Downloading ${percent}%',
			'map.zones.failed' => 'Area not downloaded',
			'map.zones.done' => 'Area saved, visible offline.',
			'map.zones.empty' => 'No downloaded areas.',
			'map.zones.downloadViewed' => 'Download the area shown',
			'map.zones.details' => ({required Object radius, required Object size, required Object date}) => '${radius} · ${size} MB · ${date}',
			'map.zones.delete' => ({required Object name}) => 'Delete ${name}',
			'map.zones.deleteTitle' => 'Delete this area?',
			'map.zones.deleteMessage' => 'You can download it again later.',
			'map.zones.cancel' => 'Cancel',
			'map.zones.confirmDelete' => 'Delete',
			'map.noMatch' => 'No spot matches your search.',
			'map.cluster' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} grouped spot', other: '${n} grouped spots', ), 
			'map.place.title' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} spot at this place', other: '${n} spots at this place', ), 
			'map.place.sort' => 'Sort the spots',
			'map.place.sortRecent' => 'Most recent',
			'map.place.sortLiked' => 'Most liked',
			'map.place.search' => 'Search these spots',
			'map.place.favorites' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, zero: 'No favorites', one: '${n} favorite', other: '${n} favorites', ), 
			'map.meters' => ({required Object n}) => '${n} m',
			'map.kilometers' => ({required Object n}) => '${n} km',
			'map.defaultCenter' => 'Map centred on Paris until we get your position.',
			'map.empty' => 'No spots around here yet. Add the first one!',
			'map.noReviews' => 'No reviews yet',
			'map.reviewCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} review', other: '${n} reviews', ), 
			'feed.title' => 'Feed',
			'feed.tabs.forYou' => 'For you',
			'feed.tabs.nearby' => 'Nearby',
			'feed.zone.aroundMe' => 'Around me',
			'feed.zone.chosenPlace' => 'Chosen place',
			'feed.zone.label' => ({required Object place, required Object radius}) => '${place} · ${radius}',
			'feed.zone.edit' => 'Change the feed area',
			'feed.zone.title' => 'Feed area',
			'feed.zone.center' => 'Area center',
			'feed.zone.radius' => 'Radius',
			'feed.zone.pickHint' => 'Drag the map to place the center.',
			'feed.zone.done' => 'Show spots',
			'feed.actions.favoriteAdd' => 'Add to favorites',
			'feed.actions.favoriteRemove' => 'Remove from favorites',
			'feed.actions.rate' => 'Rate',
			'feed.actions.reviews' => 'See reviews',
			'feed.actions.go' => 'Go',
			'feed.actions.mute' => 'Mute',
			'feed.actions.unmute' => 'Unmute',
			'feed.actions.openSpot' => ({required Object title}) => 'Open spot ${title}',
			'feed.actions.expandDescription' => 'Show the full description',
			'feed.actions.collapseDescription' => 'Collapse the description',
			'feed.video.play' => 'Play the video',
			'feed.video.pause' => 'Pause the video',
			'feed.video.error' => 'This video can’t be played.',
			'feed.media.position' => ({required Object n, required Object total}) => 'Media ${n} of ${total}',
			'feed.away' => ({required Object distance}) => '${distance} away',
			'feed.empty.forYou' => 'No spots yet. Add the first one!',
			'feed.empty.nearby' => 'No spots in this area. Widen the radius or pick another place.',
			'feed.empty.category' => 'No spots of this category here.',
			'feed.choosePlace' => 'Pick a place on the map',
			'spot.backToMap' => 'Back to the map',
			'spot.category.cafe' => 'Café',
			'spot.category.viewpoint' => 'Viewpoint',
			'spot.category.streetArt' => 'Street art',
			'spot.category.restaurant' => 'Restaurant',
			'spot.category.park' => 'Park',
			'spot.category.other' => 'Other',
			'spot.separator' => ' · ',
			'spot.noRating' => 'No rating yet',
			'spot.ratingCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} review', other: '${n} reviews', ), 
			'spot.by' => ({required Object name}) => 'by ${name}',
			'spot.unknownAuthor' => 'Unknown author',
			'spot.copyAddress' => 'Copy address',
			'spot.addressCopied' => 'Address copied',
			'spot.openPost' => 'Open the full-screen post',
			'spot.go' => 'Go there',
			'spot.goWithTime' => ({required Object n}) => 'Go there · ${n} min',
			'spot.favorite.add' => 'Add to favorites',
			'spot.favorite.remove' => 'Remove from favorites',
			'spot.sections.overview' => 'Overview',
			'spot.sections.place' => 'Place',
			'spot.sections.reviews' => 'Reviews',
			'spot.overview.openPhotos' => 'View photos full screen',
			'spot.overview.mediaCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '1 / ${n} photo', other: '1 / ${n} photos', ), 
			'spot.overview.meta' => ({required Object category, required Object distance, required Object minutes}) => '${category} · ${distance} · ${minutes} min',
			'spot.place.title' => 'Where it is',
			'spot.place.walk' => ({required Object n}) => '${n} min walk',
			'spot.place.fromYou' => ({required Object distance}) => '${distance} from you',
			'spot.place.otherModes' => ({required Object bike, required Object car}) => '${bike} min by bike · ${car} min by car',
			'spot.place.estimate' => 'Straight-line estimate',
			'spot.place.openInMaps' => 'Open in Maps',
			'spot.place.mapsUnavailable' => 'Couldn’t open the maps app.',
			'spot.highlights.calm' => 'Quiet',
			'spot.highlights.welcome' => 'Friendly staff',
			'spot.highlights.goodValue' => 'Good value',
			'spot.highlights.terrace' => 'Terrace',
			'spot.highlights.goodCoffee' => 'Great coffee',
			'spot.highlights.workFriendly' => 'Good for working',
			'spot.highlights.goodFood' => 'Great food',
			'spot.highlights.view' => 'Nice view',
			'spot.highlights.sunset' => 'Sunset',
			'spot.highlights.photogenic' => 'Photogenic',
			'spot.highlights.nature' => 'Nature',
			'spot.highlights.familyFriendly' => 'Family friendly',
			'spot.highlights.original' => 'Original',
			'spot.highlights.easyAccess' => 'Easy to reach',
			'spot.rateTooltip' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Give ${n} star', other: 'Give ${n} stars', ), 
			'spot.relativeTime.justNow' => 'Just now',
			'spot.relativeTime.minutesAgo' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} minute ago', other: '${n} minutes ago', ), 
			'spot.relativeTime.hoursAgo' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} hour ago', other: '${n} hours ago', ), 
			'spot.relativeTime.daysAgo' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} day ago', other: '${n} days ago', ), 
			'spot.reviews.seeAll' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'See the review', other: 'See all ${n} reviews', ), 
			'spot.reviews.write' => 'Write a review',
			'spot.reviews.editMine' => 'Edit my review',
			'spot.reviews.you' => 'You',
			'spot.reviews.published' => 'Thanks, your review is live!',
			'spot.reviews.backToSpot' => 'Back to the spot',
			'spot.reviews.openPhoto' => ({required Object n}) => 'Enlarge photo ${n}',
			'spot.reviews.distribution' => ({required Object stars, required Object n}) => '${stars} stars: ${n} reviews',
			'spot.reviews.filters.all' => 'All',
			'spot.reviews.filters.fiveStars' => '5 ★',
			'spot.reviews.filters.fourStars' => '4 ★',
			'spot.reviews.filters.threeOrLess' => '3 ★ and below',
			'spot.reviews.sort.label' => 'Sort reviews',
			'spot.reviews.sort.recent' => 'Most recent',
			'spot.reviews.sort.best' => 'Highest rated',
			'spot.reviews.noMatch' => 'No reviews with this rating.',
			'spot.reviews.edit' => 'Edit',
			'spot.reviews.cancel' => 'Cancel',
			'spot.reviews.delete' => 'Delete',
			'spot.reviews.deleteTitle' => 'Delete your review?',
			'spot.reviews.deleteMessage' => 'Replies to your review will be deleted too.',
			'spot.reviews.edited' => '(edited)',
			'spot.reviews.tooLong' => ({required Object max}) => '${max} characters max.',
			'spot.reviews.ownSpot' => 'This is your spot: you can’t review it, but you can reply to reviews.',
			'spot.reviews.none' => 'No reviews yet. Be the first!',
			'spot.reviews.noneForAuthor' => 'No reviews yet.',
			'spot.reviews.offline.queued' => 'Review saved. It will be published once you’re back online.',
			'spot.reviews.offline.reviewLater' => 'You’re offline, your review will be published once you’re back online.',
			'spot.reviews.offline.photosBlocked' => 'You’re offline, a new photo can’t be sent. Remove it or try again with a connection.',
			'spot.reviews.offline.replyHint' => 'Your reply will be sent once you’re back online',
			'spot.reviews.offline.notLoaded' => 'You’re offline, no review of this spot is saved on your device.',
			'spot.reviews.offline.repliesNotLoaded' => 'You’re offline, no reply to this review is saved on your device.',
			'spot.reviews.showMore' => 'Show more reviews',
			'spot.reviews.reply' => 'Reply',
			'spot.reviews.showReplies' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Show reply', other: 'Show ${n} replies', ), 
			'spot.reviews.hideReplies' => 'Hide replies',
			'spot.reviews.replyHint' => 'Your reply',
			'spot.reviews.send' => 'Send',
			'spot.reviews.replyEmpty' => 'Write something before sending.',
			'spot.reviews.showMoreReplies' => 'Show more replies',
			'spot.reviews.deleteReplyTitle' => 'Delete this reply?',
			'spot.reviews.deleteReplyMessage' => 'This can’t be undone.',
			'spot.composer.title' => 'Your review',
			'spot.composer.close' => 'Close without posting',
			'spot.composer.ratingQuestion' => 'How would you rate it?',
			'spot.composer.ratingHint' => 'Tap a star to rate',
			'spot.composer.ratingLabels.poor' => 'Disappointing',
			'spot.composer.ratingLabels.meh' => 'Meh',
			'spot.composer.ratingLabels.okay' => 'Okay',
			'spot.composer.ratingLabels.good' => 'Very good',
			'spot.composer.ratingLabels.excellent' => 'Excellent',
			'spot.composer.highlights' => 'What you liked',
			'spot.composer.story' => 'Tell us about it',
			'spot.composer.storyHint' => 'Vibe, service, good to know…',
			'spot.composer.counter' => ({required Object n, required Object max}) => '${n} / ${max} · optional',
			'spot.composer.photos' => 'Your photos',
			'spot.composer.addPhotos' => 'Add photos',
			'spot.composer.removePhoto' => 'Remove photo',
			'spot.composer.publish' => 'Post my review',
			'spot.composer.update' => 'Save my review',
			'spot.composer.delete' => 'Delete my review',
			'spot.media.position' => ({required Object current, required Object total}) => '${current} / ${total}',
			'spot.media.play' => 'Play video',
			'spot.media.pause' => 'Pause',
			'spot.media.mute' => 'Mute',
			'spot.media.unmute' => 'Unmute',
			'spot.media.videoError' => 'This video can’t be played.',
			'spot.media.close' => 'Close',
			'spot.media.photoBy' => ({required Object name}) => 'Photo by ${name}',
			'spot.media.inReview' => ({required Object time}) => 'In their review · ${time}',
			'spot.media.spotPhoto' => 'Spot photo',
			'spot.media.seeReview' => 'See the review',
			'spot.media.thumbnail' => ({required Object n}) => 'Photo ${n}',
			'network.offline' => 'Offline',
			'spotEditor.published' => 'Spot published!',
			'spotEditor.createTitle' => 'New spot',
			'spotEditor.editTitle' => 'Edit spot',
			'spotEditor.publish' => 'Publish',
			'spotEditor.save' => 'Save',
			'spotEditor.close' => 'Close without saving',
			'spotEditor.back' => 'Back',
			'spotEditor.next' => 'Continue',
			'spotEditor.steps.label' => 'Steps',
			'spotEditor.steps.step' => ({required Object n, required Object total, required Object name}) => 'Step ${n} of ${total}: ${name}',
			'spotEditor.sections.photos' => 'Photos',
			'spotEditor.sections.info' => 'Info',
			'spotEditor.sections.category' => 'Category',
			'spotEditor.sections.location' => 'Location',
			'spotEditor.sections.tags' => 'Tags',
			'spotEditor.info.title' => 'Tell us about the spot',
			'spotEditor.title' => 'Title',
			'spotEditor.titleHint' => 'The name of the place',
			'spotEditor.description' => 'Description',
			'spotEditor.descriptionHint' => 'What makes this place special (optional)',
			'spotEditor.issues.titleTooShort' => ({required Object min}) => 'At least ${min} characters.',
			'spotEditor.issues.titleTooLong' => ({required Object max}) => '${max} characters maximum.',
			'spotEditor.issues.descriptionTooLong' => ({required Object max}) => '${max} characters maximum.',
			'spotEditor.issues.categoryMissing' => 'Pick a category.',
			'spotEditor.issues.addressMissing' => 'Enter the address of the place.',
			'spotEditor.issues.addressTooLong' => ({required Object max}) => '${max} characters maximum.',
			'spotEditor.issues.locationMissing' => 'Move the map to place the pin, or search for an address.',
			'spotEditor.issues.mediaMissing' => 'Add at least one photo.',
			'spotEditor.issues.tooManyMedia' => ({required Object max}) => '${max} photos maximum.',
			'spotEditor.issues.tooManyTags' => ({required Object max}) => '${max} tags maximum.',
			'spotEditor.tags.title' => 'Final details',
			'spotEditor.tags.hint' => 'Add a tag',
			'spotEditor.tags.add' => 'Add the tag',
			'spotEditor.tags.remove' => ({required Object tag}) => 'Remove the tag ${tag}',
			'spotEditor.tags.suggestions' => 'Suggestions',
			'spotEditor.tags.preview' => 'Preview on the map',
			'spotEditor.tags.suggested.cafe.0' => 'cosy',
			'spotEditor.tags.suggested.cafe.1' => 'terrace',
			'spotEditor.tags.suggested.cafe.2' => 'brunch',
			'spotEditor.tags.suggested.cafe.3' => 'wifi',
			'spotEditor.tags.suggested.viewpoint.0' => 'panorama',
			'spotEditor.tags.suggested.viewpoint.1' => 'sunset',
			'spotEditor.tags.suggested.viewpoint.2' => 'photo',
			'spotEditor.tags.suggested.viewpoint.3' => 'walk',
			'spotEditor.tags.suggested.streetArt.0' => 'mural',
			'spotEditor.tags.suggested.streetArt.1' => 'graffiti',
			'spotEditor.tags.suggested.streetArt.2' => 'photo',
			'spotEditor.tags.suggested.streetArt.3' => 'urban',
			'spotEditor.tags.suggested.restaurant.0' => 'terrace',
			'spotEditor.tags.suggested.restaurant.1' => 'family',
			'spotEditor.tags.suggested.restaurant.2' => 'vegetarian',
			'spotEditor.tags.suggested.restaurant.3' => 'cheap',
			'spotEditor.tags.suggested.park.0' => 'nature',
			'spotEditor.tags.suggested.park.1' => 'walk',
			'spotEditor.tags.suggested.park.2' => 'picnic',
			'spotEditor.tags.suggested.park.3' => 'quiet',
			'spotEditor.tags.suggested.other.0' => 'nature',
			'spotEditor.tags.suggested.other.1' => 'walk',
			'spotEditor.tags.suggested.other.2' => 'photo',
			'spotEditor.tags.suggested.other.3' => 'unusual',
			'spotEditor.discard.title' => 'Leave without saving?',
			'spotEditor.discard.message' => 'Your changes will be lost.',
			'spotEditor.discard.confirm' => 'Leave',
			'spotEditor.discard.cancel' => 'Stay',
			'spotEditor.photos.title' => 'Your photos',
			'spotEditor.photos.subtitle' => 'The first photo is the cover on the map.',
			'spotEditor.photos.cover' => 'Cover',
			'spotEditor.photos.camera' => 'Camera',
			'spotEditor.photos.gallery' => 'Gallery',
			'spotEditor.photos.add' => 'Add a photo',
			'spotEditor.photos.addShort' => 'Add',
			'spotEditor.photos.reorderHint' => 'Hold to reorder',
			'spotEditor.photos.moveEarlier' => ({required Object n}) => 'Move photo ${n} earlier',
			'spotEditor.photos.moveLater' => ({required Object n}) => 'Move photo ${n} later',
			'spotEditor.photos.remove' => ({required Object n}) => 'Remove photo ${n}',
			'spotEditor.photos.annotate' => ({required Object n}) => 'Annotate photo ${n}',
			'spotEditor.photos.counter' => ({required Object count, required Object max}) => '${count} / ${max}',
			'spotEditor.photos.video' => 'Video',
			'spotEditor.photos.unreadable' => 'Preview unavailable',
			'spotEditor.annotation.title' => 'Annotate',
			'spotEditor.annotation.hint' => 'Draw on the photo with your finger.',
			'spotEditor.annotation.done' => 'Done',
			'spotEditor.annotation.undo' => 'Undo the last stroke',
			'spotEditor.annotation.clear' => 'Clear all',
			'spotEditor.annotation.color' => ({required Object n}) => 'Color ${n}',
			'spotEditor.annotation.canvas' => 'Photo to annotate',
			'spotEditor.location.title' => 'Where is the spot?',
			'spotEditor.location.useMyPosition' => 'My position',
			'spotEditor.location.mapHint' => 'Move the map to place the pin',
			'spotEditor.location.address' => 'Address',
			'spotEditor.location.addressHint' => 'Search for an address or type it',
			'spotEditor.location.searching' => 'Searching…',
			'spotEditor.location.noSuggestion' => 'No address found.',
			'spotEditor.location.searchUnavailable' => 'Search unavailable, type the address by hand.',
			'spotEditor.location.positioned' => ({required Object latitude, required Object longitude}) => '${latitude}, ${longitude}',
			'spotEditor.location.notPositioned' => 'No position yet',
			'spotEditor.location.noAddress' => 'Address to be specified',
			'spotEditor.menu.tooltip' => 'Spot actions',
			'spotEditor.menu.edit' => 'Edit',
			'spotEditor.menu.delete' => 'Delete',
			'spotEditor.deleteDialog.title' => 'Delete this spot?',
			'spotEditor.deleteDialog.message' => 'Its reviews and photos will be deleted too. This cannot be undone.',
			'spotEditor.deleteDialog.confirm' => 'Delete',
			'spotEditor.deleteDialog.cancel' => 'Cancel',
			'spotEditor.offline.saveOffline' => 'Save offline',
			'spotEditor.offline.queued' => 'Spot saved. It will be published when the network is back.',
			'spotEditor.offline.editUnavailable' => 'A spot cannot be edited offline. Try again with a connection.',
			'spotEditor.offline.banner' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} spot waiting', other: '${n} spots waiting', ), 
			'spotEditor.offline.sheetTitle' => 'Spots waiting to be published',
			'spotEditor.offline.sheetHint' => 'They are kept on this device and sent as soon as the network is back.',
			'spotEditor.offline.waiting' => 'Waiting for the network',
			'spotEditor.offline.failed' => 'Publication refused',
			'spotEditor.offline.retry' => ({required Object title}) => 'Try publishing ${title} again',
			'spotEditor.offline.remove' => ({required Object title}) => 'Remove ${title} from the queue',
			'spotEditor.offline.needsLocation' => 'Address to confirm',
			'spotEditor.offline.confirm' => ({required Object title}) => 'Confirm the address of ${title}',
			'spotEditor.offline.confirmTitle' => ({required Object title}) => 'Where is ${title}?',
			'spotEditor.offline.confirmHint' => 'Complete the address if needed, then pick the right place.',
			'share.tooltip' => 'Share',
			'share.spot' => ({required Object title, required Object url}) => 'Check out ${title} on SpotShare: ${url}',
			'share.profile' => ({required Object name, required Object url}) => 'Check out ${name}\'s profile on SpotShare: ${url}',
			'share.profileUnnamed' => ({required Object url}) => 'Check out this profile on SpotShare: ${url}',
			_ => null,
		};
	}
}
