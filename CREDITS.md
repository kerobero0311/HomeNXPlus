# Crédits — HomeNX+

HomeNX+ est une version modifiée de **HomeNX**, elle-même tirée de **SwitchU**.
Licence : **GNU GPL v3.0** (voir `LICENSE`), comme les projets d'origine.

| Projet | Auteur | Licence | Ce qui vient de lui |
|---|---|---|---|
| [HomeNX](https://github.com/ad3333m/homenx) (HomeNX, CardsNX, NXToggle, HomeNX Loader) | ad3333m (Adam) et contributeurs | GPL-3.0 | base du code (fork au build 213) |
| [SwitchU](https://github.com/PoloNX/SwitchU) | PoloNX | GPL-3.0 | projet d'origine de HomeNX : daemon qlaunch, menu, nxui |
| [switch-repo](https://github.com/PoloNX/switch-repo) | PoloNX | — | modèle de paquet `switch-pkg` (copie locale modifiée dans `packages/s/switch-pkg`) |
| [SwitchU, fork de tomvita](https://github.com/tomvita/SwitchU) | tomvita | GPL-3.0 | correctifs de stabilité à reprendre en phase 1 |
| [libtesla](https://github.com/WerWolv/libtesla) (via HomeNX) | WerWolv | GPL-2.0 ou ultérieure | cadre de l'overlay HomeNXPlus.ovl |
| [nlohmann/json](https://github.com/nlohmann/json) | Niels Lohmann | MIT | JSON (copie dans lib/nlohmann pour l'overlay) |

Les composants tiers déjà embarqués par HomeNX (SDL2, FreeType, eSpeak NG, Atmosphere-libs, polices, sons…) restent sous leurs licences : voir `THIRD_PARTY_NOTICES.md`.

Inspiration seulement, sans code repris : uLaunch (XorTroll, GPL-2.0), sLaunch (etonedemid), ChatNX (Jonathan8520), Pocket DeepChat (zerob13).

## Les outils de l'installateur

Téléchargés depuis la page officielle de chaque auteur, jamais copiés dans ce dépôt. Merci à eux.

<!-- applis:debut -->
| Outil | Auteur | Code source | Licence |
|---|---|---|---|
| Atmosphère | SciresM, TuxSH, hexkyz, fincs et l'équipe Atmosphère-NX | [github.com/Atmosphere-NX/Atmosphere](https://github.com/Atmosphere-NX/Atmosphere) | |
| Hekate et Nyx | CTCaer | [github.com/CTCaer/hekate](https://github.com/CTCaer/hekate) | |
| hbmenu, libnx | switchbrew | [github.com/switchbrew](https://github.com/switchbrew) | |
| devkitPro | WinterMute et l'équipe devkitPro | [github.com/devkitPro](https://github.com/devkitPro) | |
| libtesla | WerWolv | [github.com/WerWolv/libtesla](https://github.com/WerWolv/libtesla) | |
| SwitchU | PoloNX | [github.com/PoloNX/SwitchU](https://github.com/PoloNX/SwitchU) | |
| HomeNX / CardsNX | ad3333m | [github.com/ad3333m/homenx](https://github.com/ad3333m/homenx) | |
| Guide NH Switch | la communauté Nintendo Homebrew | [nh-server.github.io/switch-guide/](https://nh-server.github.io/switch-guide/) | |
| AIO Switch Updater | [HamletDuFromage](https://github.com/HamletDuFromage) | [HamletDuFromage/aio-switch-updater](https://github.com/HamletDuFromage/aio-switch-updater) | GPL-3.0 |
| EdiZon Overlay | [proferabg (d'après le travail de WerWolv)](https://github.com/proferabg) | [proferabg/EdiZon-Overlay](https://github.com/proferabg/EdiZon-Overlay) | voir le dépôt |
| Fizeau | [averne](https://github.com/averne) | [averne/Fizeau](https://github.com/averne/Fizeau) | GPL-2.0 |
| FPSLocker | [masagrator](https://github.com/masagrator) | [masagrator/FPSLocker](https://github.com/masagrator/FPSLocker) | GPL-2.0 |
| GMCA | [thcolin](https://github.com/thcolin) | [thcolin/pleNx](https://github.com/thcolin/pleNx) | Apache-2.0 |
| Homebrew App Store | [fortheusers](https://github.com/fortheusers) | [fortheusers/hb-appstore](https://github.com/fortheusers/hb-appstore) | GPL-3.0 |
| JKSV | [J-D-K](https://github.com/J-D-K) | [J-D-K/JKSV](https://github.com/J-D-K/JKSV) | GPL-3.0 |
| ldn_mitm | [spacemeowx2](https://github.com/spacemeowx2) | [spacemeowx2/ldn_mitm](https://github.com/spacemeowx2/ldn_mitm) | GPL-2.0 |
| MissionControl | [ndeadly](https://github.com/ndeadly) | [ndeadly/MissionControl](https://github.com/ndeadly/MissionControl) | GPL-2.0 |
| NX Activity Log | [zdm65477730 (d'après tallbl0nde)](https://github.com/zdm65477730) | [zdm65477730/NX-Activity-Log](https://github.com/zdm65477730/NX-Activity-Log) | MIT |
| NXMilk | [proconsule](https://github.com/proconsule) | [proconsule/NXMilk](https://github.com/proconsule/NXMilk) | GPL-3.0 |
| NXMP | [proconsule](https://github.com/proconsule) | [proconsule/nxmp](https://github.com/proconsule/nxmp) | GPL-3.0 |
| nx-ovlloader (base des overlays) | [WerWolv](https://github.com/WerWolv) | [WerWolv/nx-ovlloader](https://github.com/WerWolv/nx-ovlloader) | ISC |
| NX-Shell | [joel16](https://github.com/joel16) | [joel16/NX-Shell](https://github.com/joel16/NX-Shell) | GPL-2.0 |
| NXThemes Installer | [exelix11](https://github.com/exelix11) | [exelix11/SwitchThemeInjector](https://github.com/exelix11/SwitchThemeInjector) | GPL-2.0 |
| QuickNTP | [nedex](https://github.com/nedex) | [nedex/QuickNTP](https://github.com/nedex/QuickNTP) | GPL-2.0 |
| ReverseNX-RT | [masagrator](https://github.com/masagrator) | [masagrator/ReverseNX-RT](https://github.com/masagrator/ReverseNX-RT) | MIT |
| SimpleModManager | [nadrino](https://github.com/nadrino) | [nadrino/SimpleModManager](https://github.com/nadrino/SimpleModManager) | GPL-3.0 |
| sphaira | [ITotalJustice (maintenu par NaGaa95)](https://github.com/ITotalJustice) | [NaGaa95/sphaira](https://github.com/NaGaa95/sphaira) | GPL-3.0 |
| Status Monitor | [masagrator](https://github.com/masagrator) | [masagrator/Status-Monitor-Overlay](https://github.com/masagrator/Status-Monitor-Overlay) | GPL-2.0 |
| Switch-NewPipe | [mirusu400](https://github.com/mirusu400) | [mirusu400/Switch-NewPipe](https://github.com/mirusu400/Switch-NewPipe) | GPL-3.0 |
| SwitchWave | [averne](https://github.com/averne) | [averne/SwitchWave](https://github.com/averne/SwitchWave) | GPL-3.0 |
| sys-clk | [retronx-team](https://github.com/retronx-team) | [retronx-team/sys-clk](https://github.com/retronx-team/sys-clk) | libre |
| sys-con | [cathery](https://github.com/cathery) | [cathery/sys-con](https://github.com/cathery/sys-con) | GPL-3.0 |
| Sysmodules (overlay) | [WerWolv](https://github.com/WerWolv) | [WerWolv/ovl-sysmodules](https://github.com/WerWolv/ovl-sysmodules) | GPL-2.0 |
| sys-tune | [HookedBehemoth](https://github.com/HookedBehemoth) | [HookedBehemoth/sys-tune](https://github.com/HookedBehemoth/sys-tune) | GPL-2.0 |
| TegraExplorer | [suchmememanyskill](https://github.com/suchmememanyskill) | [suchmememanyskill/TegraExplorer](https://github.com/suchmememanyskill/TegraExplorer) | GPL-2.0 |
| TsVitch | [giovannimirulla](https://github.com/giovannimirulla) | [giovannimirulla/TsVitch](https://github.com/giovannimirulla/TsVitch) | GPL-3.0 |
| Ultrahand | [ppkantorski](https://github.com/ppkantorski) | [ppkantorski/Ultrahand-Overlay](https://github.com/ppkantorski/Ultrahand-Overlay) | GPL-2.0 |
| wiliwili | [xfangfang](https://github.com/xfangfang) | [xfangfang/wiliwili](https://github.com/xfangfang/wiliwili) | GPL-3.0 |
<!-- applis:fin -->
