<template>
  <div class="user-header">
    <div class="user-info">
      <div class="user-avatar" @click="editUserInfo()">
        <img :src="userinfo.avatar || '/images/user.jpg'" alt="" />
        <div class="user-name">
          <div class="user-name-text">{{ userinfo.account || '用户' }}</div>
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
            <div class="label">收藏</div>
          </van-col>
        </van-row>
      </div>
    </div>
  </div>

  <div class="user-page-order">
    <div class="head">
      <h3>药品订单</h3>
      <div class="order-link-wrapper">
        <router-link to="/order">
          <span>全部订单 <van-icon name="arrow" /></span>
        </router-link>
      </div>
    </div>
    <van-row gutter="24">
      <van-col span="6">
        <cp-svg name="user-paid" width="27px" height="27px"></cp-svg>
        <div>待付款</div>
      </van-col>
      <van-col span="6">
        <cp-svg name="user-shipped" width="27px" height="27px"></cp-svg>
        <div>代发货</div>
      </van-col>
      <van-col span="6">
        <cp-svg name="user-received" width="27px" height="27px"></cp-svg>
        <div>待收货</div>
      </van-col>
      <van-col span="6">
        <cp-svg name="user-finished" width="27px" height="27px"></cp-svg>
        <div>已完成</div>
      </van-col>
    </van-row>
  </div>
  <div class="user-page-group">
    <h3>快捷工具</h3>
    <van-cell
      v-for="(item, i) in tools"
      :key="item.label"
      :title="item.label"
      :to="item.path"
      is-link
      :border="false"
    >
      <template #icon><cp-svg :name="`user-tool-0${i + 1}`" /></template>
    </van-cell>
  </div>
  <div href="javascript:;" class="logout" @click="logout">退出登录</div>

  <!-- 退出登录 -->
</template>

<script setup lang="ts">
import { computed } from 'vue'
import { useUserStore } from '@/stores'
import type { User } from '@/types/user'
import { showConfirmDialog } from 'vant'
import router from '@/router'

// 定义组件名称,用于 keep-alive 的 include 匹配
defineOptions({
  name: 'UserPage',
})

const userStore = useUserStore()
const userinfo = computed<User>(() => (userStore.userInfo || {}) as User)

// 初始化快捷工具
const tools = [
  { label: '我的问诊', path: '/user/consult' },
  { label: '我的处方', path: '/' },
  { label: '家庭档案', path: '/user/patient' },
  { label: '地址管理', path: '/user/address' },
  { label: '官方客服', path: '/user/customer-service' },
  { label: '设置', path: '/' },
]

function logout() {
  showConfirmDialog({
    title: '是否退出登入',
  })
    .then(() => {
      // on confirm
      userStore.delUser()
      router.push('/login')
    })
    .catch(() => {
      // on cancel
    })
}

function editUserInfo() {
  console.log('11')
  router.push('/user/detail')
}
</script>

<style scoped lang="less">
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
        font-family: PingFang SC;
        font-weight: 600;
        font-size: 18px;
        line-height: normal;
        letter-spacing: -0.15px;
        text-align: left;
      }
      .user-signature {
        .responsive-icon {
          width: 16px;
          height: 16%;
        }
      }
    }
  }
  .user-section {
    margin-top: 16px;
    height: 41px;
    text-align: center;

    .num {
      font-size: 24px;
      color: #000000;
      font-weight: 700;
    }
    .label {
      font-size: 12px;
      color: #979797;
    }
  }
}
.inquiry {
  background-color: #ffffff;
  width: 345px;
  margin: 0 auto;
  padding: 15px;
  height: 134px;
  border-radius: 20px;
  .isinquiry {
    color: #000000;
    font-size: 16px;
    font-weight: 700;
  }
  .doctor-info {
    margin-top: 20px;
    display: flex;
    width: 320px;
    height: 45px;
    .avatar {
      width: 45px;
      height: 45px;
      border-radius: 50%;
    }
    .info {
      margin-left: 10px;

      width: 170px;
      height: 45px;

      .info-header {
        display: flex;
        height: 24px;
        align-items: center;
        .name {
          font-size: 18px;
          font-weight: 700;
        }
        .professional {
          margin-left: 7.5px;
          font-size: 12px;
          color: #6f6f6f;
        }
      }
      .info-body {
        display: flex;
        height: 21px;
        line-height: 21px;
        .title {
          .hospital-level {
            display: inline-block;
            padding: 2px 6px;
            border-radius: 4px;
            background-color: #5b70f8;
            color: white;
            font-size: 12px;
            margin-right: 8px;
            margin-top: -2px; /* 调整这个值可以让图标往上移动 */
          }
        }
        .hospital {
          margin-left: 7.5px;
          font-size: 12px;
          color: #3c3e42;
          line-height: bottom;
        }
      }
    }
    .consult {
      width: 76px;
      height: 29px;
      line-height: 29px;
      background-color: #eaf8f6;
      color: #2cb5a5;
      text-align: center;
      font-size: 12px;
      border-radius: 25px;
    }
  }
}
.user-page-order {
  width: 345px;
  height: 124px;
  background-color: #ffffff;
  margin: 20px auto;
  padding: 15px;
  border-radius: 20px;

  .head {
    display: flex;
    justify-content: space-between;
    h3 {
      font-size: 16px;
    }
    .order-link-wrapper {
      font-size: 13px;
      color: #c3c3c5;
      a {
        color: #c3c3c5;
      }
    }
  }
  .van-row {
    margin-top: 20px;
    text-align: center;
    div {
      font-size: 12px;
    }
  }
}
.user-page-group {
  width: 345px;
  background-color: #ffffff;
  margin: 20px auto;
  border-radius: 20px;
  h3 {
    font-size: 16px;
    padding: 15px;
  }
  .van-cell {
    align-items: center;
  }
}
.logout {
  margin-top: 20px;
  margin-bottom: 70px;
  text-align: center;
  font-size: 18px;
  color: red;
}
</style>
