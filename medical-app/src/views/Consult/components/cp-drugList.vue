<template>
  <van-row class="drug_item" v-for="item in drugsList" :key="item.id">
    <van-col span="7">
      <van-image width="80" height="70" :src="item.drug_img" class="drug-image" />
    </van-col>
    <van-col span="12">
      <div class="drug_name">{{ item.drug_name }}</div>
      <div class="msg">
        <span class="is_prescription">处方药</span><span class="capacity">85ml</span>
      </div>
      <div class="drug_price">￥{{ item.drug_price }}</div>
    </van-col>
    <van-col span="4">
      <div class="container">
        <van-button
          v-if="item.num > 0"
          width="20px"
          icon="minus"
          type="primary"
          class="add"
          @click="drugsStore.decreaseNum(item.id)"
        />
        <span v-if="item.num > 0">{{ item.num }}</span>
        <van-button
          width="20px"
          icon="plus"
          type="primary"
          class="add"
          @click="drugsStore.addNum(item.id)"
        />
      </div>
    </van-col>
  </van-row>
</template>

<script setup lang="ts">
// 导入stores.drugs.ts文件
import { useDrugsStore } from '@/stores'
const drugsStore = useDrugsStore()
// 接受父组件的数据
defineProps<{
  drugsList: any
}>()
</script>

<style scoped lang="less">
.van-row {
  height: 106.5px;
  padding: 15px 15px 15px 21.5px;
  border-bottom: 1px solid rgb(222, 221, 221);
}
.drug_name {
  color: #121826;
  font-size: 15px;
}
.is_prescription {
  width: 48px;
  height: 20px;
  background-color: #16c2a3;
  font-size: 12px;
  padding: 2px 6px 2px 6px;
  color: white;
}
.msg {
  margin-top: 5px;
}
.capacity {
  font-size: 14px;
  color: #979797;
  margin-left: 3px;
}
.drug_price {
  margin-top: 5px;
  font-size: 16px;
  color: #eb5757;
}
:deep(.add) {
  width: 20px !important;
  height: 20px !important;
  min-width: 20px !important;
  min-height: 20px !important;
  border-radius: 6px !important;
  background: #eaf8f6 !important;
  border: 1px solid #16c2a3 !important;
  color: #16c2a3 !important;
  padding: 0 !important;

  // 确保图标也按比例缩放
  .van-icon {
    font-size: 12px !important;
    line-height: inherit !important;
  }

  // 覆盖默认的按钮内边距
  &::before {
    display: none !important;
  }
}
.drug_item {
  position: relative;
  .drug-image {
    display: block;
    width: 80px;
    height: 70px;
    object-fit: cover;
  }
}
.container {
  position: absolute;
  display: flex;
  justify-content: space-between;
  width: 67.5px;
  height: 20px;
  right: 15px;
  bottom: 15px;
}
--van-submit-bar-z-index {
  z-index: 999;
}
</style>
