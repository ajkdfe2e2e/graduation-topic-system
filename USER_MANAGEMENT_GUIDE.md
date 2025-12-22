# 用户管理功能指南

## 📋 功能概述

超级管理员现在可以对系统中的所有用户进行完整的增删改查操作。

---

## 🎯 访问方式

### 登录账号
- **用户名**: `superadmin`
- **密码**: `admin123`
- **角色**: 超级管理员

### 访问路径
1. 使用 `superadmin` 登录系统
2. 在首页导航菜单中选择 **「用户管理」**
3. 或直接访问: `http://localhost:5000/admin/users.html`

---

## ✨ 核心功能

### 1️⃣ 查看用户列表

**显示字段**:
| 字段 | 说明 |
|------|------|
| ID | 用户唯一标识 |
| 用户名 | 登录账号 |
| 真实姓名 | 用户真实姓名 |
| 角色 | 学生/教师/超级管理员 |
| 教研室 | 所属教研室（仅教师） |
| 教研室主任 | 是否为主任（✓/−） |
| 创建时间 | 账号创建时间 |
| 操作 | 编辑/删除按钮 |

**特殊标识**:
- 🌟 **教研室主任**: 角色旁显示黄色"主任"徽章
- ✅ **是主任**: 教研室主任列显示绿色对勾

---

### 2️⃣ 添加用户

**步骤**:
1. 点击右上角 **「+ 添加用户」** 按钮
2. 填写用户信息:
   - **用户名** *(必填)*: 用于登录，必须唯一
   - **密码** *(必填)*: 登录密码
   - **真实姓名** *(必填)*: 用户真实姓名
   - **角色** *(必填)*: 选择 学生/教师/超级管理员
   - **所属教研室**: 
     - ✅ 教师角色 → **必填**
     - ❌ 学生/管理员 → 自动隐藏
3. 点击 **「保存」**

**业务规则**:
```
✓ 用户名不能重复
✓ 密码会自动MD5加密存储
✓ 教师必须选择教研室
✓ 学生和管理员不能有教研室
```

**示例**:
```plaintext
添加教师:
  用户名: teacher_wang
  密码: 123456
  真实姓名: 王老师
  角色: 教师
  教研室: 计算机科学与技术教研室 ← 必选

添加学生:
  用户名: student_li
  密码: 123456
  真实姓名: 李明
  角色: 学生
  教研室: (自动隐藏) ← 无需选择
```

---

### 3️⃣ 编辑用户

**步骤**:
1. 点击用户行的 **「✏️ 编辑」** 按钮
2. 修改用户信息:
   - 用户名
   - 真实姓名
   - 角色
   - 教研室（教师角色）
   - **密码**: *留空则不修改*
3. 点击 **「保存」**

**特殊说明**:
- 🔐 **密码字段**: 留空表示不修改密码
- 🔄 **角色切换**: 
  - 教师 → 学生: 会清除教研室关联
  - 学生 → 教师: 必须重新选择教研室

**注意事项**:
```
⚠️ 修改教师的教研室会影响：
  - 该教师创建的课题所属教研室（通过触发器自动同步）
  - 如果该教师是某教研室主任，需手动调整department_directors表
```

---

### 4️⃣ 删除用户

**步骤**:
1. 点击用户行的 **「🗑️ 删除」** 按钮
2. 确认删除警告对话框
3. 系统自动级联删除相关数据

**级联删除规则** (数据库外键约束):
```sql
删除教师 → 级联删除：
  ✓ 该教师创建的所有课题 (topics)
  ✓ 学生对这些课题的选题 (selections)
  ✓ 学生提交的作品 (submissions)

删除学生 → 级联删除：
  ✓ 该学生的选题记录 (selections)
  ✓ 该学生提交的作品 (submissions)
```

**安全保护**:
```
🛡️ 不能删除当前登录的管理员账号
🛡️ 删除前会显示严重警告
🛡️ 删除操作不可恢复
```

---

## 🔒 权限控制

### API权限验证
```python
@require_role('admin')  # 仅超级管理员可访问
```

### 权限矩阵

