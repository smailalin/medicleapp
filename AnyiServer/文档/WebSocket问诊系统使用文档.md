# WebSocket 医患问诊系统使用文档

## 系统概述

本系统实现了基于 Socket.io 的医患实时问诊功能，支持：
- 患者发起问诊请求
- 医生查看等待队列并接单
- 双方实时聊天通信
- 消息持久化存储
- 断线重连

## 数据库部署

首先需要执行数据库迁移脚本：

```bash
mysql -u 用户名 -p 数据库名 < database/schema.sql
```

或者手动在数据库中执行 `database/schema.sql` 文件中的 SQL 语句。

## API 接口文档

### 1. RESTful API

所有接口都需要在请求头中携带 JWT token：
```
Authorization: Bearer <token>
```

#### 1.1 发起问诊
```
POST /consultation/create
Content-Type: application/json

请求体：
{
  "chief_complaint": "头痛三天，伴有发热"
}

响应：
{
  "code": 200,
  "message": "问诊创建成功",
  "data": {
    "consultation_id": "uuid",
    "status": "pending"
  }
}
```

#### 1.2 获取等待队列（医生端）
```
GET /consultation/pending

响应：
{
  "code": 200,
  "message": "获取成功",
  "data": [
    {
      "consultation_id": "uuid",
      "patient_id": "user_id",
      "patient_name": "患者姓名",
      "patient_account": "账号",
      "patient_avatar": "头像URL",
      "chief_complaint": "主诉",
      "created_at": "2024-01-01 10:00:00"
    }
  ]
}
```

#### 1.3 医生接单
```
POST /consultation/accept
Content-Type: application/json

请求体：
{
  "consultation_id": "uuid"
}

响应：
{
  "code": 200,
  "message": "接单成功",
  "data": {
    "consultation_id": "uuid",
    "status": "active"
  }
}
```

#### 1.4 获取我的问诊列表
```
GET /consultation/my?status=active

查询参数：
- status: 可选，筛选状态（pending/active/completed/cancelled）

响应：
{
  "code": 200,
  "message": "获取成功",
  "data": [
    {
      "consultation_id": "uuid",
      "status": "active",
      "patient_id": "user_id",
      "doctor_id": "user_id",
      "chief_complaint": "主诉",
      // 患者看到医生信息，医生看到患者信息
      "doctor_name": "医生姓名",
      "doctor_avatar": "头像URL",
      "created_at": "时间"
    }
  ]
}
```

#### 1.5 获取问诊详情
```
GET /consultation/:consultation_id

响应：
{
  "code": 200,
  "message": "获取成功",
  "data": {
    "consultation_id": "uuid",
    "patient_id": "user_id",
    "doctor_id": "user_id",
    "status": "active",
    "chief_complaint": "主诉",
    "patient_name": "患者姓名",
    "doctor_name": "医生姓名",
    "created_at": "时间",
    "updated_at": "时间"
  }
}
```

#### 1.6 获取历史消息
```
GET /consultation/:consultation_id/messages?limit=50&offset=0

查询参数：
- limit: 每页数量，默认 50
- offset: 偏移量，默认 0

响应：
{
  "code": 200,
  "message": "获取成功",
  "data": [
    {
      "message_id": "uuid",
      "consultation_id": "uuid",
      "sender_id": "user_id",
      "sender_name": "发送者姓名",
      "sender_avatar": "头像URL",
      "content": "消息内容",
      "message_type": "text",
      "created_at": "时间"
    }
  ]
}
```

#### 1.7 结束问诊
```
POST /consultation/:consultation_id/end

响应：
{
  "code": 200,
  "message": "问诊已结束",
  "data": {
    "consultation_id": "uuid",
    "status": "completed"
  }
}
```

#### 1.8 取消问诊（患者未接单前）
```
POST /consultation/:consultation_id/cancel

响应：
{
  "code": 200,
  "message": "问诊已取消",
  "data": {
    "consultation_id": "uuid",
    "status": "cancelled"
  }
}
```

### 2. WebSocket 接口

#### 2.1 连接

**客户端连接示例：**

```javascript
import io from 'socket.io-client';

const socket = io('http://localhost:3000', {
  auth: {
    token: 'your-jwt-token'  // 必须提供有效的 JWT token
  }
});

// 监听连接成功
socket.on('connect', () => {
  console.log('Connected to server');
});

// 监听连接错误
socket.on('connect_error', (error) => {
  console.error('Connection error:', error.message);
});
```

#### 2.2 客户端发送事件

##### 2.2.1 发起问诊
```javascript
socket.emit('create_consultation', {
  chief_complaint: '头痛三天，伴有发热'
}, (response) => {
  if (response.success) {
    console.log('问诊创建成功', response.consultation_id);
  } else {
    console.error('创建失败', response.message);
  }
});
```

##### 2.2.2 医生接单
```javascript
socket.emit('accept_consultation', {
  consultation_id: 'uuid'
}, (response) => {
  if (response.success) {
    console.log('接单成功');
  } else {
    console.error('接单失败', response.message);
  }
});
```

##### 2.2.3 发送消息
```javascript
socket.emit('send_message', {
  consultation_id: 'uuid',
  content: '你好，请问有什么可以帮助你的？',
  message_type: 'text'  // text/image/file
}, (response) => {
  if (response.success) {
    console.log('消息发送成功', response.message_id);
  }
});
```

##### 2.2.4 重新加入问诊房间（断线重连）
```javascript
socket.emit('rejoin_consultation', {
  consultation_id: 'uuid'
}, (response) => {
  if (response.success) {
    console.log('重新加入成功');
  }
});
```

##### 2.2.5 结束问诊
```javascript
socket.emit('end_consultation', {
  consultation_id: 'uuid'
}, (response) => {
  if (response.success) {
    console.log('问诊已结束');
  }
});
```

