# HomeNX+

**Prépare ta Switch homebrew de zéro, sans fouiller dix dépôts.** Tu coches ce que tu veux comme une
liste de courses ; un script télécharge chaque logiciel depuis sa page officielle, le range sur la carte SD,
vérifie chaque copie et te donne un bilan de santé. Site : **https://kerobero0311.github.io/HomeNXPlus/**

## Démarrer en 5 étapes
1. Télécharge ce dépôt (bouton vert **Code > Download ZIP**) et décompresse-le.
2. Ouvre `docs/installateur.html` (ou [en ligne](https://kerobero0311.github.io/HomeNXPlus/installateur.html)),
   coche la base et tes applis, clique **Télécharger selection.json**.
3. Branche la carte SD (FAT32), double-clique **`INSTALLER.bat`**.
4. Double-clique **`VERIFIER.bat`**, puis ouvre `docs/tableau_de_bord.html` et charge le rapport.
5. Suis le guide [Démarrer de zéro](https://kerobero0311.github.io/HomeNXPlus/guides/demarrer.html) :
   compatibilité, sauvegarde NAND, emuMMC, premier démarrage, heure, dépannage.

| Script | Ce qu'il fait |
|---|---|
| **`HomeNX+.bat`** | Le menu unique : choisir, installer, vérifier, mettre à jour, ranger les rapports de plantage, ouvrir les guides. |
| `INSTALLER.bat` | Hekate + Atmosphère officiels, protection réseau de l'emuMMC, applis cochées (releases GitHub officielles, taille et SHA-256 vérifiées). Ne formate jamais, n'écrase jamais tes réglages (`hekate_ipl.ini`, `atmosphere/config`, emuMMC), ne touche jamais au menu HOME. |
| `VERIFIER.bat` | Bilan en lecture seule : format, espace, Hekate, Atmosphère, emuMMC, menu HOME, modules, doublons, plantages expliqués, horloge fausse. |
| `MAJ.bat` | Relit ce qui a été installé (`config/homenxplus/selection.json`) et met tout à jour. |

**Tout marche sur la Switch.** Le PC sert seulement à préparer la carte la première fois. Chaque appli
proposée fonctionne ensuite directement sur la console (carte SD, clé USB ou Internet), sans programme sur le PC.
Sauvegardes, fichiers, mises à jour, heure, sauvegarde NAND et dépannage se font aussi sur la Switch.

**Chaque appli a sa fiche** (à quoi elle sert, comment la lancer, ce qu'il faut, auteur, code source, fichiers
officiels, licence) sur [l'installateur](https://kerobero0311.github.io/HomeNXPlus/installateur.html).
Merci à tous les auteurs : [crédits et remerciements](https://kerobero0311.github.io/HomeNXPlus/credits.html)
et `CREDITS.md`.

**Jamais fourni ni téléchargé :** firmware, clés, jeux, ROM, patchs de signature, installeurs de jeux.
Contrôle automatique avant chaque publication : `installateur/controle_contenu.ps1`.

**In English:** HomeNX+ lets anyone set up a homebrew Switch from scratch: tick what you want on
`docs/installateur.html`, run `INSTALLER.bat` (downloads Hekate, Atmosphère and homebrew apps from their
official GitHub releases, unpacks, places and verifies them), then `VERIFIER.bat` for a health report.
Every app runs on the Switch itself, no PC needed after setup. Guides in French and
[English](https://kerobero0311.github.io/HomeNXPlus/guides/start-en.html); all authors are credited on the
[credits page](https://kerobero0311.github.io/HomeNXPlus/credits.html). Never includes or downloads firmware, keys, games or signature patches.

---

## Le menu HOME HomeNX+

Menu HOME personnel pour Nintendo Switch moddée (Atmosphère), en français, avec Claude intégré.
Version modifiée de [HomeNX](https://github.com/ad3333m/homenx) (ad3333m), elle-même tirée de
[SwitchU](https://github.com/PoloNX/SwitchU) (PoloNX). Licence **GPL-3.0**. Crédits : `CREDITS.md`.
Le README d'origine est conservé dans `README_HomeNX.md`.

> État : **en développement** (version 0.9.3). HomeNX+ se teste en **application** (`.nro`) ;
> l'installation comme vrai menu HOME remplace HomeNX (sauvegarde et plan de secours d'abord).

**In English (short):** HomeNX+ is a French fork of HomeNX for modded Switch consoles (Atmosphère).
It adds a HomeNX+ panel to the CardsNX look (and a Style button to switch between the CardsNX and
Wii U looks), per-game notes and completion checklists, performance "scenes" (sys-clk, Fizeau,
brightness), a safe mode, a Claude client (`ClaudeNX.nro`, Anthropic API, your own key), a Tesla
overlay, a small PC companion (`pc_agent`, LAN only: Wake-on-LAN, mailbox, save/screenshot backup,
opening Netflix / Disney+ / Prime Video / Spotify on the PC to watch them through Moonlight), and Linux
(L4T) helper scripts. Builds natively on Windows (devkitPro + xmake). GPL-3.0, see `CREDITS.md`.
No keys, firmware, game files or signature patches are included or downloaded.

## Ce qu'il y a sur la carte SD

| Chemin | Rôle |
|---|---|
| `switch/HomeNXPlus/HomeNXPlus.nro` | HomeNX+ en application de test (à ouvrir depuis le menu homebrew) |
| `switch/ClaudeNX/ClaudeNX.nro` | Claude en application autonome |
| `config/homenxplus/` | réglages : `config.ini`, `api_key.txt` (ta clé, jamais affichée), `cacert.pem` ; `menu/` = réglages du menu HomeNX+ |
| `homenxplus/` | données : notes, checklists, journaux… |
| `switchroot/outils/homenxplus/` | scripts Linux (secours…) |

## Utiliser la version de test
1. Ouvre le menu homebrew (album, ou bouton Homebrew de HomeNX).
2. Lance **HomeNX+**. Pour en sortir : bouton HOME.

## ClaudeNX (Claude sur la Switch)
1. Crée une clé API sur console.anthropic.com, avec une limite de dépenses (facturée à part de Claude Pro).
2. Mets-la, seule, dans `config/homenxplus/api_key.txt` sur la carte.
3. Lance **ClaudeNX** : **A** pour poser une question, **X** pour changer de modèle (Haiku ↔ Opus), **Y** pour une nouvelle conversation, **B** pour arrêter une réponse, **+** pour quitter.
4. Les réglages (modèle, plafond mensuel en €…) sont dans `config/homenxplus/config.ini`.

## Installer depuis le PC (carte dans le lecteur)
```powershell
.\outils\installer_sur_sd.ps1
```

## Mettre à jour (depuis le PC)
```powershell
.\build.ps1 -Variant homebrew              # compile
.\test.ps1                                 # tests automatiques
.\deploy.ps1 -Ip <IP de la Switch>         # envoi FTP (activer sys-ftpd avant, le couper après)
```
Sans FTP : carte dans le lecteur de l'Ally, ou mode UMS (Ultrahand > Changer de système > Carte SD sur le PC).

## Secours (si un menu HOME perso empêche la console de démarrer)
- **Depuis le PC** (carte dans le lecteur ou en UMS) : `.\secours_menu_home.ps1`
- **Depuis Kubuntu** : `bash /media/$USER/SWITCH\ SD/switchroot/outils/homenxplus/secours_menu_home.sh`

Les deux renomment `atmosphere/contents/0100000000001000/exefs.nsp` en `exefs.nsp.disabled` : la console
redémarre avec le menu Nintendo. Ajouter `-Action reactiver` (PC) ou `reactiver` (Linux) pour revenir.

## Désinstaller complètement
Supprimer `switch/HomeNXPlus/`, `switch/.overlays/HomeNXPlus.ovl`, `homenxplus/` et `config/homenxplus/`.
Le HomeNX installé n'est pas concerné.

## Compiler (Windows)
Prérequis : devkitPro dans MSYS2 (`C:\devkitPro\msys64\opt\devkitpro`) avec devkitA64, libnx et les portlibs,
xmake (portable, `%USERPROFILE%\xmake`), MinGW de MSYS2 (`ucrt64`), Python 3. `outils/env.ps1` règle tout
pour la session, et `build.ps1` le charge automatiquement.
```powershell
.\build.ps1 -Variant homebrew      # .nro de test   -> build\homebrew\cross\aarch64\release\
.\build.ps1 -NoInstall             # menu HOME + daemon, sans installation
```
Suivi du projet : `PLAN.md`, `DECISIONS.md`, `TESTS_CONSOLE.md`, `VEILLE.md`.
