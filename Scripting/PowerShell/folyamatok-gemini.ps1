param (
    [string]$start,
    [int]$stop,
    [int]$kill,
    [switch]$lista
)

$induloFajl = "indulo.dat"
$aktualisFajl = "aktualis.dat"

# 1. Inicializálás: ha még nincs aktualis.dat, másoljuk át az indulo.dat tartalmát
if (-not (Test-Path $aktualisFajl)) {
    if (Test-Path $induloFajl) {
        Copy-Item -Path $induloFajl -Destination $aktualisFajl
    } else {
        # Ha az indulo.dat sem létezik, létrehozunk egy üres fájlt
        New-Item -Path $aktualisFajl -ItemType File | Out-Null
    }
}

# 2. Segédfüggvény az adatok beolvasásához
function Get-Folyamatok {
    $sorok = Get-Content -Path $aktualisFajl -ErrorAction SilentlyContinue
    $listaObj = @()
    foreach ($sor in $sorok) {
        if (-not [string]::IsNullOrWhiteSpace($sor)) {
            $reszek = $sor -split ";"
            $listaObj += [PSCustomObject]@{
                PID     = [int]$reszek[0]
                Nev     = $reszek[1]
                Statusz = $reszek[2]
            }
        }
    }
    return $listaObj
}

# 3. Segédfüggvény az adatok visszaírásához
function Save-Folyamatok ($folyamatLista) {
    $kimenet = foreach ($f in $folyamatLista) {
        "$($f.PID);$($f.Nev);$($f.Statusz)"
    }
    Set-Content -Path $aktualisFajl -Value $kimenet
}

$folyamatok = @(Get-Folyamatok)

# --- KAPCSOLÓK KEZELÉSE ---

# -start <alkalmazás neve>
if ($PSBoundParameters.ContainsKey('start')) {
    # Következő szabad PID meghatározása (legnagyobb meglévő + 1, vagy 100-tól indul)
    if ($folyamatok.Count -gt 0) {
        $ujPid = ($folyamatok.PID | Measure-Object -Maximum).Maximum + 1
    } else {
        $ujPid = 100
    }

    $ujFolyamat = [PSCustomObject]@{
        PID     = $ujPid
        Nev     = $start
        Statusz = "S"
    }
    $folyamatok += $ujFolyamat
    Save-Folyamatok $folyamatok
    Write-Host "Elinditva: $start (PID: $ujPid, Statusz: S)" -ForegroundColor Green
}

# -stop <PID>
if ($PSBoundParameters.ContainsKey('stop')) {
    $talalat = $false
    foreach ($f in $folyamatok) {
        if ($f.PID -eq $stop) {
            $f.Statusz = "T"
            $talalat = $true
        }
    }
    if ($talalat) {
        Save-Folyamatok $folyamatok
        Write-Host "A(z) $stop PID-u folyamat statusza 'T'-re valtozott." -ForegroundColor Yellow
    } else {
        Write-Host "Hiba: Nem talalhato folyamat ezzel a PID-del: $stop" -ForegroundColor Red
    }
}

# -kill <PID>
if ($PSBoundParameters.ContainsKey('kill')) {
    $eredetiDarab = $folyamatok.Count
    $folyamatok = @($folyamatok | Where-Object { $_.PID -ne $kill })
    
    if ($folyamatok.Count -lt $eredetiDarab) {
        Save-Folyamatok $folyamatok
        Write-Host "A(z) $kill PID-u folyamat torolve lett a fajlbol." -ForegroundColor Magenta
    } else {
        Write-Host "Hiba: Nem talalhato folyamat ezzel a PID-del: $kill" -ForegroundColor Red
    }
}

# -lista
if ($lista) {
    if ($folyamatok.Count -eq 0) {
        Write-Host "Nincs rogzitett folyamat az aktualis.dat fajlban."
    } else {
        $folyamatok | Format-Table -AutoSize
    }
}
