import CryptoJS from 'crypto-js'

// 使用与前端相同的密钥
const SECRET_KEY = 'secret key'

export function decryptedData(data: string) {
  try {
    // 先解密数据
    const decryptedString = CryptoJS.AES.decrypt(data, SECRET_KEY).toString(CryptoJS.enc.Utf8)

    // 尝试 JSON.parse，如果成功说明是对象/数组类型
    try {
      const parsedData = JSON.parse(decryptedString)
      return parsedData
    } catch {
      return decryptedString
    }
  } catch (error) {
    console.error('解密失败:', error)
    throw new Error('数据解密失败')
  }
}
