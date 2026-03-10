const rawBase = import.meta.env.VITE_API_BASE || 'http://127.0.0.1:3000'
const baseUrl = rawBase.replace(/\/+$/, '')

const isAbsoluteUrl = (value: string) =>
  value.startsWith('http://') || value.startsWith('https://') || value.startsWith('//')

export const resolveAssetUrl = (value?: string | null) => {
  if (!value) return ''
  if (isAbsoluteUrl(value) || value.startsWith('data:')) return value
  if (value.startsWith('/')) return `${baseUrl}${value}`
  return `${baseUrl}/${value}`
}

export const resolveUploadUrl = (value?: string | null) => {
  if (!value) return ''
  if (isAbsoluteUrl(value) || value.startsWith('data:')) return value
  if (value.startsWith('/')) return `${baseUrl}${value}`
  if (value.includes('/')) return `${baseUrl}/${value}`
  return `${baseUrl}/uploads/${value}`
}
