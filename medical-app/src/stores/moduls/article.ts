import { defineStore } from 'pinia'
import { getarticles } from '@/api/article'
import type { ArticleItem } from '@/types/article'
import { ref } from 'vue'
// stores/article.ts
export const useArticleStore = defineStore('article', () => {
  const articleList = ref<ArticleItem[]>([])
  const page = ref(1)
  const finished = ref(false)
  const loading = ref(false)

  const loadMore = async () => {
    if (finished.value || loading.value) return
    loading.value = true
    try {
      const res = await getarticles(page.value, 10)
      // console.log(res)
      articleList.value.push(...res.data.list)

      if (articleList.value.length >= res.data.total) {
        finished.value = true
      } else {
        page.value++
      }
    } catch (error) {
      console.error('加载文章失败:', error)
    } finally {
      loading.value = false
    }
  }

  // 下拉刷新时重置
  const refresh = () => {
    articleList.value = []
    page.value = 1
    finished.value = false
  }

  // 更新文章浏览量
  const updateViewCount = (id: string) => {
    const article = articleList.value.find((item) => item.id === Number(id))
    if (article) {
      article.view_count++
    }
  }

  return {
    articleList,
    page,
    finished,
    loading,
    loadMore,
    refresh,
    updateViewCount,
  }
})
