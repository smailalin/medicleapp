import request from '@/utils/request'
// 获取科室
export function getdepartment() {
  return request({
    url: '/department/getdepartment',
    method: 'get',
  })
}

// 获取子科室
export function getsubdepartment() {
  return request({
    url: '/department/getsubdepartment',
    method: 'get',
  })
}
