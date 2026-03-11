/**
 * 对home的数据进行声明
 */
// 静态数据
export type typeHomeData = {
  headerBarData: Array<any>
  navBarData: Array<any>
}

// tabs 数据的类型
export type knowledgeData = 'follow' | 'recommend' | 'diet' | 'food'

// tabs返回的数据类型
export interface TabItem {
  title: string
  name: knowledgeData
}

export interface knowledgeDataReturn {
  avatar: string
  category: string
  collect_count: number
  comment_count: number
  content: string
  created_at: string
  doctor: string
  doctor_id: number
  doctor_title: string
  id: number
  image: string
  keyword: string
  like_count: number
  status: number
  summary: string
  title: string
  updated_at: string
  view_count: number
  author_user_id?: string
}
