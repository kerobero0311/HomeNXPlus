# Génère docs/installateur.html depuis boutique/catalogue.json et installateur/base.json.
#   .\installateur\generer_pages.ps1
$ErrorActionPreference = 'Stop'
$Racine = Split-Path -Parent $PSScriptRoot
$cat = Get-Content (Join-Path $Racine 'boutique\catalogue.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$base = Get-Content (Join-Path $PSScriptRoot 'base.json') -Raw -Encoding UTF8 | ConvertFrom-Json
# Règles du catalogue : chaque appli a sa fiche complète et fonctionne seule sur la Switch (aucun PC requis).
$fautes = @()
foreach ($a in @($cat.applis | Where-Object { $_.type -ne 'local' })) {
    foreach ($k in 'auteur', 'auteur_lien', 'lien', 'licence', 'presentation', 'besoin', 'lancement') { if (-not $a.$k) { $fautes += "$($a.id) : champ « $k » vide" } }
    if (("$($a.texte) $($a.presentation) $($a.besoin)" -replace 'sans PC|besoin du PC', '') -match '\bPC\b|ordinateur') { $fautes += "$($a.id) : mentionne un PC (les applis doivent marcher seules sur la Switch)" }
}
if ($fautes) { $fautes | ForEach-Object { Write-Host "::error::$_" }; throw "catalogue incomplet ($($fautes.Count) faute(s))" }# les applis compilées localement (type local) ne sont pas téléchargeables par les autres : hors de la page
$applis = @($cat.applis | Where-Object { $_.type -ne 'local' } | ForEach-Object {
    [pscustomobject]@{ id = $_.id; nom = $_.nom; cat = $_.cat; texte = $_.texte; depot = $_.depot; licence = $_.licence; recommande = [bool]$_.recommande
        auteur = $_.auteur; auteur_lien = $_.auteur_lien; lien = $_.lien; site = $_.site; besoin = $_.besoin; lancement = $_.lancement; presentation = $_.presentation }
})
$donnees = [pscustomobject]@{ version = $cat.version; categories = $cat.categories; base = $base.base; applis = $applis }
$json = ($donnees | ConvertTo-Json -Depth 6 -Compress).Replace('</', '<\/')
$modele = Get-Content (Join-Path $PSScriptRoot 'modeles\installateur.html') -Raw -Encoding UTF8
if ($modele -notmatch '/\*__DONNEES__\*/null') { throw 'repère /*__DONNEES__*/null absent du modèle' }
$page = $modele.Replace('/*__DONNEES__*/null', $json)
$sortie = Join-Path $Racine 'docs\installateur.html'
[IO.File]::WriteAllText($sortie, $page, (New-Object Text.UTF8Encoding $false))
Write-Host "docs\installateur.html : $($applis.Count) applis, $($base.base.Count) éléments de base"

# --- docs/credits.html : auteurs, liens d'origine et remerciements (même source que les pages)
function Format-Html([string]$s) { [Net.WebUtility]::HtmlEncode($s) }
function Format-Lien([string]$u, [string]$txt) { if (-not $u) { return '' } ; if (-not $txt) { $txt = $u -replace '^https?://', '' } ; "<a href=""$(Format-Html $u)"" target=""_blank"" rel=""noopener"">$(Format-Html $txt)</a>" }
$lignesBase = ($cat.base_credits | ForEach-Object { "<tr><td><b>$(Format-Html $_.nom)</b></td><td>$(Format-Html $_.auteur)</td><td>$(Format-Html $_.role)</td><td>$(Format-Lien $_.lien)</td></tr>" }) -join "`n"
$lignesApps = (@($cat.applis | Where-Object { $_.type -ne 'local' }) | Sort-Object nom | ForEach-Object {
    $site = if ($_.site) { '<br>' + (Format-Lien $_.site) } else { '' }
    "<tr><td><b>$(Format-Html $_.nom)</b></td><td>$(Format-Lien $_.auteur_lien $_.auteur)</td><td>$(Format-Html $_.texte)</td><td>$(Format-Lien $_.lien)$site<br>$(Format-Lien ($_.lien + '/releases/latest') 'fichiers officiels')</td><td>$(Format-Html $_.licence)</td></tr>" }) -join "`n"
$credits = @"
<!doctype html>
<html lang="fr">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>HomeNX+ — Crédits et remerciements</title>
<style>
/* Page générée par installateur/generer_pages.ps1 depuis boutique/catalogue.json : ne pas modifier à la main. */
:root { --bg:#0b0d12; --panel:#151923; --line:#262c3a; --ink:#eef1f7; --muted:#98a1b5; --red:#ff4b3e; --teal:#2de0c8; color-scheme: dark; }
* { box-sizing: border-box; }
body { margin:0; background:var(--bg); color:var(--ink); font:15.5px/1.55 "Manrope","Segoe UI",system-ui,sans-serif; padding:28px 16px 60px; }
.wrap { max-width:1100px; margin:0 auto; display:grid; gap:22px; }
a { color:var(--teal); overflow-wrap:anywhere; }
h1 { font:800 clamp(26px,5vw,42px)/1.1 "Arial Black",system-ui,sans-serif; margin:0; } h1 b { color:var(--red); }
h2 { font:700 19px system-ui,sans-serif; margin:0 0 8px; }
p { margin:0; color:var(--muted); max-width:75ch; }
.table { overflow-x:auto; border:1px solid var(--line); border-radius:12px; }
table { border-collapse:collapse; width:100%; min-width:720px; font-size:14px; }
th, td { text-align:left; vertical-align:top; padding:9px 12px; border-bottom:1px solid var(--line); }
th { background:var(--panel); color:var(--muted); font-weight:600; }
tr:last-child td { border-bottom:0; }
.merci { background:var(--panel); border:1px solid var(--line); border-left:3px solid var(--teal); border-radius:12px; padding:16px; }
.merci p { color:var(--ink); }
nav a { margin-right:14px; }
</style>
</head>
<body>
<div class="wrap">
<nav><a href="index.html">Accueil</a><a href="installateur.html">Installateur</a><a href="guides/demarrer.html">Guide</a></nav>
<header><h1>Crédits et <b>remerciements</b></h1></header>
<div class="merci"><p>HomeNX+ ne fait que rassembler le travail de nombreux développeurs bénévoles. Chaque outil reste celui de son auteur, sous sa propre licence, et se télécharge toujours depuis sa page officielle : rien n'est copié ni modifié ici. Merci à toutes ces personnes. Si un projet te sert, va mettre une étoile sur son dépôt, signaler un bug proprement ou soutenir son auteur.</p></div>
<section><h2>Le hack : les fondations</h2><p>Sans ces projets, aucune Switch modifiée n'existerait.</p></section>
<div class="table"><table><thead><tr><th>Projet</th><th>Auteurs</th><th>Rôle</th><th>Lien d'origine</th></tr></thead><tbody>
$lignesBase
</tbody></table></div>
<section><h2>Les applis de l'installateur</h2><p>Toutes fonctionnent directement sur la Switch. Le lien « fichiers officiels » mène à la dernière version publiée par l'auteur, là où l'installateur va la chercher.</p></section>
<div class="table"><table><thead><tr><th>Appli</th><th>Auteur</th><th>À quoi elle sert</th><th>Liens d'origine</th><th>Licence</th></tr></thead><tbody>
$lignesApps
</tbody></table></div>
<section><h2>HomeNX+ lui-même</h2><p>HomeNX+ est une version modifiée de $(Format-Lien 'https://github.com/ad3333m/homenx' 'HomeNX') (ad3333m), elle-même tirée de $(Format-Lien 'https://github.com/PoloNX/SwitchU' 'SwitchU') (PoloNX), avec des correctifs de $(Format-Lien 'https://github.com/tomvita/SwitchU' 'tomvita'). Licence GPL-3.0. Le détail complet est dans $(Format-Lien 'https://github.com/kerobero0311/HomeNXPlus/blob/master/CREDITS.md' 'CREDITS.md').</p></section>
<p>Catalogue du $(Format-Html $cat.version). Une erreur ou un auteur oublié ? Ouvre un ticket sur $(Format-Lien 'https://github.com/kerobero0311/HomeNXPlus/issues' 'GitHub').</p>
</div>
</body>
</html>
"@
[IO.File]::WriteAllText((Join-Path $Racine 'docs\credits.html'), $credits, (New-Object Text.UTF8Encoding $false))
Write-Host "docs\credits.html : $(@($cat.applis | Where-Object { $_.type -ne 'local' }).Count) applis, $(@($cat.base_credits).Count) fondations"
# --- CREDITS.md : tableau des auteurs entre les repères (même source)
$cm = Join-Path $Racine 'CREDITS.md'
$md = [IO.File]::ReadAllText($cm)
$tab = @('| Outil | Auteur | Code source | Licence |', '|---|---|---|---|')
$tab += @($cat.base_credits | ForEach-Object { "| $($_.nom) | $($_.auteur) | [$($_.lien -replace '^https?://', '')]($($_.lien)) | |" })
$tab += @($cat.applis | Where-Object { $_.type -ne 'local' } | Sort-Object nom | ForEach-Object { "| $($_.nom) | [$($_.auteur)]($($_.auteur_lien)) | [$($_.depot)]($($_.lien)) | $($_.licence) |" })
$md = [regex]::Replace($md, '(?s)<!-- applis:debut -->.*?<!-- applis:fin -->', { param($m) "<!-- applis:debut -->`n" + ($tab -join "`n") + "`n<!-- applis:fin -->" })
[IO.File]::WriteAllText($cm, $md, (New-Object Text.UTF8Encoding $false))
Write-Host "CREDITS.md : $($tab.Count - 2) lignes"
