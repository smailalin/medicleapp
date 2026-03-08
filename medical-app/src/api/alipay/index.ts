import request from '@/utils/request'

// 点击立即支付时创建订单
export function createOrder(information: any) {
  return request({
    url: '/pay/createOrder',
    method: 'post',
    data: information,
  })
}

// 获取订单状态
export function getOrderStatus(orderNo: string) {
  return request({
    url: '/pay/order/status',
    method: 'get',
    params: { orderNo },
  })
}