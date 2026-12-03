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
	@override late final _Translations$login$en login = _Translations$login$en._(_root);
	@override late final _Translations$signUp$en signUp = _Translations$signUp$en._(_root);
	@override late final _Translations$forgotPassword$en forgotPassword = _Translations$forgotPassword$en._(_root);
	@override late final _Translations$onboarding$en onboarding = _Translations$onboarding$en._(_root);
	@override late final _Translations$profile$en profile = _Translations$profile$en._(_root);
	@override late final _Translations$common$en common = _Translations$common$en._(_root);
	@override late final _Translations$errors$en errors = _Translations$errors$en._(_root);
	@override late final _Translations$map$en map = _Translations$map$en._(_root);
	@override late final _Translations$spot$en spot = _Translations$spot$en._(_root);
	@override late final _Translations$spotEditor$en spotEditor = _Translations$spotEditor$en._(_root);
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
	@override String get tagline => 'Share your best spots';
	@override String get start => 'Get started';
	@override String get alreadyHaveAccount => 'I already have an account';
}

// Path: auth
class _Translations$auth$en extends Translations$auth$fr {
	_Translations$auth$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get back => 'Back';
	@override String get email => 'Email';
	@override String get password => 'Password';
	@override String get showPassword => 'Show password';
	@override String get hidePassword => 'Hide password';
	@override String get invalidEmail => 'Enter a valid email.';
	@override String get passwordRequired => 'Enter your password.';
	@override String passwordTooShort({required Object min}) => 'At least ${min} characters.';
	@override String get continueWithGoogle => 'Continue with Google';
}

// Path: login
class _Translations$login$en extends Translations$login$fr {
	_Translations$login$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Sign in';
	@override String get submit => 'Sign in';
	@override String get forgotPassword => 'Forgot password?';
}

// Path: signUp
class _Translations$signUp$en extends Translations$signUp$fr {
	_Translations$signUp$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Create your account';
	@override String get submit => 'Create my account';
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
	@override String get title => 'Find your spots';
	@override String get subtitle => 'Cafés, viewpoints, street art: discover places shared near you.';
	@override String get next => 'Continue';
	@override late final _Translations$onboarding$steps$en steps = _Translations$onboarding$steps$en._(_root);
}

// Path: profile
class _Translations$profile$en extends Translations$profile$fr {
	_Translations$profile$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get setupTitle => 'Your profile';
	@override String get setupHint => 'Choose how the community will see you.';
	@override String get setupSubmit => 'Let’s go';
	@override String get displayName => 'Display name';
	@override String displayNameTooShort({required Object min}) => 'At least ${min} characters.';
	@override String tooLong({required Object max}) => '${max} characters max.';
	@override String get bio => 'Bio';
	@override String get bioHint => 'A few words about you (optional)';
	@override String get changeAvatar => 'Change profile photo';
	@override String get signOut => 'Sign out';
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
	@override String get profile => 'My profile';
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
	@override String get noMatch => 'No spot matches your search.';
	@override String cluster({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} grouped spot',
		other: '${n} grouped spots',
	);
	@override String meters({required Object n}) => '${n} m';
	@override String kilometers({required Object n}) => '${n} km';
	@override String get defaultCenter => 'Map centred on Paris until we get your position.';
	@override String get expandList => 'Show the list';
	@override String get collapseList => 'Collapse the list';
}

// Path: spot
class _Translations$spot$en extends Translations$spot$fr {
	_Translations$spot$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override late final _Translations$spot$category$en category = _Translations$spot$category$en._(_root);
	@override String get noRating => 'No rating yet';
	@override String ratingCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} review',
		other: '${n} reviews',
	);
	@override String by({required Object name}) => 'By ${name}';
	@override String get unknownAuthor => 'Unknown author';
	@override String get copyAddress => 'Copy address';
	@override String get addressCopied => 'Address copied';
	@override String get readMore => 'Read more';
	@override String get readLess => 'Show less';
	@override String rateTooltip({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Give ${n} star',
		other: 'Give ${n} stars',
	);
	@override late final _Translations$spot$relativeTime$en relativeTime = _Translations$spot$relativeTime$en._(_root);
	@override late final _Translations$spot$reviews$en reviews = _Translations$spot$reviews$en._(_root);
	@override late final _Translations$spot$media$en media = _Translations$spot$media$en._(_root);
}

