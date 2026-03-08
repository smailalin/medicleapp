import request from '@/utils/request'

// 获取所有文章（分页获取，需要传入page,和pageSize）
export function getarticles(page: number, pageSize: number) {
  return request({
    url: '/article/getarticles',
    method: 'get',
    params: {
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
