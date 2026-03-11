import request from '@/utils/request'
import { encrypt } from '@/utils/crypto'

// 获取验证码
export function getcode(email: string) {
  return request({
    url: '/users/getcode',
    method: 'post',
    data: {
      email,
    },
  })
}

// 获取重置密码验证码（校验账号+邮箱）
export function getresetcode(account: string, email: string) {
  return request({
    url: '/users/getresetcode',
    method: 'post',
    data: {
      account,
      email,
    },
  })
}

// 忘记密码-重置密码
export function resetpassword(
  account: string,
  password: string,
  email: string,
  code: string,
  salt: string,
) {
  return request({
    url: '/users/resetpassword',
    method: 'post',
    data: {
      account,
      password,
      email,
      code,
      salt,
    },
  })
}
// 用户注册
export function register(
  account: string,
  password: string,
  email: string,
  code: string,
  salt: string,
) {
  return request({
    url: '/users/register',
    method: 'post',
    data: {
      account,
      password,
      email,
      code,
      salt,
    },
  })
}

export function getsalt(account: string) {
  return request({
    url: '/users/getsalt',
    method: 'post',
    data: {
      account,
    },
  })
}

export function login(account: string, password: string, clientType?: string) {
  return request({
    url: '/users/login',
    method: 'post',
    data: {
      account,
      password,
      clientType,
    },
  })
}
// 获取用户信息
export function getuserinfo() {
  return request({
    url: '/users/getuserinfo',
    method: 'post',
  })
}

export function upavatar(avatar: File) {
  // 创建 FormData 对象
  const formData = new FormData()
  // 添加文件到 FormData，字段名必须与后端 multer 配置一致
  formData.append('avatar', avatar)

  return request({
    url: '/users/upavatar',
    method: 'post',
    data: formData,
    // 重要：设置正确的 Content-Type，让浏览器自动设置 boundary
    headers: {
      'Content-Type': 'multipart/form-data',
    },
  })
}

// 获取家庭档案信息列表
export function getfamilyfiles() {
  return request({
    url: '/users/familyfiles',
    method: 'get',
  })
}

// 增加家庭档案信息
export function addfamilyfiles(data: any) {
  return request({
    url: '/users/addfamilyfiles',
    method: 'post',
    data: {
      familyUserInfo: encrypt(data),
    },
  })
}

// 删除家庭档案信息
export function delfamilyfiles(id: any) {
  return request({
    url: '/users/delfamilyfiles',
    method: 'post',
    data: {
      deleteid: encrypt(id),
    },
  })
}

// 修改家庭档案成员信息
export function upFamilyfiles(updatainfo: any) {
  return request({
    url: '/users/upfamilyfiles',
    method: 'post',
    data: {
      updateinfo: encrypt(updatainfo),
    },
  })
}

// 获取对应档案信息
export function getselectpatient(id: any) {
  return request({
    url: '/api/user/selectpatient',
    method: 'post',
    data: {
      selectpatientId: id,
    },
  })
}

// 更改头像api
export function updateAvatar(avatar: File) {
  // 创建 FormData 对象
  const formData = new FormData()
  // 添加文件到 FormData，字段名必须与后端 multer 配置一致
  formData.append('avatar', avatar)

  return request({
    url: '/api/user/updateavatar',
    method: 'post',
    data: formData,
    // 重要：设置正确的 Content-Type，让浏览器自动设置 boundary
    headers: {
      'Content-Type': 'multipart/form-data',
    },
  })
}

// 更换名字
export function updateUserInfo(data: {
  username?: string
  mobile?: string
  birthday?: string
  gender?: number
  motto?: string
}) {
  return request({
    url: '/users/updateuserinfo',
    method: 'post',
    data,
  })
}

// 修改密码
export function updatePassword(data: any) {
  return request({
    url: '/users/updatepassword',
    method: 'post',
    data,
  })
}

// 更换名字 (保留旧接口名以防其他地方调用，但指向新接口)
export function updateName(data: any) {
  return updateUserInfo({ username: data })
}

// 获取关注医生列表
export function getFollowDoctorsApi() {
  return request({
    url: '/doctor/getfollowdoctors',
    method: 'get',
  })
}

