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

export interface TicketStatus {
  ticketId: number
  status: '待处理' | '处理中'
}

export const createTicketApi = (data?: { type?: string; title?: string; content?: string }) => {
  return request<Ticket>({
    url: '/customer-service/create-ticket',
    method: 'post',
    data: data || {}
  })
}

export const getCurrentTicketApi = () => {
  return request<Ticket | null>({
    url: '/customer-service/current-ticket',
    method: 'get'
  })
}

export const getTicketMessagesApi = (params: { ticketId: number; offset?: number; limit?: number }) => {
  return request<TicketMessage[]>({
    url: '/customer-service/messages',
    method: 'get',
    params
  })
}

export const sendTicketMessageApi = (data: { ticketId: number; content: string }) => {
  return request<void>({
    url: '/customer-service/send-message',
    method: 'post',
    data
  })
}

export const getMyTicketsApi = () => {
  return request<Ticket[]>({
    url: '/customer-service/my-tickets',
    method: 'get'
  })
}

export const getTicketStatusApi = () => {
  return request<TicketStatus | null>({
    url: '/customer-service/status',
    method: 'get'
  })
}
