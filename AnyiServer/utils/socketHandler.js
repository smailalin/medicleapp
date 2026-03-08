const jwt = require('jsonwebtoken');

// 存储 io 实例的变量
let ioInstance = null;
// 存储在线用户 (key 是 user_id, value 是 socket实例)
const onlineUsers = new Map();

// 初始化 Socket.IO 处理器
const initializeSocketHandler = (io) => {
  ioInstance = io;

  // --- 中间件：验证 Token ---
  io.use((socket, next) => {
    // 前端发起的 auth: { token: '...' }
    const token = socket.handshake.auth.token;

    if (!token) {
      return next(new Error('未提供认证令牌 (Token)'));
    }

    // 验证 JWT
    jwt.verify(token, process.env.JWT_SECRET || 'dev_secret_key', (err, decoded) => {
      if (err) {
        return next(new Error('无效的 Token，请重新登录'));
      }
      // 将解码后的用户信息（如 user_id, role）挂载到 socket 对象上
      socket.user = decoded;
      next();
    });
  });

  // --- 客户端连接成功 ---
  io.on('connection', (socket) => {
    // 适配用户 (user_id) 和 管理员 (id)
    const userId = socket.user.user_id || socket.user.id;
    console.log(`✅ 用户/管理员 ${userId} 连入 Socket，Socket ID: ${socket.id}`);

    // 将用户加入在线列表
    onlineUsers.set(userId, socket);

    /**
     * 加入聊天室 (生成/进入房间)
     * 前端通常在进入问诊详情页或开始问诊时发这个事件
     */
    socket.on('joinChat', (orderId) => {
      if (!orderId) return;
      
      // 这里的 orderId 就是聊天室的唯一 ID
      socket.join(orderId);
      console.log(`[Socket] 用户 ${userId} (Role: ${socket.user.role}) 已加入房间: ${orderId}`);
    });

    /**
     * 发送消息
     */
    socket.on('sendMessage', (data) => {
      const { orderId, content, type } = data;
      if (!orderId || !content) return;

      console.log(`💬 来自 ${userId} 的消息 (房间 ${orderId}):`, content);

      // 将消息转发给房间内的所有人（包括医生和患者）
      // 使用 io.to(orderId) 会发给所有人；使用 socket.to(orderId) 不会发给自己
      io.to(orderId).emit('receiveMessage', {
        sender_id: userId,
        content,
        type: type || 'text',
        created_at: new Date()
      });
    });

    // --- 断开连接 ---
    socket.on('disconnect', (reason) => {
      console.log(`🔌 用户 ${userId} 断开连接: ${reason}`);
      onlineUsers.delete(userId);
    });
  });
};

// 获取 io 实例的辅助函数
const getIO = () => {
  if (!ioInstance) {
    throw new Error('Socket.IO 尚未初始化！');
  }
  return ioInstance;
};

module.exports = initializeSocketHandler;
module.exports.getIO = getIO;
module.exports.onlineUsers = onlineUsers; // 导出在线用户列表供其他 controller 使用