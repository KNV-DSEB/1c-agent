# Xuất infobase build ra file .dt nộp bài.
. "$PSScriptRoot\config.ps1"
Remove-Item $DtFile -ErrorAction SilentlyContinue
$auth = Get-AuthArgs
Invoke-1C -Mode DESIGNER -Arguments "/F `"$IBPath`" $auth /DumpIB `"$DtFile`"" -LogName "dump-dt"
$size = [math]::Round((Get-Item $DtFile).Length / 1MB, 2)
Write-Host "Đã tạo $DtFile ($size MB), nền tảng $(Get-PlatformVersion (Find-Platform))" -ForegroundColor Green
