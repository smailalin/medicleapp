# WebSocket 实时通讯流程详细指南 (Socket.IO)

本指南旨在为新手详细梳理项目中 WebSocket（使用 Socket.IO）的通讯全流程。涵盖了从建立连接到消息推送的每一个步骤，并标注了开发中需要注意的关键点。

---

## 1. 核心概念与角色

在本项目中，实时通讯主要由以下两个部分组成：

- **服务端 (AnyiServer)**：使用 `socket.io` 实现。负责管理连接、验证身份、管理房间以及推送消息。
- **前端 (medical-app)**：使用 `socket.io-client` 实现。负责发起连接、加入房间以及监听服务端推送的消息。

---

## 2. 通讯全流程拆解

### 第一步：建立连接与身份验证 (Authentication)

为了安全，并不是任何人都能连接 Socket。我们在连接时会携带 JWT Token。

**【前端逻辑】 (`src/utils/socket.ts`)**

```typescript
// 连接时将 token 放入 auth 对象中发给后端
socket = io("http://localhost:3000", {
  auth: {
    token: userStore.userInfo?.token,
  },
});
```

**【后端逻辑】 (`utils/socketHandler.js`)**
服务端使用中间件拦截连接请求，验证 Token 是否合法。

```javascript
io.use((socket, next) => {
  const token = socket.handshake.auth.token;
  jwt.verify(token, "your_secret", (err, decoded) => {
    if (err) return next(new Error("验证失败"));
    socket.user = decoded; // 将用户信息挂载到 socket 实例上
    next();
  });
});
```

---

### 第二步：加入房间 (Joining Room)

为了确保消息只发给特定的人（例如：只有参与这笔订单的医生和患者），我们使用了“房间（Room）”的概念。

**【原则】**：一个问诊订单（`order_no`）就是一个房间。

**【前端逻辑】 (`RoomPage.vue` / `messageDetail.vue`)**
进入聊天页后，前端主动发送一个 `joinChat` 事件，告诉后端我要进入哪个订单的房间。

```javascript
// 前端发送：我要加入这个订单的房间
socket.emit("joinChat", order_no);
```

**【后端逻辑】 (`utils/socketHandler.js`)**
后端收到后，调用 `socket.join` 方法。

```javascript
socket.on("joinChat", (orderId) => {
  socket.join(orderId); // 核心代码：将当前 socket 实例加入对应的房间
  console.log(`用户已加入房间: ${orderId}`);
});
```

---

### 第三步：发送消息 (Sending Message)

本项目采用的是 **“HTTP 接口持久化 + Socket 实时推送”** 的模式。

**流程如下**：

1.  前端调用 `POST /room/sendMessage` 接口（HTTP 请求）。
2.  后端将消息存入数据库（持久化）。
3.  **关键点**：后端存入成功后，在接口内部调用 Socket.IO 向房间推送消息。

**【后端逻辑】 (`controller/room.js`)**

```javascript
exports.sendMessage = async (req, res) => {
  // 1. 存入数据库
  const [result] = await pool.query('INSERT INTO ...');

  // 2. 实时推送给房里的所有人
  const io = getIO();
  const order_no = ...; // 获取订单号
  io.to(order_no).emit('receiveMessage', newMessageData); // 向指定房间广播

  res.send({ code: 200, data: newMessageData });
};
```

---

### 第四步：接收消息 (Receiving Message)

前端通过“监听”来获取后端推送过来的新消息。

**【前端逻辑】 (`RoomPage.vue` / `messageDetail.vue`)**

```javascript
// 监听 backend 发出的 'receiveMessage' 事件
socket.on("receiveMessage", (data) => {
  console.log("收到新消息了！", data);
  // 1. 可能是刷新整个列表：roomMessageRef.value?.getMessages()
  // 2. 或者是直接 push 到本地列表：messages.value.push(data)
});
```

---

## 3. 注意事项 (非常重要！)

### ① 竞争条件 (Race Condition)

- **现象**：有时页面刚打开，`emit('joinChat')` 发出去了，但 Socket 还没连上，导致加入房间失败，收不到消息。
- **对策**：确保 `connect()` 执行后再进行 `emit`。在 Vue 中，可以将 `connect()` 放在 `setup` 顶层，并使用 `watch` 监听订单号变化来触发 `joinChat`。

### ② 消息重复

- **现象**：自己发了一条消息，结果界面上出现了两条。
- **对策**：如果前端在接口成功后手动往列表里 `push` 了一次，而 Socket 监听到又 `push` 了一次，就会重复。**建议：统一交给 Socket 监听器来更新界面列表。**

### ③ 离开页面时的清理

- **现象**：离开聊天页后，如果不取消监听，下次进入可能会绑定多个监听器。
- **对策**：在 `onBeforeUnmount` 周期内调用 `socket.off('receiveMessage')`。

### ④ 区分“我”和“他人”

- 前端在渲染消息时，需要根据 `sender_id` (消息发送者 ID) 和 `myUserId` (我的 ID) 进行对比，来决定气泡是靠左还是靠右（`me` 或 `other`）。

---

## 4. 总结

| 动作               | 发起方 | 目标   | 目的                             |
| :----------------- | :----- | :----- | :------------------------------- |
| **connect**        | 前端   | 服务端 | 建立长连接并验证身份             |
| **joinChat**       | 前端   | 服务端 | 声明我要接收哪个订单的消息       |
| **REST API**       | 前端   | 服务端 | 提交新消息并存入数据库           |
| **receiveMessage** | 服务端 | 前端   | 后端主动把新消息推给房间内所有人 |

希望这份文档能帮你快速掌握项目里的实时通讯逻辑！如有疑问，随时在调试控制台查看日志输出。
