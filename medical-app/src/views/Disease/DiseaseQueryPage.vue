<template>
  <div class="disease-query-page">
    <cp-nav-bar title="疾病查询" />

    <section class="hero-card">
      <div class="hero-card__label">疾病 / 症状 / 前期征兆</div>
      <h2 class="hero-card__title">查疾病前期信号，也看日常预防建议</h2>
      <p class="hero-card__desc">
        输入疾病名称、常见症状或身体不适关键词，快速查看相关文章。
      </p>
    </section>

    <section class="search-panel">
      <van-search
        v-model="keyword"
        shape="round"
        show-action
        placeholder="搜索疾病、症状、前期征兆"
        @search="handleSearch"
      >
        <template #action>
          <span class="search-action" @click="handleSearch">搜索</span>
        </template>
      </van-search>

      <div class="quick-keywords">
        <span class="quick-keywords__label">常搜：</span>
        <button
          v-for="item in quickKeywords"
          :key="item"
          type="button"
          class="quick-keywords__item"
          @click="useQuickKeyword(item)"
        >
          {{ item }}
        </button>
      </div>
    </section>

    <section class="result-header">
      <div>
        <h3 class="result-header__title">
          {{ activeKeyword ? `“${activeKeyword}” 相关文章` : '疾病预防文章' }}
        </h3>
        <p class="result-header__desc">
          {{
            activeKeyword
              ? '模拟查询结果，返回标题、内容和关键词相关的文章。'
              : '默认展示疾病预防分类下的文章。'
          }}
        </p>
      </div>
      <button
        v-if="activeKeyword"
        type="button"
        class="result-header__reset"
        @click="resetSearch"
      >
        查看全部
      </button>
    </section>

    <van-list
      v-model:loading="loading"
      :finished="finished"
      :immediate-check="false"
      :finished-text="articles.length ? '没有更多文章了' : ''"
      @load="onLoad"
    >
      <div v-if="articles.length" class="article-list">
        <article
          v-for="item in articles"
          :key="item.id"
          class="article-card"
          @click="goDetail(item.id)"
        >
          <div class="article-card__main">
            <div class="article-card__top">
              <h4 class="article-card__title">{{ item.title }}</h4>
              <van-tag plain type="primary">{{ getPrimaryKeyword(item.keyword) }}</van-tag>
            </div>

            <p class="article-card__summary">{{ item.content }}</p>

            <div v-if="item.image_urls?.length" class="article-card__thumbs">
              <van-image
                v-for="(img, index) in item.image_urls.slice(0, 3)"
                :key="`${item.id}-${index}`"
                width="98"
                height="74"
                fit="cover"
                radius="10"
                :src="img"
              />
            </div>

            <div class="article-card__meta">
              <span>{{ formatKeywordText(item.keyword) }}</span>
              <span>{{ item.view_count }} 阅读</span>
              <span>{{ item.created_at.slice(0, 10) }}</span>
            </div>
          </div>
        </article>
      </div>

      <van-empty
        v-else-if="!loading"
        :description="activeKeyword ? '没有找到相关文章，请换个关键词试试' : '暂无疾病文章'"
      />
    </van-list>
  </div>
</template>

