<template>
  <div class="order-card" @click="handleOrderClick">
    <!-- 药品订单 -->
    <template v-if="isDrug">
      <div class="order-card-header" @click.stop>
        <div class="order-shop">互联网医院药房</div>
        <div class="order-status" :class="{ finished: !isDrugPendingPayment }">
          {{ drugStatusText }}
        </div>
      </div>
      <div class="order-card-body" @click.stop>
        <template v-if="drugItems.length <= 1">
          <div class="order-goods" v-for="item in drugItems" :key="item.item_id">
            <div class="goods-thumb">
              <lazy-component>
                <img v-if="item.image_url" v-lazy="item.image_url" class="goods-img" />
                <div v-else class="goods-placeholder"></div>
              </lazy-component>
            </div>
            <div class="goods-info">
              <div class="goods-name">
                {{ item.description || item.comment || item.drug_code }}
              </div>
              <div class="goods-specs">{{ item.specification }}</div>
            </div>
            <div class="goods-extra">
              <div class="goods-price">¥{{ item.unit_price }}</div>
              <div class="goods-count">×{{ item.num }}</div>
            </div>
          </div>
          <div class="order-summary">
            共 {{ totalDrugCount }} 件商品 合计：
            <span class="order-summary-price">¥{{ drugTotalPrice }}</span>
          </div>
        </template>
        <template v-else>
          <div class="order-multi">
            <div class="order-multi-images">
              <div class="order-multi-item" v-for="item in drugItems" :key="item.item_id">
                <lazy-component>
                  <img v-if="item.image_url" v-lazy="item.image_url" class="order-multi-img" />
                  <div v-else class="order-multi-placeholder"></div>
                </lazy-component>
              </div>
            </div>
            <div class="order-multi-summary">
              <div class="multi-price">¥{{ drugTotalPrice }}</div>
              <div class="multi-count">共 {{ totalDrugCount }} 件</div>
            </div>
          </div>
        </template>
      </div>
      <div class="order-card-footer" @click.stop>
        <van-button v-if="isDrugPendingPayment" size="small" class="btn-secondary" round>
          取消订单
        </van-button>
        <van-button
          v-if="isDrugPendingPayment"
          size="small"
          type="primary"
          round
          class="btn-primary"
          @click="handlePay"
        >
          去支付
        </van-button>

        <van-button v-if="!isDrugPendingPayment" size="small" class="btn-secondary" round @click="handleOrderClick">
          查看详情
        </van-button>
        <van-button v-if="!isDrugPendingPayment" size="small" round class="btn-secondary">
          再次购买
        </van-button>
      </div>
    </template>

    <!-- 咨询订单 -->
    <template v-else-if="isConsult">
      <div class="order-card-header" @click.stop>
        <div class="order-shop">在线问诊</div>
        <div class="order-status" :class="{ finished: !isConsultPendingPayment }">
          {{ consultStatusText }}
        </div>
      </div>
      <div class="order-card-body" @click.stop>
        <div class="order-goods">
          <div class="goods-thumb"></div>
          <div class="goods-info">
            <div class="goods-name">{{ consultServiceName }}</div>
            <div class="goods-specs">{{ consultCreatedTime }}</div>
          </div>
          <div class="goods-extra">
            <div class="goods-price">¥{{ consultPrice }}</div>
          </div>
        </div>
      </div>
      <div class="order-card-footer" @click.stop>
        <van-button v-if="isConsultPendingPayment" size="small" class="btn-secondary" round>
          取消订单
        </van-button>
        <van-button
          v-if="isConsultPendingPayment"
          size="small"
          type="primary"
          round
          class="btn-primary"
          @click="handlePay"
        >
          去支付
        </van-button>

        <van-button v-if="!isConsultPendingPayment" size="small" class="btn-secondary" round @click="handleOrderClick">
          查看详情
        </van-button>
        <van-button v-if="!isConsultPendingPayment" size="small" round class="btn-secondary">
          再次问诊
        </van-button>
      </div>
    </template>
  </div>
</template>

<script setup lang="ts">
import { computed } from 'vue'
import { useRouter } from 'vue-router'
import { showToast } from 'vant'
import { payDrugOrder } from '@/api/drugs'
import { payOrder } from '@/api/mokepay'

const router = useRouter()

const props = defineProps<{
  order: any
}>()

const emit = defineEmits<{
  (e: 'paymentSuccess'): void
}>()

const handleOrderClick = () => {
  const orderNo = props.order.order_no || props.order.id
  const type = props.order.orderType
  router.push({
    path: '/order/detail',
    query: {
      orderNo,
      type
    }
  })
}

