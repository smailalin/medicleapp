const CryptoJS = require('crypto-js')

// 使用与前端相同的密钥
const SECRET_KEY = 'secret key'

exports.decryptedData = function (data) {
    try {
        // 先解密数据
        const decryptedString = CryptoJS.AES.decrypt(data, SECRET_KEY).toString(CryptoJS.enc.Utf8)
        
        // 尝试 JSON.parse，如果成功说明是对象/数组类型
        try {
            const parsedData = JSON.parse(decryptedString)
            // 如果是对象数据类型就返回解析后的对象
            return parsedData
        } catch (parseError) {
            // 如果 JSON.parse 失败，说明是基本数据类型，直接返回字符串
            return decryptedString
        }
    } catch (error) {
        console.error('解密失败:', error)
        throw new Error('数据解密失败')
    }
}