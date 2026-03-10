import request from '@/utils/request'

export interface AdminArticleSummary {
  totalCount: number
  visibleCount: number
  hiddenCount: number
  todayCount: number
  visibilitySupported: boolean
}

export interface AdminArticleItem {
  id: number
  title: string
  keyword: string
  excerpt: string
  type_id: number | null
  category_name: string
  author_user_id: string
  author_name: string
  avatar: string
  cover_image: string
  image_count: number
  view_count: number
  like_count: number
  commont_count: number
  is_visible: number
  created_at: string
  updated_at: string
}

export interface AdminArticleListResult {
  total: number
  page: number
  pageSize: number
  visibilitySupported: boolean
  rows: AdminArticleItem[]
}

export interface AdminArticleListParams {
  page?: number
  pageSize?: number
  keyword?: string
  author?: string
  isVisible?: number
}

export interface UpdateArticleVisibilityPayload {
  articleId: number
  isVisible: 0 | 1
}

export const getAdminArticleSummaryApi = () => {
  return request<AdminArticleSummary>({
    url: '/admin/article/summary',
    method: 'get',
  })
}

export const getAdminArticleListApi = (params: AdminArticleListParams) => {
  return request<AdminArticleListResult>({
    url: '/admin/article/list',
    method: 'get',
    params,
  })
}

export const updateAdminArticleVisibilityApi = (data: UpdateArticleVisibilityPayload) => {
  return request<{ articleId: number; title: string; isVisible: number }>({
    url: '/admin/article/visibility',
    method: 'patch',
    data,
  })
}
