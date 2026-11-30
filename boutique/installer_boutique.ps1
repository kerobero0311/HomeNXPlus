# Boutique HomeNX+ : installe sur la carte SD les applis choisies dans la boutique.
#   .\boutique\installer_boutique.ps1 -Liste ma_liste_switch.json
#   .\boutique\installer_boutique.ps1 -Ids switchwave,gmca,newpipe
# Chaque appli vient de sa page GitHub officielle (dernière version). Le contenu est vérifié
# avant la copie : seuls switch/, config/<appli>/ et atmosphere/contents/<module>/ sont acceptés
# (jamais le menu HOME, Hekate, emuMMC ni les réglages d'Atmosphère). Rien n'est écrasé sans
# -MettreAJour. Les modules en arrière-plan ne démarrent pas tout seuls sans -Demarrage :
# on les allume dans Ultrahand > Sysmodules.
[CmdletBinding()]
param(
    [string]$Liste = '',
    [string[]]$Ids = @(),
    [string]$Lecteur = '',
    [string]$Cible = '',          # dossier à la place d'une carte (tests, ou carte préparée sur le PC)
    [switch]$MettreAJour,
    [switch]$Demarrage,
    [switch]$Simulation
)
$ErrorActionPreference = 'Stop'
$Racine = Split-Path -Parent $PSScriptRoot
$cat = Get-Content (Join-Path $PSScriptRoot 'catalogue.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$parId = @{}; foreach ($a in $cat.applis) { $parId[$a.id] = $a }

# --- la liste
if ($Liste) {
    $j = Get-Content $Liste -Raw -Encoding UTF8 | ConvertFrom-Json
    $Ids += @($j.applis)
}
$Ids = @($Ids | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ } | Select-Object -Unique)
if (-not $Ids) { Write-Host 'Liste vide : coche des applis dans la boutique, ou passe -Ids.' -ForegroundColor Yellow; exit 1 }
$inconnus = @($Ids | Where-Object { -not $parId.ContainsKey($_) })
if ($inconnus) { Write-Host "Inconnu(s) dans le catalogue, ignoré(s) : $($inconnus -join ', ')" -ForegroundColor Yellow }
$Ids = @($Ids | Where-Object { $parId.ContainsKey($_) })
# nx-ovlloader d'abord si un overlay est demandé
if (($Ids | Where-Object { $parId[$_].cat -eq 'enjeu' }) -and ($Ids -notcontains 'ovlloader')) { $Ids = @('ovlloader') + $Ids }

