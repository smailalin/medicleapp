<template>
  <div class="doctor-my-page">
    <div class="user-header">
      <div class="user-info">
        <div class="user-avatar">
          <img :src="userinfo.avatar || '/images/user.jpg'" alt="" />
          <div class="user-name">
            <div class="user-name-text">{{ userinfo.username }}医生</div>
            <div class="user-signature">
              <cp-svg name="user-edit" class="responsive-icon" />
            </div>
          </div>
          <div class="edit" @click="editUserInfo()">编辑信息></div>
        </div>
        <div class="user-section">
          <van-row>
            <van-col span="8" @click="$router.push('/user/like')">
              <div class="num">{{ userinfo.like_count || 0 }}</div>
              <div class="label">喜欢</div>
            </van-col>
            <van-col span="8" @click="$router.push('/user/follow')">
              <div class="num">{{ userinfo.follow_count || 0 }}</div>
              <div class="label">关注</div>
            </van-col>
            <van-col span="8">
              <div class="num">{{ userinfo.fans_count || 0 }}</div>
              <div class="label">积分</div>
            </van-col>
          </van-row>
        </div>
      </div>
    </div>

    <div class="user-page-group">
      <h3>快捷工具</h3>
      <van-cell title="发布文章" to="/doctor/publishArticle" is-link :border="false">
        <template #icon>
          <cp-svg name="user-tool-01" />
        </template>
      </van-cell>
    </div>

    <div class="logout" @click="logout">退出登录</div>
  </div>
</template>

<script setup lang="ts">
import { computed } from 'vue'
import { useUserStore } from '@/stores'
import type { User } from '@/types/user'
import { showConfirmDialog } from 'vant'
import { useRouter } from 'vue-router'

const userStore = useUserStore()
const userinfo = computed<User>(() => (userStore.userInfo || {}) as User)
const router = useRouter()

function logout() {
  showConfirmDialog({
    title: '温馨提示',
    message: '您确定要退出登录吗？',
  })
    .then(() => {
      userStore.delUser()
      router.push('/login')
    })
    .catch(() => {})
}

function editUserInfo() {
  router.push('/doctor/userDetail')
}
</script>

<style scoped lang="less">
.doctor-my-page {
  background-color: #f6f7f9;
  min-height: 100vh;
  padding-bottom: 70px;
}

.user-header {
  height: 220px;
  overflow: hidden;
  background: linear-gradient(180deg, #2cb5a575 0%, #2cb5a500 100%);
  .user-info {
    height: 120px;
    margin-top: 76px;
    .user-avatar {
      display: flex;
      align-items: center;
      justify-content: space-between;
      padding: 0 12.5px;
      gap: 12px;
      .edit {
        position: static;
        margin-left: auto;
        color: #666;
        font-size: 12px;
        line-height: 1.5;
        cursor: pointer;
      }
    }
    .user-avatar img {
      width: 69px;
      height: 69px;
      border-radius: 50%;
      border: 2px solid #ffffff;
      box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
    }
    .user-name {
      margin-left: 10px;
      .user-name-text {
        color: #000000;
        font-weight: 600;
        font-size: 18px;
        line-height: normal;
        letter-spacing: -0.15px;
        text-align: left;
      }
      .user-signature {
        margin-top: 5px;
        .responsive-icon {
          width: 16px;
          height: 16px;
        }
      }
    }
  }
  .user-section {
    margin-top: 16px;
    height: 41px;
    text-align: center;

    .num {
      font-size: 20px;
      color: #000000;
      font-weight: 700;
    }
    .label {
      font-size: 12px;
      color: #979797;
    }
  }
}

.user-page-group {
  width: 345px;
  background-color: #ffffff;
  margin: 20px auto;
  border-radius: 12px;
  overflow: hidden;
  padding-bottom: 10px;
  h3 {
    font-size: 16px;
    padding: 15px;
    font-weight: 700;
  }
  .van-cell {
    align-items: center;
    padding: 12px 16px;
    :deep(.van-cell__title) {
      margin-left: 10px;
      font-size: 14px;
    }
  }
}

.logout {
  margin: 30px 15px;
  height: 44px;
  line-height: 44px;
  text-align: center;
  font-size: 16px;
  color: #eb5757;
  background-color: #fff;
  border-radius: 12px;
  font-weight: 500;
}
</style>
