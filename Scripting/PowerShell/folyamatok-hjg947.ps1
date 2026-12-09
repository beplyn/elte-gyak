# Hasznalat: .\folyamat.ps1 -start nev | -stop PID | -kill PID | -lista

$parancs = $args[0]
$ertek = $args[1]

if (-not (Test-Path "aktualis.dat")) {
    Copy-Item "indulo.dat" "aktualis.dat"
}

switch ($parancs) {

    "-start" {
        $sorok = Get-Content "aktualis.dat"
        $max = 0
        foreach ($sor in $sorok) {
            $mezok = $sor.Split(";")
            $szam = [int]$mezok[0]
            if ($szam -gt $max) {
                $max = $szam
            }
        }
        $ujAzon = $max + 1

        Add-Content "aktualis.dat" "$ujAzon;$ertek;S"
        Write-Host "Elinditva: $ertek (PID: $ujAzon)"
    }

    "-stop" {
        $sorok = Get-Content "aktualis.dat"
        $ujSorok = @()
        $talalt = $false

        foreach ($sor in $sorok) {
            $mezok = $sor.Split(";")
            if ($mezok[0] -eq $ertek) {
                $talalt = $true
                if ($mezok[2] -eq "S") {
                    $sor = $mezok[0] + ";" + $mezok[1] + ";T"
                }
            }
            $ujSorok += $sor
        }

        if ($talalt) {
            Set-Content "aktualis.dat" $ujSorok
            Write-Host "Leallitva: $ertek"
        }
        else {
            Write-Host "Nincs ilyen PID: $ertek"
        }
    }

    "-kill" {
        $sorok = Get-Content "aktualis.dat"
        $ujSorok = @()
        $talalt = $false

        foreach ($sor in $sorok) {
            $mezok = $sor.Split(";")
            if ($mezok[0] -eq $ertek) {
                $talalt = $true     # ezt a sort kihagyjuk
            }
            else {
                $ujSorok += $sor
            }
        }

        if ($talalt) {
            Set-Content "aktualis.dat" $ujSorok
            Write-Host "Torolve: $ertek"
        }
        else {
            Write-Host "Nincs ilyen PID: $ertek"
        }
    }

    "-lista" {
        Write-Host "PID;NEV;STATUSZ"
        Get-Content "aktualis.dat"
    }

    default {
        Write-Host "Hasznalat: $($MyInvocation.MyCommand.Name) -start nev | -stop PID | -kill PID | -lista"
    }
}
