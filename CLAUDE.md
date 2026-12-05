# FolderHop — instructions pour Claude Code

Ce dossier contient le projet FolderHop : une app de barre des menus pour Mac, gratuite et open source (MIT), qui fait sauter les fenêtres « Enregistrer » / « Ouvrir » vers le bon dossier.

- **Le cahier des charges complet est dans `SPEC.md`. Lis-le en entier avant d'écrire du code** et respecte-le (noms de modules, périmètre, consignes de la fin).
- Suis le plan de développement de `SPEC.md` (section 8), une étape à la fois, dans l'ordre. Commence par l'étape 1 (squelette) puis l'étape 2 (prototype du saut), qui est décisive.
- À la fin de chaque étape : compile, explique à l'utilisateur comment tester à la main sur son Mac, attends son retour avant de passer à la suivante, et fais un commit git.
- L'utilisateur parle français et n'est pas développeur : explique simplement ce que tu fais et ce qu'il doit faire (autorisations macOS à accorder, etc.).
- Ne rien ajouter qui soit « hors périmètre ». Aucune connexion réseau hors Sparkle. Aucun enregistrement de frappe. Demander avant d'ajouter une dépendance autre que Sparkle et KeyboardShortcuts.
- Tenir `CHANGELOG.md` à jour.
