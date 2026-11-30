# HomeNX+ — installateur « liste de courses »
#   INSTALLER.bat                          (demande le fichier selection.json et la carte)
#   .\installateur\installer.ps1 -Selection selection.json [-Lecteur E] [-MettreAJour]
#   .\installateur\installer.ps1 -Selection selection.json -Cible C:\test_sd   (dossier à la place d'une carte)
#
# Ce que fait le script :
#   1. lit la sélection faite dans la page installateur.html (base + applis) ;
#   2. trouve la carte SD, vérifie FAT32, refuse le disque système ;
#   3. télécharge la base (Hekate, Atmosphère officiel) depuis les releases GitHub officielles,
#      décompresse, range, vérifie (taille + empreinte SHA-256 de chaque copie) ;
#   4. pose une config de départ (hekate_ipl.ini, protection réseau) seulement si elle manque ;
#   5. installe les applis cochées avec boutique\installer_boutique.ps1 ;
#   6. écrit VERSIONS.txt, config/homenxplus/selection.json et un journal.
# Jamais : clés, firmware, jeux, sigpatches, menu HOME, emuMMC, réglages déjà présents.
[CmdletBinding()]
param(
    [string]$Selection = '',
    [string]$Lecteur = '',
    [string]$Cible = '',
    [switch]$MettreAJour,
    [switch]$SansConfirmation      # pour les tests automatiques sur un dossier (-Cible) uniquement
)
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$Racine = Split-Path -Parent $PSScriptRoot
$journal = New-Object System.Collections.Generic.List[string]
function Dire([string]$t, [string]$c = 'Gray') { Write-Host $t -ForegroundColor $c; $journal.Add($t) }
function Demander([string]$q) {
    if ($SansConfirmation -and $Cible) { return 'OUI' }
    return (Read-Host $q)
}

# ---------- 1. la sélection
if (-not $Selection) {
    $defaut = Join-Path ([Environment]::GetFolderPath('UserProfile')) 'Downloads\selection.json'
    $Selection = if (Test-Path $defaut) { $defaut } else { Read-Host 'Chemin du fichier selection.json (créé par la page installateur.html)' }
}
$Selection = $Selection.Trim('"')
if (-not (Test-Path $Selection)) { Dire "Fichier introuvable : $Selection" Red; exit 1 }
$sel = Get-Content $Selection -Raw -Encoding UTF8 | ConvertFrom-Json
$base = @($sel.base) | Where-Object { $_ }
$applis = @($sel.applis) | Where-Object { $_ }
Dire "Sélection : base = $($base -join ', ') ; $($applis.Count) appli(s)" Cyan

