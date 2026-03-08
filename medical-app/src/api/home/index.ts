import request from '@/utils/request'

// 界面静态数据
export function fetchHomeData() {
  return request({
    url: '/home/homeData',
    method: 'get',
  })
}

// 首页分类数据tabs
// export function fetchHomeTabs(data: any) {
//   return request({
//     url: '/home/homeData/articles',
//     method: 'get',
//     params: {
//       type: data,
//     },
//   })
// }

// 分页请求
export function fetchArticlePage(paging: number, type: string) {
  return request({
    url: `/home/homeData/articles/page?page=${paging}&pageSize=5&type=${type}`,
    method: 'get',
  })
}
