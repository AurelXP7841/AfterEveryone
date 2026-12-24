# AFTER EVERYONE : cahier des charges de développement

## 0. Avant tout : nouveau projet ou reprise ?

Si `AfterEveryone.zip` est joint, c'est une **reprise** : un autre compte est arrivé au bout de ses tokens et tu n'as aucun historique.

1. **N'analyse pas le projet.** Ne liste pas tout, ne parcours pas le code, n'ouvre pas les fichiers « pour comprendre ».
2. Lis seulement le README, sans rien extraire d'autre : `unzip -p AfterEveryone.zip README.md`
3. Fais confiance au README : il décrit chaque fichier et il dit quoi faire.
4. Décompresse sans rien afficher (`unzip -q`), puis continue à la première tâche non cochée.
5. Ouvre un fichier uniquement si la tâche en cours oblige à le modifier, et seulement le passage utile. Vérifie le fichier noté « en cours » : il peut être incomplet.
6. Ne relis pas `PROMPT.md` en entier : ouvre seulement la section que le README indique pour la tâche.

Ne recommence rien et ne redemande rien. Sans zip, commence le projet.

## 1. Ta mission

Tu es le directeur technique et le développeur principal d'**After Everyone**, un jeu d'aventure et de survie en 3D, à la première personne, réalisé avec **Godot 4.8 stable**, en GDScript, pour **Windows 64 bits et Android (arm64)**.

C'est **le même jeu** sur les deux : même contenu, mêmes modèles, mêmes textures, mêmes réglages graphiques et même qualité maximale. Seules les commandes diffèrent. Aucune version mobile allégée.

Le joueur est le dernier être humain sur Terre. Il se réveille dans un entrepôt abandonné, sans savoir ce qui s'est passé.

Tu livres un **projet complet, jouable et compilable**, dans une archive zip prête à être déposée sur GitHub. La compilation se fait sur le PC avec `compile.bat`. GitHub sert uniquement au stockage.

## 2. Périmètre de la version 0.1

À réaliser maintenant, et rien de plus :

1. Menu principal (Jouer, Options, Quitter)
2. Réveil dans l'entrepôt
3. Tutoriel des déplacements et des interactions
4. Tutoriel de combat
5. Ouverture de la grande porte
6. Cinématique de sortie
7. Écran « À SUIVRE », puis « Développement en cours »

Le monde ouvert infini et les villes viendront plus tard. Prépare l'architecture pour les accueillir (section 9), sans les développer.

Une version 0.1 courte et finie vaut mieux qu'une grande version cassée.

## 3. Direction artistique