<script setup lang="ts">
import { computed, onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import { showToast } from 'vant'
import { getarticles, searcharticles } from '@/api/article'
import type { ArticleItem } from '@/types/article'

defineOptions({
  name: 'DiseaseQueryPage',
})

const router = useRouter()
const keyword = ref('')
const activeKeyword = ref('')
const articles = ref<ArticleItem[]>([])
const page = ref(1)
const loading = ref(false)
const finished = ref(false)
const pageSize = 10
const diseaseCategoryId = 1

const quickKeywords = ['流感', '高血压', '糖尿病', '胃炎', '过敏性鼻炎', '颈椎病']

const hasActiveKeyword = computed(() => Boolean(activeKeyword.value.trim()))

const loadArticles = async (reset = false) => {
  if (loading.value) return

  if (reset) {
    page.value = 1
    finished.value = false
    articles.value = []
  }

  if (finished.value) return

  loading.value = true

  try {
    const response = hasActiveKeyword.value
      ? await searcharticles(activeKeyword.value, page.value, pageSize, diseaseCategoryId)
      : await getarticles(page.value, pageSize, diseaseCategoryId)

    const data = response.data || { list: [], total: 0 }
    const list = Array.isArray(data.list) ? data.list : []
    const total = Number(data.total) || 0

    articles.value.push(...list)

    if (!list.length || articles.value.length >= total) {
      finished.value = true
    } else {
      page.value += 1
    }
  } catch (error) {
    console.error('加载疾病文章失败:', error)
    finished.value = true
    showToast('加载失败，请稍后重试')
  } finally {
    loading.value = false
  }
}

const handleSearch = async () => {
  const trimmedKeyword = keyword.value.trim()

  if (!trimmedKeyword) {
    showToast('请输入疾病或症状关键词')
    return
  }

  activeKeyword.value = trimmedKeyword
  await loadArticles(true)
}

const resetSearch = async () => {
  keyword.value = ''
  activeKeyword.value = ''
  await loadArticles(true)
}

const useQuickKeyword = async (value: string) => {
  keyword.value = value
  activeKeyword.value = value
  await loadArticles(true)
}

const onLoad = async () => {
  await loadArticles()
}

const goDetail = (id: number) => {
  router.push({
    path: '/article/detail',
    query: { id: String(id) },
  })
}

const getPrimaryKeyword = (value: string) => {
  if (!value) return '疾病科普'
  return value.split(',')[0].trim() || '疾病科普'
}

const formatKeywordText = (value: string) => {
  if (!value) return '疾病科普'
  return value
}

onMounted(async () => {
  await loadArticles(true)
})
</script>

<style scoped lang="less">
.disease-query-page {
  min-height: 100vh;
  padding-bottom: 20px;
  background: linear-gradient(180deg, #ecfbf7 0%, #f7fbff 28%, #f5f7fa 100%);
}

.hero-card {
  margin: 12px 12px 0;
  padding: 18px 16px;
  border-radius: 18px;
  background: linear-gradient(135deg, #23c6b6 0%, #5bc7f7 100%);
  color: #fff;
  box-shadow: 0 10px 24px rgba(50, 165, 173, 0.18);

  &__label {
    display: inline-block;
    margin-bottom: 10px;
    padding: 4px 10px;
    border-radius: 999px;
    background: rgba(255, 255, 255, 0.18);
    font-size: 12px;
  }

  &__title {
    margin: 0;
    font-size: 22px;
    line-height: 1.35;
    font-weight: 700;
  }

  &__desc {
    margin: 10px 0 0;
    font-size: 13px;
    line-height: 1.6;
    color: rgba(255, 255, 255, 0.92);
  }
}

.search-panel {
  margin: 12px;
  padding: 12px;
  border-radius: 18px;
  background: #fff;
  box-shadow: 0 10px 24px rgba(28, 70, 99, 0.06);

  :deep(.van-search) {
    padding: 0;
    background: transparent;
  }

  :deep(.van-search__content) {
    background: #f3f6f8;
  }
}

.search-action {
  color: #16c2a3;
  font-size: 14px;
  font-weight: 600;
}

.quick-keywords {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
  margin-top: 12px;
  align-items: center;

  &__label {
    color: #7d8b99;
    font-size: 13px;
  }

  &__item {
    border: none;
    padding: 7px 12px;
    border-radius: 999px;
    background: #eef9f7;
    color: #16a085;
    font-size: 12px;
  }
}

.result-header {
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
  gap: 12px;
  margin: 14px 12px 8px;

  &__title {
    margin: 0;
    color: #15202b;
    font-size: 17px;
    font-weight: 700;
  }

  &__desc {
    margin: 6px 0 0;
    color: #7b8794;
    font-size: 12px;
    line-height: 1.5;
  }

  &__reset {
    flex-shrink: 0;
    border: none;
    background: transparent;
    color: #16c2a3;
    font-size: 13px;
  }
}

.article-list {
  padding: 0 12px;
}

.article-card {
  margin-bottom: 12px;
  border-radius: 18px;
  background: #fff;
  box-shadow: 0 12px 26px rgba(18, 39, 61, 0.06);

  &__main {
    padding: 16px;
  }

  &__top {
    display: flex;
    align-items: flex-start;
    justify-content: space-between;
    gap: 10px;
  }

  &__title {
    margin: 0;
    color: #18222d;
    font-size: 16px;
    line-height: 1.5;
    font-weight: 700;
  }

  &__summary {
    margin: 10px 0 0;
    color: #5f6c7b;
    font-size: 13px;
    line-height: 1.7;
    display: -webkit-box;
    -webkit-box-orient: vertical;
    -webkit-line-clamp: 3;
    line-clamp: 3;
    overflow: hidden;
  }

  &__thumbs {
    display: flex;
    gap: 8px;
    margin-top: 12px;
  }

  &__meta {
    display: flex;
    flex-wrap: wrap;
    gap: 12px;
    margin-top: 12px;
    color: #8b97a5;
    font-size: 12px;
  }
}
</style>

