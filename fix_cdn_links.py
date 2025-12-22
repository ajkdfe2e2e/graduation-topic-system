# -*- coding: utf-8 -*-
"""批量替换HTML文件中的CDN链接为本地资源"""
import os
import glob

# CDN链接替换映射
replacements = {
    'https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css': '/static/vendor/bootstrap/css/bootstrap.min.css',
    'https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js': '/static/vendor/bootstrap/js/bootstrap.bundle.min.js',
    'https://cdn.jsdelivr.net/npm/bootstrap-icons@1.7.2/font/bootstrap-icons.css': '/static/vendor/bootstrap-icons/bootstrap-icons.css',
    'https://code.jquery.com/jquery-3.6.0.min.js': '/static/vendor/jquery/jquery-3.6.0.min.js',
}

def fix_cdn_links():
    """批量替换所有HTML文件中的CDN链接"""
    html_files = glob.glob('templates/**/*.html', recursive=True)
    
    total_files = 0
    total_replacements = 0
    
    for file_path in html_files:
        try:
            with open(file_path, 'r', encoding='utf-8') as f:
                content = f.read()
            
            original_content = content
            
            # 执行替换
            for old_url, new_url in replacements.items():
                if old_url in content:
                    content = content.replace(old_url, new_url)
                    total_replacements += 1
                    print(f'  OK {os.path.basename(file_path)}: {old_url[:50]}...')
            
            # 如果内容有变化，写回文件
            if content != original_content:
                with open(file_path, 'w', encoding='utf-8') as f:
                    f.write(content)
                total_files += 1
                
        except Exception as e:
            print(f'  ERROR {file_path}: {e}')
    
    print(f'\n完成！')
    print(f'修改文件数: {total_files}')
    print(f'替换链接数: {total_replacements}')

if __name__ == '__main__':
    print('开始替换CDN链接...\n')
    fix_cdn_links()

