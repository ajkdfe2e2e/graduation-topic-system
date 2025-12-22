-- 数据库迁移脚本：添加教研室主任功能
-- 执行方式: mysql -u root -p graduation_topic_system < database/migrate_add_director.sql

USE graduation_topic_system;

-- 1. 为users表添加is_director字段
ALTER TABLE users 
ADD COLUMN is_director TINYINT(1) DEFAULT 0 COMMENT '是否为教研室主任（0=否，1=是）' AFTER department_id,
ADD INDEX idx_is_director (is_director);

-- 2. 为departments表添加director_id字段
ALTER TABLE departments 
ADD COLUMN director_id INT DEFAULT NULL COMMENT '教研室主任ID（关联users表）' AFTER name;

-- 3. 添加外键约束
ALTER TABLE departments 
ADD CONSTRAINT fk_departments_director 
FOREIGN KEY (director_id) REFERENCES users(id) ON DELETE SET NULL;

-- 4. 更新现有数据：将role='admin'的用户改为教师且设置为主任
UPDATE users SET role = 'teacher', is_director = 1 WHERE role = 'admin';

-- 5. 修改users表的role字段，恢复admin选项（全局管理员）
ALTER TABLE users 
MODIFY COLUMN role ENUM('student', 'teacher', 'admin') NOT NULL COMMENT '角色（admin=全局管理员，teacher+is_director=1为教研室主任）';

-- 5.1 创建全局管理员账号（如果不存在）
-- 密码：admin123 (MD5: 0192023a7bbd73250516f069df18b500)
INSERT IGNORE INTO users (id, username, password, real_name, role, department_id, is_director) 
VALUES (100, 'superadmin', '0192023a7bbd73250516f069df18b500', '系统管理员', 'admin', NULL, 0);

-- 6. 为每个教研室设置主任（根据现有数据）
-- 注意：这里假设第一个属于该教研室的is_director=1的用户为主任
-- 实际使用时，请根据具体情况调整

UPDATE departments d
SET director_id = (
    SELECT id FROM users 
    WHERE department_id = d.id AND is_director = 1 
    LIMIT 1
)
WHERE EXISTS (
    SELECT 1 FROM users 
    WHERE department_id = d.id AND is_director = 1
);

-- 迁移完成提示
SELECT '数据库迁移完成！教研室主任功能已添加。' AS message;
SELECT '注意：原admin角色用户已转换为教师角色+主任权限（is_director=1）' AS note;


