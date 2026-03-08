import axios from 'axios'
import router from '@/router'
import { useUserStore } from '@/stores'
import { showNotify } from 'vant'
import { showConfirmDialog } from 'vant'

import 'vant/es/notify/style'

const baseURL = 'http://127.0.0.1:3000'

// const baseURL = 'http://2a359517.r8.cpolar.top'

// 创建Axios实例
const request = axios.create({
  baseURL,
  timeout: 10000,
})

// 添加请求拦截器
request.interceptors.request.use(
  function (config) {
    // 在发送请求之前做些什么
    // 统一携带token发送请求token
    const userStore = useUserStore()

    if (userStore.userInfo?.token) {
      config.headers['Authorization'] = `Bearer ${userStore.userInfo.token}`
    }
    return config
  },
  function (error) {
    // 对请求错误做些什么
    return Promise.reject(error)
  },
)

// 定义后端统一返回的格式
export interface ApiResponse<T = any> {
  code: number | string
  message: string
  data: T
}

// 添加响应拦截器
request.interceptors.response.use(
  function (res) {
    // 这里的 res.data 就是 ApiResponse 类型
    const data = res.data as ApiResponse

    // 可以在这里做一些全局的业务逻辑判定
    // 例如：如果 code 不是 200，可以统一弹窗，但不一定要 throw error

    // 对响应数据做点什么，直接返回后端的数据主体
    return data as any
  },
  function (error) {
    // 超出 2xx 范围的状态码都会触发该函数。
    // 如果返回的值为401，则跳转到登录页面
    // console.log(error)
    if (error.response?.data?.code == 'TOKEN_EXPIRED') {
      // 删除当前用户
      const userStore = useUserStore()
      showConfirmDialog({
        title: '登入已过期，请重新登入',
      })
        .then(() => {
          // on confirm
          userStore.delUser()
          router.push('/login')
          // userStore.delUser()
          // 返回到登录界面，并携带上当前的地址信息
          // router.currentRoute.value.fullPath是个用ref包裹的对象 所以需要使用value取值 fullpath取全值带参数，path仅仅带地址
          // router.push(`/login?returnUrl=${router.currentRoute.value.fullPath}`)
        })
        .catch(() => {
          // on cancel
        })
    }
    // 处理401未授权错误（可能是token无效但后端没有返回TOKEN_EXPIRED）
    if (error.response?.status === 401) {
      showConfirmDialog({
        title: '登录已过期，请重新登录',
        message: '您的登录状态已失效，是否重新登录？',
        confirmButtonText: '重新登录',
        cancelButtonText: '取消',
      })
        .then(() => {
          const userStore = useUserStore()
          userStore.delUser()
          router.push(`/login?returnUrl=${router.currentRoute.value.fullPath}`)
        })
        .catch(() => {
          console.log('用户取消重新登录')
        })
      return Promise.reject(error)
    }

    // 处理其他错误
    if (error.response?.data?.message) {
      showNotify({
        type: 'danger',
        message: error.response.data.message,
        duration: 3000,
      })
    } else {
      showNotify({
        type: 'danger',
        message: '网络请求失败，请稍后重试',
        duration: 3000,
      })
    }
    return Promise.reject(error)
  },
)

export default request
