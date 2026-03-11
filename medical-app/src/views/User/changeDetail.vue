<template>
  <cp-nav-bar :htitle="`更改${label}`" right="保存" @click-right="onSave"></cp-nav-bar>
  <div class="input">
    <input v-model="value" type="text" :placeholder="placeholder" />
    <div class="hint">{{ hint }}</div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted, computed } from 'vue'
import { updateUserInfo } from '@/api/user'
import { useUserStore } from '@/stores'
import { useRoute, useRouter } from 'vue-router'
import { showToast } from 'vant'

const userStore = useUserStore()
const route = useRoute()
const router = useRouter()

const label = ref('')
const value = ref('')

const placeholder = computed(() => `请输入${label.value}`)
const hint = computed(() => {
  if (label.value === '名字') return '好的名字能让医生更容易记住你哦'
  if (label.value === '手机号码') return '手机号码将用于接收重要的问诊通知'
  return ''
})

onMounted(() => {
  const { title } = route.query
  label.value = title as string

  const info = userStore.userInfo as any || {}
  if (title === '名字') {
    value.value = info.username || info.account || ''
  } else if (title === '手机号码') {
    value.value = info.mobile || ''
  }
})

async function onSave() {
  if (!value.value.trim()) {
    showToast(`请输入${label.value}`)
    return
  }

  try {
    let res: any
    if (label.value === '名字') {
      res = await updateUserInfo({ username: value.value })
    } else if (label.value === '手机号码') {
      // 简单的手机号校验
      if (!/^1[3-9]\d{9}$/.test(value.value)) {
        showToast('请输入正确的手机号码')
        return
      }
      res = await updateUserInfo({ mobile: value.value })
    }

    if (res?.code === 200) {
      showToast('保存成功')
      await userStore.getUserInfo()
      router.back()
    } else {
      showToast(res?.message || '保存失败')
    }
  } catch (err) {
    console.error(err)
    showToast('网络错误，请稍后重试')
  }
}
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
