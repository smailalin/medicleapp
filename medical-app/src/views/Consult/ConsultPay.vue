<template>
  <div class="consult-pay-page">
    <cp-nav-bar title="支付" />
    <div class="pay-info">
      <p class="tit">图文问诊 {{ price }} 元</p>
      <img class="img" src="@/assets/avatar-doctor.svg" />
      <p class="desc">
        <span>极速问诊</span>
        <span>自动分配医生</span>
      </p>
    </div>
    <van-cell-group>
      <van-cell title="优惠券" :value="`-¥0`" />
      <van-cell title="积分抵扣" :value="`-¥0`" />
      <van-cell title="实付款" :value="`¥${price}`" class="pay-price" />
    </van-cell-group>
    <div class="pay-space"></div>
    <van-cell-group>
      <van-cell
        title="患者信息"
        :value="`${currentUserinfo.real_name} | ${calculateAge(currentUserinfo.birthday)}岁 | ${currentUserinfo.gender === '1' ? '男' : '女'}`"
      ></van-cell>
      <van-cell title="病情描述" label="腿痛"></van-cell>
    </van-cell-group>
    <div class="pay-schema">
      <van-checkbox v-model="agree"> 我已同意 <span class="text">支付协议</span> </van-checkbox>
    </div>
    <van-submit-bar
      button-type="primary"
      :price="price * 100"
      button-text="立即支付"
      text-align="left"
      @click="submit"
      :loading="loading"
    />
    <!-- 支付抽屉，控制面板 -->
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
            <span class="amount">￥{{ price }}</span>
          </div>
          <div class="zfb">
            <cp-svg name="consult-alipay" width="25px" height="25px"></cp-svg>
            <span class="text">支付宝支付</span>
            <van-radio name="2"></van-radio>
          </div>
          <van-button type="primary" block @click="mokepay">支付</van-button>
        </van-radio-group>
      </div>
    </van-action-sheet>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted, onUnmounted, computed } from 'vue'
import { useRouter, onBeforeRouteLeave } from 'vue-router'
import { showToast, showConfirmDialog } from 'vant'
import { useDoctorStore } from '@/stores'
import { useDepartmentStore } from '@/stores'
// 计算年龄工具函数
import { calculateAge } from '@/utils/calculateAge'
// 订单相关接口
import { getOrderStatus } from '@/api/alipay'
// 模拟订单创建接口
import { createPayOrder, generateOrderId, payOrder } from '@/api/mokepay'
// 事件总线，用于接收上一个页面选择的医生信息
import emitter from '@/utils/emitter'

// ================================
// 基础状态 & 计算属性
// ================================
const router = useRouter()
const doctorStore = useDoctorStore()
const departmentStore = useDepartmentStore()
// 当前选择的就诊人信息
const currentUserinfo = computed(() => doctorStore.currentUserinfo)

// 根据问诊类型计算价格
const price = computed(() => {
  return doctorStore.inquiryCategory === 1 ? 39 : 39
})

// 支付勾选状态与弹窗状态
const agree = ref(false)
const loading = ref(false)
const show = ref(false)
const checked = ref('1')

// 订单相关状态
const orderId = ref('')
const pollingTimer = ref<number | null>(null) // 轮询定时器
const isPaymentRedirect = ref(false) // 是否正在跳转到支付页

// ================================
// 事件监听
// ================================

// 接收上一页选择的医生信息（目前仅打印，可作为后续扩展点）
emitter.on('select-doctor', (data) => {
  console.log('选择的医生信息:', data)
})

// ================================
// 支付流程相关逻辑
// ================================

// 底部提交条点击：校验协议勾选并打开支付方式弹窗
const submit = async () => {
  if (!agree.value) return showToast('请勾选我同意支付协议')
  show.value = true

  const res1: any = await generateOrderId()
  orderId.value = res1.data?.orderId || ''
  console.log('生成模拟订单号:', res1)
  // 模拟支付订单，在点击立即支付的时候就要调用模拟支付接口，并且要获取订单号
  const patientInfoWithoutPic = { ...(doctorStore.patientInfo || {}) }
  const attachments = patientInfoWithoutPic.pic ? patientInfoWithoutPic.pic.map((p: any) => p.url) : []
  delete (patientInfoWithoutPic as any).pic
  const data = {
    ...doctorStore.currentUserinfo,
    ...departmentStore.selectDepartment,
    ...patientInfoWithoutPic,
    attachments,
    orderNo: orderId.value,
  }
  // 3. 调用模拟支付接口
  const res = await createPayOrder(data)

  console.log(res)
}

// 支付方式抽屉关闭前的二次确认
const onClose = () => {
  showConfirmDialog({
    title: '关闭支付',
    message: '取消将无法获得医生回复，是否确认取消?',
    cancelButtonText: '仍要关闭',
    confirmButtonText: '继续支付',
  })
    .then(() => {
      // 用户选择继续支付，保持当前状态即可
    })
    .catch(() => {
      // 用户确认关闭：重置订单并返回极速问诊页
      orderId.value = ''
      router.replace('/consult/fast')
    })
}

// 模拟支付订单
const mokepay = async () => {
  if (!orderId.value) {
    showToast('订单信息缺失，请稍后重试')
    return
  }

  try {
    const res: any = await payOrder({ orderId: orderId.value })
    console.log('模拟支付结果:', res)

    if (res.data?.code !== 200) {
      showToast(res.data?.message || '支付失败，请重试')
      return
    }

    const data = res.data.data || {}
    const session = data.session || {}

    router.replace({
      path: '/room',
      query: {
        id: (session.id ?? session.session_id ?? '').toString(),
        order_no: data.orderNo || orderId.value,
      },
    })
  } catch (error) {
    console.error('模拟支付接口调用失败:', error)
    showToast('支付失败，请重试')
  }
}

