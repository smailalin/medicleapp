<script setup lang="ts">
import { reactive, ref } from 'vue'
import { useRouter } from 'vue-router'
import type { FormInstance, FormRules } from 'element-plus'
import { ElMessage } from 'element-plus'
import { Key, Lock, User } from '@element-plus/icons-vue'
import { useUserStore } from '@/stores/user'

const userStore = useUserStore()

const router = useRouter()
const formRef = ref<FormInstance>()
const loading = ref(false)
const captchaText = ref('')
const captchaImage = ref('')

const form = reactive({
  account: '',
  password: '',
  captcha: '',
})

const rules: FormRules<typeof form> = {
  account: [{ required: true, message: '请输入账号', trigger: 'blur' }],
  password: [{ required: true, message: '请输入密码', trigger: 'blur' }],
  captcha: [{ required: true, message: '请输入验证码', trigger: 'blur' }],
}

const randomCode = (length = 4) => {
  const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'
  return Array.from({ length }, () => chars[Math.floor(Math.random() * chars.length)]).join('')
}

const createCaptchaSvg = (code: string) => {
  const svg = `
<svg xmlns="http://www.w3.org/2000/svg" width="120" height="40">
  <rect width="120" height="40" rx="6" fill="#f5f7fa" />
  <line x1="8" y1="10" x2="112" y2="32" stroke="#dcdfe6" stroke-width="1"/>
  <line x1="18" y1="34" x2="100" y2="8" stroke="#e4e7ed" stroke-width="1"/>
  <text x="60" y="27" text-anchor="middle" font-size="22" font-family="Arial" letter-spacing="4" fill="#303133">${code}</text>
</svg>`
  return `data:image/svg+xml;charset=UTF-8,${encodeURIComponent(svg)}`
}

const refreshCaptcha = () => {
  captchaText.value = randomCode()
  captchaImage.value = createCaptchaSvg(captchaText.value)
}

const handleLogin = async () => {
  if (!formRef.value) {
    return
  }

  try {
    await formRef.value.validate()
    if (form.captcha.toUpperCase() !== captchaText.value) {
      ElMessage.error('验证码错误，请重试')
      form.captcha = ''
      refreshCaptcha()
      return
    }

    loading.value = true
    await userStore.login({
      username: form.account,
      password: form.password,
      captcha: form.captcha,
    })
    ElMessage.success('登录成功')
    router.push('/admin/dashboard')
  } finally {
    loading.value = false
  }
}

const toRegister = () => {
  router.push('/register')
}

refreshCaptcha()
</script>

<template>
  <div class="auth-page">
    <el-card class="auth-card" shadow="hover">
      <div class="auth-title">医疗管理系统登录</div>

      <el-form ref="formRef" :model="form" :rules="rules" label-position="top">
        <el-form-item label="账号" prop="account">
          <el-input v-model="form.account" placeholder="请输入账号">
            <template #prefix>
              <el-icon><User /></el-icon>
            </template>
          </el-input>
        </el-form-item>

        <el-form-item label="密码" prop="password">
          <el-input v-model="form.password" type="password" show-password placeholder="请输入密码">
            <template #prefix>
              <el-icon><Lock /></el-icon>
            </template>
          </el-input>
        </el-form-item>

        <el-form-item label="验证码" prop="captcha">
          <div class="captcha-row">
            <el-input v-model="form.captcha" placeholder="请输入验证码">
              <template #prefix>
                <el-icon><Key /></el-icon>
              </template>
            </el-input>
            <img class="captcha-img" :src="captchaImage" alt="验证码" @click="refreshCaptcha" />
          </div>
        </el-form-item>

        <el-button class="submit-btn" type="primary" :loading="loading" @click="handleLogin">
          登录
        </el-button>

        <el-button type="text" class="link-btn" @click="toRegister">没有账号？去注册</el-button>
      </el-form>
    </el-card>
  </div>
</template>

<style scoped>
.auth-page {
  min-height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 24px;
  background: linear-gradient(135deg, #e8f3ff 0%, #f5f7fa 100%);
}

.auth-card {
  width: 100%;
  max-width: 420px;
  border-radius: 12px;
}

.auth-title {
  text-align: center;
  margin-bottom: 24px;
  font-size: 24px;
  font-weight: 700;
  color: #303133;
}

.captcha-row {
  display: flex;
  width: 100%;
  gap: 12px;
}

.captcha-img {
  width: 120px;
  height: 40px;
  border: 1px solid #dcdfe6;
  border-radius: 6px;
  cursor: pointer;
}

.submit-btn {
  width: 100%;
  margin-top: 8px;
}

.link-btn {
  width: 100%;
  margin-top: 10px;
}
</style>
