import request from '@/utils/request'
import type { ApiResponse } from '@/utils/request'

// 获取问诊列表
export function getMyInquiryList() {
  return request<ApiResponse>({
    url: '/room/getMyInquiryList',
    method: 'get',
  })
}

// 获取咨询信息
export function getconsultationinfo(order_no: string | any, user_id: string | any) {
  return request<ApiResponse>({
    url: '/room/getconsultationinfo',
    method: 'post',
    data: {
      order_no,
      user_id,
    },
  })
}
// 获取用户咨询会话
export function chatSessions(order_no: any) {
  return request<ApiResponse>({
    url: '/room/chatSessions',
    method: 'post',
    data: {
      order_no,
    },
  })
}

// 获取个人咨询列表
export function getUserSessions() {
  return request<ApiResponse>({
    url: '/room/userSessions',
    method: 'get',
  })
}

// 获取所有待接入的问诊会话（医生端）
export function getPendingSessions() {
  return request<ApiResponse>({
    url: '/room/pendingSessions',
    method: 'get',
  })
}
// 接受问诊会话（医生端）
export function acceptSession(order_no: string) {
  return request<ApiResponse>({
    url: '/room/acceptSession',
    method: 'post',
    data: {
      order_no,
    },
  })
}
// 发送消息
export function userSendMessage(data: {
  session_id: number | string
  sender_type: 'USER' | 'DOCTOR'
  sender_id: string
  message_type?: 'TEXT' | 'IMAGE' | 'VIDEO'
  content: string
}) {
  return request<ApiResponse>({
    url: '/room/sendMessage',
    method: 'post',
    data,
  })
}

// 获取消息列表
export function getChatMessages(session_id: number | string) {
  return request<ApiResponse>({
    url: `/room/getChatMessages/${session_id}`,
    method: 'get',
  })
}

// 上传聊天图片
export function uploadChatImage(file: File) {
  const formData = new FormData()
  formData.append('file', file)
  return request<ApiResponse>({
    url: '/room/upload',
    method: 'post',
    data: formData,
    headers: {
      'Content-Type': 'multipart/form-data',
    },
  })
}
