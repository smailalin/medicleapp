import { io } from 'socket.io-client'
import type { Socket } from 'socket.io-client'
import { useUserStore } from '@/stores'

let socket: Socket | null = null

/**
 * 建立 Socket 连接
 */
export const connect = () => {
  // 如果 socket 已存在（连接中或已连接），直接返回
  if (socket) {
    if (socket.connected) {
      console.log('Socket 已经连接了，不用重复连接')
    } else {
      console.log('Socket 正在连接或处于断开状态，复用现有实例')
    }
    return socket
  }

  const userStore = useUserStore()
  const token = userStore.userInfo?.token

  // 如果没有 token，说明没登录，就不连了
  if (!token) {
    console.warn('没有找到 token，没法连接 Socket')
    return null
  }

  // 创建连接
  // import.meta.env.VITE_APP_BASE_URL 是环境变量，如果没有就是连本地 3000
  socket = io(import.meta.env.VITE_APP_BASE_URL || 'http://localhost:3000', {
    auth: {
      token: token, // 把 token 放在这里发给后端验证
    },
    reconnection: true, // 开启自动重连
    reconnectionDelay: 1000, // 重连延迟 1 秒
    reconnectionAttempts: 5, // 最多重试 5 次
  })

  // 监听连接成功事件
  socket.on('connect', () => {
    console.log('✅ Socket 连接成功，ID:', socket?.id)
  })

  // 监听连接错误事件
  socket.on('connect_error', (error: Error) => {
    console.error('❌ Socket 连接失败:', error.message)
  })

  // 监听断开连接事件
  socket.on('disconnect', (reason: string) => {
    console.log('🔌 Socket 断开连接:', reason)
  })

  return socket
}

/**
 * 断开 Socket 连接
 */
export const disconnect = () => {
  if (socket) {
    socket.disconnect()
    socket = null
    console.log('Socket 已手动断开')
  }
}

/**
 * 获取当前的 socket 实例
 * 如果你在其他组件里需要用到 socket 实例，可以用在这个函数
 */
export const getSocket = () => {
  return socket
}

/**
 * 发送消息的工具函数
 * @param event 事件名
 * @param data 发送的数据
 */

export const emit = (event: string, data: any) => {
  if (socket) {
    // 允许 Socket.IO 内部缓冲处于重连状态的消息
    socket.emit(event, data)
  } else {
    console.warn('Socket 实例不存在，消息发不出去')
  }
}

/**
 * 监听消息的工具函数
 * @param event 事件名
 * @param callback 收到消息后的回调函数
 */

export const on = (event: string, callback: (data: any) => void) => {
  if (socket) {
    socket.on(event, callback)
  }
}

/**
 * 移除消息监听
 * @param event 事件名
 * @param callback 要移除的回调函数
 */

export const off = (event: string, callback?: (data: any) => void) => {
  if (socket) {
    socket.off(event, callback)
  }
}
