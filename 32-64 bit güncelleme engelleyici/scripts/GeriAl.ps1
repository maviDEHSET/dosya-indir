# Engelle.ps1 ile yapilan tum degisiklikleri geri alir.
# 2-Geri-Al-v1.bat tarafindan yonetici olarak calistirilir.
$ErrorActionPreference = 'Continue'
$Host.UI.RawUI.WindowTitle = 'GameLoop Guncelleme Engelleyici v1 - Geri Al'

$newExe = @(
    'GameLoop.exe', 'GameLoopLauncher.exe', 'GameLoopAssistant.exe', 'GameLoopAssistantToast.exe',
    'GameLoopInstaller.exe', 'GameLoopUpdate.exe', 'GameLoopService.exe', 'GameLoopDldSvr.exe',
    'GameLoopEmulator.exe', 'GameLoopVm.exe', 'GameLoopVfs.exe',
    'GLABoxSVC.exe', 'GLABoxManage.exe', 'GLABoxHeadless.exe',
    'com_tencent_gameloop_silent_update_up_client_0b614910774666bb9a9828e889169dd8.exe'
)
$ifeo = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options'
$everyone = '*S-1-1-0'

Write-Host ''
Write-Host '=== GameLoop Guncelleme Engelleyici v1 - Geri Al ===' -ForegroundColor Cyan

foreach ($n in $newExe) { Remove-Item (Join-Path $ifeo $n) -Recurse -Force -ErrorAction SilentlyContinue }

foreach ($d in "$env:ProgramFiles\Tencent\GameLoop", "$env:ProgramFiles\Tencent\GameAssist") {
    if (Test-Path $d) { icacls $d /remove:d $everyone | Out-Null }
}
icacls "$env:ProgramFiles\Tencent" /remove:d $everyone 2>$null | Out-Null

$appMarketDir = (Get-ItemProperty 'HKLM:\SOFTWARE\WOW6432Node\Tencent\MobileGamePC\AppMarket' -ErrorAction SilentlyContinue).InstallPath
if (-not $appMarketDir) { $appMarketDir = "$env:ProgramFiles\TxGameAssistant\AppMarket" }
$tupdate = Join-Path $appMarketDir 'GF186\TUpdate.exe'
if (Test-Path "$tupdate.disabled") { Move-Item "$tupdate.disabled" $tupdate -Force }

Get-NetFirewallRule -DisplayName 'GameLoop TUpdate engeli', 'GameLoop sessiz guncelleme engeli*' -ErrorAction SilentlyContinue |
    Remove-NetFirewallRule

Write-Host ''
Write-Host 'Tum degisiklikler geri alindi. GameLoop artik normal sekilde guncellenebilir.' -ForegroundColor Green
Write-Host 'Not: Guncelleme sessizdir, bildirim gostermez. GameLoop acildiginda arka planda yeni surumu kurar.'
Write-Host 'Yeni guncelleme gelmezse GameLoop''un resmi sitesinden resmi emulatoru yeniden indirin.' -ForegroundColor Yellow
Write-Host ''
Read-Host 'Kapatmak icin Enter''a basin'
