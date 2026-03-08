<template>
  <div class="consult-illness-page">
    <cp-nav-bar title="图文问诊" />
    <!-- 医生提示 -->
    <div class="illness-tip van-hairline--bottom">
      <img class="img" src="@/assets/avatar-doctor.svg" />
      <div class="info">
        <p class="tit">在线医生</p>
        <p class="tip">请描述你的疾病或症状、是否用药、就诊经历，需要我听过什么样的帮助</p>
        <p class="safe"><cp-icon name="consult-safe" /><span>内容仅医生可见</span></p>
      </div>
    </div>
    <!-- 收集信息 -->
    <div class="illness-form">
      <van-field
        type="textarea"
        rows="3"
        placeholder="请详细描述您的病情，病情描述不能为空"
        v-model="formData.illness"
      ></van-field>
      <div class="item">
        <p>本次患病多久了？</p>
        <cp-radio-btn v-model="formData.illnessTime" :options="timeOptions" />
      </div>
      <div class="item">
        <p>此次病情是否去医院就诊过？</p>
        <cp-radio-btn v-model="formData.illnessFlag" :options="flagOptions" />
      </div>
      <!-- 上传组件 -->
      <div class="illness-img">
        <van-uploader
          v-model="fileList"
          :after-read="afterRead"
          upload-icon="photo-o"
          upload-text="上传图片"
          :max-count="9"
          :max-size="5 * 1024 * 1024"
          multiple
          :preview-size="80"
          :preview-image="true"
          :on-delete="onDelete"
        ></van-uploader>
        <p class="tip">上传内容仅医生可见,最多9张图,最大5MB</p>
      </div>
      <!-- 下一步 -->
      <van-button @click="next" type="primary" block round> 下一步 </van-button>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import { useDoctorStore } from '@/stores'
import { showNotify } from 'vant'
const doctorStore = useDoctorStore()
const router = useRouter()
//患病时间选项
const timeOptions = [
  { label: '一周内', value: 1 },
  { label: '一月内', value: 2 },
  { label: '半年内', value: 3 },
  { label: '大于半年', value: 4 },
]
// 是否就诊选项
const flagOptions = [
  { label: '就诊过', value: 1 },
  { label: '没就诊过', value: 0 },
]
// 就诊表单信息
const formData = ref<patientInfoType>({
  illness: '',
  illnessTime: undefined,
  illnessFlag: undefined,
  pic: [],
})

import { showConfirmDialog } from 'vant'
import type { patientInfoType } from '@/types/doctor'
// 判断是否有之前填写的信息，如果有就弹出提示框，恢复之前的信息
// 修改恢复表单的逻辑
if (doctorStore.patientInfo && Object.keys(doctorStore.patientInfo).length > 0) {
  showConfirmDialog({
    title: '是否恢复之前填写的表单',
  })
    .then(() => {
      formData.value = doctorStore.patientInfo

      // 恢复图片显示
      if (formData.value.pic && formData.value.pic.length > 0) {
        fileList.value = formData.value.pic.map((picItem) => ({
          url: picItem.url,
          file: picItem.file,
        }))
      }
    })
    .catch(() => {
      // on cancel
    })
}

function next() {
  /**
   * 提交表单 存到pinia中
   * 路由跳转到选择患者的界面
   */
  // 验证表单数据是否完整
  if (
    !formData.value.illness ||
    formData.value.illnessTime === undefined ||
    formData.value.illnessFlag === undefined
  ) {
    showNotify({
      message: '请填写完整病情描述、患病时间和是否就诊过',
      type: 'warning',
    })
    return
  }
  // 存储到本地
  doctorStore.setPatientInfo(formData.value)
  // 发起请求将数据上传到数据库
  router.push({ name: 'patient', query: { isChange: 1 } })
}
// 图片展示
import type { UploaderFileListItem } from 'vant'
// import { uploadImageAPI } from '@/api/doctor'
const fileList = ref<UploaderFileListItem[]>([])

const afterRead = (file: any) => {
  console.log('上传的文件:', file)

  // 处理单个文件或多个文件
  const files = Array.isArray(file) ? file : [file]

  files.forEach((fileItem) => {
    // 添加到表单数据，存储必要的信息
    formData.value.pic.push({
      url: fileItem.content,
      file: fileItem.file,
      name: fileItem.file?.name || '',
      size: fileItem.file?.size || 0,
    })
  })
}

// 处理文件删除
const onDelete = (file: UploaderFileListItem, detail: { index: number }) => {
  // 同时从 formData.pic 中删除对应的项
  formData.value.pic.splice(detail.index, 1)
}
</script>

<style scoped lang="less">
.consult-illness-page {
  padding-top: 46px;
  min-height: 100vh;
  background: linear-gradient(to bottom, #f8f9fa 0%, #ffffff 30%);
}
.illness-img {
  padding-top: 16px;
  margin-bottom: 40px;

  .tip {
    font-size: 12px;
    color: #999;
  }
  :deep(.van-uploader) {
    &__preview {
      &-delete {
        left: -6px;
        top: -6px;
        border-radius: 50%;
        background-color: var(--cp-primary);
        width: 20px;
        height: 20px;
        &-icon {
          transform: scale(0.9) translate(-22%, 22%);
        }
      }
      &-image {
        border-radius: 8px;
        overflow: hidden;
      }
    }
    &__upload {
      border-radius: 8px;
    }
    &__upload-icon {
      color: var(--cp-text3);
    }
  }
}

.illness-tip {
  display: flex;
  padding: 15px;
  .img {
    width: 52px;
    height: 52px;
    border-radius: 4px;
    overflow: hidden;
    margin-top: 10px;
  }
  .info {
    flex: 1;
    padding-left: 12px;
    .tit {
      font-size: 16px;
      margin-bottom: 5px;
    }
    .tip {
      padding: 12px;
      background: var(--cp-bg);
      color: var(--cp-text3);
      font-size: 13px;
      margin-bottom: 10px;
    }
    .safe {
      font-size: 10px;
      color: var(--cp-text3);
      display: flex;
      align-items: center;
      .cp-icon {
        font-size: 12px;
        margin-right: 2px;
      }
    }
  }
}
.illness-form {
  padding: 15px 15px 24px;
  margin: 12px 12px 0;
  background: #ffffff;
  border-radius: 12px;
  box-shadow: 0 2px 12px rgba(0, 0, 0, 0.06);
  display: flex;
  flex-direction: column;
  .van-field {
    padding: 12px 0;
    &::after {
      border-bottom: none;
    }
  }
  .item {
    margin-top: 8px;
    > p {
      color: var(--cp-text3);
      padding: 15px 0;
    }
  }
  .van-button {
    margin-top: 24px;
    font-size: 16px;
    border-radius: 999px;
  }
  :deep(.van-button--primary) {
    background: linear-gradient(135deg, #16c2a3 0%, #14b396 100%);
    border: none;
  }
  :deep(.van-button--primary.van-button--disabled) {
    background: #fafafa;
    color: #d9dbde;
  }
}
</style>
