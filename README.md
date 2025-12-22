# 毕业设计选题管理系统

一个功能完整的毕业设计选题管理系统，支持教师提交课题、教研室主任审核、学生选题、作品提交、教师批改等完整流程。

## ✨ 功能特性

### 三种用户角色

#### 1. 教研室主任
- 审核本教研室教师提交的课题
- 查看课题和选题统计报表

#### 2. 教师
- 提交和编辑毕业设计课题
- 查看预选自己课题的学生
- 确认或拒绝学生选题
- 批改学生提交的作品（分数+评语）
- 下载学生作品文件

#### 3. 学生
- 浏览所有已通过审核的课题
- 选择课题（每个学生只能选择一个）
- 提交毕业设计作品（支持多种文件格式）
- 查看批改结果（分数和评语）
- 退选课题并重新选择

## 🛠️ 技术栈

- **后端**: Python 3.8+ + Flask 2.x
- **数据库**: MySQL 8.0
- **前端**: HTML5 + Bootstrap 5 + jQuery 3.x

## 🚀 快速开始

### 1. 环境准备

确保已安装以下软件：
- Python 3.8 或更高版本
- MySQL 8.0 或更高版本
- pip (Python包管理器)

### 2. 安装依赖

```bash
pip install -r requirements.txt
```

### 3. 配置数据库

#### 创建数据库

```bash
# Windows PowerShell
Get-Content database\init.sql | mysql -u root -p你的密码

# Linux/Mac
mysql -u root -p < database/init.sql
```

#### 创建提交功能表

```bash
# Windows PowerShell
Get-Content database\add_submissions.sql -Encoding UTF8 | mysql -u root -p你的密码 graduation_topic_system

# Linux/Mac
mysql -u root -p graduation_topic_system < database/add_submissions.sql
```

#### 插入测试数据

```bash
# Windows PowerShell
Get-Content database\test_data.sql -Encoding UTF8 | mysql -u root -p你的密码 --default-character-set=utf8mb4

# Linux/Mac
mysql -u root -p < database/test_data.sql
```

#### 修改配置文件

编辑 `config.py` 文件，修改数据库连接信息：

```python
DB_HOST = 'localhost'
DB_PORT = 3306
DB_USER = 'root'
DB_PASSWORD = 'your-password'  # 修改为你的MySQL密码
DB_NAME = 'graduation_topic_system'
```

### 4. 启动应用

```bash
python app.py
```

启动成功后，在浏览器中访问：`http://localhost:5000`

## 👥 测试账号

| 角色 | 用户名 | 密码 | 说明 |
|------|--------|------|------|
| 教研室主任 | admin | admin123 | 计算机科学与技术教研室主任 |
| 教师 | teacher1 | 123456 | 李老师 |
| 教师 | teacher2 | 123456 | 王老师 |
| 学生 | student1 | 123456 | 张三 |
| 学生 | student2 | 123456 | 李四 |

## 📖 完整使用流程

### 1. 教师提交课题
1. 使用教师账号登录（如：teacher1 / 123456）
2. 点击"我的课题"菜单
3. 点击"添加课题"按钮
4. 填写课题名称、描述和可选学生数
5. 提交后，课题状态为"待审核"

### 2. 主任审核课题
1. 使用主任账号登录（admin / admin123）
2. 点击"课题审核"菜单
3. 在待审核列表中，点击"通过"或"驳回"按钮
4. 通过后的课题学生才能看到并选择

### 3. 学生选择课题
1. 使用学生账号登录（如：student1 / 123456）
2. 点击"浏览课题"菜单
3. 查看所有已通过审核的课题
4. 点击"选择此课题"按钮
5. 选题后状态为"待确认"

### 4. 教师确认学生
1. 教师登录后，点击"学生管理"菜单
2. 查看所有预选自己课题的学生
3. 可以选择"确认"或"拒绝"学生
4. 确认后，学生选题状态变为"已确认"

### 5. 学生提交作品
1. 学生进入"我的选题"页面
2. 在选题被确认后，会显示提交作品区域
3. 上传文件（支持doc、docx、pdf、zip等格式，最大50MB）
4. 可以查看提交历史

