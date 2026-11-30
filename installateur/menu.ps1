# HomeNX+ — menu unique (double-clic sur HomeNX+.bat)
$ErrorActionPreference = 'Continue'
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$Racine = Split-Path -Parent $PSScriptRoot
$ici = $PSScriptRoot
function Pause-Menu { Write-Host ''; Read-Host 'Entrée pour revenir au menu' | Out-Null }
while ($true) {
    Clear-Host
    Write-Host '  HomeNX+  ·  ta Switch homebrew, tout au même endroit' -ForegroundColor Cyan
    Write-Host ''
    $cartes = @(Get-Volume | Where-Object { $_.DriveType -eq 'Removable' -and $_.DriveLetter })
    if ($cartes) { foreach ($v in $cartes) { $sw = if (Test-Path "$($v.DriveLetter):\atmosphere") { 'carte Switch' } else { 'pas encore préparée' }; Write-Host ("  Carte {0}: {1}  {2}  {3:N1} Go libres  ({4})" -f $v.DriveLetter, $v.FileSystemLabel, $v.FileSystem, ($v.SizeRemaining / 1GB), $sw) -ForegroundColor Gray } }
    else { Write-Host '  Aucune carte SD branchée.' -ForegroundColor Yellow }
    Write-Host ''
    Write-Host '  1  Choisir ce que je veux (ouvre la liste de courses)'
    Write-Host '  2  Installer ma sélection sur la carte'
    Write-Host '  3  Bilan de santé de la carte'
    Write-Host '  4  Mettre à jour ce qui est installé'
    Write-Host '  5  Ranger les rapports de plantage sur le PC'
    Write-Host '  6  Ouvrir le guide « Démarrer de zéro »'
    Write-Host '  7  Ouvrir le tableau de bord'
    Write-Host '  Q  Quitter'
    Write-Host ''
    $c = (Read-Host '  Ton choix').Trim().ToUpper()
    switch ($c) {
        '1' { Start-Process (Join-Path $Racine 'docs\installateur.html') }
        '2' { & (Join-Path $ici 'installer.ps1'); Pause-Menu }
        '3' { & (Join-Path $ici 'verifier.ps1'); Pause-Menu }
        '4' { & (Join-Path $ici 'maj.ps1'); Pause-Menu }
        '5' { & (Join-Path $ici 'verifier.ps1') -ArchiverPlantages; Pause-Menu }
        '6' { Start-Process (Join-Path $Racine 'docs\guides\demarrer.html') }
        '7' { Start-Process (Join-Path $Racine 'docs\tableau_de_bord.html') }
        'Q' { return }
    }
}
