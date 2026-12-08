<div align="center">
  <img src="FolderHop/Assets.xcassets/AppIcon.appiconset/icon_256x256.png" width="100" alt="FolderHop">
  <h1>FolderHop</h1>
  <p>Accédez directement au bon dossier depuis une fenêtre Enregistrer ou Ouvrir de macOS.</p>
  <p><a href="https://github.com/NeyRoxWZ/FolderHop/releases/latest"><strong>Télécharger</strong></a> · <a href="https://neyroxwz.github.io/FolderHop/">Site et démo</a> · <a href="https://github.com/NeyRoxWZ/FolderHop">Code source</a> · <a href="README.md">English</a></p>
  <p>Gratuit et open source · macOS 14+ · MIT</p>
  <a href="https://neyroxwz.github.io/FolderHop/"><img src="docs/demo.gif" width="920" alt="Un clic dans le Finder change le dossier de destination"></a>
</div>

## Fonctionnalités

- **Cliquez sur une fenêtre Finder** pendant qu'une fenêtre Enregistrer / Ouvrir est affichée : elle saute dans ce dossier.
- **Contrôle-G** saute vers la fenêtre Finder de devant (seulement quand une fenêtre d'enregistrement est affichée : les autres apps gardent Contrôle-G).
- **Panneau latéral** à côté de la fenêtre : fenêtres Finder, dossier suggéré, dossiers récents, favoris. Contrôle-1 à 9 choisit une ligne.
- **Mémoire automatique** : FolderHop retient, par app *et* par type de fichier, où vous enregistrez d'habitude. Après deux PDF enregistrés au même endroit depuis la même app, la fenêtre suivante s'y ouvre directement.
- **Mode secours** pour les apps à fenêtres maison (Blender, GIMP…) : Contrôle-G copie le chemin du dossier.
- **Favoris** avec raccourcis facultatifs, **dossiers récents**, **exclusions par app**.

## Installation

1. Téléchargez `FolderHop-x.y.z.dmg` dans les [Releases](https://github.com/NeyRoxWZ/FolderHop/releases) et glissez FolderHop dans Applications.
2. **Premier lancement :** FolderHop n'est pas notarisé par Apple (cela coûte 99 $/an). macOS dira qu'il ne peut pas le vérifier. Ouvrez **Réglages Système > Confidentialité et sécurité**, descendez et cliquez sur **Ouvrir quand même** à côté de FolderHop. À faire une seule fois.
3. Suivez l'assistant : autorisez l'**Accessibilité** et l'**Automatisation du Finder**.

Avec Homebrew :

```bash
brew tap neyroxwz/folderhop https://github.com/NeyRoxWZ/FolderHop
brew install --cask neyroxwz/folderhop/folderhop
```

Les mises à jour sont automatiques (Sparkle, signées). L'autorisation Accessibilité reste valable après une mise à jour.

## Confidentialité

FolderHop ne lit jamais le contenu de vos fichiers, n'enregistre jamais vos frappes et ne se connecte à internet que pour vérifier les mises à jour (une fois par jour, désactivable). Voir [PRIVACY.md](PRIVACY.md).

## Autres projets

[MacTendly](https://github.com/NeyRoxWZ/MacTendly) · [Traverse](https://github.com/NeyRoxWZ/traverse)

## Licence

MIT — voir [LICENSE](LICENSE).
