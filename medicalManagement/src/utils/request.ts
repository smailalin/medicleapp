import axios, {
  type AxiosError,
  type AxiosInstance,
  type AxiosRequestConfig,
  type AxiosResponse,
  type InternalAxiosRequestConfig,
} from 'axios'
import { ElMessage } from 'element-plus'

interface ApiResponse<T = unknown> {
  code: number
  data: T
  message: string
}

const service: AxiosInstance = axios.create({
  baseURL: import.meta.env.VITE_API_BASE_URL || '/api',
  timeout: Number(import.meta.env.VITE_API_TIMEOUT || 10000),
})

service.interceptors.request.use(
  (config: InternalAxiosRequestConfig) => {
    const token = localStorage.getItem('token')
    if (token) {
      config.headers.Authorization = `Bearer ${token}`
    }
    return config
  },
  (error: AxiosError) => Promise.reject(error),
)

service.interceptors.response.use(
  (response: AxiosResponse<ApiResponse>) => {
    const { data } = response

    // For file downloads or non-standard responses, return raw payload directly.
    if (response.config.responseType === 'blob' || response.config.responseType === 'arraybuffer') {
      return data
    }

    if (typeof data === 'object' && data !== null && 'code' in data) {
      const successCodes = [0, 200]
      if (!successCodes.includes(data.code)) {
        ElMessage.error(data.message || '请求失败')
        return Promise.reject(new Error(data.message || '请求失败'))
      }
      return data.data
    }

    return data
  },
  (error: AxiosError<{ message?: string }>) => {
    const status = error.response?.status
    const statusMessageMap: Record<number, string> = {
      400: '请求参数错误',
      401: '登录已过期，请重新登录',
      403: '没有权限访问该资源',
      404: '请求资源不存在',
      500: '服务器内部错误',
      502: '网关错误',
      503: '服务不可用',
      504: '网关超时',
    }

    const message =
      error.response?.data?.message ||
      (status ? statusMessageMap[status] : '') ||
      error.message ||
      '网络异常，请稍后重试'

    if (status === 401) {
      localStorage.removeItem('token')
      if (window.location.pathname !== '/login') {
        window.location.href = '/login'
      }
    }

    ElMessage.error(message)
    return Promise.reject(error)
  },
)

export const request = <T = unknown>(config: AxiosRequestConfig) => {
  return service.request<unknown, T>(config)
}

export default service
