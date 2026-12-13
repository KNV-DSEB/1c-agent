# Xuất cấu hình của infobase MẪU (tạo bằng tay theo docs/cai-dat-1c.md) ra reference/samples/cf.
param([Parameter(Mandatory)] [string]$SampleIB, [string]$User = "", [string]$Password = "")
. "$PSScriptRoot\config.ps1"
$out = Join-Path $Root "reference\samples\cf"
if (Test-Path $out) { Remove-Item $out -Recurse -Force }
New-Item -ItemType Directory -Force -Path $out | Out-Null
$auth = if ($User) { "/N `"$User`" /P `"$Password`"" } else { "" }
Invoke-1C -Mode DESIGNER -Arguments "/F `"$SampleIB`" $auth /DumpConfigToFiles `"$out`" -Format Hierarchical" -LogName "export-samples"
Write-Host "Đã xuất mẫu vào $out. Kiểm tra có đủ: SampleCatalog, SampleDocument, SampleInfoRegister, SampleAccumRegister, SampleReport, SampleRole, FullRights, SampleCommonModule."
