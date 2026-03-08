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
