# Lint BSL bằng BSL Language Server (cần Java 17+ và tools\bsl-language-server.jar).
. "$PSScriptRoot\config.ps1"
$jar = Join-Path $Root "tools\bsl-language-server.jar"
if (-not (Test-Path $jar)) { throw "Thiếu $jar. Tải từ https://github.com/1c-syntax/bsl-language-server/releases/latest" }
$out = Join-Path $LogDir "bsl"
New-Item -ItemType Directory -Force -Path $out | Out-Null
java -Xmx2g -jar $jar --analyze --srcDir $SrcDir --reporter console --reporter json --outputDir $out --configuration (Join-Path $Root ".bsl-language-server.json")
Write-Host "Báo cáo JSON: $out" -ForegroundColor Green
