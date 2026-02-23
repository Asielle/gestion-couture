# Gestion Couture App

## Solution de gestion intelligente pour maisons de couture en Afrique

Gestion Couture App est une application mobile Flutter conçue pour digitaliser et optimiser la gestion des maisons de couture, en mettant l'accent sur l'organisation du travail, la réduction des erreurs, l'amélioration de l'expérience client et l'exploitation intelligente des données.

## Fonctionnalités principales

*   **Gestion des clients :** CRUD complet (Création, Lecture, Mise à jour, Suppression) des clients avec recherche rapide et historique (commandes, mesures, paiements).
*   **Gestion des mesures :** Enregistrement détaillé des mesures par client, avec historique, duplication et comparaison.
*   **Gestion des commandes :** Suivi des commandes du client, du type de tenue, des modèles (avec photos), des tissus, des dates (commande et livraison), du statut (En cours, En couture, Prête, Livrée), des montants (total, avance, reste à payer) et liaison aux mesures.
*   **Gestion des rendez-vous :** Planification des rendez-vous (prise de mesures, essayage, livraison) avec gestion des dates et heures.
*   **Tableau de bord intelligent :** Aperçu des commandes en cours, des commandes en retard (alertes visuelles), des revenus du mois et des clients les plus actifs.

## Stack Technologique

*   **Frontend :** Flutter (Dart)
*   **Base de données locale :** SQLite (via `sqflite`)
*   **Architecture :** `models/`, `services/`, `screens/`, `widgets/`, `utils/`

## Contraintes et particularités locales

*   Fonctionnement 100 % hors ligne.
*   Monnaie utilisée : FCFA.
*   Langue de l'interface : Français.
*   Numéro de téléphone comme identifiant principal du client.

## Comment lancer le projet (développement)

1.  **Cloner le dépôt :**
    ```bash
    git clone [URL_DU_DEPOT]
    cd gestion_couture
    ```
2.  **Installer les dépendances Flutter :**
    ```bash
    flutter pub get
    ```
3.  **Lancer l'application :**
    ```bash
    flutter run
    ```
    Assurez-se d'avoir un émulateur Android ou un appareil connecté.

## Structure du projet

```
lib/
├── models/             # Classes de données (Client, Order, Measurement, etc.)
├── services/           # Logique métier et interaction avec la base de données (ClientService, OrderService, DatabaseService, etc.)
├── screens/            # Widgets représentant des pages complètes de l'application
├── widgets/            # Widgets réutilisables, plus petits que des écrans
└── utils/              # Fonctions utilitaires diverses (formatage, constantes, etc.)
```

## Licence

[À DÉTERMINER]

## Pages et permissions ajoutées

- Privacy policy page for GitHub Pages:

- File: `docs/privacy_policy.html`
- To publish on GitHub Pages: push your branch to GitHub, go to the repository Settings → Pages, select the `docs/` folder as the source, then save. The policy will be available at:

    https://<your-github-username>.github.io/<repo>/privacy_policy.html

    Replace `<your-github-username>` and `<repo>` with your values and copy that URL into the Play Console Privacy Policy field.

- Permission helper:

- File: `lib/utils/permission_helper.dart` — helper to request `camera` runtime permission using `permission_handler`.
