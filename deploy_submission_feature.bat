@echo off
REM 学生提交与教师批改功能部署脚本 (Windows)
REM 使用方法: deploy_submission_feature.bat

echo ==========================================
echo    毕业设计系统 - 提交批改功能部署
echo ==========================================
echo.

REM 1. 创建上传目录
echo 步骤 1/3: 创建文件上传目录...
if not exist "uploads\submissions" (
    mkdir uploads\submissions
    echo √ 目录创建成功: uploads\submissions\
) else (
    echo √ 目录已存在: uploads\submissions\
)
echo.

REM 2. 提示执行数据库迁移
echo 步骤 2/3: 执行数据库迁移...
echo 请在新的命令行窗口中执行以下命令:
echo.
echo Get-Content database\add_submissions.sql ^| mysql -u root -p你的密码 graduation_topic_system
echo.
echo 或者登录 MySQL 后执行:
echo   USE graduation_topic_system;
echo   source database/add_submissions.sql;
echo.
pause

REM 3. 验证部署
echo.
echo 步骤 3/3: 验证部署...
if exist "uploads\submissions" (
    echo √ 上传目录存在
) else (
    echo × 上传目录不存在
    exit /b 1
)

echo.
echo ==========================================
echo            部署完成！
echo ==========================================
echo.
echo 下一步:
echo 1. 重启 Flask 应用: python app.py
echo 2. 访问系统进行测试
echo 3. 查看详细使用指南: SUBMISSION_FEATURE_GUIDE.md
echo.
echo 测试账号:
echo   学生: student1 / 123456
echo   教师: teacher1 / 123456
echo.
pause









