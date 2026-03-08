# Redis 缓存使用指南

## 📦 已完成配置

1. ✅ 安装了 `redis` 包 (v5.11.0)
2. ✅ 创建了 Redis 配置文件 [config/redis.js](../config/redis.js)
3. ✅ 在 [.env](../.env) 中添加了 Redis 环境变量
4. ✅ 在 [server.js](../server.js) 中初始化了 Redis 连接

## 🚀 启动 Redis 服务

### macOS (使用 Homebrew)
```bash
# 安装 Redis
brew install redis

# 启动 Redis 服务
brew services start redis

# 验证 Redis 是否运行
redis-cli ping
# 应该返回: PONG
```

### 使用 Docker
```bash
# 运行 Redis 容器
docker run -d -p 6379:6379 --name anyi-redis redis:latest

# 停止 Redis
docker stop anyi-redis

# 启动已存在的 Redis
docker start anyi-redis
```

## 💡 在代码中使用 Redis

### 基本使用示例

```javascript
const { redisClient } = require('../config/redis');

// 1. 设置缓存（带过期时间）
await redisClient.set('user:123', JSON.stringify({
  id: 123,
  name: '张三',
  email: 'zhangsan@example.com'
}), { EX: 3600 }); // 1小时后过期

// 2. 获取缓存
const cachedUser = await redisClient.get('user:123');
if (cachedUser) {
  const user = JSON.parse(cachedUser);
  console.log('从缓存获取用户:', user);
}

// 3. 删除缓存
await redisClient.del('user:123');

// 4. 检查键是否存在
const exists = await redisClient.exists('user:123');

// 5. 设置过期时间
await redisClient.expire('user:123', 7200); // 2小时后过期

// 6. 批量操作
await redisClient.mSet([
  'user:1', JSON.stringify({ name: '用户1' }),
  'user:2', JSON.stringify({ name: '用户2' })
]);

// 7. 批量获取
const users = await redisClient.mGet(['user:1', 'user:2']);
```

### 在 Controller 中使用缓存

```javascript
const { redisClient } = require('../config/redis');
const db = require('../config/database');

// 获取用户信息（带缓存）
exports.getUserById = async (req, res) => {
  const { id } = req.params;
  const cacheKey = `user:${id}`;
  
  try {
    // 1. 先从缓存获取
    const cachedUser = await redisClient.get(cacheKey);
    if (cachedUser) {
      return res.json({
        source: 'cache',
        data: JSON.parse(cachedUser)
      });
    }
    
    // 2. 缓存不存在，从数据库查询
    const [rows] = await db.query('SELECT * FROM users WHERE id = ?', [id]);
    if (rows.length === 0) {
      return res.status(404).json({ message: '用户不存在' });
    }
    
    const user = rows[0];
    
    // 3. 存入缓存，过期时间1小时
    await redisClient.set(cacheKey, JSON.stringify(user), { EX: 3600 });
    
    res.json({
      source: 'database',
      data: user
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// 更新用户信息（清除缓存）
exports.updateUser = async (req, res) => {
  const { id } = req.params;
  const updateData = req.body;
  
  try {
    // 1. 更新数据库
    await db.query('UPDATE users SET ? WHERE id = ?', [updateData, id]);
    
    // 2. 删除缓存
    await redisClient.del(`user:${id}`);
    
    res.json({ message: '更新成功' });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};
```

### 缓存策略示例

#### 1. 缓存穿透保护
```javascript
// 使用空值缓存防止缓存穿透
const getUser = async (id) => {
  const cacheKey = `user:${id}`;
  const cached = await redisClient.get(cacheKey);
  
  if (cached) {
    const data = JSON.parse(cached);
    // 如果是空值标记，返回 null
    return data === 'NULL' ? null : data;
  }
  
  const [rows] = await db.query('SELECT * FROM users WHERE id = ?', [id]);
  const user = rows[0] || null;
  
  // 即使查询结果为空，也缓存（设置较短过期时间）
  await redisClient.set(
    cacheKey, 
    user ? JSON.stringify(user) : 'NULL',
    { EX: user ? 3600 : 60 } // 空值缓存1分钟，正常数据1小时
  );
  
  return user;
};
```

#### 2. 缓存预热
```javascript
// 应用启动时预加载热点数据
const warmUpCache = async () => {
  try {
    // 预加载热门医生列表
    const [doctors] = await db.query(
      'SELECT * FROM doctors WHERE status = "active" LIMIT 20'
    );
    
    for (const doctor of doctors) {
      await redisClient.set(
        `doctor:${doctor.id}`,
        JSON.stringify(doctor),
        { EX: 7200 } // 2小时
      );
    }
    
    console.log('Cache warm-up completed');
  } catch (err) {
    console.error('Cache warm-up failed:', err);
  }
};
```

#### 3. 分布式锁
```javascript
// 使用 Redis 实现简单的分布式锁
const acquireLock = async (key, ttl = 10) => {
  const lockKey = `lock:${key}`;
  const result = await redisClient.set(lockKey, '1', {
    NX: true, // 只在键不存在时设置
    EX: ttl   // 过期时间
  });
  return result === 'OK';
};

const releaseLock = async (key) => {
  const lockKey = `lock:${key}`;
  await redisClient.del(lockKey);
};

// 使用示例
if (await acquireLock('order:123')) {
  try {
    // 执行业务逻辑
    await processOrder(123);
  } finally {
    await releaseLock('order:123');
  }
}
```

## 🔧 常用 Redis 命令

```bash
# 连接 Redis CLI
redis-cli

# 查看所有键
KEYS *

# 查看特定模式的键
KEYS user:*

# 获取键的值
GET user:123

# 删除键
DEL user:123

# 查看键的剩余过期时间（秒）
TTL user:123

# 清空当前数据库
FLUSHDB

# 清空所有数据库
FLUSHALL

# 查看 Redis 信息
INFO
```

## 📊 缓存键命名规范

建议使用以下命名规范：

```
模块:资源:ID
例如：
- user:123          # 用户信息
- doctor:456        # 医生信息
- appointment:789   # 预约信息
- session:abc123    # 会话信息
- cache:hot:doctors # 热门医生缓存
```

## ⚠️ 注意事项

1. **序列化**：存储对象时使用 `JSON.stringify()`，读取时使用 `JSON.parse()`
2. **过期时间**：合理设置过期时间，避免缓存雪崩
3. **错误处理**：Redis 连接失败不应影响主业务流程
4. **内存管理**：定期清理无用缓存，监控 Redis 内存使用
5. **安全性**：生产环境建议设置 Redis 密码

## 🔍 监控与调试

```javascript
// 检查 Redis 连接状态
const checkRedisHealth = async () => {
  try {
    const ping = await redisClient.ping();
    console.log('Redis health:', ping); // 应该返回 'PONG'
    
    const info = await redisClient.info('memory');
    console.log('Redis memory info:', info);
  } catch (err) {
    console.error('Redis health check failed:', err);
  }
};
```
