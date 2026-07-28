#!/usr/bin/env python3
"""生成 GoTalk 后端接口文档 Word 文件"""

from docx import Document
from docx.shared import Inches, Pt, Cm, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.oxml.ns import qn
from docx.oxml import OxmlElement
import datetime

doc = Document()

# ── 页面设置 ──
section = doc.sections[0]
section.page_width = Cm(21)
section.page_height = Cm(29.7)
section.top_margin = Cm(2.0)
section.bottom_margin = Cm(2.0)
section.left_margin = Cm(2.0)
section.right_margin = Cm(2.0)

# ── 样式定义 ──
style = doc.styles['Normal']
style.font.name = '微软雅黑'
style.font.size = Pt(10.5)
style.paragraph_format.space_after = Pt(6)
style.paragraph_format.line_spacing = 1.35
# 设置中文字体
style.element.rPr.rFonts.set(qn('w:eastAsia'), '微软雅黑')

def set_cell_shading(cell, color):
    """设置单元格背景色"""
    tc = cell._tc
    tcPr = tc.get_or_add_tcPr()
    shading = OxmlElement('w:shd')
    shading.set(qn('w:fill'), color)
    shading.set(qn('w:val'), 'clear')
    tcPr.append(shading)

def add_heading_styled(text, level=1):
    h = doc.add_heading(text, level=level)
    for run in h.runs:
        run.font.name = '微软雅黑'
        run.element.rPr.rFonts.set(qn('w:eastAsia'), '微软雅黑')
    return h

def add_paragraph_styled(text, bold=False, size=Pt(10.5), color=None):
    p = doc.add_paragraph()
    run = p.add_run(text)
    run.font.name = '微软雅黑'
    run.element.rPr.rFonts.set(qn('w:eastAsia'), '微软雅黑')
    run.bold = bold
    run.font.size = size
    if color:
        run.font.color.rgb = color
    return p

def add_api_table(headers, rows, col_widths=None):
    """添加 API 参数表"""
    table = doc.add_table(rows=1 + len(rows), cols=len(headers))
    table.style = 'Light Grid Accent 1'
    table.alignment = WD_TABLE_ALIGNMENT.CENTER

    # 表头
    for i, h in enumerate(headers):
        cell = table.rows[0].cells[i]
        cell.text = ''
        p = cell.paragraphs[0]
        run = p.add_run(h)
        run.bold = True
        run.font.size = Pt(9)
        run.font.name = '微软雅黑'
        run.element.rPr.rFonts.set(qn('w:eastAsia'), '微软雅黑')
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        set_cell_shading(cell, 'D9E2F3')

    # 数据行
    for r, row in enumerate(rows):
        for c, val in enumerate(row):
            cell = table.rows[r + 1].cells[c]
            cell.text = ''
            p = cell.paragraphs[0]
            run = p.add_run(str(val))
            run.font.size = Pt(9)
            run.font.name = '微软雅黑'
            run.element.rPr.rFonts.set(qn('w:eastAsia'), '微软雅黑')

    if col_widths:
        for i, w in enumerate(col_widths):
            for row in table.rows:
                row.cells[i].width = Cm(w)

    doc.add_paragraph()  # 表后空行
    return table

def add_json_block(json_str):
    """添加 JSON 代码块"""
    p = doc.add_paragraph()
    p.paragraph_format.left_indent = Cm(1)
    for line in json_str.strip().split('\n'):
        run = p.add_run(line + '\n')
        run.font.name = 'Consolas'
        run.font.size = Pt(8.5)
        run.font.color.rgb = RGBColor(0x33, 0x33, 0x33)
    return p

def add_info_row(label, value):
    """添加信息行（标签: 值）"""
    p = doc.add_paragraph()
    run_label = p.add_run(f'{label}：')
    run_label.bold = True
    run_label.font.size = Pt(10.5)
    run_label.font.name = '微软雅黑'
    run_label.element.rPr.rFonts.set(qn('w:eastAsia'), '微软雅黑')
    run_val = p.add_run(value)
    run_val.font.size = Pt(10.5)
    run_val.font.name = '微软雅黑'
    run_val.element.rPr.rFonts.set(qn('w:eastAsia'), '微软雅黑')
    return p

