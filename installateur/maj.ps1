# HomeNX+ — met à jour ce qui a été installé (relit config/homenxplus/selection.json sur la carte)
[CmdletBinding()]
param([string]$Lecteur = '', [string]$Cible = '', [switch]$SansConfirmation)
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [Text.Encoding]::UTF8
if ($Cible) { $sd = (Resolve-Path $Cible).Path.TrimEnd('\') }
else {
    if (-not $Lecteur) {
        $v = Get-Volume | Where-Object { $_.DriveType -eq 'Removable' -and $_.DriveLetter -and (Test-Path "$($_.DriveLetter):\config\homenxplus\selection.json") } | Select-Object -First 1
        if (-not $v) { Write-Host 'Aucune carte installée avec HomeNX+ trouvée (config\homenxplus\selection.json absent). Utilise INSTALLER.bat.' -ForegroundColor Red; exit 1 }
        $Lecteur = $v.DriveLetter
    }
    $sd = "$("$Lecteur".TrimEnd(':','\')):"
}
$sel = Join-Path $sd 'config\homenxplus\selection.json'
if (-not (Test-Path $sel)) { Write-Host "Pas de selection.json sur $sd. Utilise INSTALLER.bat." -ForegroundColor Red; exit 1 }
$copie = Join-Path $env:TEMP 'hnp_selection_maj.json'
Copy-Item $sel $copie -Force
$a = @{ Selection = $copie; MettreAJour = $true }
if ($Cible) { $a.Cible = $sd; if ($SansConfirmation) { $a.SansConfirmation = $true } } else { $a.Lecteur = $Lecteur }
& (Join-Path $PSScriptRoot 'installer.ps1') @a
exit $LASTEXITCODE
