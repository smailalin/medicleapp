<template>
  <div class="login-page">
    <cp-nav-bar :htitle="navTitle" :right="navRightText" @click-right="handleNavRight" />

    <div class="login-head">
      <h3>{{ headTitle }}</h3>
      <p>{{ headDesc }}</p>
    </div>

    <div class="login-form">
      <van-form @submit="onSubmit">
        <van-cell-group inset>
          <van-field
            v-model="form.account"
            name="account"
            placeholder="账号"
            :rules="[{ required: true, message: '请输入账号' }]"
          >
            <template #left-icon>
              <van-icon name="manager-o" />
            </template>
          </van-field>

          <van-field
            v-if="mode !== 'forgot'"
            v-model="form.password"
            :type="showPassword ? 'text' : 'password'"
            name="password"
            placeholder="密码"
            :rules="[{ required: true, message: '请输入密码' }]"
          >
            <template #left-icon>
              <van-icon name="closed-eye" />
            </template>
            <template #button>
              <cp-icon
                class="eye-icon"
                :name="showPassword ? 'login-eye-on' : 'login-eye-off'"
                @click.stop="showPassword = !showPassword"
              />
            </template>
          </van-field>

          <van-field
            v-if="mode !== 'login'"
            v-model="form.email"
            name="email"
            placeholder="邮箱"
            :rules="[
              { required: true, message: '请输入邮箱' },
              { pattern: /.+@.+\..+/, message: '邮箱格式不正确' },
            ]"
          >
            <template #left-icon>
              <van-icon name="envelop-o" />
            </template>
          </van-field>

          <van-field
            v-if="mode !== 'login'"
            v-model="form.code"
            name="code"
            placeholder="验证码"
            :rules="[{ required: true, message: '请输入验证码' }]"
          >
            <template #left-icon>
              <van-icon name="comment-o" />
            </template>
            <template #button>
              <span class="code-btn" :class="{ disabled: time > 0 }" @click="sendCode">
                {{ time > 0 ? `${time}s后重试` : '获取验证码' }}
              </span>
            </template>
          </van-field>

          <van-field
            v-if="mode === 'forgot'"
            v-model="form.newPassword"
            :type="showNewPassword ? 'text' : 'password'"
            name="newPassword"
            placeholder="新密码"
            :rules="passwordRule"
          >
            <template #left-icon>
              <van-icon name="closed-eye" />
            </template>
            <template #button>
              <cp-icon
                class="eye-icon"
                :name="showNewPassword ? 'login-eye-on' : 'login-eye-off'"
                @click.stop="showNewPassword = !showNewPassword"
              />
            </template>
          </van-field>

          <van-field
            v-if="mode === 'forgot'"
            v-model="form.confirmPassword"
            :type="showConfirmPassword ? 'text' : 'password'"
            name="confirmPassword"
            placeholder="再次输入新密码"
            :rules="confirmPasswordRules"
          >
            <template #left-icon>
              <van-icon name="closed-eye" />
            </template>
            <template #button>
              <cp-icon
                class="eye-icon"
                :name="showConfirmPassword ? 'login-eye-on' : 'login-eye-off'"
                @click.stop="showConfirmPassword = !showConfirmPassword"
              />
            </template>
          </van-field>
        </van-cell-group>

        <div v-if="mode !== 'forgot'" class="action-bar">
          <van-checkbox v-model="agree" shape="square">
            <template v-if="mode === 'register'">
              我已同意 <span class="link">用户协议</span> 及 <span class="link">隐私条款</span>
            </template>
            <template v-else> 记住登录状态 </template>
          </van-checkbox>
          <span v-if="mode === 'login'" class="link" @click="switchMode('forgot')">忘记密码?</span>
        </div>

        <div v-if="mode === 'login'" class="port-switch-wrap">
          <van-button class="port-switch-btn" round plain type="primary" block @click="toggleLoginPort">
            {{ portSwitchText }}
          </van-button>
        </div>

        <div class="submit-btn">
          <van-button round block type="primary" native-type="submit">
            {{ submitText }}
          </van-button>
        </div>
      </van-form>
    </div>
  </div>
