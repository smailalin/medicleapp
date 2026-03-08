const { createClient } = require('redis');

const redisClient = createClient({
  url: process.env.REDIS_URL || 'redis://127.0.0.1:6379',
  socket: {
    reconnectStrategy: (retries) => {
      if (retries === 20) {
        console.error('Redis连接重试次数已达上限');
        return new Error('Redis连接重试次数已达上限');
      }
      console.log(`Redis正在重连... 第${retries}次尝试`);
      return Math.min(retries * 100, 3000);
    },
    connectTimeout: 10000,
  },
});

redisClient.on('error', (err) => {
  console.error('Redis客户端错误:', err);
});

redisClient.on('connect', () => {
  console.log('Redis客户端正在连接...');
});

redisClient.on('ready', () => {
  console.log('Redis客户端已就绪');
});

redisClient.on('end', () => {
  console.log('Redis客户端已断开连接');
});

const connectRedis = async () => {
  try {
    await redisClient.connect();
    console.log('Redis连接成功！');
  } catch (err) {
    console.error('Redis连接失败:', err.message);
    console.log('服务器将在没有Redis缓存的情况下继续运行');
  }
};

const disconnectRedis = async () => {
  try {
    await redisClient.disconnect();
    console.log('Redis已成功断开连接');
  } catch (err) {
    console.error('Redis断开连接错误:', err.message);
  }
};

module.exports = {
  redisClient,
  connectRedis,
  disconnectRedis
};
