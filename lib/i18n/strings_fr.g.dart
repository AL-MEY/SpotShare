///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

part of 'strings.g.dart';

// Path: <root>
typedef TranslationsFr = Translations; // ignore: unused_element
class Translations with BaseTranslations<AppLocale, Translations> {
	/// Returns the current translations of the given [context].
	///
	/// Usage:
	/// final t = Translations.of(context);
	static Translations of(BuildContext context) => InheritedLocaleData.of<AppLocale, Translations>(context).translations;

	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	Translations({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.fr,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <fr>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	dynamic operator[](String key) => _meta.getTranslation(key);

	late final Translations _root = this; // ignore: unused_field

	Translations $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => Translations(meta: meta ?? this.$meta);

	// Translations
	late final Translations$app$fr app = Translations$app$fr.internal(_root);
	late final Translations$welcome$fr welcome = Translations$welcome$fr.internal(_root);
	late final Translations$auth$fr auth = Translations$auth$fr.internal(_root);
	late final Translations$login$fr login = Translations$login$fr.internal(_root);
	late final Translations$signUp$fr signUp = Translations$signUp$fr.internal(_root);
	late final Translations$forgotPassword$fr forgotPassword = Translations$forgotPassword$fr.internal(_root);
	late final Translations$onboarding$fr onboarding = Translations$onboarding$fr.internal(_root);
	late final Translations$profile$fr profile = Translations$profile$fr.internal(_root);
	late final Translations$common$fr common = Translations$common$fr.internal(_root);
	late final Translations$errors$fr errors = Translations$errors$fr.internal(_root);
	late final Translations$map$fr map = Translations$map$fr.internal(_root);
	late final Translations$spot$fr spot = Translations$spot$fr.internal(_root);
	late final Translations$spotEditor$fr spotEditor = Translations$spotEditor$fr.internal(_root);
}

// Path: app
class Translations$app$fr {
	Translations$app$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'SpotShare'
	String get title => 'SpotShare';
}

// Path: welcome
class Translations$welcome$fr {
	Translations$welcome$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Partage tes meilleurs spots'
	String get tagline => 'Partage tes meilleurs spots';

	/// fr: 'Commencer'
	String get start => 'Commencer';

	/// fr: 'J’ai déjà un compte'
	String get alreadyHaveAccount => 'J’ai déjà un compte';
}

// Path: auth
class Translations$auth$fr {
	Translations$auth$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'E-mail'
	String get email => 'E-mail';

	/// fr: 'Mot de passe'
	String get password => 'Mot de passe';

	/// fr: 'Afficher le mot de passe'
	String get showPassword => 'Afficher le mot de passe';

	/// fr: 'Masquer le mot de passe'
	String get hidePassword => 'Masquer le mot de passe';

	/// fr: 'Saisis un e-mail valide.'
	String get invalidEmail => 'Saisis un e-mail valide.';

	/// fr: 'Saisis ton mot de passe.'
	String get passwordRequired => 'Saisis ton mot de passe.';

	/// fr: 'Au moins ${min} caractères.'
	String passwordTooShort({required Object min}) => 'Au moins ${min} caractères.';

	/// fr: 'Continuer avec Google'
	String get continueWithGoogle => 'Continuer avec Google';
}

// Path: login
class Translations$login$fr {
	Translations$login$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Connexion'
	String get title => 'Connexion';

	/// fr: 'Se connecter'
	String get submit => 'Se connecter';

	/// fr: 'Mot de passe oublié ?'
	String get forgotPassword => 'Mot de passe oublié ?';
}

// Path: signUp
class Translations$signUp$fr {
	Translations$signUp$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Crée ton compte'
	String get title => 'Crée ton compte';

	/// fr: 'Créer mon compte'
	String get submit => 'Créer mon compte';
}

// Path: forgotPassword
class Translations$forgotPassword$fr {
	Translations$forgotPassword$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Mot de passe oublié'
	String get title => 'Mot de passe oublié';

	/// fr: 'Saisis ton e-mail, on t’envoie un lien pour choisir un nouveau mot de passe.'
	String get hint => 'Saisis ton e-mail, on t’envoie un lien pour choisir un nouveau mot de passe.';

	/// fr: 'Envoyer le lien'
	String get submit => 'Envoyer le lien';

	/// fr: 'Si un compte existe pour cet e-mail, un lien vient de t’être envoyé.'
	String get sent => 'Si un compte existe pour cet e-mail, un lien vient de t’être envoyé.';
}

// Path: onboarding
class Translations$onboarding$fr {
	Translations$onboarding$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Trouve tes spots'
	String get title => 'Trouve tes spots';

	/// fr: 'Cafés, points de vue, street art : découvre les lieux partagés près de chez toi.'
	String get subtitle => 'Cafés, points de vue, street art : découvre les lieux partagés près de chez toi.';

	/// fr: 'Continuer'
	String get next => 'Continuer';
}

// Path: profile
class Translations$profile$fr {
	Translations$profile$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Ton profil'
	String get setupTitle => 'Ton profil';

	/// fr: 'Choisis comment la communauté te verra.'
	String get setupHint => 'Choisis comment la communauté te verra.';

	/// fr: 'C’est parti'
	String get setupSubmit => 'C’est parti';

	/// fr: 'Nom affiché'
	String get displayName => 'Nom affiché';

	/// fr: 'Au moins ${min} caractères.'
	String displayNameTooShort({required Object min}) => 'Au moins ${min} caractères.';

	/// fr: '${max} caractères maximum.'
	String tooLong({required Object max}) => '${max} caractères maximum.';

	/// fr: 'Bio'
	String get bio => 'Bio';

	/// fr: 'Quelques mots sur toi (facultatif)'
	String get bioHint => 'Quelques mots sur toi (facultatif)';

	/// fr: 'Changer la photo de profil'
	String get changeAvatar => 'Changer la photo de profil';

	/// fr: 'Se déconnecter'
	String get signOut => 'Se déconnecter';
}

// Path: common
class Translations$common$fr {
	Translations$common$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Prendre une photo'
	String get takePhoto => 'Prendre une photo';

	/// fr: 'Choisir dans la galerie'
	String get chooseFromGallery => 'Choisir dans la galerie';
}

// Path: errors
class Translations$errors$fr {
	Translations$errors$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$errors$network$fr network = Translations$errors$network$fr.internal(_root);
	late final Translations$errors$unauthenticated$fr unauthenticated = Translations$errors$unauthenticated$fr.internal(_root);
	late final Translations$errors$permissionDenied$fr permissionDenied = Translations$errors$permissionDenied$fr.internal(_root);
	late final Translations$errors$notFound$fr notFound = Translations$errors$notFound$fr.internal(_root);
	late final Translations$errors$invalidCredentials$fr invalidCredentials = Translations$errors$invalidCredentials$fr.internal(_root);
	late final Translations$errors$emailAlreadyUsed$fr emailAlreadyUsed = Translations$errors$emailAlreadyUsed$fr.internal(_root);
	late final Translations$errors$weakPassword$fr weakPassword = Translations$errors$weakPassword$fr.internal(_root);
	late final Translations$errors$locationDenied$fr locationDenied = Translations$errors$locationDenied$fr.internal(_root);
	late final Translations$errors$locationUnavailable$fr locationUnavailable = Translations$errors$locationUnavailable$fr.internal(_root);
	late final Translations$errors$unknown$fr unknown = Translations$errors$unknown$fr.internal(_root);

	/// fr: 'Réessayer'
	String get retry => 'Réessayer';

	/// fr: 'Fermer'
	String get close => 'Fermer';

	/// fr: 'Retour à l’accueil'
	String get backHome => 'Retour à l’accueil';
}

// Path: map
class Translations$map$fr {
	Translations$map$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Rechercher un spot, un tag…'
	String get searchHint => 'Rechercher un spot, un tag…';

	/// fr: 'Tous'
	String get all => 'Tous';

	/// fr: 'Recentrer sur ma position'
	String get recenter => 'Recentrer sur ma position';

	/// fr: 'Carte'
	String get tab => 'Carte';

	/// fr: 'Ajouter un spot'
	String get addSpot => 'Ajouter un spot';

	/// fr: '2D'
	String get view2d => '2D';

	/// fr: '3D'
	String get view3d => '3D';

	/// fr: 'Passer en vue 2D'
	String get switchTo2d => 'Passer en vue 2D';

	/// fr: 'Passer en vue 3D'
	String get switchTo3d => 'Passer en vue 3D';

	/// fr: 'Mon profil'
	String get profile => 'Mon profil';

	/// fr: 'Flux'
	String get feed => 'Flux';

	/// fr: 'Le flux arrive bientôt.'
	String get feedSoon => 'Le flux arrive bientôt.';

	/// fr: '(zero) {Aucun spot autour de toi} (one) {${n} spot autour de toi} (other) {${n} spots autour de toi}'
	String nearbyCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		zero: 'Aucun spot autour de toi',
		one: '${n} spot autour de toi',
		other: '${n} spots autour de toi',
	);

	/// fr: '(zero) {Aucun spot dans cette zone} (one) {${n} spot dans cette zone} (other) {${n} spots dans cette zone}'
	String areaCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		zero: 'Aucun spot dans cette zone',
		one: '${n} spot dans cette zone',
		other: '${n} spots dans cette zone',
	);

