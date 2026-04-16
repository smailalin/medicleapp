export type ArticleItem = {
  id: number
  author_user_id: string
  avatar: string
  commont_count: number
  content: string
  created_at: string
  image_urls: string[]
  keyword: string
  like_count: number
  title: string
  type_id: number | null
  username: string
  view_count: number
  is_followed: boolean
  hospital_name?: string
  doctor_title?: string
}

export type ArticleResponse = {
  list: ArticleItem[]
  total: number
}

export type ArticleDetail = {
  id: number
  title: string
  content: string
  keyword: string
  type_id: number | null
  view_count: number
  like_count: number
  commont_count: number
  created_at: string
  username: string
  avatar: string
  image_urls: string[]
  is_liked: boolean
  is_followed: boolean
  is_collected: boolean
}

export type commentListResponse = {
  id: string
  content: string
  username: string
  avatar: string
  created_at: string
}
