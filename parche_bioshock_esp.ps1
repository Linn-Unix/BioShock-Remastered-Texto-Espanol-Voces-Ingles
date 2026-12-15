# BioShock Remastered - Textos en espanol con voces en ingles
# Requisito: el juego debe estar instalado en ESPANOL en Steam.
#
# Idea: el juego en espanol carga los archivos "*_esp". Este script borra
# (mueve a respaldo) los archivos de voz en espanol y renombra los de ingles
# con el nombre "esp", asi el juego los carga creyendo que son los de espanol.
# Los textos (Localizedesp.lbf) no se tocan y quedan en espanol.
#
# Uso:
#   parche_bioshock_esp.ps1                      -> aplica el parche
#   parche_bioshock_esp.ps1 -Restaurar           -> vuelve al estado original
#   parche_bioshock_esp.ps1 -GameDir "D:\ruta"   -> ruta manual del juego
#
# Los archivos que se "borran" no se borran: se mueven a una carpeta de respaldo
# (_backup_parche_esp) dentro de ContentBaked\pc.

param(
    [string]$GameDir,
    [switch]$Restaurar
)

$ErrorActionPreference = "Stop"

# ---------- Listas (sacadas de las capturas de la guia) ----------
$audioIds = @("1","2","3","4","5","6","7","99","aivo")
$niveles  = @("0-Lighthouse","1-Medical","1-Welcome","2-Fisheries","2-SubBay",
              "3-Arcadia","3-Market","4-Recreation","5-Hephaestus","5-Ryan",
              "6-Resi","6-Slums","7-BossFight","7-Gauntlet","7-Science")

# ---------- Detectar carpeta del juego ----------
function Find-BioShock {
    $nombre = "BioShock Remastered"
    $librerias = New-Object System.Collections.Generic.List[string]

    $steam = $null
    try { $steam = (Get-ItemProperty "HKCU:\Software\Valve\Steam" -ErrorAction Stop).SteamPath } catch {}
    if (-not $steam) {
        try { $steam = (Get-ItemProperty "HKLM:\SOFTWARE\WOW6432Node\Valve\Steam" -ErrorAction Stop).InstallPath } catch {}
    }
    if ($steam) {
        $steam = $steam -replace "/", "\"
        $librerias.Add($steam)
        $vdf = Join-Path $steam "steamapps\libraryfolders.vdf"
        if (Test-Path $vdf) {
            Select-String -Path $vdf -Pattern '"path"\s+"([^"]+)"' | ForEach-Object {
                $librerias.Add(($_.Matches[0].Groups[1].Value -replace "\\\\", "\"))
            }
        }
    }
    foreach ($lib in $librerias) {
        $p = Join-Path $lib "steamapps\common\$nombre"
        if (Test-Path $p) { return $p }
    }
    return $null
}

if (-not $GameDir) { $GameDir = Find-BioShock }
if (-not $GameDir -or -not (Test-Path $GameDir)) {
    throw "No encontre BioShock Remastered. Usa: -GameDir 'D:\Games\Steam\steamapps\common\BioShock Remastered'"
}

$pc     = Join-Path $GameDir "ContentBaked\pc"
$sounds = Join-Path $pc "Sounds_Windows"
$maps   = Join-Path $pc "Maps"
$bkRoot = Join-Path $pc "_backup_parche_esp"
$bkSnd  = Join-Path $bkRoot "Sounds_Windows"
$bkMap  = Join-Path $bkRoot "Maps"

foreach ($d in @($sounds, $maps)) {
    if (-not (Test-Path $d)) { throw "No existe la carpeta: $d" }
}

Write-Host "Juego: $GameDir" -ForegroundColor Cyan

# ---------- Pares: Orig = archivo en ingles, Esp = archivo en espanol ----------
$pares = @()
foreach ($id in $audioIds) {
    $pares += [pscustomobject]@{
        Dir = $sounds; Bk = $bkSnd
        Orig = "streams_${id}_audio.fsb"
        Esp  = "streams_${id}_audio.esp_fsb"
    }
}
foreach ($n in $niveles) {
    $pares += [pscustomobject]@{
        Dir = $maps; Bk = $bkMap
        Orig = "${n}_int.bsm"
        Esp  = "${n}_esp.bsm"
    }
}

# ---------- Aplicar ----------
if (-not $Restaurar) {
    $ok = 0; $omitidos = 0
    foreach ($p in $pares) {
        $orig = Join-Path $p.Dir $p.Orig   # ingles
        $esp  = Join-Path $p.Dir $p.Esp    # espanol

        if (-not (Test-Path $orig)) {
            Write-Warning "Falta $($p.Orig) (ya esta parcheado?). Omito."
            $omitidos++
            continue
        }

        # 1) mover el archivo en espanol al respaldo
        if (Test-Path $esp) {
            New-Item -ItemType Directory -Force -Path $p.Bk | Out-Null
            $destino = Join-Path $p.Bk $p.Esp
            if (Test-Path $destino) { Remove-Item $destino -Force }
            Move-Item $esp $destino
        }
        # 2) el archivo en ingles toma el nombre "esp"
        Rename-Item $orig $p.Esp
        $ok++
    }
    Write-Host ""
    Write-Host "Listo: $ok archivos parcheados, $omitidos omitidos." -ForegroundColor Green
    Write-Host "Respaldo en: $bkRoot"
    Write-Host "Para deshacer, ejecuta este script con -Restaurar."
    return
}

# ---------- Restaurar ----------
if (-not (Test-Path $bkRoot)) { throw "No hay respaldo en $bkRoot. No hay nada que restaurar." }

$ok = 0
foreach ($p in $pares) {
    $orig   = Join-Path $p.Dir $p.Orig
    $esp    = Join-Path $p.Dir $p.Esp
    $enResp = Join-Path $p.Bk  $p.Esp

    if (-not (Test-Path $enResp)) { continue }

    if ((Test-Path $esp) -and -not (Test-Path $orig)) {
        Rename-Item $esp $p.Orig        # el ingles vuelve a su nombre
    }
    if (-not (Test-Path $esp)) {
        Move-Item $enResp $esp          # el espanol vuelve a su sitio
        $ok++
    }
}
Write-Host "Restaurados: $ok archivos." -ForegroundColor Green
if (-not (Get-ChildItem $bkRoot -Recurse -File)) { Remove-Item $bkRoot -Recurse -Force }
