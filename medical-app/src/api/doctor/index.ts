import request from '@/utils/request'
// 推荐关注医生api
export function getRecommendDoctors() {
  return request({
    url: '/doctor/getrecommenddoctor',
    method: 'get',
  })
}

// 关注医生接口
export function followDoctor(id: string) {
  return request({
    url: '/doctor/followdoctor',
    method: 'post',
    data: {
      // 发送医生的id
      doctor_id: id,
    },
  })
}

// 获取关注医生列表
export function getFollowDoctors() {
  return request({
    url: '/doctor/getfollowdoctors',
    method: 'get',
  })
}

// 获取科室列表(大类)
export function fecthDepartmentCategortList() {
  return request({
    url: '/api/department/category',
    method: 'get',
  })
}

// 获取科室列表(小类)
export function fecthDepartmentList(category: string) {
  return request({
    url: '/api/departments',
    method: 'post',
    data: {
      category,
    },
  })
}

// 上传图片接口
export const uploadImageAPI = (formData: FormData) => {
  return request.post('/api/upload/image', formData, {
    headers: {
      'Content-Type': 'multipart/form-data',
    },
    // 上传进度回调（可选）
    onUploadProgress: (progressEvent) => {
      const percentCompleted = Math.round((progressEvent.loaded * 100) / progressEvent.total!)
      console.log('上传进度:', percentCompleted + '%')
    },
  })
}

// 获取患者的信息 传入pinia保存的id
export function getPatientInfo(id: number) {
  return request({
    url: '/api/searchPatient',
    method: 'post',
    data: {
      id,
    },
  })
}

// 获取选择医生的类型，返回对应的问诊费用
// 1代表三甲医院，0代表普通医院
export function getPrice(categoryId: number) {
  return request({
    url: '/api/getPrice',
    method: 'post',
    data: {
      categoryId,
    },
  })
}

// 发生订单号
export function odgenerate(data: any) {
  return request({
    url: '/api/createOrder',
    method: 'post',
    data,
  })
}

// 先创建支付 API
// src/api/doctor/index.ts 中添加：
export function createAlipayPayment(data: any) {
  return request({
    url: '/api/alipay/create',
    method: 'post',
    data,
  })
}

// 获取医生详情
export function getDoctorDetail(id: string) {
  return request({
    url: `/doctor/getdoctordetail/${id}`,
    method: 'get',
  })
}