const handlePay = async () => {
  try {
    if (isDrug.value) {
      // 药品订单支付
      const orderNo = props.order.order_no || props.order.id
      if (!orderNo) {
        showToast('订单号不存在')
        return
      }
      const res: any = await payDrugOrder({ orderNo })
      console.log('药品订单支付结果:', res)
      
      if (res.data?.code === 200 || res.code === 200) {
        showToast('支付成功')
        emit('paymentSuccess')
      } else {
        showToast(res.data?.message || res.message || '支付失败，请重试')
      }
    } else if (isConsult.value) {
      // 问诊订单支付
      const orderNo = props.order.order_no || props.order.id
      if (!orderNo) {
        showToast('订单号不存在')
        return
      }
      const res: any = await payOrder({ orderId: orderNo })
      console.log('问诊订单支付结果:', res)
      
      if (res.data?.code === 200 || res.code === 200) {
        showToast('支付成功')
        emit('paymentSuccess')
      } else {
        showToast(res.data?.message || res.message || '支付失败，请重试')
      }
    }
  } catch (error) {
    console.error('支付失败:', error)
    showToast('支付失败，请重试')
  }
}

const isDrug = computed(() => props.order.orderType === 'drug')
const isConsult = computed(() => props.order.orderType === 'consult')

const drugItems = computed(() => (props.order.items || []) as any[])

const totalDrugCount = computed(() =>
  drugItems.value.reduce((sum, item) => sum + (Number(item.num) || 0), 0),
)

const drugTotalPrice = computed(() => props.order.total_price || 0)

const isDrugPendingPayment = computed(() => {
  const status = String(props.order.status ?? '')
  return status === '0'
})

const isDrugFinished = computed(() => {
  const status = String(props.order.status ?? '')
  if (['1', '2', '3'].includes(status)) return true
  return false
})

const drugStatusText = computed(() => {
  const status = String(props.order.status ?? '')
  if (status === '0') return '待付款'
  if (status === '1') return '待发货'
  if (status === '2') return '待收货'
  if (status === '3') return '已完成'
  if (status === '-1') return '已取消'
  if (status === '-2') return '取消申请中'
  return '未知状态'
})

const consultPrice = computed(() => props.order.price || 0)
const consultServiceName = computed(() => props.order.service_name || '在线咨询')
const consultCreatedTime = computed(() => props.order.created_at || '')

const isConsultPendingPayment = computed(() => {
  const status = String(props.order.order_status ?? '')
  return status === 'pending_payment'
})

const isConsultFinished = computed(() => {
  const status = String(props.order.order_status ?? '')
  if (status === 'paid') return true
  return false
})

const consultStatusText = computed(() => {
  const status = String(props.order.order_status ?? '')
  if (status === 'pending_payment') return '待付款'
  if (status === 'paid') return '已完成'
  return status || '未知状态'
})
</script>

<style scoped lang="less">
.order-card {
  background-color: #fff;
  border-radius: 12px;
  padding: 12px 12px 10px;
  margin-bottom: 10px;
}

.order-card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 8px;

  .order-shop {
    font-size: 14px;
    color: #333;
  }

  .order-status {
    font-size: 13px;
    color: #ff7b16;
  }

  .finished {
    color: #16c2a3;
  }
}

.order-card-body {
  border-top: 1px solid #f5f5f5;
  border-bottom: 1px solid #f5f5f5;
  padding: 10px 0;
}

.order-goods {
  display: flex;
  align-items: center;
}

.goods-thumb {
  width: 52px;
  height: 52px;
  border-radius: 6px;
  margin-right: 10px;
  overflow: hidden;
}

.goods-info {
  flex: 1;

  .goods-name {
    font-size: 14px;
    color: #333;
    margin-bottom: 4px;
  }

  .goods-specs {
    font-size: 12px;
    color: #999;
  }
}

.goods-extra {
  text-align: right;
  min-width: 60px;

  .goods-price {
    font-size: 14px;
    color: #eb5757;
    margin-bottom: 4px;
  }

  .goods-count {
    font-size: 12px;
    color: #666;
  }
}

.order-summary {
  text-align: right;
  margin-top: 8px;
  font-size: 13px;
  color: #333;

  .order-summary-price {
    font-size: 15px;
    font-weight: 600;
  }
}

.order-card-footer {
  display: flex;
  justify-content: flex-end;
  align-items: center;
  gap: 8px;
  padding-top: 8px;
}

.btn-secondary {
  border-color: #ccc;
  color: #333;
}

.btn-primary {
  padding: 0 14px;
}

.goods-img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  display: block;
}

.goods-placeholder {
  width: 100%;
  height: 100%;
  background: linear-gradient(135deg, #ffe9e9, #ffd5d5);
}

.order-multi {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.order-multi-images {
  display: flex;
  gap: 8px;
  overflow: hidden;
}

.order-multi-item {
  width: 56px;
  height: 56px;
  border-radius: 6px;
  overflow: hidden;
  background-color: #f5f5f5;
}

.order-multi-img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  display: block;
}

.order-multi-placeholder {
  width: 100%;
  height: 100%;
  background: linear-gradient(135deg, #ffe9e9, #ffd5d5);
}

.order-multi-summary {
  text-align: right;
  min-width: 80px;
}

.multi-price {
  font-size: 14px;
  color: #eb5757;
  margin-bottom: 4px;
}

.multi-count {
  font-size: 12px;
  color: #666;
}
</style>
