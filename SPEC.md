# FolderHop — Cahier des charges

App de barre des menus pour Mac, gratuite et open source (MIT). Elle fait sauter n'importe quelle fenêtre « Enregistrer » ou « Ouvrir » vers le bon dossier en un clic ou une touche.

- Cible : macOS 14 Sonoma et plus récent, puces Apple et Intel.
- Faisable gratuitement : Swift, API publiques d'Apple, code et téléchargements sur GitHub, mises à jour automatiques gratuites (Sparkle). Seule dépense facultative : 99 $/an (compte développeur Apple) pour signer et notariser.
- Automatique dans toutes les apps qui utilisent la fenêtre d'enregistrement standard d'Apple, sans liste de logiciels. Les apps à fenêtre maison passent par un mode secours (F8).
- Différence clé : **mémoire automatique** (F7) — l'app retient seule le dossier habituel par logiciel ET par type de fichier, sans réglage. PathPal ne le fait pas ; Default Folder X retient par logiciel mais est payant et ne distingue pas le type de fichier.

## 1. Détection automatique

Depuis macOS 10.15, les fenêtres Enregistrer/Ouvrir (NSSavePanel/NSOpenPanel) sont toujours dessinées par le système dans un processus séparé. Elles exposent des identifiants d'accessibilité `open-panel` / `save-panel`. FolderHop repère ces éléments via l'API d'accessibilité, quelle que soit l'app.

| Type d'app | Exemples | Prise en charge |
| --- | --- | --- |
| Apps Mac natives | TextEdit, Pages, Keynote, Aperçu, Xcode | Automatique |
| Suites / création | Microsoft Office, Photoshop, Affinity, Figma | Automatique (Adobe : bugs d'accessibilité connus, à tester) |
| Navigateurs | Safari, Chrome, Firefox, Arc | Automatique |
| Electron | Slack, Discord, VS Code, Notion | Automatique |
| Fenêtre maison | Blender, GIMP, certaines apps Java/Qt, LibreOffice (option dialogues LibreOffice) | Mode secours F8 |

À confirmer par les tests ; la liste exacte ira dans le README.

## 2. Périmètre

| Code | Fonction | Version |
| --- | --- | --- |
| F1 | Détection automatique des fenêtres Enregistrer / Ouvrir | v1 |
| F2 | Saut par clic sur une fenêtre Finder | v1 |
| F3 | Saut au clavier vers la fenêtre Finder de devant | v1 |
| F4 | Panneau latéral : fenêtres Finder, suggéré, récents, favoris | v1 |
| F5 | Historique des dossiers récents | v1 |
| F6 | Favoris avec raccourcis | v1 |
| F7 | Mémoire automatique par app et par type de fichier | v1 |
| F8 | Mode secours (copier / taper le chemin) | v1 |
| F9 | Exclusions par app | v1 |
| F10 | Recherche de dossier au clavier | v1.1 |
| F11 | Dossier imposé par app (réglage manuel) | v1.1 |
| F12 | Prise en charge de Path Finder et ForkLift | v1.1 |
| F13 | Traductions par la communauté | Plus tard |

**Hors périmètre (ne pas implémenter)** : panneaux d'infos/tags/commentaires/droits sous les fenêtres ; aperçu audio/vidéo ; étagère à fichiers ; presse-papiers ; gestion des fenêtres ; IA ; synchronisation cloud ; compte utilisateur ; toute connexion internet hors vérification des mises à jour.

## 3. Fonctionnalités détaillées

### F1 — Détection automatique des fenêtres
- **Rôle :** savoir à tout instant si une fenêtre Enregistrer/Ouvrir est affichée, dans quelle app, où à l'écran.
- **Déclencheur :** changement d'app au premier plan, ouverture de fenêtre ou de feuille (sheet), changement de fenêtre active.
- **Comportement :** s'abonner (AXObserver) aux notifications d'accessibilité de l'app au premier plan. Chercher dans la fenêtre active, ses feuilles et sa fenêtre parente un élément d'identifiant `open-panel` ou `save-panel`. En déduire : type, bundle ID de l'app, position/taille, nom de fichier saisi (Enregistrer).
- **Liens :** publie des événements ouverte / fermée / déplacée consommés par F2, F3, F4, F7, F8.
- **Cas limites :** deux fenêtres dans deux apps (on suit l'app au premier plan) ; fenêtre fermée très vite ; app exclue (F9) ; notifications AX manquantes (bug connu sous Sequoia) → sondage de secours toutes les 500 ms tant qu'une app est au premier plan, arrêté dès que les notifications refonctionnent.
- **Performance :** zéro activité sans fenêtre ouverte ; < 1 % CPU en moyenne.

### Mécanisme commun — « Sauter vers un dossier » (DialogNavigator)
- Utilisé par F2, F3, F4, F6, F7, F10, F11.
- 1) remettre la fenêtre au premier plan ; 2) envoyer Cmd+Maj+G ; 3) attendre la feuille « Aller au dossier » (≤ 1 s) ; 4) remplir son champ avec le chemin (valeur AX, pas frappe touche par touche) ; 5) valider. En Enregistrer, relire le nom de fichier avant et le rétablir après si besoin.
- **Cas limites :** dossier supprimé / disque débranché → message « Dossier introuvable » et retrait de l'historique ; dossier iCloud non téléchargé → sauter quand même ; caractères spéciaux / accents / emoji → collés tels quels (indépendant AZERTY/QWERTY) ; échec après 1 s → F8.

