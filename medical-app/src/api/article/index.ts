import request from '@/utils/request'

export function getarticles(page: number, pageSize: number, type_id?: number) {
  const params: Record<string, number> = { page, pageSize }

  if (typeof type_id === 'number' && type_id > 0) {
    params.type_id = type_id
  }

  return request({
    url: '/article/getarticles',
    method: 'get',
    params,
  })
}

export function getcategories() {
  return request({
    url: '/article/getcategories',
    method: 'get',
  })
}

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

export function searcharticles(keyword: string, page = 1, pageSize = 10, type_id?: number) {
  return request({
    url: '/article/searcharticles',
    method: 'get',
    params: {
      keyword,
      page,
      pageSize,
      type_id,
    },
  })
}

export function getarticleDetail(id: string) {
  return request({
    url: '/article/getarticleDetail',
    method: 'get',
    params: {
      id,
    },
  })
}

export function addview(id: string) {
  return request({
    url: '/article/addview',
    method: 'get',
    params: {
      id,
    },
  })
}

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

export function addlike(article_id: string) {
  return request({
    url: '/article/articlelike',
    method: 'post',
    data: {
      article_id,
    },
  })
}

export function getlikearticle() {
  return request({
    url: '/article/getarticlelike',
    method: 'get',
  })
}

export function addcollectarticle(article_id: string) {
  return request({
    url: '/article/articlecollect',
    method: 'post',
    data: {
      article_id,
    },
  })
}

export function getcollectarticle() {
  return request({
    url: '/article/getarticlecollect',
    method: 'get',
  })
}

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
