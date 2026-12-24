# Modèles et textures à créer

| N° | Fichier | Priorité | Fait |
|---|---|---|---|
| 1 | `entrepot_mur.glb` | 1 | [ ] |
| 2 | `entrepot_poteau.glb` | 1 | [ ] |
| 3 | `entrepot_poutre.glb` | 1 | [ ] |
| 4 | `entrepot_verriere.glb` | 1 | [ ] |
| 5 | `entrepot_porte.glb` | 1 | [ ] |
| 6 | `entrepot_rayonnage.glb` | 2 | [ ] |
| 7 | `entrepot_rayonnage_effondre.glb` | 1 | [ ] |
| 8 | `entrepot_mezzanine.glb` | 2 | [ ] |
| 9 | `local_electrique.glb` | 2 | [ ] |
| 10 | `palettes_tombees.glb` | 1 | [ ] |
| 11 | `lit_camp.glb` | 1 | [ ] |
| 12 | `etabli.glb` | 1 | [ ] |
| 13 | `casier.glb` | 1 | [ ] |
| 14 | `meuble_tiroir.glb` | 1 | [ ] |
| 15 | `lampe_torche.glb` | 1 | [ ] |
| 16 | `barre_metal.glb` | 1 | [ ] |
| 17 | `calendrier.glb` | 3 | [ ] |
| 18 | `radio.glb` | 3 | [ ] |
| 19 | `notes.glb` | 3 | [ ] |
| 20 | `survivant.glb` | 1 | [ ] |
| 21 | `mains_fps.glb` | 1 | [ ] |
| 22 | `robot_manutention.glb` | 1 | [ ] |
| 23 | `oiseau.glb` | 2 | [ ] |
| 24 | `papillon.glb` | 2 | [ ] |
| 25 | `herbes_hautes.glb` | 2 | [ ] |
| 26 | `arbre.glb` | 3 | [ ] |
| 27 | `lierre.glb` | 3 | [ ] |
| 28 | `route_fissuree.glb` | 2 | [ ] |
| 29 | `voiture_berline.glb` | 2 | [ ] |
| 30 | `voiture_utilitaire.glb` | 3 | [ ] |
| 31 | `ville_lointaine.glb` | 2 | [ ] |
| 32 | `beton_sol` | 1 | [ ] |
| 33 | `beton_mur` | 2 | [ ] |
| 34 | `acier_rouille` | 2 | [ ] |
| 35 | `terre_herbe` | 2 | [ ] |

## 1. entrepot_mur.glb
```
FICHIER : assets/models/entrepot_mur.glb
DESCRIPTION : module de mur d'entrepôt 4x6x0,3, béton et bardage acier, fissures, humidité, lierre discret. Dimensions en mètres.
ARTICULATIONS : aucune.
ANIMATIONS : aucune.
TEXTURES : 2K.
BUDGET : 2000 triangles, 3 LOD.
RÈGLES : fichier .glb, origine au sol au centre, face vers +Z, échelle en mètres (1 unité = 1 m), collisions non incluses.
STYLE : ultraréaliste, photoréaliste, textures PBR réalistes (albédo, normale, rugosité, métal, occlusion), proportions réelles, monde abandonné depuis des années.
```

## 2. entrepot_poteau.glb
```
FICHIER : assets/models/entrepot_poteau.glb
DESCRIPTION : poteau acier IPN 0,3x0,3x6, peinture écaillée, rouille au pied. Dimensions en mètres.
ARTICULATIONS : aucune.
ANIMATIONS : aucune.
TEXTURES : 2K.
BUDGET : 800 triangles, 3 LOD.
RÈGLES : fichier .glb, origine au sol au centre, face vers +Z, échelle en mètres (1 unité = 1 m), collisions non incluses.
STYLE : ultraréaliste, photoréaliste, textures PBR réalistes (albédo, normale, rugosité, métal, occlusion), proportions réelles, monde abandonné depuis des années.
```