### F2 — Saut par clic sur une fenêtre Finder
- Pendant qu'une fenêtre Enregistrer/Ouvrir est affichée, lister les fenêtres Finder visibles et leur dossier, poser sur chacune un calque transparent légèrement teinté avec le nom du dossier. Survol : surlignage plus marqué. Clic : saut, sans faire passer le Finder au premier plan. Clic sur le bureau vide : saut vers le Bureau.
- Le dossier choisi est ajouté aux récents (F5).
- **Cas limites :** onglets Finder → onglet visible ; partie masquée par la fenêtre d'enregistrement → pas de calque ; autres Spaces/écrans → seulement les fenêtres visibles ; les calques disparaissent dès fermeture de la fenêtre ou changement d'app (jamais de calque fantôme).
- **Réglage :** activer/désactiver ; couleur.

### F3 — Saut au clavier
- Raccourci Ctrl+G par défaut (modifiable), actif seulement quand une fenêtre d'enregistrement est détectée (pour ne pas voler Ctrl+G aux autres apps), sauf déclenchement du mode secours.
- Saute vers le dossier de la fenêtre Finder de devant ; sans fenêtre Finder : dernier dossier ouvert dans le Finder (F5) ; sans fenêtre détectée : F8.

### F4 — Panneau latéral
- Petit panneau flottant accolé au bord droit de la fenêtre d'enregistrement (à gauche si pas de place). Groupes : « Fenêtres Finder », « Suggéré » (F7, 1 dossier, étiquette « Habituel »), « Récents » (F5), « Favoris » (F6). Ligne : icône, nom, chemin abrégé en gris. 9 premières lignes numérotées : Ctrl+1 à Ctrl+9. Clic = saut. Suit la fenêtre, disparaît avec elle.
- **Cas limites :** plein écran / trop large → superposé en bas à droite ; liste vide → « Ouvrez un dossier dans le Finder ou ajoutez un favori ».
- **Réglage :** auto / au raccourci seulement / jamais ; nombre de récents (5 par défaut).

### F5 — Historique des dossiers récents
- Sources : sauts FolderHop, dossiers où l'utilisateur a enregistré/ouvert (F7), dossiers ouverts dans le Finder (lus au plus toutes les 30 s et à chaque ouverture de fenêtre).
- Classement par « frécence » (récent + fréquent), doublons fusionnés, 50 entrées gardées, 10 affichées max.
- Ignorer dossiers système/cachés (`/private`, `~/Library`) ; purger les disparus au démarrage ; bouton « Effacer l'historique ».

