<template>
  <div class="login-page">
    <cp-nav-bar
      :htitle="isRegister ? '注册' : '登录'"
      :right="isRegister ? '登录' : '注册'"
      @click-right="isRegister = !isRegister"
    ></cp-nav-bar>

    <div class="login-head">
      <h3>{{ isRegister ? '欢迎注册！' : '欢迎回来！' }}</h3>
      <p>{{ isRegister ? '请输入您的账户信息进行注册' : '请输入您的账户信息继续使用服务' }}</p>
    </div>

    <div class="login-form">
      <van-form ref="formRef" @submit="onSubmit">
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
                @click="showPassword = !showPassword"
                :name="showPassword ? 'login-eye-on' : 'login-eye-off'"
              />
            </template>
          </van-field>

          <template v-if="isRegister">
            <van-field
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
              v-model="form.code"
              name="code"
              placeholder="验证码"
              :rules="[{ required: true, message: '请输入验证码' }]"
            >
              <template #left-icon>
                <van-icon name="comment-o" />
              </template>
              <template #button>
                <span class="code-btn" @click="sendCode">
                  {{ time > 0 ? `${time}s后重试` : '获取验证码' }}
                </span>
              </template>
            </van-field>
          </template>
        </van-cell-group>

        <div class="action-bar">
          <van-checkbox v-model="agree" shape="square">
            <template v-if="isRegister">
              我已同意 <span class="link">用户协议</span> 及 <span class="link">隐私条款</span>
            </template>
            <template v-else> 记住登录状态 </template>
          </van-checkbox>
          <span v-if="!isRegister" class="link">忘记密码?</span>
        </div>

        <div class="submit-btn">
          <van-button round block type="primary" native-type="submit">
            {{ isRegister ? '注册' : '登录' }}
          </van-button>
        </div>
      </van-form>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive } from 'vue'
import { useRouter } from 'vue-router'
import { showToast } from 'vant'
import { useUserStore } from '@/stores'
import { getcode, register, getsalt, login } from '@/api/user' // 引入获取验证码接口,注册接口,随机盐
import { dataEnctypy, loginEnctypy } from '@/utils/hash' // 引入加密函数

const router = useRouter()
const userStore = useUserStore()

const isRegister = ref(false)
const showPassword = ref(false)
const agree = ref(false)
const time = ref(0)
let timer: number

const form = reactive({
  account: '',
  password: '',
  email: '',
  code: '',
})

const sendCode = async () => {
  if (time.value > 0) return
  if (!form.email) return showToast('请先输入邮箱')

  const res = await getcode(form.email)
  console.log(res)
  // 模拟发送验证码
  time.value = 60
  timer = window.setInterval(() => {
    time.value--
    if (time.value <= 0) clearInterval(timer)
  }, 1000)
  showToast('验证码已发送')
}

const onSubmit = async () => {
  console.log('11')
  if (isRegister.value && !agree.value) {
    return showToast('请先同意协议')
  }

  try {
    if (isRegister.value) {
      // 先对密码进行加密
      const { password, salt } = dataEnctypy(form.password)
      // 调用注册接口
      const res = await register(form.account, password, form.email, form.code, salt)
      console.log(res)
      showToast(res.message)
      isRegister.value = false
    } else {
      // 1.先获取随机盐
      const saltRsponse = await getsalt(form.account)
      const salt = saltRsponse.data.salt

      // 2.拼接返回的随机盐进行加密
      const password = loginEnctypy(form.password, salt)

      // 3.调用登录接口
      const loginResponse = await login(form.account, password)
      console.log(loginResponse)
      userStore.setUser(loginResponse.data)
      const role = loginResponse.data.role
      if (role === '1') {
        // 医生端：进入医生首页（/doctor 会再重定向到 /doctor/waitingList）
        router.push('/doctor')
      } else {
        // 普通用户：进入用户首页
        router.push('/')
      }
      showToast('登录成功')
    }
  } catch (error) {
    // 错误处理交由拦截器或在此处理
    console.log(error)
  }
}
</script>

<style scoped lang="less">
.login-page {
  padding-top: 46px;
  min-height: 100vh;
  background-color: #fff;

  .login-head {
    padding: 30px 20px;
    h3 {
      font-size: 24px;
      font-weight: bold;
      color: #333;
      margin-bottom: 10px;
    }
    p {
      font-size: 14px;
      color: #999;
    }
  }

  .login-form {
    padding: 0 15px;

    :deep(.van-cell-group--inset) {
      margin: 0;
    }

    :deep(.van-field) {
      background-color: #fff;
      border: 1px solid #eee;
      border-radius: 8px;
      margin-bottom: 15px;
      padding: 10px 15px;

      .van-field__left-icon {
        margin-right: 10px;
        color: #5bbfa3;
        font-size: 18px;
        display: flex;
        align-items: center;
      }
    }

    .code-btn {
      color: #5bbfa3;
      font-size: 14px;
      background: #eef9f6;
      padding: 4px 10px;
      border-radius: 4px;
      cursor: pointer;
    }

    .action-bar {
      display: flex;
      justify-content: space-between;
      align-items: center;
      margin: 10px 5px 30px;
      font-size: 14px;
      color: #666;

      .link {
        color: #5bbfa3;
      }
    }

    .submit-btn {
      margin-top: 20px;
      .van-button--primary {
        background-color: #5bbfa3;
        border-color: #5bbfa3;
        font-size: 16px;
        height: 44px;
      }
    }
  }
}
</style>
