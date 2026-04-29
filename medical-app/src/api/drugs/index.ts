import request from '@/utils/request'
// 获取药品信息
export function fetchDrugs() {
  return request({
    url: '/api/drugs',
    method: 'get',
  })
}

// 生成订单号
export function generateOrder() {
  return request({
    url: '/drugorder/generateOrder',
    method: 'post',
  })
}

// 创建订单
export function confirmOrder(
  selectedMedicines: any[],
  currentAddress: any,
  totalPrice: number,
  orderNo: string,
) {
  return request({
    url: '/drugorder/confirmOrder',
    method: 'post',
    data: {
      selectedMedicines,
      currentAddress,
      totalPrice,
      orderNo,
    },
  })
}

// 模拟支付药品订单
export function payDrugOrder(data: { orderNo: string }) {
  return request({
    url: '/drugorder/payOrder',
    method: 'post',
    data,
  })
}

// 申请取消订单
export function cancelOrder(data: { orderNo: string; orderType: string }) {
  return request({
    url: '/drugorder/cancelOrder',
    method: 'post',
    data,
  })
}

// 申请退款
export function applyRefund(data: { orderNo: string; refundType: string; reason?: string }) {
  return request({
    url: '/drugorder/applyRefund',
    method: 'post',
    data,
  })
}
