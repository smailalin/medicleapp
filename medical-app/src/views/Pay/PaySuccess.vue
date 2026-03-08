<template>
  <div class="pay-success-page">
    <cp-nav-bar title="支付结果" />
    <div class="success-content">
      <van-icon name="checked" class="success-icon" color="#07c160" />
      <h2 class="title">支付成功</h2>
      <p class="desc">您的订单已支付成功，医生将尽快为您服务</p>

      <div class="order-info">
        <van-cell title="订单号" :value="orderId" />
        <van-cell title="支付金额" :value="`¥${amount}`" />
        <van-cell title="支付时间" :value="payTime" />
      </div>

      <div class="actions">
        <van-button type="primary" block @click="goToConsultRoom">进入问诊室</van-button>
        <van-button plain block @click="goToHome" style="margin-top: 10px">返回首页</van-button>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { showToast } from 'vant'
import { useDoctorStore } from '@/stores'
import { getOrderStatus } from '@/api/alipay'

const router = useRouter()
const route = useRoute()
const doctorStore = useDoctorStore()

const orderId = ref('')
const amount = ref('0')
const payTime = ref('')

onMounted(async () => {
  // 从 URL 参数获取订单信息
  orderId.value = (route.query.orderId as string) || ''
  amount.value = (route.query.amount as string) || '0'

  if (!orderId.value) {
    showToast('订单信息获取失败')
    return
  }

  // 验证订单是否真的支付成功
  try {
    const res = await getOrderStatus(orderId.value)
    console.log('验证订单状态:', res)

    if (res.code === 200) {
      if (res.data.orderStatus !== 'paid') {
        showToast('订单未支付')
        router.replace('/consult/pay')
        return
      }
      
      // 订单已支付，继续显示成功页面
      // 获取当前时间
      const now = new Date()
      payTime.value = `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}-${String(now.getDate()).padStart(2, '0')} ${String(now.getHours()).padStart(2, '0')}:${String(now.getMinutes()).padStart(2, '0')}`

      // 清空之前的问诊缓存
      doctorStore.deleteAllCache()
    } else {
      showToast('验证订单状态失败')
    }
  } catch (error) {
    console.error('验证订单状态失败:', error)
    showToast('验证订单状态失败')
  }
})

// 进入问诊室
const goToConsultRoom = () => {
  router.push({
    path: '/room',
    query: { orderId: orderId.value },
  })
}

// 返回首页
const goToHome = () => {
  router.push('/')
}
</script>

<style scoped lang="less">
.pay-success-page {
  min-height: 100vh;
  background-color: var(--cp-bg);
  padding-top: 46px;
}

.success-content {
  padding: 40px 16px;
  text-align: center;

  .success-icon {
    font-size: 80px;
    margin-bottom: 20px;
  }

  .title {
    font-size: 24px;
    font-weight: 600;
    color: var(--cp-text1);
    margin-bottom: 10px;
  }

  .desc {
    font-size: 14px;
    color: var(--cp-text3);
    margin-bottom: 30px;
  }

  .order-info {
    background: #fff;
    border-radius: 8px;
    margin-bottom: 30px;
    overflow: hidden;

    :deep(.van-cell) {
      font-size: 14px;
    }

    :deep(.van-cell__value) {
      color: var(--cp-text2);
    }
  }

  .actions {
    padding: 0 16px;
  }
}
</style>
