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

	/// fr: 'Les spots que seuls les locaux connaissent.'
	String get title => 'Les spots que seuls les locaux connaissent.';

	/// fr: 'Découvre, partage et garde tes adresses préférées sur une seule carte.'
	String get tagline => 'Découvre, partage et garde tes adresses préférées sur une seule carte.';

	/// fr: 'Commencer'
	String get start => 'Commencer';

	/// fr: 'Belvédère des Quais'
	String get sampleViewpoint => 'Belvédère des Quais';

	/// fr: 'Café des Tanneurs'
	String get sampleCafe => 'Café des Tanneurs';

	/// fr: '${rating} · ${n} avis'
	String cardReviews({required Object rating, required Object n}) => '${rating} · ${n} avis';
}

// Path: auth
class Translations$auth$fr {
	Translations$auth$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Retour'
	String get back => 'Retour';

	/// fr: 'E-mail'
	String get email => 'E-mail';

	/// fr: 'camille@exemple.fr'
	String get emailHint => 'camille@exemple.fr';

	/// fr: '••••••••'
	String get passwordHint => '••••••••';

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

	/// fr: 'Continuer avec Google'
	String get continueWithGoogle => 'Continuer avec Google';

	/// fr: 'ou'
	String get or => 'ou';

	late final Translations$auth$emailStep$fr emailStep = Translations$auth$emailStep$fr.internal(_root);
	late final Translations$auth$passwordStep$fr passwordStep = Translations$auth$passwordStep$fr.internal(_root);
	late final Translations$auth$requirements$fr requirements = Translations$auth$requirements$fr.internal(_root);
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

	/// fr: 'Bienvenue !'
	String get header => 'Bienvenue !';

	/// fr: 'Passer'
	String get skip => 'Passer';

	late final Translations$onboarding$steps$fr steps = Translations$onboarding$steps$fr.internal(_root);
	late final Translations$onboarding$tastes$fr tastes = Translations$onboarding$tastes$fr.internal(_root);
	late final Translations$onboarding$location$fr location = Translations$onboarding$location$fr.internal(_root);
}

// Path: profile
class Translations$profile$fr {
	Translations$profile$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Comment on t’appelle ?'
	String get setupTitle => 'Comment on t’appelle ?';

	/// fr: 'C’est ce que verront les autres sur tes spots.'
	String get setupHint => 'C’est ce que verront les autres sur tes spots.';

	/// fr: 'Continuer'
	String get setupSubmit => 'Continuer';

	/// fr: 'Prénom ou pseudo'
	String get displayName => 'Prénom ou pseudo';

	/// fr: 'Camille'
	String get displayNameHint => 'Camille';

	/// fr: 'Au moins ${min} caractères.'
	String displayNameTooShort({required Object min}) => 'Au moins ${min} caractères.';

	/// fr: '${max} caractères maximum.'
	String tooLong({required Object max}) => '${max} caractères maximum.';

	/// fr: 'Nom d’utilisateur'
	String get username => 'Nom d’utilisateur';

	/// fr: 'camille.spots'
	String get usernameHint => 'camille.spots';

	/// fr: 'De ${min} à ${max} caractères, lettres minuscules, chiffres, points ou tirets bas.'
	String usernameInvalid({required Object min, required Object max}) => 'De ${min} à ${max} caractères, lettres minuscules, chiffres, points ou tirets bas.';

	/// fr: 'Disponible'
	String get usernameAvailable => 'Disponible';

	/// fr: 'Déjà pris'
	String get usernameTaken => 'Déjà pris';

	/// fr: 'Vérification…'
	String get usernameChecking => 'Vérification…';

	/// fr: 'Bio'
	String get bio => 'Bio';

	/// fr: 'Quelques mots sur toi (facultatif)'
	String get bioHint => 'Quelques mots sur toi (facultatif)';

	/// fr: 'Ajouter une photo'
	String get addAvatar => 'Ajouter une photo';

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
	late final Translations$errors$usernameTaken$fr usernameTaken = Translations$errors$usernameTaken$fr.internal(_root);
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
	late final Translations$spot$category$fr category = Translations$spot$category$fr.internal(_root);