## 3. entrepot_poutre.glb
```
FICHIER : assets/models/entrepot_poutre.glb
DESCRIPTION : poutre treillis de toit, longueur 8, hauteur 0,6, acier rouillé. Dimensions en mètres.
ARTICULATIONS : aucune.
ANIMATIONS : aucune.
TEXTURES : 2K.
BUDGET : 2500 triangles, 3 LOD.
RÈGLES : fichier .glb, origine au sol au centre, face vers +Z, échelle en mètres (1 unité = 1 m), collisions non incluses.
STYLE : ultraréaliste, photoréaliste, textures PBR réalistes (albédo, normale, rugosité, métal, occlusion), proportions réelles, monde abandonné depuis des années.
```

## 4. entrepot_verriere.glb
```
FICHIER : assets/models/entrepot_verriere.glb
DESCRIPTION : module de verrière 4x0,2x3, cadre acier, vitres sales et partiellement brisées. Dimensions en mètres.
ARTICULATIONS : aucune.
ANIMATIONS : aucune.
TEXTURES : 2K.
BUDGET : 3000 triangles, 3 LOD.
RÈGLES : fichier .glb, origine au sol au centre, face vers +Z, échelle en mètres (1 unité = 1 m), collisions non incluses.
STYLE : ultraréaliste, photoréaliste, textures PBR réalistes (albédo, normale, rugosité, métal, occlusion), proportions réelles, monde abandonné depuis des années.
```

## 5. entrepot_porte.glb
```
FICHIER : assets/models/entrepot_porte.glb
DESCRIPTION : grande porte sectionnelle 6x0,2x5, panneaux acier, rails, chaînes, rouille. Dimensions en mètres.
ARTICULATIONS : 6 panneaux nommés panneau_1 à panneau_6, montée verticale de 5 m.
ANIMATIONS : `ouvrir` 8 s, avec à-coups.
TEXTURES : 4K.
BUDGET : 12000 triangles, 3 LOD.
RÈGLES : fichier .glb, origine au sol au centre, face vers +Z, échelle en mètres (1 unité = 1 m), collisions non incluses.
STYLE : ultraréaliste, photoréaliste, textures PBR réalistes (albédo, normale, rugosité, métal, occlusion), proportions réelles, monde abandonné depuis des années.
```

## 6. entrepot_rayonnage.glb
```
FICHIER : assets/models/entrepot_rayonnage.glb
DESCRIPTION : rayonnage industriel 2,7x1x4, montants bleus, lisses orange, cartons affaissés. Dimensions en mètres.
ARTICULATIONS : aucune.
ANIMATIONS : aucune.
TEXTURES : 2K.
BUDGET : 5000 triangles, 3 LOD.
RÈGLES : fichier .glb, origine au sol au centre, face vers +Z, échelle en mètres (1 unité = 1 m), collisions non incluses.
STYLE : ultraréaliste, photoréaliste, textures PBR réalistes (albédo, normale, rugosité, métal, occlusion), proportions réelles, monde abandonné depuis des années.
```

## 7. entrepot_rayonnage_effondre.glb
```
FICHIER : assets/models/entrepot_rayonnage_effondre.glb
DESCRIPTION : rayonnage effondré en travers d'une allée, largeur 3, passage libre de 1,1 sous la structure. Dimensions en mètres.
ARTICULATIONS : aucune.
ANIMATIONS : aucune.
TEXTURES : 2K.
BUDGET : 8000 triangles, 3 LOD.
RÈGLES : fichier .glb, origine au sol au centre, face vers +Z, échelle en mètres (1 unité = 1 m), collisions non incluses.
STYLE : ultraréaliste, photoréaliste, textures PBR réalistes (albédo, normale, rugosité, métal, occlusion), proportions réelles, monde abandonné depuis des années.
```

