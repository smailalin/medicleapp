// 地址返回接口
export type addressItem = {
  id: string
  receiver_name: string // 收货名
  phone: string // 手机号
  province: string //省份/自治区/直辖市
  city: string // 城市
  district: string //区/县
  street_address: string //详细地址
  is_default: boolean | undefined //默认地址
}