// Path: spotEditor
class _Translations$spotEditor$en extends Translations$spotEditor$fr {
	_Translations$spotEditor$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get createTitle => 'New spot';
	@override String get editTitle => 'Edit spot';
	@override String get publish => 'Publish';
	@override String get save => 'Save';
	@override late final _Translations$spotEditor$sections$en sections = _Translations$spotEditor$sections$en._(_root);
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

// Path: errors.network
class _Translations$errors$network$en extends Translations$errors$network$fr {
	_Translations$errors$network$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'No connection';
	@override String get message => 'Can’t connect. Check your network.';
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
	@override String get message => 'Pick a longer password.';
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
	@override String title({required Object n}) => 'Reviews (${n})';
	@override String get yourReview => 'Your review';
	@override String get messageHint => 'Add a message (optional)';
	@override String get publish => 'Post';
	@override String get update => 'Update';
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
	@override String get offlineAction => 'Connection required for this action.';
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

// Path: spot.media
class _Translations$spot$media$en extends Translations$spot$media$fr {
	_Translations$spot$media$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String position({required Object current, required Object total}) => '${current} of ${total}';
	@override String get play => 'Play video';
	@override String get pause => 'Pause';
	@override String get mute => 'Mute';
	@override String get unmute => 'Unmute';
	@override String get videoError => 'This video can’t be played.';
	@override String get close => 'Close';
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
	@override String get locationMissing => 'Place the spot with your position or an address search.';
	@override String get mediaMissing => 'Add at least one photo.';
	@override String tooManyMedia({required Object max}) => '${max} photos maximum.';
	@override String tooManyTags({required Object max}) => '${max} tags maximum.';
}

// Path: spotEditor.tags
class _Translations$spotEditor$tags$en extends Translations$spotEditor$tags$fr {
	_Translations$spotEditor$tags$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get hint => 'Add a tag';
	@override String get add => 'Add the tag';
	@override String remove({required Object tag}) => 'Remove the tag ${tag}';
	@override String counter({required Object count, required Object max}) => '${count} of ${max}';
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
	@override String get add => 'Add a photo';
	@override String remove({required Object n}) => 'Remove photo ${n}';
	@override String annotate({required Object n}) => 'Annotate photo ${n}';
	@override String counter({required Object count, required Object max}) => '${count} of ${max}';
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
	@override String get useMyPosition => 'Use my position';
	@override String get address => 'Address';
	@override String get addressHint => 'Search for an address or type it';
	@override String get searching => 'Searching…';
	@override String get noSuggestion => 'No address found.';
	@override String get searchUnavailable => 'Search unavailable, type the address by hand.';
	@override String positioned({required Object latitude, required Object longitude}) => 'Position saved (${latitude}, ${longitude})';
	@override String get notPositioned => 'No position yet';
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

/// The flat map containing all translations for locale <en>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsEn {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'app.title' => 'SpotShare',
			'welcome.tagline' => 'Share your best spots',
			'welcome.start' => 'Get started',
			'welcome.alreadyHaveAccount' => 'I already have an account',
			'auth.back' => 'Back',
			'auth.email' => 'Email',
			'auth.password' => 'Password',
			'auth.showPassword' => 'Show password',
			'auth.hidePassword' => 'Hide password',
			'auth.invalidEmail' => 'Enter a valid email.',
			'auth.passwordRequired' => 'Enter your password.',
			'auth.passwordTooShort' => ({required Object min}) => 'At least ${min} characters.',
			'auth.continueWithGoogle' => 'Continue with Google',
			'login.title' => 'Sign in',
			'login.submit' => 'Sign in',
			'login.forgotPassword' => 'Forgot password?',
			'signUp.title' => 'Create your account',
			'signUp.submit' => 'Create my account',
			'forgotPassword.title' => 'Forgot password',
			'forgotPassword.hint' => 'Enter your email and we’ll send you a link to choose a new password.',
			'forgotPassword.submit' => 'Send the link',
			'forgotPassword.sent' => 'If an account exists for this email, a link has just been sent.',
			'onboarding.title' => 'Find your spots',
			'onboarding.subtitle' => 'Cafés, viewpoints, street art: discover places shared near you.',
			'onboarding.next' => 'Continue',
			'onboarding.steps.label' => 'Steps',
			'onboarding.steps.profile' => 'Profile',
			'onboarding.steps.tastes' => 'Tastes',
			'onboarding.steps.location' => 'Location',
			'profile.setupTitle' => 'Your profile',
			'profile.setupHint' => 'Choose how the community will see you.',
			'profile.setupSubmit' => 'Let’s go',
			'profile.displayName' => 'Display name',
			'profile.displayNameTooShort' => ({required Object min}) => 'At least ${min} characters.',
			'profile.tooLong' => ({required Object max}) => '${max} characters max.',
			'profile.bio' => 'Bio',
			'profile.bioHint' => 'A few words about you (optional)',
			'profile.changeAvatar' => 'Change profile photo',
			'profile.signOut' => 'Sign out',
			'common.takePhoto' => 'Take a photo',
			'common.chooseFromGallery' => 'Choose from gallery',
			'errors.network.title' => 'No connection',
			'errors.network.message' => 'Can’t connect. Check your network.',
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
			'errors.weakPassword.message' => 'Pick a longer password.',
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
			'map.profile' => 'My profile',
			'map.nearbyCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, zero: 'No spots around you', one: '${n} spot around you', other: '${n} spots around you', ), 
			'map.areaCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, zero: 'No spots in this area', one: '${n} spot in this area', other: '${n} spots in this area', ), 
			'map.noMatch' => 'No spot matches your search.',
			'map.cluster' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} grouped spot', other: '${n} grouped spots', ), 
			'map.meters' => ({required Object n}) => '${n} m',
			'map.kilometers' => ({required Object n}) => '${n} km',
			'map.defaultCenter' => 'Map centred on Paris until we get your position.',
			'map.expandList' => 'Show the list',
			'map.collapseList' => 'Collapse the list',
			'spot.category.cafe' => 'Café',
			'spot.category.viewpoint' => 'Viewpoint',
			'spot.category.streetArt' => 'Street art',
			'spot.category.restaurant' => 'Restaurant',
			'spot.category.park' => 'Park',
			'spot.category.other' => 'Other',
			'spot.noRating' => 'No rating yet',
			'spot.ratingCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} review', other: '${n} reviews', ), 
			'spot.by' => ({required Object name}) => 'By ${name}',
			'spot.unknownAuthor' => 'Unknown author',
			'spot.copyAddress' => 'Copy address',
			'spot.addressCopied' => 'Address copied',
			'spot.readMore' => 'Read more',
			'spot.readLess' => 'Show less',
			'spot.rateTooltip' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Give ${n} star', other: 'Give ${n} stars', ), 
			'spot.relativeTime.justNow' => 'Just now',
			'spot.relativeTime.minutesAgo' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} minute ago', other: '${n} minutes ago', ), 
			'spot.relativeTime.hoursAgo' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} hour ago', other: '${n} hours ago', ), 
			'spot.relativeTime.daysAgo' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} day ago', other: '${n} days ago', ), 
			'spot.reviews.title' => ({required Object n}) => 'Reviews (${n})',
			'spot.reviews.yourReview' => 'Your review',
			'spot.reviews.messageHint' => 'Add a message (optional)',
			'spot.reviews.publish' => 'Post',
			'spot.reviews.update' => 'Update',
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
			'spot.reviews.offlineAction' => 'Connection required for this action.',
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
			'spot.media.position' => ({required Object current, required Object total}) => '${current} of ${total}',
			'spot.media.play' => 'Play video',
			'spot.media.pause' => 'Pause',
			'spot.media.mute' => 'Mute',
			'spot.media.unmute' => 'Unmute',
			'spot.media.videoError' => 'This video can’t be played.',
			'spot.media.close' => 'Close',
			'spotEditor.createTitle' => 'New spot',
			'spotEditor.editTitle' => 'Edit spot',
			'spotEditor.publish' => 'Publish',
			'spotEditor.save' => 'Save',
			'spotEditor.sections.photos' => 'Photos',
			'spotEditor.sections.info' => 'Info',
			'spotEditor.sections.category' => 'Category',
			'spotEditor.sections.location' => 'Location',
			'spotEditor.sections.tags' => 'Tags',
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
			'spotEditor.issues.locationMissing' => 'Place the spot with your position or an address search.',
			'spotEditor.issues.mediaMissing' => 'Add at least one photo.',
			'spotEditor.issues.tooManyMedia' => ({required Object max}) => '${max} photos maximum.',
			'spotEditor.issues.tooManyTags' => ({required Object max}) => '${max} tags maximum.',
			'spotEditor.tags.hint' => 'Add a tag',
			'spotEditor.tags.add' => 'Add the tag',
			'spotEditor.tags.remove' => ({required Object tag}) => 'Remove the tag ${tag}',
			'spotEditor.tags.counter' => ({required Object count, required Object max}) => '${count} of ${max}',
			'spotEditor.discard.title' => 'Leave without saving?',
			'spotEditor.discard.message' => 'Your changes will be lost.',
			'spotEditor.discard.confirm' => 'Leave',
			'spotEditor.discard.cancel' => 'Stay',
			'spotEditor.photos.add' => 'Add a photo',
			'spotEditor.photos.remove' => ({required Object n}) => 'Remove photo ${n}',
			'spotEditor.photos.annotate' => ({required Object n}) => 'Annotate photo ${n}',
			'spotEditor.photos.counter' => ({required Object count, required Object max}) => '${count} of ${max}',
			'spotEditor.photos.video' => 'Video',
			'spotEditor.photos.unreadable' => 'Preview unavailable',
			'spotEditor.annotation.title' => 'Annotate',
			'spotEditor.annotation.hint' => 'Draw on the photo with your finger.',
			'spotEditor.annotation.done' => 'Done',
			'spotEditor.annotation.undo' => 'Undo the last stroke',
			'spotEditor.annotation.clear' => 'Clear all',
			'spotEditor.annotation.color' => ({required Object n}) => 'Color ${n}',
			'spotEditor.annotation.canvas' => 'Photo to annotate',
			'spotEditor.location.useMyPosition' => 'Use my position',
			'spotEditor.location.address' => 'Address',
			'spotEditor.location.addressHint' => 'Search for an address or type it',
			'spotEditor.location.searching' => 'Searching…',
			'spotEditor.location.noSuggestion' => 'No address found.',
			'spotEditor.location.searchUnavailable' => 'Search unavailable, type the address by hand.',
			'spotEditor.location.positioned' => ({required Object latitude, required Object longitude}) => 'Position saved (${latitude}, ${longitude})',
			'spotEditor.location.notPositioned' => 'No position yet',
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
			_ => null,
		};
	}
}
