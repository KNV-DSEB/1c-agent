# Kiểm tra môi trường: nền tảng 1C (>= 8.3.22), chế độ dòng lệnh, Python, Java, pandoc, Word, mẫu XML.
. "$PSScriptRoot\config.ps1"
$ErrorActionPreference = "Continue"

function Show($ok, $msg) { if ($ok) { Write-Host "[OK]   $msg" -ForegroundColor Green } else { Write-Host "[THIẾU] $msg" -ForegroundColor Yellow } }

try {
    $exe = Find-Platform
    $ver = Get-PlatformVersion $exe
    $isTraining = $exe -like "*1cv8t*"
    Show ([version]$ver -ge [version]"8.3.22.0") "Nền tảng $ver tại $exe$(if ($isTraining) {' (bản học tập)'})"
    if ([version]$ver -lt [version]"8.3.22.0") { Write-Host "       Đề yêu cầu 8.3.22 trở lên." -ForegroundColor Red }

    # Thử chế độ dòng lệnh: tạo một infobase tạm
    $tmp = Join-Path $DistDir "check-ib"
    if (Test-Path $tmp) { Remove-Item $tmp -Recurse -Force }
    try {
        Invoke-1C -Mode CREATEINFOBASE -Arguments "File=`"$tmp`"" -LogName "check-createinfobase"
        Invoke-1C -Mode DESIGNER -Arguments "/F `"$tmp`" /DumpIB `"$DistDir\check.dt`"" -LogName "check-dumpib"
        Show (Test-Path "$DistDir\check.dt") "Chế độ dòng lệnh: tạo infobase và xuất .dt chạy được"
    } catch {
        Show $false "Chế độ dòng lệnh lỗi: $_. Nếu là bản học tập, có thể phải làm thủ công trong Designer."
    } finally {
        Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
        Remove-Item "$DistDir\check.dt" -ErrorAction SilentlyContinue
    }
} catch { Show $false "$_" }

Show ([bool](Get-Command python -ErrorAction SilentlyContinue)) "Python (cho scripts/tools)"
Show ([bool](Get-Command git -ErrorAction SilentlyContinue)) "Git"
Show ([bool](Get-Command java -ErrorAction SilentlyContinue)) "Java 17+ (cho BSL Language Server, tùy chọn)"
Show (Test-Path "$Root\tools\bsl-language-server.jar") "tools\bsl-language-server.jar (tùy chọn)"
Show ([bool](Get-Command pandoc -ErrorAction SilentlyContinue)) "pandoc (xuất PDF)"
$word = $false; try { $w = New-Object -ComObject Word.Application; $w.Quit(); $word = $true } catch {}
Show $word "Microsoft Word (Word -> PDF; nếu thiếu sẽ dùng LibreOffice)"
Show (Test-Path "$Root\reference\samples\cf\Configuration.xml") "Mẫu XML reference\samples\cf (docs/cai-dat-1c.md mục 3)"
Show (Test-Path "$SrcDir\Configuration.xml") "Cấu hình src\cf (python scripts/tools/init_src.py)"
