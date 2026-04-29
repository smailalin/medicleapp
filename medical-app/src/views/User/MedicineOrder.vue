<template>
  <div class="medicine-order-page">
    <cp-nav-bar htitle="药品订单" />
    <van-tabs v-model:active="activeStatus" sticky offset-top="46px" color="#16c2a3">
      <van-tab title="全部" name="" />
      <van-tab title="待付款" name="0" />
      <van-tab title="待收货" name="2" />
      <van-tab title="已完成" name="3" />
    </van-tabs>

    <div class="order-list">
      <van-pull-refresh v-model="refreshing" @refresh="onRefresh">
        <van-list
          v-model:loading="loading"
          :finished="finished"
          finished-text="没有更多了"
          @load="onLoad"
        >
          <div v-for="order in filteredOrders" :key="order.order_no" class="order-card">
            <div class="header van-hairline--bottom">
              <span class="shop">安医互联网医院药房</span>
              <span class="status" :class="{ highlight: order.status == '0' }">
                {{ getStatusText(order.status) }}
              </span>
            </div>

            <div class="body" @click="goDetail(order.order_no)">
              <div v-if="order.items.length === 1" class="single-item">
                <img :src="order.items[0].image_url" alt="" class="thumb" />
                <div class="info">
                  <div class="name van-ellipsis">{{ order.items[0].drug_name || order.items[0].description || '药品' }}</div>
                  <div class="specs">{{ order.items[0].specification }}</div>
                  <div class="price-row">
                    <span class="price">¥{{ order.items[0].unit_price }}</span>
                    <span class="num">x{{ order.items[0].num }}</span>
                  </div>
                </div>
              </div>
              <div v-else class="multi-items">
                <div class="thumbs">
                  <img
                    v-for="(item, i) in order.items.slice(0, 4)"
                    :key="i"
                    :src="item.image_url"
                    class="mini-thumb"
                  />
                </div>
                <div class="summary">
                  <div class="total-price">¥{{ order.total_price }}</div>
                  <div class="total-count">共 {{ order.items.length }} 件</div>
                </div>
              </div>
            </div>

            <div class="footer">
              <div class="total" v-if="order.items.length > 1">
                合计: <span class="amount">¥{{ order.total_price }}</span>
              </div>
              <div class="actions">
                <van-button
                  size="small"
                  round
                  v-if="order.status == '0'"
                  type="primary"
                  class="primary-btn"
                  >去支付</van-button
                >
                <van-button size="small" round v-if="order.status == '3'" class="default-btn"
                  >评价</van-button
                >
                <van-button size="small" round class="default-btn">查看订单</van-button>
              </div>
            </div>
          </div>
        </van-list>
      </van-pull-refresh>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, computed, onMounted } from 'vue'
import { getDrugOrder } from '@/api/order'

const orders = ref<any[]>([])
const activeStatus = ref<string | number>('')
const loading = ref(false)
const finished = ref(true) // Since we don't have pagination, just fetch all
const refreshing = ref(false)

const getStatusText = (status: string | number) => {
  const map: any = {
    '0': '待付款',
    '1': '待发货',
    '2': '待收货',
    '3': '已完成',
    '-1': '已取消',
    '-2': '取消申请中',
  }
  return map[String(status)] || '未知'
}

const filteredOrders = computed(() => {
  if (activeStatus.value === '') return orders.value
  return orders.value.filter((o) => String(o.status) === activeStatus.value)
})

const fetchOrders = async () => {
  try {
    const res = await getDrugOrder()
    orders.value = res.data || []
  } catch (err) {
    console.error(err)
  } finally {
    loading.value = false
    refreshing.value = false
  }
}

const onRefresh = () => {
  fetchOrders()
}

const onLoad = () => {
  // Simple fetch, no paging for now as per current backend logic
  fetchOrders()
}

const goDetail = (id: string) => {
  console.log('Order detail:', id)
}

onMounted(() => {
  fetchOrders()
})
</script>

<style scoped lang="less">
.medicine-order-page {
  background-color: #f6f7f9;
  min-height: 100vh;
}

.order-list {
  padding: 12px;
}

.order-card {
  background: #fff;
  border-radius: 12px;
  margin-bottom: 12px;
  overflow: hidden;
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);

  .header {
    display: flex;
    justify-content: space-between;
    padding: 12px 16px;
    font-size: 13px;

    .shop {
      color: #333;
      font-weight: 500;
    }

    .status {
      color: #999;
      &.highlight {
        color: var(--cp-primary);
      }
    }
  }

  .body {
    padding: 16px;

    .single-item {
      display: flex;
      gap: 12px;
      .thumb {
        width: 70px;
        height: 70px;
        object-fit: cover;
        border-radius: 8px;
        background: #f5f5f5;
      }
      .info {
        flex: 1;
        .name {
          font-size: 14px;
          color: #333;
          font-weight: 600;
          margin-bottom: 4px;
        }
        .specs {
          font-size: 12px;
          color: #999;
          margin-bottom: 8px;
        }
        .price-row {
          display: flex;
          justify-content: space-between;
          align-items: center;
          .price {
            color: #ff4d4f;
            font-size: 16px;
            font-weight: 600;
          }
          .num {
            color: #999;
            font-size: 12px;
          }
        }
      }
    }

    .multi-items {
      display: flex;
      justify-content: space-between;
      align-items: center;
      .thumbs {
        display: flex;
        gap: 8px;
        .mini-thumb {
          width: 56px;
          height: 56px;
          object-fit: cover;
          border-radius: 6px;
          background: #f5f5f5;
        }
      }
      .summary {
        text-align: right;
        .total-price {
          color: #ff4d4f;
          font-size: 15px;
          font-weight: 600;
        }
        .total-count {
          font-size: 12px;
          color: #999;
        }
      }
    }
  }

  .footer {
    padding: 8px 16px 16px;
    display: flex;
    flex-direction: column;
    align-items: flex-end;
    gap: 12px;

    .total {
      font-size: 13px;
      color: #333;
      .amount {
        font-size: 16px;
        font-weight: 600;
      }
    }

    .actions {
      display: flex;
      gap: 8px;

      .default-btn {
        border-color: #ebedf0;
        color: #666;
      }

      .primary-btn {
        background: var(--cp-primary);
        border: none;
      }
    }
  }
}
</style>
