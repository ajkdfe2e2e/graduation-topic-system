@echo off
chcp 65001 >nul
echo.
echo ========================================
echo    创建submissions表
echo ========================================
echo.
echo 请输入MySQL root密码后按回车：
echo.
mysql -u root -p graduation_topic_system < database\add_submissions.sql
echo.
if %errorlevel% == 0 (
    echo [成功] submissions表创建成功！
) else (
    echo [失败] 数据库执行失败，请检查MySQL连接
)
echo.
pause









