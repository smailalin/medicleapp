import request from '@/utils/request'

/**
 * AI 健康问答接口
 * @param question 用户问题
 * @returns AI 回复
 */
export const askAI = (question: string) => {
  return request({
    url: '/ai/ask-health',
    method: 'POST',
    data: { question },
  })
}

// 获取历史信息
export const getHistory = () => {
  return request({
    url: '/ai/get-history',
    method: 'GET',
  })
}