# ================================================================
# 封面
# ================================================================
for _ in range(6):
    doc.add_paragraph()

title = doc.add_paragraph()
title.alignment = WD_ALIGN_PARAGRAPH.CENTER
run = title.add_run('GoTalk 后端接口文档')
run.bold = True
run.font.size = Pt(28)
run.font.name = '微软雅黑'
run.element.rPr.rFonts.set(qn('w:eastAsia'), '微软雅黑')
run.font.color.rgb = RGBColor(0x7B, 0x61, 0xFF)

subtitle = doc.add_paragraph()
subtitle.alignment = WD_ALIGN_PARAGRAPH.CENTER
run = subtitle.add_run('API Reference Specification')
run.font.size = Pt(14)
run.font.name = '微软雅黑'
run.element.rPr.rFonts.set(qn('w:eastAsia'), '微软雅黑')
run.font.color.rgb = RGBColor(0x99, 0x99, 0x99)

doc.add_paragraph()
date_p = doc.add_paragraph()
date_p.alignment = WD_ALIGN_PARAGRAPH.CENTER
run = date_p.add_run(f'文档版本：v1.0\n生成日期：{datetime.date.today().isoformat()}')
run.font.size = Pt(11)
run.font.name = '微软雅黑'
run.element.rPr.rFonts.set(qn('w:eastAsia'), '微软雅黑')
run.font.color.rgb = RGBColor(0x66, 0x66, 0x66)

doc.add_page_break()

# ================================================================
# 目录页（手动）
# ================================================================
add_heading_styled('目录', level=1)
toc_items = [
    '一、通用规范',
    '二、即时通讯（IM）说明',
    '三、用户认证模块',
    '    1. 登录 / 注册',
    '四、聊天模块',
    '    2. 获取聊天会话列表',
    '    3. 获取聊天消息（分页）',
    '    4. 发送消息',
    '五、通讯录模块',
    '    5. 获取通讯录联系人列表',
    '    6. 搜索通讯录联系人',
    '六、消息搜索模块',
    '    7. 搜索消息',
    '七、用户资料模块（待实现）',
    '    8. 获取用户个人资料',
    '    9. 更新用户个人资料',
    '八、动态 Feed 模块（待实现）',
    '    10. 获取动态列表',
    '    11. 发布动态',
    '    12. 点赞/取消点赞动态',
    '    13. 评论动态',
    '九、语伴模块（待实现）',
    '    14. 获取语伴推荐列表',
    '    15. 速配请求',
    '十、房间模块（待实现）',
    '    16. 获取房间列表',
    '十一、群聊模块（待实现）',
    '    17. 创建群聊',
    '十二、错误响应规范',
    '十三、接口总览表',
]
for item in toc_items:
    add_paragraph_styled(item, size=Pt(10.5))

doc.add_page_break()

# ================================================================
# 一、通用规范
# ================================================================
add_heading_styled('一、通用规范', level=1)

add_paragraph_styled('Base URL', bold=True, size=Pt(11))
add_paragraph_styled('开发环境：http://<host>:8080')
add_paragraph_styled('（Android 模拟器中 10.0.2.2 等同宿主机 localhost）')

doc.add_paragraph()
add_paragraph_styled('认证方式', bold=True, size=Pt(11))
add_paragraph_styled('除登录接口外，所有接口需在请求头中携带：')
add_json_block('Authorization: Bearer {authToken}')

doc.add_paragraph()
add_paragraph_styled('Content-Type', bold=True, size=Pt(11))
add_paragraph_styled('POST / PUT 请求统一使用：')
add_json_block('Content-Type: application/json')

doc.add_page_break()

# ================================================================
# 二、IM 说明
# ================================================================
add_heading_styled('二、即时通讯（IM）说明', level=1)
add_paragraph_styled('项目集成了 OpenIM SDK 做实时消息收发。后端需要配合完成以下工作：')
add_paragraph_styled('1. 部署 OpenIM 服务端，提供 apiAddr（如 http://38.76.161.178:10002）和 wsAddr（如 ws://38.76.161.178:10001）。')
add_paragraph_styled('2. 登录接口返回的 imToken 需由业务后端使用 OpenIM secret 签发，前端用 userID + imToken 登录 OpenIM。')
add_paragraph_styled('3. 聊天相关的 HTTP 接口（chat/list、chat/messages、chat/send）作为备选/补充方案，实时消息通过 OpenIM SDK 收发。')

