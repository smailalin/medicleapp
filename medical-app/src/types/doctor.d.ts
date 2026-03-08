// 声明推荐医生返回的数据
export interface DoctorList {
  id: string
  username: string
  avatar: string
  fens: string
  role: string
  user_id: string
  isFollowing: boolean // 是否已关注
  hospital_name?: string
  title?: string
  department?: string
}
// 定义左侧科室分类的返回值
export interface DepartmentCategoryList {
  id: string
  name: string
  category: string
  sort_order: number
  status: number
  created_at: string
  updated_at: string
}

// 就诊患者病情信息
export interface patientInfoType {
  illness: string
  illnessTime: any
  illnessFlag: any
  pic: any[]
}

// 获取患者信息api返回
export interface patientInfo {
  real_name: string
  gender: string
  birth_date: string
}

export interface DoctorWaitingUser {
  id: number
  user_id: string
  name: string
  gender: string
  age: number
  illness: string
  time: string
  order: string
  avatar: string | null
  order_no: string
}

export interface DoctorAcceptedSession {
  id: number
  order_no: string
  user_id: string
  name: string
  gender: string
  age: number
  illness: string
  time: string
  status: string
  avatar: string | null
}