</template>

<script setup lang="ts">
import { computed, onUnmounted, reactive, ref } from 'vue'
import { useRouter } from 'vue-router'
import { showToast } from 'vant'
import { useUserStore } from '@/stores'
import { getcode, getresetcode, register, resetpassword, getsalt, login } from '@/api/user'
import { dataEnctypy, loginEnctypy } from '@/utils/hash'

type AuthMode = 'login' | 'register' | 'forgot'
type LoginPort = 'user' | 'doctor'

const router = useRouter()
const userStore = useUserStore()

const mode = ref<AuthMode>('login')
const loginPort = ref<LoginPort>('user')
const agree = ref(false)

const showPassword = ref(false)
const showNewPassword = ref(false)
const showConfirmPassword = ref(false)

const time = ref(0)
let timer: number | undefined

const form = reactive({
  account: '',
  password: '',
  email: '',
  code: '',
  newPassword: '',
  confirmPassword: '',
})

const navTitle = computed(() => {
  if (mode.value === 'register') return '注册'
  if (mode.value === 'forgot') return '找回密码'
  return '登录'
})

const navRightText = computed(() => {
  if (mode.value === 'login') return '注册'
  return '登录'
})

const headTitle = computed(() => {
  if (mode.value === 'register') return '欢迎注册！'
  if (mode.value === 'forgot') return '忘记密码'
  return '欢迎回来！'
})

const headDesc = computed(() => {
  if (mode.value === 'register') return '请输入您的账户信息进行注册'
  if (mode.value === 'forgot') return '请按顺序输入账号、邮箱、验证码并重置密码'
  return loginPort.value === 'doctor'
    ? '请输入医生端账户信息继续使用服务'
    : '请输入您的账户信息继续使用服务'
})

const submitText = computed(() => {
  if (mode.value === 'register') return '注册'
  if (mode.value === 'forgot') return '重置密码'
  return '登录'
})

const portSwitchText = computed(() => {
  return loginPort.value === 'doctor' ? '用户端登录' : '医生端登录'
})

const passwordRule = [{ required: true, message: '请输入新密码' }]

const confirmPasswordRules = [
  { required: true, message: '请再次输入新密码' },
  {
    validator: (value: string) => value === form.newPassword,
    message: '两次输入的新密码不一致',
  },
]

const clearCountdown = () => {
  if (timer) {
    clearInterval(timer)
    timer = undefined
  }
  time.value = 0
}

const startCountdown = () => {
  clearCountdown()
  time.value = 60
  timer = window.setInterval(() => {
    if (time.value <= 1) {
      clearCountdown()
      return
    }
    time.value -= 1
  }, 1000)
}

const resetForm = () => {
  form.account = ''
  form.password = ''
  form.email = ''
  form.code = ''
  form.newPassword = ''
  form.confirmPassword = ''
  showPassword.value = false
  showNewPassword.value = false
  showConfirmPassword.value = false
  agree.value = false
  clearCountdown()
}

const switchMode = (nextMode: AuthMode) => {
  mode.value = nextMode
  resetForm()
}

const handleNavRight = () => {
  if (mode.value === 'login') {
    switchMode('register')
    return
  }
  switchMode('login')
}

const toggleLoginPort = () => {
  loginPort.value = loginPort.value === 'doctor' ? 'user' : 'doctor'
}

const sendCode = async () => {
  if (time.value > 0) return

  if (!form.email) {
    showToast('请先输入邮箱')
    return
  }

  if (mode.value === 'register') {
    await getcode(form.email)
    startCountdown()
    showToast('验证码已发送')
    return
  }

  if (!form.account) {
    showToast('请先输入账号')
    return
  }

  await getresetcode(form.account, form.email)
  startCountdown()
  showToast('验证码已发送')
}

