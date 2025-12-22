# -*- coding: utf-8 -*-
"""
提交作品模型
"""
from models.db import execute_query, execute_update

class Submission:
    """提交作品模型类"""
    
    @staticmethod
    def get_by_id(submission_id):
        """根据ID获取提交记录"""
        sql = """
            SELECT sub.*, 
                   sel.student_id, sel.topic_id,
                   u.real_name as student_name, u.username as student_username,
                   t.title as topic_title, t.teacher_id
            FROM submissions sub
            JOIN selections sel ON sub.selection_id = sel.id
            JOIN users u ON sel.student_id = u.id
            JOIN topics t ON sel.topic_id = t.id
            WHERE sub.id = %s
        """
        return execute_query(sql, (submission_id,), fetch_one=True)
    
    @staticmethod
    def get_by_selection(selection_id):
        """获取某选题的所有提交记录（按时间倒序）"""
        sql = """
            SELECT * FROM submissions
            WHERE selection_id = %s
            ORDER BY submit_time DESC
        """
        return execute_query(sql, (selection_id,))
    
    @staticmethod
    def get_latest_by_selection(selection_id):
        """获取某选题的最新提交记录"""
        sql = """
            SELECT * FROM submissions
            WHERE selection_id = %s
            ORDER BY submit_time DESC
            LIMIT 1
        """
        return execute_query(sql, (selection_id,), fetch_one=True)
    
    @staticmethod
    def get_by_student(student_id):
        """获取学生的所有提交记录"""
        sql = """
            SELECT sub.*, 
                   t.title as topic_title,
                   u.real_name as teacher_name
            FROM submissions sub
            JOIN selections sel ON sub.selection_id = sel.id
            JOIN topics t ON sel.topic_id = t.id
            JOIN users u ON t.teacher_id = u.id
            WHERE sel.student_id = %s
            ORDER BY sub.submit_time DESC
        """
        return execute_query(sql, (student_id,))
    
    @staticmethod
    def get_by_teacher(teacher_id):
        """获取教师课题下所有学生的提交记录"""
        sql = """
            SELECT sub.*, 
                   u.real_name as student_name, u.username as student_username,
                   t.title as topic_title,
                   sel.student_id, sel.topic_id
            FROM submissions sub
            JOIN selections sel ON sub.selection_id = sel.id
            JOIN topics t ON sel.topic_id = t.id
            JOIN users u ON sel.student_id = u.id
            WHERE t.teacher_id = %s AND sel.status = 'approved'
            ORDER BY sub.submit_time DESC
        """
        return execute_query(sql, (teacher_id,))
    
    @staticmethod
    def create(selection_id, file_name, file_path, file_size):
        """创建提交记录"""
        sql = """
            INSERT INTO submissions (selection_id, file_name, file_path, file_size)
            VALUES (%s, %s, %s, %s)
        """
        return execute_update(sql, (selection_id, file_name, file_path, file_size))
    
    @staticmethod
    def delete(submission_id):
        """删除提交记录"""
        sql = "DELETE FROM submissions WHERE id = %s"
        return execute_update(sql, (submission_id,))
    
    @staticmethod
    def update_review(submission_id, score, comment):
        """更新批改信息"""
        sql = """
            UPDATE submissions 
            SET review_score = %s, review_comment = %s, 
                review_time = CURRENT_TIMESTAMP, status = 'reviewed'
            WHERE id = %s
        """
        return execute_update(sql, (score, comment, submission_id))
    
    @staticmethod
    def check_selection_submitted(selection_id):
        """检查选题是否已提交作品"""
        sql = "SELECT COUNT(*) as count FROM submissions WHERE selection_id = %s"
        result = execute_query(sql, (selection_id,), fetch_one=True)
        return result['count'] > 0 if result else False









