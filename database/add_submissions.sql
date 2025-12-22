-- 添加学生提交和教师批改功能的数据库表
-- 执行方式: mysql -u root -p graduation_topic_system < database/add_submissions.sql

USE graduation_topic_system;

-- 创建提交表
CREATE TABLE IF NOT EXISTS submissions (
    id INT PRIMARY KEY AUTO_INCREMENT,
    selection_id INT NOT NULL COMMENT '选题ID',
    file_name VARCHAR(255) NOT NULL COMMENT '文件名',
    file_path VARCHAR(500) NOT NULL COMMENT '文件存储路径',
    file_size INT NOT NULL COMMENT '文件大小(字节)',
    submit_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '提交时间',
    status ENUM('submitted', 'reviewed') DEFAULT 'submitted' COMMENT '状态：已提交/已批改',
    review_score DECIMAL(5,2) DEFAULT NULL COMMENT '批改分数(百分制)',
    review_comment TEXT DEFAULT NULL COMMENT '批改评语',
    review_time TIMESTAMP NULL DEFAULT NULL COMMENT '批改时间',
    FOREIGN KEY (selection_id) REFERENCES selections(id) ON DELETE CASCADE,
    INDEX idx_selection (selection_id),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学生提交作品表';
