<template>
  <div class="drug-order-page">
    <cp-nav-bar title="药品订单"></cp-nav-bar>

    <div class="section-title address-title">收货地址</div>
    <div class="address-section" @click="goAddress">
      <div class="address-left">
        <template v-if="currentAddress">
          <div class="user-row">
            <span class="name">{{ currentAddress.receiver_name }}</span>
            <span class="phone">{{ currentAddress.phone }}</span>
          </div>
          <div class="address-row">
            {{ currentAddress.province }}{{ currentAddress.city }}{{ currentAddress.district
            }}{{ currentAddress.street_address }}
          </div>
          <div class="default-tag" v-if="currentAddress.is_default">默认地址</div>
        </template>
        <template v-else>
          <div class="address-empty">
            <van-icon name="location-o" class="location-icon" />
            <span>请选择收货地址</span>
          </div>
        </template>
      </div>
      <van-icon name="arrow" class="address-arrow" />
    </div>

    <div class="section medicine-section">
      <div class="section-title">药品信息</div>
      <div v-if="selectedMedicines.length">
        <div class="medicine-item" v-for="item in selectedMedicines" :key="item.id">
          <div class="left">
            <div class="name">{{ item.name }}</div>
            <div class="specs">{{ item.specs }}</div>
          </div>
          <div class="right">
            <div class="price">¥{{ item.price }}</div>
            <div class="qty">×{{ item.quantity }}</div>
          </div>
        </div>
        <div class="medicine-total">共 {{ selectedCount }} 件药品，小计 ¥{{ totalPrice }}</div>
      </div>
      <div v-else class="medicine-empty">暂无药品，请返回重新选择</div>
    </div>

    <div class="section order-section">
      <div class="section-title">订单信息</div>
      <van-cell-group inset>
        <van-cell title="订单号" :value="orderNo" />
        <van-cell title="下单时间" :value="createTime" />
      </van-cell-group>
    </div>

    <div class="bottom-bar">
      <div class="price-box">
        <span class="label">合计：</span>
        <span class="amount">¥{{ totalPrice }}</span>
      </div>
      <van-button type="primary" round class="pay-btn" :loading="loading" @click="submit">
        去支付
      </van-button>
    </div>

    <van-action-sheet
      :before-close="onClose"
      :closeable="false"
      v-model:show="show"
      title="支付方式"
    >
      <div class="content">
        <van-radio-group v-model="checked">
          <div class="pay-amount">
            <span class="label">实付金额</span>
            <span class="amount">￥{{ totalPrice }}</span>
          </div>
          <div class="wx">
            <cp-svg name="consult-wechat" width="25px" height="25px"></cp-svg>
            <span class="text">微信支付</span>
            <van-radio name="1"></van-radio>
          </div>
          <div class="zfb">
            <cp-svg name="consult-alipay" width="25px" height="25px"></cp-svg>
            <span class="text">支付宝支付</span>
            <van-radio name="2"></van-radio>
          </div>
          <van-button type="primary" block @click="createPayment">支付</van-button>
        </van-radio-group>
      </div>
    </van-action-sheet>
  </div>
</template>

<script setup lang="ts">
import { ref, computed, onMounted, onUnmounted, toRaw } from 'vue'
import { useRouter, useRoute, onBeforeRouteLeave } from 'vue-router'
import { useMedicineStore } from '@/stores'
import { useAddressStore } from '@/stores/moduls/address'
import { showToast, showConfirmDialog, showSuccessToast } from 'vant'
import { createOrder, getOrderStatus } from '@/api/alipay'
import { generateOrder, confirmOrder, payDrugOrder } from '@/api/drugs'
import { getPrescriptionDetail } from '@/api/prescription'

const router = useRouter()
const route = useRoute()
const medicineStore = useMedicineStore()
const addressStore = useAddressStore()

const prescriptionId = route.query.prescription_id as string
const prescriptionMedicines = ref<any[]>([])

const addressList = computed(() => addressStore.addressList)

const currentAddress = computed(() => {
  if (addressStore.currentAddress) return addressStore.currentAddress
  if (!addressList.value.length) return null
  const defaultItem = addressList.value.find((item) => item.is_default)
  return defaultItem || addressList.value[0]
})

