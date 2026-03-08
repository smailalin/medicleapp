<template>
  <div class="knowledge-card van-hairline--bottom">
    <div class="head" @click="$router.push(`/doctor/detail/${data.user_id}`)">
      <van-image
        round
        class="avatar"
        :src="`http://127.0.0.1:3000/images/${data.avatar}`"
      ></van-image>
      <div class="info">
        <p class="name">{{ data.doctor }}</p>
        <p class="dep van-ellipsis">{{ data.doctor_title }}</p>
      </div>
      <van-button class="btn" size="small" round> + 关注 </van-button>
    </div>
    <div class="body">
      <h3 class="title van-ellipsis">{{ data.title }}</h3>
      <p class="tag">
        <span>{{ data.keyword }}</span>
      </p>
      <p class="intro van-multi-ellipsis--l2" @click="goknowledgeCardDetail(data)">
        {{ data.content }}
      </p>
      <div class="imgs" :class="{ large: 1 === 1 }">
        <van-image fit="cover" src="https://fastly.jsdelivr.net/npm/@vant/assets/cat.jpeg" />
        <van-image fit="cover" src="https://fastly.jsdelivr.net/npm/@vant/assets/cat.jpeg" />
      </div>
      <p class="logs">
        <span>{{ data.like_count }} 收藏</span>
        <span>{{ data.comment_count }} 评论</span>
      </p>
    </div>
  </div>
</template>
<script setup lang="ts">
import router from '@/router'
defineProps<{ data: any }>()

function goknowledgeCardDetail(data: any) {
  console.log('knowledgeCardDetail', data)
  // 方法1: 使用查询参数传递数据
  router.push({
    path: '/knowledgeCardDetail',
    query: {
      id: data.id,
      title: data.title,
      content: data.content,
      doctor: data.doctor,
      doctor_title: data.doctor_title,
      avatar: data.avatar,
      keyword: data.keyword,
      like_count: data.like_count,
      comment_count: data.comment_count,
    },
  })

  // 方法2: 如果数据量大或者复杂，可以考虑只传递ID，然后在详情页重新获取数据
  // router.push(`/knowledgeCardDetail/${data.id}`)
}
</script>
<style lang="less" scoped>
.knowledge-card {
  padding: 20px 15px 16px;
  .head {
    display: flex;
    align-items: center;
    .avatar {
      width: 38px;
      height: 38px;
      margin-right: 10px;
    }
    .info {
      width: 200px;
      padding-right: 10px;
      .name {
        color: #121826; // 主标题颜色 - 深黑色
      }
      .dep {
        color: #848484; // 副标题颜色 - 灰色
        font-size: 12px;
      }
    }
    .btn {
      padding: 0 12px;
      border-color: #16c2a3; // 主题色 - 青绿色
      color: #16c2a3;
      height: 28px;
      width: 72px;
    }
  }
  .body {
    .title {
      font-size: 16px;
      margin-top: 8px;
      font-weight: normal;
      color: #121826;
      font-weight: 700;
    }
    .tag {
      margin-top: 6px;

      > span {
        color: #16c2a3; // 标签颜色 - 青绿色
        margin-right: 20px;
        font-size: 12px;
      }
    }
    .intro {
      margin-top: 7px;
      line-height: 2;
      color: #3c3e42; // 正文颜色 - 深灰色
    }
    .imgs {
      margin-top: 7px;
      display: flex;
      .van-image {
        width: 106px;
        height: 106px;
        margin-right: 12px;
        border-radius: 12px;
        overflow: hidden;
        &:last-child {
          margin-right: 0;
        }
      }
      &.large {
        .van-image {
          width: 185px;
          height: 125px;
        }
      }
    }
    .logs {
      margin-top: 10px;

      > span {
        color: #979797; // 次要信息颜色 - 浅灰色
        margin-right: 16px;
        font-size: 12px;
      }
    }
  }
}
</style>
