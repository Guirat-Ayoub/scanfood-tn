# ScanFood TN

**Application mobile intelligente dédiée à l'analyse des produits alimentaires et à la gestion des achats et du budget alimentaire.**

## 1. Présentation du projet

ScanFood TN est une application mobile développée dans le cadre d'un projet universitaire à SUP'COM. Elle a pour objectif d'aider les consommateurs à faire des choix alimentaires plus éclairés et à mieux gérer leurs achats.

Grâce à la lecture des codes-barres, l'application permet d'accéder aux informations des produits alimentaires, notamment leurs valeurs nutritionnelles, leurs ingrédients et leurs allergènes. Elle propose également des fonctionnalités de comparaison des prix, de gestion des courses, de suivi des dépenses et d'assistance basée sur l'intelligence artificielle.

Le projet repose sur une architecture client-serveur composée de trois éléments principaux :

- **Frontend :** application mobile développée avec Flutter et Dart.
- **Backend :** API REST développée avec Python et FastAPI.
- **Base de données :** PostgreSQL pour le stockage et la gestion des données.

Une intégration de l'API Google Gemini permet également de proposer un assistant conversationnel dédié aux questions alimentaires.

## 2. Fonctionnalités principales

### Analyse des produits alimentaires
- Lecture des codes-barres pour identifier les produits.
- Consultation des informations nutritionnelles.
- Affichage des ingrédients et des allergènes.
- Consultation du score nutritionnel des produits.

### Gestion des achats
- Comparaison des prix entre différents magasins.
- Gestion d'un panier intelligent.
- Ajout de produits aux favoris.
- Consultation de l'historique des scans.

### Gestion alimentaire
- Gestion des produits disponibles dans le réfrigérateur.
- Suggestions de recettes.
- Suivi des dépenses alimentaires.
- Gestion et suivi du budget.

### Assistant intelligent
- Assistant conversationnel intégré à l'application.
- Intégration de Google Gemini API.
- Assistance et recommandations liées à l'alimentation et à la gestion des dépenses.

## 3. Technologies utilisées

| Composant | Technologies |
|---|---|
| Application mobile | Flutter, Dart |
| Backend | Python, FastAPI |
| Base de données | PostgreSQL |
| ORM | SQLAlchemy |
| Migrations | Alembic |
| Authentification | JWT |
| Intelligence artificielle | Google Gemini API |
| Communication | API REST |

## 4. Structure du projet

```text
scanfood-tn/
│
├── backend/             # API et logique métier
│
├── mobile/              # Application mobile Flutter
│
├── database/            # Ressources liées à la base de données
│
├── docs/                # Documentation du projet
│
├── .gitignore
│
└── README.md
```

## 5. Installation et exécution

### 5.1. Prérequis

Avant de commencer, vérifier que les outils suivants sont installés :

- Git
- Python 3.12 ou version ultérieure
- Flutter SDK
- Dart SDK
- PostgreSQL

### 5.2. Récupération du projet

Cloner le dépôt GitHub :

```bash
git clone https://github.com/Guirat-Ayoub/scanfood-tn.git
```

Accéder au répertoire du projet :

```bash
cd scanfood-tn
```

### 5.3. Installation et exécution du backend

**Étape 1 : Accéder au répertoire backend**

```bash
cd backend
```

**Étape 2 : Créer un environnement virtuel Python**

```bash
python -m venv .venv
```

**Étape 3 : Activer l'environnement virtuel**

Sous Windows PowerShell :

```powershell
.venv\Scripts\Activate.ps1
```

Sous Linux ou macOS :

```bash
source .venv/bin/activate
```

**Étape 4 : Installer les dépendances**

Installer les bibliothèques Python nécessaires au fonctionnement du backend :

```bash
pip install -r requirements.txt
```

**Étape 5 : Configurer les variables d'environnement**

Créer un fichier `.env` dans le répertoire `backend/` et renseigner les paramètres nécessaires :

```env
DATABASE_URL=your_database_url
JWT_SECRET_KEY=your_secret_key
JWT_ALGORITHM=HS256
ACCESS_TOKEN_EXPIRE_MINUTES=30
GEMINI_API_KEY=your_gemini_api_key
GEMINI_MODEL=your_gemini_model
```

Remplacer les valeurs d'exemple par les paramètres de configuration appropriés.

**Étape 6 : Configurer la base de données**

Créer la base de données PostgreSQL et vérifier que les informations de connexion correspondent à la variable `DATABASE_URL`.

Appliquer les migrations :

```bash
alembic upgrade head
```

**Étape 7 : Démarrer le serveur backend**

```bash
uvicorn app.main:app --reload
```

Le backend sera accessible à l'adresse suivante :

```text
http://127.0.0.1:8000
```

La documentation interactive de l'API est disponible à :

```text
http://127.0.0.1:8000/docs
```

### 5.4. Installation et exécution du frontend

**Étape 1 : Ouvrir un nouveau terminal**

Depuis la racine du projet, accéder au répertoire mobile :

```bash
cd mobile
```

**Étape 2 : Installer les dépendances Flutter**

```bash
flutter pub get
```

**Étape 3 : Vérifier la configuration**

Vérifier que l'URL de base de l'API correspond à l'environnement d'exécution utilisé (émulateur Android ou appareil physique).

**Étape 4 : Lancer l'application**

Vérifier qu'un appareil ou un émulateur est disponible :

```bash
flutter devices
```

Démarrer ensuite l'application :

```bash
flutter run
```

L'application mobile communique avec le backend FastAPI à travers les requêtes HTTP.

## 6. Configuration et sécurité

Les informations sensibles, telles que les clés API, les identifiants de connexion à la base de données et les secrets JWT, doivent être stockées dans des variables d'environnement.

Le fichier `.env` ne doit jamais être publié sur GitHub.

Il est recommandé de fournir un fichier `.env.example` contenant uniquement les noms des variables nécessaires, sans aucune valeur confidentielle.

## 7. Contexte du projet

ScanFood TN est un projet universitaire réalisé à SUP'COM dans le cadre du développement d'une application mobile complète.

Ce projet met en pratique plusieurs domaines du génie logiciel :

- Développement mobile multiplateforme.
- Conception et développement d'API REST.
- Gestion de bases de données relationnelles.
- Authentification et gestion des utilisateurs.
- Intégration de services d'intelligence artificielle.
