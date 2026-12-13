# Kiểm tra cú pháp module và kiểm tra cấu hình (lỗi ở đây dễ bị trừ điểm mục 6).
. "$PSScriptRoot\config.ps1"
$auth = Get-AuthArgs
Invoke-1C -Mode DESIGNER -Arguments "/F `"$IBPath`" $auth /CheckModules -ThinClient -Server" -LogName "check-modules"
Invoke-1C -Mode DESIGNER -Arguments "/F `"$IBPath`" $auth /CheckConfig -ConfigLogIntegrity -IncorrectReferences -ThinClient -Server -HandlersExistence -EmptyHandlers" -LogName "check-config"
