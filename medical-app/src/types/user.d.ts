/**
 * 存放用户登入的ts类型
 */
// 用户信息
export type User = {
  token: string // 用户token
  user_id: string | undefined // 用户id
  account: string // 用户名
  username: string
  avatar: string // 用户头像
  mobile: string // 用户手机
  gender: string // 性别
  birthday: string // 出生日期
  motto: string
  role: string
  follow_count?: number
  fans_count?: number
  like_count?: number
  routes?: any
}
// 用户家庭档案返回值
export type userFamilyFiles = {
  id: string //主键
  real_name: string // 真实姓名
  birthday: string //出生日期
  gender: string //性别
  id_card: string //身份证号
}

// 新增用户家庭档案个人
export type addFamilyFiles = {
  real_name: string
  id_card: string
  gender: string
  birthday: string
}