	/// fr: 'Pas encore de note'
	String get noRating => 'Pas encore de note';

	/// fr: '(one) {${n} avis} (other) {${n} avis}'
	String ratingCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: '${n} avis',
		other: '${n} avis',
	);

	/// fr: 'Par ${name}'
	String by({required Object name}) => 'Par ${name}';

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

	/// fr: '(one) {Donner ${n} étoile} (other) {Donner ${n} étoiles}'
	String rateTooltip({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: 'Donner ${n} étoile',
		other: 'Donner ${n} étoiles',
	);

	late final Translations$spot$relativeTime$fr relativeTime = Translations$spot$relativeTime$fr.internal(_root);
	late final Translations$spot$reviews$fr reviews = Translations$spot$reviews$fr.internal(_root);
	late final Translations$spot$media$fr media = Translations$spot$media$fr.internal(_root);
}

// Path: spotEditor
class Translations$spotEditor$fr {
	Translations$spotEditor$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Nouveau spot'
	String get createTitle => 'Nouveau spot';

	/// fr: 'Modifier le spot'
	String get editTitle => 'Modifier le spot';

	/// fr: 'Publier'
	String get publish => 'Publier';

	/// fr: 'Enregistrer'
	String get save => 'Enregistrer';

	late final Translations$spotEditor$sections$fr sections = Translations$spotEditor$sections$fr.internal(_root);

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

// Path: auth.emailStep
class Translations$auth$emailStep$fr {
	Translations$auth$emailStep$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Bienvenue sur SpotShare'
	String get title => 'Bienvenue sur SpotShare';

	/// fr: 'Entre ton e-mail pour te connecter ou créer ton compte.'
	String get subtitle => 'Entre ton e-mail pour te connecter ou créer ton compte.';

	/// fr: 'Continuer'
	String get submit => 'Continuer';

	/// fr: 'En continuant, tu acceptes les '
	String get legalPrefix => 'En continuant, tu acceptes les ';

	/// fr: 'Conditions d’utilisation'
	String get terms => 'Conditions d’utilisation';

	/// fr: ' et la '
	String get legalMiddle => ' et la ';

	/// fr: 'Politique de confidentialité'
	String get privacy => 'Politique de confidentialité';

	/// fr: '.'
	String get legalSuffix => '.';
}

// Path: auth.passwordStep
class Translations$auth$passwordStep$fr {
	Translations$auth$passwordStep$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Modifier'
	String get edit => 'Modifier';

	/// fr: 'Mot de passe oublié ?'
	String get forgot => 'Mot de passe oublié ?';

	/// fr: 'Te revoilà !'
	String get signInTitle => 'Te revoilà !';

	/// fr: 'Entre ton mot de passe pour retrouver tes spots.'
	String get signInSubtitle => 'Entre ton mot de passe pour retrouver tes spots.';

	/// fr: 'Se connecter'
	String get signIn => 'Se connecter';

	/// fr: 'Crée ton compte'
	String get signUpTitle => 'Crée ton compte';

	/// fr: 'Cet e-mail est nouveau ici. Choisis un mot de passe pour commencer.'
	String get signUpSubtitle => 'Cet e-mail est nouveau ici. Choisis un mot de passe pour commencer.';

	/// fr: 'Créer mon compte'
	String get signUp => 'Créer mon compte';
}

// Path: auth.requirements
class Translations$auth$requirements$fr {
	Translations$auth$requirements$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: '${min} caractères minimum'
	String minLength({required Object min}) => '${min} caractères minimum';

	/// fr: 'Au moins un chiffre'
	String get digit => 'Au moins un chiffre';

	/// fr: 'Un caractère spécial (optionnel)'
	String get special => 'Un caractère spécial (optionnel)';

