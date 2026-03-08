import request from '@/utils/request'

// 获取用户订单包括药品订单和问诊订单
export function getorder() {
  return request({
    url: '/api/getorder',
    method: 'get',
  })
}

// 获取药品订单
export function getDrugOrder() {
  return request({
    url: '/api/getdrugorder',
    method: 'get',
  })
}

// 获取问诊历史订单
export function getorderhistory() {
  return request({
    url: '/api/historyconsult',
    method: 'get',
  })
}
