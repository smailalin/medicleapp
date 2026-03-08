<template>
  <cp-nav-bar htitle="编辑信息"></cp-nav-bar>

  <div class="item">
    <van-cell v-for="(item, index) in cellList" :key="index">
      <template #title>
        <span class="custom-title">{{ item.title }}</span>
      </template>
      <template #right-icon>
        <div class="icon-container">
          <!-- 如果是头像类型，显示图片 -->
          <van-image
            v-if="item.type === 'avatar'"
            round
            width="30px"
            height="30px"
            :src="item.value"
            @click="show = true"
          />
          <!-- 如果不是头像类型，显示文本 -->
          <span v-else @click="select(item.title)">{{ item.value }}</span>

          <!-- 箭头图标始终显示 -->
          <van-icon name="arrow" class="icon" />
        </div>
      </template>
    </van-cell>
    <!-- 美化后的头像对话框 -->
    <van-dialog
      v-model:show="show"
      class="custom-dialog"
      show-cancel-button
      :show-confirm-button="false"
      :close-on-click-overlay="true"
    >
      <div class="avatar-container">
        <van-image round width="10rem" height="10rem" :src="cellList[0].value" />
        <van-uploader :after-read="afterRead">
          <van-button class="v-btn" round type="default" size="normal" :max-count="1"
            >更换头像</van-button
          >
        </van-uploader>
      </div>
    </van-dialog>
  </div>
</template>

<script setup lang="ts">
import { computed, ref, toRaw } from 'vue'
import { useUserStore } from '@/stores'
import { upavatar } from '@/api/user'
import router from '@/router'
const userStore = useUserStore()
const userinfo = computed(() => userStore.userInfo)
const show = ref(false)
const cellList = ref([
  {
    title: '头像',
    value: `${userinfo.value.avatar || '/images/user.jpg'}`,
    type: 'avatar',
  },
  {
    title: '名字',
    value: `${userinfo.value.account}`,
  },
  {
    title: '手机号码',
    value: `${userinfo.value.mobile || '未填写'}`,
  },
  {
    title: '修改密码',
    value: '',
  },
  {
    title: '微信',
    value: '去绑定',
  },
])
// const fileList = ref([])
const afterRead = async (file: any) => {
  console.log(toRaw(file))

  const res = await upavatar(file.file)
  console.log(res)
  cellList.value[0].value = res.data.avatar
  userStore.getUserInfo()
}

function select(title: any) {
  router.push(`/user/changedetail?title=${title}`)
}
</script>

<style scoped lang="less">
.item {
  height: 56px;
  .icon-container {
    display: flex;
    align-items: center;
    gap: 5px; /* 图片和图标之间的间距 */
  }
  .icon {
    width: 20px;
    height: 20px;
  }
}
.custom-dialog {
  .avatar-container {
    display: flex;
    flex-direction: column;
    // justify-content: center;
    align-items: center;
    .v-btn {
      margin-top: 20px;
      background-color: transparent !important;
      color: white;
    }
  }
}
.van-dialog__content {
  height: 400px;
}
:deep(.van-dialog) {
  background-color: transparent !important;
  height: 300px !important;
}
:depp(.van-button) {
  background-color: transparent !important;
}
</style>
