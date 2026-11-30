# Sakina Academy

Application Flutter d'apprentissage avec authentification Firebase.

## Méthodes de connexion

L'écran d'authentification propose :

- l'inscription par e-mail et mot de passe, suivie d'un e-mail de vérification (sans SMS obligatoire) ;
- en option, l'inscription avec e-mail, mot de passe et téléphone vérifié par SMS, associés au même compte Firebase ;
- la connexion par e-mail/mot de passe ou par téléphone/code SMS ;
- un sélecteur international de pays et d'indicatif (Afrique, Europe et autres régions).

Pour le parcours e-mail + téléphone, le numéro vérifié sert à créer le compte Firebase, puis l'e-mail et le mot de passe sont liés à ce compte. Les deux méthodes de connexion ouvrent ainsi le même compte. Le parcours e-mail seul crée le compte avec e-mail/mot de passe et envoie un lien de vérification.

Les comptes créés avant cette évolution ne sont pas fusionnés automatiquement. Si l'e-mail ou le téléphone est déjà lié à un autre compte Firebase, il faut traiter ce conflit avant de pouvoir réunir les identifiants.

## Configuration Firebase requise

Avant d'utiliser l'authentification par téléphone en production :

1. Dans Firebase Console, activez **Authentication > Sign-in method > Phone**.
2. Configurez les domaines autorisés pour l'application Web, notamment le domaine de production.
3. Configurez les empreintes SHA-1 et SHA-256 de l'application Android dans les paramètres de l'application Firebase pour la vérification reCAPTCHA/SMS.
4. Vérifiez les régions autorisées pour l'envoi de SMS et les limites/coûts SMS du projet.
5. Pour valider le flux sans envoyer de vrais SMS, configurez des numéros de test et codes SMS dans Firebase Authentication.

Les indicatifs de pays sont ajoutés au format international E.164 par le sélecteur ; l'utilisateur saisit son numéro national sans avoir à connaître l'indicatif.

## Espace administratrice : cours et questionnaires

Les administratrices autorisées sont `payefatou97@gmail.com` et `adamambacke19@gmail.com`. Chaque compte Firebase Authentication doit avoir une adresse e-mail vérifiée. Dans **Admin et professeurs → Déposer et publier des cours**, ajoutez un cours écrit ou un média à partir d’un lien HTTPS direct. Un dépôt de fichier est aussi disponible si Firebase Storage est actif. Un nouveau cours commence en brouillon et peut être publié depuis son menu.

Ouvrez un cours du catalogue pour modifier son titre, sa description ou son contenu. Le lien, le fichier et le texte peuvent être remplacés tout en conservant le statut de publication et les questionnaires associés.

Les étudiantes connectées voient les cours et questionnaires publiés dans l'accueil. Les documents non publiés restent réservés aux administratrices. Les règles du dépôt sont dans `firestore.rules` et `storage.rules`. Les règles Firestore sont déployées. Firebase Storage n'est pas encore initialisé : crée le bucket dans Firebase Console (emplacement choisi : `europe-west1`), puis déploie ses règles :

```sh
firebase deploy --only storage --project sakinaacademy-72d85
```

La vérification du questionnaire est effectuée dans l'application (auto-évaluation), pas par un service serveur sécurisé ; ne pas utiliser ce résultat comme note à fort enjeu.

## Vérifications locales

```sh
flutter analyze
flutter test
flutter build apk --debug
flutter build web --release
```

## Publication Web, Android et iOS

Le Web, Android et iOS partagent le projet Firebase `sakinaacademy-72d85`. Les applications mobiles utilisent l’identifiant `com.sakinaacademy.app`. Le site Web de production est publié sur [Firebase Hosting](https://sakinaacademy-72d85.web.app).

La version commune est définie par `version` dans `pubspec.yaml`. Flutter transmet le numéro et le nom de version au Web, à Android et à iOS. Incrémentez le numéro dans ce fichier avant chaque nouvel envoi aux stores.

### Web (Firebase Hosting)

GitHub Actions compile Flutter avant de publier Hosting sur `main` ou de créer un aperçu pour une pull request. Pour publier manuellement le Web et les règles Firestore utilisées par les trois plateformes :

```sh
flutter build web --release
firebase deploy --only firestore:rules,hosting --project sakinaacademy-72d85
```

Les fonctions de dépôt de fichiers qui utilisent Firebase Storage nécessitent son activation. Le forum utilise Firestore pour les messages écrits et vocaux.

Sur iPhone, ouvrez cette adresse dans Safari, touchez **Partager**, puis **Sur l'écran d'accueil** pour installer la version Web comme raccourci plein écran. Il s'agit de la version Web installable (PWA), pas encore d'une application distribuée par l'App Store.

### Android (Google Play)

La clé privée de téléversement a été créée localement dans `android/app/upload-keystore.jks`; ses paramètres sont dans `android/key.properties` (ignoré par Git). **Sauvegardez ces deux fichiers en lieu sûr et séparément du dépôt. Ne perdez pas la clé ni ses mots de passe** : les versions futures doivent utiliser cette même clé. Les empreintes SHA-1 et SHA-256 de la clé ont été ajoutées à Firebase pour l'application Android, notamment pour l'authentification téléphonique.

```sh
flutter build appbundle --release
```

Le paquet prêt au téléversement est `build/app/outputs/bundle/release/app-release.aab`. Dans Google Play Console, crée une version dans une piste de test, téléverse ce fichier puis suis les étapes de validation et de publication. Après activation de Play App Signing, ajoute également dans Firebase les empreintes de certificat de signature de l'application affichées par Play Console, en plus de la clé de téléversement.

### iOS (App Store)

L'application iOS `com.sakinaacademy.app` et sa configuration Firebase sont prêtes dans le projet. La compilation et la signature iOS nécessitent macOS avec Xcode ainsi qu'un compte Apple Developer. Sur ce Mac, après ouverture du projet et configuration de l'équipe de signature dans Xcode :

```sh
flutter build ipa --release
```

Le fichier IPA signé se téléverse dans App Store Connect pour TestFlight et la soumission à l'App Store. Cette publication requiert un compte Apple Developer.
