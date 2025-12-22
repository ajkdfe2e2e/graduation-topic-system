# -*- coding: utf-8 -*-
"""
用户模型
"""
import hashlib
from models.db import execute_query, execute_update

class User:
    """用户模型类"""
    
    @staticmethod
    def get_by_id(user_id):
        """根据ID获取用户（使用视图，自动计算is_director）"""
        sql = "SELECT * FROM v_users_full WHERE id = %s"
        return execute_query(sql, (user_id,), fetch_one=True)
    
    @staticmethod
    def get_by_username(username):
        """根据用户名获取用户（使用视图，自动计算is_director）"""
        sql = "SELECT * FROM v_users_full WHERE username = %s"
        return execute_query(sql, (username,), fetch_one=True)
    
    @staticmethod
    def verify_password(username, password):
        """
        验证用户名和密码（使用视图，自动计算is_director）
        
        Args:
            username: 用户名
            password: 密码（明文）
            
        Returns:
            用户信息（验证成功）或 None（验证失败）
        """
        password_md5 = hashlib.md5(password.encode()).hexdigest()
        sql = "SELECT * FROM v_users_full WHERE username = %s AND password = %s"
        return execute_query(sql, (username, password_md5), fetch_one=True)
    
    @staticmethod
    def get_all_students():
        """获取所有学生"""
        sql = "SELECT * FROM users WHERE role = 'student' ORDER BY id"
        return execute_query(sql)
    
    @staticmethod
    def get_all_teachers():
        """获取所有教师（使用视图，自动计算is_director）"""
        sql = "SELECT * FROM v_users_full WHERE role = 'teacher' ORDER BY id"
        return execute_query(sql)
    
    @staticmethod
    def get_all():
        """获取所有用户（管理员功能，使用视图）"""
        sql = "SELECT * FROM v_users_full ORDER BY role, id"
        return execute_query(sql)
    
    @staticmethod
    def check_username_exists(username, exclude_id=None):
        """检查用户名是否已存在"""
        if exclude_id:
            sql = "SELECT COUNT(*) as count FROM users WHERE username = %s AND id != %s"
            result = execute_query(sql, (username, exclude_id), fetch_one=True)
        else:
            sql = "SELECT COUNT(*) as count FROM users WHERE username = %s"
            result = execute_query(sql, (username,), fetch_one=True)
        return result['count'] > 0
    
    @staticmethod
    def create(username, password, real_name, role, department_id=None):
        """
        创建用户
        
        Args:
            username: 用户名
            password: 密码（明文）
            real_name: 真实姓名
            role: 角色 (student/teacher/admin)
            department_id: 教研室ID（教师必填，学生和管理员为NULL）
            
        Returns:
            新用户ID 或 False（失败）
        """
        # 检查用户名是否已存在
        if User.check_username_exists(username):
            return False
        
        # 密码加密
        password_md5 = hashlib.md5(password.encode()).hexdigest()
        
        # 插入用户
        sql = """
            INSERT INTO users (username, password, real_name, role, department_id)
            VALUES (%s, %s, %s, %s, %s)
        """
        return execute_update(sql, (username, password_md5, real_name, role, department_id))
    
    @staticmethod
    def update(user_id, username, real_name, role, department_id=None, password=None):
        """
        更新用户信息
        
        Args:
            user_id: 用户ID
            username: 用户名
            real_name: 真实姓名
            role: 角色
            department_id: 教研室ID
            password: 新密码（明文，可选）
            
        Returns:
            成功返回True，失败返回False
        """
        # 检查用户名是否与其他用户冲突
        if User.check_username_exists(username, exclude_id=user_id):
            return False
        
        # 如果提供了新密码，则更新密码
        if password:
            password_md5 = hashlib.md5(password.encode()).hexdigest()
            sql = """
                UPDATE users 
                SET username = %s, password = %s, real_name = %s, role = %s, department_id = %s
                WHERE id = %s
            """
            result = execute_update(sql, (username, password_md5, real_name, role, department_id, user_id))
        else:
            sql = """
                UPDATE users 
                SET username = %s, real_name = %s, role = %s, department_id = %s
                WHERE id = %s
            """
            result = execute_update(sql, (username, real_name, role, department_id, user_id))
        
        return result is not False
    
    @staticmethod
    def delete(user_id):
        """
        删除用户
        
        Args:
            user_id: 用户ID
            
        Returns:
            成功返回True，失败返回False
        """
        sql = "DELETE FROM users WHERE id = %s"
        result = execute_update(sql, (user_id,))
        return result is not False