doc.add_page_break()

# ================================================================
# 接口详情函数
# ================================================================
def write_api_detail(num, title, method, url, auth, desc, req_params, resp_json, notes=None):
    add_heading_styled(f'{num}. {title}', level=2)

    # 基本信息表
    info_table = doc.add_table(rows=5, cols=2)
    info_table.style = 'Light Grid Accent 1'
    info_data = [
        ('请求方式', method),
        ('URL', url),
        ('认证', auth),
        ('Content-Type', 'application/json'),
        ('功能说明', desc),
    ]
    for r, (k, v) in enumerate(info_data):
        info_table.rows[r].cells[0].text = ''
        p = info_table.rows[r].cells[0].paragraphs[0]
        run = p.add_run(k)
        run.bold = True
        run.font.size = Pt(9)
        run.font.name = '微软雅黑'
        run.element.rPr.rFonts.set(qn('w:eastAsia'), '微软雅黑')
        set_cell_shading(info_table.rows[r].cells[0], 'E8ECF1')

        info_table.rows[r].cells[1].text = ''
        p = info_table.rows[r].cells[1].paragraphs[0]
        run = p.add_run(v)
        run.font.size = Pt(9)
        run.font.name = '微软雅黑'
        run.element.rPr.rFonts.set(qn('w:eastAsia'), '微软雅黑')

    info_table.columns[0].width = Cm(3)
    info_table.columns[1].width = Cm(13)

    doc.add_paragraph()

    # 入参
    if req_params:
        add_paragraph_styled('▎入参', bold=True, size=Pt(11))
        add_api_table(
            ['参数', '类型', '必填', '说明'],
            req_params,
            col_widths=[3, 2, 1.5, 9.5]
        )

    # 出参
    if resp_json:
        add_paragraph_styled('▎出参 (JSON)', bold=True, size=Pt(11))
        add_json_block(resp_json)

    # 备注
    if notes:
        add_paragraph_styled(f'备注：{notes}', size=Pt(9), color=RGBColor(0x99, 0x99, 0x99))

    doc.add_page_break()


# ================================================================
# 三、用户认证模块
# ================================================================
add_heading_styled('三、用户认证模块', level=1)

write_api_detail(
    num=1,
    title='登录 / 注册',
    method='POST',
    url='/gotalk/api/login',
    auth='❌ 无需认证',
    desc='手机号或邮箱+密码登录，若账号不存在则自动注册',
    req_params=[
        ('phone', 'String', '二选一', '11 位手机号'),
        ('email', 'String', '二选一', '邮箱地址'),
        ('password', 'String', '✅ 必填', '密码（需含字母+数字+特殊符号，≥6 位）'),
    ],
    resp_json='''
{
  "userInfo": {
    "id": "用户唯一ID",
    "nickname": "昵称",
    "avatar": "头像URL（可空）",
    "phone": "手机号",
    "email": "邮箱",
    "gender": 0,
    "birthday": "1990-01-01",
    "signature": "个性签名",
    "level": 1,
    "createdAt": "2026-07-28T10:00:00Z"
  },
  "authToken": "业务认证Token",
  "imToken": "OpenIM登录Token（后端根据secret签发）"
}
''',
    notes='gender 取值：0=未设置, 1=男, 2=女'
)

# ================================================================
# 四、聊天模块
# ================================================================
add_heading_styled('四、聊天模块', level=1)

write_api_detail(
    num=2,
    title='获取聊天会话列表',
    method='GET',
    url='/gotalk/api/chat/list',
    auth='✅ Bearer Token',
    desc='获取当前用户的所有聊天会话',
    req_params=None,
    resp_json='''
{
  "data": {
    "list": [
      {
        "chatId": "会话ID",
        "partnerId": "对方用户ID",
        "partnerName": "对方昵称",
        "partnerAvatar": "头像emoji/文字",
        "partnerAvatarUrl": "头像网络URL（可空）",
        "lastMessage": "最后一条消息内容",
        "lastTime": "02:31 下午",
        "unreadCount": 1,
        "isOnline": true
      }
    ]
  }
}
'''
)

