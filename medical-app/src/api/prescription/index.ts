import request from '@/utils/request'

/**
 * 获取处方详情
 * @param id 处方ID
 */
export function getPrescriptionDetail(id: string | number) {
  return request({
    url: `/prescription/${id}`,
    method: 'get',
  })
}