#### 2.3 服务器推送事件

##### 2.3.1 新问诊通知（医生端接收）
```javascript
socket.on('new_consultation', (data) => {
  console.log('有新问诊', data);
  // data: {
  //   consultation_id: 'uuid',
  //   patient_id: 'user_id',
  //   patient_name: '患者姓名',
  //   chief_complaint: '主诉',
  //   created_at: '时间'
  // }
});
```

##### 2.3.2 问诊被接单通知
```javascript
socket.on('consultation_accepted', (data) => {
  console.log('问诊已被接单', data);
  // data: {
  //   consultation_id: 'uuid',
  //   doctor_id: 'user_id',
  //   doctor_name: '医生姓名',
  //   message: '医生已接单，可以开始咨询'
  // }
});
```

##### 2.3.3 问诊已被其他医生接单（医生端）
```javascript
socket.on('consultation_taken', (data) => {
  console.log('问诊已被其他医生接单', data.consultation_id);
  // 从等待队列中移除该问诊
});
```

##### 2.3.4 接收消息
```javascript
socket.on('receive_message', (data) => {
  console.log('收到新消息', data);
  // data: {
  //   message_id: 'uuid',
  //   consultation_id: 'uuid',
  //   sender_id: 'user_id',
  //   sender_name: '发送者姓名',
  //   content: '消息内容',
  //   message_type: 'text',
  //   created_at: '时间'
  // }
});
```

##### 2.3.5 问诊结束通知
```javascript
socket.on('consultation_ended', (data) => {
  console.log('问诊已结束', data);
  // data: {
  //   consultation_id: 'uuid',
  //   ended_by: 'user_id',
  //   message: '问诊已结束'
  // }
});
```

## 完整流程示例

### 患者端流程

```javascript
import io from 'socket.io-client';

// 1. 连接 WebSocket
const socket = io('http://localhost:3000', {
  auth: { token: userToken }
});

// 2. 监听连接成功
socket.on('connect', () => {
  console.log('已连接');
  
  // 3. 发起问诊
  socket.emit('create_consultation', {
    chief_complaint: '头痛三天，伴有发热'
  }, (response) => {
    if (response.success) {
      const consultationId = response.consultation_id;
      console.log('问诊已创建，等待医生接单...');
      
      // 4. 监听医生接单
      socket.on('consultation_accepted', (data) => {
        if (data.consultation_id === consultationId) {
          console.log(`医生 ${data.doctor_name} 已接单`);
          
          // 5. 发送消息
          socket.emit('send_message', {
            consultation_id: consultationId,
            content: '医生您好，我头痛三天了'
          });
        }
      });
      
      // 6. 接收消息
      socket.on('receive_message', (message) => {
        console.log(`${message.sender_name}: ${message.content}`);
      });
      
      // 7. 监听问诊结束
      socket.on('consultation_ended', (data) => {
        console.log('问诊已结束');
      });
    }
  });
});
```

### 医生端流程

```javascript
import io from 'socket.io-client';

// 1. 连接 WebSocket（医生身份）
const socket = io('http://localhost:3000', {
  auth: { token: doctorToken }
});

// 2. 监听新问诊通知
socket.on('new_consultation', (consultation) => {
  console.log('收到新问诊:', consultation);
  
  // 显示在等待队列中，医生可选择接单
  displayInQueue(consultation);
});

// 3. 医生选择接单
function acceptConsultation(consultationId) {
  socket.emit('accept_consultation', {
    consultation_id: consultationId
  }, (response) => {
    if (response.success) {
      console.log('接单成功');
      
      // 4. 接收患者消息
      socket.on('receive_message', (message) => {
        if (message.consultation_id === consultationId) {
          console.log(`患者: ${message.content}`);
        }
      });
      
      // 5. 回复患者
      socket.emit('send_message', {
        consultation_id: consultationId,
        content: '您好，请详细描述一下症状'
      });
    }
  });
}

// 6. 结束问诊
function endConsultation(consultationId) {
  socket.emit('end_consultation', {
    consultation_id: consultationId
  }, (response) => {
    if (response.success) {
      console.log('问诊已结束');
    }
  });
}
```

## 用户角色管理

### 设置用户为医生

需要在数据库中手动设置用户角色：

```sql
-- 将用户设置为医生
UPDATE users SET role = 'doctor' WHERE user_id = '目标用户ID';

-- 查询所有医生
SELECT * FROM users WHERE role = 'doctor';
```

## 注意事项

1. **身份验证**：所有 WebSocket 连接和 API 请求都需要有效的 JWT token
2. **CORS 配置**：生产环境请修改 `server.js` 中的 CORS 配置，不要使用 `*`
3. **断线重连**：客户端应实现断线重连逻辑，重连后使用 `rejoin_consultation` 事件重新加入房间
4. **消息持久化**：所有消息都会保存到数据库，可通过 API 获取历史记录
5. **房间机制**：每个问诊都有独立的房间，只有参与者能收到消息
6. **状态管理**：问诊有四种状态：
   - `pending`: 等待医生接单
   - `active`: 进行中
   - `completed`: 已完成
   - `cancelled`: 已取消

## 测试建议

1. 创建至少两个测试账号，一个患者、一个医生
2. 将医生账号的 role 字段设置为 'doctor'
3. 使用两个浏览器或设备分别登录
4. 患者端发起问诊，医生端应收到通知
5. 医生接单后，双方可以实时聊天
6. 测试断线重连功能

## 扩展功能建议

1. 添加图片/文件上传功能
2. 添加消息已读状态
3. 添加消息撤回功能
4. 添加评价系统
5. 添加医生在线状态显示
6. 添加排队人数显示
7. 添加消息提醒（声音/桌面通知）

