import request from '@/utils/request'

// 获取所有文章（分页，可选分类过滤）
export function getarticles(page: number, pageSize: number, type_id?: number) {
  const params: Record<string, number> = {
    page,
    pageSize,
  }

  if (typeof type_id === 'number' && type_id > 0) {
    params.type_id = type_id
  }

  return request({
    url: '/article/getarticles',
    method: 'get',
    params,
  })
}

// 获取分类列表
export function getcategories() {
  return request({
    url: '/article/getcategories',
    method: 'get',
  })
}

// 按分类获取文章
export function getarticlesByCategory(type_id: number, page: number, pageSize: number) {
  return request({
    url: '/article/getarticlesByCategory',
    method: 'get',
    params: {
      type_id,
      page,
      pageSize,
    },
  })
}

// 全局搜索文章（标题/内容/关键词）
export function searcharticles(keyword: string, page = 1, pageSize = 10) {
  return request({
    url: '/article/searcharticles',
    method: 'get',
    params: {
      keyword,
      page,
      pageSize,
    },
  })
}

// 获取单个详情文章
export function getarticleDetail(id: string) {
  return request({
    url: '/article/getarticleDetail',
    method: 'get',
    params: {
      id,
    },
  })
}

// 增加文章浏览量
export function addview(id: string) {
  return request({
    url: '/article/addview',
    method: 'get',
    params: {
      id,
    },
  })
}

// 获取文章评论
export function getarticleComment(id: string, comment: number, commentSize: number) {
  return request({
    url: '/article/getarticleComment',
    method: 'get',
    params: {
      id,
      comment,
      commentSize,
    },
  })
}

// 发表评论
export function addarticleComment(article_id: string, content: string) {
  return request({
    url: '/article/addarticleComment',
    method: 'post',
    data: {
      article_id,
      content,
    },
  })
}

// 喜欢文章
export function addlike(article_id: string) {
  return request({
    url: '/article/articlelike',
    method: 'post',
    data: {
      article_id,
    },
  })
}

// 获取喜欢的文章
export function getlikearticle() {
  return request({
    url: '/article/getarticlelike',
    method: 'get',
  })
}

// 获取已关注医生的文章
export function getfollowdoctorarticle(current: number, pageSize: number) {
  return request({
    url: '/article/getfollowdoctorarticle',
    method: 'get',
    params: {
      current,
      pageSize,
    },
  })
}

// 发表文章
export function addarticle(data: FormData) {
  return request({
    url: '/article/addarticle',
    method: 'post',
    data,
    headers: {
      'Content-Type': 'multipart/form-data',
    },
  })
}
