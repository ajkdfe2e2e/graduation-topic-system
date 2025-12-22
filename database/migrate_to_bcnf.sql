-- 数据库迁移脚本：从旧版本升级到BCNF优化版本
-- 执行方式: mysql -u root -p graduation_topic_system < database/migrate_to_bcnf.sql
--
-- ⚠️  重要提示：
-- 1. 此脚本会修改数据库结构，请务必先备份数据库！
-- 2. 建议在测试环境验证后再在生产环境执行
-- 3. 执行时间取决于数据量，大数据量可能需要几分钟
--
-- 备份命令：
-- mysqldump -u root -p graduation_topic_system > backup_before_bcnf_$(date +%Y%m%d_%H%M%S).sql

USE graduation_topic_system;

-- ==================== 准备阶段 ====================

-- 1. 创建备份表（保留原数据）
CREATE TABLE IF NOT EXISTS _backup_users LIKE users;
INSERT INTO _backup_users SELECT * FROM users;

CREATE TABLE IF NOT EXISTS _backup_departments LIKE departments;
INSERT INTO _backup_departments SELECT * FROM departments;

SELECT '✓ 步骤1: 原数据已备份到 _backup_users 和 _backup_departments' AS progress;

-- ==================== 迁移阶段1: 创建新表 ====================

