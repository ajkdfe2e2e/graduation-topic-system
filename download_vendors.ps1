# 下载第三方前端资源到本地
# 解决CDN被跟踪预防阻止的问题

Write-Host "开始下载前端资源..." -ForegroundColor Green

# 创建目录
$dirs = @(
    "static/vendor/bootstrap/css",
    "static/vendor/bootstrap/js",
    "static/vendor/bootstrap-icons/font",
    "static/vendor/jquery"
)

foreach ($dir in $dirs) {
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
}

# 下载Bootstrap 5.1.3 CSS
Write-Host "下载 Bootstrap CSS..." -ForegroundColor Yellow
Invoke-WebRequest -Uri "https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" -OutFile "static/vendor/bootstrap/css/bootstrap.min.css"

# 下载Bootstrap 5.1.3 JS
Write-Host "下载 Bootstrap JS..." -ForegroundColor Yellow
Invoke-WebRequest -Uri "https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js" -OutFile "static/vendor/bootstrap/js/bootstrap.bundle.min.js"

# 下载Bootstrap Icons 1.7.2 CSS
Write-Host "下载 Bootstrap Icons CSS..." -ForegroundColor Yellow
Invoke-WebRequest -Uri "https://cdn.jsdelivr.net/npm/bootstrap-icons@1.7.2/font/bootstrap-icons.css" -OutFile "static/vendor/bootstrap-icons/bootstrap-icons.css"

# 下载Bootstrap Icons 字体文件
Write-Host "下载 Bootstrap Icons 字体..." -ForegroundColor Yellow
$iconFonts = @(
    "https://cdn.jsdelivr.net/npm/bootstrap-icons@1.7.2/font/fonts/bootstrap-icons.woff",
    "https://cdn.jsdelivr.net/npm/bootstrap-icons@1.7.2/font/fonts/bootstrap-icons.woff2"
)

foreach ($font in $iconFonts) {
    $fileName = Split-Path $font -Leaf
    Invoke-WebRequest -Uri $font -OutFile "static/vendor/bootstrap-icons/font/$fileName"
}

# 下载jQuery 3.6.0
Write-Host "下载 jQuery..." -ForegroundColor Yellow
Invoke-WebRequest -Uri "https://code.jquery.com/jquery-3.6.0.min.js" -OutFile "static/vendor/jquery/jquery-3.6.0.min.js"

Write-Host "`n所有资源下载完成！" -ForegroundColor Green
Write-Host "资源位置: static/vendor/" -ForegroundColor Cyan

