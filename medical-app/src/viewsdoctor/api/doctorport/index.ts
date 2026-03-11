import request from '@/utils/request'

// 获取医生咨询列表
export const getDoctorConsultList = () => {
  return request({
    url: '/room/pendingSessions',
    method: 'get',
  })
}

// 医生端接诊
export const acceptSession = (order_no: string) => {
  return request({
    url: '/room/acceptSession',
    method: 'post',
    data: {
      order_no,
    },
  })
}

// 医生自己接诊的会话列表
export const getAcceptSessions = () => {
  return request({
    url: '/room/acceptSessions',
    method: 'get',
  })
}

export const getconsultationinfo = (order_no: string, user_id: string) => {
  return request({
    url: '/room/getconsultationinfo',
    method: 'post',
    data: {
      order_no,
      user_id,
    },
  })
}

export const sendMessage = (data: any) => {
  return request({
    url: '/room/sendMessage',
    method: 'post',
    data,
  })
}

// 创建处方
export function createPrescription(data: {
  order_no: string
  patient_id: string
  doctor_id: string
  medicines: Array<{
    id: number
    quantity: number
    dosage: string
    usage_method: string
  }>
}) {
  return request({
    url: '/prescription/create',
    method: 'post',
    data,
  })
}

// 获取处方详情
export function getPrescriptionDetail(id: number | string) {
  return request({
    url: `/prescription/${id}`,
    method: 'get',
  })
}

// 获取聊天消息记录
export const getChatMessages = (session_id: number | string) => {
  return request({
    url: `/room/getChatMessages/${session_id}`,
    method: 'get',
  })
}

// 发送消息
export function doctorSendMessage(data: {
  session_id: number | string
  sender_type: 'USER' | 'DOCTOR'
  sender_id: string
  message_type?: 'TEXT' | 'IMAGE'
  content: string
}) {
  return request({
    url: '/room/sendMessage',
    method: 'post',
    data,
  })
}