# ---------- 2. la carte
if ($Cible) {
    New-Item -ItemType Directory -Force $Cible | Out-Null
    $sd = (Resolve-Path $Cible).Path.TrimEnd('\')
    Dire "Dossier cible (pas une vraie carte) : $sd" Yellow
} else {
    if (-not $Lecteur) {
        $amov = @(Get-Volume | Where-Object { $_.DriveType -eq 'Removable' -and $_.DriveLetter })
        if (-not $amov) { Dire 'Aucune carte SD trouvée. Branche-la puis relance.' Red; exit 1 }
        foreach ($v in $amov) { Dire ("  {0}:  {1,-14} {2,-6} {3,6:N1} Go" -f $v.DriveLetter, $v.FileSystemLabel, $v.FileSystem, ($v.Size / 1GB)) }
        $Lecteur = if ($amov.Count -eq 1) { $amov[0].DriveLetter } else { Read-Host 'Lettre de la carte SD' }
    }
    $Lecteur = "$Lecteur".TrimEnd(':', '\').ToUpper()
    $sysLettre = $env:SystemDrive.TrimEnd(':').ToUpper()
    if ($Lecteur -eq $sysLettre) { Dire 'Refusé : c''est le disque du PC.' Red; exit 1 }
    $vol = Get-Volume -DriveLetter $Lecteur -ErrorAction SilentlyContinue
    if (-not $vol) { Dire "Lecteur $Lecteur introuvable." Red; exit 1 }
    if ($vol.DriveType -ne 'Removable') {
        if ((Demander "$Lecteur`: n'est pas un lecteur amovible. Tape OUI pour continuer quand même") -ne 'OUI') { exit 1 }
    }
    if ($vol.FileSystem -ne 'FAT32') {
        Dire "La carte est en $($vol.FileSystem). La Switch préfère FAT32 (l'exFAT peut corrompre la carte)." Yellow
        Dire 'Formatage : voir docs/guides/demarrer.html#formatage (Windows ne formate pas en FAT32 au-delà de 32 Go).' Yellow
        if ((Demander 'Tape OUI pour continuer sans formater') -ne 'OUI') { exit 1 }
    }
    $sd = "$Lecteur`:"
    Dire ("Carte : {0}  ({1}, {2:N1} Go libres)" -f $sd, $vol.FileSystem, ($vol.SizeRemaining / 1GB)) Cyan
}
$nouvelle = -not (Test-Path "$sd\atmosphere")
if ($nouvelle) {
    $autres = @(Get-ChildItem $sd -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name -notin 'System Volume Information' })
    if ($autres.Count -gt 0 -and -not $Cible) {
        Dire "Carte sans Atmosphère mais pas vide ($($autres.Count) élément(s)) : rien ne sera effacé." Yellow
    }
    if ($base -notcontains 'atmosphere') { Dire 'Carte vierge : la base Atmosphère est ajoutée automatiquement.' Yellow; $base = @('atmosphere') + $base }
    if ($base -notcontains 'hekate') { $base = @('hekate') + $base }
}
$homeAvant = (Get-FileHash "$sd\atmosphere\contents\0100000000001000\exefs.nsp" -ErrorAction SilentlyContinue).Hash
if ((Demander "Installer sur $sd ? Tape OUI") -ne 'OUI') { Dire 'Annulé.'; exit 1 }

# ---------- 3. la base
$headers = @{ 'User-Agent' = 'HomeNXPlus-installateur'; 'Accept' = 'application/vnd.github+json' }
if ($env:GITHUB_TOKEN) { $headers['Authorization'] = "Bearer $env:GITHUB_TOKEN" }   # évite la limite de 60 appels/h de l'API GitHub
$tmp = Join-Path $env:TEMP ('hnp_install_' + (Get-Date -Format 'yyyyMMdd_HHmmss'))
New-Item -ItemType Directory -Force $tmp | Out-Null
$copies = 0

# fichiers de réglage de l'utilisateur : posés une fois, jamais écrasés
$proteges = '^(bootloader/hekate_ipl\.ini|bootloader/nyx\.ini|bootloader/ini/|atmosphere/config/|atmosphere/hosts/|exosphere\.ini|emuMMC/|atmosphere/contents/0100000000001000/)'
function Copier([string]$src, [string]$rel) {
    $r = $rel.Replace('\', '/')
    if ($r -match '(^|/)\.\.(/|$)') { throw "chemin refusé : $rel" }
    $dst = Join-Path $sd $rel.Replace('/', '\')
    if (Test-Path $dst) {
        if ($r -match $proteges) { $journal.Add("  gardé (réglage existant) : $r"); return }
        if ((Get-FileHash $src).Hash -eq (Get-FileHash $dst).Hash) { return }
        if ($nouvelle -eq $false -and -not $MettreAJour) { $journal.Add("  déjà là, gardé : $r"); return }
    }
    New-Item -ItemType Directory -Force (Split-Path $dst) | Out-Null
    Copy-Item $src "$dst.tmp" -Force
    if ((Get-FileHash $src).Hash -ne (Get-FileHash "$dst.tmp").Hash) { Remove-Item "$dst.tmp" -Force; throw "copie différente : $r" }
    Move-Item -Force "$dst.tmp" $dst
    $script:copies++
}
function Telecharger([string]$depot, [string]$motif, [string]$dossier) {
    $rel = Invoke-RestMethod -Headers $headers "https://api.github.com/repos/$depot/releases/latest"
    $assets = @($rel.assets | Where-Object { $_.name -match $motif })
    if (-not $assets) { throw "aucun fichier « $motif » dans $depot $($rel.tag_name)" }
    $sortie = @()
    foreach ($a in $assets) {
        $f = Join-Path $dossier $a.name
        Invoke-WebRequest -Headers @{ 'User-Agent' = 'HomeNXPlus-installateur' } -Uri $a.browser_download_url -OutFile $f -UseBasicParsing
        if ($a.size -and (Get-Item $f).Length -ne $a.size) { throw "téléchargement incomplet : $($a.name)" }
        if ($a.digest -and $a.digest -match '^sha256:(.+)$' -and (Get-FileHash $f).Hash -ne $Matches[1].ToUpper()) { throw "empreinte SHA-256 différente : $($a.name)" }
        $sortie += $f
    }
    return [pscustomobject]@{ Version = $rel.tag_name; Fichiers = $sortie }
}
function Deposer-Zip([string]$zip) {
    # entrée par entrée : le chemin vient du zip lui-même, pas du dossier temporaire
    # (sur certains PC, et sur GitHub Actions, TEMP est un chemin court « RUNNER~1 » qui faussait les chemins)
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $a = [IO.Compression.ZipFile]::OpenRead($zip)
    try {
        $n = 0
        foreach ($e in $a.Entries) {
            if (-not $e.Name) { continue }   # entrée de dossier
            $t = Join-Path (Split-Path $zip) ('e' + ($n++) + '.tmp')
            [IO.Compression.ZipFileExtensions]::ExtractToFile($e, $t, $true)
            Copier $t $e.FullName
            Remove-Item $t -Force
        }
    } finally { $a.Dispose() }
}
$versions = @{}
$catBase = Get-Content (Join-Path $PSScriptRoot 'base.json') -Raw -Encoding UTF8 | ConvertFrom-Json
foreach ($id in $base) {
    $b = $catBase.base | Where-Object { $_.id -eq $id }
    if (-not $b) { Dire "Base inconnue, ignorée : $id" Yellow; continue }
    Dire "== $($b.nom)" Cyan
    $avant = $copies
    try {
        $dir = Join-Path $tmp $id; New-Item -ItemType Directory -Force $dir | Out-Null
        switch ($id) {
            'atmosphere' {
                $t = Telecharger 'Atmosphere-NX/Atmosphere' '^(atmosphere-.*\.zip|fusee\.bin)$' $dir
                foreach ($f in $t.Fichiers) {
                    if ($f -like '*.zip') { Deposer-Zip $f } else { Copier $f 'bootloader/payloads/fusee.bin' }
                }
                $versions[$id] = $t.Version
            }
            'hekate' {
                $t = Telecharger 'CTCaer/hekate' '^hekate_ctcaer_.*\.zip$' $dir
                Deposer-Zip $t.Fichiers[0]
                $bin = Get-ChildItem $sd -Filter 'hekate_ctcaer_*.bin' -File | Sort-Object LastWriteTime -Descending | Select-Object -First 1
                if ($bin) { Copier $bin.FullName 'payload.bin'; Copier $bin.FullName 'bootloader/update.bin' }
                $ini = Join-Path $sd 'bootloader\hekate_ipl.ini'
                if (-not (Test-Path $ini)) { Copy-Item (Join-Path $PSScriptRoot 'modeles\hekate_ipl.ini') $ini; $copies++; $journal.Add('  hekate_ipl.ini de départ posé (menu : emuMMC, sysMMC, stock)') }
                $versions[$id] = $t.Version
            }
            'protection' {
                foreach ($m in @(@{ s = 'emummc.txt'; d = 'atmosphere\hosts\emummc.txt' }, @{ s = 'exosphere.ini'; d = 'exosphere.ini' })) {
                    $dst = Join-Path $sd $m.d
                    if (-not (Test-Path $dst)) { New-Item -ItemType Directory -Force (Split-Path $dst) | Out-Null; Copy-Item (Join-Path $PSScriptRoot "modeles\$($m.s)") $dst; $copies++ }
                    else { $journal.Add("  gardé (déjà présent) : $($m.d)") }
                }
                $versions[$id] = 'modele'
            }
        }
        Dire "  $($copies - $avant) fichier(s) copié(s) ($($versions[$id]))" Green
    } catch { Dire "  ÉCHEC : $($_.Exception.Message)" Red; $versions[$id] = 'ECHEC' }
}

# contrôle final de la base : les fichiers indispensables doivent être là
$indispensables = @{ atmosphere = @('atmosphere\package3', 'atmosphere\stratosphere.romfs', 'hbmenu.nro'); hekate = @('bootloader\hekate_ipl.ini', 'bootloader\sys\nyx.bin', 'payload.bin') }
foreach ($id in $base) {
    if (-not $indispensables.ContainsKey($id) -or $versions[$id] -eq 'ECHEC') { continue }
    $manque = @($indispensables[$id] | Where-Object { -not (Test-Path (Join-Path $sd $_)) })
    if ($manque) { Dire "  ÉCHEC $id : fichier(s) manquant(s) après installation : $($manque -join ', ')" Red; $versions[$id] = 'ECHEC' }
}

# ---------- 4. les applis
$codeApplis = 0
if ($applis) {
    if (-not (Test-Path "$sd\atmosphere")) { Dire 'Applis non installées : la base Atmosphère manque.' Red }
    else {
        Dire '== Applis' Cyan
        $args2 = @{ Ids = $applis }
        if ($Cible) { $args2.Cible = $sd } else { $args2.Lecteur = $Lecteur }
        if ($MettreAJour) { $args2.MettreAJour = $true }
        & (Join-Path $Racine 'boutique\installer_boutique.ps1') @args2
        $codeApplis = $LASTEXITCODE
    }
}

# ---------- 5. contrôle et traces
if ($homeAvant -and (Get-FileHash "$sd\atmosphere\contents\0100000000001000\exefs.nsp" -ErrorAction SilentlyContinue).Hash -ne $homeAvant) { Dire 'ALERTE : le menu HOME a changé pendant l''installation !' Red }
Get-ChildItem $sd -Recurse -Filter '*.tmp' -File -ErrorAction SilentlyContinue | ForEach-Object { Dire "  fichier .tmp restant : $($_.FullName)" Yellow }
New-Item -ItemType Directory -Force "$sd\config\homenxplus" | Out-Null
Copy-Item $Selection "$sd\config\homenxplus\selection.json" -Force
$ligne = (Get-Date -Format 'yyyy-MM-dd HH:mm') + ' : installateur HomeNX+ : ' + (($versions.GetEnumerator() | ForEach-Object { "$($_.Key) $($_.Value)" }) -join ', ') + " ; applis : $($applis -join ', ')"
Add-Content -Encoding UTF8 "$sd\VERSIONS.txt" $ligne
$jdir = Join-Path $Racine 'rapports'; New-Item -ItemType Directory -Force $jdir | Out-Null
$jf = Join-Path $jdir ('installation_' + (Get-Date -Format 'yyyy-MM-dd_HHmm') + '.log')
$journal | Set-Content -Encoding UTF8 $jf
Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
if ($Lecteur) { Write-VolumeCache $Lecteur -ErrorAction SilentlyContinue }
Dire ''
$echecs = @($versions.Values | Where-Object { $_ -eq 'ECHEC' }).Count
if ($echecs -or $codeApplis) { Dire "Terminé avec des erreurs (voir $jf)." Yellow; exit 2 }
Dire "Terminé. Journal : $jf" Green
Dire 'Étape suivante : VERIFIER.bat, puis éjecte la carte proprement et suis docs/guides/demarrer.html (premier démarrage).' Green
exit 0
