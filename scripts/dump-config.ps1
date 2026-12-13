# Sau khi sửa trong Designer: xuất cấu hình của infobase build về src\cf (đồng bộ mã nguồn).
# Xuất ra thư mục tạm rồi đồng bộ (robocopy /MIR) để file của đối tượng đã xóa cũng bị xóa.
param([switch]$Force, [string]$IB = "")
. "$PSScriptRoot\config.ps1"
if (-not $IB) { $IB = $IBPath }
if (-not $Force) {
    $dirty = git -C $Root status --porcelain -- src/cf
    if ($dirty) { throw "src\cf có thay đổi chưa commit. Commit trước hoặc chạy với -Force." }
}
$tmp = Join-Path $DistDir "dump-tmp"
if (Test-Path $tmp) { Remove-Item $tmp -Recurse -Force }
New-Item -ItemType Directory -Force -Path $tmp | Out-Null
$auth = Get-AuthArgs
Invoke-1C -Mode DESIGNER -Arguments "/F `"$IB`" $auth /DumpConfigToFiles `"$tmp`" -Format Hierarchical" -LogName "dump-config"
robocopy $tmp $SrcDir /MIR /XF README.md ConfigDumpInfo.xml /NFL /NDL /NJH /NJS | Out-Null
if ($LASTEXITCODE -ge 8) { throw "robocopy lỗi ($LASTEXITCODE)" }
Remove-Item $tmp -Recurse -Force
Write-Host "Đã đồng bộ src\cf. Xem thay đổi: git diff --stat" -ForegroundColor Green
