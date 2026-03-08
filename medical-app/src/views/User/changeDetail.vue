<template>
  <cp-nav-bar :htitle="`更改${label}`" right="保存" @click-right="onSave"></cp-nav-bar>
  <div class="input">
    <input v-model="name" type="text" placeholder="请输入内容" />
    <div class="hint">输入你的名字!!!</div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { updateName } from '@/api/user'
import { useUserStore } from '@/stores'
const userStore = useUserStore()
import { useRoute } from 'vue-router'
const route = useRoute()
const name = ref(userStore.userInfo.account)
const label = ref<any>('')
async function onSave() {
  const res = await updateName(name.value)
  console.log(res)
  userStore.getUserInfo()
}
// 页面挂载接受query参数
onMounted(() => {
  console.log(route.query)
  const { title } = route.query
  label.value = title
})
</script>

<style scoped lang="less">
.input {
  width: 100%;
  padding: 0 10px;
  input {
    width: 100%;
    height: 30px;
    background-color: transparent;
    border-bottom: 1px solid black;
  }
  .hint {
    font-size: 12px;
    color: #969696;
  }
}
:deep(.van-nav-bar__content) {
  background-color: transparent !important;
}
</style>
