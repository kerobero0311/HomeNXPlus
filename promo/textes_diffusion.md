# Textes de diffusion (à publier toi-même)

Copie-colle ces textes quand HomeNX+ aura été testé sur la console. Remplace ce qui est entre crochets.
Liens : dépôt https://github.com/kerobero0311/HomeNXPlus · site https://kerobero0311.github.io/HomeNXPlus/

---

## NOUVEAU (30/11) : l'installateur « liste de courses »

À publier **après** un test sur une vraie carte vierge. Liens :
installateur https://kerobero0311.github.io/HomeNXPlus/installateur.html ·
guide FR https://kerobero0311.github.io/HomeNXPlus/guides/demarrer.html ·
guide EN https://kerobero0311.github.io/HomeNXPlus/guides/start-en.html

### Reddit r/SwitchHacks (anglais ; règle du sous-forum : aucun lien ni question sur le piratage)
**Title:** [Release] HomeNX+ installer — tick what you want, get a ready-to-boot SD card (Hekate + Atmosphère + homebrew, official releases only)

**Post:**
Setting up a Switch SD card means visiting a dozen GitHub pages, unzipping, merging folders and hoping nothing is in the wrong place. HomeNX+ does that part for you:

1. Tick the base (Hekate, Atmosphère) and the apps you want on a web page → `selection.json`
2. Run `INSTALLER.bat`: it downloads each item from its **official GitHub release**, checks size and SHA-256, unzips and places it, and never overwrites your own settings (hekate_ipl.ini, atmosphere/config, emuMMC)
3. Run `VERIFIER.bat`: a read-only health report (FAT32, free space, Hekate entries, emuMMC, background modules, duplicate .nro, crash reports explained, wrong console clock)
4. `MAJ.bat` updates everything later

No firmware, keys, games or sigpatches — ever. A CI job checks the repo for that on every push. GPL-3.0. Windows only for now; guides in French and English.
Feedback on other setups (modchips, Lite, OLED) very welcome.

### X / Bluesky (court)
Préparer une Switch homebrew sans fouiller 10 dépôts GitHub : tu coches, HomeNX+ télécharge Hekate, Atmosphère et tes applis depuis leurs pages officielles, range tout sur la SD et te fait un bilan de santé. Libre, gratuit, sans piratage. → [lien installateur]

(EN) Set up a homebrew Switch SD card without visiting 10 GitHub repos: tick what you want, HomeNX+ downloads everything from official releases, places it and gives you a health report. Free, open source, no piracy. → [link]

### YouTube (titre + description d'une vidéo de 3 min)
**Titre :** Préparer sa carte SD Switch en 5 minutes (Hekate, Atmosphère, homebrews) — HomeNX+
**Plan de la vidéo :** 0:00 le problème (10 dépôts à fouiller) · 0:20 la liste de courses · 1:00 INSTALLER.bat en direct · 2:00 VERIFIER.bat et le tableau de bord · 2:40 le premier démarrage · 2:55 liens.
**Description :** reprendre le post Reddit en français + les 3 liens + « Aucun firmware, clé, jeu ni patch de signature n'est fourni. »

### Discord (salon #annonces)
🆕 **Installateur HomeNX+** : coche ta liste sur [lien], lance `HomeNX+.bat`, tout s'installe et se vérifie sur la carte. Bilan de santé avec explication des codes d'erreur (2347-0003, 2168-0001…). Dis-nous ce qui marche ou pas dans #aide-installation.

---

## GBAtemp (forum, en anglais) : section « Switch – Homebrew Development and Emulators »

**Titre :** HomeNX+ — a French HOME menu fork of HomeNX with Claude, a media page and an app shop

**Message :**

Hi everyone,

HomeNX+ is my fork of HomeNX (itself based on SwitchU), made for French-speaking users but usable by anyone. It keeps HomeNX's Wii U and Cards looks and adds:

- a **Style button** to switch between the Cards and Wii U looks,
- a **HomeNX+ panel**: per-game notes and completion checklists, performance "scenes" (sys-clk, Fizeau, brightness) applied when a game starts, battery warnings for AutoRCM users, a safe mode,
- **search** (Y, or just type on a USB keyboard),
- a **Media page**: SwitchWave, GMCA, NewPipe, Moonlight… and cards for Netflix, Disney+, Prime Video, Spotify and 12 other services that open on your PC and show up through Moonlight (no DRM bypass, nothing pirated),
- **Claude** (Anthropic's AI) with your own API key: questions, "what do I do here?" on your last screenshot, translation, completion checklists,
- an **app shop**: tick the apps you want on a web page, a PC script downloads each one from its official GitHub release and copies it to the SD card (never touching the HOME menu or Atmosphère's settings),
- a small **PC companion** (Wake-on-LAN, save and screenshot backup, mailbox) and Linux (L4T) scripts.

Status: [testing / stable]. It runs as a .nro first; installing it as the real HOME menu is optional.
No keys, firmware, games or game installers are included. GPL-3.0, credits to ad3333m (HomeNX) and PoloNX (SwitchU).

Download and guide: https://github.com/kerobero0311/HomeNXPlus
Feedback welcome!

---

## Reddit (r/SwitchHacks, en anglais)

**Titre :** [Release] HomeNX+ — HomeNX fork with a media page, an app shop and Claude built in

**Message :** reprendre le texte GBAtemp, en 5 lignes maximum + le lien. Mettre une capture ou le trailer.

---

## Forum français (par ex. Logic-sunrise ou Discord FR de la scène)

**Titre :** HomeNX+ : mon menu HOME en français pour Switch modifiée (Claude, Médias, boutique d'applis)

**Message :**

Salut à tous,

Je partage HomeNX+, ma version française de HomeNX (lui-même basé sur SwitchU). Ce qu'elle ajoute :
- un bouton Style pour passer de l'apparence Cartes à l'apparence Wii U ;
- un panneau HomeNX+ : notes et checklist par jeu, scènes (fréquences et luminosité), alerte batterie pour l'AutoRCM, mode sans échec ;
- la recherche (Y ou clavier USB) ;
- une page Médias : SwitchWave, GMCA, NewPipe, Moonlight, et Netflix, Disney+, Prime Video… ouverts sur le PC et affichés par Moonlight ;
- Claude intégré (avec ta propre clé) ;
- une boutique d'applis : tu coches, un script télécharge tout depuis GitHub et range sur la carte.

Aucune clé, aucun firmware, aucun jeu fourni. Licence GPL-3.0.
Guide, trailer et téléchargement : https://kerobero0311.github.io/HomeNXPlus/

---

## Serveur Discord « HomeNX+ » (à créer toi-même)

**Description :** Entraide pour HomeNX+, le menu HOME en français pour Switch modifiée. Pas de piratage : aucune demande de jeux, de clés ni de firmware.

**Salons :**
- #bienvenue : règles et liens (dépôt, site, guide PDF)
- #annonces : nouvelles versions
- #aide-installation : installer HomeNX+ et la boutique
- #bugs : un message par problème, avec la version et ce qui s'est passé
- #idées : propositions de fonctions
- #captures : vos menus et vos thèmes

**Règles (à épingler) :**
1. Pas de piratage : aucune demande ni lien vers des jeux, des clés, des firmwares ou des installeurs de jeux.
2. Respect et entraide.
3. Pour un bug : version de HomeNX+, firmware, ce que tu as fait, ce qui s'est passé (et `config/homenxplus/cards/start.log` si l'appli ne démarre pas).
