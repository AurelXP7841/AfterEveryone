# After Everyone : reprise
Ne lis que ce README, n'analyse pas les autres fichiers.

## Résumé
Survie 3D à la première personne (F5 : troisième personne), Godot 4.8, GDScript, Windows et Android, même qualité (Forward+).
Compilation locale par compile.bat ; GitHub = stockage seulement.
v0.1 : menu, réveil, tutoriels, combat, porte, cinématique, « À SUIVRE ». Textes du jeu en anglais.
L'utilisateur génère les modèles ; volumes temporaires en attendant.

## Carte
- PROMPT.md : cahier des charges (fait)
- MODELES_A_CREER.md : prompts 3D et textures (fait)
- project.godot : réglages (fait, non testé)
- scripts/player/player.gd : déplacements, 1re / 3e personne (F5, molette, V, visée) (fait, non testé)
- scripts/ui/graphics.gd : autoload Gfx, Potato / Normal / Realism et ray tracing (SDFGI + SSR) (fait, non testé)
- scenes/entrepot.tscn, scripts/world/warehouse.gd : entrepôt (fait, non testé)
- scripts/world/models.gd : Models.spawn, volume temporaire si absent (fait, non testé)
- scripts/interaction/openable.gd : ouvrir/fermer avec E (fait, non testé)
- assets/models, assets/textures : reçus, inclus dans le zip

- scripts/ui/menu.gd, ui.gd, tutorial.gd, scenes/menu.tscn : menu, crédits, tutoriel, pause (fait, non vu)

- compile.bat, tools/compile.ps1 : installe Godot, compile l'exe (non testé)
- GUIDE.md : mode d'emploi (fait)

- scripts/ui/logo.gd, world/backdrop.gd : menu animé (testé sans affichage)
- scripts/world/director.gd, exterior.gd : cinématiques, extérieur (testé sans affichage)

- scripts/world/atmosphere.gd, clutter.gd, ui/prompt.gd : ambiance sombre, parcours, consignes animées (vu sur une capture au réveil ; parcours non joué)

- scripts/combat/combat.gd, player/hands.gd, ui/objectives.gd : combat, mains, objectifs (chargement testé, non joué)

## Tâches (section de PROMPT.md)
1. [x] Modèles à créer (6)
2. [x] Joueur, déplacements PC (4.2)
3. [ ] Actions reconfigurables et manette (4.2)
4. [x] Menu et options graphiques (non testés)
5. [ ] Commandes tactiles (4.5)
6. [ ] compile.bat fait (Windows, non testé sous Windows) ; reste l'APK local (PROMPT 10)
7. [x] GUIDE.md, CREDITS.md (10, 12)
8. [ ] Chargeur fait ; reste le vérificateur (6.4)
9. [x] Entrepôt, objets, réveil (sans animation des mains)
10. [x] Tutoriel (4.2), sans l'oiseau
11. [x] Combat (4.3), sans sons ; non joué
12. [ ] Extérieur et cinématique faits ; reste WorldStreamer (9)
13. [ ] Optimisation et vérification (7)

## En cours
Mains FPS (mains_fps.glb) à la place du SWAT, plus de 3e personne, pistolet animé, hangar géant (scripts/world/hangar.gd remplace exterior.gd). Non testé.
Rien. En attente du retour de l'utilisateur sur F5, les niveaux de détail et le ray tracing. Ensuite : tâche 3.
Corrigé : lignes en double dans hands.gd qui bloquaient le script.
Realism sans ray tracing = rendu d'origine. L'export Windows x86_64 ne tourne pas sur Raspberry Pi.
À savoir : lampe_torche.glb fait 688 136 triangles (budget 2 000).

## Reprise (nouvelle instance)
- scripts/world/sfx.gd, SONS.md : sons câblés, les 14 mp3 sont dans assets/audio/sfx (non testés).
- L'utilisateur compile avec compile.bat (RTX 5090, 64 Go). Ne pas tester le rendu ici : trop lourd (3 Go de RAM).
- Jamais joué par l'IA : parcours, combat, placement des mains et de la barre. Attendre ses captures.
- Consigne utilisateur : pas de tests, coder et livrer ; il teste lui-même.
- Reste : manette et touches, WorldStreamer, APK, calendrier.glb, alléger textures et lampe_torche.
- Zip : seulement les fichiers modifiés (AfterEveryone_changes.zip) ; signaler toute suppression.
