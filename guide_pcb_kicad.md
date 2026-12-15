# Concevoir les deux PCB du LiDAR avec KiCad — roadmap et FAQ

Écrit le 14 décembre 2026, pour KiCad 10 (la version installée est la 10.0.8).
Ce guide complète la « piste parallèle » de `roadmap_lidar.html` et la commande 3 de
`liste_composants_phases_1-3.md`.

Rappel de ce qu'on fabrique :
- **carte de réception (RX)** : SiPM MicroFC-30035, filtre de polarisation, TLV3501, potentiomètre de seuil, sortie STOP ;
- **carte d'émission (TX)** : LMG1020, EPC2016C, condensateurs de stockage, diode laser SPL S1L90H_3, résistance de charge.

Les deux seront fabriquées **et assemblées** par JLCPCB.

---

## Partie 1 — La roadmap

### Étape 0 — Décisions avant d'ouvrir KiCad (1 soirée)

1. **Un projet KiCad par carte.** Dans KiCad, un projet = un schéma + un PCB. Le projet
   `Lidar/` actuel est vide : le plus simple est de le supprimer et de créer
   `Lidar_RX/` et `Lidar_TX/` (Fichier → Nouveau projet).
2. **Commencer par la carte RX.** Elle est plus simple et moins risquée : c'est elle qui
   sert de carte d'apprentissage. La TX, avec sa boucle de 20 A en quelques
   nanosecondes, passe en second, quand les réflexes sont là.
3. **Nombre de couches.**
   - TX : **4 couches**, sans hésiter. La boucle condensateur → laser → GaN se referme
     par le plan de masse juste en dessous ; plus il est proche (0,1 à 0,2 mm sur la
     couche 2), plus l'inductance est faible, plus le flash est court. C'est ce que
     font les cartes d'évaluation TI et EPC.
   - RX : 2 couches suffisent ; 4 couches restent plus confortables et coûtent peu
     de plus chez JLCPCB.
4. **Taille des cartes** : viser petit, environ 30 × 40 mm. Au-delà de 100 × 100 mm le
   prix grimpe.
5. **Lire les notes d'application avant de dessiner** (pas après) : la datasheet du
   MicroFC (section sortie rapide), la note onsemi sur la polarisation et la lecture
   des SiPM, la doc du LMG1020EVM-006 et de l'EPC9126. Leurs schémas et leurs
   layouts sont les meilleurs modèles possibles : les copier intelligemment est la
   bonne démarche, pas de la triche.

### Étape 1 — Préparer KiCad (1 soirée)

1. **Suivre un tutoriel complet une fois**, sur un circuit bidon (une LED, une
   résistance, un connecteur), jusqu'aux Gerbers. Le but est de voir tout le
   parcours schéma → PCB → fabrication avant d'y mettre les vrais composants.
   Le tutoriel « Getting Started » de la doc officielle KiCad suffit.
2. **Installer depuis le gestionnaire de plugins** (Plugin and Content Manager) :
   - *Fabrication Toolkit* : génère d'un clic Gerbers + perçage + BOM + fichier de
     placement au format JLCPCB ;
   - *Interactive HTML BOM* (facultatif) : utile pour souder les pièces à la main.
3. **Installer `easyeda2kicad`** (`pipx install easyeda2kicad`) : il récupère symbole,
   empreinte et modèle 3D à partir d'une référence LCSC (`C506817`, par exemple).
4. **Créer une bibliothèque propre au projet** (symboles + empreintes) et ne jamais
   modifier les bibliothèques standard.
5. **Mettre les projets sous git** dès le départ (voir la FAQ).

### Étape 2 — Les composants dans KiCad (1 à 2 soirées)

Pour chaque composant, il faut trois choses : un **symbole** (schéma), une
**empreinte** (les pastilles sur le cuivre) et, idéalement, un **modèle 3D**.