write_api_detail(
    num=3,
    title='获取聊天消息（分页）',
    method='GET',
    url='/gotalk/api/chat/messages',
    auth='✅ Bearer Token',
    desc='获取某个会话的历史消息，支持分页',
    req_params=[
        ('chatId', 'String', '✅ 必填', '会话 ID'),
        ('page', 'int', '否', '页码，默认 1'),
        ('pageSize', 'int', '否', '每页条数，默认 20'),
    ],
    resp_json='''
{
  "data": {
    "list": [
      {
        "msgId": "消息唯一ID",
        "chatId": "所属会话ID",
        "senderId": "发送者用户ID",
        "content": "消息内容",
        "type": "text",
        "timestamp": "2026-07-28T14:30:00Z",
        "isMe": false
      }
    ],
    "total": 100,
    "page": 1,
    "pageSize": 20
  }
}
''',
    notes='type 可选值：text / image / voice'
)

write_api_detail(
    num=4,
    title='发送消息',
    method='POST',
    url='/gotalk/api/chat/send',
    auth='✅ Bearer Token',
    desc='发送一条消息到指定会话',
    req_params=[
        ('chatId', 'String', '✅ 必填', '会话 ID'),
        ('content', 'String', '✅ 必填', '消息内容'),
        ('type', 'String', '否', '消息类型，默认 text'),
    ],
    resp_json='''
{
  "data": {
    "msgId": "新消息ID",
    "timestamp": "2026-07-28T14:31:00Z"
  }
}
'''
)

# ================================================================
# 五、通讯录模块
# ================================================================
add_heading_styled('五、通讯录模块', level=1)

write_api_detail(
    num=5,
    title='获取通讯录联系人列表',
    method='GET',
    url='/gotalk/api/contacts',
    auth='✅ Bearer Token',
    desc='分页获取通讯录联系人列表',
    req_params=[
        ('page', 'int', '否', '页码，默认 1'),
        ('pageSize', 'int', '否', '每页条数，默认 50'),
    ],
    resp_json='''
{
  "data": {
    "list": [
      {
        "id": "联系人用户ID",
        "name": "用户名/昵称",
        "avatar": "头像emoji或首字",
        "avatarUrl": "头像网络URL（可空）",
        "remark": "备注名（可空）",
        "tag": "标签（可空）",
        "phone": "手机号（可空）",
        "isOnline": true,
        "firstLetter": "A"
      }
    ],
    "total": 200,
    "page": 1,
    "pageSize": 50
  }
}
'''
)

write_api_detail(
    num=6,
    title='搜索通讯录联系人',
    method='GET',
    url='/gotalk/api/contacts/search',
    auth='✅ Bearer Token',
    desc='按关键词搜索通讯录联系人',
    req_params=[
        ('keyword', 'String', '✅ 必填', '搜索关键词（匹配用户名或备注）'),
        ('page', 'int', '否', '页码，默认 1'),
        ('pageSize', 'int', '否', '每页条数，默认 20'),
    ],
    resp_json='''（出参结构同接口 5）
''',
)

# ================================================================
# 六、消息搜索模块
# ================================================================
add_heading_styled('六、消息搜索模块', level=1)

write_api_detail(
    num=7,
    title='搜索消息',
    method='GET',
    url='/gotalk/api/message/search',
    auth='✅ Bearer Token',
    desc='按关键词、用户昵称、时间范围搜索聊天消息',
    req_params=[
        ('keyword', 'String', '否', '搜索关键词（匹配消息内容或用户昵称）'),
        ('nickname', 'String', '否', '按用户昵称精确筛选'),
        ('startTime', 'String', '否', '起始时间（ISO 8601 格式）'),
        ('endTime', 'String', '否', '结束时间（ISO 8601 格式）'),
        ('page', 'int', '否', '页码，默认 1'),
        ('pageSize', 'int', '否', '每页条数，默认 20'),
    ],
    resp_json='''
{
  "data": {
    "list": [
      {
        "msgId": "消息ID",
        "conversationID": "会话ID",
        "partnerName": "对方昵称",
        "partnerAvatar": "对方头像",
        "content": "消息内容",
        "type": "text",
        "timestamp": "2026-07-28T14:30:00Z"
      }
    ],
    "total": 50,
    "page": 1,
    "pageSize": 20
  }
}
'''
)