-- 2. 创建教研室主任关联表
CREATE TABLE IF NOT EXISTS department_directors (
    id INT PRIMARY KEY AUTO_INCREMENT COMMENT '关联ID',
    department_id INT NOT NULL COMMENT '教研室ID',
    user_id INT NOT NULL COMMENT '主任用户ID',
    appointed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '任命时间',
    
    FOREIGN KEY (department_id) REFERENCES departments(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    
    UNIQUE KEY uk_department (department_id),
    UNIQUE KEY uk_user (user_id),
    
    INDEX idx_department (department_id),
    INDEX idx_user (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='教研室主任关联表';

SELECT '✓ 步骤2: 教研室主任关联表已创建' AS progress;

-- 3. 迁移教研室主任数据
-- 3.1 从 departments.director_id 迁移数据
INSERT IGNORE INTO department_directors (department_id, user_id)
SELECT id, director_id
FROM departments
WHERE director_id IS NOT NULL;

-- 3.2 从 users.is_director 迁移数据（如果有遗漏的）
INSERT IGNORE INTO department_directors (department_id, user_id)
SELECT department_id, id
FROM users
WHERE is_director = 1 
  AND department_id IS NOT NULL
  AND NOT EXISTS (
      SELECT 1 FROM department_directors 
      WHERE department_id = users.department_id
  );

SELECT '✓ 步骤3: 教研室主任数据已迁移' AS progress;
SELECT CONCAT('   - 迁移了 ', COUNT(*), ' 条主任记录') AS detail
FROM department_directors;

-- ==================== 迁移阶段2: 修改topics表 ====================

-- 4. 为topics表添加department_id字段（如果不存在）
SET @column_exists = (
    SELECT COUNT(*)
    FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = 'graduation_topic_system'
      AND TABLE_NAME = 'topics'
      AND COLUMN_NAME = 'department_id'
);

SET @sql = IF(@column_exists = 0,
    'ALTER TABLE topics ADD COLUMN department_id INT NOT NULL COMMENT "所属教研室ID" AFTER teacher_id',
    'SELECT "department_id字段已存在" AS message'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- 5. 填充topics.department_id（从teacher的department_id获取）
UPDATE topics t
INNER JOIN users u ON t.teacher_id = u.id
SET t.department_id = u.department_id
WHERE t.department_id IS NULL OR t.department_id = 0;

-- 6. 为topics.department_id添加外键（如果不存在）
SET @fk_exists = (
    SELECT COUNT(*)
    FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
    WHERE TABLE_SCHEMA = 'graduation_topic_system'
      AND TABLE_NAME = 'topics'
      AND CONSTRAINT_NAME = 'topics_ibfk_department'
);

SET @sql = IF(@fk_exists = 0,
    'ALTER TABLE topics ADD CONSTRAINT topics_ibfk_department 
     FOREIGN KEY (department_id) REFERENCES departments(id) ON DELETE CASCADE',
    'SELECT "外键约束已存在" AS message'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- 7. 添加索引
CREATE INDEX IF NOT EXISTS idx_department ON topics(department_id);

SELECT '✓ 步骤4-7: topics表已优化（添加department_id字段）' AS progress;

-- ==================== 迁移阶段3: 清理冗余字段 ====================

-- 8. 删除departments.director_id字段（如果存在）
SET @column_exists = (
    SELECT COUNT(*)
    FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = 'graduation_topic_system'
      AND TABLE_NAME = 'departments'
      AND COLUMN_NAME = 'director_id'
);

SET @sql = IF(@column_exists > 0,
    'ALTER TABLE departments DROP FOREIGN KEY IF EXISTS fk_departments_director',
    'SELECT "外键不存在" AS message'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @sql = IF(@column_exists > 0,
    'ALTER TABLE departments DROP COLUMN director_id',
    'SELECT "director_id字段不存在" AS message'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SELECT '✓ 步骤8: departments.director_id字段已删除' AS progress;

-- 9. 删除users.is_director字段（如果存在）
SET @column_exists = (
    SELECT COUNT(*)
    FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = 'graduation_topic_system'
      AND TABLE_NAME = 'users'
      AND COLUMN_NAME = 'is_director'
);

SET @sql = IF(@column_exists > 0,
    'ALTER TABLE users DROP INDEX IF EXISTS idx_is_director',
    'SELECT "索引不存在" AS message'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @sql = IF(@column_exists > 0,
    'ALTER TABLE users DROP COLUMN is_director',
    'SELECT "is_director字段不存在" AS message'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SELECT '✓ 步骤9: users.is_director字段已删除' AS progress;

-- ==================== 迁移阶段4: 创建触发器 ====================

-- 10. 删除旧触发器（如果存在）
DROP TRIGGER IF EXISTS trg_check_director_role_insert;
DROP TRIGGER IF EXISTS trg_check_director_role_update;
DROP TRIGGER IF EXISTS trg_check_topic_department_insert;
DROP TRIGGER IF EXISTS trg_check_topic_department_update;

-- 11. 创建新触发器
DELIMITER //

-- 触发器1：确保教研室主任必须是教师角色
CREATE TRIGGER trg_check_director_role_insert
BEFORE INSERT ON department_directors
FOR EACH ROW
BEGIN
    DECLARE user_role VARCHAR(20);
    DECLARE user_dept INT;
    
    SELECT role, department_id INTO user_role, user_dept
    FROM users WHERE id = NEW.user_id;
    
    IF user_role != 'teacher' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '教研室主任必须是教师角色';
    END IF;
    
    IF user_dept != NEW.department_id THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '教研室主任必须属于该教研室';
    END IF;
END//

CREATE TRIGGER trg_check_director_role_update
BEFORE UPDATE ON department_directors
FOR EACH ROW
BEGIN
    DECLARE user_role VARCHAR(20);
    DECLARE user_dept INT;
    
    SELECT role, department_id INTO user_role, user_dept
    FROM users WHERE id = NEW.user_id;
    
    IF user_role != 'teacher' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '教研室主任必须是教师角色';
    END IF;
    
    IF user_dept != NEW.department_id THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '教研室主任必须属于该教研室';
    END IF;
END//

-- 触发器2：确保课题的教研室与教师所属教研室一致
CREATE TRIGGER trg_check_topic_department_insert
BEFORE INSERT ON topics
FOR EACH ROW
BEGIN
    DECLARE teacher_dept INT;
    
    SELECT department_id INTO teacher_dept
    FROM users WHERE id = NEW.teacher_id;
    
    IF teacher_dept IS NULL OR teacher_dept != NEW.department_id THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '课题所属教研室必须与教师所属教研室一致';
    END IF;
END//

CREATE TRIGGER trg_check_topic_department_update
BEFORE UPDATE ON topics
FOR EACH ROW
BEGIN
    DECLARE teacher_dept INT;
    
    SELECT department_id INTO teacher_dept
    FROM users WHERE id = NEW.teacher_id;
    
    IF teacher_dept IS NULL OR teacher_dept != NEW.department_id THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '课题所属教研室必须与教师所属教研室一致';
    END IF;
END//

DELIMITER ;

SELECT '✓ 步骤10-11: 数据完整性触发器已创建' AS progress;

-- ==================== 迁移阶段5: 创建视图 ====================

-- 12. 创建视图（兼容旧版查询）
CREATE OR REPLACE VIEW v_users_full AS
SELECT 
    u.id,
    u.username,
    u.password,
    u.real_name,
    u.role,
    u.department_id,
    d.name AS department_name,
    CASE WHEN dd.user_id IS NOT NULL THEN 1 ELSE 0 END AS is_director,
    u.created_at
FROM users u
LEFT JOIN departments d ON u.department_id = d.id
LEFT JOIN department_directors dd ON u.id = dd.user_id;

CREATE OR REPLACE VIEW v_departments_full AS
SELECT 
    d.id,
    d.name,
    dd.user_id AS director_id,
    u.real_name AS director_name,
    u.username AS director_username,
    d.created_at
FROM departments d
LEFT JOIN department_directors dd ON d.id = dd.department_id
LEFT JOIN users u ON dd.user_id = u.id;

CREATE OR REPLACE VIEW v_topics_full AS
SELECT 
    t.id,
    t.title,
    t.description,
    t.teacher_id,
    u.real_name AS teacher_name,
    t.department_id,
    d.name AS department_name,
    t.status,
    t.max_students,
    t.created_at,
    COUNT(s.id) AS selected_count
FROM topics t
LEFT JOIN users u ON t.teacher_id = u.id
LEFT JOIN departments d ON t.department_id = d.id
LEFT JOIN selections s ON t.id = s.topic_id AND s.status != 'rejected'
GROUP BY t.id, t.title, t.description, t.teacher_id, u.real_name, 
         t.department_id, d.name, t.status, t.max_students, t.created_at;

SELECT '✓ 步骤12: 兼容性视图已创建' AS progress;

-- ==================== 验证阶段 ====================

-- 13. 数据验证
SELECT '
==================== 迁移完成 ====================
' AS '';

SELECT '✓ 数据库结构已升级到BCNF范式' AS result;

SELECT CONCAT('✓ 教研室数量: ', COUNT(*)) AS stat FROM departments;
SELECT CONCAT('✓ 用户数量: ', COUNT(*)) AS stat FROM users;
SELECT CONCAT('✓ 教研室主任: ', COUNT(*)) AS stat FROM department_directors;
SELECT CONCAT('✓ 课题数量: ', COUNT(*)) AS stat FROM topics;
SELECT CONCAT('✓ 选题数量: ', COUNT(*)) AS stat FROM selections;
SELECT CONCAT('✓ 提交记录: ', COUNT(*)) AS stat FROM submissions;

SELECT '
==================== 重要提示 ====================
' AS '';

SELECT '1. 原数据已备份到 _backup_users 和 _backup_departments 表' AS note
UNION ALL
SELECT '2. 如果迁移成功，可在确认无误后删除备份表：' AS note
UNION ALL
SELECT '   DROP TABLE _backup_users, _backup_departments;' AS note
UNION ALL
SELECT '3. 代码需要修改以使用新的视图 v_users_full 查询 is_director' AS note
UNION ALL
SELECT '4. 所有操作已记录，可使用备份文件回滚' AS note;



