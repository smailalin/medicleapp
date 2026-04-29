import request from '@/utils/request';

// 获取待审核列表
export const getAdminAuthList = (params?: { status?: number }) => {
  return request({ url: '/doctor-auth/admin/list', method: 'get', params });
};

// 管理员审核申请
export const reviewAuth = (data: { id: number; status: number; admin_reason?: string }) => {
  return request({ url: '/doctor-auth/admin/review', method: 'post', data });
};

// 获取医生列表
export const getAdminDoctorList = (params?: { username?: string; status?: string }) => {
  return request({ url: '/doctor-auth/admin/doctor/list', method: 'get', params });
};

// 更新医生状态
export const updateDoctorStatus = (data: { user_id: string; status: number }) => {
  return request({ url: '/doctor-auth/admin/doctor/status', method: 'post', data });
};
