import request from '@/utils/request'

export interface LoginParams {
  username: string
  password: string
  captcha?: string
}

export interface RegisterParams {
  username: string
  password: string
  captcha?: string
}

export interface AuthResult {
  token: string
  userId: string | number
  username: string
}

export const loginApi = (data: LoginParams) => {
  return request<AuthResult>({
    url: '/admin/login',
    method: 'post',
    data,
  })
}

export const registerApi = (data: RegisterParams) => {
  return request<void>({
    url: '/admin/register',
    method: 'post',
    data,
  })
}