| Composant | Où chercher l'empreinte | Point d'attention |
|---|---|---|
| Résistances, condensateurs | Bibliothèques standard KiCad | 0402 ou 0603 pour ce qu'assemble JLCPCB, 0805 pour ce que tu soudes toi-même |
| TLV3501 (SOT-23-6) | Standard : `Package_TO_SOT_SMD:SOT-23-6` | Vérifier le brochage avec la datasheet TI, il ne dépend pas du boîtier |
| MicroFC-30035-SMT | Site onsemi, ou à dessiner d'après la datasheet | Pastilles sous le boîtier : soigner l'empreinte au dixième de mm |
| LMG1020YFFR (WCSP) | TI (via Ultra Librarian) ou easyeda2kicad | Billes au pas de 0,4 mm : vérifier que JLCPCB l'assemble |
| EPC2016C | Site EPC (fichiers de CAO fournis) | Boîtier puce nue à barrettes : reprendre la pastille recommandée par EPC |
| SPL S1L90H_3 | Site ams OSRAM ou à dessiner | Vérifier dans quelle direction sort le faisceau (voir étape 5) |
| Connecteurs SMA | Standard : `Connector_Coaxial` | Choisir un modèle « edge mount » réellement vendu par LCSC |

**Ajouter à chaque symbole deux champs** : `MPN` (référence fabricant) et `LCSC`
(numéro de pièce LCSC). Le plugin Fabrication Toolkit lit le champ `LCSC` pour la
nomenclature JLCPCB.

**Vérifier chaque empreinte faite main ou téléchargée** : imprimer le PCB à l'échelle
1:1 et poser le composant (ou sa cote dans la datasheet) dessus, contrôler la broche 1,
et comparer pastille par pastille avec le *recommended land pattern* de la datasheet.
Une empreinte fausse est l'erreur qui coûte le plus cher : elle ne se rattrape pas.

### Étape 3 — Le schéma (1 à 2 soirées par carte)

1. Placer les composants, relier avec des fils courts et des **étiquettes de net**
   (`STOP`, `VBIAS`, `HV`, `TRIG`…) plutôt qu'avec de longs fils.
2. Un condensateur de découplage par broche d'alimentation, dessiné juste à côté de
   la puce : ça rappelle de le placer au même endroit sur le PCB.
3. Prévoir dès le schéma : les **points de test**, les **trous de fixation**, les
   **connecteurs** (alimentation, signal, SMA), une **LED témoin** de présence de
   haute tension sur la TX et une **résistance de décharge** sur le condensateur HT.
4. Lancer l'**ERC** (Inspecter → Contrôle des règles électriques) et corriger jusqu'à
   zéro erreur. Lire chaque avertissement plutôt que de les ignorer en bloc.
5. Assigner les empreintes à tous les symboles (Outils → Assigner les empreintes).

### Étape 4 — Préparer la carte (1 soirée)

1. Mettre à jour le PCB depuis le schéma (**F8**).
2. **Board Setup** (Fichier → Configuration de la carte) :
   - nombre de couches et empilement : reprendre l'un des empilements standard de
     JLCPCB (épaisseurs données sur leur site) ;
   - règles minimales ; des valeurs prudentes, au-dessus des limites de JLCPCB :
     piste et isolement 0,15 mm, via 0,3 mm de perçage / 0,6 mm de diamètre,
     cuivre à 0,3 mm du bord ;
   - **classes de nets** : `HV` (isolement plus large, 0,3 mm et plus),
     `PWR` (pistes larges), `RF` pour les lignes rapides.
3. Dessiner le contour de la carte sur la couche `Edge.Cuts`.

### Étape 5 — Le placement (la moitié du travail)

Le placement décide de la qualité de la carte ; le routage ne fait que suivre. Placer
dans cet ordre : les composants critiques, puis ce qui est imposé par la mécanique,
puis le reste.

**Carte TX :**
1. La **boucle de puissance** d'abord : condensateurs de stockage, diode laser,
   EPC2016C, collés les uns aux autres. La boucle doit tenir en quelques mm, avec le
   plan de masse continu juste en dessous. Plusieurs petits condensateurs en
   parallèle valent mieux qu'un gros (moins d'inductance). Regarder comment
   l'EPC9126 dispose ces trois éléments et faire pareil.
2. Le **LMG1020** juste à côté de la grille de l'EPC2016C (boucle de grille la plus
   courte possible), avec son découplage 5 V collé à ses billes.
3. La **diode laser au bord de la carte**, faisceau dirigé vers l'extérieur, sans
   composant ni connecteur dans l'axe.
