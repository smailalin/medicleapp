import request from '@/utils/request'

// 获取药品列表
export function getMedicines(params: { page?: number; pageSize?: number; name?: string }) {
  return request({
    url: '/medicines/getMedicines',
    method: 'get',
    params,
  })
}
