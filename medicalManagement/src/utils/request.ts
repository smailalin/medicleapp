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

const baseURL = import.meta.env.VITE_API_BASE_URL || 'http://127.0.0.1:3000'

const service: AxiosInstance = axios.create({
  baseURL,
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
  (response: AxiosResponse<ApiResponse>): any => {
    const { data } = response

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
      localStorage.removeItem('userInfo')
      if (window.location.pathname !== '/login') {
        window.location.href = '/login'
      }
    }

    ElMessage.error(message)
    return Promise.reject(error)
  },
)

const request = <T = unknown>(config: AxiosRequestConfig): Promise<T> => {
  return service.request<unknown, T>(config)
}

// 为 request 函数绑定常用 HTTP 方法，使其同时支持 request.get() / request.post() 等调用方式
request.get = <T = unknown>(url: string, config?: AxiosRequestConfig): Promise<T> =>
  service.get<unknown, T>(url, config)
request.post = <T = unknown>(url: string, data?: unknown, config?: AxiosRequestConfig): Promise<T> =>
  service.post<unknown, T>(url, data, config)
request.put = <T = unknown>(url: string, data?: unknown, config?: AxiosRequestConfig): Promise<T> =>
  service.put<unknown, T>(url, data, config)
request.delete = <T = unknown>(url: string, config?: AxiosRequestConfig): Promise<T> =>
  service.delete<unknown, T>(url, config)
request.patch = <T = unknown>(url: string, data?: unknown, config?: AxiosRequestConfig): Promise<T> =>
  service.patch<unknown, T>(url, data, config)

export { request, service }

export default request
