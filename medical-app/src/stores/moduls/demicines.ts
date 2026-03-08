import { defineStore } from 'pinia'
import { getMedicines } from '@/api/medicines'
import { ref, computed } from 'vue'
export const useMedicineStore = defineStore(
  'medicine',
  () => {
    const medicineList = ref<any[]>([])
    const page = ref(1)
    const pageSize = ref(10)
    const total = ref(0)
    // 已选择的药品，使用 Map 或对象以 ID 为键，方便查找和维护数量
    const cart = ref<Record<string, any>>({})

    const getMedicineList = async (isRefresh = false, name = '') => {
      if (isRefresh) {
        page.value = 1
        medicineList.value = []
      }
      const res = (await getMedicines({
        page: page.value,
        pageSize: pageSize.value,
        name,
      })) as any
      console.log(res)

      // 将 cart 中的数量同步到获取到的列表中
      const rowsWithQuantity = res.data.rows.map((item: any) => ({
        ...item,
        quantity: cart.value[item.id]?.quantity || 0,
      }))

      if (isRefresh) {
        medicineList.value = rowsWithQuantity
      } else {
        medicineList.value.push(...rowsWithQuantity)
      }
      total.value = res.data.total
      page.value++
    }

    // 增加药品数量
    const addMedicine = (item: any) => {
      const id = item.id.toString()
      if (!cart.value[id]) {
        cart.value[id] = { ...item, quantity: 1 }
      } else {
        cart.value[id].quantity++
      }
      // 同步更新列表中的数量（为了视图响应）
      const listItem = medicineList.value.find((i) => i.id === item.id)
      if (listItem) listItem.quantity = cart.value[id].quantity
    }

    // 更新药品数量（用于 Stepper）
    const updateQuantity = (id: string | number, quantity: number) => {
      const key = id.toString()
      if (quantity <= 0) {
        delete cart.value[key]
      } else if (cart.value[key]) {
        cart.value[key].quantity = quantity
      }
      // 同步更新列表中的数量
      const listItem = medicineList.value.find((i) => i.id == id)
      if (listItem) listItem.quantity = quantity
    }

    // 计算总数
    const selectedCount = computed(() => {
      return Object.values(cart.value).reduce((sum, item) => sum + item.quantity, 0)
    })

    // 计算总价
    const totalPrice = computed(() => {
      return Object.values(cart.value)
        .reduce((sum, item) => sum + (item.price || 0) * item.quantity, 0)
        .toFixed(2)
    })

    // 清空购物车
    const clearCart = () => {
      cart.value = {}
      medicineList.value.forEach((item) => (item.quantity = 0))
    }

    return {
      getMedicineList,
      addMedicine,
      updateQuantity,
      clearCart,
      medicineList,
      cart,
      selectedCount,
      totalPrice,
      page,
      pageSize,
      total,
    }
  },
  {
    persist: true,
  },
)