### F6 — Favoris
- Ajout par glisser-déposer dans les réglages, clic droit dans le panneau (« Épingler »), ou menu « Épingler le dossier Finder actuel ». Raccourci global optionnel par favori (ex. Ctrl+Option+1) qui saute si une fenêtre est ouverte. Import des favoris de la barre latérale du Finder (Accès complet au disque, facultatif).
- Stockés en signets macOS (bookmarks) pour suivre renommage/déplacement.

### F7 — Mémoire automatique (notre différence)
- **Apprentissage :** à la validation d'une fenêtre Enregistrer, noter app + extension (lue dans le nom saisi) + dossier final. Méthode pour retrouver le dossier final à valider au prototype : (a) dossier courant exposé via AX, (b) menu « Emplacement », (c) repérer le fichier créé avec ce nom dans les 5 s (surveillance FSEvents). Même chose pour Ouvrir (sans extension).
- **Suggestion :** clé la plus précise d'abord (app + extension), puis app seule. Affichée en tête de F4.
- **Saut automatique :** option « Aller directement au dossier habituel », activée par défaut pour Enregistrer uniquement, et seulement si la fenêtre s'ouvre dans un dossier générique (Documents, Bureau, Téléchargements, dossier personnel). Si l'app propose déjà un autre dossier, ne rien toucher. Si l'utilisateur tape au clavier dans les 300 premières ms, annuler.
- **Règles :** un dossier devient « habituel » après 2 utilisations sur les 5 dernières pour cette clé ; changement d'habitude après 2 utilisations du nouveau dossier. F11 est prioritaire sur F7. Alimente F5.

### F8 — Mode secours (fenêtres maison)
1. Copier le chemin du dossier cible dans le presse-papiers + notification « Chemin copié — collez-le dans la fenêtre ».
2. Option par app « Taper le chemin » (désactivée par défaut) : coller le chemin dans le champ actif puis Entrée.
3. Menu « Signaler une app non prise en charge » → ticket GitHub prérempli (app, version, macOS).

### F9 — Exclusions par app
- Liste d'apps exclues (réglages + menu « Désactiver dans [app] »). Dans une app exclue : ni calques, ni panneau, ni saut auto, ni raccourci. Liste par défaut livrée avec l'app si les tests en révèlent.

### F10 — Recherche de dossier au clavier (v1.1)
- Dans F4, taper filtre la liste puis cherche dans récents, favoris et index Spotlight des dossiers. Correspondance approximative (« cldev » → `Clients/Dupont/Devis`). Entrée = saut, Tab = compléter.

### F11 — Dossier imposé par app (v1.1)
- Réglage manuel par app, séparé Enregistrer / Ouvrir. Prioritaire sur F7.

### F12 — Autres explorateurs (v1.1)
- F2, F3, F5 lisent aussi Path Finder et ForkLift s'ils sont installés et autorisés.

## 4. Écrans, premier lancement, réglages

Pas de fenêtre principale ni d'icône Dock (`LSUIElement = YES`).

**Assistant de premier lancement (4 écrans)**
1. Bienvenue : animation 5 s du saut. « FolderHop ne lit jamais le contenu de vos fichiers et ne se connecte pas à internet. »
2. Accessibilité : bouton qui ouvre la bonne page de Réglages Système ; détection automatique de l'autorisation (chaque seconde) puis passage à la suite.
3. Automatisation du Finder : bouton « Autoriser » ; en cas de refus, explication pour réactiver.
4. Essai guidé : ouvre une fenêtre Enregistrer de démo + une fenêtre Finder. « Lancer au démarrage » coché par défaut.

Autorisation retirée plus tard → icône de barre des menus orange + « Autorisation manquante — corriger ».

**Menu de la barre des menus** : état Actif/En pause ; Récents ; Favoris + « Épingler le dossier Finder actuel » ; « Désactiver dans [app] » ; Réglages… (Cmd+,) ; Rechercher les mises à jour… ; Signaler un problème ; À propos (version, GitHub, « Soutenir le projet ») ; Quitter.

