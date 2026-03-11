<template>
  <div class="change-password-page">
    <cp-nav-bar title="修改密码" />
    <van-form @submit="onSubmit">
      <van-cell-group inset>
        <van-field
          v-model="oldPassword"
          type="password"
          name="oldPassword"
          label="旧密码"
          placeholder="请输入原密码"
          :rules="[{ required: true, message: '请输入原密码' }]"
        />
        <van-field
          v-model="newPassword"
          type="password"
          name="newPassword"
          label="新密码"
          placeholder="请输入新密码"
          :rules="[
            { required: true, message: '请输入新密码' },
            { pattern: /^\d{6}$/, message: '密码必须为6位数字' }
          ]"
        />
        <van-field
          v-model="confirmPassword"
          type="password"
          name="confirmPassword"
          label="确认密码"
          placeholder="请再次输入新密码"
          :rules="[
            { required: true, message: '请确认新密码' },
            { validator: validateConfirm, message: '两次输入的密码不一致' }
          ]"
        />
      </van-cell-group>
      <div style="margin: 16px;">
        <van-button round block type="primary" native-type="submit" :loading="loading">
          提交修改
        </van-button>
      </div>
    </van-form>
  </div>
</template>

<script setup lang="ts">
import { ref } from 'vue'
import { updatePassword } from '@/api/user'
import { showToast } from 'vant'
import { useRouter } from 'vue-router'

const router = useRouter()
const oldPassword = ref('')
const newPassword = ref('')
const confirmPassword = ref('')
const loading = ref(false)

const validateConfirm = (val: string) => val === newPassword.value

const onSubmit = async () => {
  loading.value = true
  try {
    const res: any = await updatePassword({
      oldPassword: oldPassword.value,
      newPassword: newPassword.value
    })
    if (res.code === 200) {
      showToast('密码修改成功，请重新登录')
      // 清除 token 并跳转登录，或者直接返回
      router.push('/login')
    } else {
      showToast(res.message || '修改失败')
    }
  } catch (err: any) {
    showToast(err.response?.data?.message || '修改失败')
  } finally {
    loading.value = false
  }
}
</script>

<style scoped lang="less">
.change-password-page {
  padding-top: 20px;
}
</style>
