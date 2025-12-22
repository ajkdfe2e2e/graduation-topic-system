# -*- coding: utf-8 -*-
"""
管理员路由 - 用户管理
"""
from flask import Blueprint, jsonify, request
from routes.auth import require_role
from models.user import User
from models.department import Department

admin_bp = Blueprint('admin', __name__)

@admin_bp.route('/api/admin/users', methods=['GET'])
@require_role('admin')
def get_all_users():
    """获取所有用户列表（仅超级管理员）"""
    try:
        users = User.get_all()
        return jsonify({
            'success': True,
            'data': users
        })
    except Exception as e:
        return jsonify({
            'success': False,
            'message': f'获取用户列表失败：{str(e)}'
        }), 500

@admin_bp.route('/api/admin/users', methods=['POST'])
@require_role('admin')
def create_user():
    """创建新用户（仅超级管理员）"""
    try:
        data = request.get_json()
        
        # 验证必填字段
        required_fields = ['username', 'password', 'real_name', 'role']
        for field in required_fields:
            if field not in data or not data[field]:
                return jsonify({
                    'success': False,
                    'message': f'缺少必填字段：{field}'
                }), 400
        
        username = data['username']
        password = data['password']
        real_name = data['real_name']
        role = data['role']
        department_id = data.get('department_id')
        
        # 验证角色
        if role not in ['student', 'teacher', 'admin']:
            return jsonify({
                'success': False,
                'message': '角色必须是 student、teacher 或 admin'
            }), 400
        
        # 教师必须指定教研室
        if role == 'teacher' and not department_id:
            return jsonify({
                'success': False,
                'message': '教师角色必须指定教研室'
            }), 400
        
        # 学生和管理员不应有教研室
        if role in ['student', 'admin']:
            department_id = None
        
        # 创建用户
        user_id = User.create(username, password, real_name, role, department_id)
        
        if user_id:
            return jsonify({
                'success': True,
                'message': '用户创建成功',
                'data': {'id': user_id}
            })
        else:
            return jsonify({
                'success': False,
                'message': '用户名已存在'
            }), 400
            
    except Exception as e:
        return jsonify({
            'success': False,
            'message': f'创建用户失败：{str(e)}'
        }), 500

@admin_bp.route('/api/admin/users/<int:user_id>', methods=['PUT'])
@require_role('admin')
def update_user(user_id):
    """更新用户信息（仅超级管理员）"""
    try:
        data = request.get_json()
        
        # 验证必填字段
        required_fields = ['username', 'real_name', 'role']
        for field in required_fields:
            if field not in data or not data[field]:
                return jsonify({
                    'success': False,
                    'message': f'缺少必填字段：{field}'
                }), 400
        
        username = data['username']
        real_name = data['real_name']
        role = data['role']
        department_id = data.get('department_id')
        password = data.get('password')  # 可选，如果提供则更新密码
        
        # 验证角色
        if role not in ['student', 'teacher', 'admin']:
            return jsonify({
                'success': False,
                'message': '角色必须是 student、teacher 或 admin'
            }), 400
        
        # 教师必须指定教研室
        if role == 'teacher' and not department_id:
            return jsonify({
                'success': False,
                'message': '教师角色必须指定教研室'
            }), 400
        
        # 学生和管理员不应有教研室
        if role in ['student', 'admin']:
            department_id = None
        
        # 更新用户
        success = User.update(user_id, username, real_name, role, department_id, password)
        
        if success:
            return jsonify({
                'success': True,
                'message': '用户信息更新成功'
            })
        else:
            return jsonify({
                'success': False,
                'message': '用户名已被其他用户使用'
            }), 400
            
    except Exception as e:
        return jsonify({
            'success': False,
            'message': f'更新用户失败：{str(e)}'
        }), 500

@admin_bp.route('/api/admin/users/<int:user_id>', methods=['DELETE'])
@require_role('admin')
def delete_user(user_id):
    """删除用户（仅超级管理员）"""
    try:
        # 不能删除自己
        from flask import session
        if user_id == session.get('user_id'):
            return jsonify({
                'success': False,
                'message': '不能删除当前登录的管理员账号'
            }), 400
        
        # 删除用户
        success = User.delete(user_id)
        
        if success:
            return jsonify({
                'success': True,
                'message': '用户删除成功'
            })
        else:
            return jsonify({
                'success': False,
                'message': '删除用户失败'
            }), 500
            
    except Exception as e:
        return jsonify({
            'success': False,
            'message': f'删除用户失败：{str(e)}'
        }), 500

@admin_bp.route('/api/admin/departments', methods=['GET'])
@require_role('admin')
def get_all_departments():
    """获取所有教研室（用于下拉选择）"""
    try:
        departments = Department.get_all()
        return jsonify({
            'success': True,
            'data': departments
        })
    except Exception as e:
        return jsonify({
            'success': False,
            'message': f'获取教研室列表失败：{str(e)}'
        }), 500


