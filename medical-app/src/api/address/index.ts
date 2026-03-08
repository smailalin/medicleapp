import request from '@/utils/request'
import { encrypt } from '@/utils/crypto'
export function getUserAddress() {
  return request({
    url: '/address/getaddress',
    method: 'get',
  })
}

// 新增收货地址
export function addaddress(data: any) {
  const encrypeaddress = encrypt(data)
  return request({
    url: '/address/addaddress',
    method: 'post',
    data: {
      encrypeaddress,
    },
  })
}

// 修改收货地址
export function updateUserAddress(data: any) {
  const encrypeaddress = encrypt(data)
  return request({
    url: '/address/updateaddress',
    method: 'post',
    data: {
      encrypeaddress,
    },
  })
}

// 删除用户收货地址
export function deleteUserAddress(id: string) {
  return request({
    url: '/address/deleteaddress',
    method: 'post',
    data: {
      id,
    },
  })
}