# ================================================================
# 七、用户资料模块（待实现）
# ================================================================
add_heading_styled('七、用户资料模块（⚠️ 待后端实现）', level=1)

write_api_detail(
    num=8,
    title='获取用户个人资料',
    method='GET',
    url='/gotalk/api/user/profile',
    auth='✅ Bearer Token',
    desc='获取当前登录用户的个人资料详情',
    req_params=None,
    resp_json='''
{
  "data": {
    "id": "用户ID",
    "nickname": "昵称",
    "avatar": "头像URL",
    "gender": 1,
    "age": 23,
    "location": "中国",
    "signature": "个性签名",
    "level": 5,
    "followingCount": 0,
    "followerCount": 0,
    "viewedCount": 8,
    "isVip": false,
    "createdAt": "2026-01-01T00:00:00Z"
  }
}
'''
)

write_api_detail(
    num=9,
    title='更新用户个人资料',
    method='PUT',
    url='/gotalk/api/user/profile',
    auth='✅ Bearer Token',
    desc='更新当前用户的个人资料（全部字段可选）',
    req_params=[
        ('nickname', 'String', '否', '昵称'),
        ('avatar', 'String', '否', '头像 URL'),
        ('gender', 'int', '否', '0=未设置, 1=男, 2=女'),
        ('birthday', 'String', '否', '生日'),
        ('signature', 'String', '否', '个性签名'),
        ('location', 'String', '否', '所在地'),
    ],
    resp_json='''
{
  "data": {
    "id": "用户ID",
    "nickname": "新昵称",
    ...
  }
}
'''
)

# ================================================================
# 八、动态 Feed 模块（待实现）
# ================================================================
add_heading_styled('八、动态 Feed 模块（⚠️ 待后端实现）', level=1)

write_api_detail(
    num=10,
    title='获取动态列表',
    method='GET',
    url='/gotalk/api/feed/list',
    auth='✅ Bearer Token',
    desc='分页获取动态列表，可按类型筛选',
    req_params=[
        ('type', 'String', '否', 'friend（关注）/ discover（发现），默认 friend'),
        ('page', 'int', '否', '页码，默认 1'),
        ('pageSize', 'int', '否', '每页条数，默认 10'),
    ],
    resp_json='''
{
  "data": {
    "list": [
      {
        "postId": "动态ID",
        "userName": "发布者昵称",
        "avatar": "发布者头像",
        "sourceLang": "EN",
        "targetLang": "CN",
        "text": "原文内容",
        "translation": "翻译内容（可空）",
        "images": [
          { "url": "图片URL", "label": "图片描述" }
        ],
        "timeAgo": "11 分钟前",
        "likeCount": 36,
        "commentCount": 2,
        "likerAvatars": ["😊", "😎"],
        "comments": [
          { "userName": "评论者昵称", "text": "评论内容" }
        ],
        "isFriend": true
      }
    ],
    "total": 100,
    "page": 1,
    "pageSize": 10
  }
}
'''
)

write_api_detail(
    num=11,
    title='发布动态',
    method='POST',
    url='/gotalk/api/feed/publish',
    auth='✅ Bearer Token',
    desc='发布一条新动态',
    req_params=[
        ('text', 'String', '✅ 必填', '动态文字内容'),
        ('sourceLang', 'String', '否', '源语言代码'),
        ('targetLang', 'String', '否', '目标语言代码'),
        ('images', 'String[]', '否', '图片 URL 列表'),
    ],
    resp_json='''
{
  "data": {
    "postId": "新动态ID",
    "createdAt": "2026-07-28T15:00:00Z"
  }
}
'''
)

write_api_detail(
    num=12,
    title='点赞 / 取消点赞动态',
    method='POST',
    url='/gotalk/api/feed/like',
    auth='✅ Bearer Token',
    desc='对动态进行点赞或取消点赞',
    req_params=[
        ('postId', 'String', '✅ 必填', '动态 ID'),
        ('action', 'String', '✅ 必填', 'like / unlike'),
    ],
    resp_json='''
{
  "data": {
    "postId": "动态ID",
    "likeCount": 37,
    "isLiked": true
  }
}
'''
)