| 用户角色 | 查看用户 | 添加用户 | 编辑用户 | 删除用户 |
|---------|---------|---------|---------|---------|
| **超级管理员** | ✅ | ✅ | ✅ | ✅ |
| 教研室主任 | ❌ | ❌ | ❌ | ❌ |
| 教师 | ❌ | ❌ | ❌ | ❌ |
| 学生 | ❌ | ❌ | ❌ | ❌ |

**说明**:
- 只有 `role='admin'` 的超级管理员可以访问用户管理功能
- 教研室主任虽然有管理权限，但**不包括**用户管理
- 其他角色尝试访问会返回 `403 Forbidden`

---

## 🗂️ 数据库结构

### users 表（基础表）
```sql
CREATE TABLE users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(64) NOT NULL,  -- MD5加密
    real_name VARCHAR(50) NOT NULL,
    role ENUM('student', 'teacher', 'admin'),
    department_id INT DEFAULT NULL,  -- 仅教师有值
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

### v_users_full 视图（查询用）
```sql
-- 自动计算 is_director 字段
CREATE VIEW v_users_full AS
SELECT 
    u.*,
    d.name as department_name,
    CASE 
        WHEN dd.user_id IS NOT NULL THEN 1 
        ELSE 0 
    END as is_director
FROM users u
LEFT JOIN departments d ON u.department_id = d.id
LEFT JOIN department_directors dd ON dd.user_id = u.id;
```

**视图优势**:
- 自动关联教研室名称
- 自动计算是否为主任
- 代码无需复杂JOIN查询

---

## 📡 API接口

### 1. 获取所有用户
```http
GET /api/admin/users
Authorization: 需要超级管理员登录

Response:
{
  "success": true,
  "data": [
    {
      "id": 1,
      "username": "admin",
      "real_name": "张主任",
      "role": "teacher",
      "department_id": 1,
      "department_name": "计算机科学与技术教研室",
      "is_director": 1,
      "created_at": "2025-12-22 17:21:54"
    },
    ...
  ]
}
```

---

### 2. 创建用户
```http
POST /api/admin/users
Content-Type: application/json
Authorization: 需要超级管理员登录

Body:
{
  "username": "new_teacher",
  "password": "123456",
  "real_name": "新教师",
  "role": "teacher",
  "department_id": 1  // 教师必填，学生/管理员传null
}

Response:
{
  "success": true,
  "message": "用户创建成功",
  "data": {"id": 12}
}
```

**错误示例**:
```json
// 用户名已存在
{
  "success": false,
  "message": "用户名已存在"
}

// 教师未指定教研室
{
  "success": false,
  "message": "教师角色必须指定教研室"
}
```

---

### 3. 更新用户
```http
PUT /api/admin/users/:id
Content-Type: application/json
Authorization: 需要超级管理员登录

Body:
{
  "username": "teacher1",
  "real_name": "李老师（更新）",
  "role": "teacher",
  "department_id": 2,
  "password": "new_password"  // 可选，留空则不修改
}

Response:
{
  "success": true,
  "message": "用户信息更新成功"
}
```

---

### 4. 删除用户
```http
DELETE /api/admin/users/:id
Authorization: 需要超级管理员登录

Response:
{
  "success": true,
  "message": "用户删除成功"
}
```

**安全保护**:
```json
// 尝试删除自己
{
  "success": false,
  "message": "不能删除当前登录的管理员账号"
}
```

---

### 5. 获取教研室列表
```http
GET /api/admin/departments
Authorization: 需要超级管理员登录

Response:
{
  "success": true,
  "data": [
    {"id": 1, "name": "计算机科学与技术教研室"},
    {"id": 2, "name": "软件工程教研室"},
    {"id": 3, "name": "网络工程教研室"}
  ]
}
```

---

## 🎨 前端技术栈

- **UI框架**: Bootstrap 5
- **图标**: Bootstrap Icons
- **Ajax**: jQuery
- **样式**: 渐变背景 + 毛玻璃卡片
- **交互**: 模态框表单 + 实时验证

---

## 🔥 快速测试

### 测试流程
```bash
1. 启动服务器:
   python app.py

2. 访问系统:
   http://localhost:5000

3. 登录超级管理员:
   用户名: superadmin
   密码: admin123

4. 进入用户管理:
   首页 → 用户管理

5. 测试添加用户:
   - 添加一个学生
   - 添加一个教师（必须选教研室）
   - 添加一个超级管理员