## 8. entrepot_mezzanine.glb
```
FICHIER : assets/models/entrepot_mezzanine.glb
DESCRIPTION : mezzanine acier 8x4x3, escalier, garde-corps, caillebotis. Dimensions en mètres.
ARTICULATIONS : aucune.
ANIMATIONS : aucune.
TEXTURES : 2K.
BUDGET : 10000 triangles, 3 LOD.
RÈGLES : fichier .glb, origine au sol au centre, face vers +Z, échelle en mètres (1 unité = 1 m), collisions non incluses.
STYLE : ultraréaliste, photoréaliste, textures PBR réalistes (albédo, normale, rugosité, métal, occlusion), proportions réelles, monde abandonné depuis des années.
```

## 9. local_electrique.glb
```
FICHIER : assets/models/local_electrique.glb
DESCRIPTION : armoire électrique 1,6x0,5x2, disjoncteurs, câbles pendants. Dimensions en mètres.
ARTICULATIONS : porte sur charnière gauche, 0 à 100 degrés.
ANIMATIONS : `ouvrir` 0,8 s.
TEXTURES : 2K.
BUDGET : 5000 triangles, 3 LOD.
RÈGLES : fichier .glb, origine au sol au centre, face vers +Z, échelle en mètres (1 unité = 1 m), collisions non incluses.
STYLE : ultraréaliste, photoréaliste, textures PBR réalistes (albédo, normale, rugosité, métal, occlusion), proportions réelles, monde abandonné depuis des années.
```

## 10. palettes_tombees.glb
```
FICHIER : assets/models/palettes_tombees.glb
DESCRIPTION : tas de palettes bois cassées 2x1x0,6, franchissable en sautant. Dimensions en mètres.
ARTICULATIONS : aucune.
ANIMATIONS : aucune.
TEXTURES : 2K.
BUDGET : 2500 triangles, 3 LOD.
RÈGLES : fichier .glb, origine au sol au centre, face vers +Z, échelle en mètres (1 unité = 1 m), collisions non incluses.
STYLE : ultraréaliste, photoréaliste, textures PBR réalistes (albédo, normale, rugosité, métal, occlusion), proportions réelles, monde abandonné depuis des années.
```

## 11. lit_camp.glb
```
FICHIER : assets/models/lit_camp.glb
DESCRIPTION : lit de camp 1,9x0,7x0,45, toile kaki tachée, couverture froissée. Dimensions en mètres.
ARTICULATIONS : aucune.
ANIMATIONS : aucune.
TEXTURES : 4K.
BUDGET : 5000 triangles, 3 LOD.
RÈGLES : fichier .glb, origine au sol au centre, face vers +Z, échelle en mètres (1 unité = 1 m), collisions non incluses.
STYLE : ultraréaliste, photoréaliste, textures PBR réalistes (albédo, normale, rugosité, métal, occlusion), proportions réelles, monde abandonné depuis des années.
```

## 12. etabli.glb
```
FICHIER : assets/models/etabli.glb
DESCRIPTION : établi 2x0,8x0,9, plateau bois marqué, étau, outils rouillés. Dimensions en mètres.
ARTICULATIONS : aucune.
ANIMATIONS : aucune.
TEXTURES : 2K.
BUDGET : 6000 triangles, 3 LOD.
RÈGLES : fichier .glb, origine au sol au centre, face vers +Z, échelle en mètres (1 unité = 1 m), collisions non incluses.
STYLE : ultraréaliste, photoréaliste, textures PBR réalistes (albédo, normale, rugosité, métal, occlusion), proportions réelles, monde abandonné depuis des années.
```

## 13. casier.glb
```
FICHIER : assets/models/casier.glb
DESCRIPTION : casier d'atelier 0,4x0,5x1,8, acier vert gris écaillé, rouille en bas, étiquette arrachée. Dimensions en mètres.
ARTICULATIONS : porte à charnières à gauche 0 à 110 degrés, poignée pivotante.
ANIMATIONS : `ouvrir` 0,8 s, `fermer` 0,6 s.
TEXTURES : 2K.
BUDGET : 3000 triangles, 3 LOD.
RÈGLES : fichier .glb, origine au sol au centre, face vers +Z, échelle en mètres (1 unité = 1 m), collisions non incluses.
STYLE : ultraréaliste, photoréaliste, textures PBR réalistes (albédo, normale, rugosité, métal, occlusion), proportions réelles, monde abandonné depuis des années.
```

