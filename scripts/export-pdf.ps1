# report\thuyet-minh.md -> dist\thuyet-minh.docx (pandoc, Times New Roman) -> PDF (Word, dự phòng LibreOffice).
param([string]$Source = "")
. "$PSScriptRoot\config.ps1"
if (-not $Source) { $Source = Join-Path $Root "report\thuyet-minh.md" }
$docx = Join-Path $DistDir ("{0}_{1}_ThuyetMinh.docx" -f $TeamName, $SolutionName)
$pdf  = [IO.Path]::ChangeExtension($docx, ".pdf")
$ref  = Join-Path $Root "report\template\reference.docx"
Push-Location (Join-Path $Root "report")
try {
    pandoc $Source -o $docx --reference-doc $ref --toc --toc-depth 2 --number-sections --resource-path "." -M lang=vi-VN
    if ($LASTEXITCODE -ne 0) { throw "pandoc lỗi" }
} finally { Pop-Location }
try {
    $word = New-Object -ComObject Word.Application
    $word.Visible = $false
    $doc = $word.Documents.Open($docx)
    $doc.TablesOfContents | ForEach-Object { $_.Update() }
    $doc.SaveAs([ref]$pdf, [ref]17)   # 17 = wdFormatPDF
    $doc.Close(); $word.Quit()
} catch {
    Write-Host "Không dùng được Word ($_), thử LibreOffice..." -ForegroundColor Yellow
    # Bộ cài LibreOffice không thêm vào PATH; soffice.com (không phải .exe) để PowerShell đợi chuyển đổi xong
    $soffice = Join-Path $env:ProgramFiles "LibreOffice\program\soffice.com"
    if (-not (Test-Path $soffice)) { throw "Không thấy $soffice. Cài Word hoặc LibreOffice." }
    if (Test-Path $pdf) { Remove-Item $pdf }
    # Python đi kèm LibreOffice cập nhật mục lục rồi xuất PDF; --convert-to để mục lục rỗng nên chỉ dùng dự phòng
    $loPython = Join-Path $env:ProgramFiles "LibreOffice\program\python.exe"
    if (Test-Path $loPython) { & $loPython (Join-Path $PSScriptRoot "tools\lo_pdf_with_toc.py") $docx $pdf }
    if (-not (Test-Path $pdf)) { & $soffice --headless --convert-to pdf --outdir $DistDir $docx }
    if (-not (Test-Path $pdf)) { throw "LibreOffice không tạo được $pdf" }
}
Write-Host "PDF: $pdf (mở và kiểm tra font tiếng Việt, mục lục, ảnh)" -ForegroundColor Green
