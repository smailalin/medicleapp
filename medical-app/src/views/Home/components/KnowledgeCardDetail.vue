<template>
  <div class="knowledge-detail">
    <cp-nav-bar :htitle="queryData.title || '知识详情'" />
    <div class="content">
      <h1>{{ queryData.title }}</h1>
      <div class="doctor-info">
        <van-image
          round
          class="avatar"
          :src="resolveUploadUrl(queryData.avatar)"
        ></van-image>
        <div class="info">
          <p class="name">{{ queryData.doctor }}</p>
          <p class="dep">{{ queryData.doctor_title }}</p>
        </div>
      </div>
      <div class="detail-content">
        <p v-html="queryData.content"></p>
      </div>
      <div class="tags">
        <van-tag type="primary">{{ queryData.keyword }}</van-tag>
      </div>
      <div class="imgs" v-if="imageUrls.length" :class="{ large: imageUrls.length === 1 }">
        <van-image
          v-for="(url, index) in imageUrls"
          :key="index"
          fit="cover"
          :src="resolveUploadUrl(url)"
        />
      </div>
      <div class="stats">
        <span>{{ queryData.like_count || 0 }} 收藏</span>
        <span>{{ queryData.comment_count || 0 }} 评论</span>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { useRoute } from 'vue-router'
import { computed } from 'vue'
import cpNavBar from '@/components/cp-nav-bar.vue'
import { resolveUploadUrl } from '@/utils/asset'

interface QueryData {
  id?: string
  title?: string
  content?: string
  doctor?: string
  doctor_title?: string
  avatar?: string
  keyword?: string
  like_count?: string
  comment_count?: string
  image_urls?: string
}

const route = useRoute()
const queryData = route.query as QueryData

const imageUrls = computed(() => {
  try {
    return JSON.parse(queryData.image_urls || '[]')
  } catch (e) {
    return []
  }
})

console.log('接收到的数据:', queryData)
</script>

<style scoped lang="less">
.knowledge-detail {
  padding: 15px;

  .content {
    h1 {
      font-size: 20px;
      font-weight: bold;
      margin-bottom: 20px;
      color: #121826;
    }

    .doctor-info {
      display: flex;
      align-items: center;
      margin-bottom: 20px;

      .avatar {
        width: 40px;
        height: 40px;
        margin-right: 10px;
      }

      .info {
        .name {
          font-weight: bold;
          color: #121826;
          margin: 0;
        }

        .dep {
          font-size: 12px;
          color: #848484;
          margin: 0;
        }
      }
    }

    .detail-content {
      margin-bottom: 20px;
      line-height: 1.6;
      color: #3c3e42;
    }

    .tags {
      margin-bottom: 20px;
    }

    .stats {
      span {
        margin-right: 15px;
        color: #979797;
        font-size: 12px;
      }
    }
  }
}
</style>