## 14. meuble_tiroir.glb
```
FICHIER : assets/models/meuble_tiroir.glb
DESCRIPTION : meuble métal 0,6x0,6x0,9 à trois tiroirs, peinture grise usée. Dimensions en mètres.
ARTICULATIONS : tiroirs tiroir_1 à tiroir_3, course 0,4 vers +Z.
ANIMATIONS : `ouvrir` 0,6 s, `fermer` 0,5 s.
TEXTURES : 2K.
BUDGET : 3000 triangles, 3 LOD.
RÈGLES : fichier .glb, origine au sol au centre, face vers +Z, échelle en mètres (1 unité = 1 m), collisions non incluses.
STYLE : ultraréaliste, photoréaliste, textures PBR réalistes (albédo, normale, rugosité, métal, occlusion), proportions réelles, monde abandonné depuis des années.
```

## 15. lampe_torche.glb
```
FICHIER : assets/models/lampe_torche.glb
DESCRIPTION : torche de chantier en aluminium noir, longueur 0,22, lentille rayée. Dimensions en mètres.
ARTICULATIONS : interrupteur mobile.
ANIMATIONS : aucune.
TEXTURES : 2K.
BUDGET : 2000 triangles, 3 LOD.
RÈGLES : fichier .glb, origine au sol au centre, face vers +Z, échelle en mètres (1 unité = 1 m), collisions non incluses.
STYLE : ultraréaliste, photoréaliste, textures PBR réalistes (albédo, normale, rugosité, métal, occlusion), proportions réelles, monde abandonné depuis des années.
```

## 16. barre_metal.glb
```
FICHIER : assets/models/barre_metal.glb
DESCRIPTION : barre d'acier 0,8 de long, diamètre 0,035, ruban adhésif à la poignée, rouille. Dimensions en mètres.
ARTICULATIONS : aucune.
ANIMATIONS : aucune.
TEXTURES : 2K.
BUDGET : 1000 triangles, 3 LOD.
RÈGLES : fichier .glb, origine au sol au centre, face vers +Z, échelle en mètres (1 unité = 1 m), collisions non incluses.
STYLE : ultraréaliste, photoréaliste, textures PBR réalistes (albédo, normale, rugosité, métal, occlusion), proportions réelles, monde abandonné depuis des années.
```

## 17. calendrier.glb
```
FICHIER : assets/models/calendrier.glb
DESCRIPTION : calendrier mural 0,3x0,42, papier jauni, jour entouré, aucun texte de marque. Dimensions en mètres.
ARTICULATIONS : aucune.
ANIMATIONS : aucune.
TEXTURES : 1K.
BUDGET : 100 triangles, 3 LOD.
RÈGLES : fichier .glb, origine au sol au centre, face vers +Z, échelle en mètres (1 unité = 1 m), collisions non incluses.
STYLE : ultraréaliste, photoréaliste, textures PBR réalistes (albédo, normale, rugosité, métal, occlusion), proportions réelles, monde abandonné depuis des années.
```

## 18. radio.glb
```
FICHIER : assets/models/radio.glb
DESCRIPTION : poste radio portatif 0,3x0,1x0,18, antenne tordue, poussière. Dimensions en mètres.
ARTICULATIONS : boutons et antenne.
ANIMATIONS : aucune.
TEXTURES : 1K.
BUDGET : 2500 triangles, 3 LOD.
RÈGLES : fichier .glb, origine au sol au centre, face vers +Z, échelle en mètres (1 unité = 1 m), collisions non incluses.
STYLE : ultraréaliste, photoréaliste, textures PBR réalistes (albédo, normale, rugosité, métal, occlusion), proportions réelles, monde abandonné depuis des années.
```

