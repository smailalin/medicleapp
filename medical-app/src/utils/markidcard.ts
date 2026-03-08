// 身份证脱敏函数：保留前3位和后4位，中间用*替换
import { decryptedData } from '@/utils/decryptedData'

export const maskIdCard = (idCard: string): string => {
  // 1. 先解密身份证号
  const decrypted = decryptedData(idCard)

  // 2. 确保解密后的数据是字符串类型
  const user_id_card = typeof decrypted === 'string' ? decrypted : String(decrypted)

  // 3. 检查身份证号是否有效
  if (!user_id_card || user_id_card.length < 7) {
    return '身份证格式错误'
  }

  // 4. 脱敏处理：保留前3位和后4位，中间用*替换
  const start = user_id_card.slice(0, 3)
  const end = user_id_card.slice(-4)
  const middle = '*'.repeat(user_id_card.length - 7)

  return start + middle + end
}
