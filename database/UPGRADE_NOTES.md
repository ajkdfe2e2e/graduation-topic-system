# 数据库升级说明 - 教研室主任功能

## 📋 更新内容

### 1. 数据库结构变更

#### departments表（教研室表）
- **新增字段**: `director_id` INT - 教研室主任ID
- **外键约束**: 关联到 `users.id`

#### users表（用户表）
- **新增字段**: `is_director` TINYINT(1) - 是否为教研室主任（0=否，1=是）
- **新增索引**: `idx_is_director`

### 2. 权限模型变更

#### 原权限模型
- `role='admin'` - 教研室主任（仅管理权限）
- `role='teacher'` - 教师（仅教学权限）
- `role='student'` - 学生

#### 新权限模型
- `role='teacher' + is_director=1` - 教研室主任（**同时拥有教师权限和管理权限**）
- `role='teacher' + is_director=0` - 普通教师
- `role='student'` - 学生

**优势**：主任可以既管理教研室事务，又能指导学生、提交课题

## 🚀 升级方式

### 方式一：全新安装（推荐用于新部署）

```bash
# 执行完整的初始化脚本
mysql -u root -p < database/init.sql
mysql -u root -p < database/test_data.sql
```

### 方式二：升级现有数据库

```bash
# 执行迁移脚本
mysql -u root -p graduation_topic_system < database/migrate_add_director.sql
```

**注意事项**：
1. 迁移脚本会自动将所有 `role='admin'` 的用户转换为 `role='teacher', is_director=1`
2. 会自动为每个教研室设置第一个主任用户为 `director_id`
3. **请在生产环境升级前备份数据库！**

## 📝 代码变更

### 1. 路由权限装饰器

**新增装饰器** `@require_director`:
```python
from routes.auth import require_director

@app.route('/api/admin/something')
@require_director  # 替代原来的 @require_role('admin')
def admin_function():
    pass
```

### 2. Session数据

登录后session新增字段：
- `is_director`: 0或1，标识是否为教研室主任

### 3. 受影响的路由

- `routes/topic.py` - `/api/topics/<id>/review` (课题审核)
- `routes/statistics.py` - `/api/statistics/topics` (课题统计)
- `routes/statistics.py` - `/api/statistics/selections` (选题统计)

## 🧪 测试账号

### 教研室主任（同时具有教师权限）

| 用户名 | 密码 | 姓名 | 教研室 | 权限 |
|--------|------|------|--------|------|
| admin | admin123 | 张主任 | 计算机科学与技术 | 教师 + 主任 |
| admin2 | admin123 | 刘主任 | 软件工程 | 教师 + 主任 |
| admin3 | admin123 | 陈主任 | 网络工程 | 教师 + 主任 |

**主任可以**：
- ✅ 提交和管理课题（教师权限）
- ✅ 指导学生（教师权限）
- ✅ 审核本教研室课题（主任权限）
- ✅ 查看统计报表（主任权限）

### 普通教师

| 用户名 | 密码 | 姓名 |
|--------|------|------|
| teacher1 | 123456 | 李老师 |
| teacher2 | 123456 | 王老师 |

## ⚠️ 重要提醒

1. **数据一致性**: 确保每个教研室都有且仅有一个主任
2. **权限检查**: 前端页面需要根据 `is_director` 字段显示/隐藏管理功能
3. **向后兼容**: 如果前端仍使用 `role='admin'` 判断，需要改为检查 `is_director=1`

## 📖 API响应格式变更

### 登录接口 `/api/login` 响应

```json
{
  "success": true,
  "data": {
    "id": 1,
    "username": "admin",
    "real_name": "张主任",
    "role": "teacher",
    "is_director": 1,  // 新增字段
    "department_id": 1,
    "department_name": "计算机科学与技术教研室"
  }
}
```

## 🔄 回滚方案

如果需要回滚到旧版本：

```sql
-- 1. 删除新增字段
ALTER TABLE departments DROP FOREIGN KEY fk_departments_director;
ALTER TABLE departments DROP COLUMN director_id;
ALTER TABLE users DROP COLUMN is_director;

-- 2. 恢复原有角色（可选）
UPDATE users SET role = 'admin' WHERE is_director = 1;
```

## 📅 更新日期

2025-12-22