## 19. notes.glb
```
FICHIER : assets/models/notes.glb
DESCRIPTION : cinq feuilles froissées A4 et un carnet, griffonnages illisibles. Dimensions en mètres.
ARTICULATIONS : aucune.
ANIMATIONS : aucune.
TEXTURES : 1K.
BUDGET : 500 triangles, 3 LOD.
RÈGLES : fichier .glb, origine au sol au centre, face vers +Z, échelle en mètres (1 unité = 1 m), collisions non incluses.
STYLE : ultraréaliste, photoréaliste, textures PBR réalistes (albédo, normale, rugosité, métal, occlusion), proportions réelles, monde abandonné depuis des années.
```

## 20. survivant.glb
```
FICHIER : assets/models/survivant.glb
DESCRIPTION : adulte de 1,78, veste de travail usée, pantalon cargo, bottes, peau avec pores et petites coupures. Dimensions en mètres.
ARTICULATIONS : squelette humanoïde complet, doigts compris.
ANIMATIONS : `se_relever`, `repos`, `marche`, `course`, `saut`, `accroupi`, `ramasser`, `attaque_legere`, `attaque_lourde`, `garde`, `esquive`.
TEXTURES : 4K mains et bras, 2K le reste.
BUDGET : 60000 triangles, 3 LOD.
RÈGLES : fichier .glb, origine au sol au centre, face vers +Z, échelle en mètres (1 unité = 1 m), collisions non incluses.
STYLE : ultraréaliste, photoréaliste, textures PBR réalistes (albédo, normale, rugosité, métal, occlusion), proportions réelles, monde abandonné depuis des années.
```

## 21. mains_fps.glb
```
FICHIER : assets/models/mains_fps.glb
DESCRIPTION : bras et mains en vue première personne, manches de veste usée, ongles sales, coupures. Dimensions en mètres.
ARTICULATIONS : squelette des bras, 5 doigts par main.
ANIMATIONS : `repos` 2 s, `ramasser` 0,8 s, `interagir` 0,6 s, `attaque_legere` 0,5 s, `attaque_lourde` 1,1 s, `garde` 0,3 s, `esquive` 0,4 s.
TEXTURES : 4K.
BUDGET : 20000 triangles, 3 LOD.
RÈGLES : fichier .glb, origine au sol au centre, face vers +Z, échelle en mètres (1 unité = 1 m), collisions non incluses.
STYLE : ultraréaliste, photoréaliste, textures PBR réalistes (albédo, normale, rugosité, métal, occlusion), proportions réelles, monde abandonné depuis des années.
```

## 22. robot_manutention.glb
```
FICHIER : assets/models/robot_manutention.glb
DESCRIPTION : robot de manutention défaillant haut de 2, chenilles, deux bras à pinces, gyrophare, câble rouge exposé dans le dos (maillage séparé nommé point_faible). Dimensions en mètres.
ARTICULATIONS : torse 360 degrés, épaules, coudes, pinces.
ANIMATIONS : `repos`, `marche`, `annonce_leger` 0,6 s, `attaque_legere`, `annonce_lourd` 1,2 s, `attaque_lourde`, `touche`, `mort` 2 s.
TEXTURES : 4K.
BUDGET : 35000 triangles, 3 LOD.
RÈGLES : fichier .glb, origine au sol au centre, face vers +Z, échelle en mètres (1 unité = 1 m), collisions non incluses.
STYLE : ultraréaliste, photoréaliste, textures PBR réalistes (albédo, normale, rugosité, métal, occlusion), proportions réelles, monde abandonné depuis des années.
```

