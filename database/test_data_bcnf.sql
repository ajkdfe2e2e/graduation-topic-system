-- 测试数据脚本（BCNF优化版本）

USE graduation_topic_system;

-- ==================== 1. 教研室数据 ====================
INSERT INTO departments (id, name) VALUES
(1, '计算机科学与技术教研室'),
(2, '软件工程教研室'),
(3, '网络工程教研室'),
(4, '人工智能教研室');

-- ==================== 2. 用户数据 ====================
-- 密码说明：
-- admin123 的MD5: 0192023a7bbd73250516f069df18b500
-- 123456 的MD5: e10adc3949ba59abbe56e057f20f883e

-- 2.1 全局管理员（不属于任何教研室）
INSERT INTO users (id, username, password, real_name, role, department_id) VALUES
(100, 'superadmin', '0192023a7bbd73250516f069df18b500', '系统管理员', 'admin', NULL);

-- 2.2 教研室主任（必须是教师角色，必须属于教研室）
INSERT INTO users (id, username, password, real_name, role, department_id) VALUES
(1, 'director1', '0192023a7bbd73250516f069df18b500', '张主任', 'teacher', 1),
(10, 'director2', '0192023a7bbd73250516f069df18b500', '刘主任', 'teacher', 2),
(11, 'director3', '0192023a7bbd73250516f069df18b500', '陈主任', 'teacher', 3),
(12, 'director4', '0192023a7bbd73250516f069df18b500', '王主任', 'teacher', 4);

-- 2.3 普通教师
INSERT INTO users (id, username, password, real_name, role, department_id) VALUES
(2, 'teacher1', 'e10adc3949ba59abbe56e057f20f883e', '李老师', 'teacher', 1),
(3, 'teacher2', 'e10adc3949ba59abbe56e057f20f883e', '王老师', 'teacher', 1),
(4, 'teacher3', 'e10adc3949ba59abbe56e057f20f883e', '赵老师', 'teacher', 2),
(5, 'teacher4', 'e10adc3949ba59abbe56e057f20f883e', '孙老师', 'teacher', 3),
(6, 'teacher5', 'e10adc3949ba59abbe56e057f20f883e', '周老师', 'teacher', 4);

-- 2.4 学生（不属于教研室）
INSERT INTO users (id, username, password, real_name, role, department_id) VALUES
(20, 'student1', 'e10adc3949ba59abbe56e057f20f883e', '张三', 'student', NULL),
(21, 'student2', 'e10adc3949ba59abbe56e057f20f883e', '李四', 'student', NULL),
(22, 'student3', 'e10adc3949ba59abbe56e057f20f883e', '王五', 'student', NULL),
(23, 'student4', 'e10adc3949ba59abbe56e057f20f883e', '赵六', 'student', NULL),
(24, 'student5', 'e10adc3949ba59abbe56e057f20f883e', '孙七', 'student', NULL),
(25, 'student6', 'e10adc3949ba59abbe56e057f20f883e', '周八', 'student', NULL),
(26, 'student7', 'e10adc3949ba59abbe56e057f20f883e', '吴九', 'student', NULL),
(27, 'student8', 'e10adc3949ba59abbe56e057f20f883e', '郑十', 'student', NULL);

-- ==================== 3. 教研室主任关联数据 ====================
-- 注意：每个教研室只能有一个主任，每个教师只能担任一个教研室主任
INSERT INTO department_directors (department_id, user_id) VALUES
(1, 1),   -- 张主任 → 计算机科学与技术
(2, 10),  -- 刘主任 → 软件工程
(3, 11),  -- 陈主任 → 网络工程
(4, 12);  -- 王主任 → 人工智能

-- ==================== 4. 课题数据 ====================
-- 注意：department_id 必须与 teacher 所属的教研室一致（由触发器保证）

-- 4.1 计算机科学与技术教研室的课题
INSERT INTO topics (id, title, description, teacher_id, department_id, status, max_students) VALUES
(1, '基于Python的数据分析系统', '开发一个数据分析系统，能够对大规模数据进行清洗、分析和可视化', 2, 1, 'approved', 1),
(2, '智能图书管理系统设计与实现', '采用B/S架构，实现图书借阅、归还、查询等功能', 2, 1, 'pending', 1),
(3, '基于区块链的电子投票系统', '利用区块链技术实现安全、透明的电子投票系统', 3, 1, 'approved', 2);

