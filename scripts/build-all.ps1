# Build đầy đủ từ số 0: kiểm tra XML -> tạo IB mới -> nạp cấu hình -> kiểm tra -> dữ liệu mẫu + user -> .dt
param([switch]$SkipChecks)
. "$PSScriptRoot\config.ps1"
$sw = [Diagnostics.Stopwatch]::StartNew()

python "$Root\scripts\tools\check_solution.py" --counts "$LogDir\none.txt"
if ($LASTEXITCODE -ne 0) { Write-Host "check_solution.py còn LỖI (xem trên). Vẫn thử build để xem lỗi nền tảng." -ForegroundColor Yellow }

& "$PSScriptRoot\create-ib.ps1"
& "$PSScriptRoot\load-config.ps1"
if (-not $SkipChecks) { & "$PSScriptRoot\check-config.ps1" }
& "$PSScriptRoot\seed-data.ps1"
& "$PSScriptRoot\dump-dt.ps1"

Write-Host ("Build xong sau {0:n0} giây. File nộp: {1}" -f $sw.Elapsed.TotalSeconds, $DtFile) -ForegroundColor Green
