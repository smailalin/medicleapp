import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import type { AuthResult, LoginParams } from '@/api'
import { loginApi } from '@/api'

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
    // 根据后端返回的数据结构调整
    // 后端返回的是 { token, userInfo: { ... } }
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

  return {
    token,
    userInfo,
    isLogin,
    setToken,
    setUserInfo,
    login,
    logout,
  }
})
