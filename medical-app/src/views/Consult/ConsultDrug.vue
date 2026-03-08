<template>
  <div class="center">
    <cp-nav-bar htitle="开药"></cp-nav-bar>
    <div class="search">
      <van-search v-model="keyword" @cancel="onCancel" placeholder="请输入搜索关键词" />
    </div>
    <cpDrugList class="cpDrugList" :drugsList="filteredDrugList"></cpDrugList>
    <van-submit-bar :price="drugsStore.totalPrice * 100" button-text="提交订单" @submit="onSubmit">
      <van-icon name="cart-o" size="30px" @click="showBottom = true" />
      <van-popup v-model:show="showBottom" round position="bottom" :style="{ height: '50%' }">
        <div style="margin-bottom: 50px">
          <cpDrugList class="cpDrugList" :drugsList="selectedList"></cpDrugList>
        </div>
        <van-submit-bar
          :price="drugsStore.totalPrice * 100"
          button-text="提交订单"
          @submit="onSubmit"
        />
      </van-popup>
    </van-submit-bar>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted, computed } from 'vue'
import { showToast } from 'vant'
import { useDrugsStore } from '@/stores'
import cpDrugList from './components/cp-drugList.vue'
const drugsStore = useDrugsStore()
const keyword = ref('')
const drugList = computed(() => drugsStore.drugsList)
const selectedList = computed(() => drugsStore.selectedDrugs)
const showBottom = ref(false)

// 根据关键词筛选药品列表
const filteredDrugList = computed(() => {
  if (!keyword.value) {
    // 如果关键词为空，返回完整列表
    return drugList.value
  }
  // 根据drug_name字段筛选匹配的药品
  return drugList.value.filter((drug) =>
    drug.drug_name.toLowerCase().includes(keyword.value.toLowerCase()),
  )
})

const onCancel = () => showToast('取消')

// 提交订单
const onSubmit = () => showToast('点击按钮')
onMounted(() => {
  drugsStore.getDrugsList()
})
</script>

<style scoped lang="less">
.center {
  height: 100%;
  padding-bottom: 50px; // 添加底部内边距以避免内容被 van-submit-bar 遮挡
  box-sizing: border-box; // 确保 padding 不会增加元素总高度
}

.search {
  height: 44px;
}
.cpDrugList {
  margin-bottom: 50px;
}
::deep(.van-popup) {
  height: 200px;
}
</style>