### 6. 教师批改作品
1. 教师进入"学生管理"页面
2. 看到学生的提交状态
3. 点击"批改"按钮
4. 下载学生作品查看
5. 输入分数（0-100）和评语
6. 提交批改

### 7. 学生查看批改结果
1. 学生进入"我的选题"页面
2. 在提交历史中查看批改分数和评语

### 8. 学生退选课题
1. 学生在"我的选题"页面
2. 点击"退选课题"按钮
3. 确认后清除所有数据（包括提交记录、批改记录）
4. 可以重新选择其他课题

## 📁 项目结构

```
graduation-topic-system/
├── app.py                 # Flask应用入口
├── config.py              # 配置文件
├── requirements.txt       # Python依赖
├── setup_database.bat     # 数据库自动部署脚本
├── models/                # 数据模型
│   ├── db.py             # 数据库连接
│   ├── user.py           # 用户模型
│   ├── topic.py          # 课题模型
│   ├── selection.py      # 选题模型
│   └── submission.py     # 提交模型
├── routes/                # 路由模块
│   ├── auth.py           # 认证路由
│   ├── topic.py          # 课题路由
│   ├── selection.py      # 选题路由
│   ├── submission.py     # 提交路由
│   └── statistics.py     # 统计路由
├── templates/             # HTML模板
│   ├── admin/            # 主任端页面
│   ├── teacher/          # 教师端页面
│   ├── student/          # 学生端页面
│   └── login.html        # 登录页面
├── static/                # 静态资源
│   ├── css/              # 样式文件
│   └── js/               # JavaScript文件
└── database/              # 数据库脚本
    ├── init.sql          # 初始化脚本
    ├── add_submissions.sql # 提交功能表
    └── test_data.sql     # 测试数据
```

## 🔐 安全特性

- 密码MD5加密存储
- Session会话管理
- 角色权限控制
- 文件类型和大小限制
- 文件名安全处理（防止路径穿越）
- SQL注入防护

## 🎯 核心功能亮点

### 提交与批改功能
- ✅ 学生可在选题确认后提交作品
- ✅ 支持多次提交（保留历史记录）
- ✅ 教师可在线批改并给出分数和评语
- ✅ 学生可查看批改结果
- ✅ 自动文件管理和安全存储

### 退选与重选功能
- ✅ 学生可退选已确认的课题
- ✅ 退选时自动清除所有相关数据
- ✅ 二次确认机制保护重要操作
- ✅ 支持重新选择任意课题

### 界面优化
- ✅ 功能集成到主流程（减少页面跳转）
- ✅ 响应式设计（支持移动端）
- ✅ 直观的状态显示
- ✅ 友好的操作提示

## 📊 数据库表结构

- **departments** - 教研室表
- **users** - 用户表（学生、教师、主任）
- **topics** - 课题表
- **selections** - 选题表
- **submissions** - 作品提交表

## 🔧 配置说明

### 文件上传配置
- 上传目录：`uploads/submissions/`
- 最大文件大小：50MB
- 支持格式：doc、docx、pdf、zip、rar、7z、txt、ppt、pptx

### Session配置
- Cookie名称：graduation_session
- 过期时间：1小时
- HttpOnly：开启

## 📝 开发说明

### 添加新功能
1. 在 `models/` 目录添加数据模型
2. 在 `routes/` 目录添加路由
3. 在 `app.py` 注册蓝图
4. 在 `templates/` 添加页面模板

### 数据库迁移
1. 在 `database/` 目录创建SQL脚本
2. 执行脚本更新数据库
3. 更新相关模型类

## 🐛 常见问题

### 1. 数据库连接失败
- 检查MySQL服务是否启动
- 验证 `config.py` 中的数据库配置
- 确认数据库已创建

### 2. 文件上传失败
- 检查 `uploads/submissions/` 目录是否存在
- 验证文件大小是否超过50MB
- 检查文件格式是否支持

### 3. 中文显示乱码
- 确保数据库字符集为utf8mb4
- 检查SQL文件编码为UTF-8

## 📄 许可证

MIT License

## 👨‍💻 作者

yangbowen - 南阳理工学院 软件工程专业

## 🙏 致谢

感谢所有为这个项目贡献代码和建议的人！







