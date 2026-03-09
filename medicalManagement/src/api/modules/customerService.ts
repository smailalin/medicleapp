import request from '@/utils/request'

export interface Ticket {
  id: number
  user_id: string
  user_name: string
  user_avatar: string
  type: string
  title: string
  content: string
  status: '待处理' | '处理中' | '已解决' | '已关闭'
  priority: string
  created_at: string
}

export interface TicketMessage {
  id: number
  ticket_id: number
  sender_id: string
  sender_type: 'USER' | 'ADMIN'
  content: string
  created_at: string
}

/**
 * 获取客服工单列表（包含已结束会话）
 */
export const getWaitingTicketsApi = () => {
  return request<Ticket[]>({
    url: '/admin/customer-service/waiting-tickets',
    method: 'get'
  })
}

/**
 * 接入工单
 */
export const accessTicketApi = (ticketId: number) => {
  return request<void>({
    url: '/admin/customer-service/access-ticket',
    method: 'post',
    data: { ticketId }
  })
}

/**
 * 分页获取聊天记录
 */
export const getTicketMessagesApi = (params: { ticketId: number; offset: number; limit: number }) => {
  return request<TicketMessage[]>({
    url: '/admin/customer-service/messages',
    method: 'get',
    params
  })
}

/**
 * 发送消息
 */
export const sendMessageApi = (data: { ticketId: number; content: string }) => {
  return request<void>({
    url: '/admin/customer-service/send-message',
    method: 'post',
    data
  })
}
/**
 * 结束会话 (解决工单)
 */
export const resolveTicketApi = (ticketId: number) => {
  return request<void>({
    url: '/admin/customer-service/resolve-ticket',
    method: 'post',
    data: { ticketId }
  })
}
