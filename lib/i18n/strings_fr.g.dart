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
	late final Translations$home$fr home = Translations$home$fr.internal(_root);
	late final Translations$welcome$fr welcome = Translations$welcome$fr.internal(_root);
	late final Translations$auth$fr auth = Translations$auth$fr.internal(_root);
	late final Translations$login$fr login = Translations$login$fr.internal(_root);
	late final Translations$signUp$fr signUp = Translations$signUp$fr.internal(_root);
	late final Translations$forgotPassword$fr forgotPassword = Translations$forgotPassword$fr.internal(_root);
	late final Translations$onboarding$fr onboarding = Translations$onboarding$fr.internal(_root);
	late final Translations$profile$fr profile = Translations$profile$fr.internal(_root);
	late final Translations$errors$fr errors = Translations$errors$fr.internal(_root);
	late final Translations$map$fr map = Translations$map$fr.internal(_root);
	late final Translations$spot$fr spot = Translations$spot$fr.internal(_root);
}

// Path: app
class Translations$app$fr {
	Translations$app$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'SpotShare'
	String get title => 'SpotShare';
}

// Path: home
class Translations$home$fr {
	Translations$home$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Se déconnecter'
	String get signOut => 'Se déconnecter';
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

	/// fr: 'Prendre une photo'
	String get takePhoto => 'Prendre une photo';

	/// fr: 'Choisir dans la galerie'
	String get chooseFromGallery => 'Choisir dans la galerie';

	/// fr: 'Se déconnecter'
	String get signOut => 'Se déconnecter';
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

	/// fr: 'Voir la liste'
	String get expandList => 'Voir la liste';

	/// fr: 'Réduire la liste'
	String get collapseList => 'Réduire la liste';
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

	/// fr: 'Ta note'
	String get yourRating => 'Ta note';

	/// fr: '(one) {Donner ${n} étoile} (other) {Donner ${n} étoiles}'
	String rateTooltip({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: 'Donner ${n} étoile',
		other: 'Donner ${n} étoiles',
	);

	/// fr: 'Tu ne peux pas noter ton propre spot.'
	String get ownSpot => 'Tu ne peux pas noter ton propre spot.';

	/// fr: 'Hors connexion, certaines données peuvent être anciennes.'
	String get offline => 'Hors connexion, certaines données peuvent être anciennes.';

	late final Translations$spot$comments$fr comments = Translations$spot$comments$fr.internal(_root);
	late final Translations$spot$reviews$fr reviews = Translations$spot$reviews$fr.internal(_root);
	late final Translations$spot$media$fr media = Translations$spot$media$fr.internal(_root);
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

// Path: spot.comments
class Translations$spot$comments$fr {
	Translations$spot$comments$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: '(one) {${n} commentaire} (other) {${n} commentaires}'
	String title({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: '${n} commentaire',
		other: '${n} commentaires',
	);

	/// fr: 'Ajoute un commentaire'
	String get hint => 'Ajoute un commentaire';

	/// fr: 'Envoyer'
	String get send => 'Envoyer';

	/// fr: '${max} caractères maximum.'
	String tooLong({required Object max}) => '${max} caractères maximum.';

	/// fr: 'Écris quelque chose avant d’envoyer.'
	String get empty => 'Écris quelque chose avant d’envoyer.';

	/// fr: 'Aucun commentaire pour le moment. Lance la discussion !'
	String get none => 'Aucun commentaire pour le moment. Lance la discussion !';

	/// fr: 'Voir plus de commentaires'
	String get showMore => 'Voir plus de commentaires';

	/// fr: 'Supprimer'
	String get delete => 'Supprimer';

	/// fr: 'Supprimer le commentaire ?'
	String get deleteTitle => 'Supprimer le commentaire ?';

	/// fr: 'Cette action est définitive.'
	String get deleteMessage => 'Cette action est définitive.';

	/// fr: 'Annuler'
	String get cancel => 'Annuler';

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

	/// fr: '(one) {Avis (${n})} (other) {Avis (${n})}'
	String title({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: 'Avis (${n})',
		other: 'Avis (${n})',
	);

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

/// The flat map containing all translations for locale <fr>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on Translations {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'app.title' => 'SpotShare',
			'home.signOut' => 'Se déconnecter',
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
			'profile.takePhoto' => 'Prendre une photo',
			'profile.chooseFromGallery' => 'Choisir dans la galerie',
			'profile.signOut' => 'Se déconnecter',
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
			'map.expandList' => 'Voir la liste',
			'map.collapseList' => 'Réduire la liste',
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
			'spot.yourRating' => 'Ta note',
			'spot.rateTooltip' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: 'Donner ${n} étoile', other: 'Donner ${n} étoiles', ), 
			'spot.ownSpot' => 'Tu ne peux pas noter ton propre spot.',
			'spot.offline' => 'Hors connexion, certaines données peuvent être anciennes.',
			'spot.comments.title' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: '${n} commentaire', other: '${n} commentaires', ), 
			'spot.comments.hint' => 'Ajoute un commentaire',
			'spot.comments.send' => 'Envoyer',
			'spot.comments.tooLong' => ({required Object max}) => '${max} caractères maximum.',
			'spot.comments.empty' => 'Écris quelque chose avant d’envoyer.',
			'spot.comments.none' => 'Aucun commentaire pour le moment. Lance la discussion !',
			'spot.comments.showMore' => 'Voir plus de commentaires',
			'spot.comments.delete' => 'Supprimer',
			'spot.comments.deleteTitle' => 'Supprimer le commentaire ?',
			'spot.comments.deleteMessage' => 'Cette action est définitive.',
			'spot.comments.cancel' => 'Annuler',
			'spot.comments.justNow' => 'À l’instant',
			'spot.comments.minutesAgo' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: 'Il y a ${n} minute', other: 'Il y a ${n} minutes', ), 
			'spot.comments.hoursAgo' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: 'Il y a ${n} heure', other: 'Il y a ${n} heures', ), 
			'spot.comments.daysAgo' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: 'Il y a ${n} jour', other: 'Il y a ${n} jours', ), 
			'spot.reviews.title' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: 'Avis (${n})', other: 'Avis (${n})', ), 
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
			_ => null,
		};
	}
}
