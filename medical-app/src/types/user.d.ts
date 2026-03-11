export type User = {
  token: string
  user_id: string | undefined
  account: string
  username: string
  avatar: string
  mobile: string
  gender: string
  birthday: string
  motto: string
  role: string
  loginType?: string
  follow_count?: number
  fans_count?: number
  like_count?: number
  collect_count?: number
  routes?: any
}

export type userFamilyFiles = {
  id: string
  real_name: string
  birthday: string
  gender: string
  id_card: string
}

export type addFamilyFiles = {
  real_name: string
  id_card: string
  gender: string
  birthday: string
}
