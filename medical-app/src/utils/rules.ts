//账号密码登入的字段限制
export const userRules = [
  { required: true, message: '请输入账号' },
  { min: 3, message: '账号最少3位' },
  { max: 20, message: '账号最多20位' },
]

export const passwordRules = [
  { required: true, message: '请输入密码' },
  { min: 6, message: '密码最少6位' },
  { max: 10, message: '密码最多10位' },
]

// 个人档案的内容限制
// 姓名
export const profilnameRules = [
  { required: true, message: '请输入姓名' },
  { min: 2, message: '姓名最少2位' },
  { max: 20, message: '姓名最多20位' },
]
// 身份证
export const profileuserIdRules = [
  { required: true, message: '请输入身份证号' },
  {
    pattern: /^[1-9]\d{5}(18|19|20)\d{2}((0[1-9])|(1[0-2]))(([0-2][1-9])|10|20|30|31)\d{3}[0-9Xx]$/,
    message: '身份证号格式不正确',
  },
  { len: 18, message: '身份证号应为18位' },
]
// 性别
export const profilegenderRules = [{ required: true, message: '请选择性别' }]
// 出生日期
export const profilebirthDateRules = [{ required: true, message: '请选择出生日期' }]

// 患者信息表单验证规则对象
export const patientFormRules = {
  name: profilnameRules,
  userId: profileuserIdRules,
  gender: profilegenderRules,
  birthDate: profilebirthDateRules,
}
