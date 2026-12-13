# Tạo infobase dạng file MỚI tại dist\ib (xóa bản cũ).
. "$PSScriptRoot\config.ps1"
if (Test-Path $IBPath) {
    if (-not ((Resolve-Path $IBPath).Path.StartsWith((Resolve-Path $DistDir).Path))) { throw "IBPath phải nằm trong dist\" }
    Remove-Item $IBPath -Recurse -Force
}
Invoke-1C -Mode CREATEINFOBASE -Arguments "File=`"$IBPath`"" -LogName "create-ib"
