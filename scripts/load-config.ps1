# Nạp src\cf (XML) vào infobase và cập nhật cấu hình cơ sở dữ liệu.
. "$PSScriptRoot\config.ps1"
if (-not (Test-Path "$SrcDir\Configuration.xml")) { throw "Chưa có src\cf\Configuration.xml" }
if (-not (Test-Path $IBPath)) { & "$PSScriptRoot\create-ib.ps1" }
$auth = Get-AuthArgs
Invoke-1C -Mode DESIGNER -Arguments "/F `"$IBPath`" $auth /LoadConfigFromFiles `"$SrcDir`" /UpdateDBCfg" -LogName "load-config"
