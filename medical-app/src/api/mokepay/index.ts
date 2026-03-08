import request from '@/utils/request'

// 生成订单号
export function generateOrderId() {
  return request({
    url: '/mokepay/generate',
    method: 'post',
  })
}

// 提交问诊信息，提交订单
export function createPayOrder(data: any) {
  return request({
    url: '/mokepay/create',
    method: 'post',
    data,
  })
}

// 模拟支付订单
export function payOrder(data: any) {
  return request({
    url: '/mokepay/pay',
    method: 'post',
    data,
  })
}
