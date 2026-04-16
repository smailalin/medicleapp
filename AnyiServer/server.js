const express = require('express');
const cors = require('cors');
const bodyParser = require('body-parser');
const http = require('http');
const path = require('path');
const { Server } = require('socket.io');

const app = express();
const server = http.createServer(app);

require('dotenv').config();
const { connectRedis } = require('./config/redis');

// 初始化 socket.io
const io = new Server(server, {
  cors: {
    origin: '*', // 生产环境请配置具体域名
    methods: ['GET', 'POST']
  }
});

require('dotenv').config();
const port = process.env.PORT || 3000;

app.use(cors());
app.use(bodyParser.json());
app.use(bodyParser.urlencoded({ extended: true }));



// 将 uploads 目录设置为静态资源目录，使用 /uploads 前缀访问
app.use('/uploads', express.static('uploads'));

// 配置 token 解析中间件（express-jwt）并应用到全局路由
const { authMiddleware } = require('./middleware/auth');
app.use(authMiddleware);  

const userRouter = require('./routes/user');
app.use('/users', userRouter);

const articleRouter = require('./routes/article');
app.use('/article', articleRouter);

const homeRouter = require('./routes/home');
app.use('/home', homeRouter);

const consultationRouter = require('./routes/consultation');
app.use('/consultation', consultationRouter);

const addressRouter = require('./routes/address');
app.use('/address', addressRouter);

const departmentRouter = require('./routes/department');
app.use('/department',departmentRouter);

const doctorRouter = require('./routes/doctor');
app.use('/doctor',doctorRouter)

const payRouter = require('./routes/pay')
app.use('/pay',payRouter)

const roomRouter = require('./routes/room')
app.use('/room',roomRouter)

const aiRouter = require('./routes/ai');
app.use('/ai',aiRouter)

const medicinesRouter = require('./routes/medicines');
app.use('/medicines',medicinesRouter)

const drugorderRouter = require('./routes/drugorder');
app.use('/drugorder',drugorderRouter)

const prescriptionRouter = require('./routes/prescription');
app.use('/prescription', prescriptionRouter);

const getorderRouter = require('./routes/order');
app.use('/api',getorderRouter)

const mokepayRouter = require('./routes/mokepay');
app.use('/mokepay',mokepayRouter)

const healthRecordRouter = require('./routes/healthRecord');
app.use('/health', healthRecordRouter);

const doctorAuthRouter = require('./routes/doctorAuth');
app.use('/doctor-auth', doctorAuthRouter);

const customerServiceUserRouter = require('./routes/customerService');
app.use('/customer-service', customerServiceUserRouter);

const adminRouter = require('./mgrouter/admin');
app.use('/admin', adminRouter);

const dashboardRouter = require('./mgrouter/dashboard');
app.use('/admin/dashboard', dashboardRouter);

const customerServiceRouter = require('./mgrouter/customerService');
app.use('/admin/customer-service', customerServiceRouter);

const medicineStockRouter = require('./mgrouter/medicineStock');
app.use('/admin/medicine-stock', medicineStockRouter);

const medicineCenterRouter = require('./mgrouter/medicineCenter');
app.use('/admin/medicine-center', medicineCenterRouter);

const articleAdminRouter = require('./mgrouter/article');
app.use('/admin/article', articleAdminRouter);

// 404 处理中间件（在所有路由之后）
app.use((req, res, next) => {
  res.status(404).json({
    code: 404,
    message: '请求的资源不存在',
    path: req.originalUrl
  });
});

// 错误处理中间件（必须在所有路由之后）
const errorHandler = require('./middleware/errorHandler');
app.use(errorHandler);

// 初始化 WebSocket 处理
const initializeSocketHandler = require('./utils/socketHandler');
initializeSocketHandler(io);

// 初始化 Redis 连接
connectRedis().then(() => {
    server.listen(port, () => {
        console.log(`Server is running on port ${port}`);
    });
}).catch(err => {
    console.error('Failed to connect to Redis:', err);
    // Even if Redis fails, we might still want to start the server
    server.listen(port, () => {
        console.log(`Server is running on port ${port} (Redis disconnected)`);
    });
});
