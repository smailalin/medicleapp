declare module '@/utils/crypto' {
  export function encrypt(data: any): string
  export function decrypt(encryptedData: string): any
}