const selectedMedicines = computed(() => {
  if (prescriptionId) return prescriptionMedicines.value
  return Object.values(medicineStore.cart) as any[]
})

const selectedCount = computed(() => {
  if (prescriptionId) return prescriptionMedicines.value.length
  return medicineStore.selectedCount
})

const totalPrice = computed(() => {
  if (prescriptionId) {
    return prescriptionMedicines.value.reduce((sum, item) => sum + item.price * item.quantity, 0)
  }
  return medicineStore.totalPrice
})

const orderNo = ref('')
const createTime = ref('')

const show = ref(false)
const checked = ref('2')
const loading = ref(false)
const orderId = ref('')
const paymentUrl = ref('')
const pollingTimer = ref<number | null>(null)
const isPaymentRedirect = ref(false)

const goAddress = () => {
  router.push({ name: 'address', query: { isSelect: '1' } })
}

onMounted(async () => {
  addressStore.getUserAddressList()

  if (prescriptionId) {
    try {
      const res = (await getPrescriptionDetail(prescriptionId)) as any
      if (res.code === 200) {
        prescriptionMedicines.value = res.data.medicines.map((m: any) => ({
          id: m.medicine_id || m.id,
          name: m.name,
          specs: m.specs || m.specification,
          price: m.price,
          quantity: m.quantity,
          image_url: m.image_url
        }))
      }
    } catch (err) {
      console.error('Fetch prescription detail error:', err)
      showToast('获取处方信息失败')
    }
  }

  const res = (await generateOrder()) as any
  orderNo.value = res.data.orderNo
  createTime.value = res.data.createTime
  // console.log(res)
  console.log(toRaw(selectedMedicines.value), currentAddress.value, totalPrice.value)
})

const submit = async () => {
  if (!currentAddress.value) {
    showToast('请选择收货地址')
    return
  }
  if (!selectedMedicines.value.length) {
    showToast('请选择药品')
    return
  }
  show.value = true
  const res = await confirmOrder(
    selectedMedicines.value,
    currentAddress.value,
    totalPrice.value,
    orderNo.value,
  )
  console.log(res)
}

const startPollingOrderStatus = (orderNo: string) => {
  if (pollingTimer.value) {
    clearInterval(pollingTimer.value)
  }

  const timer = setInterval(async () => {
    try {
      const res: any = await getOrderStatus(orderNo)
      if (res.code === 200 && res.data.orderStatus === 'paid') {
        if (pollingTimer.value) {
          clearInterval(pollingTimer.value)
          pollingTimer.value = null
        }
        localStorage.removeItem('lastDrugOrderId')
        router.replace({
          path: '/pay/success',
          query: { orderId: orderNo, amount: totalPrice.value.toString() },
        })
      }
    } catch (error) {
      console.error('轮询订单状态失败:', error)
    }
  }, 3000)

  pollingTimer.value = timer as unknown as number

  setTimeout(() => {
    if (pollingTimer.value) {
      clearInterval(pollingTimer.value)
      pollingTimer.value = null
    }
  }, 300000)
}

const createPayment = async () => {
  if (checked.value === '1') {
    showToast('暂不支持微信支付')
    return
  }

  if (!currentAddress.value) {
    showToast('请选择收货地址')
    return
  }

  if (!selectedMedicines.value.length) {
    showToast('请选择药品')
    return
  }

  if (!orderNo.value) {
    showToast('订单信息缺失')
    return
  }

  try {
    loading.value = true
    const res: any = await payDrugOrder({ orderNo: orderNo.value })
    
    if (res.code === 200) {
      showSuccessToast('支付成功')
      setTimeout(() => {
        router.replace({
          path: '/pay/success',
          query: { orderId: orderNo.value, amount: totalPrice.value.toString() },
        })
      }, 1000)
    } else {
      showToast(res.message || '支付失败')
    }
  } catch (error) {
    console.error('支付失败:', error)
    showToast('支付失败，请重试')
  } finally {
    loading.value = false
  }
}

function onClose() {
  showConfirmDialog({
    title: '关闭支付',
    message: '取消将无法完成药品支付，是否确认取消?',
    cancelButtonText: '仍要关闭',
    confirmButtonText: '继续支付',
  })
    .then(() => {})
    .catch(() => {
      orderId.value = ''
      router.replace('/order')
    })
}

