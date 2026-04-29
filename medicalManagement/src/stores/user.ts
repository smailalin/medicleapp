import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import type { AuthResult, LoginParams } from '@/api'
import { loginApi, verifyTokenApi } from '@/api'

export const useUserStore = defineStore('user', () => {
  const token = ref(localStorage.getItem('token') || '')
  const userInfo = ref(JSON.parse(localStorage.getItem('userInfo') || '{}'))

  const isLogin = computed(() => !!token.value)

  const setToken = (newToken: string) => {
    token.value = newToken
    localStorage.setItem('token', newToken)
  }

  const setUserInfo = (info: any) => {
    userInfo.value = info
    localStorage.setItem('userInfo', JSON.stringify(info))
  }

  const login = async (loginForm: LoginParams) => {
    const res = await loginApi(loginForm)
    if (res && (res as any).token) {
      const data = res as any
      setToken(data.token)
      setUserInfo(data.userInfo)
    }
    return res
  }

  const logout = () => {
    token.value = ''
    userInfo.value = {}
    localStorage.removeItem('token')
    localStorage.removeItem('userInfo')
  }

  /**
   * 校验 token 是否仍然有效，无效则清除登录状态
   * @returns true=有效 false=无效/过期
   */
  const checkAuth = async (): Promise<boolean> => {
    if (!token.value) {
      return false
    }
    try {
      const res = await verifyTokenApi()
      if (res && (res as any).userInfo) {
        // token 有效，更新用户信息
        setUserInfo((res as any).userInfo)
        return true
      }
      // 接口返回但无 userInfo，视为无效
      logout()
      return false
    } catch {
      // 请求失败（401 等），清除登录状态
      logout()
      return false
    }
  }

  return {
    token,
    userInfo,
    isLogin,
    setToken,
    setUserInfo,
    login,
    logout,
    checkAuth,
  }
})
