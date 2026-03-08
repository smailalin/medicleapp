// 日期格式化工具函数

/**
 * 将日期转换为 YYYY-MM-DD 格式
 * @param date - 日期字符串或 Date 对象
 * @returns 格式化后的日期字符串 YYYY-MM-DD
 */
export function formatDate(date: string | Date): string {
  if (!date) return ''

  const d = new Date(date)
  const year = d.getFullYear()
  const month = String(d.getMonth() + 1).padStart(2, '0')
  const day = String(d.getDate()).padStart(2, '0')

  return `${year}-${month}-${day}`
}

/**
 * 将 ISO 日期字符串转换为本地日期（YYYY-MM-DD）
 * 处理时区问题，只取日期部分
 * @param isoString - ISO 格式的日期字符串
 * @returns 格式化后的日期字符串 YYYY-MM-DD
 */
export function formatISODate(isoString: string): string {
  if (!isoString) return ''

  // 方法1：直接截取前10位（推荐，避免时区问题）
  return isoString.split('T')[0]

  // 方法2：使用 Date 对象处理
  // const date = new Date(isoString)
  // return formatDate(date)
}
