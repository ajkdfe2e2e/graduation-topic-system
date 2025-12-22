# -*- coding: utf-8 -*-
"""
教研室模型
"""
from models.db import execute_query

class Department:
    """教研室模型类"""
    
    @staticmethod
    def get_all():
        """获取所有教研室"""
        sql = "SELECT id, name FROM departments ORDER BY id"
        return execute_query(sql)
    
    @staticmethod
    def get_by_id(department_id):
        """根据ID获取教研室"""
        sql = "SELECT * FROM departments WHERE id = %s"
        return execute_query(sql, (department_id,), fetch_one=True)