	late final Translations$auth$requirements$strength$fr strength = Translations$auth$requirements$strength$fr.internal(_root);
}

// Path: onboarding.steps
class Translations$onboarding$steps$fr {
	Translations$onboarding$steps$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Étapes'
	String get label => 'Étapes';

	/// fr: 'Profil'
	String get profile => 'Profil';

	/// fr: 'Goûts'
	String get tastes => 'Goûts';

	/// fr: 'Position'
	String get location => 'Position';
}

// Path: onboarding.tastes
class Translations$onboarding$tastes$fr {
	Translations$onboarding$tastes$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Qu’est-ce qui te fait sortir ?'
	String get title => 'Qu’est-ce qui te fait sortir ?';

	/// fr: 'Choisis au moins ${min} thèmes, on adaptera la carte pour toi.'
	String subtitle({required Object min}) => 'Choisis au moins ${min} thèmes, on adaptera la carte pour toi.';

	/// fr: 'Thèmes'
	String get group => 'Thèmes';

	/// fr: '(zero) {Continuer} (one) {Continuer · ${n} thème} (other) {Continuer · ${n} thèmes}'
	String submit({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		zero: 'Continuer',
		one: 'Continuer · ${n} thème',
		other: 'Continuer · ${n} thèmes',
	);
}

// Path: onboarding.location
class Translations$onboarding$location$fr {
	Translations$onboarding$location$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Découvre ce qu’il y a autour de toi'
	String get title => 'Découvre ce qu’il y a autour de toi';

	/// fr: 'Active ta position pour voir les spots près de toi et en ajouter en un geste.'
	String get subtitle => 'Active ta position pour voir les spots près de toi et en ajouter en un geste.';

	/// fr: 'Activer la localisation'
	String get enable => 'Activer la localisation';

	/// fr: 'Plus tard'
	String get later => 'Plus tard';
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

// Path: errors.usernameTaken
class Translations$errors$usernameTaken$fr {
	Translations$errors$usernameTaken$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Nom d’utilisateur pris'
	String get title => 'Nom d’utilisateur pris';

	/// fr: 'Quelqu’un vient de le choisir. Essaie-en un autre.'
	String get message => 'Quelqu’un vient de le choisir. Essaie-en un autre.';
}

// Path: errors.weakPassword
class Translations$errors$weakPassword$fr {
	Translations$errors$weakPassword$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Mot de passe trop faible'
	String get title => 'Mot de passe trop faible';

	/// fr: 'Au moins 8 caractères, dont un chiffre.'
	String get message => 'Au moins 8 caractères, dont un chiffre.';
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

	/// fr: 'Avis (${n})'
	String title({required Object n}) => 'Avis (${n})';

	/// fr: 'Ton avis'
	String get yourReview => 'Ton avis';

	/// fr: 'Ajoute un message (facultatif)'
	String get messageHint => 'Ajoute un message (facultatif)';

	/// fr: 'Publier'
	String get publish => 'Publier';

	/// fr: 'Mettre à jour'
	String get update => 'Mettre à jour';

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

// Path: spot.media
class Translations$spot$media$fr {
	Translations$spot$media$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: '${current} sur ${total}'
	String position({required Object current, required Object total}) => '${current} sur ${total}';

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

	/// fr: 'Place le spot avec ta position ou une recherche d’adresse.'
	String get locationMissing => 'Place le spot avec ta position ou une recherche d’adresse.';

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

	/// fr: 'Ajouter un tag'
	String get hint => 'Ajouter un tag';

	/// fr: 'Ajouter le tag'
	String get add => 'Ajouter le tag';

	/// fr: 'Retirer le tag ${tag}'
	String remove({required Object tag}) => 'Retirer le tag ${tag}';

	/// fr: '${count} sur ${max}'
	String counter({required Object count, required Object max}) => '${count} sur ${max}';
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

	/// fr: 'Ajouter une photo'
	String get add => 'Ajouter une photo';

	/// fr: 'Retirer la photo ${n}'
	String remove({required Object n}) => 'Retirer la photo ${n}';

