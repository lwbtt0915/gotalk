# GoTalk 后端接口文档

> **API Reference Specification**  
> 版本：v1.0 | 日期：2026-07-28

---

## 目录

- [一、通用规范](#一通用规范)
- [二、即时通讯（IM）说明](#二即时通讯im说明)
- [三、用户认证模块](#三用户认证模块)
  - [1. 登录 / 注册](#1-登录--注册)
- [四、聊天模块](#四聊天模块)
  - [2. 获取聊天会话列表](#2-获取聊天会话列表)
  - [3. 获取聊天消息（分页）](#3-获取聊天消息分页)
  - [4. 发送消息](#4-发送消息)
- [五、通讯录模块](#五通讯录模块)
  - [5. 获取通讯录联系人列表](#5-获取通讯录联系人列表)
  - [6. 搜索通讯录联系人](#6-搜索通讯录联系人)
- [六、消息搜索模块](#六消息搜索模块)
  - [7. 搜索消息](#7-搜索消息)
- [七、用户资料模块（待实现）](#七用户资料模块待实现)
  - [8. 获取用户个人资料](#8-获取用户个人资料)
  - [9. 更新用户个人资料](#9-更新用户个人资料)
- [八、动态 Feed 模块（待实现）](#八动态-feed-模块待实现)
  - [10. 获取动态列表](#10-获取动态列表)
  - [11. 发布动态](#11-发布动态)
  - [12. 点赞 / 取消点赞动态](#12-点赞--取消点赞动态)
  - [13. 评论动态](#13-评论动态)
- [九、语伴模块（待实现）](#九语伴模块待实现)
  - [14. 获取语伴推荐列表](#14-获取语伴推荐列表)
  - [15. 速配请求](#15-速配请求)
- [十、房间模块（待实现）](#十房间模块待实现)
  - [16. 获取房间列表](#16-获取房间列表)
- [十一、群聊模块（待实现）](#十一群聊模块待实现)
  - [17. 创建群聊](#17-创建群聊)
- [十二、错误响应规范](#十二错误响应规范)
- [十三、接口总览表](#十三接口总览表)

---

## 一、通用规范

### Base URL

```
开发环境：http://<host>:8080
```

> Android 模拟器中 `10.0.2.2` 等同宿主机 `localhost`

### 认证方式

除登录接口外，所有接口需在请求头中携带：

```
Authorization: Bearer {authToken}
```

### Content-Type

`POST` / `PUT` 请求统一使用：

```
Content-Type: application/json
```

---

## 二、即时通讯（IM）说明

项目集成了 **OpenIM SDK** 做实时消息收发。后端需要配合完成以下工作：

1. 部署 OpenIM 服务端，提供 `apiAddr`（如 `http://38.76.161.178:10002`）和 `wsAddr`（如 `ws://38.76.161.178:10001`）
2. 登录接口返回的 `imToken` 需由业务后端使用 OpenIM secret 签发，前端用 `userID + imToken` 登录 OpenIM
3. 聊天相关的 HTTP 接口（`chat/list`、`chat/messages`、`chat/send`）作为备选/补充方案，实时消息通过 OpenIM SDK 收发

---

## 三、用户认证模块

### 1. 登录 / 注册

| 项目 | 内容 |
|------|------|
| **请求方式** | `POST` |
| **URL** | `/gotalk/api/login` |
| **认证** | ❌ 无需认证 |
| **Content-Type** | `application/json` |
| **功能说明** | 手机号或邮箱+密码登录，若账号不存在则自动注册 |

**入参 (JSON Body)**：

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| `phone` | String | 二选一 | 11 位手机号 |
| `email` | String | 二选一 | 邮箱地址 |
| `password` | String | ✅ 必填 | 密码（需含字母+数字+特殊符号，≥6 位） |

**出参 (JSON)**：

```json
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
```

> `gender` 取值：`0`=未设置, `1`=男, `2`=女

---

## 四、聊天模块

### 2. 获取聊天会话列表

| 项目 | 内容 |
|------|------|
| **请求方式** | `GET` |
| **URL** | `/gotalk/api/chat/list` |
| **认证** | ✅ Bearer Token |

**入参**：无

**出参 (JSON)**：

```json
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
```

---

### 3. 获取聊天消息（分页）

| 项目 | 内容 |
|------|------|
| **请求方式** | `GET` |
| **URL** | `/gotalk/api/chat/messages` |
| **认证** | ✅ Bearer Token |

**入参 (Query)**：

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| `chatId` | String | ✅ 必填 | 会话 ID |
| `page` | int | 否 | 页码，默认 1 |
| `pageSize` | int | 否 | 每页条数，默认 20 |

**出参 (JSON)**：

```json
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
```

> `type` 可选值：`text` / `image` / `voice`

---

### 4. 发送消息

| 项目 | 内容 |
|------|------|
| **请求方式** | `POST` |
| **URL** | `/gotalk/api/chat/send` |
| **认证** | ✅ Bearer Token |

**入参 (JSON Body)**：

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| `chatId` | String | ✅ 必填 | 会话 ID |
| `content` | String | ✅ 必填 | 消息内容 |
| `type` | String | 否 | 消息类型，默认 `text` |

**出参 (JSON)**：

```json
{
  "data": {
    "msgId": "新消息ID",
    "timestamp": "2026-07-28T14:31:00Z"
  }
}
```

---

## 五、通讯录模块

### 5. 获取通讯录联系人列表

| 项目 | 内容 |
|------|------|
| **请求方式** | `GET` |
| **URL** | `/gotalk/api/contacts` |
| **认证** | ✅ Bearer Token |

**入参 (Query)**：

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| `page` | int | 否 | 页码，默认 1 |
| `pageSize` | int | 否 | 每页条数，默认 50 |

**出参 (JSON)**：

```json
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
```

---

### 6. 搜索通讯录联系人

| 项目 | 内容 |
|------|------|
| **请求方式** | `GET` |
| **URL** | `/gotalk/api/contacts/search` |
| **认证** | ✅ Bearer Token |

**入参 (Query)**：

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| `keyword` | String | ✅ 必填 | 搜索关键词（匹配用户名或备注） |
| `page` | int | 否 | 页码，默认 1 |
| `pageSize` | int | 否 | 每页条数，默认 20 |

**出参**：结构同 [接口 5](#5-获取通讯录联系人列表)

---

## 六、消息搜索模块

### 7. 搜索消息

| 项目 | 内容 |
|------|------|
| **请求方式** | `GET` |
| **URL** | `/gotalk/api/message/search` |
| **认证** | ✅ Bearer Token |

**入参 (Query)**：

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| `keyword` | String | 否 | 搜索关键词（匹配消息内容或用户昵称） |
| `nickname` | String | 否 | 按用户昵称精确筛选 |
| `startTime` | String | 否 | 起始时间（ISO 8601 格式） |
| `endTime` | String | 否 | 结束时间（ISO 8601 格式） |
| `page` | int | 否 | 页码，默认 1 |
| `pageSize` | int | 否 | 每页条数，默认 20 |

**出参 (JSON)**：

```json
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
```

---

## 七、用户资料模块（⚠️ 待实现）

### 8. 获取用户个人资料

| 项目 | 内容 |
|------|------|
| **请求方式** | `GET` |
| **URL** | `/gotalk/api/user/profile` |
| **认证** | ✅ Bearer Token |
| **功能说明** | 获取当前登录用户的个人资料详情 |

**出参 (JSON)**：

```json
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
```

---

### 9. 更新用户个人资料

| 项目 | 内容 |
|------|------|
| **请求方式** | `PUT` |
| **URL** | `/gotalk/api/user/profile` |
| **认证** | ✅ Bearer Token |
| **功能说明** | 更新当前用户的个人资料（全部字段可选） |

**入参 (JSON Body)**：

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| `nickname` | String | 否 | 昵称 |
| `avatar` | String | 否 | 头像 URL |
| `gender` | int | 否 | 0=未设置, 1=男, 2=女 |
| `birthday` | String | 否 | 生日 |
| `signature` | String | 否 | 个性签名 |
| `location` | String | 否 | 所在地 |

**出参**：返回更新后的用户资料（结构同接口 8）

---

## 八、动态 Feed 模块（⚠️ 待实现）

### 10. 获取动态列表

| 项目 | 内容 |
|------|------|
| **请求方式** | `GET` |
| **URL** | `/gotalk/api/feed/list` |
| **认证** | ✅ Bearer Token |

**入参 (Query)**：

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| `type` | String | 否 | `friend`（关注）/ `discover`（发现），默认 `friend` |
| `page` | int | 否 | 页码，默认 1 |
| `pageSize` | int | 否 | 每页条数，默认 10 |

**出参 (JSON)**：

```json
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
```

---

### 11. 发布动态

| 项目 | 内容 |
|------|------|
| **请求方式** | `POST` |
| **URL** | `/gotalk/api/feed/publish` |
| **认证** | ✅ Bearer Token |

**入参 (JSON Body)**：

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| `text` | String | ✅ 必填 | 动态文字内容 |
| `sourceLang` | String | 否 | 源语言代码 |
| `targetLang` | String | 否 | 目标语言代码 |
| `images` | String[] | 否 | 图片 URL 列表 |

**出参 (JSON)**：

```json
{
  "data": {
    "postId": "新动态ID",
    "createdAt": "2026-07-28T15:00:00Z"
  }
}
```

---

### 12. 点赞 / 取消点赞动态

| 项目 | 内容 |
|------|------|
| **请求方式** | `POST` |
| **URL** | `/gotalk/api/feed/like` |
| **认证** | ✅ Bearer Token |

**入参 (JSON Body)**：

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| `postId` | String | ✅ 必填 | 动态 ID |
| `action` | String | ✅ 必填 | `like` / `unlike` |

**出参 (JSON)**：

```json
{
  "data": {
    "postId": "动态ID",
    "likeCount": 37,
    "isLiked": true
  }
}
```

---

### 13. 评论动态

| 项目 | 内容 |
|------|------|
| **请求方式** | `POST` |
| **URL** | `/gotalk/api/feed/comment` |
| **认证** | ✅ Bearer Token |

**入参 (JSON Body)**：

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| `postId` | String | ✅ 必填 | 动态 ID |
| `text` | String | ✅ 必填 | 评论内容 |

**出参 (JSON)**：

```json
{
  "data": {
    "commentId": "评论ID",
    "commentCount": 16,
    "createdAt": "2026-07-28T15:05:00Z"
  }
}
```

---

## 九、语伴模块（⚠️ 待实现）

### 14. 获取语伴推荐列表

| 项目 | 内容 |
|------|------|
| **请求方式** | `GET` |
| **URL** | `/gotalk/api/partner/list` |
| **认证** | ✅ Bearer Token |

**出参 (JSON)**：

```json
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
```

---

### 15. 速配请求

| 项目 | 内容 |
|------|------|
| **请求方式** | `POST` |
| **URL** | `/gotalk/api/partner/match` |
| **认证** | ✅ Bearer Token |
| **功能说明** | 发起速配，匹配一个语言学习伙伴 |

**入参 (JSON Body)**：

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| `sourceLang` | String | 否 | 我的语言 |
| `targetLang` | String | 否 | 想练习的语言 |

**出参 (JSON)**：

```json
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
```

> `status` 可能值：`matched`（已匹配）/ `waiting`（等待中）/ `timeout`（超时）

---

## 十、房间模块（⚠️ 待实现）

### 16. 获取房间列表

| 项目 | 内容 |
|------|------|
| **请求方式** | `GET` |
| **URL** | `/gotalk/api/rooms/list` |
| **认证** | ✅ Bearer Token |

**入参 (Query)**：

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| `tag` | String | 否 | 分类筛选（`语言学习`、`中文`、`EN`、`Game` 等） |
| `page` | int | 否 | 页码，默认 1 |
| `pageSize` | int | 否 | 每页条数，默认 20 |

**出参 (JSON)**：

```json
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
```

---

## 十一、群聊模块（⚠️ 待实现）

### 17. 创建群聊

| 项目 | 内容 |
|------|------|
| **请求方式** | `POST` |
| **URL** | `/gotalk/api/group/create` |
| **认证** | ✅ Bearer Token |
| **功能说明** | 选择多个联系人创建群聊 |

**入参 (JSON Body)**：

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| `name` | String | 否 | 群名称 |
| `memberIds` | String[] | ✅ 必填 | 群成员用户 ID 列表 |

**出参 (JSON)**：

```json
{
  "data": {
    "groupId": "新群ID",
    "name": "群名称",
    "memberCount": 5,
    "createdAt": "2026-07-28T15:30:00Z"
  }
}
```

---

## 十二、错误响应规范

所有接口在出错时统一返回以下 JSON 结构：

```json
{
  "message": "错误描述信息"
}
```

### HTTP 状态码规范

| 状态码 | 含义 | 说明 |
|--------|------|------|
| `200` | 成功 | 请求正常处理 |
| `400` | 参数错误 | 请求参数不合法 |
| `401` | 未认证 | `authToken` 无效或过期 |
| `404` | 不存在 | 请求的资源不存在 |
| `500` | 服务端错误 | 服务端内部异常 |

---

## 十三、接口总览表

| # | 接口名称 | 方法 | URL | 状态 |
|---|----------|------|-----|------|
| 1 | 登录 / 注册 | `POST` | `/gotalk/api/login` | ✅ 已对接 |
| 2 | 聊天会话列表 | `GET` | `/gotalk/api/chat/list` | ✅ 已对接 |
| 3 | 聊天消息列表 | `GET` | `/gotalk/api/chat/messages` | ✅ 已对接 |
| 4 | 发送消息 | `POST` | `/gotalk/api/chat/send` | ✅ 已对接 |
| 5 | 通讯录列表 | `GET` | `/gotalk/api/contacts` | ✅ 已对接 |
| 6 | 搜索联系人 | `GET` | `/gotalk/api/contacts/search` | ✅ 已对接 |
| 7 | 搜索消息 | `GET` | `/gotalk/api/message/search` | ✅ 已对接 |
| 8 | 用户资料 | `GET` | `/gotalk/api/user/profile` | ❌ 待实现 |
| 9 | 更新资料 | `PUT` | `/gotalk/api/user/profile` | ❌ 待实现 |
| 10 | 动态列表 | `GET` | `/gotalk/api/feed/list` | ❌ 待实现 |
| 11 | 发布动态 | `POST` | `/gotalk/api/feed/publish` | ❌ 待实现 |
| 12 | 点赞动态 | `POST` | `/gotalk/api/feed/like` | ❌ 待实现 |
| 13 | 评论动态 | `POST` | `/gotalk/api/feed/comment` | ❌ 待实现 |
| 14 | 语伴推荐 | `GET` | `/gotalk/api/partner/list` | ❌ 待实现 |
| 15 | 速配请求 | `POST` | `/gotalk/api/partner/match` | ❌ 待实现 |
| 16 | 房间列表 | `GET` | `/gotalk/api/rooms/list` | ❌ 待实现 |
| 17 | 创建群聊 | `POST` | `/gotalk/api/group/create` | ❌ 待实现 |

> **说明**：聊天相关 HTTP 接口（1-4）目前前端优先使用 OpenIM SDK 收发实时消息，HTTP 接口作为备选方案。