write_api_detail(
    num=13,
    title='评论动态',
    method='POST',
    url='/gotalk/api/feed/comment',
    auth='✅ Bearer Token',
    desc='对动态发表评论',
    req_params=[
        ('postId', 'String', '✅ 必填', '动态 ID'),
        ('text', 'String', '✅ 必填', '评论内容'),
    ],
    resp_json='''
{
  "data": {
    "commentId": "评论ID",
    "commentCount": 16,
    "createdAt": "2026-07-28T15:05:00Z"
  }
}
'''
)

# ================================================================
# 九、语伴模块（待实现）
# ================================================================
add_heading_styled('九、语伴模块（⚠️ 待后端实现）', level=1)

write_api_detail(
    num=14,
    title='获取语伴推荐列表',
    method='GET',
    url='/gotalk/api/partner/list',
    auth='✅ Bearer Token',
    desc='获取推荐的语伴用户列表',
    req_params=None,
    resp_json='''
{
  "data": {
    "list": [
      {
        "userId": "用户ID",
        "name": "昵称",
        "avatar": "头像",
        "flag": "🇨🇳",
        "location": "中国",
        "sourceLang": "CN",
        "targetLang": "EN",
        "bio": "个人简介"
      }
    ],
    "onlineCount": 238
  }
}
'''
)

write_api_detail(
    num=15,
    title='速配请求',
    method='POST',
    url='/gotalk/api/partner/match',
    auth='✅ Bearer Token',
    desc='发起速配，匹配一个语言学习伙伴',
    req_params=[
        ('sourceLang', 'String', '否', '我的语言'),
        ('targetLang', 'String', '否', '想练习的语言'),
    ],
    resp_json='''
{
  "data": {
    "status": "matched",
    "partner": {
      "userId": "匹配用户ID",
      "name": "昵称",
      "avatar": "头像",
      "flag": "🇻🇳",
      "location": "越南",
      "sourceLang": "CN",
      "targetLang": "CN"
    },
    "chatId": "自动创建的会话ID"
  }
}
''',
    notes='status 可能值：matched（已匹配）/ waiting（等待中）/ timeout（超时）'
)

# ================================================================
# 十、房间模块（待实现）
# ================================================================
add_heading_styled('十、房间模块（⚠️ 待后端实现）', level=1)

write_api_detail(
    num=16,
    title='获取房间列表',
    method='GET',
    url='/gotalk/api/rooms/list',
    auth='✅ Bearer Token',
    desc='获取语聊房间列表，可按分类标签筛选',
    req_params=[
        ('tag', 'String', '否', '分类筛选（语言学习、中文、EN、Game 等）'),
        ('page', 'int', '否', '页码，默认 1'),
        ('pageSize', 'int', '否', '每页条数，默认 20'),
    ],
    resp_json='''
{
  "data": {
    "list": [
      {
        "id": "房间ID",
        "title": "#音乐",
        "tag": "音乐",
        "subTag": "子标签（可空）",
        "viewerCount": 3200,
        "topBadge": "TOP.2（可空）",
        "isGoldFrame": false,
        "isClassRoom": false
      }
    ],
    "total": 50,
    "page": 1,
    "pageSize": 20
  }
}
'''
)

# ================================================================
# 十一、群聊模块（待实现）
# ================================================================
add_heading_styled('十一、群聊模块（⚠️ 待后端实现）', level=1)

write_api_detail(
    num=17,
    title='创建群聊',
    method='POST',
    url='/gotalk/api/group/create',
    auth='✅ Bearer Token',
    desc='选择多个联系人创建群聊',
    req_params=[
        ('name', 'String', '否', '群名称'),
        ('memberIds', 'String[]', '✅ 必填', '群成员用户 ID 列表'),
    ],
    resp_json='''
{
  "data": {
    "groupId": "新群ID",
    "name": "群名称",
    "memberCount": 5,
    "createdAt": "2026-07-28T15:30:00Z"
  }
}
'''
)

# ================================================================
# 十二、错误响应规范
# ================================================================
add_heading_styled('十二、错误响应规范', level=1)

add_paragraph_styled('所有接口在出错时统一返回以下 JSON 结构：')
add_json_block('''
{
  "message": "错误描述信息"
}
''')

