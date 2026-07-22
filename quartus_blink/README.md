# Blink LED — Projet Quartus pour Altera/Intel Cyclone IV E

Projet Quartus complet, prêt à compiler, qui fait clignoter les LED d'une
carte FPGA Cyclone IV E à ~1 Hz. Sert de test de base pour valider la carte
et la chaîne de flash.

## ⚠️ Le `.pof` n'est pas dans ce dépôt — et pourquoi

Un `.pof` (Programmer Object File) est un **binaire généré par Quartus** à
partir du design compilé (synthèse → placement/routage → assemblage). Il ne
peut pas être écrit à la main ni produit sans la chaîne Quartus Prime. Ce
dépôt contient **tout le projet source** ; il te suffit de lancer la compil
pour obtenir `output_files/blink.pof`.

## Fichiers

| Fichier      | Rôle                                                        |
|--------------|-------------------------------------------------------------|
| `blink.v`    | Design Verilog (diviseur d'horloge + clignotant)            |
| `blink.qpf`  | Quartus Project File                                         |
| `blink.qsf`  | Réglages projet : **composant + affectation des broches**   |
| `blink.sdc`  | Contraintes de timing (horloge 50 MHz)                      |
| `build.sh`   | Compile et génère `.sof` puis `.pof` en une commande        |

## Avant de compiler : 3 réglages à vérifier

Tout est commenté dans les fichiers. Le minimum vital :

1. **Le composant exact** — dans `blink.qsf`, ligne `set_global_assignment -name DEVICE`.
   Défaut : `EP4CE6E22C8N`. Mets ta référence (imprimée sur la puce).
2. **Les broches** — dans `blink.qsf`, section *PIN ASSIGNMENTS*. Les valeurs
   par défaut visent une carte type **RZ-EasyFPGA A2.2**. **Vérifie-les
   contre le schéma de ta carte** (horloge, LED, bouton reset). Mauvaise
   broche = pas de clignotement (mais rien n'est endommagé, les broches
   inutilisées sont en tri-state).
3. **La flash EPCS** — dans `build.sh`, variable `EPCS_DEVICE` (ex. `EPCS16`).
   C'est la mémoire série soudée à côté du FPGA qui stocke le `.pof`.

Pas de bouton reset sur ta carte ? Laisse `rst_n` tel quel, ou câble-le sur
un poussoir. Tu peux aussi le neutraliser en forçant `rst_n` à 1 dans le
top-level.

## Compiler et générer le `.pof`

### Option A — script (Linux/macOS/WSL)
```bash
cd quartus_blink
./build.sh
```

### Option B — commandes manuelles
```bash
# 1) Compilation complète -> produit output_files/blink.sof
quartus_sh --flow compile blink

# 2) Conversion SOF -> POF pour la flash série EPCS
quartus_cpf -c -d EPCS16 output_files/blink.sof output_files/blink.pof
```

### Option C — interface graphique Quartus
Ouvre `blink.qpf`, `Processing ▸ Start Compilation`, puis
`File ▸ Convert Programming Files…` (cible *.pof*, config device *EPCSxx*).

## Flasher la carte

Avec un blaster (USB-Blaster / clone) branché en JTAG :

```bash
# Écriture PERMANENTE dans la flash EPCS (survit à la coupure secteur)
quartus_pgm -m jtag -o "pvi;output_files/blink.pof"

# — ou — test rapide VOLATIL en RAM (perdu à l'extinction), via le .sof
quartus_pgm -m jtag -o "p;output_files/blink.sof"
```

Ou dans l'interface : outil **Programmer**, mode JTAG, ajoute le `.pof`,
coche *Program/Configure*, `Start`.

## Ce qui a été supposé (dis-moi si ça change)

- Oscillateur **50 MHz** (paramètre `CLK_HZ` dans `blink.v` + période `.sdc`).
- **4 LED** actives au niveau bas (`LED_ACTIVE_LOW = 1`), cas le plus courant
  sur ces cartes. Inverse le paramètre si tes LED sont actives au niveau haut.
- Composant **EP4CE6E22C8N** et brochage **RZ-EasyFPGA A2.2** par défaut.

Donne-moi la référence exacte de ta carte (ou son schéma / brochage) et
j'ajuste le `.qsf` pour qu'il compile juste du premier coup chez toi.
