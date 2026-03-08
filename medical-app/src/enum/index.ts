// 1.急速问诊使用的类型
// 问诊类型，找医生，= 急速问诊 = 开药问诊
export enum ConsultTyoe {
  DOCTOR = 1,
  FAST = 2,
  MEDICATION = 3,
}

// 患病时间 ，1周内，1月内，半年内，半年以上
export enum ConsultTime {
  WEEK = 1,
  MONTH = 2,
  HALF_YEAR = 3,
  YEAR = 4,
}
