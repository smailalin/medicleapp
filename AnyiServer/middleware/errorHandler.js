const errorHandler = (err, req, res, next) => {
    console.error(err.stack); // 打印错误堆栈到控制台

    // 处理 JWT 验证失败的情况
    if (err.name === 'UnauthorizedError') {
        // 明确告诉前端这是 401 未授权
        return res.status(401).json({
            code: 'TOKEN_EXPIRED', // 给一个暗号
            message: '登录已过期，请重新登录'
        });
    }

    const statusCode = err.statusCode || 500; // 如果错误有状态码，则使用，否则默认为500
    const message = err.message || 'Internal Server Error'; // 如果错误有消息，则使用，否则默认为通用消息

    res.status(statusCode).json({
        success: false,
        message: message,
        // 在开发环境中可以包含错误堆栈，生产环境中不建议
        stack: process.env.NODE_ENV === 'development' ? err.stack : undefined
    });
};

module.exports = errorHandler;