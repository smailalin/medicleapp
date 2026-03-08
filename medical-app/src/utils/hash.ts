import sha256 from 'crypto-js/sha256';

// 生成随机盐值函数
function generateRandomSalt(length = 16) {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    let result = '';
    for (let i = 0; i < length; i++) {
        result += chars.charAt(Math.floor(Math.random() * chars.length));
    }
    return result;
}


export function dataEnctypy(data:string) {
    // 生成随机盐值（16字节）
    const randomSalt = generateRandomSalt();
    console.log(randomSalt)
    return {
        password: sha256(data + randomSalt).toString(),
        salt: randomSalt
    }
}

export function loginEnctypy(data:string, salt:string) {
    return sha256(data + salt).toString()
}
