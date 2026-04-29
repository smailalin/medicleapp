<template>
  <div class="order-detail-page">
    <cp-nav-bar title="订单详情"></cp-nav-bar>

    <div class="order-section">
      <div class="section-header">
        <div class="order-status" :class="statusClass">
          {{ statusText }}
        </div>
        <div class="order-time">{{ orderDetail?.created_at }}</div>
      </div>

      <div class="section-body">
        <div class="price-row">
          <span class="label">实付款：</span>
          <span class="amount">¥{{ orderDetail?.total_price || orderDetail?.price || 0 }}</span>
        </div>
        <div class="status-tip" v-if="showCancelTip">
          支付后可申请取消订单，需后台审核通过
        </div>
      </div>
    </div>

    <template v-if="orderDetail?.orderType === 'drug'">
      <div class="section address-section">
        <div class="section-title">收货地址</div>
        <div class="address-info">
          <div class="receiver-row">
            <span class="name">{{ orderDetail.receiver_name }}</span>
            <span class="phone">{{ orderDetail.phone }}</span>
          </div>
          <div class="address-row">
            {{ orderDetail.province }}{{ orderDetail.city }}{{ orderDetail.district }}{{ orderDetail.street_address }}
          </div>
        </div>
      </div>

      <div class="section goods-section">
        <div class="section-title">购买药品</div>
        <div class="goods-list">
          <div class="goods-item" v-for="item in orderDetail.items" :key="item.item_id">
            <div class="goods-image">
              <img v-if="item.image_url" :src="item.image_url" alt="药品图片" />
              <div v-else class="image-placeholder"></div>
            </div>
            <div class="goods-info">
              <div class="goods-name">{{ item.description || item.drug_name }}</div>
              <div class="goods-spec">{{ item.specification }}</div>
              <div class="goods-extra">
                <span class="price">¥{{ item.unit_price }}</span>
                <span class="quantity">x{{ item.num }}</span>
              </div>
            </div>
          </div>
        </div>
        <div class="refund-area" v-if="canRefund">
          <van-button type="primary" round size="small" class="refund-btn" @click="showRefundSheet = true">
            申请退款
          </van-button>
          <div class="refund-tip">订单支付后如需退款，请选择退款类型并提交申请</div>
        </div>
      </div>
    </template>

    <template v-else-if="orderDetail?.orderType === 'consult'">
      <div class="section consult-section">
        <div class="section-title">问诊信息</div>
        <div class="consult-info">
          <div class="info-row">
            <span class="label">服务类型：</span>
            <span class="value">{{ orderDetail.service_name }}</span>
          </div>
          <div class="info-row" v-if="consultDetail?.real_name">
            <span class="label">患者姓名：</span>
            <span class="value">{{ consultDetail.real_name }}</span>
          </div>
          <div class="info-row" v-if="consultDetail?.gender">
            <span class="label">性别：</span>
            <span class="value">{{ consultDetail.gender }}</span>
          </div>
          <div class="info-row" v-if="consultDetail?.birth_date">
            <span class="label">出生日期：</span>
            <span class="value">{{ consultDetail.birth_date }}</span>
          </div>
          <div class="info-row" v-if="consultDetail?.illness">
            <span class="label">病情描述：</span>
            <span class="value">{{ consultDetail.illness }}</span>
          </div>
        </div>
      </div>
    </template>

    <div class="section order-info-section">
      <div class="section-title">订单信息</div>
      <div class="order-info-list">
        <div class="info-row">
          <span class="label">订单编号：</span>
          <span class="value">{{ orderDetail?.order_no }}</span>
        </div>
        <div class="info-row">
          <span class="label">下单时间：</span>
          <span class="value">{{ orderDetail?.created_at }}</span>
        </div>
        <div class="info-row" v-if="orderDetail?.pay_time">
          <span class="label">支付时间：</span>
          <span class="value">{{ orderDetail.pay_time }}</span>
        </div>
      </div>
    </div>

    <div class="bottom-bar" v-if="showCancelButton">
      <van-button
        plain
        type="default"
        round
        class="cancel-btn"
        @click="handleCancelOrder"
      >
        申请取消订单
      </van-button>
      <van-button
        v-if="canPay"
        type="primary"
        round
        class="pay-btn"
        @click="handlePay"
      >
        去支付
      </van-button>
    </div>

    <van-action-sheet
      v-model:show="showRefundSheet"
      :actions="refundOptions"
      cancel-text="取消"
      close-on-click-action
      @select="onSelectRefund"
      title="选择退款类型"
    />
  </div>
</template>

