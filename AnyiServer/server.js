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

// 鍒濆鍖?socket.io
const io = new Server(server, {
  cors: {
    origin: '*', // 鐢熶骇鐜璇烽厤缃叿浣撳煙鍚?
    methods: ['GET', 'POST']
  }
});

require('dotenv').config();
const port = process.env.PORT || 3000;

app.use(cors());
app.use(bodyParser.json());
app.use(bodyParser.urlencoded({ extended: true }));



// 灏?uploads 鐩綍璁剧疆涓洪潤鎬佽祫婧愮洰褰曪紝浣跨敤 /uploads 鍓嶇紑璁块棶
app.use('/uploads', express.static('uploads'));

// 閰嶇疆token瑙ｆ瀽涓棿浠讹紙express-jwt锛夊苟搴旂敤鍒板叏灞€璺敱锛涗腑闂翠欢鍐呴儴浣跨敤 unless 鎺掗櫎浜嗘棤闇€閴存潈鐨勬帴鍙?
const { authMiddleware } = require('./middleware/auth');
app.use(authMiddleware);  // 鍐嶈繘琛岃璇?

const userRouter = require('./routes/user');
app.use('/users', userRouter);

const articleRouter = require('./routes/article');
app.use('/article', articleRouter);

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

const errorHandler = require('./middleware/errorHandler');
app.use(errorHandler);

const aiRouter = require('./routes/ai');
app.use('/ai',aiRouter)

const medicinesRouter = require('./routes/medicines');
app.use('/medicines',medicinesRouter)

const drugorderRouter = require('./routes/drugorder');
app.use('/drugorder',drugorderRouter)


const getorderRouter = require('./routes/order');
app.use('/api',getorderRouter)

const mokepayRouter = require('./routes/mokepay');
app.use('/mokepay',mokepayRouter)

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

// 鍒濆鍖?WebSocket 澶勭悊
const initializeSocketHandler = require('./utils/socketHandler');
initializeSocketHandler(io);

// 鍒濆鍖?Redis 杩炴帴
connectRedis();

// 浣跨敤 HTTP server 鐩戝惉鑰岄潪 Express app
server.listen(port, () => {
  console.log(`Server is running on port ${port}`);
  console.log(`WebSocket server is ready`);
});
