<template>
  <div class="order-page">
    <cp-nav-bar htitle="我的订单"></cp-nav-bar>
    <OrderHeaderBar />

    <div class="order-list">
      <OrderAll v-for="order in orders" :key="order.order_no || order.id" :order="order" @payment-success="refreshOrders" />
    </div>
  </div>
</template>

<script setup lang="ts">
import OrderHeaderBar from './components/order-header-bar.vue'
import { ref, onMounted } from 'vue'
import OrderAll from './components/order-all.vue'
import { getorder } from '@/api/order'
const orders = ref<any[]>([])

const refreshOrders = async () => {
  const res = await getorder()
  console.log(res)
  orders.value = res.data || []
}

onMounted(async () => {
  await refreshOrders()
})
</script>

<style scoped lang="less">
.order-page {
  height: 100vh;
  background-color: var(--cp-bg);
  // padding-top: 46px;
  box-sizing: border-box;
  overflow-y: auto;
}

.order-header {
  background-color: #fff;
  padding: 10px 12px 0;
}

.tabs {
  display: flex;
  justify-content: space-between;
  padding-bottom: 10px;

  .tab {
    flex: 1;
    text-align: center;
    font-size: 14px;
    color: #666;
    padding: 8px 0;
  }

  .active {
    color: #16c2a3;
    font-weight: 500;
    position: relative;

    &::after {
      content: '';
      position: absolute;
      left: 50%;
      bottom: 0;
      transform: translateX(-50%);
      width: 30px;
      height: 3px;
      border-radius: 2px;
      background-color: #16c2a3;
    }
  }
}

.banner {
  margin: 10px 12px;
  padding: 14px 16px;
  border-radius: 12px;
  position: relative;
  overflow: hidden;
  display: flex;
  align-items: center;
  background: linear-gradient(90deg, #ffd4dd 0%, #ffb3c8 50%, #ff9f9f 100%);

  .banner-left {
    flex: 1;
    z-index: 1;
  }

  .banner-title {
    font-size: 16px;
    font-weight: 600;
    color: #80211c;
    margin-bottom: 4px;
  }

  .banner-sub {
    font-size: 12px;
    color: #9a433b;
  }

  .banner-right {
    z-index: 1;
  }

  .banner-btn {
    padding: 0 14px;
    border: none;
    font-size: 12px;
    color: #fff;
  }

  .banner-bg {
    position: absolute;
    right: -10px;
    bottom: -10px;
    width: 80px;
    height: 80px;
    border-radius: 50%;
    background: rgba(255, 255, 255, 0.4);
  }
}

.order-list {
  padding: 0 12px 16px;
}
</style>
