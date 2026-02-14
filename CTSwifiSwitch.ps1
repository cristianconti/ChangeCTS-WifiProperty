# Verifica privilegi Amministratore
if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "ERRORE: Esegui come AMMINISTRATORE." -ForegroundColor Red
    pause ; exit
}

$Keyword = "CtsToItself"
$AdapterFilter = "*Wi-Fi*"

# 1. Recupero stato attuale della scheda Intel AX211
$prop = Get-NetAdapterAdvancedProperty -Name $AdapterFilter | Where-Object { $_.RegistryKeyword -eq $Keyword }

if ($null -eq $prop) {
    Write-Host "Proprietà '$Keyword' non trovata." -ForegroundColor Red
    pause ; exit
}

# 2. Logica Toggle (Inversione 0 <-> 1)
if ($prop.RegistryValue -eq "0") {
    $newValue = "1"
    $statusText = "CTS-to-self attivato"
} else {
    $newValue = "0"
    $statusText = "Attivato RTS/CTS"
}

# 3. Applicazione della modifica
Write-Host "Stato attuale: $($prop.DisplayValue)" -ForegroundColor White
Write-Host "Cambio in corso verso: $statusText..." -ForegroundColor Cyan

Set-NetAdapterAdvancedProperty -Name $AdapterFilter -RegistryKeyword $Keyword -RegistryValue $newValue

# 4. Notifica sonora e visiva
[console]::Beep(800, 250) # Segnale acustico: frequenza 800Hz, durata 250ms

# Creazione notifica Windows (Balloon Tip)
Add-Type -AssemblyName System.Windows.Forms
$notification = New-Object System.Windows.Forms.NotifyIcon
$notification.Icon = [System.Drawing.SystemIcons]::Information
$notification.BalloonTipTitle = "Wi-Fi Intel AX211"
$notification.BalloonTipText = "Modalità cambiata in: $statusText"
$notification.Visible = $true
$notification.ShowBalloonTip(3000)

Write-Host "OPERAZIONE COMPLETATA CON SUCCESSO!" -ForegroundColor Green

# Pulizia: aspetta un istante e rimuove l'icona dalla tray
Start-Sleep -Seconds 2
$notification.Dispose()