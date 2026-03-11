import { defineStore } from 'pinia'
import { ref } from 'vue'
import {
  getuserinfo,
  getfamilyfiles,
  addfamilyfiles,
  delfamilyfiles,
  upFamilyfiles,
  getFollowDoctorsApi,
} from '@/api/user'
// 引入user的数据类型
import type { User, userFamilyFiles, addFamilyFiles } from '@/types/user'

// 定义存储user的pinia
export const useUserStore = defineStore(
  'user',
  () => {
    const userInfo = ref<User>()
    const userFamilyFiles = ref<userFamilyFiles[]>([])

    // 选中患者信息

    // 设定登录后获得的认证信息
    const setUser = (data: User) => {
      userInfo.value = data
    }
    // 退出登录：清理认证信息与 profile
    const delUser = () => {
      userInfo.value = undefined
      // 推出时手动清楚这些数据
      localStorage.removeItem('medical-app-address')
      localStorage.removeItem('medical-app-doctor')
      localStorage.removeItem('medical-app-room')
      localStorage.removeItem('medical-app-user')
    }

    // 重新获取用户信息
    const getUserInfo = async () => {
      const res = (await getuserinfo()) as any
      // console.log('获取用户信息返回:', res)
      if (res.code === 200 && res.data) {
        // 关键修复：确保 token 和 loginType 始终保留
        const currentToken = userInfo.value?.token
        const currentLoginType = userInfo.value?.loginType
        userInfo.value = {
          ...res.data,
          token: currentToken || userInfo.value?.token || '',
          loginType: currentLoginType || userInfo.value?.loginType || '',
        }
      }
    }

    const getFamilyFiles = async () => {
      const { data } = await getfamilyfiles()
      userFamilyFiles.value = data.results
      // console.log(data)
    }

    const addFamilyFiles = async (Form: addFamilyFiles) => {
      await addfamilyfiles(Form)
      getFamilyFiles()
    }

    const delFamilyFiles = async (id: string) => {
      await delfamilyfiles(id)
      getFamilyFiles()
    }

    const upFamilyFiles = async (updateInfo: any) => {
      await upFamilyfiles(updateInfo)
      getFamilyFiles()
    }

    // 获取关注的医生列表
    const getFollowDoctors = async () => {
      const res = await getFollowDoctorsApi()
      console.log(res)
    }

    // 获取家庭档案
    return {
      userInfo,
      userFamilyFiles,
      setUser,
      delUser,
      getUserInfo,
      getFamilyFiles,
      addFamilyFiles,
      delFamilyFiles,
      upFamilyFiles,
      getFollowDoctors,
    }
  },
  // 使用默认本地持久化保存，保存的storage的key为pinia的key
  // { persist: true },
  {
    persist: {
      // 使用更具描述性的键名，并只持久化 currentUser
      key: 'medical-app-user',
    },
  },
)
