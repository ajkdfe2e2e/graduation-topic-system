#!/bin/bash
# 下载第三方前端资源到本地（Linux版本）
# 解决CDN被跟踪预防阻止的问题

echo "开始下载前端资源..."

# 创建目录
mkdir -p static/vendor/bootstrap/css
mkdir -p static/vendor/bootstrap/js
mkdir -p static/vendor/bootstrap-icons/font
mkdir -p static/vendor/jquery

# 下载Bootstrap 5.1.3 CSS
echo "下载 Bootstrap CSS..."
curl -L "https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" \
  -o "static/vendor/bootstrap/css/bootstrap.min.css"

# 下载Bootstrap 5.1.3 JS
echo "下载 Bootstrap JS..."
curl -L "https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js" \
  -o "static/vendor/bootstrap/js/bootstrap.bundle.min.js"

# 下载Bootstrap Icons 1.7.2 CSS
echo "下载 Bootstrap Icons CSS..."
curl -L "https://cdn.jsdelivr.net/npm/bootstrap-icons@1.7.2/font/bootstrap-icons.css" \
  -o "static/vendor/bootstrap-icons/bootstrap-icons.css"

# 下载Bootstrap Icons 字体文件
echo "下载 Bootstrap Icons 字体..."
curl -L "https://cdn.jsdelivr.net/npm/bootstrap-icons@1.7.2/font/fonts/bootstrap-icons.woff" \
  -o "static/vendor/bootstrap-icons/font/bootstrap-icons.woff"
curl -L "https://cdn.jsdelivr.net/npm/bootstrap-icons@1.7.2/font/fonts/bootstrap-icons.woff2" \
  -o "static/vendor/bootstrap-icons/font/bootstrap-icons.woff2"

# 下载jQuery 3.6.0
echo "下载 jQuery..."
curl -L "https://code.jquery.com/jquery-3.6.0.min.js" \
  -o "static/vendor/jquery/jquery-3.6.0.min.js"

# 修复Bootstrap Icons CSS中的字体路径
echo "修复字体路径..."
sed -i 's/\.\/fonts\//\.\/font\//g' static/vendor/bootstrap-icons/bootstrap-icons.css

echo ""
echo "所有资源下载完成！"
echo "资源位置: static/vendor/"

