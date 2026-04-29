const pool = require('../config/database');

exports.getorder = async (req, res) => {
  const { user_id } = req.auth;

  try {
    const sqlDrug = `
      SELECT
        o.id           AS order_id,
        o.order_no,
        DATE_FORMAT(o.order_time, '%Y-%m-%d %H:%i:%s')   AS order_time,
        o.total_price,
        o.status,
        o.previous_status,
        o.cancel_request_time,
        o.user_id,
        o.phone,
        o.receiver_name,
        o.province,
        o.city,
        o.district,
        o.street_address,
        DATE_FORMAT(o.created_at, '%Y-%m-%d %H:%i:%s')   AS created_at,
        i.id           AS item_id,
        i.drug_code,
        m.name         AS drug_name,
        i.num,
        i.unit_price,
        i.specification,
        i.image_url,
        i.comment,
        i.description,
        i.manufacturer
      FROM drugOrder o
      JOIN drugOrder_info i
        ON o.order_no = i.order_no
      LEFT JOIN medicines m
        ON i.drug_code = m.id
      WHERE o.user_id = ?
      ORDER BY o.created_at DESC, i.id ASC
    `

    const sqlConsult = `
      SELECT
        c.id,
        c.order_no,
        c.user_id,
        c.service_type,
        c.service_name,
        c.price,
        c.order_status,
        c.pay_method,
         DATE_FORMAT(c.pay_time, '%Y-%m-%d %H:%i:%s')     AS pay_time,
        c.consultation_info_id,
        DATE_FORMAT(c.created_at, '%Y-%m-%d %H:%i:%s')   AS created_at
      FROM consultation_orders c
      WHERE c.user_id = ?
      ORDER BY c.created_at DESC
    `

    const [drugRows] = await pool.query(sqlDrug, [user_id])
    const [consultRows] = await pool.query(sqlConsult, [user_id])

    const orderMap = new Map()

    for (const row of drugRows) {
      let order = orderMap.get(row.order_no)
      if (!order) {
        order = {
          orderType: 'drug',
          order_id: row.order_id,
          order_no: row.order_no,
          order_time: row.order_time,
          total_price: row.total_price,
          status: row.status,
          user_id: row.user_id,
          receiver_name: row.receiver_name,
          phone: row.phone,
          province: row.province,
          city: row.city,
          district: row.district,
          street_address: row.street_address,
          created_at: row.created_at,
          items: [],
        }
        orderMap.set(row.order_no, order)
      }

      order.items.push({
        item_id: row.item_id,
        drug_code: row.drug_code,
        drug_name: row.drug_name,
        num: row.num,
        unit_price: row.unit_price,
        specification: row.specification,
        image_url: row.image_url,
        comment: row.comment,
        description: row.description,
        manufacturer: row.manufacturer,
      })
    }

    const drugOrders = Array.from(orderMap.values())

    const consultOrders = consultRows.map((row) => ({
      orderType: 'consult',
      id: row.id,
      order_no: row.order_no,
      user_id: row.user_id,
      service_type: row.service_type,
      service_name: row.service_name,
      price: row.price,
      order_status: row.order_status,
      pay_method: row.pay_method,
      pay_time: row.pay_time,
      consultation_info_id: row.consultation_info_id,
      created_at: row.created_at,
    }))

    const allOrders = [...drugOrders, ...consultOrders]

    if (!allOrders.length) {
      return res.send({ code: 404, msg: '订单不存在', data: [] })
    }

    allOrders.sort((a, b) => {
      const t1 = new Date(a.created_at).getTime()
      const t2 = new Date(b.created_at).getTime()
      return t2 - t1
    })

    res.send({ code: 200, msg: '获取订单成功', data: allOrders })
  } catch (err) {
    console.log(err)
    res.send({ code: 500, msg: '获取订单失败' })
  }
}

exports.historyconsult = async (req,res) => {
  const { user_id } = req.auth

  try {
   const sql = `
          SELECT co.*, ci.*
          FROM consultation_orders AS co
          LEFT JOIN consultation_info AS ci
            ON co.order_no = ci.order_no
          WHERE co.user_id = ?
        `
    const [rows] = await pool.query(sql,[user_id])
    res.send({code:200, message:'问诊记录获取成功',data:{rows}})
  }catch(err) {
    console.log(err)
    res.send({ code: 500, msg: '问诊记录获取失败' })
  }
}

exports.getdrugorder = async (req, res) => {
  const { user_id } = req.auth;

  try {
    const sqlDrug = `
      SELECT
        o.id           AS order_id,
        o.order_no,
        DATE_FORMAT(o.order_time, '%Y-%m-%d %H:%i:%s')   AS order_time,
        o.total_price,
        o.status,
        o.previous_status,
        o.cancel_request_time,
        o.user_id,
        o.phone,
        o.receiver_name,
        o.province,
        o.city,
        o.district,
        o.street_address,
        DATE_FORMAT(o.created_at, '%Y-%m-%d %H:%i:%s')   AS created_at,
        DATE_FORMAT(o.pay_time, '%Y-%m-%d %H:%i:%s')     AS pay_time,
        DATE_FORMAT(o.ship_time, '%Y-%m-%d %H:%i:%s')    AS ship_time,
        o.express_company,
        o.express_no,
        o.refund_type,
        o.refund_status,
        DATE_FORMAT(o.refund_time, '%Y-%m-%d %H:%i:%s')  AS refund_time,
        i.id           AS item_id,
        i.drug_code,
        m.name         AS drug_name,
        i.num,
        i.unit_price,
        i.specification,
        i.image_url,
        i.comment,
        i.description,
        i.manufacturer
      FROM drugOrder o
      JOIN drugOrder_info i
        ON o.order_no = i.order_no
      LEFT JOIN medicines m
        ON i.drug_code = m.id
      WHERE o.user_id = ?
      ORDER BY o.created_at DESC, i.id ASC
    `

    const [drugRows] = await pool.query(sqlDrug, [user_id])

    const orderMap = new Map()

    for (const row of drugRows) {
      let order = orderMap.get(row.order_no)
      if (!order) {
        order = {
          orderType: 'drug',
          order_id: row.order_id,
          order_no: row.order_no,
          order_time: row.order_time,
          total_price: row.total_price,
          status: row.status,
          user_id: row.user_id,
          receiver_name: row.receiver_name,
          phone: row.phone,
          province: row.province,
          city: row.city,
          district: row.district,
          street_address: row.street_address,
          created_at: row.created_at,
          items: [],
        }
        orderMap.set(row.order_no, order)
      }

      order.items.push({
        item_id: row.item_id,
        drug_code: row.drug_code,
        drug_name: row.drug_name,
        num: row.num,
        unit_price: row.unit_price,
        specification: row.specification,
        image_url: row.image_url,
        comment: row.comment,
        description: row.description,
        manufacturer: row.manufacturer,
      })
    }

    const drugOrders = Array.from(orderMap.values())

    res.send({ code: 200, message: '获取药品订单成功', data: drugOrders })
  } catch (err) {
    console.log(err)
    res.send({ code: 500, message: '获取药品订单失败' })
  }
}