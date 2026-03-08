<template>
  <div class="publish-article-page">
    <cp-nav-bar title="发布文章" />
    <van-form @submit="onSubmit">
      <van-cell-group inset>
        <van-field
          v-model="article.title"
          name="articleTitle"
          label="文章标题"
          placeholder="请输入文章标题"
          :rules="[{ required: true, message: '请填写文章标题' }]"
        />
        <van-field
          v-model="article.keyword"
          name="articleKeyword"
          label="关键词"
          placeholder="请输入关键词，多个用逗号隔开"
          :rules="[{ required: true, message: '请填写关键词' }]"
        />
        <van-field
          v-model="article.content"
          name="articleContent"
          label="文章内容"
          type="textarea"
          rows="6"
          autosize
          placeholder="请输入文章内容"
          :rules="[{ required: true, message: '请填写文章内容' }]"
        />
        <van-field name="uploader" label="上传图片">
          <template #input>
            <van-uploader v-model="fileList" multiple :max-count="9" />
          </template>
        </van-field>
      </van-cell-group>
      <div style="margin: 30px 16px">
        <van-button round block type="primary" native-type="submit" :loading="loading">
          立即发布
        </van-button>
      </div>
    </van-form>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive } from 'vue'
import { useRouter } from 'vue-router'
import { showToast } from 'vant'
import { addarticle } from '@/api/article'

const router = useRouter()
const loading = ref(false)
const article = reactive({
  title: '',
  keyword: '',
  content: '',
  type_id: 1,
})

const fileList = ref<any[]>([])

const onSubmit = async () => {
  loading.value = true
  const formData = new FormData()
  formData.append('title', article.title)
  formData.append('keyword', article.keyword)
  formData.append('content', article.content)
  formData.append('type_id', article.type_id.toString())

  fileList.value.forEach((file: any) => {
    formData.append('images', file.file)
  })

  try {
    const res = await addarticle(formData)
    console.log('publish res:', res)
    if (res.code === 200) {
      showToast('发布成功')
      // 发布成功后刷新一下列表（由于是动态载入，返回后会自动触发 onLoad 或 activated）
      router.back()
    } else {
      showToast(res.message || '发布失败')
    }
  } catch (error) {
    console.error('发布失败:', error)
    showToast('网络请求失败')
  } finally {
    loading.value = false
  }
}
</script>

<style scoped lang="less">
.publish-article-page {
  background-color: #f6f7f9;
  min-height: 100vh;
  padding-top: 10px;
}
</style>