	/// fr: 'Aucun spot ne correspond à ta recherche.'
	String get noMatch => 'Aucun spot ne correspond à ta recherche.';

	/// fr: '(one) {${n} spot regroupé} (other) {${n} spots regroupés}'
	String cluster({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: '${n} spot regroupé',
		other: '${n} spots regroupés',
	);

	/// fr: '${n} m'
	String meters({required Object n}) => '${n} m';

	/// fr: '${n} km'
	String kilometers({required Object n}) => '${n} km';

	/// fr: 'Carte centrée sur Paris en attendant ta position.'
	String get defaultCenter => 'Carte centrée sur Paris en attendant ta position.';

	/// fr: 'Aucun spot par ici pour l’instant. Ajoute le premier !'
	String get empty => 'Aucun spot par ici pour l’instant. Ajoute le premier !';

	/// fr: 'Pas encore d’avis'
	String get noReviews => 'Pas encore d’avis';

	/// fr: '(one) {${n} avis} (other) {${n} avis}'
	String reviewCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: '${n} avis',
		other: '${n} avis',
	);
}

// Path: spot
class Translations$spot$fr {
	Translations$spot$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Retour à la carte'
	String get backToMap => 'Retour à la carte';

	late final Translations$spot$category$fr category = Translations$spot$category$fr.internal(_root);

	/// fr: ' · '
	String get separator => ' · ';

	/// fr: 'Pas encore de note'
	String get noRating => 'Pas encore de note';

	/// fr: '(one) {${n} avis} (other) {${n} avis}'
	String ratingCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: '${n} avis',
		other: '${n} avis',
	);

	/// fr: 'par ${name}'
	String by({required Object name}) => 'par ${name}';

	/// fr: 'Auteur inconnu'
	String get unknownAuthor => 'Auteur inconnu';

	/// fr: 'Copier l’adresse'
	String get copyAddress => 'Copier l’adresse';

	/// fr: 'Adresse copiée'
	String get addressCopied => 'Adresse copiée';

	/// fr: 'Lire la suite'
	String get readMore => 'Lire la suite';

	/// fr: 'Réduire'
	String get readLess => 'Réduire';

	/// fr: 'Y aller'
	String get go => 'Y aller';

	/// fr: 'Y aller · ${n} min'
	String goWithTime({required Object n}) => 'Y aller · ${n} min';

	late final Translations$spot$favorite$fr favorite = Translations$spot$favorite$fr.internal(_root);
	late final Translations$spot$sections$fr sections = Translations$spot$sections$fr.internal(_root);
	late final Translations$spot$overview$fr overview = Translations$spot$overview$fr.internal(_root);
	late final Translations$spot$place$fr place = Translations$spot$place$fr.internal(_root);
	late final Translations$spot$highlights$fr highlights = Translations$spot$highlights$fr.internal(_root);

	/// fr: '(one) {Donner ${n} étoile} (other) {Donner ${n} étoiles}'
	String rateTooltip({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: 'Donner ${n} étoile',
		other: 'Donner ${n} étoiles',
	);

	late final Translations$spot$relativeTime$fr relativeTime = Translations$spot$relativeTime$fr.internal(_root);
	late final Translations$spot$reviews$fr reviews = Translations$spot$reviews$fr.internal(_root);
	late final Translations$spot$composer$fr composer = Translations$spot$composer$fr.internal(_root);
	late final Translations$spot$media$fr media = Translations$spot$media$fr.internal(_root);
}

// Path: spotEditor
class Translations$spotEditor$fr {
	Translations$spotEditor$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Spot publié !'
	String get published => 'Spot publié !';

	/// fr: 'Nouveau spot'
	String get createTitle => 'Nouveau spot';

	/// fr: 'Modifier le spot'
	String get editTitle => 'Modifier le spot';

	/// fr: 'Publier'
	String get publish => 'Publier';

	/// fr: 'Enregistrer'
	String get save => 'Enregistrer';

	/// fr: 'Fermer sans enregistrer'
	String get close => 'Fermer sans enregistrer';

	/// fr: 'Retour'
	String get back => 'Retour';

	/// fr: 'Continuer'
	String get next => 'Continuer';

	late final Translations$spotEditor$steps$fr steps = Translations$spotEditor$steps$fr.internal(_root);
	late final Translations$spotEditor$sections$fr sections = Translations$spotEditor$sections$fr.internal(_root);
	late final Translations$spotEditor$info$fr info = Translations$spotEditor$info$fr.internal(_root);

	/// fr: 'Titre'
	String get title => 'Titre';

	/// fr: 'Le nom du lieu'
	String get titleHint => 'Le nom du lieu';

	/// fr: 'Description'
	String get description => 'Description';

	/// fr: 'Ce qui rend ce lieu spécial (facultatif)'
	String get descriptionHint => 'Ce qui rend ce lieu spécial (facultatif)';

	late final Translations$spotEditor$issues$fr issues = Translations$spotEditor$issues$fr.internal(_root);
	late final Translations$spotEditor$tags$fr tags = Translations$spotEditor$tags$fr.internal(_root);
	late final Translations$spotEditor$discard$fr discard = Translations$spotEditor$discard$fr.internal(_root);
	late final Translations$spotEditor$photos$fr photos = Translations$spotEditor$photos$fr.internal(_root);
	late final Translations$spotEditor$annotation$fr annotation = Translations$spotEditor$annotation$fr.internal(_root);
	late final Translations$spotEditor$location$fr location = Translations$spotEditor$location$fr.internal(_root);
	late final Translations$spotEditor$menu$fr menu = Translations$spotEditor$menu$fr.internal(_root);
	late final Translations$spotEditor$deleteDialog$fr deleteDialog = Translations$spotEditor$deleteDialog$fr.internal(_root);
	late final Translations$spotEditor$offline$fr offline = Translations$spotEditor$offline$fr.internal(_root);
}

// Path: errors.network
class Translations$errors$network$fr {
	Translations$errors$network$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Pas de connexion'
	String get title => 'Pas de connexion';

	/// fr: 'Connexion impossible. Vérifie ton réseau.'
	String get message => 'Connexion impossible. Vérifie ton réseau.';
}

// Path: errors.unauthenticated
class Translations$errors$unauthenticated$fr {
	Translations$errors$unauthenticated$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Connexion requise'
	String get title => 'Connexion requise';

	/// fr: 'Connecte-toi pour continuer.'
	String get message => 'Connecte-toi pour continuer.';
}

// Path: errors.permissionDenied
class Translations$errors$permissionDenied$fr {
	Translations$errors$permissionDenied$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Action non autorisée'
	String get title => 'Action non autorisée';

	/// fr: 'Tu n’as pas les droits pour cette action.'
	String get message => 'Tu n’as pas les droits pour cette action.';
}

// Path: errors.notFound
class Translations$errors$notFound$fr {
	Translations$errors$notFound$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Introuvable'
	String get title => 'Introuvable';