onBeforeRouteLeave(() => {
  if (isPaymentRedirect.value) return true
  if (orderId.value) return false
})

onUnmounted(() => {
  if (pollingTimer.value) {
    clearInterval(pollingTimer.value)
    pollingTimer.value = null
  }
})
</script>

<style scoped lang="less">
.drug-order-page {
  min-height: 100vh;
  background-color: var(--cp-bg);
  padding-top: 20px;
  padding-bottom: 70px;
}

.address-title {
  margin: 10px 16px 4px;
  font-size: 13px;
  color: #999;
  font-weight: 400;
}

.address-section {
  display: flex;
  align-items: center;
  margin: 10px 12px;
  padding: 14px 16px;
  background-color: #fff;
  border-radius: 12px;
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.04);
}

.address-left {
  flex: 1;
}

.user-row {
  display: flex;
  align-items: center;
  margin-bottom: 6px;
  .name {
    font-size: 16px;
    font-weight: 600;
    color: #333;
    margin-right: 10px;
  }
  .phone {
    font-size: 14px;
    color: #666;
  }
}

.address-row {
  font-size: 13px;
  color: #555;
  line-height: 1.6;
}

.default-tag {
  display: inline-block;
  margin-top: 6px;
  padding: 2px 8px;
  font-size: 12px;
  color: #16c2a3;
  background-color: rgba(22, 194, 163, 0.1);
  border-radius: 4px;
}

.address-empty {
  display: flex;
  align-items: center;
  font-size: 14px;
  color: #999;
  .location-icon {
    margin-right: 6px;
  }
}

.address-arrow {
  font-size: 16px;
  color: #c3c3c5;
  margin-left: 8px;
}

.section {
  margin: 10px 12px;
  padding: 12px 14px 14px;
  background-color: #fff;
  border-radius: 12px;
}

.section-title {
  font-size: 15px;
  font-weight: 500;
  color: #333;
  margin-bottom: 8px;
}

.medicine-item {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 10px 0;
  border-bottom: 1px solid #f5f5f5;
  &:last-child {
    border-bottom: none;
  }
  .left {
    .name {
      font-size: 14px;
      color: #333;
      margin-bottom: 4px;
    }
    .specs {
      font-size: 12px;
      color: #999;
    }
  }
  .right {
    text-align: right;
    .price {
      font-size: 14px;
      color: #eb5757;
      font-weight: 500;
      margin-bottom: 4px;
    }
    .qty {
      font-size: 12px;
      color: #666;
    }
  }
}

.medicine-total {
  text-align: right;
  font-size: 13px;
  color: #333;
  margin-top: 8px;
}

.medicine-empty {
  font-size: 13px;
  color: #999;
  padding: 12px 0 4px;
}

.order-section :deep(.van-cell__title) {
  flex: 0 0 auto;
}

.order-section :deep(.van-cell__value) {
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.bottom-bar {
  position: fixed;
  left: 0;
  right: 0;
  bottom: 0;
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 10px 16px;
  background-color: #fff;
  box-shadow: 0 -2px 8px rgba(0, 0, 0, 0.04);
}

.price-box {
  font-size: 14px;
  color: #333;
  .amount {
    font-size: 18px;
    font-weight: 600;
    color: #eb5757;
  }
}

.pay-btn {
  min-width: 120px;
}

.content {
  .pay-amount {
    text-align: center;
    padding: 20px 16px 10px;
    margin-bottom: 10px;

    .label {
      display: block;
      font-size: 14px;
      color: var(--cp-text3);
      margin-bottom: 8px;
    }

    .amount {
      display: block;
      font-size: 32px;
      font-weight: 600;
      color: var(--cp-price);
    }
  }

  .wx,
  .zfb {
    margin: 15px 16px;
    display: flex;
    align-items: center;
    justify-content: space-between;

    .text {
      flex: 1;
      margin-left: 10px;
    }
  }

  :deep(.van-radio) {
    margin-left: auto;
  }

  :deep(.van-radio__label) {
    margin-left: 0;
  }
}
</style>
