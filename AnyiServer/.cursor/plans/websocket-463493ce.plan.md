---
name: WebSocket 医患问诊系统实现方案
overview: ""
todos:
  - id: d172a1a4-9521-469f-bd15-cbbc3a65b342
    content: 安装 socket.io 依赖
    status: pending
  - id: 3008d220-ed89-4adc-bcee-16231c132360
    content: 创建数据库表结构（consultations、messages、修改 users）
    status: pending
  - id: fdbc85fc-5f0d-492b-baea-875f3873b8f3
    content: 在 server.js 中集成 socket.io
    status: pending
  - id: 1c61a57d-10b7-4b2c-bd9e-d481c1a1c9f5
    content: 创建 WebSocket 事件处理器 utils/socketHandler.js
    status: pending
  - id: 2bdf1869-3ba7-4e98-a341-d74b8cb47065
    content: 创建问诊业务逻辑 controller/consultation.js
    status: pending
  - id: 3879b290-9401-40cf-910c-56a97a3142e9
    content: 创建问诊路由 routes/consultation.js
    status: pending
  - id: 8bdaeac7-0dc2-4a21-8bf9-9c07c6471fa8
    content: 增强认证中间件支持医生权限验证
    status: pending
  - id: 076f6cf2-001c-48b3-aede-b446f2b91f67
    content: 在 server.js 中注册问诊路由
    status: pending
---

# WebSocket 医患问诊系统实现方案

## 系统架构

```mermaid
sequenceDiagram
    participant User as 用户端
    participant Server as WebSocket服务器
    participant DB as MySQL数据库
    participant Doctor as 医生端
    
    User->>Server: 发起问诊请求
    Server->>DB: 创建问诊记录(pending)
    Server->>Doctor: 广播新问诊通知
    Doctor->>Server: 查看等待队列
    Doctor->>Server: 接单(consultation_id)
    Server->>DB: 更新问诊状态(active)
    Server->>User: 通知匹配成功
    User->>Server: 发送消息
    Server->>DB: 保存消息
    Server->>Doctor: 转发消息
    Doctor->>Server: 回复消息
    Server->>DB: 保存消息
    Server->>User: 转发消息
```



## 实现步骤

### 1. 数据库设计

需要创建以下数据表：**用户表修改 (users)**

- 添加 `role` 字段：ENUM('patient', 'doctor') DEFAULT 'patient'

**问诊表 (consultations)**

```sql
- id: 主键
- consultation_id: UUID 唯一标识
- patient_id: 患者 user_id
- doctor_id: 医生 user_id (可为空)
- status: ENUM('pending', 'active', 'completed', 'cancelled')
- created_at: 创建时间
- updated_at: 更新时间
```

**消息表 (messages)**

```sql
- id: 主键
- message_id: UUID 唯一标识
- consultation_id: 关联问诊 ID
- sender_id: 发送者 user_id
- content: 消息内容
- message_type: ENUM('text', 'image', 'file')
- created_at: 发送时间
```



### 2. 安装依赖

在 `package.json` 中添加 socket.io：

```bash
npm install socket.io
```



### 3. 服务器集成 (server.js)

- 将 Express app 与 HTTP server 结合
- 初始化 socket.io 实例
- 配置 CORS 允许跨域连接
- 监听 HTTP server 而非 Express app

### 4. WebSocket 连接管理

创建 `utils/socketHandler.js`：

- 用户连接时的身份验证（JWT token）
- 维护在线用户映射 Map<user_id, socket_id>
- 区分医生和患者连接

### 5. 问诊业务逻辑

创建 `controller/consultation.js`：

- **用户端功能**：
- 发起问诊：创建 pending 状态记录
- 获取当前问诊状态
- 结束问诊
- **医生端功能**：
- 获取等待队列（pending 状态列表）
- 接单：更新 consultation 状态为 active
- 获取我的问诊列表
- 结束问诊

### 6. WebSocket 事件处理

**客户端 → 服务器事件**：

- `create_consultation`: 用户发起问诊
- `accept_consultation`: 医生接单
- `send_message`: 发送消息
- `end_consultation`: 结束问诊

**服务器 → 客户端事件**：

- `new_consultation`: 通知医生有新问诊
- `consultation_accepted`: 通知用户被接单
- `receive_message`: 接收消息
- `consultation_ended`: 问诊结束通知

### 7. 路由接口

创建 `routes/consultation.js`：

- `POST /consultation/create`: 发起问诊
- `GET /consultation/pending`: 获取等待队列（医生）
- `POST /consultation/accept`: 接单（医生）
- `GET /consultation/my`: 获取我的问诊列表
- `GET /consultation/:id/messages`: 获取历史消息
- `POST /consultation/:id/end`: 结束问诊

### 8. 中间件增强

- 在 `middleware/auth.js` 中添加医生权限验证
- 添加 WebSocket 认证中间件

## 关键文件清单

- `server.js` - 集成 socket.io
- `utils/socketHandler.js` - WebSocket 事件处理
- `controller/consultation.js` - 问诊业务逻辑
- `routes/consultation.js` - RESTful API 路由
- `database/schema.sql` - 数据表结构
- `middleware/auth.js` - 权限验证增强

## 技术要点

1. **连接管理**：使用 Map 维护 user_id 与 socket.id 的映射关系