## 23. oiseau.glb
```
FICHIER : assets/models/oiseau.glb
DESCRIPTION : petit oiseau type moineau ou pigeon, envergure 0,35. Dimensions en mètres.
ARTICULATIONS : ailes, tête, queue.
ANIMATIONS : `vol` en boucle 0,5 s, `pose`, `envol`.
TEXTURES : 1K.
BUDGET : 1200 triangles, 3 LOD.
RÈGLES : fichier .glb, origine au sol au centre, face vers +Z, échelle en mètres (1 unité = 1 m), collisions non incluses.
STYLE : ultraréaliste, photoréaliste, textures PBR réalistes (albédo, normale, rugosité, métal, occlusion), proportions réelles, monde abandonné depuis des années.
```

## 24. papillon.glb
```
FICHIER : assets/models/papillon.glb
DESCRIPTION : papillon, envergure 0,08, deux ailes texturées avec alpha. Dimensions en mètres.
ARTICULATIONS : une charnière par aile.
ANIMATIONS : `battement` en boucle 0,25 s.
TEXTURES : 1K.
BUDGET : 60 triangles, 3 LOD.
RÈGLES : fichier .glb, origine au sol au centre, face vers +Z, échelle en mètres (1 unité = 1 m), collisions non incluses.
STYLE : ultraréaliste, photoréaliste, textures PBR réalistes (albédo, normale, rugosité, métal, occlusion), proportions réelles, monde abandonné depuis des années.
```

## 25. herbes_hautes.glb
```
FICHIER : assets/models/herbes_hautes.glb
DESCRIPTION : touffe d'herbes hautes 0,6x0,6x0,9, cartes avec alpha. Dimensions en mètres.
ARTICULATIONS : aucune.
ANIMATIONS : aucune (vent géré par le jeu).
TEXTURES : 2K.
BUDGET : 300 triangles, 3 LOD.
RÈGLES : fichier .glb, origine au sol au centre, face vers +Z, échelle en mètres (1 unité = 1 m), collisions non incluses.
STYLE : ultraréaliste, photoréaliste, textures PBR réalistes (albédo, normale, rugosité, métal, occlusion), proportions réelles, monde abandonné depuis des années.
```

## 26. arbre.glb
```
FICHIER : assets/models/arbre.glb
DESCRIPTION : arbre feuillu de 9 poussant librement, feuillage avec alpha. Dimensions en mètres.
ARTICULATIONS : aucune.
ANIMATIONS : aucune.
TEXTURES : 2K.
BUDGET : 12000 triangles, 3 LOD.
RÈGLES : fichier .glb, origine au sol au centre, face vers +Z, échelle en mètres (1 unité = 1 m), collisions non incluses.
STYLE : ultraréaliste, photoréaliste, textures PBR réalistes (albédo, normale, rugosité, métal, occlusion), proportions réelles, monde abandonné depuis des années.
```

## 27. lierre.glb
```
FICHIER : assets/models/lierre.glb
DESCRIPTION : plaque de lierre rampant 2x2, feuilles avec alpha. Dimensions en mètres.
ARTICULATIONS : aucune.
ANIMATIONS : aucune.
TEXTURES : 2K.
BUDGET : 2000 triangles, 3 LOD.
RÈGLES : fichier .glb, origine au sol au centre, face vers +Z, échelle en mètres (1 unité = 1 m), collisions non incluses.
STYLE : ultraréaliste, photoréaliste, textures PBR réalistes (albédo, normale, rugosité, métal, occlusion), proportions réelles, monde abandonné depuis des années.
```

## 28. route_fissuree.glb
```
FICHIER : assets/models/route_fissuree.glb
DESCRIPTION : module de route 8x8, asphalte fissuré, herbe dans les fentes, marquage effacé. Dimensions en mètres.
ARTICULATIONS : aucune.
ANIMATIONS : aucune.
TEXTURES : 4K.
BUDGET : 2000 triangles, 3 LOD.
RÈGLES : fichier .glb, origine au sol au centre, face vers +Z, échelle en mètres (1 unité = 1 m), collisions non incluses.
STYLE : ultraréaliste, photoréaliste, textures PBR réalistes (albédo, normale, rugosité, métal, occlusion), proportions réelles, monde abandonné depuis des années.
```

