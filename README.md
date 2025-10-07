# Touche pas au klaxon

Application web interne (intranet) pour diffuser les trajets prévus entre agences et favoriser le **covoiturage** au sein de l’entreprise.  
Projet PHP **MVC** minimaliste (sans framework), base **MySQL/MariaDB**, **Bootstrap 5** et **Sass**.  
Accès public en lecture (liste restreinte), actions réservées aux **utilisateurs connectés** et zone **Administrateur**.

---

## Sommaire

- [Fonctionnalités](#fonctionnalités)
- [Stack & Architecture](#stack--architecture)
- [Prérequis](#prérequis)
- [Installation locale](#installation-locale)
- [Configuration](#configuration)
- [Base de données](#base-de-données)
- [Utilisation](#utilisation)
- [Zone Administrateur](#zone-administrateur)
- [Tests unitaires (PHPUnit)](#tests-unitaires-phpunit)
- [Sécurité & bonnes pratiques](#sécurité--bonnes-pratiques)
- [Dépannage](#dépannage)

---

## Fonctionnalités

### Public (non connecté)
- Page d’accueil listant les **prochains trajets** avec **places disponibles** (tri croissant par date de départ).
- Les trajets **passés** n’apparaissent pas.
- Message d’info invitant à se connecter pour voir les détails.
- **Connexion** (email + mot de passe).

### Utilisateur connecté
- **Publier un trajet** (agence départ/arrivée, datetimes départ/arrivée, places totales/disponibles).
- **Voir les infos complètes** d’un trajet (auteur, téléphone, email, places totales) via une **fenêtre modale**.
- **Modifier** et **Supprimer** ses **propres** trajets.
- Déconnexion.

> Note : il n’y a **pas** de page globale `/trajets`; l’accueil suffit. Les redirections post-création/modification se font vers **l’accueil**.

### Administrateur
- Tableau de bord **/admin** avec navigation dédiée.
- **Lister** les utilisateurs, **Lister/Gérer** les agences (créer, renommer, supprimer).
- **Lister** tous les trajets et **supprimer** n’importe quel trajet.
- Bouton **“Site public”** depuis le header admin.

---

## Stack & Architecture

- **PHP** ≥ 8.1 (sessions, `password_hash`, `PDO`)
- **MySQL/MariaDB** (XAMPP ok)
- **Bootstrap 5** (CDN) + **Sass** (npm `sass`)
- **Apache** avec `mod_rewrite` (pour les “jolies URLs”)

Arborescence :

```
covoit-mvc/
├─ app/
│  ├─ config.php
│  ├─ Data/
│  │  ├─ covoit_mvc.sql
│  │  ├─ seed.sql
│  ├─ Core/
│  │  ├─ Router.php
│  │  ├─ Database.php
│  │  ├─ Auth.php
│  │  ├─ CSRF.php
│  │  └─ Flash.php
│  ├─ Controllers/
│  │  ├─ BaseController.php
│  │  ├─ HomeController.php
│  │  ├─ AuthController.php
│  │  ├─ TrajetController.php
│  │  └─ AdminController.php
│  ├─ Models/
│  │  ├─ UserModel.php
│  │  ├─ AgencyModel.php
│  │  └─ TripModel.php
│  └─ scss/
│     ├─ _variables.scss
│     └─ app.scss
├─ public/
│  ├─ index.php
│  ├─ .htaccess
│  └─ assets/css/app.css   (généré)
├─ views/
│  ├─ partials/{head,header,header_admin,footer}.php
│  ├─ home.php
│  ├─ auth/login.php
│  ├─ trajets/{new,edit}.php
│  ├─ admin/{dashboard,users,agencies_* ,trips}.php
│  └─ errors/404.php
├─ .gitignore
├─ package-lock.json
├─ package.json
└─ README.md
```

---

## Prérequis

- PHP 8.1+ (CLI + module Apache si XAMPP)
- MySQL/MariaDB (XAMPP)
- Node.js 18+ (pour compiler le Sass)
- Accès à `phpMyAdmin` (ou CLI MySQL)

---

## Installation locale

1) **Cloner** ou copier le dossier du projet sous XAMPP :  
   - Option A : `htdocs/covoit-mvc` → URL : `http://localhost/covoit-mvc/public/`  
   - Option B (serveur PHP intégré) :  
     ```bash
     php -S localhost:8000 -t public
     ```
     → URL : `http://localhost:8000/`

2) **Dépendances Sass** :
   ```bash
   npm install
   npm run sass   # lance le watcher Sass (app/scss -> public/assets/css)
   ```

3) **Apache** : vérifier que `mod_rewrite` et `AllowOverride All` sont activés (pour `.htaccess`).

---

## Configuration

Édite **`app/config.php`** si besoin :

```php
// DB (défaut XAMPP)
DB_HOST=127.0.0.1
DB_NAME=covoit_mvc
DB_USER=root
DB_PASS=
DB_CHARSET=utf8mb4
DB_TIMEZONE=+02:00   // Europe/Paris (été) ; mettre +01:00 en hiver
```

> `BASE_URL` est détectée automatiquement selon le sous-dossier (`/covoit-mvc/public/`).

---

## Base de données

1) **Créer le schéma** : dans phpMyAdmin → onglet SQL → exécuter `covoit_mvc.sql` (accessible dans /app/Data/covoit_mvc.sql).  
2) **Alimenter** : exécuter `seed.sql` (accessible dans /app/Data/seed.sql).  
3) **Définir des mots de passe** (ex.) :
   ```bash
   php -r "echo password_hash('changer_ce_mdp', PASSWORD_DEFAULT), PHP_EOL;"
   ```
   Puis :
   ```sql
   UPDATE users SET password_hash = 'COLLE_HASH_ICI' WHERE email = 'example@mail.fr';
   ```

---

## Utilisation

### URLs principales
- **Accueil** `/` : montre les prochains trajets **avec** places disponibles.  
  - Non connecté : message invitant à se connecter ; pas de détails.  
  - Connecté : bouton **Infos** (modal), **Modifier/Supprimer** si auteur.
- **Connexion** `/connexion` — **Déconnexion** `/deconnexion`
- **Publier un trajet** `/trajets/nouveau` (réservé connectés)
- **Modifier un trajet** `/trajets/modifier?id=ID` (réservé à l’auteur)
- **Supprimer un trajet** `/trajets/supprimer` (POST + CSRF, réservé auteur)
- **Admin** `/admin` (réservé admin)

### Règles de cohérence (validations serveur)
- Agence de départ **≠** agence d’arrivée.
- **Arrivée > Départ** (chronologie).
- `seats_total ≥ 1`, `0 ≤ seats_available ≤ seats_total`.

### Palette UI
Couleurs définies dans `app/scss/_variables.scss` et mappées à Bootstrap via variables CSS.

---

## Zone Administrateur

- **Accès** : `users.is_admin = 1`
- **Header admin** : liens **Utilisateurs / Agences / Trajets** + bouton **Site public** + Déconnexion.
- **Agences** : créer, renommer, supprimer (suppression bloquée si utilisée par des trajets).
- **Trajets** : liste globale, suppression possible.
- **Utilisateurs** : liste informative (et page “définir mdp” possible si activée).

---

## Tests unitaires (PHPUnit)

Les tests couvrent les **écritures BDD** (`AgencyModel` et `TripModel`) en mode **transactionnel** (rollback à la fin de chaque test).

### Base de test
Créer une base **`covoit_mvc_test`** (copie du schéma).  
Le bootstrap de tests force `DB_NAME=covoit_mvc_test`.

### Lancer les tests
- Avec **Composer** :
  ```bash
  composer require --dev phpunit/phpunit
  ./vendor/bin/phpunit -c tests/phpunit.xml
  ```
- Ou via **PHAR** autonome :
  ```bash
  curl -L -o phpunit.phar https://phar.phpunit.de/phpunit-10.phar
  php phpunit.phar -c tests/phpunit.xml
  ```

> Les tests créent leurs données minimales, puis **rollback** : la base de test reste propre.

---

## Sécurité & bonnes pratiques

- **MDP** stockés via `password_hash` / `password_verify`.
- **CSRF** sur toutes les actions POST sensibles.
- **Sessions** sécurisées (`httponly`, `samesite=Lax`).
- **Contrôles d’accès** :
  - Propriétaire requis pour modifier/supprimer un trajet.
  - Rôle **admin** requis pour `/admin/*`.
- **Validation serveur** systématique des formulaires.

---

## Dépannage

- **La modale “Infos” ne s’ouvre pas** : vérifier que `bootstrap.bundle.min.js` est bien chargé (footer) — la modale est aussi contrôlée via JS custom.
- **URLs “propres” ne marchent pas** : assurer `mod_rewrite` + `.htaccess` sous `public/`. Sinon, le routeur gère un fallback `/?r=...`.
- **Styles non appliqués** : lancer `npm run sass` et vérifier le lien vers `/assets/css/app.css`.
- **Heures incorrectes** : ajuster `DB_TIMEZONE` dans `config.php`.
- **Connexion échoue** : vérifier que l’email existe et que `password_hash` a été défini.

---

## Licence / Auteur

Devoir de formation — libre d’adaptation interne.  
Auteur : _Guillaume.Agard_ (Développeur Web & Web Mobile en formation).
