const pool = require('../config/database');

const { joinImgPath } = require('../utils/imgjoin.js');

exports.getMedicines = async (req, res) => {
    try {
        const { page = 1, pageSize = 10, name = '' } = req.query;
        const offset = (page - 1) * pageSize;
        const limit = parseInt(pageSize);

        let whereClause = 'WHERE m.status = 1';
        let queryParams = [];

        if (name) {
            whereClause += ' AND m.name LIKE ?';
            queryParams.push(`%${name}%`);
        }

        // 查询总数
        const [totalRows] = await pool.query(
            `SELECT COUNT(*) as total FROM medicines m ${whereClause}`,
            queryParams
        );
        const total = totalRows[0].total;

        // 查询分页数据
        const [rows] = await pool.query(
            `SELECT 
                m.*, 
                ps.price, 
                ps.stock_quantity, 
                ps.min_stock_threshold
             FROM medicines m
             LEFT JOIN medicine_prices_stocks ps ON m.id = ps.medicine_id
             ${whereClause}
             ORDER BY m.id DESC
             LIMIT ? OFFSET ?`,
            [...queryParams, limit, offset]
        );

        // 处理图片路径
        rows.forEach(row => {
            if (row.image_url) {
                row.image_url = joinImgPath(row.image_url);
            }
        });

        res.send({
            code: 200,
            message: '获取药品列表成功',
            data: {
                total,
                page: parseInt(page),
                pageSize: limit,
                rows
            }
        });
    } catch (err) {
        console.error('getMedicines Error:', err);
        res.status(500).send({
            code: 500,
            message: '服务器内部错误'
        });
    }
};
