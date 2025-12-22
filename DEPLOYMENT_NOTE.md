# 部署说明

## ✅ 已上传到GitHub的文件

- ✅ README.md（项目介绍）
- ✅ requirements.txt（Python依赖）
- ✅ .gitignore（Git忽略文件配置）
- ✅ app.py（Flask应用入口）
- ✅ config.py（配置文件）
- ✅ setup_database.bat（数据库部署脚本）
- ✅ models/（所有数据模型文件）
  - db.py、user.py、topic.py、selection.py、submission.py
- ✅ routes/（所有路由模块文件）
  - auth.py、topic.py、selection.py、submission.py、statistics.py
- ✅ database/（数据库脚本）
  - init.sql、add_submissions.sql、test_data.sql

## 📝 需要从本地推送的文件

由于HTML模板和静态文件数量较多（20+ 个文件），建议您从本地直接推送到GitHub：

```bash
# 1. 克隆刚创建的仓库
git clone https://github.com/ajkdfe2e2e/graduation-topic-system.git
cd graduation-topic-system

# 2. 将本地项目的templates和static目录复制到仓库目录
# Windows PowerShell:
Copy-Item -Path "G:\plan-all\managment-system\templates" -Destination . -Recurse
Copy-Item -Path "G:\plan-all\managment-system\static" -Destination . -Recurse

# 3. 提交并推送
git add templates/ static/
git commit -m "feat: 添加HTML模板和静态文件"
git push origin main
```

## 📂 需要添加的目录结构

```
templates/
├── login.html                    # 登录页面
├── index.html                    # 首页
├── admin/                        # 管理员（主任）页面
│   ├── topics.html              # 课题审核
│   ├── statistics.html          # 统计报表
│   └── index.html               # 管理员首页
├── teacher/                      # 教师页面
│   ├── topics.html              # 我的课题
│   ├── students.html            # 学生管理
│   └── index.html               # 教师首页
└── student/                      # 学生页面
    ├── topics.html              # 浏览课题
    ├── my_selection.html        # 我的选题
    └── index.html               # 学生首页

static/
├── css/
│   └── style.css                # 样式文件
└── js/
    └── common.js                # 公共JS文件
```

## 🚀 完整的本地部署步骤

### 方式一：从GitHub克隆（推荐）

```bash
# 1. 克隆仓库
git clone https://github.com/ajkdfe2e2e/graduation-topic-system.git
cd graduation-topic-system

# 2. 手动添加templates和static目录（从原项目复制）

# 3. 安装依赖
pip install -r requirements.txt

# 4. 配置数据库
# 编辑 config.py 修改数据库连接信息

# 5. 初始化数据库
mysql -u root -p < database/init.sql
mysql -u root -p graduation_topic_system < database/add_submissions.sql
mysql -u root -p < database/test_data.sql

# 6. 启动应用
python app.py
```

### 方式二：直接使用本地项目并关联GitHub

```bash
# 在您当前的项目目录（G:\plan-all\managment-system）

# 1. 初始化Git（如果还没有）
git init

# 2. 添加远程仓库
git remote add origin https://github.com/ajkdfe2e2e/graduation-topic-system.git

# 3. 拉取GitHub上的文件
git pull origin main --allow-unrelated-histories

# 4. 添加本地的所有文件
git add .

# 5. 提交
git commit -m "feat: 完整项目初始提交"

# 6. 推送到GitHub
git push -u origin main
```

## 📌 注意事项

1. **不要提交敏感信息**：
   - config.py中的数据库密码应该修改为环境变量或配置文件
   - SECRET_KEY应该在生产环境中使用更安全的随机密钥

2. **uploads目录**：
   - 该目录用于存储用户上传的文件
   - 已在.gitignore中配置忽略
   - 部署时需要确保该目录存在且有写权限

3. **flask_session目录**：
   - 用于存储Flask会话数据
   - 已在.gitignore中配置忽略
   - 应用启动时会自动创建

## 🔗 GitHub仓库地址

https://github.com/ajkdfe2e2e/graduation-topic-system

## 📧 需要帮助？

如果在部署过程中遇到任何问题，请查看README.md中的"常见问题"部分。