-- 4.2 软件工程教研室的课题
INSERT INTO topics (id, title, description, teacher_id, department_id, status, max_students) VALUES
(4, '在线考试系统的设计与实现', '支持多种题型、自动组卷、自动评分等功能', 4, 2, 'approved', 2),
(5, '电商网站的设计与开发', '实现商品展示、购物车、订单管理等核心功能', 4, 2, 'approved', 1),
(6, '移动端健康管理APP', '基于Android/iOS开发健康数据记录和分析应用', 10, 2, 'pending', 1);

-- 4.3 网络工程教研室的课题
INSERT INTO topics (id, title, description, teacher_id, department_id, status, max_students) VALUES
(7, '基于SDN的网络流量调度系统', '使用软件定义网络技术实现智能流量调度', 5, 3, 'approved', 1),
(8, '物联网智能家居控制系统', '设计并实现物联网环境下的智能家居控制平台', 5, 3, 'pending', 1),
(9, '网络安全入侵检测系统', '基于机器学习的网络入侵检测与防御系统', 11, 3, 'approved', 2);

-- 4.4 人工智能教研室的课题
INSERT INTO topics (id, title, description, teacher_id, department_id, status, max_students) VALUES
(10, '基于深度学习的图像识别系统', '使用卷积神经网络实现图像分类和目标检测', 6, 4, 'approved', 1),
(11, '自然语言处理聊天机器人', '基于Transformer架构的智能对话系统', 6, 4, 'pending', 1),
(12, '推荐系统的设计与实现', '基于协同过滤和深度学习的混合推荐算法', 12, 4, 'approved', 2);

-- ==================== 5. 选题数据 ====================
-- 注意：一个学生只能选一个课题（由UNIQUE约束保证）
INSERT INTO selections (id, student_id, topic_id, status) VALUES
(1, 20, 1, 'approved'),   -- 张三选择了"Python数据分析"，已确认
(2, 21, 4, 'approved'),   -- 李四选择了"在线考试系统"，已确认
(3, 22, 10, 'approved'),  -- 王五选择了"深度学习图像识别"，已确认
(4, 23, 3, 'pending'),    -- 赵六选择了"区块链投票"，待确认
(5, 24, 7, 'approved'),   -- 孙七选择了"SDN流量调度"，已确认
(6, 25, 12, 'pending');   -- 周八选择了"推荐系统"，待确认

-- ==================== 6. 提交作品数据（示例） ====================
-- 注意：submission 依赖 selection
INSERT INTO submissions (selection_id, file_name, file_path, file_size, status, review_score, review_comment, review_time) VALUES
(1, '开题报告.docx', 'uploads/submissions/20/开题报告_1.docx', 524288, 'reviewed', 85.00, '选题合理，思路清晰，继续努力！', '2024-12-15 10:30:00'),
(1, '需求分析.pdf', 'uploads/submissions/20/需求分析_1.pdf', 1048576, 'submitted', NULL, NULL, NULL),
(2, '系统设计文档.docx', 'uploads/submissions/21/系统设计_2.docx', 786432, 'reviewed', 90.00, '设计方案完善，技术选型合理', '2024-12-16 14:20:00'),
(3, '算法实现报告.pdf', 'uploads/submissions/22/算法报告_3.pdf', 2097152, 'submitted', NULL, NULL, NULL);

-- ==================== 数据验证查询 ====================

-- 查询所有用户及其是否为主任
SELECT 
    u.id,
    u.username,
    u.real_name,
    u.role,
    d.name AS department,
    CASE WHEN dd.user_id IS NOT NULL THEN '是' ELSE '否' END AS is_director
FROM users u
LEFT JOIN departments d ON u.department_id = d.id
LEFT JOIN department_directors dd ON u.id = dd.user_id
ORDER BY u.role, u.id;

-- 查询所有教研室及其主任
SELECT 
    d.id AS dept_id,
    d.name AS dept_name,
    u.real_name AS director_name,
    u.username AS director_username
FROM departments d
LEFT JOIN department_directors dd ON d.id = dd.department_id
LEFT JOIN users u ON dd.user_id = u.id;

-- 查询所有课题及其统计信息
SELECT 
    t.id,
    t.title,
    u.real_name AS teacher,
    d.name AS department,
    t.status,
    t.max_students,
    COUNT(s.id) AS selected_count,
    t.max_students - COUNT(s.id) AS remaining_slots
FROM topics t
LEFT JOIN users u ON t.teacher_id = u.id
LEFT JOIN departments d ON t.department_id = d.id
LEFT JOIN selections s ON t.id = s.topic_id AND s.status != 'rejected'
GROUP BY t.id
ORDER BY d.id, t.id;

-- 数据加载完成
SELECT '✓ BCNF优化版数据加载完成' AS message;
SELECT '✓ 包含：4个教研室、13个用户、12个课题、6个选题、4个提交记录' AS summary;



