<template>
  <div class="doctor-detail-page">
    <cp-nav-bar title="医生详情" />

    <!-- 医生基本信息 -->
    <div class="doctor-info-card">
      <div class="info-main">
        <van-image round width="70" height="70" :src="doctorInfo.avatar" class="avatar" />
        <div class="detail">
          <div class="name-row">
            <span class="name">{{ doctorInfo.username }}</span>
            <span class="title">{{ doctorInfo.title }}</span>
          </div>
          <div class="hospital">{{ doctorInfo.hospital_name }}</div>
          <div class="tags">
            <van-tag plain type="primary" size="medium">三甲医院</van-tag>
            <van-tag plain type="primary" size="medium">核心团队</van-tag>
          </div>
        </div>
      </div>
      <div class="description" v-if="doctorInfo.motto">签名：{{ doctorInfo.motto }}</div>
      <div class="stats-row">
        <div class="stat-item">
          <div class="num">{{ doctorInfo.fens || 0 }}</div>
          <div class="label">粉丝数</div>
        </div>
        <div class="stat-item">
          <div class="num">100%</div>
          <div class="label">接诊率</div>
        </div>
        <div class="stat-item">
          <div class="num">5.0</div>
          <div class="label">好评度</div>
        </div>
      </div>
    </div>

    <!-- 医生文章列表 -->
    <div class="articles-section">
      <div class="section-title">发表的文章</div>

      <div v-if="doctorInfo.articles && doctorInfo.articles.length > 0" class="article-list">
        <div
          v-for="article in doctorInfo.articles"
          :key="article.id"
          class="article-item"
          @click="$router.push(`/article/detail?id=${article.id}`)"
        >
          <div class="article-title">{{ article.title }}</div>
          <div class="article-content">{{ article.content }}</div>
          <div class="article-meta">
            <span class="time">{{ formatDate(article.created_at) }}</span>
            <span class="views">{{ article.view_count }} 浏览</span>
          </div>
        </div>
      </div>

      <div v-else class="empty-state">
        <van-empty description="暂无发表文章" />
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { useRoute } from 'vue-router'
import { getDoctorDetail } from '@/api/doctor'
import { showToast } from 'vant'

const route = useRoute()
const doctorInfo = ref<any>({})

const fetchDoctorDetail = async () => {
  const id = route.params.id as string
  try {
    const res: any = await getDoctorDetail(id)
    if (res.code === 200) {
      doctorInfo.value = res.data
    } else {
      showToast(res.message)
    }
  } catch (err) {
    console.error(err)
    showToast('获取医生信息失败')
  }
}

const formatDate = (dateStr: string) => {
  if (!dateStr) return ''
  const date = new Date(dateStr)
  return `${date.getFullYear()}-${(date.getMonth() + 1).toString().padStart(2, '0')}-${date.getDate().toString().padStart(2, '0')}`
}

onMounted(() => {
  fetchDoctorDetail()
})
</script>

<style scoped lang="less">
.doctor-detail-page {
  background-color: #f6f7f9;
  min-height: 100vh;
  padding-bottom: 20px;
}

.doctor-info-card {
  background-color: #fff;
  padding: 24px 16px;
  margin-bottom: 12px;

  .info-main {
    display: flex;
    gap: 16px;
    align-items: flex-start;
    margin-bottom: 16px;

    .avatar {
      border: 2px solid #f0f0f0;
    }

    .detail {
      flex: 1;
      .name-row {
        margin-bottom: 8px;
        .name {
          font-size: 18px;
          font-weight: 600;
          color: #121826;
          margin-right: 8px;
        }
        .title {
          font-size: 13px;
          color: #16c2a3;
          background: rgba(22, 194, 163, 0.1);
          padding: 2px 6px;
          border-radius: 4px;
        }
      }
      .hospital {
        font-size: 14px;
        color: #666;
        margin-bottom: 8px;
      }
      .tags {
        display: flex;
        gap: 8px;
      }
    }
  }

  .description {
    font-size: 13px;
    color: #999;
    background-color: #f8f8f8;
    padding: 10px;
    border-radius: 8px;
    margin-bottom: 20px;
    line-height: 1.5;
  }

  .stats-row {
    display: flex;
    justify-content: space-around;
    border-top: 1px solid #f2f2f2;
    padding-top: 16px;

    .stat-item {
      text-align: center;
      .num {
        font-size: 16px;
        font-weight: 600;
        color: #121826;
        margin-bottom: 4px;
      }
      .label {
        font-size: 12px;
        color: #999;
      }
    }
  }
}

.articles-section {
  background-color: #fff;
  padding: 16px;

  .section-title {
    font-size: 16px;
    font-weight: 600;
    color: #121826;
    margin-bottom: 16px;
    padding-left: 10px;
    border-left: 4px solid #16c2a3;
  }

  .article-item {
    padding: 16px 0;
    border-bottom: 1px solid #f2f2f2;

    &:last-child {
      border-bottom: none;
    }

    .article-title {
      font-size: 15px;
      font-weight: 500;
      color: #333;
      margin-bottom: 8px;
      display: -webkit-box;
      -webkit-line-clamp: 2;
      line-clamp: 2;
      -webkit-box-orient: vertical;
      overflow: hidden;
    }

    .article-content {
      font-size: 14px;
      color: #777;
      line-height: 1.6;
      margin-bottom: 10px;
      display: -webkit-box;
      -webkit-line-clamp: 2;
      line-clamp: 2;
      -webkit-box-orient: vertical;
      overflow: hidden;
    }

    .article-meta {
      display: flex;
      justify-content: space-between;
      font-size: 12px;
      color: #ccc;
    }
  }
}

.empty-state {
  padding: 40px 0;
}
</style>