## 29. voiture_berline.glb
```
FICHIER : assets/models/voiture_berline.glb
DESCRIPTION : berline abandonnée 4,5x1,8x1,45, sans marque, pneus à plat, rouille, mousse, vitres sales. Dimensions en mètres.
ARTICULATIONS : aucune.
ANIMATIONS : aucune.
TEXTURES : 2K.
BUDGET : 20000 triangles, 3 LOD.
RÈGLES : fichier .glb, origine au sol au centre, face vers +Z, échelle en mètres (1 unité = 1 m), collisions non incluses.
STYLE : ultraréaliste, photoréaliste, textures PBR réalistes (albédo, normale, rugosité, métal, occlusion), proportions réelles, monde abandonné depuis des années.
```

## 30. voiture_utilitaire.glb
```
FICHIER : assets/models/voiture_utilitaire.glb
DESCRIPTION : fourgon abandonné 5,2x2x2,3, sans marque, portière entrouverte, rouille. Dimensions en mètres.
ARTICULATIONS : aucune.
ANIMATIONS : aucune.
TEXTURES : 2K.
BUDGET : 20000 triangles, 3 LOD.
RÈGLES : fichier .glb, origine au sol au centre, face vers +Z, échelle en mètres (1 unité = 1 m), collisions non incluses.
STYLE : ultraréaliste, photoréaliste, textures PBR réalistes (albédo, normale, rugosité, métal, occlusion), proportions réelles, monde abandonné depuis des années.
```

## 31. ville_lointaine.glb
```
FICHIER : assets/models/ville_lointaine.glb
DESCRIPTION : silhouette de ville en ruine vue à 800 m, largeur 400, hauteur 100, tours abîmées et végétation. Dimensions en mètres.
ARTICULATIONS : aucune.
ANIMATIONS : aucune.
TEXTURES : 2K.
BUDGET : 15000 triangles, 3 LOD.
RÈGLES : fichier .glb, origine au sol au centre, face vers +Z, échelle en mètres (1 unité = 1 m), collisions non incluses.
STYLE : ultraréaliste, photoréaliste, textures PBR réalistes (albédo, normale, rugosité, métal, occlusion), proportions réelles, monde abandonné depuis des années.
```

## 32. beton_sol
```
FICHIERS : assets/textures/beton_sol_albedo.png, _normale.png, _rugosite.png, _metal.png, _occlusion.png
DESCRIPTION : sol en béton d'atelier, taches d'huile, fissures, poussière. Texture raccordable sans couture, couvrant 2x2 m, sans ombre ni lumière cuite.
TEXTURES : 4K, PNG.
STYLE : ultraréaliste, photoréaliste, PBR.
```

## 33. beton_mur
```
FICHIERS : assets/textures/beton_mur_albedo.png, _normale.png, _rugosite.png, _metal.png, _occlusion.png
DESCRIPTION : béton brut humide avec coulures. Texture raccordable sans couture, couvrant 2x2 m, sans ombre ni lumière cuite.
TEXTURES : 2K, PNG.
STYLE : ultraréaliste, photoréaliste, PBR.
```

## 34. acier_rouille
```
FICHIERS : assets/textures/acier_rouille_albedo.png, _normale.png, _rugosite.png, _metal.png, _occlusion.png
DESCRIPTION : tôle d'acier peinte et rouillée. Texture raccordable sans couture, couvrant 2x2 m, sans ombre ni lumière cuite.
TEXTURES : 2K, PNG.
STYLE : ultraréaliste, photoréaliste, PBR.
```

## 35. terre_herbe
```
FICHIERS : assets/textures/terre_herbe_albedo.png, _normale.png, _rugosite.png, _metal.png, _occlusion.png
DESCRIPTION : terre et herbe rase avec petits cailloux. Texture raccordable sans couture, couvrant 2x2 m, sans ombre ni lumière cuite.
TEXTURES : 2K, PNG.
STYLE : ultraréaliste, photoréaliste, PBR.
```