doc.add_paragraph()
add_paragraph_styled('HTTP 状态码使用规范：', bold=True)
add_api_table(
    ['状态码', '含义', '说明'],
    [
        ('200', '成功', '请求正常处理'),
        ('400', '参数错误', '请求参数不合法'),
        ('401', '未认证', 'authToken 无效或过期'),
        ('404', '不存在', '请求的资源不存在'),
        ('500', '服务端错误', '服务端内部异常'),
    ],
    col_widths=[2.5, 3, 10.5]
)

# ================================================================
# 十三、接口总览表
# ================================================================
add_heading_styled('十三、接口总览表', level=1)

overview_table = doc.add_table(rows=18, cols=5)
overview_table.style = 'Light Grid Accent 1'
overview_table.alignment = WD_TABLE_ALIGNMENT.CENTER

overview_headers = ['#', '接口名称', '方法', 'URL', '状态']
for i, h in enumerate(overview_headers):
    cell = overview_table.rows[0].cells[i]
    cell.text = ''
    p = cell.paragraphs[0]
    run = p.add_run(h)
    run.bold = True
    run.font.size = Pt(9)
    run.font.name = '微软雅黑'
    run.element.rPr.rFonts.set(qn('w:eastAsia'), '微软雅黑')
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    set_cell_shading(cell, 'D9E2F3')

overview_data = [
    ('1', '登录 / 注册', 'POST', '/gotalk/api/login', '✅ 已对接'),
    ('2', '聊天会话列表', 'GET', '/gotalk/api/chat/list', '✅ 已对接'),
    ('3', '聊天消息列表', 'GET', '/gotalk/api/chat/messages', '✅ 已对接'),
    ('4', '发送消息', 'POST', '/gotalk/api/chat/send', '✅ 已对接'),
    ('5', '通讯录列表', 'GET', '/gotalk/api/contacts', '✅ 已对接'),
    ('6', '搜索联系人', 'GET', '/gotalk/api/contacts/search', '✅ 已对接'),
    ('7', '搜索消息', 'GET', '/gotalk/api/message/search', '✅ 已对接'),
    ('8', '用户资料', 'GET', '/gotalk/api/user/profile', '❌ 待实现'),
    ('9', '更新资料', 'PUT', '/gotalk/api/user/profile', '❌ 待实现'),
    ('10', '动态列表', 'GET', '/gotalk/api/feed/list', '❌ 待实现'),
    ('11', '发布动态', 'POST', '/gotalk/api/feed/publish', '❌ 待实现'),
    ('12', '点赞动态', 'POST', '/gotalk/api/feed/like', '❌ 待实现'),
    ('13', '评论动态', 'POST', '/gotalk/api/feed/comment', '❌ 待实现'),
    ('14', '语伴推荐', 'GET', '/gotalk/api/partner/list', '❌ 待实现'),
    ('15', '速配请求', 'POST', '/gotalk/api/partner/match', '❌ 待实现'),
    ('16', '房间列表', 'GET', '/gotalk/api/rooms/list', '❌ 待实现'),
    ('17', '创建群聊', 'POST', '/gotalk/api/group/create', '❌ 待实现'),
]

for r, row in enumerate(overview_data):
    for c, val in enumerate(row):
        cell = overview_table.rows[r + 1].cells[c]
        cell.text = ''
        p = cell.paragraphs[0]
        run = p.add_run(val)
        run.font.size = Pt(9)
        run.font.name = '微软雅黑'
        run.element.rPr.rFonts.set(qn('w:eastAsia'), '微软雅黑')
        if c == 4:
            if '✅' in val:
                run.font.color.rgb = RGBColor(0x2E, 0x7D, 0x32)
            else:
                run.font.color.rgb = RGBColor(0xCC, 0x55, 0x00)

# 设置列宽
col_widths = [1.2, 4.5, 1.5, 6.5, 2.3]
for i, w in enumerate(col_widths):
    for row in overview_table.rows:
        row.cells[i].width = Cm(w)

# 保存文件
output_path = '/Users/minmz/flutter/gotalk/GoTalk_API_Documentation.docx'
doc.save(output_path)
print(f'✅ 文档已生成: {output_path}')
