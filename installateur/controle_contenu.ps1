# Contrôle avant publication : bloque tout contenu interdit dans le dépôt.
#   .\installateur\controle_contenu.ps1        (code 0 = propre, 1 = problème)
# Les valeurs personnelles (nom d'utilisateur, e-mail git) sont lues sur la machine, jamais écrites ici.
$ErrorActionPreference = 'Stop'
$Racine = Split-Path -Parent $PSScriptRoot
Push-Location $Racine
try {
    $fichiers = @(git ls-files --cached --others --exclude-standard) | Where-Object { $_ -and (Test-Path $_) }
} finally { Pop-Location }
$problemes = New-Object System.Collections.Generic.List[string]

# 1. fichiers interdits (nom ou extension)
$nomsInterdits = '(?i)(^|/)(prod|title|dev)\.keys$|\.(nsp|nsz|xci|xcz|nca|keys)$|package3_tinfoil|(^|/)tinfoil[^/]*\.nro$|(^|/)dbi[^/]*\.nro$|(^|/)(api_key\.txt|pc_agent\.ini)$|(^|/)(BOOT0|BOOT1|rawnand\.bin(\.\d+)?)$'
foreach ($f in $fichiers) { if ($f -match $nomsInterdits) { $problemes.Add("fichier interdit : $f") } }

# 2. contenu : secrets, données personnelles, liens vers des sites de jeux piratés
$motifs = @(
    @{ n = 'clé API Anthropic'; r = 'sk-ant-[A-Za-z0-9_\-]{60,}' },
    @{ n = 'jeton GitHub'; r = 'gh[pousr]_[A-Za-z0-9]{30,}' },
    @{ n = 'site de téléchargement de jeux'; r = '(?i)(tinfoil\.(io|media)|nsw2u|ziperto|nswgame|romsfun|nxbrew|switchrom|nsp-?indie|ultranx)' }
)
$moi = $env:USERNAME
if ($moi -and $moi.Length -ge 3) { $motifs += @{ n = 'chemin personnel'; r = '(?i)[A-Z]:\\+Users\\+' + [regex]::Escape($moi) + '\b' } }
$mail = (git config user.email) 2>$null
if ($mail -and $mail -notmatch 'noreply') { $motifs += @{ n = 'adresse e-mail personnelle'; r = [regex]::Escape($mail) } }
$texte = '(?i)\.(md|txt|html?|js|json|ps1|bat|py|sh|ini|cpp|hpp|h|c|lua|yml|yaml|css|xml)$'
foreach ($f in $fichiers) {
    if ($f -notmatch $texte -or $f -eq 'installateur/controle_contenu.ps1') { continue }
    $p = Join-Path $Racine $f
    if ((Get-Item $p).Length -gt 5MB) { continue }
    $t = [IO.File]::ReadAllText($p)
    foreach ($m in $motifs) { if ($t -match $m.r) { $problemes.Add("$($m.n) dans $f") } }
}

# 3. contrôle sur l'historique git (ce qui est déjà publié)
Push-Location $Racine
try {
    $hist = @(git log --all --name-only --format='' 2>$null | Sort-Object -Unique | Where-Object { $_ -match $nomsInterdits })
} finally { Pop-Location }
foreach ($h in $hist) { $problemes.Add("fichier interdit dans l'historique git : $h") }

if ($problemes.Count) {
    Write-Host "CONTRÔLE ÉCHOUÉ : $($problemes.Count) problème(s)" -ForegroundColor Red
    $problemes | ForEach-Object { Write-Host "  $_" -ForegroundColor Red }
    exit 1
}
Write-Host "Contrôle OK : $($fichiers.Count) fichiers vérifiés, rien d'interdit." -ForegroundColor Green
exit 0
