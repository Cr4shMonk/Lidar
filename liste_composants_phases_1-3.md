# LiDAR à temps de vol — liste de composants, phases 1 à 3

Prix indicatifs relevés en décembre 2026 sur des agrégateurs (Octopart, Findchips, LCSC). Ils ne sont pas garantis : vérifier le stock et le prix au moment de commander.

## Changements par rapport aux premières listes
- **LMH7220 remplacé par le TLV3501** : la sortie du LMH7220 est en LVDS, donc incompatible avec l'entrée CMOS du TDC7200, et la puce est signalée obsolète.
- **SPL PL90 remplacée par la SPL S1L90H_3** : la PL90 est obsolète. La S1L90H_3 est conçue pour des impulsions de 1 à 50 ns et existe en boîtier CMS (moins d'inductance parasite que des pattes radiales).

## Commande 1 — Mouser ou DigiKey

| Composant | Référence fabricant | Qté | Prix unitaire ≈ | Phase |
|---|---|---|---|---|
| Convertisseur temps-numérique (TDC) | TI **TDC7200PW** (TSSOP-14) | 2 | 2 à 3 € | 1 |
| Comparateur rapide, sortie CMOS push-pull | TI **TLV3501AIDBVT** (SOT-23-6) | 3 | 3 € | 2 |
| SiPM 3 mm, avec sortie rapide | onsemi **MICROFC-30035-SMT-TR1** | 2 | 35 à 45 € | 2 |
| Diode laser pulsée 905 nm (65 W crête à 20 A) | ams OSRAM **SPL S1L90H_3** | 2 | 15 € | 3 |
| Transistor GaN 100 V, impulsions jusqu'à 75 A | EPC **EPC2016C** | 3 | 3,5 € | 3 |
| Driver de grille rapide (WCSP) | TI **LMG1020YFFR** | 3 | 3 € | 3 |

Sous-total : environ 140 à 170 €, livraison gratuite.

**Option plus confortable pour la phase 2 :** la carte d'évaluation onsemi **MICROFC-SMA-30035-GEVB** (environ 230 €). Le SiPM est déjà monté, avec des sorties SMA. On la branche directement à l'oscilloscope, sans PCB à concevoir.

## Commande 2 — Kubii, Gotronic ou AliExpress

| Composant | Qté | Prix ≈ | Phase |
|---|---|---|---|
| Raspberry Pi Pico H ou Pico 2 H + câble micro-USB avec données | 1 | 10 € | 1 |
| Adaptateurs TSSOP-14 vers DIP | 3 | 3 € | 1 |
| Adaptateurs SOT-23-6 vers DIP | 4 | 3 € | 2 |
| Assortiment de condensateurs céramique (100 nF, 1 µF, 10 µF) | 1 | 5 € | 1 à 3 |
| Assortiment de résistances (avec 50 Ω et 1 kΩ) | 1 | 3 € | 1 à 3 |
| Breadboard + fils Dupont | 1 | 5 € | 1 |
| Flux en seringue + tresse à dessouder | 1 | 8 € | 1 |
| Potentiomètre 10 kΩ, multitours de préférence (réglage du seuil du comparateur) | 2 | 2 € | 2 |
| Module élévateur de tension **XL6009** (réglable jusqu'à 35 V environ) : polarisation du SiPM (~27 à 29 V) et alimentation du laser | 3 | 2 € | 2 à 3 |
| Câbles SMA vers BNC (pour l'oscilloscope) | 2 | 5 € | 2 à 3 |

Sous-total : environ 50 à 60 €.

## Commande 3 — PCB chez JLCPCB (à concevoir avant de commander)
Le SiPM (pastilles sous le boîtier) et le LMG1020 (boîtier de 0,8 × 1,2 mm) ne se soudent pas à la main. Il faut donc deux petites cartes, assemblées par JLCPCB :
- **une carte de réception** : SiPM, filtre de polarisation, TLV3501 ;
- **une carte d'émission** : LMG1020, EPC2016C, condensateurs de stockage, diode laser.

JLCPCB a le LMG1020YFFR dans sa bibliothèque (référence LCSC C506817). Pour les composants absents de leur catalogue, on les fait acheter par JLCPCB (*global sourcing*) ou on leur envoie ceux de la commande 1.

Prix : environ 30 à 60 €, port compris.

## Commande 4 — Sécurité (avant la phase 3)
- **Lunettes laser certifiées EN 207, couvrant 905 nm**, chez un fournisseur sérieux (Thorlabs, Laservision, Uvex). Prix : 100 à 250 €.
- Pas d'AliExpress pour ce poste.
- La SPL S1L90H_3 monte à 65 W crête : commencer à faible courant et faible fréquence de répétition.

## Total estimé, phases 1 à 3
| Commande | Montant |
|---|---|
| Mouser ou DigiKey | 140 à 170 € |
| AliExpress, Kubii, Gotronic | 50 à 60 € |
| JLCPCB | 30 à 60 € |
| Lunettes | 100 à 250 € |
| **Total** | **environ 320 à 540 €** |

Avec la carte d'évaluation SiPM à la place du SiPM nu : ajouter environ 150 €.
