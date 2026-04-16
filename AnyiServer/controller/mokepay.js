const pool = require('../config/database')
const OrderGenerator = require('../utils/orderGenerator')

// 创建模拟支付订单（图文问诊 + moke 支付）
exports.createPayOrder = async (req, res) => {
  const { user_id } = req.auth

  const {
    orderNo,
    real_name,
    gender,
    birthday,
    age,
    id_card,
    illness,
    illnessFlag,
    illnessTime,
    department,
    subdepartment,
    price: bodyPrice,
    attachments,
  } = req.body

  if (!real_name || !gender || !illness) {
    return res.status(400).send({
      code: 400,
      message: '缺少必要的问诊信息(姓名、性别或病情描述)',
      data: null,
    })
  }

  const orderNumber = orderNo || OrderGenerator()
  const serviceType = '图文问诊'
  const serviceName = '图文问诊'
  const payMethod = 'moke'
  const orderStatus = 'pending_payment'
  const price = typeof bodyPrice === 'number' ? bodyPrice : 39

  let connection

  try {
    connection = await pool.getConnection()
    await connection.beginTransaction()

    const insertInfoSql = `
      INSERT INTO consultation_info
        (user_id, order_no, real_name, gender, birthday, age, id_card_hash, illness, illnessFlag, illnessTime, department, subdepartment, attachments)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    `

    const [infoResult] = await connection.query(insertInfoSql, [
      user_id,
      orderNumber,
      real_name,
      gender,
      birthday,
      age,
      id_card,
      illness,
      illnessFlag,
      illnessTime,
      department,
      subdepartment,
      JSON.stringify(attachments || []),
    ])

    const consultationInfoId = infoResult.insertId

    const insertOrderSql = `
      INSERT INTO consultation_orders
        (order_no, user_id, service_name, price, order_status, pay_method, consultation_info_id, pay_time)
      VALUES (?, ?, ?, ?, ?, ?, ?, NOW())
    `

    await connection.query(insertOrderSql, [
      orderNumber,
      user_id,
      serviceName,
      price,
      orderStatus,
      payMethod,
      consultationInfoId,
    ])

    await connection.commit()

    return res.send({
      code: 200,
      message: '模拟支付订单创建成功',
      data: {
        orderNumber,
        consultationInfoId,
        serviceType,
        serviceName,
        payMethod,
        orderStatus,
        price,
      },
    })
  } catch (error) {
    if (connection) {
      try {
        await connection.rollback()
      } catch (rollbackError) {
        console.error('回滚事务失败:', rollbackError)
      }
    }

    console.error('创建模拟支付订单失败:', error)
    return res.status(500).send({
      code: 500,
      message: '创建模拟支付订单失败',
    })
  } finally {
    if (connection) {
      connection.release()
    }
  }
}


exports.payOrder = async (req, res) => {
  // 调用这个接口的时候就根据订单号来更新订单状态，将订单的状态改为 paid
  // 然后在此查看这个订单，如果这个订单为 paid，就往 chat_sessions 插入用户的基本数据，等待医生端的接入
  const { orderId } = req.body

  if (!orderId) {
    return res.status(400).send({
      code: 400,
      message: '缺少订单号',
    })
  }

  try {
    // 1. 更新问诊订单状态为已支付（模拟支付）
    const [updateResult] = await pool.query(
      `
        UPDATE consultation_orders
        SET order_status = 'paid',
            pay_method = 'moke',
            pay_time = NOW()
        WHERE order_no = ?
      `,
      [orderId]
    )

    if (updateResult.affectedRows === 0) {
      return res.status(404).send({
        code: 404,
        message: '订单不存在',
      })
    }

    // 2. 查询订单，确认状态，并获取 user_id
    const [orderRows] = await pool.query(
      `
        SELECT order_no, user_id, order_status
        FROM consultation_orders
        WHERE order_no = ?
        LIMIT 1
      `,
      [orderId]
    )

    if (!orderRows.length) {
      return res.status(404).send({
        code: 404,
        message: '订单不存在',
      })
    }

    const order = orderRows[0]

    if (order.order_status !== 'paid') {
      return res.status(400).send({
        code: 400,
        message: '订单未支付成功',
      })
    }

    const userId = order.user_id

    // 3. 如果还没有 chat_sessions 记录，则创建一条“待接入”的会话
    const [sessionRows] = await pool.query(
      'SELECT * FROM chat_sessions WHERE user_id = ? AND order_no = ?',
      [userId, orderId]
    )

    let session = null

    if (sessionRows.length > 0) {
      session = sessionRows[0]
    } else {
      const [insertResult] = await pool.query(
        'INSERT INTO chat_sessions (user_id, order_no) VALUES (?, ?)',
        [userId, orderId]
      )

      const [newRows] = await pool.query(
        'SELECT * FROM chat_sessions WHERE id = ?',
        [insertResult.insertId]
      )
      session = newRows[0] || null
    }

    return res.send({
      code: 200,
      message: '模拟支付成功，已创建问诊会话',
      data: {
        orderNo: orderId,
        orderStatus: order.order_status,
        session,
      },
    })
  } catch (err) {
    console.error('模拟支付处理失败:', err)
    return res.status(500).send({
      code: 500,
      message: '模拟支付失败',
    })
  }
}
