# Cấu hình chung cho mọi script build. Các script khác dot-source file này:  . "$PSScriptRoot\config.ps1"
# Chỉ sửa ở đây.

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $PSScriptRoot

# Đường dẫn 1cv8.exe (hoặc 1cv8t.exe của bản học tập). Để trống = tự tìm bản mới nhất.
$Platform = ""

# Tên đội và giải pháp, dùng đặt tên file nộp (không dấu, không khoảng trắng)
$TeamName     = "TenDoi"
$SolutionName = "GiaiPhap1C"

# Tài khoản quản trị do DemoDataServer.CreateUsers() tạo (không mật khẩu)
$AdminUser = "Admin"

$SrcDir   = Join-Path $Root "src\cf"
$DistDir  = Join-Path $Root "dist"
$IBPath   = Join-Path $DistDir "ib"            # infobase build (dạng file), tạo lại mỗi lần build-all
$LogDir   = Join-Path $DistDir "logs"
$DtFile   = Join-Path $DistDir ("{0}_{1}.dt" -f $TeamName, $SolutionName)
$CountsFile = Join-Path $LogDir "record-counts.txt"
$SeededMarker = Join-Path $IBPath ".seeded"    # có file này = IB đã có user, phải đăng nhập bằng $AdminUser

New-Item -ItemType Directory -Force -Path $LogDir | Out-Null

function Find-Platform {
    if ($Platform -and (Test-Path $Platform)) { return $Platform }
    $roots = @("$env:ProgramFiles\1cv8", "${env:ProgramFiles(x86)}\1cv8", "$env:ProgramFiles\1cv8t", "${env:ProgramFiles(x86)}\1cv8t")
    $found = @()
    foreach ($r in $roots) {
        if (-not (Test-Path $r)) { continue }
        Get-ChildItem $r -Directory | Where-Object { $_.Name -match '^\d+\.\d+\.\d+\.\d+$' } | ForEach-Object {
            foreach ($exe in @("1cv8.exe", "1cv8t.exe")) {
                $p = Join-Path $_.FullName "bin\$exe"
                if (Test-Path $p) { $found += [pscustomobject]@{ Version = [version]$_.Name; Path = $p } }
            }
        }
    }
    if (-not $found) { throw "Không tìm thấy 1cv8.exe/1cv8t.exe. Cài nền tảng hoặc đặt `$Platform trong scripts/config.ps1" }
    return ($found | Sort-Object Version -Descending | Select-Object -First 1).Path
}

function Get-PlatformVersion([string]$exe) {
    return Split-Path (Split-Path (Split-Path $exe -Parent) -Parent) -Leaf
}

function Get-AuthArgs {
    # Trước khi nạp dữ liệu mẫu, IB chưa có user nên không truyền /N.
    if (Test-Path $SeededMarker) { return "/N `"$AdminUser`" /P `"`"" }
    return ""
}

# Chạy 1C với một chuỗi tham số; ghi log qua /Out, kiểm tra kết quả qua /DumpResult.
function Invoke-1C {
    param(
        [Parameter(Mandatory)] [ValidateSet("DESIGNER", "ENTERPRISE", "CREATEINFOBASE")] [string]$Mode,
        [Parameter(Mandatory)] [string]$Arguments,
        [Parameter(Mandatory)] [string]$LogName
    )
    $exe = Find-Platform
    $log = Join-Path $LogDir "$LogName.log"
    $result = Join-Path $LogDir "$LogName.result"
    Remove-Item $log, $result -ErrorAction SilentlyContinue
    $common = "/Out `"$log`" /DisableStartupDialogs"
    if ($Mode -eq "DESIGNER") { $common += " /DumpResult `"$result`"" }
    if ($Mode -eq "ENTERPRISE") { $common += " /DisableStartupMessages" }
    $all = "$Mode $Arguments $common"
    Write-Host ">> $exe $all" -ForegroundColor Cyan
    $p = Start-Process -FilePath $exe -ArgumentList $all -PassThru -WindowStyle Hidden
    $null = $p.Handle  # giữ handle để ExitCode có giá trị trên Windows PowerShell 5.1
    if (-not $p.WaitForExit(900000)) {
        $p.Kill()
        throw "1C quá thời gian: $LogName"
    }
    $text = ""
    if (Test-Path $log) { $text = Get-Content $log -Raw -ErrorAction SilentlyContinue }
    if ($text) { Write-Host $text }
    $code = $p.ExitCode
    if (Test-Path $result) {
        $r = (Get-Content $result -Raw).Trim()
        if ($r -ne "0") { $code = [int]$r }
    }
    if ($code -ne 0) { throw "1C ($LogName) kết thúc với mã $code. Xem $log" }
    Write-Host "OK: $LogName" -ForegroundColor Green
}
