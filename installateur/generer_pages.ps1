# Génère docs/installateur.html depuis boutique/catalogue.json et installateur/base.json.
#   .\installateur\generer_pages.ps1
$ErrorActionPreference = 'Stop'
$Racine = Split-Path -Parent $PSScriptRoot
$cat = Get-Content (Join-Path $Racine 'boutique\catalogue.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$base = Get-Content (Join-Path $PSScriptRoot 'base.json') -Raw -Encoding UTF8 | ConvertFrom-Json
# les applis compilées localement (type local) ne sont pas téléchargeables par les autres : hors de la page
$applis = @($cat.applis | Where-Object { $_.type -ne 'local' } | ForEach-Object {
    [pscustomobject]@{ id = $_.id; nom = $_.nom; cat = $_.cat; texte = $_.texte; depot = $_.depot; licence = $_.licence; recommande = [bool]$_.recommande }
})
$donnees = [pscustomobject]@{ version = $cat.version; categories = $cat.categories; base = $base.base; applis = $applis }
$json = ($donnees | ConvertTo-Json -Depth 6 -Compress).Replace('</', '<\/')
$modele = Get-Content (Join-Path $PSScriptRoot 'modeles\installateur.html') -Raw -Encoding UTF8
if ($modele -notmatch '/\*__DONNEES__\*/null') { throw 'repère /*__DONNEES__*/null absent du modèle' }
$page = $modele.Replace('/*__DONNEES__*/null', $json)
$sortie = Join-Path $Racine 'docs\installateur.html'
[IO.File]::WriteAllText($sortie, $page, (New-Object Text.UTF8Encoding $false))
Write-Host "docs\installateur.html : $($applis.Count) applis, $($base.base.Count) éléments de base"
