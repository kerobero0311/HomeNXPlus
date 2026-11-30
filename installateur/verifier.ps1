# HomeNX+ — bilan de santé d'une carte SD de Switch (lecture seule)
#   VERIFIER.bat            ou   .\installateur\verifier.ps1 [-Lecteur E] [-Cible dossier]
# Écrit rapports\verif_<date>.json, à ouvrir dans docs/tableau_de_bord.html.
[CmdletBinding()]
param([string]$Lecteur = '', [string]$Cible = '', [switch]$Silencieux, [switch]$ArchiverPlantages)
$ErrorActionPreference = 'Continue'
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$Racine = Split-Path -Parent $PSScriptRoot

if ($Cible) { $sd = (Resolve-Path $Cible).Path.TrimEnd('\') }
else {
    if (-not $Lecteur) {
        $v = Get-Volume | Where-Object { $_.DriveType -eq 'Removable' -and $_.DriveLetter -and (Test-Path "$($_.DriveLetter):\atmosphere") } | Select-Object -First 1
        if (-not $v) { Write-Host 'Aucune carte de Switch trouvée (dossier atmosphere absent).' -ForegroundColor Red; exit 1 }
        $Lecteur = $v.DriveLetter
    }
    $sd = "$("$Lecteur".TrimEnd(':','\')):"
}
$points = New-Object System.Collections.Generic.List[object]
function Point([string]$etat, [string]$sujet, [string]$detail, [string]$conseil = '') {
    $points.Add([pscustomobject]@{ etat = $etat; sujet = $sujet; detail = $detail; conseil = $conseil })
    if (-not $Silencieux) {
        $c = @{ OK = 'Green'; INFO = 'Gray'; ATTENTION = 'Yellow'; PROBLEME = 'Red' }[$etat]
        Write-Host ("{0,-9} {1} : {2}" -f $etat, $sujet, $detail) -ForegroundColor $c
        if ($conseil -and $etat -ne 'OK') { Write-Host "          -> $conseil" -ForegroundColor DarkGray }
    }
}
function Existe($rel) { Test-Path (Join-Path $sd $rel) }

# --- carte
if (-not $Cible) {
    $vol = Get-Volume -DriveLetter $sd.TrimEnd(':')
    $libre = $vol.SizeRemaining / 1GB; $taille = $vol.Size / 1GB
    if ($vol.FileSystem -eq 'FAT32') { Point OK 'Format' 'FAT32' } else { Point ATTENTION 'Format' $vol.FileSystem 'FAT32 recommandé (exFAT : risque de corruption).' }
    $pc = [math]::Round(100 * $libre / [math]::Max($taille, 1))
    if ($pc -lt 5) { Point PROBLEME 'Espace libre' ("{0:N1} Go ({1} %)" -f $libre, $pc) 'Moins de 5 % : lenteurs et échecs de mise à jour. Déplace mods, ROM ou dossiers de test vers le PC.' }
    elseif ($pc -lt 10) { Point ATTENTION 'Espace libre' ("{0:N1} Go ({1} %)" -f $libre, $pc) 'Garde au moins 10 % de libre.' }
    else { Point OK 'Espace libre' ("{0:N1} Go ({1} %)" -f $libre, $pc) }
}

# --- Atmosphère
foreach ($f in 'atmosphere\package3', 'atmosphere\stratosphere.romfs', 'hbmenu.nro') {
    if (Existe $f) { Point OK 'Atmosphère' $f } else { Point PROBLEME 'Atmosphère' "$f manquant" 'Réinstalle la base Atmosphère (INSTALLER.bat, case Atmosphère).' }
}
$autresPk = @(Get-ChildItem "$sd\atmosphere" -Filter 'package3*' -File -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne 'package3' })
foreach ($p in $autresPk) { Point ATTENTION 'Atmosphère' "variante non officielle : $($p.Name)" 'Démarre avec atmosphere/package3 (officiel) pour savoir si les plantages viennent de la variante.' }

# --- Hekate
$ini = Join-Path $sd 'bootloader\hekate_ipl.ini'
if (-not (Test-Path $ini)) { Point PROBLEME 'Hekate' 'bootloader\hekate_ipl.ini manquant' 'Réinstalle la base Hekate.' }
else {
    Point OK 'Hekate' 'hekate_ipl.ini présent'
    $section = ''
    foreach ($l in Get-Content $ini) {
        if ($l -match '^\[(.+)\]$') { $section = $Matches[1] }
        elseif ($l -match '^fss0=(.+)$') {
            $cible = $Matches[1].Trim()
            if (-not (Existe $cible)) { Point PROBLEME 'Hekate' "[$section] démarre $cible, introuvable" 'Corrige la ligne fss0 dans hekate_ipl.ini.' }
            elseif ($cible -ne 'atmosphere/package3') { Point ATTENTION 'Hekate' "[$section] démarre $cible (pas l'officiel)" 'Ajoute ou utilise une entrée avec fss0=atmosphere/package3.' }
            else { Point OK 'Hekate' "[$section] -> $cible" }
        }
    }
}
if (Existe 'payload.bin') { Point OK 'Hekate' 'payload.bin à la racine (puce / modchip)' } else { Point INFO 'Hekate' 'pas de payload.bin à la racine' 'Utile seulement avec une puce (modchip).' }

# --- emuMMC
$emu = Join-Path $sd 'emuMMC\emummc.ini'
if (Test-Path $emu) {
    $t = Get-Content $emu -Raw
    if ($t -match 'enabled=1') { Point OK 'emuMMC' 'activé' } else { Point ATTENTION 'emuMMC' 'présent mais désactivé' 'Tu joues alors sur la sysMMC : risque de ban en ligne.' }
    if ($t -match 'path=(.+)') { $pth = $Matches[1].Trim(); if (-not (Existe $pth)) { Point PROBLEME 'emuMMC' "dossier $pth introuvable" 'Recrée ou corrige l''emuMMC dans Hekate > emuMMC.' } }
} else { Point INFO 'emuMMC' 'aucune emuMMC' 'Recommandé : Hekate > emuMMC > Create emuMMC (partition SD).' }
if (Existe 'atmosphere\hosts\emummc.txt') { Point OK 'Réseau' 'serveurs Nintendo bloqués dans l''emuMMC' } else { Point INFO 'Réseau' 'pas de blocage DNS pour l''emuMMC' }

# --- menu HOME remplacé
$q = 'atmosphere\contents\0100000000001000'
if (Existe "$q\exefs.nsp") { Point INFO 'Menu HOME' 'menu HOME remplacé (exefs.nsp actif)' 'En cas d''écran noir : renomme exefs.nsp en exefs.nsp.disabled depuis le PC.' }
elseif (Existe "$q\exefs.nsp.disabled") { Point ATTENTION 'Menu HOME' 'menu HOME perso désactivé (exefs.nsp.disabled)' 'Le menu officiel est utilisé. Pour réactiver le menu perso : renomme en exefs.nsp.' }
else { Point OK 'Menu HOME' 'menu officiel' }

# --- modules en arrière-plan
$noms = @{ '0000000000534C56' = 'SaltyNX'; '00FF0000636C6BFF' = 'sys-clk'; '0100000000000F12' = 'Fizeau'; '010000000000BD00' = 'MissionControl'; '420000000000000B' = 'sys-patch'; '420000000007E51A' = 'nx-ovlloader'; '0100000000000352' = 'emuiibo'; '690000000000000D' = 'sys-con'; '4200000000000010' = 'ldn_mitm'; '00FF747765616B05' = 'sys-tune' }
$boot = @(Get-ChildItem "$sd\atmosphere\contents" -Directory -ErrorAction SilentlyContinue | Where-Object { Test-Path "$($_.FullName)\flags\boot2.flag" } | ForEach-Object { $n = $noms[$_.Name.ToUpper()]; if ($n) { $n } else { $_.Name } })
Point INFO 'Modules au démarrage' ("{0} : {1}" -f $boot.Count, ($boot -join ', ')) 'Si des jeux plantent : coupe-les un par un dans Ultrahand > Sysmodules (SaltyNX en premier).'
if ($boot.Count -gt 7) { Point ATTENTION 'Modules au démarrage' 'beaucoup de modules actifs' 'Chaque module prend de la mémoire : garde ceux que tu utilises vraiment.' }

# --- applis homebrew
$nros = @(Get-ChildItem "$sd\switch" -Recurse -Filter '*.nro' -File -ErrorAction SilentlyContinue)
Point OK 'Homebrews' "$($nros.Count) applis .nro"
$doublons = $nros | Group-Object { $_.Name.ToLower() } | Where-Object Count -gt 1
# applis qui ne marchent qu'avec un programme sur le PC : la carte doit rester autonome
$avecPC = @{ 'Moonlight' = 'jeux du PC avec Sunshine'; 'Moonlight-Switch' = 'jeux du PC avec Sunshine'; 'switch-frame-tap' = 'écran envoyé au PC'; 'SwitchPresence' = 'programme Discord sur le PC'; 'Switchfin' = 'serveur Jellyfin' }
foreach ($n in $avecPC.Keys) { if (Test-Path (Join-Path $sd "switch\$n")) { Point ATTENTION 'Applis autonomes' "switch\$n : a besoin d'un PC ($($avecPC[$n]))" 'Elle ne marche pas avec la Switch seule. Garde-la seulement si tu as ce PC ; sinon déplace le dossier hors de la carte.' } }
foreach ($d in $doublons) { Point ATTENTION 'Homebrews' ("{0} en {1} exemplaires : {2}" -f $d.Name, $d.Count, (($d.Group | ForEach-Object { $_.FullName.Substring($sd.Length + 1) }) -join ' | ')) 'Garde un seul exemplaire (le plus récent) pour éviter les forwarders qui pointent vers le mauvais.' }
$tmps = @(Get-ChildItem $sd -Recurse -Filter '*.tmp' -File -ErrorAction SilentlyContinue | Where-Object { $_.FullName -notmatch '\\(emuMMC|Nintendo)\\' })
if ($tmps) { Point ATTENTION 'Copies' "$($tmps.Count) fichier(s) .tmp (copie interrompue)" 'Relance l''installation.' }

# --- plantages
$cr = @(Get-ChildItem "$sd\atmosphere\crash_reports" -Filter '*.log' -File -ErrorAction SilentlyContinue | Sort-Object Name -Descending)
$futur = $false
$resume = foreach ($f in ($cr | Select-Object -First 10)) {
    $h = Get-Content $f.FullName -TotalCount 12
    $res = ($h | Select-String 'Result:\s+(\S+)\s+\((\S+)\)').Matches | Select-Object -First 1
    $pn = ($h | Select-String 'Process Name:\s+(\S+)').Matches | Select-Object -First 1
    if ($f.LastWriteTime -gt (Get-Date).AddDays(2)) { $futur = $true }
    $code = if ($res) { $res.Groups[2].Value } else { '?' }
    $proc = if ($pn) { $pn.Groups[1].Value } else { '?' }
    $sens = switch -Regex ("$proc $code") {
        'Forwarder 2347-0003' { 'forwarder : fichier .nro introuvable ou forwarder trop ancien -> recrée-le avec sphaira'; break }
        'hbloader 2168-000[12]' { 'un homebrew lancé en mode appli a planté -> mets-le à jour ; teste sans SaltyNX'; break }
        '2168-0002' { 'erreur mémoire (Data Abort) -> mod ou module incompatible'; break }
        default { '' }
    }
    [pscustomobject]@{ fichier = $f.Name; date = $f.LastWriteTime.ToString('yyyy-MM-dd HH:mm'); processus = $proc; code = $code; explication = $sens }
}
if ($cr.Count -eq 0) { Point OK 'Plantages' 'aucun rapport' }
else {
    Point ATTENTION 'Plantages' "$($cr.Count) rapport(s) dans atmosphere/crash_reports" 'Détail dans le tableau de bord. Après correction, déplace-les vers le PC pour repartir de zéro.'
    foreach ($r in $resume | Select-Object -First 5) { Point INFO 'Plantage' ("{0} {1} {2}" -f $r.date, $r.processus, $r.code) $r.explication }
}
if ($futur) { Point PROBLEME 'Horloge' 'des rapports sont datés dans le futur : l''horloge de la console est fausse' 'Overlay QuickNTP (L + Bas + R3 > QuickNTP > Sync) ou Paramètres > Console > Date et heure. Une heure fausse casse le HTTPS (mises à jour, boutiques).' }

# --- bilan
$compte = $points | Group-Object etat -NoElement | ForEach-Object { "$($_.Count) $($_.Name)" }
if (-not $Silencieux) { Write-Host ''; Write-Host ('Bilan : ' + ($compte -join ', ')) -ForegroundColor Cyan }
$rap = [pscustomobject]@{ outil = 'HomeNX+ verifier'; version = 1; date = (Get-Date -Format 'yyyy-MM-dd HH:mm'); carte = $(if ($Cible) { 'dossier de test' } else { $sd }); points = $points; plantages = @($resume) }
$jdir = Join-Path $Racine 'rapports'; New-Item -ItemType Directory -Force $jdir | Out-Null
$jf = Join-Path $jdir ('verif_' + (Get-Date -Format 'yyyy-MM-dd_HHmm') + '.json')
$rap | ConvertTo-Json -Depth 5 | Set-Content -Encoding UTF8 $jf
if (-not $Silencieux) { Write-Host "Rapport : $jf (à ouvrir dans docs/tableau_de_bord.html)" -ForegroundColor Cyan }

# --- option : ranger les rapports de plantage sur le PC (copie vérifiée, puis retrait de la carte)
if ($ArchiverPlantages) {
    $src = Join-Path $sd 'atmosphere\crash_reports'
    $tous = @(Get-ChildItem $src -File -ErrorAction SilentlyContinue)
    if (-not $tous) { Write-Host 'Aucun rapport de plantage à ranger.' -ForegroundColor Green }
    else {
        $dst = Join-Path $jdir ('plantages_' + (Get-Date -Format 'yyyy-MM-dd_HHmm'))
        New-Item -ItemType Directory -Force $dst | Out-Null
        $ok = 0; $ko = 0
        foreach ($f in $tous) {
            $c = Join-Path $dst $f.Name
            Copy-Item $f.FullName $c -Force
            if ((Get-FileHash $f.FullName).Hash -eq (Get-FileHash $c).Hash) { Remove-Item $f.FullName -Force; $ok++ } else { $ko++ }
        }
        Write-Host "$ok rapport(s) rangé(s) dans $dst ; $ko gardé(s) sur la carte (copie différente)." -ForegroundColor Green
        Add-Content -Encoding UTF8 (Join-Path $sd 'VERSIONS.txt') ((Get-Date -Format 'yyyy-MM-dd HH:mm') + " : HomeNX+ : $ok rapport(s) de plantage rangé(s) sur le PC")
    }
}
if (@($points | Where-Object etat -eq 'PROBLEME').Count) { exit 2 } else { exit 0 }