<script setup lang="ts">
import { ref, computed, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { showToast, showConfirmDialog, showSuccessToast } from 'vant'
import { getorder } from '@/api/order'
import { payDrugOrder, cancelOrder, applyRefund } from '@/api/drugs'
import { payOrder } from '@/api/mokepay'

const route = useRoute()
const router = useRouter()
const orderNo = route.query.orderNo as string
const orderType = route.query.type as string

const orderDetail = ref<any>(null)
const consultDetail = ref<any>(null)
const loading = ref(false)

const isDrug = computed(() => orderDetail.value?.orderType === 'drug')
const isConsult = computed(() => orderDetail.value?.orderType === 'consult')

const statusText = computed(() => {
  if (!orderDetail.value) return ''
  
  if (isDrug.value) {
    const status = String(orderDetail.value.status ?? '')
    const statusMap: Record<string, string> = {
      '0': '待付款',
      '1': '待发货',
      '2': '待收货',
      '3': '已完成',
      '-1': '已取消',
      '-2': '取消申请中'
    }
    return statusMap[status] || '未知状态'
  } else {
    const status = String(orderDetail.value.order_status ?? '')
    const statusMap: Record<string, string> = {
      'pending_payment': '待付款',
      'paid': '已完成',
      'canceled': '已取消',
      'cancel_request': '取消申请中'
    }
    return statusMap[status] || status
  }
})

const statusClass = computed(() => {
  if (!orderDetail.value) return ''
  
  if (isDrug.value) {
    const status = String(orderDetail.value.status ?? '')
    if (['1', '2', '3'].includes(status)) return 'finished'
    if (['-1', '-2'].includes(status)) return 'canceled'
    return 'pending'
  } else {
    const status = String(orderDetail.value.order_status ?? '')
    if (status === 'paid') return 'finished'
    if (['canceled', 'cancel_request'].includes(status)) return 'canceled'
    return 'pending'
  }
})

const canPay = computed(() => {
  if (!orderDetail.value) return false
  
  if (isDrug.value) {
    return String(orderDetail.value.status) === '0'
  } else {
    return String(orderDetail.value.order_status) === 'pending_payment'
  }
})

const showCancelButton = computed(() => {
  if (!orderDetail.value) return false

  if (isDrug.value) {
    const status = String(orderDetail.value.status ?? '')
    // 待付款可直接取消，已支付/配送中/已完成可申请取消审核
    return ['0', '1', '2', '3'].includes(status)
  } else {
    const status = String(orderDetail.value.order_status ?? '')
    return ['pending_payment', 'paid'].includes(status)
  }
})

const showCancelTip = computed(() => {
  if (!orderDetail.value) return false

  if (isDrug.value) {
    const status = String(orderDetail.value.status ?? '')
    return ['1', '2'].includes(status)
  } else {
    const status = String(orderDetail.value.order_status ?? '')
    return status === 'paid'
  }
})

const canRefund = computed(() => {
  if (!orderDetail.value) return false
  if (!isDrug.value) return false
  const status = String(orderDetail.value.status ?? '')
  return ['1', '2', '3'].includes(status)
})

const showRefundSheet = ref(false)
const refundOptions = [
  { name: '无需退货退款', value: 'no_return' },
  { name: '退货退款', value: 'return_and_refund' },
  { name: '仅退款', value: 'refund_only' }
]

const onSelectRefund = async (option: any) => {
  showRefundSheet.value = false
  try {
    await showConfirmDialog({
      title: '确认申请退款',
      message: `退款类型：${option.name}\n提交后需后台审核，是否继续？`
    })
    const res: any = await applyRefund({
      orderNo: orderDetail.value.order_no,
      refundType: option.value
    })
    if (res.code === 200 || res.data?.code === 200) {
      showSuccessToast('退款申请已提交')
      fetchOrderDetail()
    } else {
      showToast(res.msg || res.message || '申请失败，请重试')
    }
  } catch (error: any) {
    if (error !== 'cancel') {
      console.error('退款申请失败:', error)
      showToast('申请失败，请重试')
    }
  }
}

const fetchOrderDetail = async () => {
  loading.value = true
  try {
    const res: any = await getorder()
    const orders = res.data || []
    
    const order = orders.find((o: any) => {
      if (o.orderType === 'drug') {
        return o.order_no === orderNo
      } else {
        return o.order_no === orderNo || o.id === orderNo
      }
    })
    
    if (order) {
      orderDetail.value = order
      
      if (order.orderType === 'consult' && order.consultation_info_id) {
        const consultRes: any = await getorder()
        const consultOrder = consultRes.data?.find((c: any) => 
          c.id === order.consultation_info_id
        )
        if (consultOrder) {
          consultDetail.value = consultOrder
        }
      }
    } else {
      showToast('订单不存在')
    }
  } catch (error) {
    console.error('获取订单详情失败:', error)
    showToast('获取订单详情失败')
  } finally {
    loading.value = false
  }
}

const handlePay = async () => {
  try {
    if (isDrug.value) {
      const res: any = await payDrugOrder({ orderNo: orderDetail.value.order_no })
      
      if (res.data?.code === 200 || res.code === 200) {
        showToast('支付成功')
        fetchOrderDetail()
      } else {
        showToast(res.data?.message || res.message || '支付失败，请重试')
      }
    } else {
      const res: any = await payOrder({ orderId: orderDetail.value.order_no || orderDetail.value.id })
      
      if (res.data?.code === 200 || res.code === 200) {
        showToast('支付成功')
        fetchOrderDetail()
      } else {
        showToast(res.data?.message || res.message || '支付失败，请重试')
      }
    }
  } catch (error) {
    console.error('支付失败:', error)
    showToast('支付失败，请重试')
  }
}

const handleCancelOrder = async () => {
  try {
    await showConfirmDialog({
      title: '申请取消订单',
      message: '确定要申请取消订单吗？取消申请需要后台管理员审核通过后才能生效。'
    })
    
    const res: any = await cancelOrder({
      orderNo: orderDetail.value.order_no,
      orderType: orderDetail.value.orderType
    })
    
    if (res.code === 200) {
      showSuccessToast('取消申请已提交，请等待管理员审核')
      fetchOrderDetail()
    } else {
      showToast(res.msg || res.message || '申请失败，请重试')
    }
  } catch (error: any) {
    if (error !== 'cancel') {
      console.error('申请取消失败:', error)
      showToast('申请失败，请重试')
    }
  }
}

onMounted(() => {
  if (!orderNo) {
    showToast('订单号不存在')
    setTimeout(() => {
      router.back()
    }, 1500)
    return
  }
  
  fetchOrderDetail()
})
</script>

<style scoped lang="less">
.order-detail-page {
  min-height: 100vh;
  background-color: var(--cp-bg);
  padding-top: 46px;
  padding-bottom: 70px;
}

.order-section {
  margin: 12px;
  padding: 16px;
  background-color: #fff;
  border-radius: 12px;
}

.section-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 12px;
}

