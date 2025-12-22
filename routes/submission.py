# -*- coding: utf-8 -*-
"""
提交作品路由模块
"""
from flask import Blueprint, request, jsonify, session, send_file
from werkzeug.utils import secure_filename
from routes.auth import login_required, require_role
from models.submission import Submission
from models.selection import Selection
from config import Config
import os
import time

submission_bp = Blueprint('submission', __name__)

def allowed_file(filename):
    """检查文件扩展名是否允许"""
    return '.' in filename and \
           filename.rsplit('.', 1)[1].lower() in Config.ALLOWED_EXTENSIONS

@submission_bp.route('/api/submissions/my', methods=['GET'])
@require_role('student')
def get_my_submissions():
    """学生查看自己的所有提交记录"""
    student_id = session.get('user_id')
    submissions = Submission.get_by_student(student_id)
    
    return jsonify({
        'success': True,
        'data': submissions
    })

@submission_bp.route('/api/submissions/upload', methods=['POST'])
@require_role('student')
def upload_submission():
    """学生上传作品文件"""
    student_id = session.get('user_id')
    
    # 检查学生是否已选题且被确认
    selection = Selection.get_by_student(student_id)
    if not selection:
        return jsonify({'success': False, 'message': '您还没有选择课题'}), 400
    
    if selection['status'] != 'approved':
        return jsonify({'success': False, 'message': '只有被教师确认的选题才能提交作品'}), 400
    
    # 检查是否上传了文件
    if 'file' not in request.files:
        return jsonify({'success': False, 'message': '请选择要上传的文件'}), 400
    
    file = request.files['file']
    
    if file.filename == '':
        return jsonify({'success': False, 'message': '请选择要上传的文件'}), 400
    
    if not allowed_file(file.filename):
        return jsonify({
            'success': False, 
            'message': f'不支持的文件格式，允许的格式：{", ".join(Config.ALLOWED_EXTENSIONS)}'
        }), 400
    
    try:
        # 生成安全的文件名
        filename = secure_filename(file.filename)
        timestamp = str(int(time.time()))
        # 创建学生专属目录
        student_folder = os.path.join(Config.UPLOAD_FOLDER, str(student_id))
        if not os.path.exists(student_folder):
            os.makedirs(student_folder)
        
        # 保存文件（文件名包含时间戳避免重复）
        file_ext = filename.rsplit('.', 1)[1].lower()
        new_filename = f"{timestamp}_{filename}"
        file_path = os.path.join(student_folder, new_filename)
        file.save(file_path)
        
        # 获取文件大小
        file_size = os.path.getsize(file_path)
        
        # 创建提交记录
        submission_id = Submission.create(
            selection_id=selection['id'],
            file_name=filename,
            file_path=file_path,
            file_size=file_size
        )
        
        return jsonify({
            'success': True,
            'message': '作品提交成功',
            'data': {'id': submission_id}
        })
    
    except Exception as e:
        return jsonify({'success': False, 'message': f'上传失败：{str(e)}'}), 500

@submission_bp.route('/api/submissions/<int:submission_id>', methods=['DELETE'])
@require_role('student')
def delete_submission(submission_id):
    """学生删除自己的提交记录"""
    # 检查提交记录是否存在
    submission = Submission.get_by_id(submission_id)
    if not submission:
        return jsonify({'success': False, 'message': '提交记录不存在'}), 404
    
    # 检查是否是自己的提交
    student_id = session.get('user_id')
    if submission['student_id'] != student_id:
        return jsonify({'success': False, 'message': '无权删除此提交记录'}), 403
    
    # 如果已被批改，不允许删除
    if submission['status'] == 'reviewed':
        return jsonify({'success': False, 'message': '已批改的作品不可删除'}), 400
    
    try:
        # 删除文件
        if os.path.exists(submission['file_path']):
            os.remove(submission['file_path'])
        
        # 删除数据库记录
        Submission.delete(submission_id)
        
        return jsonify({'success': True, 'message': '删除成功'})
    
    except Exception as e:
        return jsonify({'success': False, 'message': f'删除失败：{str(e)}'}), 500

@submission_bp.route('/api/submissions/download/<int:submission_id>', methods=['GET'])
@login_required
def download_submission(submission_id):
    """下载提交的文件（学生和教师都可以）"""
    submission = Submission.get_by_id(submission_id)
    if not submission:
        return jsonify({'success': False, 'message': '提交记录不存在'}), 404
    
    user_id = session.get('user_id')
    user_role = session.get('role')
    
    # 检查权限：学生只能下载自己的，教师只能下载自己学生的
    if user_role == 'student' and submission['student_id'] != user_id:
        return jsonify({'success': False, 'message': '无权下载此文件'}), 403
    
    if user_role == 'teacher' and submission['teacher_id'] != user_id:
        return jsonify({'success': False, 'message': '无权下载此文件'}), 403
    
    # 检查文件是否存在
    if not os.path.exists(submission['file_path']):
        return jsonify({'success': False, 'message': '文件不存在'}), 404
    
    try:
        return send_file(
            submission['file_path'],
            as_attachment=True,
            download_name=submission['file_name']
        )
    except Exception as e:
        return jsonify({'success': False, 'message': f'下载失败：{str(e)}'}), 500

@submission_bp.route('/api/submissions/teacher', methods=['GET'])
@require_role('teacher')
def get_teacher_submissions():
    """教师查看所有学生的提交记录"""
    teacher_id = session.get('user_id')
    submissions = Submission.get_by_teacher(teacher_id)
    
    return jsonify({
        'success': True,
        'data': submissions
    })

@submission_bp.route('/api/submissions/<int:submission_id>/review', methods=['PUT'])
@require_role('teacher')
def review_submission(submission_id):
    """教师批改学生作品"""
    # 检查提交记录是否存在
    submission = Submission.get_by_id(submission_id)
    if not submission:
        return jsonify({'success': False, 'message': '提交记录不存在'}), 404
    
    # 检查是否是自己学生的提交
    teacher_id = session.get('user_id')
    if submission['teacher_id'] != teacher_id:
        return jsonify({'success': False, 'message': '无权批改此作品'}), 403
    
    # 获取批改信息
    data = request.get_json()
    score = data.get('score')
    comment = data.get('comment', '')
    
    # 验证分数
    if score is None:
        return jsonify({'success': False, 'message': '请输入批改分数'}), 400
    
    try:
        score = float(score)
        if score < 0 or score > 100:
            return jsonify({'success': False, 'message': '分数必须在0-100之间'}), 400
    except ValueError:
        return jsonify({'success': False, 'message': '分数格式不正确'}), 400
    
    # 更新批改信息
    try:
        Submission.update_review(submission_id, score, comment)
        return jsonify({
            'success': True,
            'message': '批改成功'
        })
    except Exception as e:
        return jsonify({'success': False, 'message': f'批改失败：{str(e)}'}), 500