6. 测试编辑用户:
   - 修改用户姓名
   - 重置用户密码
   - 修改用户角色

7. 测试删除用户:
   - 删除刚才创建的测试用户
   - 确认级联删除生效
```

---

## ⚠️ 注意事项

### 1. 密码安全
```
✓ 密码使用MD5加密存储
✓ 前端不显示明文密码
✓ 编辑时密码留空表示不修改
⚠️ 建议生产环境使用bcrypt或更强的加密算法
```

### 2. 数据完整性
```
✓ 用户名唯一性由数据库UNIQUE约束保证
✓ 外键约束保证数据一致性
✓ 删除操作会触发级联删除
⚠️ 删除教师会连带删除其所有课题和选题
```

### 3. 教研室主任
```
✓ is_director由视图自动计算
✓ 主任身份由department_directors表控制
⚠️ 用户管理页面不能直接设置主任身份
⚠️ 需要在数据库手动INSERT到department_directors表
```

### 4. 性能优化
```
✓ 使用v_users_full视图减少JOIN查询
✓ 用户名有唯一索引
✓ 外键字段有索引
⚠️ 用户量超过10000建议添加分页功能
```

---

## 🐛 故障排查

### 问题1: 无法访问用户管理页面
```
症状: 点击"用户管理"跳转到登录页
原因: 当前登录用户不是超级管理员
解决: 使用 superadmin / admin123 登录
```

### 问题2: 创建教师时提示"必须指定教研室"
```
症状: 选择了教研室仍然报错
原因: 前端未正确提交department_id
解决: 检查浏览器控制台，确认POST数据包含department_id
```

### 问题3: 删除用户失败
```
症状: 点击删除后无反应
原因: 可能是尝试删除自己
解决: 检查是否删除当前登录的superadmin账号
```

### 问题4: is_director显示不正确
```
症状: 明明是主任，显示为"−"
原因: department_directors表数据不一致
解决: 检查SQL:
  SELECT * FROM department_directors;
  SELECT * FROM v_users_full WHERE is_director = 1;
```

---

## 📊 系统架构图

```
┌─────────────────────────────────────────────┐
│         templates/admin/users.html          │
│              (前端用户界面)                   │
└────────────────┬────────────────────────────┘
                 │ AJAX (jQuery)
                 ↓
┌─────────────────────────────────────────────┐
│           routes/admin.py                   │
│       (API路由 + 权限验证)                    │
│    @require_role('admin')                   │
└────────────────┬────────────────────────────┘
                 │
                 ↓
┌─────────────────────────────────────────────┐
│           models/user.py                    │
│        (业务逻辑 + 数据操作)                   │
│  - get_all()                                │
│  - create()                                 │
│  - update()                                 │
│  - delete()                                 │
└────────────────┬────────────────────────────┘
                 │
                 ↓
┌─────────────────────────────────────────────┐
│        models/db.py (execute_query)         │
│              (数据库连接池)                    │
└────────────────┬────────────────────────────┘
                 │
                 ↓
┌─────────────────────────────────────────────┐
│            MySQL Database                   │
│  - users (基础表)                            │
│  - department_directors (主任关联)           │
│  - v_users_full (视图，自动计算is_director)   │
│  - 4个触发器 (保证数据完整性)                  │
└─────────────────────────────────────────────┘
```

---

## ✅ 功能清单

- [x] 查看所有用户列表
- [x] 添加新用户（学生/教师/管理员）
- [x] 编辑用户信息
- [x] 重置用户密码
- [x] 删除用户（级联删除）
- [x] 教研室选择（仅教师）
- [x] 显示教研室主任标识
- [x] 权限控制（仅超级管理员）
- [x] 用户名唯一性验证
- [x] 删除安全保护（不能删自己）
- [x] 美观的UI界面
- [x] 响应式设计

---

## 🎉 总结

超级管理员现在拥有完整的用户管理能力，可以：
- ✅ 灵活添加各种角色的用户
- ✅ 随时修改用户信息和重置密码
- ✅ 安全删除用户及其相关数据
- ✅ 清晰查看用户角色和教研室归属
- ✅ 识别教研室主任身份

**所有操作都经过严格的权限验证和数据完整性保护！** 🔒