**Réglages (5 onglets)**

| Onglet | Contenu |
| --- | --- |
| Général | Lancer au démarrage ; langue (auto/fr/en) ; icône de barre des menus ; mises à jour auto |
| Saut | F2 oui/non + couleur ; raccourci F3 ; affichage F4 ; nombre de récents ; saut auto F7 |
| Favoris | Liste triable ; + / − ; raccourci par favori ; import barre latérale Finder |
| Apps | Exclusions F9 ; mode « Taper le chemin » F8 ; (v1.1) dossiers imposés F11 |
| Confidentialité | État des autorisations ; « Effacer l'historique et la mémoire » ; rappel : aucune donnée ne quitte le Mac |

SwiftUI, aspect natif, clair/sombre, compatible VoiceOver.

## 5. Architecture technique

- Swift 6 ; SwiftUI (réglages, panneau) ; AppKit (calques, fenêtres flottantes).
- Projet Xcode, macOS 14+, binaire universel, Hardened Runtime, **pas de sandbox** (l'accessibilité n'est pas permise en sandbox, donc pas de Mac App Store).
- Lancement au démarrage : `SMAppService`.
- Dépendances autorisées seulement : KeyboardShortcuts (sindresorhus, MIT) et Sparkle 2. Aucun outil d'analyse.

| Module | Responsabilité | Utilisé par |
| --- | --- | --- |
| `PermissionsManager` | Vérifier/demander Accessibilité, Automatisation Finder, Accès complet au disque | Assistant, menu, réglages |
| `DialogDetector` | F1 | Tous les modules d'interface |
| `DialogNavigator` | Saut vers un dossier | F2, F3, F4, F6, F7 |
| `FinderBridge` | Fenêtres Finder, dossiers, positions ; dernier dossier Finder | F2, F3, F5 |
| `OverlayController` | F2 | — |
| `SidePanelController` | F4 | — |
| `HistoryStore` | F5 | F4, menu |
| `FavoritesStore` | F6 (bookmarks, raccourcis) | F4, menu, réglages |
| `HabitEngine` | F7 | F4, DialogNavigator |
| `FallbackService` | F8 | F3 |
| `AppRules` | F9, F11, mode « taper » | Tous |
| `Settings` | Réglages | Tous |
| `Updater` | Sparkle | Menu, réglages |

**Données** : `~/Library/Application Support/FolderHop/` — `history.json`, `favorites.json`, `habits.json`, `rules.json` ; réglages simples dans `UserDefaults`. Uniquement chemins de dossiers, bundle IDs, extensions, dates. Jamais de contenu de fichier, jamais de frappe enregistrée. Écriture groupée (délai 2 s), fichier temporaire puis remplacement atomique.

**Autorisations**

| Autorisation | Obligatoire | Déclaration |
| --- | --- | --- |
| Accessibilité | Oui | Demande au premier lancement |
| Automatisation du Finder | Oui | `NSAppleEventsUsageDescription` + `com.apple.security.automation.apple-events` |
| Accès complet au disque | Non | Seulement si l'utilisateur clique « Importer » |

## 6. Distribution et mises à jour

- **Sparkle 2** : mises à jour signées EdDSA (`generate_keys`), app dans GitHub Releases, `appcast.xml` dans le dépôt ou GitHub Pages. Workflow GitHub Actions déclenché par tag `vX.Y.Z` : build, zip/dmg, release, appcast. Clé privée EdDSA en secret du dépôt. Vérification 1×/jour (désactivable).
- **Option A (gratuite, au départ)** : signature ad hoc ; avertissement Gatekeeper au 1er lancement (expliquer dans le README) ; Homebrew seulement via notre propre tap (`brew tap` + `brew trust`), Homebrew officiel désactivant depuis sept. 2026 les casks qui échouent à Gatekeeper ; risque que l'autorisation Accessibilité saute à chaque mise à jour (à vérifier au prototype).
- **Option B (99 $/an, plus tard)** : Developer ID + notarisation. Préparer dès le départ : bundle ID fixe `com.<pseudo>.folderhop`, Hardened Runtime, scripts de notarisation présents mais désactivés.
- Licence MIT. Fichiers : `README.md` (anglais), `README.fr.md`, `CONTRIBUTING.md`, `CHANGELOG.md`, `PRIVACY.md`, modèles de tickets (bug, app non prise en charge, idée). Traductions dans `Localizable.xcstrings` (en + fr).