4. Les connecteurs (HT, 5 V, TRIG) sur les autres bords, loin du laser.

**Carte RX :**
1. Le **SiPM** à l'endroit où l'optique viendra se placer (phase 5), avec des trous de
   fixation autour pour un futur support de lentille.
2. Le **TLV3501** au plus près de la sortie rapide du SiPM.
3. Le **filtre de polarisation** (R + C) collé au SiPM, côté haute tension.
4. Le connecteur SMA de la sortie rapide (pour l'oscilloscope) et le connecteur STOP
   au bord.
5. Le potentiomètre accessible au tournevis, loin du chemin du signal rapide.

Contrôler souvent dans la **vue 3D** (Alt+3) : elle révèle les collisions et les
composants mal orientés.

### Étape 6 — Le routage (1 à 2 soirées par carte)

1. Router d'abord les nets critiques, à la main : boucle laser, grille, signal rapide
   du SiPM. Les autres ensuite.
2. Pour la boucle laser, utiliser des **zones de cuivre** plutôt que des pistes.
3. Remplir la couche 2 d'une **zone GND** sur toute la carte, et ne rien router dedans.
4. Mettre des **vias de couture** GND un peu partout, et au moins un via de masse
   directement contre la pastille GND de chaque condensateur de découplage.
5. Lignes rapides vers un SMA : piste à 50 Ω (voir la FAQ). Sur moins de 1 à 2 cm,
   c'est moins critique, mais autant prendre l'habitude.
6. Lancer le **DRC** (Inspecter → Contrôle des règles de conception) jusqu'à zéro
   erreur et zéro connexion non routée.

### Étape 7 — Finitions (1 soirée)

- Sérigraphie : nom de la carte, version (`RX v1`), date, repères des connecteurs
  (`+28V`, `GND`, `STOP`…), polarité des diodes, broche 1 des puces, un avertissement
  `LASER 905 nm` sur la TX.
- Repasser la checklist de la fin de ce fichier.
- Me demander une relecture (voir plus bas).

### Étape 8 — Commander chez JLCPCB

1. Générer les fichiers avec Fabrication Toolkit (Gerbers, perçage, BOM, CPL).
2. Téléverser le zip, choisir l'épaisseur et l'empilement qui correspondent à ce qui
   a été réglé dans Board Setup.
3. Activer l'assemblage (PCBA), charger BOM et CPL.
4. **Vérifier l'aperçu de placement** : c'est là qu'on repère les composants tournés de
   90° ou 180° (problème très courant, surtout sur les diodes et les puces). Corriger
   la rotation dans l'interface JLCPCB ou dans un champ de rotation du plugin.
5. Pour les pièces absentes du stock LCSC (probablement le SiPM, peut-être d'autres) :
   *global sourcing* ou envoi de tes propres composants. Compter des délais en plus.
6. Commander 5 PCB, en faire assembler 2.

### Calendrier indicatif

| Étape | Durée |
|---|---|
| 0–1 Décisions + préparation de KiCad | 1 week-end |
| 2–4 Composants, schéma et configuration RX | 1 week-end |
| 5–7 Placement, routage, finitions RX | 1 week-end |
| 2–7 Carte TX complète | 1 à 2 week-ends |
| 8 Commande, fabrication, livraison | 1 à 3 semaines |

On peut commander la RX seule d'abord : elle sert dès la phase 2, alors que la TX
n'est utile qu'en phase 3.

---

## Partie 2 — FAQ : les questions qui vont venir

### Concepts de base

**Symbole, empreinte, modèle 3D : quelle différence ?**
Le symbole est le dessin logique dans le schéma (des broches numérotées). L'empreinte
est le dessin physique sur le cuivre (des pastilles). Le lien entre les deux se fait
par les numéros de broches : la broche 3 du symbole est raccordée à la pastille 3 de
l'empreinte. Si les numéros ne correspondent pas, la carte est fausse même si tout a
l'air propre. Le modèle 3D sert à la vue 3D, il n'a aucun effet sur la fabrication.

**Pourquoi le schéma et le PCB sont-ils séparés ?**
Le schéma dit *qui est relié à qui* ; le PCB dit *où et comment*. Les modifications
vont toujours dans le sens schéma → PCB (F8). Ne pas ajouter de composant directement
dans le PCB : il disparaîtrait à la prochaine mise à jour.

**C'est quoi le « chevelu » (ratsnest) ?**
Les fines lignes droites qui apparaissent dans le PCB : elles montrent les connexions
du schéma qui ne sont pas encore routées. Le but est d'en faire disparaître toutes.

### Schéma

**L'ERC dit « Input Power pin not driven by any Output Power pins ».**
Classique. KiCad ne sait pas qu'une tension arrive par un connecteur. Ajouter un
symbole `PWR_FLAG` sur chaque net d'alimentation qui entre par un connecteur (GND,
+3V3, +5V, VBIAS, HV).

**Fils ou étiquettes ?**
Fils pour les liaisons courtes et évidentes ; étiquettes pour tout ce qui traverse le
schéma. Deux étiquettes de même nom sont reliées, même sans fil visible.

**Une seule feuille ou un schéma hiérarchique ?**
Une seule feuille par carte suffit largement ici.

### Empreintes et composants

**Je ne trouve pas l'empreinte d'un composant.**
Dans l'ordre : bibliothèques standard de KiCad, `easyeda2kicad` avec le numéro LCSC,
site du fabricant (TI, EPC, onsemi fournissent souvent des fichiers de CAO), puis
SnapEDA ou Ultra Librarian. En dernier recours, la dessiner dans l'éditeur
d'empreintes en recopiant les cotes du *recommended land pattern* de la datasheet.

**Quelle taille pour les résistances et condensateurs ?**
0402 ou 0603 pour tout ce que JLCPCB assemble (plus compact, moins d'inductance sur
les condensateurs de découplage). 0805 et plus pour ce que tu soudes à la main.

**JLCPCB : pièces « Basic » ou « Extended » ?**
Les Basic sont déjà chargées sur leurs machines. Chaque référence Extended différente
coûte quelques dollars de frais de chargement. Pour les R et C, choisir des valeurs
dans les Basic quand c'est possible.

**Et les composants traversants (potentiomètre, connecteurs) ?**
JLCPCB sait les monter, mais c'est plus cher. On peut aussi les laisser hors
assemblage et les souder soi-même : c'est facile à la main.

### Placement et routage

**Quelle largeur pour les pistes ?**
Signaux logiques : 0,2 à 0,25 mm. Alimentations : 0,4 à 0,5 mm et plus. Haute tension
(jusqu'à 35 V) : largeur normale, mais isolement d'au moins 0,3 mm. Boucle laser :
des zones de cuivre, pas des pistes. Le calculateur intégré (Outils → Calculateur →
Largeur de piste) donne la largeur selon le courant.

**Faut-il séparer la masse analogique et la masse numérique ?**
Non. Un plan de masse continu, sans fente, sous toute la carte. Le courant de retour
d'un signal rapide passe juste sous sa piste ; une fente l'oblige à faire un détour,
ce qui crée une boucle et du bruit. Les séparations de masse posent plus de problèmes
qu'elles n'en règlent.

**Comment faire un plan de masse ?**
Ajouter une zone remplie (Placer → Zone) sur la couche voulue, l'affecter au net
`GND`, dessiner le contour autour de la carte. **B** recalcule le remplissage. Penser à
appuyer sur B avant le DRC et avant de générer les Gerbers.

**Raccord des pastilles à la zone : thermique ou plein ?**
Les rayons thermiques facilitent la soudure à la main. Pour les pastilles assemblées
par JLCPCB dans la boucle laser, une connexion pleine réduit l'inductance. On peut
régler ça pastille par pastille.

**Comment avoir une piste à 50 Ω ?**
Avec une piste en *guide d'ondes coplanaire avec plan de masse* (piste sur la couche 1,
masse de chaque côté sur la couche 1 et plan GND en dessous). Calculer la largeur avec
l'outil de JLCPCB ou le calculateur de KiCad (Lignes de transmission), en entrant
l'épaisseur de diélectrique de l'empilement choisi. Sur une carte 4 couches avec un
diélectrique fin, la piste fait autour de 0,2 à 0,35 mm ; sur une 2 couches de 1,6 mm,
plus de 2 mm en microstrip simple, d'où l'intérêt du coplanaire.

**Comment sonder un signal rapide à l'oscilloscope ?**
Le fil de masse de 15 cm de la sonde ajoute des oscillations parasites à l'échelle de
la nanoseconde. Prévoir un connecteur SMA, ou une paire de pastilles « signal + masse »
espacées pour le ressort de masse court fourni avec la sonde.

**Où mettre les vias ?**
Contre les pastilles GND des condensateurs de découplage (pas au bout d'une piste),
et en couture le long des bords et autour des lignes rapides. Éviter les vias dans
les pastilles des composants assemblés (la soudure s'écoule dedans), sauf si la
datasheet le demande.

### Fabrication

**Les composants sont tournés de travers dans l'aperçu JLCPCB.**
Problème fréquent : l'origine de rotation des empreintes KiCad n'est pas toujours
celle de JLCPCB. Corriger dans leur aperçu (ils vérifient aussi à la main), ou
ajouter un champ de correction de rotation lu par Fabrication Toolkit.

**Quels fichiers envoyer ?**
Gerbers + fichier de perçage (zip) pour la fabrication ; BOM + CPL pour l'assemblage.
Fabrication Toolkit génère les quatre.

**Comment vérifier les Gerbers avant d'envoyer ?**
Les ouvrir dans le visualiseur Gerber de KiCad (GerbView) ou dans l'aperçu en ligne
de JLCPCB, et regarder chaque couche une par une.

### Pratique

**Raccourcis utiles.**
Schéma : A ajouter un symbole, P ajouter une alimentation, W fil, L étiquette,
E propriétés, R rotation, M déplacer.
PCB : X router une piste, V changer de couche (ajoute un via) pendant le routage,
D déplacer en gardant les pistes, F passer de l'autre côté, B remplir les zones,
Alt+3 vue 3D. La touche `?` affiche la liste complète.

**Git avec KiCad ?**
Oui : `git init` dans le dossier du projet. Ignorer les fichiers de verrou et de
sauvegarde (`*.lck`, `*-backups/`, `fp-info-cache`, `*.kicad_prl`). Faire un commit
à chaque étape (schéma fini, placement fait, routage fait).

**Le fichier `~Lidar.kicad_pro.lck` ?**
Un verrou créé quand le projet est ouvert dans KiCad. Il disparaît à la fermeture.
S'il reste après un plantage, on peut le supprimer, KiCad fermé.

---

## Checklist avant de commander

- [ ] ERC : zéro erreur.
- [ ] DRC : zéro erreur, zéro connexion non routée, zones remplies (B).
- [ ] Chaque empreinte vérifiée contre la datasheet, broche 1 comprise.
- [ ] Chaque composant a un champ `LCSC`, et la pièce est en stock.
- [ ] Le TLV3501 est alimenté en 3,3 V, jamais en 5 V (il pilote l'entrée du TDC7200).
- [ ] La tension de polarisation ne peut pas dépasser le maximum du SiPM.
- [ ] Boucle laser la plus courte possible, plan GND continu en dessous.
- [ ] Faisceau du laser vers l'extérieur de la carte, rien dans l'axe.
- [ ] Résistance de décharge et LED témoin sur le condensateur HT.
- [ ] Trous de fixation, points de test, SMA pour l'oscilloscope.
- [ ] Sérigraphie lisible : nom, version, connecteurs, polarités, avertissement laser.
- [ ] Rotations vérifiées dans l'aperçu d'assemblage JLCPCB.
- [ ] Vue 3D sans collision.

## Ce que je peux faire pour t'aider pendant la conception

- **Relire le schéma et le PCB** directement dans les fichiers `.kicad_sch` et
  `.kicad_pcb`, et lancer l'ERC et le DRC en ligne de commande (`kicad-cli`).
- **Comparer une empreinte à la datasheet** : donne-moi la page du land pattern.
- **Vérifier une valeur** : filtre de polarisation, condensateur de stockage, largeur
  d'une piste 50 Ω pour l'empilement choisi, durée de l'impulsion laser.
- **Trouver les références LCSC** des composants passifs et des connecteurs.
- **Exporter une image du PCB** pour discuter du placement.
