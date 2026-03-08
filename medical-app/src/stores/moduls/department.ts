// 科室相关的数据仓库
import { defineStore } from 'pinia'
import { getdepartment, getsubdepartment } from '@/api/department'
import { ref } from 'vue'
import type { departmentList } from '@/types/department'
export const useDepartmentStore = defineStore(
  'department',
  () => {
    // 主科室列表
    const departmentList = ref<departmentList[]>([])
    // 子科室列表（包含所有主科室下的子科室）
    const subDepartmentList = ref<departmentList[]>([])
    // 保存选中的科室，记录发送给后端
    const selectDepartment = ref({
      department: '',
      subdepartment: '',
    })
    // 获取主科室列表
    const getDepartmentList = async () => {
      const res = await getdepartment()
      // console.log(res)
      departmentList.value = res.data
    }

    // 获取所有子科室列表
    const getsubDepartmentList = async () => {
      const res = await getsubdepartment()
      // console.log(res)
      subDepartmentList.value = res.data
    }

    // 保存选中的科室
    const setSelectDepartment = (department: string, subdepartment: string) => {
      selectDepartment.value = { department, subdepartment }
    }
    return {
      departmentList,
      getDepartmentList,
      subDepartmentList,
      getsubDepartmentList,
      selectDepartment,
      setSelectDepartment,
    }
  },
  {
    persist: {
      // 开启持久化，使用更具描述性的键名存储在本地
      key: 'medical-app-department',
    },
  },
)