# --- la carte
if ($Cible) { $Lecteur = '' }
elseif (-not $Lecteur) {
    $v = Get-Volume | Where-Object { $_.FileSystemLabel -eq 'SWITCH SD' -and $_.DriveLetter } | Select-Object -First 1
    if (-not $v) { $v = Get-Volume | Where-Object { $_.DriveType -eq 'Removable' -and $_.DriveLetter -and (Test-Path "$($_.DriveLetter):\atmosphere") } | Select-Object -First 1 }
    if (-not $v) { Write-Host "Carte SD de la Switch introuvable (dossier atmosphere absent)." -ForegroundColor Red; exit 1 }
    $Lecteur = $v.DriveLetter
}
$sd = if ($Cible) { (Resolve-Path $Cible).Path.TrimEnd('\') } else { "$($Lecteur.TrimEnd(':')):" }
if (-not (Test-Path "$sd\atmosphere")) { Write-Host "$sd n'est pas une carte de Switch (pas de dossier atmosphere)." -ForegroundColor Red; exit 1 }
$homeAvant = (Get-FileHash "$sd\atmosphere\contents\0100000000001000\exefs.nsp" -ErrorAction SilentlyContinue).Hash
Write-Host "Carte : $sd ; $($Ids.Count) appli(s) : $($Ids -join ', ')" -ForegroundColor Cyan

$tmp = Join-Path $env:TEMP ("hnp_boutique_" + (Get-Date -Format 'yyyyMMdd_HHmmss'))
New-Item -ItemType Directory -Force $tmp | Out-Null
$etatFichier = "$sd\config\homenxplus\boutique.json"
$etat = @{}
if (Test-Path $etatFichier) { (Get-Content $etatFichier -Raw | ConvertFrom-Json).PSObject.Properties | ForEach-Object { $etat[$_.Name] = $_.Value } }
$bilan = @()
$headers = @{ 'User-Agent' = 'HomeNXPlus-boutique'; 'Accept' = 'application/vnd.github+json' }
if ($env:GITHUB_TOKEN) { $headers['Authorization'] = "Bearer $env:GITHUB_TOKEN" }   # évite la limite de 60 appels/h de l'API GitHub

function Test-Autorise([string]$rel) {
    $r = $rel.Replace('\', '/')
    if ($r -match '(^|/)\.\.(/|$)' -or $r -match '^/') { return $false }
    if ($r -match '^atmosphere/contents/0100000000001000/') { return $false }      # menu HOME : jamais
    if ($r -match '^switch/') { return $true }
    if ($r -match '^bootloader/payloads/[^/]+\.bin$') { return $true }          # payloads de dépannage lancés depuis Hekate
    if ($r -match '^config/[^/]+/') { return $r -notmatch '^config/(sys-patch|homenxplus/api_key)' }
    if ($r -match '^config/[^/]+\.(ini|json|txt)$') { return $true }   # réglage posé directement dans config/
    if ($r -match '^atmosphere/contents/[0-9A-Fa-f]{16}/') { return $true }
    # petits patchs d'applis (ex. volume d'Ultrahand) ; jamais de patch de signature ni de patch système
    if ($r -match '^atmosphere/exefs_patches/[^/]+/[^/]+\.ips$') { return $r -notmatch '^atmosphere/exefs_patches/(es_|nfim|fs_|loader|ldr|sig)' }
    return $false
}

function Copier-Fichier([string]$src, [string]$rel, [string]$id) {
    $rel = $rel.Replace('/', '\')
    if (-not (Test-Autorise $rel)) {
        # README, licences, variantes (nx2/…) livrés dans le zip : ignorés sans bruit ; le reste est signalé
        if ($rel -match '^(bootloader|atmosphere|switch|config|emuMMC|Nintendo)\\') { $script:bilan += "  refusé (hors des dossiers permis) : $rel" }
        return
    }
    if ($rel -match '\\flags\\boot2\.flag$' -and -not ($Demarrage -or $parId[$id].demarrage)) {
        $script:bilan += "  module non démarré automatiquement : à allumer dans Ultrahand > Sysmodules"; return
    }
    $dst = Join-Path $sd $rel
    if (Test-Path $dst) {
        if ((Get-FileHash $src).Hash -eq (Get-FileHash $dst).Hash) { return }
        if (-not $MettreAJour) { $script:bilan += "  déjà là, gardé : $rel"; return }
    }
    if ($Simulation) { $script:bilan += "  copierait : $rel"; return }
    New-Item -ItemType Directory -Force (Split-Path $dst) | Out-Null
    Copy-Item $src "$dst.tmp" -Force
    if ((Get-FileHash $src).Hash -ne (Get-FileHash "$dst.tmp").Hash) { Remove-Item "$dst.tmp"; throw "Copie différente : $rel" }
    Move-Item -Force "$dst.tmp" $dst
    $script:copies++
}

$total = 0
foreach ($id in $Ids) {
    $a = $parId[$id]
    $script:copies = 0
    Write-Host "== $($a.nom)" -ForegroundColor Cyan
    try {
        $dir = Join-Path $tmp $id; New-Item -ItemType Directory -Force $dir | Out-Null
        $version = ''
        if ($a.type -eq 'local') {
            $src = Join-Path $Racine "build\homebrew\cross\aarch64\release\$($a.fichier)"
            if (-not (Test-Path $src)) { throw "pas encore compilé ($($a.fichier))" }
            $nom = if ($a.id -eq 'homenxplus') { 'HomeNXPlus.nro' } else { $a.fichier }
            Copier-Fichier $src "switch/$($a.dossier)/$nom" $id
            $version = 'local'
        } else {
            $rel = Invoke-RestMethod -Headers $headers "https://api.github.com/repos/$($a.depot)/releases/latest"
            $asset = $rel.assets | Where-Object { $_.name -match $a.fichier } | Select-Object -First 1
            if (-not $asset) { throw "aucun fichier « $($a.fichier) » dans la version $($rel.tag_name)" }
            $version = $rel.tag_name
            if ($etat[$id] -eq $version -and -not $MettreAJour) { $bilan += "$($a.nom) $version : déjà à jour"; Write-Host '  déjà à jour'; continue }
            $f = Join-Path $dir $asset.name
            Invoke-WebRequest -Headers @{ 'User-Agent' = 'HomeNXPlus-boutique' } -Uri $asset.browser_download_url -OutFile $f -UseBasicParsing
            if ($asset.size -and (Get-Item $f).Length -ne $asset.size) { throw 'téléchargement incomplet' }
            switch ($a.type) {
                'nro' { Copier-Fichier $f "switch/$($a.dossier)/$($asset.name)" $id }
                'ovl' { Copier-Fichier $f "switch/.overlays/$($asset.name)" $id }
                'payload' { Copier-Fichier $f "bootloader/payloads/$($asset.name)" $id }
                'zip' {
                    # On lit le zip entrée par entrée : les chemins viennent du zip, pas du dossier temporaire
                    # (un TEMP en chemin court « RUNNER~1 » faussait les chemins sur GitHub Actions).
                    Add-Type -AssemblyName System.IO.Compression.FileSystem
                    $zip = [IO.Compression.ZipFile]::OpenRead($f)
                    try {
                        $entrees = @($zip.Entries | Where-Object { $_.Name })
                        $noms = @($entrees | ForEach-Object { $_.FullName.Replace('\', '/') })
                        # racine de la carte : directe, un ou deux niveaux plus bas (sdout/, nx2/, nom-1.0/…), ou appli « à plat »
                        $prefixe = $null
                        foreach ($n in $noms) {
                            if ($n -match '^((?:[^/]+/){0,2}?)(switch|atmosphere|config)/') {
                                if ($null -eq $prefixe -or $Matches[1].Length -lt $prefixe.Length) { $prefixe = $Matches[1] }
                            }
                        }
                        $i = 0
                        foreach ($e in $entrees) {
                            $n = $e.FullName.Replace('\', '/')
                            if ($null -ne $prefixe) {
                                if (-not $n.StartsWith($prefixe)) { continue }   # README, variantes : ignorés
                                $rel = $n.Substring($prefixe.Length)
                            } else { $rel = "switch/$($a.dossier)/$n" }
                            $t = Join-Path $dir ('e' + ($i++) + '.tmp')
                            [IO.Compression.ZipFileExtensions]::ExtractToFile($e, $t, $true)
                            Copier-Fichier $t $rel $id
                            Remove-Item $t -Force
                        }
                    } finally { $zip.Dispose() }
                }
            }
        }
        if (-not $Simulation) { $etat[$id] = $version }
        $bilan += "$($a.nom) $version : $script:copies fichier(s) copié(s)"
        $total += $script:copies
        Write-Host "  $script:copies fichier(s) copié(s)" -ForegroundColor Green
    } catch {
        $bilan += "$($a.nom) : ÉCHEC ($($_.Exception.Message))"
        Write-Host "  échec : $($_.Exception.Message)" -ForegroundColor Red
    }
}

if (-not $Simulation) {
    if ((Get-FileHash "$sd\atmosphere\contents\0100000000001000\exefs.nsp" -ErrorAction SilentlyContinue).Hash -ne $homeAvant) { throw 'ALERTE : le menu HOME a changé pendant la copie !' }
    New-Item -ItemType Directory -Force "$sd\config\homenxplus" | Out-Null
    ($etat | ConvertTo-Json) | Set-Content -Encoding UTF8 $etatFichier
    if ($total) { Add-Content -Encoding UTF8 "$sd\VERSIONS.txt" ((Get-Date -Format 'yyyy-MM-dd HH:mm') + " : boutique HomeNX+ : $($Ids -join ', ') ($total fichier(s))") }
    if ($Lecteur) { Write-VolumeCache $Lecteur.TrimEnd(':') -ErrorAction SilentlyContinue }
}
Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
Write-Host ''
Write-Host '== Bilan ==' -ForegroundColor Cyan
$bilan | ForEach-Object { Write-Host $_ }
Write-Host "Carte toujours montée sur $sd (non éjectée)."