## 7. Tests et critères d'acceptation

Matrice : TextEdit, Aperçu, Pages, Xcode (feuille + fenêtre, Ouvrir, Exporter) ; Word, Excel ; Photoshop ou Affinity, Figma ; Safari, Chrome, Firefox (téléchargement + champ « joindre un fichier ») ; Slack, VS Code ; Blender, GIMP, une app Java (F8) ; une app sandboxée de l'App Store. macOS 14, 15, 26, 27.

- [ ] F1 : détection < 300 ms dans toutes les apps de la matrice (hors fenêtres maison).
- [ ] Saut < 1 s ; nom de fichier conservé ; espaces/accents/emoji OK ; AZERTY = QWERTY.
- [ ] F2 : calques sur toutes les fenêtres Finder visibles, aucun calque restant après fermeture.
- [ ] F3 : Ctrl+G sans effet ailleurs quand aucune fenêtre n'est ouverte.
- [ ] F4 : le panneau suit la fenêtre, ne la recouvre pas, Ctrl+1 à 9 OK.
- [ ] F7 : après 2 PDF enregistrés depuis la même app dans le même dossier, le 3e s'ouvre directement dedans ; une image depuis la même app n'y va pas.
- [ ] F8 : dans Blender, le raccourci copie le chemin et affiche le message.
- [ ] F9 : aucune action dans une app exclue.
- [ ] Autorisations détectées sans relancer ; retrait signalé en orange.
- [ ] < 1 % CPU au repos, < 60 Mo de mémoire.
- [ ] Aucune connexion réseau hors Sparkle.
- [ ] Mise à jour 0.1.0 → 0.1.1 via Sparkle de bout en bout.

Tests unitaires : `HistoryStore`, `FavoritesStore`, `HabitEngine`, `AppRules`, formatage des chemins. Cible Xcode séparée « FolderHopTestHost » qui ouvre des fenêtres Enregistrer/Ouvrir (feuille et fenêtre).

## 8. Plan de développement (ordre du risque)

Chaque étape se termine par une démo testée à la main et un commit.

1. **Squelette** : projet Xcode FolderHop, macOS 14+, app de barre des menus sans Dock, Hardened Runtime, pas de sandbox, MIT, README minimal, app de test interne. Démo : icône + Quitter.
2. **Prototype du saut (décisif)** : `PermissionsManager`, `DialogDetector`, `FinderBridge`, `DialogNavigator`, Ctrl+G. Démo dans TextEdit, Safari, Word, Chrome, une app App Store. Vérifier aussi : (a) méthode de lecture du dossier final pour F7, (b) si l'autorisation Accessibilité survit à une recompilation.
3. **F2** `OverlayController`.
4. **F5, F6** stores + tests.
5. **F4** panneau.
6. **F7** `HabitEngine` + tests des règles.
7. **F8, F9**.
8. **Assistant + réglages + menu**, fr + en.
9. **Sparkle + GitHub Actions + tap Homebrew + README avec GIF + PRIVACY.md**.
10. **Recette** complète, v0.1.0 pour testeurs, puis v1.0.0.

**Consignes** : respecter les noms de modules ; ne rien ajouter du « hors périmètre » ; aucune connexion réseau hors Sparkle ; aucun enregistrement de frappe ; demander validation avant toute dépendance autre que Sparkle et KeyboardShortcuts ; tenir `CHANGELOG.md` à jour.
