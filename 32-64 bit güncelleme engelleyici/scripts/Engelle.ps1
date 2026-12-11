# GameLoop 7.x (64-bit) sessiz guncellemesini engeller, eski 32-bit GameLoop (AppMarket) surumunu korur.
# 1-Guncelleme-Engelleyici-v1.bat tarafindan yonetici olarak calistirilir.
$ErrorActionPreference = 'Continue'
$Host.UI.RawUI.WindowTitle = 'GameLoop Guncelleme Engelleyici v1'

$newExe = @(
    'GameLoop.exe', 'GameLoopLauncher.exe', 'GameLoopAssistant.exe', 'GameLoopAssistantToast.exe',
    'GameLoopInstaller.exe', 'GameLoopUpdate.exe', 'GameLoopService.exe', 'GameLoopDldSvr.exe',
    'GameLoopEmulator.exe', 'GameLoopVm.exe', 'GameLoopVfs.exe',
    'GLABoxSVC.exe', 'GLABoxManage.exe', 'GLABoxHeadless.exe',
    'com_tencent_gameloop_silent_update_up_client_0b614910774666bb9a9828e889169dd8.exe'
)
$blockedDebugger = 'C:\Windows\System32\GameLoopUpdateBlocked.exe'
$ifeo = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options'
$newInstallDirs = "$env:ProgramFiles\Tencent\GameLoop", "$env:ProgramFiles\Tencent\GameAssist"
$everyone = '*S-1-1-0'
$denyRights = '(OI)(CI)(WD,AD,WEA,WA,D,DC)'

function Ok($msg)   { Write-Host "  [OK] $msg" -ForegroundColor Green }
function Warn($msg) { Write-Host "  [!]  $msg" -ForegroundColor Yellow }

Write-Host ''
Write-Host '=== GameLoop Guncelleme Engelleyici v1 ===' -ForegroundColor Cyan
Write-Host ''

$appMarketDir = (Get-ItemProperty 'HKLM:\SOFTWARE\WOW6432Node\Tencent\MobileGamePC\AppMarket' -ErrorAction SilentlyContinue).InstallPath
if (-not $appMarketDir) { $appMarketDir = "$env:ProgramFiles\TxGameAssistant\AppMarket" }
if (Test-Path "$appMarketDir\AppMarket.exe") {
    Ok "Eski GameLoop bulundu: $appMarketDir"
} else {
    Warn 'Eski GameLoop (AppMarket) bulunamadi. Engelleme yine de uygulanacak.'
}

Write-Host '1) GameLoop surecleri kapatiliyor'
$names = ($newExe + 'TUpdate.exe' + 'AppMarket.exe') | ForEach-Object { [IO.Path]::GetFileNameWithoutExtension($_) }
Get-Process -Name $names -ErrorAction SilentlyContinue | Stop-Process -Force
Ok 'Tamam'

Write-Host '2) Yeni surumun calismasi engelleniyor'
foreach ($n in $newExe) {
    $k = Join-Path $ifeo $n
    New-Item -Path $k -Force | Out-Null
    Set-ItemProperty -Path $k -Name Debugger -Value $blockedDebugger
}
Ok "$($newExe.Count) dosya engellendi"

Write-Host '3) Yeni surumun servisi kaldiriliyor'
if (Get-Service GameLoopService -ErrorAction SilentlyContinue) {
    sc.exe stop GameLoopService | Out-Null
    sc.exe delete GameLoopService | Out-Null
    Ok 'GameLoopService silindi'
} else {
    Ok 'Servis yok'
}

Write-Host '4) Yeni surumun kurulum klasoru kilitleniyor'
foreach ($d in $newInstallDirs) {
    if (Test-Path $d) { icacls $d /remove:d $everyone | Out-Null }
    New-Item -Path $d -ItemType Directory -Force | Out-Null
    icacls $d /deny "${everyone}:$denyRights" | Out-Null
    Ok "Kilitlendi: $d"
}

Write-Host '5) Eski surumun kendi guncelleyicisi kapatiliyor'
$tupdate = Join-Path $appMarketDir 'GF186\TUpdate.exe'
if (Test-Path $tupdate) {
    Move-Item $tupdate "$tupdate.disabled" -Force
    Ok 'TUpdate.exe devre disi'
} elseif (Test-Path "$tupdate.disabled") {
    Ok 'TUpdate.exe zaten devre disi'
} else {
    Warn 'TUpdate.exe bulunamadi'
}
$rule = 'GameLoop TUpdate engeli'
Get-NetFirewallRule -DisplayName $rule -ErrorAction SilentlyContinue | Remove-NetFirewallRule
New-NetFirewallRule -DisplayName $rule -Direction Outbound -Program $tupdate -Action Block | Out-Null
Ok 'Guvenlik duvari kurali eklendi'

Write-Host ''
Write-Host '=== TAMAMLANDI ===' -ForegroundColor Cyan
Write-Host 'Artik GameLoop''u acabilirsiniz. Yeni surum kurulmayacak.'
Write-Host 'Geri almak icin: 2-Geri-Al-v1.bat'
Write-Host ''
Read-Host 'Kapatmak icin Enter''a basin'
