# 批量替换所有HTML文件中的CDN链接为本地资源
Write-Host "开始替换CDN链接..." -ForegroundColor Green

# 获取所有HTML文件
$htmlFiles = Get-ChildItem -Path "templates" -Filter "*.html" -Recurse

$replacements = @{
    # Bootstrap CSS
    'https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css' = '/static/vendor/bootstrap/css/bootstrap.min.css'
    
    # Bootstrap JS
    'https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js' = '/static/vendor/bootstrap/js/bootstrap.bundle.min.js'
    
    # Bootstrap Icons
    'https://cdn.jsdelivr.net/npm/bootstrap-icons@1.7.2/font/bootstrap-icons.css' = '/static/vendor/bootstrap-icons/bootstrap-icons.css'
    
    # jQuery
    'https://code.jquery.com/jquery-3.6.0.min.js' = '/static/vendor/jquery/jquery-3.6.0.min.js'
}

$totalFiles = 0
$totalReplacements = 0

foreach ($file in $htmlFiles) {
    $content = Get-Content $file.FullName -Raw -Encoding UTF8
    $modified = $false
    
    foreach ($old in $replacements.Keys) {
        $new = $replacements[$old]
        if ($content -match [regex]::Escape($old)) {
            $content = $content -replace [regex]::Escape($old), $new
            $modified = $true
            $totalReplacements++
            Write-Host "  替换: $($file.Name) - $old" -ForegroundColor Yellow
        }
    }
    
    if ($modified) {
        $content | Out-File -FilePath $file.FullName -Encoding UTF8 -NoNewline
        $totalFiles++
    }
}

Write-Host "`n完成！" -ForegroundColor Green
Write-Host "修改文件数: $totalFiles" -ForegroundColor Cyan
Write-Host "替换链接数: $totalReplacements" -ForegroundColor Cyan

