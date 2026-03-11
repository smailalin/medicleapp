import request from '@/utils/request';

// 提交认证申请
export const submitDoctorAuth = (data: FormData) => {
  return request.post('/doctor-auth/submit', data, {
    headers: {
      'Content-Type': 'multipart/form-data'
    }
  });
};

// 获取认证状态
export const getDoctorAuthStatus = () => {
  return request.get('/doctor-auth/status');
};