.order-status {
  font-size: 18px;
  font-weight: 600;
  
  &.pending {
    color: #ff7b16;
  }
  
  &.finished {
    color: #16c2a3;
  }
  
  &.canceled {
    color: #999;
  }
}

.order-time {
  font-size: 13px;
  color: #999;
}

.section-body {
  border-top: 1px solid #f5f5f5;
  padding-top: 12px;
}

.price-row {
  display: flex;
  align-items: center;
  
  .label {
    font-size: 14px;
    color: #666;
  }
  
  .amount {
    font-size: 22px;
    font-weight: 600;
    color: #eb5757;
  }
}

.status-tip {
  margin-top: 8px;
  font-size: 12px;
  color: #ff7b16;
}

.section {
  margin: 12px;
  padding: 16px;
  background-color: #fff;
  border-radius: 12px;
}

.section-title {
  font-size: 15px;
  font-weight: 500;
  color: #333;
  margin-bottom: 12px;
}

.address-info {
  .receiver-row {
    margin-bottom: 8px;
    
    .name {
      font-size: 15px;
      font-weight: 500;
      color: #333;
      margin-right: 12px;
    }
    
    .phone {
      font-size: 14px;
      color: #666;
    }
  }
  
  .address-row {
    font-size: 14px;
    color: #666;
    line-height: 1.6;
  }
}

.goods-list {
  .goods-item {
    display: flex;
    padding: 12px 0;
    border-bottom: 1px solid #f5f5f5;
    
    &:last-child {
      border-bottom: none;
    }
  }
  
  .goods-image {
    width: 70px;
    height: 70px;
    border-radius: 8px;
    overflow: hidden;
    margin-right: 12px;
    flex-shrink: 0;
    
    img {
      width: 100%;
      height: 100%;
      object-fit: cover;
    }
    
    .image-placeholder {
      width: 100%;
      height: 100%;
      background: linear-gradient(135deg, #ffe9e9, #ffd5d5);
    }
  }
  
  .goods-info {
    flex: 1;
    display: flex;
    flex-direction: column;
    justify-content: space-between;
    
    .goods-name {
      font-size: 14px;
      color: #333;
      line-height: 1.5;
    }
    
    .goods-spec {
      font-size: 12px;
      color: #999;
    }
    
    .goods-extra {
      display: flex;
      justify-content: space-between;
      align-items: center;
      
      .price {
        font-size: 15px;
        font-weight: 600;
        color: #eb5757;
      }
      
      .quantity {
        font-size: 13px;
        color: #999;
      }
    }
  }
}

.consult-info {
  .info-row {
    display: flex;
    margin-bottom: 12px;
    
    &:last-child {
      margin-bottom: 0;
    }
    
    .label {
      width: 80px;
      font-size: 14px;
      color: #666;
      flex-shrink: 0;
    }
    
    .value {
      flex: 1;
      font-size: 14px;
      color: #333;
    }
  }
}

.order-info-list {
  .info-row {
    display: flex;
    padding: 10px 0;
    border-bottom: 1px solid #f5f5f5;
    
    &:last-child {
      border-bottom: none;
    }
    
    .label {
      width: 90px;
      font-size: 13px;
      color: #999;
      flex-shrink: 0;
    }
    
    .value {
      flex: 1;
      font-size: 13px;
      color: #333;
    }
  }
}

.refund-area {
  margin-top: 12px;
  padding-top: 12px;
  border-top: 1px solid #f5f5f5;

  .refund-btn {
    background: var(--cp-primary);
    border: none;
  }

  .refund-tip {
    font-size: 12px;
    color: #999;
    margin-top: 8px;
  }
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

  .cancel-btn {
    flex: 1;
    margin-right: 12px;
  }

  .pay-btn {
    flex: 1;
    margin-left: 12px;
  }
}
</style>
