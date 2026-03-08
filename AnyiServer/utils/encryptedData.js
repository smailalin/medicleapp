const CryptoJS = require('crypto-js')

// 使用 AES 加密算法的密钥
const SECRET_KEY = 'secret key'

// 加密函数
exports.encryptedData = function (data) {
  // 首先判断这个data是不是数组或者对象
  const isObject = typeof data === 'object' && data !== null

  // 如果是对象数据类型就先 JSON.stringify，然后加密
  if (isObject) {
    const jsonData = JSON.stringify(data)
    return CryptoJS.AES.encrypt(jsonData, SECRET_KEY).toString()
  }

  // 如果是基本数据类型就直接加密
  return CryptoJS.AES.encrypt(String(data), SECRET_KEY).toString()
}
