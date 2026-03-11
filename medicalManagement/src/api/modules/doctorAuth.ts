import { service } from '@/utils/request';

// 获取待审核列表
export const getAdminAuthList = (params?: { status?: number }) => {
  return service.get('/doctor-auth/admin/list', { params });
};

// 管理员审核申请
export const reviewAuth = (data: { id: number; status: number; admin_reason?: string }) => {
  return service.post('/doctor-auth/admin/review', data);
};

// 获取医生列表
export const getAdminDoctorList = (params?: { username?: string; status?: string }) => {
  return service.get('/doctor-auth/admin/doctor/list', { params });
};

// 更新医生状态
export const updateDoctorStatus = (data: { user_id: string; status: number }) => {
  return service.post('/doctor-auth/admin/doctor/status', data);
};
