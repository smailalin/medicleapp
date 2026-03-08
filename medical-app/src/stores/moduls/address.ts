import { defineStore } from 'pinia'
import { ref } from 'vue'
import { getUserAddress, addaddress, updateUserAddress, deleteUserAddress } from '@/api/address'
import { decryptedData } from '@/utils/decryptedData'
import type { addressItem } from '@/types/address'

export const useAddressStore = defineStore(
  'address',
  () => {
    const addressList = ref<addressItem[]>([])
    const currentAddress = ref<addressItem | null>(null)
    //获取所有用户收货地址
    const getUserAddressList = async () => {
      const res = await getUserAddress()
      // console.log(res)
      // console.log(decryptedData(res.data))
      addressList.value = decryptedData(res.data)
    }
    const setCurrentAddress = (address: addressItem) => {
      currentAddress.value = address
    }
    const addUserAddress = async (from: any) => {
      await addaddress(from)
      getUserAddressList()
    }

    const updateUserAddressItem = async (from: any) => {
      await updateUserAddress(from)
      getUserAddressList()
    }

    const deleteUserAddressItem = async (id: string) => {
      await deleteUserAddress(id)
      getUserAddressList()
    }
    return {
      addressList,
      currentAddress,
      getUserAddressList,
      addUserAddress,
      updateUserAddressItem,
      deleteUserAddressItem,
      setCurrentAddress,
    }
  },
  {
    persist: {
      // 使用更具描述性的键名
      key: 'medical-app-address',
    },
  },
)