const submitLogin = async () => {
  const saltResponse = await getsalt(form.account)
  const salt = saltResponse.data.salt
  const password = loginEnctypy(form.password, salt)

  const loginResponse = await login(form.account, password, loginPort.value)
  const userData = loginResponse.data
  const role = String(userData.role)

  // 这里的校验逻辑需要调整：
  // 1. 如果是医生端登录 (loginPort === 'doctor')，必须是医生角色 (role === '1')
  if (loginPort.value === 'doctor' && role !== '1') {
    showToast('当前账号不是医生端账号')
    return
  }

  // 2. 如果是用户端登录 (loginPort === 'user')，不论是医生 (1) 还是普通用户 (0)，都允许登录
  // 所以这里不再强制 role 必须为 '0'

  userData.loginType = loginPort.value
  userStore.setUser(userData)

  // 根据当前登录的端跳转路由
  if (loginPort.value === 'doctor') {
    await router.push('/doctor')
  } else {
    await router.push('/')
  }

  showToast('登录成功')
}

const submitRegister = async () => {
  if (!agree.value) {
    showToast('请先同意协议')
    return
  }

  const { password, salt } = dataEnctypy(form.password)
  const res: any = await register(form.account, password, form.email, form.code, salt)
  showToast(res.message)
  switchMode('login')
}

const submitForgot = async () => {
  if (form.newPassword !== form.confirmPassword) {
    showToast('两次输入的新密码不一致')
    return
  }

  const { password, salt } = dataEnctypy(form.newPassword)
  const res: any = await resetpassword(form.account, password, form.email, form.code, salt)
  showToast(res.message)
  switchMode('login')
}

const onSubmit = async () => {
  try {
    if (mode.value === 'register') {
      await submitRegister()
      return
    }

    if (mode.value === 'forgot') {
      await submitForgot()
      return
    }

    await submitLogin()
  } catch (error) {
    console.log(error)
  }
}

onUnmounted(() => {
  clearCountdown()
})
</script>

<style scoped lang="less">
.login-page {
  padding-top: 46px;
  min-height: 100vh;
  background-color: #fff;

  .login-head {
    padding: 30px 20px;
    margin-top: 20px;

    h3 {
      font-size: 24px;
      font-weight: 700;
      color: #2b2b2b;
      margin-bottom: 10px;
    }

    p {
      font-size: 14px;
      color: #9a9a9a;
      line-height: 1.6;
    }
  }

  .login-form {
    padding: 0 15px;

    :deep(.van-cell-group--inset) {
      margin: 0;
    }

    :deep(.van-cell) {
      padding: 0;
      background: transparent;
    }

    :deep(.van-field) {
      background-color: #fff;
      border: 1px solid #ececec;
      border-radius: 14px;
      margin-bottom: 12px;
      padding: 12px 15px;
      min-height: 56px;

      .van-field__left-icon {
        margin-right: 10px;
        color: #5bbfa3;
        font-size: 18px;
        display: flex;
        align-items: center;
      }

      .van-field__control::placeholder {
        color: #c2c7cf;
      }
    }

    .eye-icon {
      color: #a7adb5;
    }

    .code-btn {
      color: #5bbfa3;
      font-size: 14px;
      background: #eef9f6;
      padding: 6px 10px;
      border-radius: 8px;
      cursor: pointer;

      &.disabled {
        color: #9bb5ad;
        cursor: not-allowed;
      }
    }

    .action-bar {
      display: flex;
      justify-content: space-between;
      align-items: center;
      margin: 10px 4px 18px;
      font-size: 14px;
      color: #333;

      .link {
        color: #5bbfa3;
      }
    }

    .port-switch-wrap {
      margin-bottom: 14px;
    }

    .port-switch-btn {
      height: 40px;
      border-color: #5bbfa3;
      color: #5bbfa3;
      font-size: 14px;
    }

    .submit-btn {
      margin-top: 8px;

      .van-button--primary {
        height: 52px;
        font-size: 16px;
        border: none;
        background-color: #5bbfa3;
      }
    }
  }

  :deep(.van-checkbox__icon .van-icon) {
    border-color: #c8c8c8;
  }

  :deep(.van-checkbox__label .link) {
    color: #5bbfa3;
  }
}
</style>
