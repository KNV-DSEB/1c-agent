# Khôi phục file .dt vào một infobase trống (như BTC sẽ làm) và đếm lại bản ghi, user.
param([string]$Dt = "")
. "$PSScriptRoot\config.ps1"
if (-not $Dt) { $Dt = $DtFile }
$vib = Join-Path $DistDir "verify-ib"
if (Test-Path $vib) { Remove-Item $vib -Recurse -Force }
Invoke-1C -Mode CREATEINFOBASE -Arguments "File=`"$vib`"" -LogName "verify-create"
Invoke-1C -Mode DESIGNER -Arguments "/F `"$vib`" /RestoreIB `"$Dt`"" -LogName "verify-restore"
$counts = Join-Path $LogDir "verify-record-counts.txt"
Invoke-1C -Mode ENTERPRISE -Arguments "/F `"$vib`" /N `"$AdminUser`" /P `"`" /C `"RecordCounts;$counts`"" -LogName "verify-counts"
Get-Content $counts -Encoding UTF8
python "$Root\scripts\tools\check_solution.py" --counts "$counts"
Write-Host "Mở thử bằng tay: 1C Launcher -> Add -> existing infobase -> $vib, đăng nhập lần lượt từng tài khoản." -ForegroundColor Cyan