// 创建订单并唤起支付
// const createPayment = async () => {
//   // 目前微信支付暂不支持
//   if (checked.value === '1') {
//     showToast('暂不支持微信支付')
//     return
//   }

//   try {
//     loading.value = true

//     // 组装订单数据：包含就诊人和病情信息
//     const orderData = {
//       ...doctorStore.currentUserinfo,
//       ...doctorStore.patientInfo,
//       inquiryCategory: doctorStore.inquiryCategory,
//       price: price.value,
//     }

//     console.log('正在创建订单，数据详情:', orderData)
//     console.log('Store currentUserinfo:', doctorStore.currentUserinfo)
//     console.log('Store patientInfo:', doctorStore.patientInfo)

//     // 基本数据校验
//     if (!orderData.real_name) {
//       console.error('错误:实名信息缺失')
//       showToast('患者信息缺失，请重新选择患者')
//       return
//     }
//     if (!orderData.illness) {
//       console.error('错误:病情描述缺失')
//       // 如果后端允许病情为空，则这里只做告警不拦截
//     }

//     // 创建订单，获取支付链接 HTML
//     const result = await createOrder(orderData)
//     orderId.value = result.data.orderNumber
//     paymentUrl.value = result.data.paymentUrl

//     // 持久化订单号，防止从支付页返回后丢失
//     localStorage.setItem('lastConsultOrderId', orderId.value)
//     console.log('订单创建成功:', orderId.value)
//     console.log('支付链接:', paymentUrl.value)

//     // 创建临时容器承载支付宝返回的 form 表单
//     const div = document.createElement('div')
//     div.innerHTML = paymentUrl.value
//     document.body.appendChild(div)

//     // 标记当前是跳转支付，允许路由离开本页面
//     isPaymentRedirect.value = true

//     // 查找表单并提交，浏览器会自动执行其中的脚本
//     const form = div.querySelector('form') as HTMLFormElement
//     if (form) {
//       form.submit()

//       // 提交表单后立即启动轮询订单状态
//       startPollingOrderStatus(orderId.value)
//     } else {
//       showToast('支付链接格式错误')
//       console.error('未找到支付表单')
//     }
//   } catch (error) {
//     console.error('支付失败:', error)
//     showToast('支付失败，请重试')
//   } finally {
//     loading.value = false
//   }
// }

// ================================
// 路由守卫 & 生命周期
// ================================

// 当产生订单号后，阻止用户直接后退离开支付页（除非是去支付）
onBeforeRouteLeave(() => {
  // 跳转到第三方支付时放行
  if (isPaymentRedirect.value) return true
  // 只要订单编号存在，就不允许离开当前页面
  if (orderId.value) return false
})

// 页面挂载时，恢复可能存在的未完成订单
onMounted(async () => {
  const lastOrderId = localStorage.getItem('lastConsultOrderId')
  if (!lastOrderId) return

  try {
    const res = await getOrderStatus(lastOrderId)
    // 如果订单已支付，直接进入问诊室
    if (res.code === 200 && res.data.orderStatus === 'paid') {
      localStorage.removeItem('lastConsultOrderId')
      router.replace({
        path: '/room',
        query: { orderId: lastOrderId },
      })
    }
  } catch (e) {
    console.error('查询订单状态失败:', e)
  }
})

// 组件卸载时清理定时器，防止内存泄漏
onUnmounted(() => {
  if (pollingTimer.value) {
    console.log('组件卸载，清理轮询定时器')
    clearInterval(pollingTimer.value)
    pollingTimer.value = null
  }
})
</script>

<style scoped lang="less">
.consult-pay-page {
  padding: 46px 0 50px 0;
}
.pay-info {
  display: flex;
  padding: 15px;
  flex-wrap: wrap;
  align-items: center;
  .tit {
    width: 100%;
    font-size: 16px;
    margin-bottom: 10px;
  }
  .img {
    margin-right: 10px;
    width: 38px;
    height: 38px;
    border-radius: 4px;
    overflow: hidden;
  }
  .desc {
    flex: 1;
    > span {
      display: block;
      color: var(--cp-tag);
      &:first-child {
        font-size: 16px;
        color: var(--cp-text2);
      }
    }
  }
}
.pay-price {
  :deep(.van-cell__title) {
    font-size: 16px;
  }
  :deep(.van-cell__value) {
    font-size: 16px;
    color: var(--cp-price);
  }
}
.pay-space {
  height: 12px;
  background-color: var(--cp-bg);
}
.pay-schema {
  height: 56px;
  display: flex;
  align-items: center;
  justify-content: center;
  .text {
    color: var(--cp-primary);
  }
}
:deep(.van-submit-bar__button) {
  font-weight: normal;
  width: 160px;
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
    /* 同时作用于微信和支付宝 */
    margin: 15px 16px;
    display: flex;
    align-items: center;
    justify-content: space-between; /* 使元素分布在两端 */

    .text {
      flex: 1; /* 让文本占据中间空间 */
      margin-left: 10px;
    }

    /* 移除原来的 .radio 样式，因为 van-radio 会自动靠右 */
  }

  /* 让图标和文本在一起 */
  :deep(.van-radio) {
    margin-left: auto; /* 将单选框推到最右侧 */
  }

  /* 可能需要调整单选框的样式 */
  :deep(.van-radio__label) {
    margin-left: 0;
  }
}
</style>
