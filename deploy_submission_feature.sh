#!/bin/bash
# 学生提交与教师批改功能部署脚本
# 使用方法: bash deploy_submission_feature.sh

echo "=========================================="
echo "   毕业设计系统 - 提交批改功能部署"
echo "=========================================="
echo ""

# 1. 创建上传目录
echo "步骤 1/3: 创建文件上传目录..."
mkdir -p uploads/submissions
chmod 755 uploads/submissions
echo "✓ 目录创建成功: uploads/submissions/"
echo ""

# 2. 执行数据库迁移
echo "步骤 2/3: 执行数据库迁移..."
echo "请输入 MySQL root 密码："
read -s DB_PASSWORD

mysql -u root -p"$DB_PASSWORD" graduation_topic_system < database/add_submissions.sql

if [ $? -eq 0 ]; then
    echo "✓ 数据库表创建成功: submissions"
else
    echo "✗ 数据库迁移失败，请检查密码或手动执行:"
    echo "  mysql -u root -p graduation_topic_system < database/add_submissions.sql"
    exit 1
fi
echo ""

# 3. 验证部署
echo "步骤 3/3: 验证部署..."
if [ -d "uploads/submissions" ]; then
    echo "✓ 上传目录存在"
else
    echo "✗ 上传目录不存在"
    exit 1
fi

echo ""
echo "=========================================="
echo "           部署完成！"
echo "=========================================="
echo ""
echo "下一步："
echo "1. 重启 Flask 应用: python app.py"
echo "2. 访问系统进行测试"
echo "3. 查看详细使用指南: SUBMISSION_FEATURE_GUIDE.md"
echo ""
echo "测试账号："
echo "  学生: student1 / 123456"
echo "  教师: teacher1 / 123456"
echo ""