	/// fr: 'Annoter la photo ${n}'
	String annotate({required Object n}) => 'Annoter la photo ${n}';

	/// fr: '${count} sur ${max}'
	String counter({required Object count, required Object max}) => '${count} sur ${max}';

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

	/// fr: 'Utiliser ma position'
	String get useMyPosition => 'Utiliser ma position';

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

	/// fr: 'Position enregistrée (${latitude}, ${longitude})'
	String positioned({required Object latitude, required Object longitude}) => 'Position enregistrée (${latitude}, ${longitude})';

	/// fr: 'Aucune position pour le moment'
	String get notPositioned => 'Aucune position pour le moment';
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

// Path: auth.requirements.strength
class Translations$auth$requirements$strength$fr {
	Translations$auth$requirements$strength$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Faible'
	String get weak => 'Faible';

	/// fr: 'Bon'
	String get good => 'Bon';

	/// fr: 'Fort'
	String get strong => 'Fort';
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
			'welcome.title' => 'Les spots que seuls les locaux connaissent.',
			'welcome.tagline' => 'Découvre, partage et garde tes adresses préférées sur une seule carte.',
			'welcome.start' => 'Commencer',
			'welcome.sampleViewpoint' => 'Belvédère des Quais',
			'welcome.sampleCafe' => 'Café des Tanneurs',
			'welcome.cardReviews' => ({required Object rating, required Object n}) => '${rating} · ${n} avis',
			'auth.back' => 'Retour',
			'auth.email' => 'E-mail',
			'auth.emailHint' => 'camille@exemple.fr',
			'auth.passwordHint' => '••••••••',
			'auth.password' => 'Mot de passe',
			'auth.showPassword' => 'Afficher le mot de passe',
			'auth.hidePassword' => 'Masquer le mot de passe',
			'auth.invalidEmail' => 'Saisis un e-mail valide.',
			'auth.passwordRequired' => 'Saisis ton mot de passe.',
			'auth.continueWithGoogle' => 'Continuer avec Google',
			'auth.or' => 'ou',
			'auth.emailStep.title' => 'Bienvenue sur SpotShare',
			'auth.emailStep.subtitle' => 'Entre ton e-mail pour te connecter ou créer ton compte.',
			'auth.emailStep.submit' => 'Continuer',
			'auth.emailStep.legalPrefix' => 'En continuant, tu acceptes les ',
			'auth.emailStep.terms' => 'Conditions d’utilisation',
			'auth.emailStep.legalMiddle' => ' et la ',
			'auth.emailStep.privacy' => 'Politique de confidentialité',
			'auth.emailStep.legalSuffix' => '.',
			'auth.passwordStep.edit' => 'Modifier',
			'auth.passwordStep.forgot' => 'Mot de passe oublié ?',
			'auth.passwordStep.signInTitle' => 'Te revoilà !',
			'auth.passwordStep.signInSubtitle' => 'Entre ton mot de passe pour retrouver tes spots.',
			'auth.passwordStep.signIn' => 'Se connecter',
			'auth.passwordStep.signUpTitle' => 'Crée ton compte',
			'auth.passwordStep.signUpSubtitle' => 'Cet e-mail est nouveau ici. Choisis un mot de passe pour commencer.',
			'auth.passwordStep.signUp' => 'Créer mon compte',
			'auth.requirements.minLength' => ({required Object min}) => '${min} caractères minimum',
			'auth.requirements.digit' => 'Au moins un chiffre',
			'auth.requirements.special' => 'Un caractère spécial (optionnel)',
			'auth.requirements.strength.weak' => 'Faible',
			'auth.requirements.strength.good' => 'Bon',
			'auth.requirements.strength.strong' => 'Fort',
			'forgotPassword.title' => 'Mot de passe oublié',
			'forgotPassword.hint' => 'Saisis ton e-mail, on t’envoie un lien pour choisir un nouveau mot de passe.',
			'forgotPassword.submit' => 'Envoyer le lien',
			'forgotPassword.sent' => 'Si un compte existe pour cet e-mail, un lien vient de t’être envoyé.',
			'onboarding.header' => 'Bienvenue !',
			'onboarding.skip' => 'Passer',
			'onboarding.steps.label' => 'Étapes',
			'onboarding.steps.profile' => 'Profil',
			'onboarding.steps.tastes' => 'Goûts',
			'onboarding.steps.location' => 'Position',
			'onboarding.tastes.title' => 'Qu’est-ce qui te fait sortir ?',
			'onboarding.tastes.subtitle' => ({required Object min}) => 'Choisis au moins ${min} thèmes, on adaptera la carte pour toi.',
			'onboarding.tastes.group' => 'Thèmes',
			'onboarding.tastes.submit' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, zero: 'Continuer', one: 'Continuer · ${n} thème', other: 'Continuer · ${n} thèmes', ), 
			'onboarding.location.title' => 'Découvre ce qu’il y a autour de toi',
			'onboarding.location.subtitle' => 'Active ta position pour voir les spots près de toi et en ajouter en un geste.',
			'onboarding.location.enable' => 'Activer la localisation',
			'onboarding.location.later' => 'Plus tard',
			'profile.setupTitle' => 'Comment on t’appelle ?',
			'profile.setupHint' => 'C’est ce que verront les autres sur tes spots.',
			'profile.setupSubmit' => 'Continuer',
			'profile.displayName' => 'Prénom ou pseudo',
			'profile.displayNameHint' => 'Camille',
			'profile.displayNameTooShort' => ({required Object min}) => 'Au moins ${min} caractères.',
			'profile.tooLong' => ({required Object max}) => '${max} caractères maximum.',
			'profile.username' => 'Nom d’utilisateur',
			'profile.usernameHint' => 'camille.spots',
			'profile.usernameInvalid' => ({required Object min, required Object max}) => 'De ${min} à ${max} caractères, lettres minuscules, chiffres, points ou tirets bas.',
			'profile.usernameAvailable' => 'Disponible',
			'profile.usernameTaken' => 'Déjà pris',
			'profile.usernameChecking' => 'Vérification…',
			'profile.bio' => 'Bio',
			'profile.bioHint' => 'Quelques mots sur toi (facultatif)',
			'profile.addAvatar' => 'Ajouter une photo',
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
			'errors.usernameTaken.title' => 'Nom d’utilisateur pris',
			'errors.usernameTaken.message' => 'Quelqu’un vient de le choisir. Essaie-en un autre.',
			'errors.weakPassword.title' => 'Mot de passe trop faible',
			'errors.weakPassword.message' => 'Au moins 8 caractères, dont un chiffre.',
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
			'spot.category.cafe' => 'Café',
			'spot.category.viewpoint' => 'Point de vue',
			'spot.category.streetArt' => 'Street art',
			'spot.category.restaurant' => 'Restaurant',
			'spot.category.park' => 'Parc',
			'spot.category.other' => 'Autre',
			'spot.noRating' => 'Pas encore de note',
			'spot.ratingCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: '${n} avis', other: '${n} avis', ), 
			'spot.by' => ({required Object name}) => 'Par ${name}',
			'spot.unknownAuthor' => 'Auteur inconnu',
			'spot.copyAddress' => 'Copier l’adresse',
			'spot.addressCopied' => 'Adresse copiée',
			'spot.readMore' => 'Lire la suite',
			'spot.readLess' => 'Réduire',
			'spot.rateTooltip' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: 'Donner ${n} étoile', other: 'Donner ${n} étoiles', ), 
			'spot.relativeTime.justNow' => 'À l’instant',
			'spot.relativeTime.minutesAgo' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: 'Il y a ${n} minute', other: 'Il y a ${n} minutes', ), 
			'spot.relativeTime.hoursAgo' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: 'Il y a ${n} heure', other: 'Il y a ${n} heures', ), 
			'spot.relativeTime.daysAgo' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: 'Il y a ${n} jour', other: 'Il y a ${n} jours', ), 
			'spot.reviews.title' => ({required Object n}) => 'Avis (${n})',
			'spot.reviews.yourReview' => 'Ton avis',
			'spot.reviews.messageHint' => 'Ajoute un message (facultatif)',
			'spot.reviews.publish' => 'Publier',
			'spot.reviews.update' => 'Mettre à jour',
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
			'spot.media.position' => ({required Object current, required Object total}) => '${current} sur ${total}',
			'spot.media.play' => 'Lire la vidéo',
			'spot.media.pause' => 'Mettre en pause',
			'spot.media.mute' => 'Couper le son',
			'spot.media.unmute' => 'Activer le son',
			'spot.media.videoError' => 'Impossible de lire cette vidéo.',
			'spot.media.close' => 'Fermer',
			'spotEditor.createTitle' => 'Nouveau spot',
			'spotEditor.editTitle' => 'Modifier le spot',
			'spotEditor.publish' => 'Publier',
			'spotEditor.save' => 'Enregistrer',
			'spotEditor.sections.photos' => 'Photos',
			'spotEditor.sections.info' => 'Infos',
			'spotEditor.sections.category' => 'Catégorie',
			'spotEditor.sections.location' => 'Lieu',
			'spotEditor.sections.tags' => 'Tags',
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
			'spotEditor.issues.locationMissing' => 'Place le spot avec ta position ou une recherche d’adresse.',
			'spotEditor.issues.mediaMissing' => 'Ajoute au moins une photo.',
			'spotEditor.issues.tooManyMedia' => ({required Object max}) => '${max} photos maximum.',
			'spotEditor.issues.tooManyTags' => ({required Object max}) => '${max} tags maximum.',
			'spotEditor.tags.hint' => 'Ajouter un tag',
			'spotEditor.tags.add' => 'Ajouter le tag',
			'spotEditor.tags.remove' => ({required Object tag}) => 'Retirer le tag ${tag}',
			'spotEditor.tags.counter' => ({required Object count, required Object max}) => '${count} sur ${max}',
			'spotEditor.discard.title' => 'Quitter sans enregistrer ?',
			'spotEditor.discard.message' => 'Tes modifications seront perdues.',
			'spotEditor.discard.confirm' => 'Quitter',
			'spotEditor.discard.cancel' => 'Rester',
			'spotEditor.photos.add' => 'Ajouter une photo',
			'spotEditor.photos.remove' => ({required Object n}) => 'Retirer la photo ${n}',
			'spotEditor.photos.annotate' => ({required Object n}) => 'Annoter la photo ${n}',
			'spotEditor.photos.counter' => ({required Object count, required Object max}) => '${count} sur ${max}',
			'spotEditor.photos.video' => 'Vidéo',
			'spotEditor.photos.unreadable' => 'Aperçu indisponible',
			'spotEditor.annotation.title' => 'Annoter',
			'spotEditor.annotation.hint' => 'Dessine sur la photo avec ton doigt.',
			'spotEditor.annotation.done' => 'Terminer',
			'spotEditor.annotation.undo' => 'Annuler le dernier trait',
			'spotEditor.annotation.clear' => 'Tout effacer',
			'spotEditor.annotation.color' => ({required Object n}) => 'Couleur ${n}',
			'spotEditor.annotation.canvas' => 'Photo à annoter',
			'spotEditor.location.useMyPosition' => 'Utiliser ma position',
			'spotEditor.location.address' => 'Adresse',
			'spotEditor.location.addressHint' => 'Cherche une adresse ou saisis-la',
			'spotEditor.location.searching' => 'Recherche…',
			'spotEditor.location.noSuggestion' => 'Aucune adresse trouvée.',
			'spotEditor.location.searchUnavailable' => 'Recherche indisponible, saisis l’adresse à la main.',
			'spotEditor.location.positioned' => ({required Object latitude, required Object longitude}) => 'Position enregistrée (${latitude}, ${longitude})',
			'spotEditor.location.notPositioned' => 'Aucune position pour le moment',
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