	/// fr: 'Contenu introuvable.'
	String get message => 'Contenu introuvable.';
}

// Path: errors.invalidCredentials
class Translations$errors$invalidCredentials$fr {
	Translations$errors$invalidCredentials$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Identifiants incorrects'
	String get title => 'Identifiants incorrects';

	/// fr: 'Vérifie ton e-mail et ton mot de passe.'
	String get message => 'Vérifie ton e-mail et ton mot de passe.';
}

// Path: errors.emailAlreadyUsed
class Translations$errors$emailAlreadyUsed$fr {
	Translations$errors$emailAlreadyUsed$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'E-mail déjà utilisé'
	String get title => 'E-mail déjà utilisé';

	/// fr: 'Un compte existe déjà avec cet e-mail. Connecte-toi.'
	String get message => 'Un compte existe déjà avec cet e-mail. Connecte-toi.';
}

// Path: errors.weakPassword
class Translations$errors$weakPassword$fr {
	Translations$errors$weakPassword$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Mot de passe trop faible'
	String get title => 'Mot de passe trop faible';

	/// fr: 'Choisis un mot de passe plus long.'
	String get message => 'Choisis un mot de passe plus long.';
}

// Path: errors.locationDenied
class Translations$errors$locationDenied$fr {
	Translations$errors$locationDenied$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Localisation refusée'
	String get title => 'Localisation refusée';

	/// fr: 'Autorise la localisation pour voir les spots autour de toi.'
	String get message => 'Autorise la localisation pour voir les spots autour de toi.';
}

// Path: errors.locationUnavailable
class Translations$errors$locationUnavailable$fr {
	Translations$errors$locationUnavailable$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Position introuvable'
	String get title => 'Position introuvable';

	/// fr: 'Impossible d’obtenir ta position. Vérifie que la localisation est activée.'
	String get message => 'Impossible d’obtenir ta position. Vérifie que la localisation est activée.';
}

// Path: errors.unknown
class Translations$errors$unknown$fr {
	Translations$errors$unknown$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Oups'
	String get title => 'Oups';

	/// fr: 'Une erreur est survenue. Réessaie.'
	String get message => 'Une erreur est survenue. Réessaie.';
}

// Path: spot.category
class Translations$spot$category$fr {
	Translations$spot$category$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Café'
	String get cafe => 'Café';

	/// fr: 'Point de vue'
	String get viewpoint => 'Point de vue';

	/// fr: 'Street art'
	String get streetArt => 'Street art';

	/// fr: 'Restaurant'
	String get restaurant => 'Restaurant';

	/// fr: 'Parc'
	String get park => 'Parc';

	/// fr: 'Autre'
	String get other => 'Autre';
}

// Path: spot.favorite
class Translations$spot$favorite$fr {
	Translations$spot$favorite$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Ajouter aux favoris'
	String get add => 'Ajouter aux favoris';

	/// fr: 'Retirer des favoris'
	String get remove => 'Retirer des favoris';
}

// Path: spot.sections
class Translations$spot$sections$fr {
	Translations$spot$sections$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Aperçu'
	String get overview => 'Aperçu';

	/// fr: 'Lieu'
	String get place => 'Lieu';

	/// fr: 'Avis'
	String get reviews => 'Avis';
}

// Path: spot.overview
class Translations$spot$overview$fr {
	Translations$spot$overview$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Voir les photos en grand'
	String get openPhotos => 'Voir les photos en grand';

	/// fr: '(one) {1 / ${n} photo} (other) {1 / ${n} photos}'
	String mediaCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: '1 / ${n} photo',
		other: '1 / ${n} photos',
	);

	/// fr: '${category} · ${distance} · ${minutes} min'
	String meta({required Object category, required Object distance, required Object minutes}) => '${category} · ${distance} · ${minutes} min';
}

// Path: spot.place
class Translations$spot$place$fr {
	Translations$spot$place$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Où c’est'
	String get title => 'Où c’est';

	/// fr: '${n} m'
	String meters({required Object n}) => '${n} m';

	/// fr: '${n} km'
	String kilometers({required Object n}) => '${n} km';

	/// fr: '${n} min à pied'
	String walk({required Object n}) => '${n} min à pied';

	/// fr: '${distance} de toi'
	String fromYou({required Object distance}) => '${distance} de toi';

	/// fr: '${bike} min à vélo · ${car} min en voiture'
	String otherModes({required Object bike, required Object car}) => '${bike} min à vélo · ${car} min en voiture';

	/// fr: 'Estimation à vol d’oiseau'
	String get estimate => 'Estimation à vol d’oiseau';

	/// fr: 'Ouvrir dans Plans'
	String get openInMaps => 'Ouvrir dans Plans';

	/// fr: 'Impossible d’ouvrir l’application de cartes.'
	String get mapsUnavailable => 'Impossible d’ouvrir l’application de cartes.';
}

// Path: spot.highlights
class Translations$spot$highlights$fr {
	Translations$spot$highlights$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Calme'
	String get calm => 'Calme';

	/// fr: 'Accueil'
	String get welcome => 'Accueil';

	/// fr: 'Prix doux'
	String get goodValue => 'Prix doux';

	/// fr: 'Terrasse'
	String get terrace => 'Terrasse';

	/// fr: 'Bon café'
	String get goodCoffee => 'Bon café';

	/// fr: 'Pour bosser'
	String get workFriendly => 'Pour bosser';

	/// fr: 'Bonne cuisine'
	String get goodFood => 'Bonne cuisine';

	/// fr: 'Belle vue'
	String get view => 'Belle vue';

	/// fr: 'Coucher de soleil'
	String get sunset => 'Coucher de soleil';

	/// fr: 'Photogénique'
	String get photogenic => 'Photogénique';

	/// fr: 'Nature'
	String get nature => 'Nature';

	/// fr: 'En famille'
	String get familyFriendly => 'En famille';

	/// fr: 'Original'
	String get original => 'Original';

	/// fr: 'Facile d’accès'
	String get easyAccess => 'Facile d’accès';
}

// Path: spot.relativeTime
class Translations$spot$relativeTime$fr {
	Translations$spot$relativeTime$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'À l’instant'
	String get justNow => 'À l’instant';

