# Nạp dữ liệu mẫu + tạo user (DemoDataServer.FillAll) và ghi số bản ghi ra dist\logs\record-counts.txt.
. "$PSScriptRoot\config.ps1"
Remove-Item $CountsFile -ErrorAction SilentlyContinue
$auth = Get-AuthArgs
Invoke-1C -Mode ENTERPRISE -Arguments "/F `"$IBPath`" $auth /C `"SeedDemoData;$CountsFile`"" -LogName "seed-data"
if (-not (Test-Path $CountsFile)) { throw "Không thấy $CountsFile. Kiểm tra OnStart trong Ext\ManagedApplicationModule.bsl và DemoDataServer." }
New-Item -ItemType File -Force -Path $SeededMarker | Out-Null
Get-Content $CountsFile -Encoding UTF8
python "$Root\scripts\tools\check_solution.py" --counts "$CountsFile"