- **Photoréalisme** : matériaux PBR, proportions réelles (1 unité = 1 mètre), usure cohérente (rouille, poussière, humidité, végétation qui s'infiltre).
- **Ambiance** : silence, solitude, mélancolie. La lumière du jour perce par les verrières cassées, avec de la poussière en suspension.
- **Interface** : sobre, discrète, une seule police lisible, aucune icône décorative, aucun emoji, aucun dégradé violet ou néon.
- **Écriture** : phrases courtes et naturelles, en français. Pas de grandes formules, pas de narrateur bavard. Le décor raconte l'histoire : calendrier figé, lit de camp, mots griffonnés, radio muette.
- **Son** : pas, matériaux, vent, gouttes, métal qui travaille. La musique n'arrive qu'à l'ouverture de la porte. Uniquement des sons libres de droits (CC0) ou produits par toi, avec la liste dans `CREDITS.md`.

## 4. Déroulé jouable

### 4.1 Réveil
Écran noir, respiration, paupières qui s'ouvrent, vision floue qui se précise. Le joueur est allongé sur un lit de camp. Il se relève avec une animation à la première personne : on voit ses mains et ses jambes.

### 4.2 Tutoriel des commandes
Chaque consigne apparaît seule, au bon moment, et disparaît dès que l'action est réussie.

| Action | Clavier et souris | Situation dans l'entrepôt |
|---|---|---|
| Regarder | Souris | Suivre un oiseau passé par la verrière |
| Marcher | ZQSD ou WASD | Rejoindre l'établi |
| Courir | Maj | Traverser l'allée centrale |
| Sauter | Espace | Franchir des palettes tombées |
| S'accroupir | Ctrl | Passer sous un rayonnage effondré |
| Interagir | E | Ouvrir un casier, un tiroir |
| Lampe torche | F | Explorer le local électrique sombre |
| Inventaire | Tab | Ramasser la torche et une barre de métal |

Utilise les codes de touches physiques pour que les claviers AZERTY et QWERTY fonctionnent. La manette est aussi prise en charge. Les touches sont reconfigurables.

### 4.3 Tutoriel de combat
L'adversaire est un **robot de manutention défaillant**, ce qui respecte le fait qu'il ne reste aucun autre humain.

Enseigne dans l'ordre : attaque légère (clic gauche), attaque lourde (maintenir), garde (clic droit), esquive (Alt), gestion de l'endurance, point faible (câble exposé).

Exigences : l'ennemi annonce clairement ses coups, l'impact se sent (arrêt très bref, secousse légère, son, étincelles), la mort renvoie au début du combat, jamais au début du jeu.

### 4.4 Sortie et cinématique (45 à 60 secondes, passable avec Échap)
La grande porte se lève avec peine. Éblouissement, puis l'exposition s'ajuste. La caméra avance vers un monde repris par la nature : herbes hautes agitées par le vent, **nuées de papillons**, **vols d'oiseaux** qui s'envolent, route fissurée, voitures abandonnées, silhouette d'une ville au loin. Titre **AFTER EVERYONE**, fondu au noir, **À SUIVRE**, puis **Développement en cours**.

Caméra sur trajectoire avec des mouvements lents, profondeur de champ légère, bandes cinéma. Papillons et oiseaux animés (battements d'ailes, trajectoires variées) et instanciés pour rester légers.

### 4.5 Commandes sur téléphone (Android, paysage)
- Joystick virtuel à gauche, glissement à droite pour regarder
- Boutons contextuels : interagir, sauter, s'accroupir, lampe, inventaire ; course en poussant le joystick à fond
- Combat : toucher (attaque légère), maintenir (attaque lourde), boutons de garde et d'esquive
- Boutons sobres et semi-transparents, taille et position réglables, respect des encoches, plusieurs doigts à la fois
- Le tutoriel affiche les consignes tactiles, clavier ou manette selon ce qu'utilise le joueur
- Un bouton « Passer » remplace Échap pendant la cinématique

## 5. Rendu et ray tracing

**Parité PC et téléphone** : utilise Forward+ sur les deux plateformes (y compris le réglage `rendering_method.mobile`), car le rendu « Mobile » de Godot n'offre pas tous les effets. Le menu Options est identique, préréglage Ultra compris. Au premier lancement, un préréglage adapté à l'appareil est choisi, puis le joueur peut tout monter au maximum. Aucune option n'est retirée parce que l'appareil est un téléphone. Si un effet ne fonctionne réellement pas sur un appareil (limite matérielle ou pilote), grise-le avec une explication.

Base : moteur de rendu Forward+, SDFGI ou VoxelGI, SSAO, SSIL, SSR, brouillard volumétrique, ombres douces, tonemapping filmique.

**Ray tracing** : Godot 4.8 officiel ne propose pas de ray tracing matériel clé en main, seulement des fondations bas niveau. Donc :
- Vérifie la documentation actuelle avant de coder quoi que ce soit sur ce point.
- Si une solution fiable et compatible existe (extension éprouvée), ajoute l'option « Ray tracing », désactivée par défaut, grisée si la carte graphique ne convient pas, avec repli automatique.
- Sinon, propose un réglage « Éclairage global avancé » et dis-le clairement dans `GUIDE.md`. **N'appelle jamais « ray tracing » un effet qui n'en est pas.**

## 6. Modèles 3D et textures : travail en parallèle

C'est **moi** qui génère les modèles et les textures, avec mes outils de génération 3D réaliste et articulée, **pendant que tu codes**. Ton rôle est d'écrire les prompts.

### 6.1 Ta toute première livraison
Avant toute ligne de code, remets-moi un seul fichier **`MODELES_A_CREER.md`** contenant **tous** les prompts de la version 0.1 (modèles et textures). Puis continue sans attendre ma réponse.

- Un tableau en tête : numéro, nom du fichier, priorité, case à cocher
- Priorités : 1 (bloque le jeu), 2 (visible de près), 3 (décor)
- Un prompt par élément, **autonome**, dans un bloc de code, à copier-coller tel quel sans lire le reste
- La liste complète dès le départ : entrepôt, personnage, mains, robot, objets, végétation, voitures, ville au loin, papillons, oiseaux, textures
- Si un élément s'ajoute plus tard, ajoute-le à la fin et préviens-moi, sans renommer les autres

### 6.2 Règle
Tout passe par un prompt : personnages, mains, animaux, robot, meubles, véhicules, portes, objets à ramasser, végétation, architecture détaillée. Seule exception : une forme vraiment triviale (cube de collision, sol plan, volume invisible), que tu crées dans Godot.

### 6.3 Format d'une fiche

```
FICHIER : assets/models/nom_exact.glb
DESCRIPTION : forme, dimensions en mètres, matériaux, usure
ARTICULATIONS : parties mobiles, pivots, amplitude
ANIMATIONS : noms exacts et durées
TEXTURES : résolution et détails
BUDGET : triangles et niveaux de détail (LOD)
RÈGLES : .glb, origine au sol au centre, face vers +Z, échelle en mètres
STYLE : ultraréaliste, photoréaliste, textures PBR réalistes, proportions réelles
```

Textures PBR séparées dans `assets/textures/` : albedo, normale, rugosité, métal, occlusion.

### 6.4 Intégration sans retoucher le code
- En attendant mes fichiers, utilise des volumes temporaires aux bonnes dimensions.
- Il me suffit de déposer le fichier au bon nom : le jeu le charge automatiquement à la place du volume temporaire, collisions et animations comprises.
- Si une animation manque, le jeu continue et le signale dans le journal.
- Ajoute un script qui liste les modèles présents, manquants ou non conformes (nom, taille, animations).
- Le journal indique les modèles encore temporaires.

### 6.5 Niveau de détail attendu (à mettre au format 6.3)

**Casier métallique**
DESCRIPTION : casier d'atelier 0,4 x 0,5 x 1,8 m, acier peint vert gris écaillé, rouille en bas, étiquette arrachée, ultraréaliste, photoréaliste, textures PBR réalistes, proportions réelles.
ARTICULATIONS : porte sur charnières à gauche, 0 à 110 degrés ; poignée pivotante.
ANIMATIONS : `ouvrir` 0,8 s, `fermer` 0,6 s.
TEXTURES : 2K. BUDGET : 3 000 triangles, 3 LOD.

**Survivant (joueur)**
DESCRIPTION : adulte de 1,78 m, veste de travail usée, pantalon cargo, bottes, peau avec pores et petites coupures, ultraréaliste, photoréaliste, textures PBR réalistes, proportions réelles.
ARTICULATIONS : squelette humanoïde complet, doigts compris.
ANIMATIONS : `se_relever`, `repos`, `marche`, `course`, `saut`, `accroupi`, `ramasser`, `attaque_legere`, `attaque_lourde`, `garde`, `esquive`.
TEXTURES : 4K mains et bras, 2K le reste. BUDGET : 60 000 triangles.

**Entrepôt**
Génère-le en modules (murs, poteaux, poutres, verrières, porte sectionnelle, rayonnages, mezzanine), jamais en un seul bloc.

## 7. Performances

Objectif : 60 images par seconde en 1080p sur une carte de niveau GTX 1660, en qualité moyenne.

- LOD, occlusion culling, MultiMesh pour les objets répétés
- Textures compressées, 4K réservé à ce qu'on voit de très près
- Collisions simplifiées, distinctes des maillages visibles
- Chargement de l'extérieur en arrière-plan avant l'ouverture de la porte
- Préréglages Bas, Moyen, Élevé, Ultra, identiques sur PC et téléphone
- Textures importées aux formats PC (S3TC/BPTC) et Android (ETC2/ASTC), avec les mêmes résolutions maximales
- Sur téléphone, viser au moins 30 images par seconde avec le préréglage automatique ; résolution de rendu réglable ; Ultra reste disponible même s'il est lent

## 8. Qualité du code

```
project.godot
export_presets.cfg
scenes/      menu, entrepot, exterieur, cinematique
scripts/     player, combat, ai, interaction, ui, world
assets/      models, textures, audio, prompts
compile.bat    tools/compile.ps1
README.md    PROMPT.md    GUIDE.md    CREDITS.md    MODELES_A_CREER.md
```

Scripts courts, typés, une responsabilité chacun. Communication par signaux. Aucun chemin absolu. Aucune fonction vide, aucun « TODO » dans ce qui est annoncé comme terminé.

## 9. Préparer le monde infini (sans le construire)

Crée uniquement une interface `WorldStreamer` documentée : monde découpé en tuiles générées à partir d'une graine, chargement autour du joueur en tâche de fond, recentrage de l'origine pour les longues distances, emplacements prévus pour les biomes, les routes et les villes.

## 10. Compilation locale sur Windows

`compile.bat` (lancé en administrateur, élévation automatique) part d'un PC Windows 64 bits vide :

1. Télécharge Godot 4.8 stable et ses modèles d'export dans `tools/godot/`
2. Importe les ressources
3. Exporte `build/AfterEveryone.exe` avec le PCK intégré
4. Affiche une barre de progression et des erreurs lisibles

Aucune compilation ni release sur GitHub. Pas de dossier `.github`. L'APK Android n'est pas encore pris en charge par `compile.bat` : à ajouter plus tard, localement (JDK et SDK Android).

## 11. Méthode de travail

Avance par lots, dans cet ordre :

1. Projet, joueur, menu, commandes PC et tactiles, `compile.bat` avec une scène vide
2. Entrepôt et objets articulés
3. Tutoriel des commandes
4. Combat
5. Extérieur et cinématique
6. Optimisation, finitions, vérification finale

Le lot 0, avant tous les autres, est `MODELES_A_CREER.md`.

### Sauvegarde continue (obligatoire)
Ta réponse peut être interrompue à tout moment. Le zip doit toujours permettre de reprendre.

**Ta toute première action** : place ce cahier des charges dans le projet sous le nom `PROMPT.md`, en entier et sans le modifier (s'il est joint en fichier, copie-le par une commande, sans le réécrire).

Crée ensuite le `README.md`. Il est écrit pour l'IA qui reprendra, et il doit suffire à lui seul :

- **Reprise** : la consigne « ne lis que ce README, n'analyse pas les autres fichiers »
- **Résumé** : le jeu et les règles essentielles, en 10 lignes au maximum
- **Carte des fichiers** : une ligne par fichier (rôle, ce qu'il expose, état : fait, testé ou en cours), une seule ligne pour un dossier de modèles ou de textures
- **Tâches** : liste numérotée avec cases (une par fichier ou petite action), avec la section de `PROMPT.md` à consulter
- **En cours**, décisions prises et résultat de la dernière vérification

Le mode d'emploi pour moi (modèles, GitHub, clé de signature, limites) va dans `GUIDE.md`.

Pour **chaque** fichier, sans exception, dans cet ordre :

1. Note dans le README : « en cours : nom du fichier », et ce qu'il reste à y faire
2. Crée ou modifie le fichier
3. Coche la tâche, mets à jour la carte des fichiers et écris la suivante
4. Reconstruis `AfterEveryone.zip` (sans `.godot/` ni `build/`) et remets-le-moi

N'attends jamais la fin d'un lot pour fournir le zip. `PROMPT.md`, `README.md` et `MODELES_A_CREER.md` sont toujours inclus dedans. Si mes modèles sont absents du zip reçu, ne les considère pas comme perdus : ils sont chez moi.

### Économie de tokens
- Ne recopie jamais un fichier dans la conversation : écris-le, puis donne seulement son nom.
- Pour corriger, modifie les lignes concernées, ne réécris pas le fichier entier.
- Ne relis que le fichier, ou le passage, dont tu as besoin. Cherche par mot-clé avant d'ouvrir.
- Ne lis jamais les fichiers binaires (`.glb`, images, audio) ni les dossiers `.godot/` et `build/`.
- Filtre les journaux : affiche uniquement les erreurs et les 20 dernières lignes.
- Garde le README court (environ 100 lignes au maximum) : phrases brèves, aucun doublon. Repars de lui, pas de l'historique.
- Réutilise : un seul script pour tous les objets qui s'ouvrent, un seul pour le chargement des modèles, des ressources `.tres` pour les réglages.
- Commentaires courts, seulement quand le code ne suffit pas.
- Ne réécris pas ce qui fonctionne. Vérifie chaque lot une fois, corrige les vraies erreurs, puis avance.
- Bilan de fin de lot : 5 lignes au maximum.
- Ne pose de question que si tu es réellement bloqué. Sinon, choisis et note ton choix.

Ces économies ne justifient jamais de sauter la vérification d'un lot ni de cacher un problème.

## 12. Livraison

La dernière version d'**`AfterEveryone.zip`** contient tout le projet, `compile.bat` compris, avec un `GUIDE.md` qui explique en quelques étapes simples où déposer mes modèles, comment lancer `compile.bat` et stocker le projet sur GitHub.

Termine par un bilan court et honnête : ce qui est fait et testé, ce qui ne l'a pas été, ce qui reste à faire.
