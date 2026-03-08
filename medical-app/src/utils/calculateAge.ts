// 计算年龄的函数
export function calculateAge(birthDate: string): number | string {
  if (!birthDate) return '未知'
  try {
    const birth = new Date(birthDate)
    const today = new Date()
    let age = today.getFullYear() - birth.getFullYear()
    const monthDiff = today.getMonth() - birth.getMonth()
    if (monthDiff < 0 || (monthDiff === 0 && today.getDate() < birth.getDate())) {
      age--
    }
    return age
  } catch (e) {
    console.error('计算年龄出错:', e)
    return '未知'
  }
}