	/// fr: '(one) {Il y a ${n} minute} (other) {Il y a ${n} minutes}'
	String minutesAgo({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: 'Il y a ${n} minute',
		other: 'Il y a ${n} minutes',
	);

	/// fr: '(one) {Il y a ${n} heure} (other) {Il y a ${n} heures}'
	String hoursAgo({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: 'Il y a ${n} heure',
		other: 'Il y a ${n} heures',
	);

	/// fr: '(one) {Il y a ${n} jour} (other) {Il y a ${n} jours}'
	String daysAgo({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: 'Il y a ${n} jour',
		other: 'Il y a ${n} jours',
	);
}

// Path: spot.reviews
class Translations$spot$reviews$fr {
	Translations$spot$reviews$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: '(one) {Voir l’avis} (other) {Voir les ${n} avis}'
	String seeAll({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: 'Voir l’avis',
		other: 'Voir les ${n} avis',
	);

	/// fr: 'Donner mon avis'
	String get write => 'Donner mon avis';

	/// fr: 'Modifier mon avis'
	String get editMine => 'Modifier mon avis';

	/// fr: 'Toi'
	String get you => 'Toi';

	/// fr: 'Merci, ton avis est publié !'
	String get published => 'Merci, ton avis est publié !';

	/// fr: 'Retour à la fiche'
	String get backToSpot => 'Retour à la fiche';

	/// fr: 'Agrandir la photo ${n}'
	String openPhoto({required Object n}) => 'Agrandir la photo ${n}';

	/// fr: '${stars} étoiles : ${n} avis'
	String distribution({required Object stars, required Object n}) => '${stars} étoiles : ${n} avis';

	late final Translations$spot$reviews$filters$fr filters = Translations$spot$reviews$filters$fr.internal(_root);
	late final Translations$spot$reviews$sort$fr sort = Translations$spot$reviews$sort$fr.internal(_root);

	/// fr: 'Aucun avis avec cette note.'
	String get noMatch => 'Aucun avis avec cette note.';

	/// fr: 'Modifier'
	String get edit => 'Modifier';

	/// fr: 'Annuler'
	String get cancel => 'Annuler';

	/// fr: 'Supprimer'
	String get delete => 'Supprimer';

	/// fr: 'Supprimer ton avis ?'
	String get deleteTitle => 'Supprimer ton avis ?';

	/// fr: 'Les réponses à ton avis seront aussi supprimées.'
	String get deleteMessage => 'Les réponses à ton avis seront aussi supprimées.';

	/// fr: '(modifié)'
	String get edited => '(modifié)';

	/// fr: '${max} caractères maximum.'
	String tooLong({required Object max}) => '${max} caractères maximum.';

	/// fr: 'C’est ton spot : tu ne peux pas lui donner d’avis, mais tu peux répondre aux avis.'
	String get ownSpot => 'C’est ton spot : tu ne peux pas lui donner d’avis, mais tu peux répondre aux avis.';

	/// fr: 'Aucun avis pour le moment. Donne le premier !'
	String get none => 'Aucun avis pour le moment. Donne le premier !';

	/// fr: 'Aucun avis pour le moment.'
	String get noneForAuthor => 'Aucun avis pour le moment.';

	/// fr: 'Connexion requise pour cette action.'
	String get offlineAction => 'Connexion requise pour cette action.';

	/// fr: 'Voir plus d’avis'
	String get showMore => 'Voir plus d’avis';

	/// fr: 'Répondre'
	String get reply => 'Répondre';

	/// fr: '(one) {Voir la réponse} (other) {Voir les ${n} réponses}'
	String showReplies({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: 'Voir la réponse',
		other: 'Voir les ${n} réponses',
	);

	/// fr: 'Masquer les réponses'
	String get hideReplies => 'Masquer les réponses';

	/// fr: 'Ta réponse'
	String get replyHint => 'Ta réponse';

	/// fr: 'Envoyer'
	String get send => 'Envoyer';

	/// fr: 'Écris quelque chose avant d’envoyer.'
	String get replyEmpty => 'Écris quelque chose avant d’envoyer.';

	/// fr: 'Voir plus de réponses'
	String get showMoreReplies => 'Voir plus de réponses';

	/// fr: 'Supprimer la réponse ?'
	String get deleteReplyTitle => 'Supprimer la réponse ?';

	/// fr: 'Cette action est définitive.'
	String get deleteReplyMessage => 'Cette action est définitive.';
}

// Path: spot.composer
class Translations$spot$composer$fr {
	Translations$spot$composer$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Ton avis'
	String get title => 'Ton avis';

	/// fr: 'Fermer sans publier'
	String get close => 'Fermer sans publier';

	/// fr: 'Quelle note donnes-tu ?'
	String get ratingQuestion => 'Quelle note donnes-tu ?';

	/// fr: 'Touche une étoile pour noter'
	String get ratingHint => 'Touche une étoile pour noter';

	late final Translations$spot$composer$ratingLabels$fr ratingLabels = Translations$spot$composer$ratingLabels$fr.internal(_root);

	/// fr: 'Ce que tu as aimé'
	String get highlights => 'Ce que tu as aimé';

	/// fr: 'Raconte ton expérience'
	String get story => 'Raconte ton expérience';

	/// fr: 'Ambiance, accueil, ce qu’il faut savoir…'
	String get storyHint => 'Ambiance, accueil, ce qu’il faut savoir…';

	/// fr: '${n} / ${max} · optionnel'
	String counter({required Object n, required Object max}) => '${n} / ${max} · optionnel';

	/// fr: 'Tes photos'
	String get photos => 'Tes photos';

	/// fr: 'Ajouter des photos'
	String get addPhotos => 'Ajouter des photos';

	/// fr: 'Retirer la photo'
	String get removePhoto => 'Retirer la photo';

	/// fr: 'Publier mon avis'
	String get publish => 'Publier mon avis';

	/// fr: 'Enregistrer mon avis'
	String get update => 'Enregistrer mon avis';

	/// fr: 'Supprimer mon avis'
	String get delete => 'Supprimer mon avis';
}

// Path: spot.media
class Translations$spot$media$fr {
	Translations$spot$media$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: '${current} / ${total}'
	String position({required Object current, required Object total}) => '${current} / ${total}';

	/// fr: 'Lire la vidéo'
	String get play => 'Lire la vidéo';

	/// fr: 'Mettre en pause'
	String get pause => 'Mettre en pause';

	/// fr: 'Couper le son'
	String get mute => 'Couper le son';

	/// fr: 'Activer le son'
	String get unmute => 'Activer le son';

	/// fr: 'Impossible de lire cette vidéo.'
	String get videoError => 'Impossible de lire cette vidéo.';

	/// fr: 'Fermer'
	String get close => 'Fermer';

	/// fr: 'Photo de ${name}'
	String photoBy({required Object name}) => 'Photo de ${name}';

	/// fr: 'Dans son avis · ${time}'
	String inReview({required Object time}) => 'Dans son avis · ${time}';

	/// fr: 'Photo du spot'
	String get spotPhoto => 'Photo du spot';

	/// fr: 'Voir l’avis'
	String get seeReview => 'Voir l’avis';

	/// fr: 'Photo ${n}'
	String thumbnail({required Object n}) => 'Photo ${n}';
}

// Path: spotEditor.steps
class Translations$spotEditor$steps$fr {
	Translations$spotEditor$steps$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Étapes'
	String get label => 'Étapes';

	/// fr: 'Étape ${n} sur ${total} : ${name}'
	String step({required Object n, required Object total, required Object name}) => 'Étape ${n} sur ${total} : ${name}';
}

// Path: spotEditor.sections
class Translations$spotEditor$sections$fr {
	Translations$spotEditor$sections$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Photos'
	String get photos => 'Photos';

	/// fr: 'Infos'
	String get info => 'Infos';

	/// fr: 'Catégorie'
	String get category => 'Catégorie';

	/// fr: 'Lieu'
	String get location => 'Lieu';

	/// fr: 'Tags'
	String get tags => 'Tags';
}

// Path: spotEditor.info
class Translations$spotEditor$info$fr {
	Translations$spotEditor$info$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Parle-nous du spot'
	String get title => 'Parle-nous du spot';
}

// Path: spotEditor.issues
class Translations$spotEditor$issues$fr {
	Translations$spotEditor$issues$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Au moins ${min} caractères.'
	String titleTooShort({required Object min}) => 'Au moins ${min} caractères.';

	/// fr: '${max} caractères maximum.'
	String titleTooLong({required Object max}) => '${max} caractères maximum.';

	/// fr: '${max} caractères maximum.'
	String descriptionTooLong({required Object max}) => '${max} caractères maximum.';

	/// fr: 'Choisis une catégorie.'
	String get categoryMissing => 'Choisis une catégorie.';

	/// fr: 'Indique l’adresse du lieu.'
	String get addressMissing => 'Indique l’adresse du lieu.';

	/// fr: '${max} caractères maximum.'
	String addressTooLong({required Object max}) => '${max} caractères maximum.';

	/// fr: 'Déplace la carte pour placer le pin, ou cherche une adresse.'
	String get locationMissing => 'Déplace la carte pour placer le pin, ou cherche une adresse.';

	/// fr: 'Ajoute au moins une photo.'
	String get mediaMissing => 'Ajoute au moins une photo.';

	/// fr: '${max} photos maximum.'
	String tooManyMedia({required Object max}) => '${max} photos maximum.';

	/// fr: '${max} tags maximum.'
	String tooManyTags({required Object max}) => '${max} tags maximum.';
}

// Path: spotEditor.tags
class Translations$spotEditor$tags$fr {
	Translations$spotEditor$tags$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Derniers détails'
	String get title => 'Derniers détails';

	/// fr: 'Ajouter un tag'
	String get hint => 'Ajouter un tag';

	/// fr: 'Ajouter le tag'
	String get add => 'Ajouter le tag';

	/// fr: 'Retirer le tag ${tag}'
	String remove({required Object tag}) => 'Retirer le tag ${tag}';

	/// fr: 'Suggestions'
	String get suggestions => 'Suggestions';

	/// fr: 'Aperçu sur la carte'
	String get preview => 'Aperçu sur la carte';

	late final Translations$spotEditor$tags$suggested$fr suggested = Translations$spotEditor$tags$suggested$fr.internal(_root);
}

// Path: spotEditor.discard
class Translations$spotEditor$discard$fr {
	Translations$spotEditor$discard$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Quitter sans enregistrer ?'
	String get title => 'Quitter sans enregistrer ?';

	/// fr: 'Tes modifications seront perdues.'
	String get message => 'Tes modifications seront perdues.';

	/// fr: 'Quitter'
	String get confirm => 'Quitter';

	/// fr: 'Rester'
	String get cancel => 'Rester';
}

// Path: spotEditor.photos
class Translations$spotEditor$photos$fr {
	Translations$spotEditor$photos$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Tes photos'
	String get title => 'Tes photos';

	/// fr: 'La première photo sert de couverture sur la carte.'
	String get subtitle => 'La première photo sert de couverture sur la carte.';

	/// fr: 'Couverture'
	String get cover => 'Couverture';

	/// fr: 'Appareil'
	String get camera => 'Appareil';

	/// fr: 'Galerie'
	String get gallery => 'Galerie';

	/// fr: 'Ajouter une photo'
	String get add => 'Ajouter une photo';

	/// fr: 'Ajouter'
	String get addShort => 'Ajouter';

	/// fr: 'Maintiens pour réordonner'
	String get reorderHint => 'Maintiens pour réordonner';

	/// fr: 'Avancer la photo ${n}'
	String moveEarlier({required Object n}) => 'Avancer la photo ${n}';

	/// fr: 'Reculer la photo ${n}'
	String moveLater({required Object n}) => 'Reculer la photo ${n}';

	/// fr: 'Retirer la photo ${n}'
	String remove({required Object n}) => 'Retirer la photo ${n}';

	/// fr: 'Annoter la photo ${n}'
	String annotate({required Object n}) => 'Annoter la photo ${n}';

	/// fr: '${count} / ${max}'
	String counter({required Object count, required Object max}) => '${count} / ${max}';

	/// fr: 'Vidéo'
	String get video => 'Vidéo';

	/// fr: 'Aperçu indisponible'
	String get unreadable => 'Aperçu indisponible';
}

// Path: spotEditor.annotation
class Translations$spotEditor$annotation$fr {
	Translations$spotEditor$annotation$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Annoter'
	String get title => 'Annoter';

	/// fr: 'Dessine sur la photo avec ton doigt.'
	String get hint => 'Dessine sur la photo avec ton doigt.';

	/// fr: 'Terminer'
	String get done => 'Terminer';

	/// fr: 'Annuler le dernier trait'
	String get undo => 'Annuler le dernier trait';

	/// fr: 'Tout effacer'
	String get clear => 'Tout effacer';

	/// fr: 'Couleur ${n}'
	String color({required Object n}) => 'Couleur ${n}';

	/// fr: 'Photo à annoter'
	String get canvas => 'Photo à annoter';
}

// Path: spotEditor.location
class Translations$spotEditor$location$fr {
	Translations$spotEditor$location$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Où se trouve le spot ?'
	String get title => 'Où se trouve le spot ?';

	/// fr: 'Ma position'
	String get useMyPosition => 'Ma position';

	/// fr: 'Déplace la carte pour placer le pin'
	String get mapHint => 'Déplace la carte pour placer le pin';

	/// fr: 'Adresse'
	String get address => 'Adresse';

	/// fr: 'Cherche une adresse ou saisis-la'
	String get addressHint => 'Cherche une adresse ou saisis-la';

	/// fr: 'Recherche…'
	String get searching => 'Recherche…';

	/// fr: 'Aucune adresse trouvée.'
	String get noSuggestion => 'Aucune adresse trouvée.';

	/// fr: 'Recherche indisponible, saisis l’adresse à la main.'
	String get searchUnavailable => 'Recherche indisponible, saisis l’adresse à la main.';

	/// fr: '${latitude}, ${longitude}'
	String positioned({required Object latitude, required Object longitude}) => '${latitude}, ${longitude}';

	/// fr: 'Aucune position pour le moment'
	String get notPositioned => 'Aucune position pour le moment';

	/// fr: 'Adresse à préciser'
	String get noAddress => 'Adresse à préciser';
}

// Path: spotEditor.menu
class Translations$spotEditor$menu$fr {
	Translations$spotEditor$menu$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Actions sur le spot'
	String get tooltip => 'Actions sur le spot';

	/// fr: 'Modifier'
	String get edit => 'Modifier';

	/// fr: 'Supprimer'
	String get delete => 'Supprimer';
}

// Path: spotEditor.deleteDialog
class Translations$spotEditor$deleteDialog$fr {
	Translations$spotEditor$deleteDialog$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Supprimer ce spot ?'
	String get title => 'Supprimer ce spot ?';

	/// fr: 'Ses avis et ses photos seront supprimés aussi. Cette action est définitive.'
	String get message => 'Ses avis et ses photos seront supprimés aussi. Cette action est définitive.';

	/// fr: 'Supprimer'
	String get confirm => 'Supprimer';

	/// fr: 'Annuler'
	String get cancel => 'Annuler';
}

// Path: spotEditor.offline
class Translations$spotEditor$offline$fr {
	Translations$spotEditor$offline$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Enregistrer hors ligne'
	String get saveOffline => 'Enregistrer hors ligne';

	/// fr: 'Spot enregistré. Il sera publié au retour du réseau.'
	String get queued => 'Spot enregistré. Il sera publié au retour du réseau.';

	/// fr: 'Hors ligne, un spot ne peut pas être modifié. Réessaie avec du réseau.'
	String get editUnavailable => 'Hors ligne, un spot ne peut pas être modifié. Réessaie avec du réseau.';

	/// fr: '(one) {${n} spot en attente} (other) {${n} spots en attente}'
	String banner({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: '${n} spot en attente',
		other: '${n} spots en attente',
	);

	/// fr: 'Spots en attente de publication'
	String get sheetTitle => 'Spots en attente de publication';

	/// fr: 'Ils sont gardés sur cet appareil et partent dès que le réseau revient.'
	String get sheetHint => 'Ils sont gardés sur cet appareil et partent dès que le réseau revient.';

	/// fr: 'En attente du réseau'
	String get waiting => 'En attente du réseau';

	/// fr: 'Publication refusée'
	String get failed => 'Publication refusée';

	/// fr: 'Réessayer de publier ${title}'
	String retry({required Object title}) => 'Réessayer de publier ${title}';

	/// fr: 'Retirer ${title} de la file'
	String remove({required Object title}) => 'Retirer ${title} de la file';

	/// fr: 'Adresse à confirmer'
	String get needsLocation => 'Adresse à confirmer';

	/// fr: 'Confirmer l’adresse de ${title}'
	String confirm({required Object title}) => 'Confirmer l’adresse de ${title}';

	/// fr: 'Où se trouve ${title} ?'
	String confirmTitle({required Object title}) => 'Où se trouve ${title} ?';

	/// fr: 'Complète l’adresse si besoin, puis choisis le bon lieu.'
	String get confirmHint => 'Complète l’adresse si besoin, puis choisis le bon lieu.';
}

// Path: spot.reviews.filters
class Translations$spot$reviews$filters$fr {
	Translations$spot$reviews$filters$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Tous'
	String get all => 'Tous';

	/// fr: '5 ★'
	String get fiveStars => '5 ★';

	/// fr: '4 ★'
	String get fourStars => '4 ★';

	/// fr: '3 ★ et moins'
	String get threeOrLess => '3 ★ et moins';
}

// Path: spot.reviews.sort
class Translations$spot$reviews$sort$fr {
	Translations$spot$reviews$sort$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Trier les avis'
	String get label => 'Trier les avis';

	/// fr: 'Plus récents'
	String get recent => 'Plus récents';

	/// fr: 'Mieux notés'
	String get best => 'Mieux notés';
}

// Path: spot.composer.ratingLabels
class Translations$spot$composer$ratingLabels$fr {
	Translations$spot$composer$ratingLabels$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Décevant'
	String get poor => 'Décevant';

	/// fr: 'Bof'
	String get meh => 'Bof';

	/// fr: 'Correct'
	String get okay => 'Correct';

	/// fr: 'Très bien'
	String get good => 'Très bien';

	/// fr: 'Excellent'
	String get excellent => 'Excellent';
}

// Path: spotEditor.tags.suggested
class Translations$spotEditor$tags$suggested$fr {
	Translations$spotEditor$tags$suggested$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	List<String> get cafe => [
		'cosy',
		'terrasse',
		'brunch',
		'wifi',
	];
	List<String> get viewpoint => [
		'panorama',
		'coucher-de-soleil',
		'photo',
		'balade',
	];
	List<String> get streetArt => [
		'fresque',
		'graffiti',
		'photo',
		'urbain',
	];
	List<String> get restaurant => [
		'terrasse',
		'en-famille',
		'végétarien',
		'pas-cher',
	];
	List<String> get park => [
		'nature',
		'balade',
		'pique-nique',
		'calme',
	];
	List<String> get other => [
		'nature',
		'balade',
		'photo',
		'insolite',
	];
}

/// The flat map containing all translations for locale <fr>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on Translations {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'app.title' => 'SpotShare',
			'welcome.tagline' => 'Partage tes meilleurs spots',
			'welcome.start' => 'Commencer',
			'welcome.alreadyHaveAccount' => 'J’ai déjà un compte',
			'auth.email' => 'E-mail',
			'auth.password' => 'Mot de passe',
			'auth.showPassword' => 'Afficher le mot de passe',
			'auth.hidePassword' => 'Masquer le mot de passe',
			'auth.invalidEmail' => 'Saisis un e-mail valide.',
			'auth.passwordRequired' => 'Saisis ton mot de passe.',
			'auth.passwordTooShort' => ({required Object min}) => 'Au moins ${min} caractères.',
			'auth.continueWithGoogle' => 'Continuer avec Google',
			'login.title' => 'Connexion',
			'login.submit' => 'Se connecter',
			'login.forgotPassword' => 'Mot de passe oublié ?',
			'signUp.title' => 'Crée ton compte',
			'signUp.submit' => 'Créer mon compte',
			'forgotPassword.title' => 'Mot de passe oublié',
			'forgotPassword.hint' => 'Saisis ton e-mail, on t’envoie un lien pour choisir un nouveau mot de passe.',
			'forgotPassword.submit' => 'Envoyer le lien',
			'forgotPassword.sent' => 'Si un compte existe pour cet e-mail, un lien vient de t’être envoyé.',
			'onboarding.title' => 'Trouve tes spots',
			'onboarding.subtitle' => 'Cafés, points de vue, street art : découvre les lieux partagés près de chez toi.',
			'onboarding.next' => 'Continuer',
			'profile.setupTitle' => 'Ton profil',
			'profile.setupHint' => 'Choisis comment la communauté te verra.',
			'profile.setupSubmit' => 'C’est parti',
			'profile.displayName' => 'Nom affiché',
			'profile.displayNameTooShort' => ({required Object min}) => 'Au moins ${min} caractères.',
			'profile.tooLong' => ({required Object max}) => '${max} caractères maximum.',
			'profile.bio' => 'Bio',
			'profile.bioHint' => 'Quelques mots sur toi (facultatif)',
			'profile.changeAvatar' => 'Changer la photo de profil',
			'profile.signOut' => 'Se déconnecter',
			'common.takePhoto' => 'Prendre une photo',
			'common.chooseFromGallery' => 'Choisir dans la galerie',
			'errors.network.title' => 'Pas de connexion',
			'errors.network.message' => 'Connexion impossible. Vérifie ton réseau.',
			'errors.unauthenticated.title' => 'Connexion requise',
			'errors.unauthenticated.message' => 'Connecte-toi pour continuer.',
			'errors.permissionDenied.title' => 'Action non autorisée',
			'errors.permissionDenied.message' => 'Tu n’as pas les droits pour cette action.',
			'errors.notFound.title' => 'Introuvable',
			'errors.notFound.message' => 'Contenu introuvable.',
			'errors.invalidCredentials.title' => 'Identifiants incorrects',
			'errors.invalidCredentials.message' => 'Vérifie ton e-mail et ton mot de passe.',
			'errors.emailAlreadyUsed.title' => 'E-mail déjà utilisé',
			'errors.emailAlreadyUsed.message' => 'Un compte existe déjà avec cet e-mail. Connecte-toi.',
			'errors.weakPassword.title' => 'Mot de passe trop faible',
			'errors.weakPassword.message' => 'Choisis un mot de passe plus long.',
			'errors.locationDenied.title' => 'Localisation refusée',
			'errors.locationDenied.message' => 'Autorise la localisation pour voir les spots autour de toi.',
			'errors.locationUnavailable.title' => 'Position introuvable',
			'errors.locationUnavailable.message' => 'Impossible d’obtenir ta position. Vérifie que la localisation est activée.',
			'errors.unknown.title' => 'Oups',
			'errors.unknown.message' => 'Une erreur est survenue. Réessaie.',
			'errors.retry' => 'Réessayer',
			'errors.close' => 'Fermer',
			'errors.backHome' => 'Retour à l’accueil',
			'map.searchHint' => 'Rechercher un spot, un tag…',
			'map.all' => 'Tous',
			'map.recenter' => 'Recentrer sur ma position',
			'map.tab' => 'Carte',
			'map.addSpot' => 'Ajouter un spot',
			'map.view2d' => '2D',
			'map.view3d' => '3D',
			'map.switchTo2d' => 'Passer en vue 2D',
			'map.switchTo3d' => 'Passer en vue 3D',
			'map.profile' => 'Mon profil',
			'map.feed' => 'Flux',
			'map.feedSoon' => 'Le flux arrive bientôt.',
			'map.nearbyCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, zero: 'Aucun spot autour de toi', one: '${n} spot autour de toi', other: '${n} spots autour de toi', ), 
			'map.areaCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, zero: 'Aucun spot dans cette zone', one: '${n} spot dans cette zone', other: '${n} spots dans cette zone', ), 
			'map.noMatch' => 'Aucun spot ne correspond à ta recherche.',
			'map.cluster' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: '${n} spot regroupé', other: '${n} spots regroupés', ), 
			'map.meters' => ({required Object n}) => '${n} m',
			'map.kilometers' => ({required Object n}) => '${n} km',
			'map.defaultCenter' => 'Carte centrée sur Paris en attendant ta position.',
			'map.empty' => 'Aucun spot par ici pour l’instant. Ajoute le premier !',
			'map.noReviews' => 'Pas encore d’avis',
			'map.reviewCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: '${n} avis', other: '${n} avis', ), 
			'spot.backToMap' => 'Retour à la carte',
			'spot.category.cafe' => 'Café',
			'spot.category.viewpoint' => 'Point de vue',
			'spot.category.streetArt' => 'Street art',
			'spot.category.restaurant' => 'Restaurant',
			'spot.category.park' => 'Parc',
			'spot.category.other' => 'Autre',
			'spot.separator' => ' · ',
			'spot.noRating' => 'Pas encore de note',
			'spot.ratingCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: '${n} avis', other: '${n} avis', ), 
			'spot.by' => ({required Object name}) => 'par ${name}',
			'spot.unknownAuthor' => 'Auteur inconnu',
			'spot.copyAddress' => 'Copier l’adresse',
			'spot.addressCopied' => 'Adresse copiée',
			'spot.readMore' => 'Lire la suite',
			'spot.readLess' => 'Réduire',
			'spot.go' => 'Y aller',
			'spot.goWithTime' => ({required Object n}) => 'Y aller · ${n} min',
			'spot.favorite.add' => 'Ajouter aux favoris',
			'spot.favorite.remove' => 'Retirer des favoris',
			'spot.sections.overview' => 'Aperçu',
			'spot.sections.place' => 'Lieu',
			'spot.sections.reviews' => 'Avis',
			'spot.overview.openPhotos' => 'Voir les photos en grand',
			'spot.overview.mediaCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: '1 / ${n} photo', other: '1 / ${n} photos', ), 
			'spot.overview.meta' => ({required Object category, required Object distance, required Object minutes}) => '${category} · ${distance} · ${minutes} min',
			'spot.place.title' => 'Où c’est',
			'spot.place.meters' => ({required Object n}) => '${n} m',
			'spot.place.kilometers' => ({required Object n}) => '${n} km',
			'spot.place.walk' => ({required Object n}) => '${n} min à pied',
			'spot.place.fromYou' => ({required Object distance}) => '${distance} de toi',
			'spot.place.otherModes' => ({required Object bike, required Object car}) => '${bike} min à vélo · ${car} min en voiture',
			'spot.place.estimate' => 'Estimation à vol d’oiseau',
			'spot.place.openInMaps' => 'Ouvrir dans Plans',
			'spot.place.mapsUnavailable' => 'Impossible d’ouvrir l’application de cartes.',
			'spot.highlights.calm' => 'Calme',
			'spot.highlights.welcome' => 'Accueil',
			'spot.highlights.goodValue' => 'Prix doux',
			'spot.highlights.terrace' => 'Terrasse',
			'spot.highlights.goodCoffee' => 'Bon café',
			'spot.highlights.workFriendly' => 'Pour bosser',
			'spot.highlights.goodFood' => 'Bonne cuisine',
			'spot.highlights.view' => 'Belle vue',
			'spot.highlights.sunset' => 'Coucher de soleil',
			'spot.highlights.photogenic' => 'Photogénique',
			'spot.highlights.nature' => 'Nature',
			'spot.highlights.familyFriendly' => 'En famille',
			'spot.highlights.original' => 'Original',
			'spot.highlights.easyAccess' => 'Facile d’accès',
			'spot.rateTooltip' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: 'Donner ${n} étoile', other: 'Donner ${n} étoiles', ), 
			'spot.relativeTime.justNow' => 'À l’instant',
			'spot.relativeTime.minutesAgo' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: 'Il y a ${n} minute', other: 'Il y a ${n} minutes', ), 
			'spot.relativeTime.hoursAgo' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: 'Il y a ${n} heure', other: 'Il y a ${n} heures', ), 
			'spot.relativeTime.daysAgo' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: 'Il y a ${n} jour', other: 'Il y a ${n} jours', ), 
			'spot.reviews.seeAll' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: 'Voir l’avis', other: 'Voir les ${n} avis', ), 
			'spot.reviews.write' => 'Donner mon avis',
			'spot.reviews.editMine' => 'Modifier mon avis',
			'spot.reviews.you' => 'Toi',
			'spot.reviews.published' => 'Merci, ton avis est publié !',
			'spot.reviews.backToSpot' => 'Retour à la fiche',
			'spot.reviews.openPhoto' => ({required Object n}) => 'Agrandir la photo ${n}',
			'spot.reviews.distribution' => ({required Object stars, required Object n}) => '${stars} étoiles : ${n} avis',
			'spot.reviews.filters.all' => 'Tous',
			'spot.reviews.filters.fiveStars' => '5 ★',
			'spot.reviews.filters.fourStars' => '4 ★',
			'spot.reviews.filters.threeOrLess' => '3 ★ et moins',
			'spot.reviews.sort.label' => 'Trier les avis',
			'spot.reviews.sort.recent' => 'Plus récents',
			'spot.reviews.sort.best' => 'Mieux notés',
			'spot.reviews.noMatch' => 'Aucun avis avec cette note.',
			'spot.reviews.edit' => 'Modifier',
			'spot.reviews.cancel' => 'Annuler',
			'spot.reviews.delete' => 'Supprimer',
			'spot.reviews.deleteTitle' => 'Supprimer ton avis ?',
			'spot.reviews.deleteMessage' => 'Les réponses à ton avis seront aussi supprimées.',
			'spot.reviews.edited' => '(modifié)',
			'spot.reviews.tooLong' => ({required Object max}) => '${max} caractères maximum.',
			'spot.reviews.ownSpot' => 'C’est ton spot : tu ne peux pas lui donner d’avis, mais tu peux répondre aux avis.',
			'spot.reviews.none' => 'Aucun avis pour le moment. Donne le premier !',
			'spot.reviews.noneForAuthor' => 'Aucun avis pour le moment.',
			'spot.reviews.offlineAction' => 'Connexion requise pour cette action.',
			'spot.reviews.showMore' => 'Voir plus d’avis',
			'spot.reviews.reply' => 'Répondre',
			'spot.reviews.showReplies' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: 'Voir la réponse', other: 'Voir les ${n} réponses', ), 
			'spot.reviews.hideReplies' => 'Masquer les réponses',
			'spot.reviews.replyHint' => 'Ta réponse',
			'spot.reviews.send' => 'Envoyer',
			'spot.reviews.replyEmpty' => 'Écris quelque chose avant d’envoyer.',
			'spot.reviews.showMoreReplies' => 'Voir plus de réponses',
			'spot.reviews.deleteReplyTitle' => 'Supprimer la réponse ?',
			'spot.reviews.deleteReplyMessage' => 'Cette action est définitive.',
			'spot.composer.title' => 'Ton avis',
			'spot.composer.close' => 'Fermer sans publier',
			'spot.composer.ratingQuestion' => 'Quelle note donnes-tu ?',
			'spot.composer.ratingHint' => 'Touche une étoile pour noter',
			'spot.composer.ratingLabels.poor' => 'Décevant',
			'spot.composer.ratingLabels.meh' => 'Bof',
			'spot.composer.ratingLabels.okay' => 'Correct',
			'spot.composer.ratingLabels.good' => 'Très bien',
			'spot.composer.ratingLabels.excellent' => 'Excellent',
			'spot.composer.highlights' => 'Ce que tu as aimé',
			'spot.composer.story' => 'Raconte ton expérience',
			'spot.composer.storyHint' => 'Ambiance, accueil, ce qu’il faut savoir…',
			'spot.composer.counter' => ({required Object n, required Object max}) => '${n} / ${max} · optionnel',
			'spot.composer.photos' => 'Tes photos',
			'spot.composer.addPhotos' => 'Ajouter des photos',
			'spot.composer.removePhoto' => 'Retirer la photo',
			'spot.composer.publish' => 'Publier mon avis',
			'spot.composer.update' => 'Enregistrer mon avis',
			'spot.composer.delete' => 'Supprimer mon avis',
			'spot.media.position' => ({required Object current, required Object total}) => '${current} / ${total}',
			'spot.media.play' => 'Lire la vidéo',
			'spot.media.pause' => 'Mettre en pause',
			'spot.media.mute' => 'Couper le son',
			'spot.media.unmute' => 'Activer le son',
			'spot.media.videoError' => 'Impossible de lire cette vidéo.',
			'spot.media.close' => 'Fermer',
			'spot.media.photoBy' => ({required Object name}) => 'Photo de ${name}',
			'spot.media.inReview' => ({required Object time}) => 'Dans son avis · ${time}',
			'spot.media.spotPhoto' => 'Photo du spot',
			'spot.media.seeReview' => 'Voir l’avis',
			'spot.media.thumbnail' => ({required Object n}) => 'Photo ${n}',
			'spotEditor.published' => 'Spot publié !',
			'spotEditor.createTitle' => 'Nouveau spot',
			'spotEditor.editTitle' => 'Modifier le spot',
			'spotEditor.publish' => 'Publier',
			'spotEditor.save' => 'Enregistrer',
			'spotEditor.close' => 'Fermer sans enregistrer',
			'spotEditor.back' => 'Retour',
			'spotEditor.next' => 'Continuer',
			'spotEditor.steps.label' => 'Étapes',
			'spotEditor.steps.step' => ({required Object n, required Object total, required Object name}) => 'Étape ${n} sur ${total} : ${name}',
			'spotEditor.sections.photos' => 'Photos',
			'spotEditor.sections.info' => 'Infos',
			'spotEditor.sections.category' => 'Catégorie',
			'spotEditor.sections.location' => 'Lieu',
			'spotEditor.sections.tags' => 'Tags',
			'spotEditor.info.title' => 'Parle-nous du spot',
			'spotEditor.title' => 'Titre',
			'spotEditor.titleHint' => 'Le nom du lieu',
			'spotEditor.description' => 'Description',
			'spotEditor.descriptionHint' => 'Ce qui rend ce lieu spécial (facultatif)',
			'spotEditor.issues.titleTooShort' => ({required Object min}) => 'Au moins ${min} caractères.',
			'spotEditor.issues.titleTooLong' => ({required Object max}) => '${max} caractères maximum.',
			'spotEditor.issues.descriptionTooLong' => ({required Object max}) => '${max} caractères maximum.',
			'spotEditor.issues.categoryMissing' => 'Choisis une catégorie.',
			'spotEditor.issues.addressMissing' => 'Indique l’adresse du lieu.',
			'spotEditor.issues.addressTooLong' => ({required Object max}) => '${max} caractères maximum.',
			'spotEditor.issues.locationMissing' => 'Déplace la carte pour placer le pin, ou cherche une adresse.',
			'spotEditor.issues.mediaMissing' => 'Ajoute au moins une photo.',
			'spotEditor.issues.tooManyMedia' => ({required Object max}) => '${max} photos maximum.',
			'spotEditor.issues.tooManyTags' => ({required Object max}) => '${max} tags maximum.',
			'spotEditor.tags.title' => 'Derniers détails',
			'spotEditor.tags.hint' => 'Ajouter un tag',
			'spotEditor.tags.add' => 'Ajouter le tag',
			'spotEditor.tags.remove' => ({required Object tag}) => 'Retirer le tag ${tag}',
			'spotEditor.tags.suggestions' => 'Suggestions',
			'spotEditor.tags.preview' => 'Aperçu sur la carte',
			'spotEditor.tags.suggested.cafe.0' => 'cosy',
			'spotEditor.tags.suggested.cafe.1' => 'terrasse',
			'spotEditor.tags.suggested.cafe.2' => 'brunch',
			'spotEditor.tags.suggested.cafe.3' => 'wifi',
			'spotEditor.tags.suggested.viewpoint.0' => 'panorama',
			'spotEditor.tags.suggested.viewpoint.1' => 'coucher-de-soleil',
			'spotEditor.tags.suggested.viewpoint.2' => 'photo',
			'spotEditor.tags.suggested.viewpoint.3' => 'balade',
			'spotEditor.tags.suggested.streetArt.0' => 'fresque',
			'spotEditor.tags.suggested.streetArt.1' => 'graffiti',
			'spotEditor.tags.suggested.streetArt.2' => 'photo',
			'spotEditor.tags.suggested.streetArt.3' => 'urbain',
			'spotEditor.tags.suggested.restaurant.0' => 'terrasse',
			'spotEditor.tags.suggested.restaurant.1' => 'en-famille',
			'spotEditor.tags.suggested.restaurant.2' => 'végétarien',
			'spotEditor.tags.suggested.restaurant.3' => 'pas-cher',
			'spotEditor.tags.suggested.park.0' => 'nature',
			'spotEditor.tags.suggested.park.1' => 'balade',
			'spotEditor.tags.suggested.park.2' => 'pique-nique',
			'spotEditor.tags.suggested.park.3' => 'calme',
			'spotEditor.tags.suggested.other.0' => 'nature',
			'spotEditor.tags.suggested.other.1' => 'balade',
			'spotEditor.tags.suggested.other.2' => 'photo',
			'spotEditor.tags.suggested.other.3' => 'insolite',
			'spotEditor.discard.title' => 'Quitter sans enregistrer ?',
			'spotEditor.discard.message' => 'Tes modifications seront perdues.',
			'spotEditor.discard.confirm' => 'Quitter',
			'spotEditor.discard.cancel' => 'Rester',
			'spotEditor.photos.title' => 'Tes photos',
			'spotEditor.photos.subtitle' => 'La première photo sert de couverture sur la carte.',
			'spotEditor.photos.cover' => 'Couverture',
			'spotEditor.photos.camera' => 'Appareil',
			'spotEditor.photos.gallery' => 'Galerie',
			'spotEditor.photos.add' => 'Ajouter une photo',
			'spotEditor.photos.addShort' => 'Ajouter',
			'spotEditor.photos.reorderHint' => 'Maintiens pour réordonner',
			'spotEditor.photos.moveEarlier' => ({required Object n}) => 'Avancer la photo ${n}',
			'spotEditor.photos.moveLater' => ({required Object n}) => 'Reculer la photo ${n}',
			'spotEditor.photos.remove' => ({required Object n}) => 'Retirer la photo ${n}',
			'spotEditor.photos.annotate' => ({required Object n}) => 'Annoter la photo ${n}',
			'spotEditor.photos.counter' => ({required Object count, required Object max}) => '${count} / ${max}',
			'spotEditor.photos.video' => 'Vidéo',
			'spotEditor.photos.unreadable' => 'Aperçu indisponible',
			'spotEditor.annotation.title' => 'Annoter',
			'spotEditor.annotation.hint' => 'Dessine sur la photo avec ton doigt.',
			'spotEditor.annotation.done' => 'Terminer',
			'spotEditor.annotation.undo' => 'Annuler le dernier trait',
			'spotEditor.annotation.clear' => 'Tout effacer',
			'spotEditor.annotation.color' => ({required Object n}) => 'Couleur ${n}',
			'spotEditor.annotation.canvas' => 'Photo à annoter',
			'spotEditor.location.title' => 'Où se trouve le spot ?',
			'spotEditor.location.useMyPosition' => 'Ma position',
			'spotEditor.location.mapHint' => 'Déplace la carte pour placer le pin',
			'spotEditor.location.address' => 'Adresse',
			'spotEditor.location.addressHint' => 'Cherche une adresse ou saisis-la',
			'spotEditor.location.searching' => 'Recherche…',
			'spotEditor.location.noSuggestion' => 'Aucune adresse trouvée.',
			'spotEditor.location.searchUnavailable' => 'Recherche indisponible, saisis l’adresse à la main.',
			'spotEditor.location.positioned' => ({required Object latitude, required Object longitude}) => '${latitude}, ${longitude}',
			'spotEditor.location.notPositioned' => 'Aucune position pour le moment',
			'spotEditor.location.noAddress' => 'Adresse à préciser',
			'spotEditor.menu.tooltip' => 'Actions sur le spot',
			'spotEditor.menu.edit' => 'Modifier',
			'spotEditor.menu.delete' => 'Supprimer',
			'spotEditor.deleteDialog.title' => 'Supprimer ce spot ?',
			'spotEditor.deleteDialog.message' => 'Ses avis et ses photos seront supprimés aussi. Cette action est définitive.',
			'spotEditor.deleteDialog.confirm' => 'Supprimer',
			'spotEditor.deleteDialog.cancel' => 'Annuler',
			'spotEditor.offline.saveOffline' => 'Enregistrer hors ligne',
			'spotEditor.offline.queued' => 'Spot enregistré. Il sera publié au retour du réseau.',
			'spotEditor.offline.editUnavailable' => 'Hors ligne, un spot ne peut pas être modifié. Réessaie avec du réseau.',
			'spotEditor.offline.banner' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: '${n} spot en attente', other: '${n} spots en attente', ), 
			'spotEditor.offline.sheetTitle' => 'Spots en attente de publication',
			'spotEditor.offline.sheetHint' => 'Ils sont gardés sur cet appareil et partent dès que le réseau revient.',
			'spotEditor.offline.waiting' => 'En attente du réseau',
			'spotEditor.offline.failed' => 'Publication refusée',
			'spotEditor.offline.retry' => ({required Object title}) => 'Réessayer de publier ${title}',
			'spotEditor.offline.remove' => ({required Object title}) => 'Retirer ${title} de la file',
			'spotEditor.offline.needsLocation' => 'Adresse à confirmer',
			'spotEditor.offline.confirm' => ({required Object title}) => 'Confirmer l’adresse de ${title}',
			'spotEditor.offline.confirmTitle' => ({required Object title}) => 'Où se trouve ${title} ?',
			'spotEditor.offline.confirmHint' => 'Complète l’adresse si besoin, puis choisis le bon lieu.',
			_ => null,
		};
	}
}
