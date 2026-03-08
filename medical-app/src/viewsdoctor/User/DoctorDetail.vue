<template>
  <div class="doctor-detail-page">
    <cp-nav-bar title="个人信息" />
    <div class="avatar-cell">
      <van-uploader :after-read="onAfterRead" :max-count="1">
        <van-image round width="80" height="80" :src="userInfo.avatar" />
        <div class="tips">点击更换头像</div>
      </van-uploader>
    </div>
    <van-cell-group inset>
      <van-field v-model="username" label="医生名称" placeholder="请输入您的名称" />
    </van-cell-group>
    <div class="submit-btn" @click="onSave">保存修改</div>
  </div>
</template>

<script setup lang="ts">
import { ref } from 'vue'
import { useUserStore } from '@/stores'
import { showToast, showLoadingToast, closeToast } from 'vant'
import { upavatar, updateUserInfo, getuserinfo } from '@/api/user'
import { useRouter } from 'vue-router'

const userStore = useUserStore()
const userInfo = ref<any>(userStore.userInfo || {})
const username = ref(userInfo.value.username || '')
const router = useRouter()

const onAfterRead = async (file: any) => {
  showLoadingToast({ message: '上传中...', forbidClick: true })
  try {
    const res = await upavatar(file.file)
    if (res.code === 200) {
      showToast('上传成功')
      // 重新获取信息以更新 store
      const infoRes = await getuserinfo()
      if (infoRes.code === 200) {
        userStore.setUser(infoRes.data)
        userInfo.value = infoRes.data
      }
    } else {
      showToast(res.message || '上传失败')
    }
  } catch (_error) {
    showToast('上传失败')
  } finally {
    closeToast()
  }
}

const onSave = async () => {
  if (!username.value.trim()) return showToast('名称不能为空')
  showLoadingToast({ message: '保存中...', forbidClick: true })
  try {
    const res = await updateUserInfo(username.value)
    if (res.code === 200) {
      showToast('修改成功')
      const infoRes = await getuserinfo()
      if (infoRes.code === 200) {
        userStore.setUser(infoRes.data)
      }
      setTimeout(() => {
        router.back()
      }, 500)
    } else {
      showToast(res.message || '修改失败')
    }
  } catch (_error) {
    showToast('修改失败')
  } finally {
    closeToast()
  }
}
</script>

<style scoped lang="less">
.doctor-detail-page {
  background-color: #f6f7f9;
  min-height: 100vh;
  .avatar-cell {
    padding: 30px 0;
    display: flex;
    flex-direction: column;
    align-items: center;
    background-color: #fff;
    margin-bottom: 10px;
    .tips {
      margin-top: 10px;
      font-size: 14px;
      color: #999;
    }
  }
  .submit-btn {
    margin: 40px 15px;
    height: 44px;
    background-color: #16c2a3;
    color: #fff;
    display: flex;
    justify-content: center;
    align-items: center;
    border-radius: 8px;
    font-size: 16px;
    font-weight: 500;
    &:active {
      opacity: 0.8;
    }
  }
}
</style>
