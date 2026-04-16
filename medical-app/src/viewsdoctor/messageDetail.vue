<template>
  <div class="message-detail-page">
    <cp-nav-bar
      :htitle="consultationInfo ? `${consultationInfo.real_name}的问诊` : '问诊对话'"
      :leftArrow="false"
    />

    <div class="chat-body">
      <div class="msg msg-illness" v-if="consultationInfo">
        <div class="consultation-status">
          <p class="status-primary">患者已提交问诊信息，请结合病情进行沟通与诊断</p>
          <p
            class="doctor-info"
            v-if="consultationInfo.doctor_name"
            style="margin-top: 5px; color: #16c2a3; font-size: 14px"
          >
            接诊医生：{{ consultationInfo.doctor_name }} {{ consultationInfo.doctor_title || '' }}
          </p>
        </div>

        <div class="patient van-hairline--bottom">
          <p style="font-weight: 700; font-size: 22px">
            {{ consultationInfo.real_name }}
            {{
              consultationInfo.gender === 'male' || consultationInfo.gender === '1' ? '男' : '女'
            }}
            {{ calculateAge(consultationInfo.birthday) }}岁
          </p>
        </div>

        <van-row class="consultation-details">
          <van-col span="6" class="label">病情描述</van-col>
          <van-col span="18" class="content">{{ consultationInfo.illness || '暂无' }}</van-col>

          <van-col span="6" class="label">病史</van-col>
          <van-col span="18" class="content">
            {{ consultationInfo.medical_history || '无病史' }}
          </van-col>

          <van-col span="6" class="label">过敏史</van-col>
          <van-col span="18" class="content">
            {{ consultationInfo.allergies || '无过敏史' }}
          </van-col>

          <van-col span="6" class="label">图片</van-col>
          <van-col span="18" class="content image-preview">
            <div class="image-list-container" v-if="getAttachments().length > 0">
              <van-image
                v-for="(url, index) in getAttachments()"
                :key="index"
                :src="url"
                fit="cover"
                class="preview-image-item"
                @click="onPreviewImage(getAttachments(), index)"
              />
            </div>
            <span v-else class="no-image">暂无图片</span>
          </van-col>
        </van-row>
      </div>

      <div class="msg-list" ref="msgListRef">
        <template v-for="msg in messages" :key="msg.message_id || msg.id">
          <!-- 我方消息 (医生)，通过判断 sender_id 是否等于当前登录用户的 user_id 来区分，解决双方消息都在同一侧的问题 -->
          <div class="msg msg-to" v-if="msg.sender_id === userStore.userInfo?.user_id">
            <div class="content">
              <div class="time">{{ formatTime(msg.created_at || msg.time) }}</div>

              <!-- 处方消息 -->
              <div v-if="msg.message_type === 'prescription' || msg.type === 'prescription'" class="prescription-card-doctor">
                <div class="card-head">
                  <span class="title">电子处方</span>
                  <span class="no">No.{{ parsePrescription(msg.content).prescription_no }}</span>
                </div>
                <div class="card-body">
                  <p class="summary">{{ parsePrescription(msg.content).summary }}</p>
                </div>
              </div>

              <!-- 图片消息 -->
              <div v-else-if="msg.message_type === 'IMAGE' || msg.type === 'image'" class="image-msg">
                <van-image
                  :src="msg.content"
                  radius="8"
                  @click="previewImage(msg.content)"
                />
              </div>

              <!-- 视频消息 -->
              <div v-else-if="msg.message_type === 'VIDEO' || msg.type === 'video'" class="image-msg">
                <video :src="msg.content" controls style="max-width: 150px; max-height: 200px; border-radius: 8px; display: block;"></video>
              </div>

              <!-- 文字消息 -->
              <div v-else class="pao">{{ msg.content }}</div>
            </div>
            <van-image round :src="userStore.userInfo?.avatar || myAvatar" />
          </div>

          <!-- 对方消息 (患者) -->
          <div class="msg msg-from" v-else>
            <van-image round :src="consultationInfo?.avatar || peerAvatar" />
            <div class="content">
              <div class="time">{{ formatTime(msg.created_at || msg.time) }}</div>

              <!-- 图片消息 -->
              <div v-if="msg.message_type === 'IMAGE' || msg.type === 'image'" class="image-msg">
                <van-image
                  :src="msg.content"
                  radius="8"
                  @click="previewImage(msg.content)"
                />
              </div>

              <!-- 视频消息 -->
              <div v-else-if="msg.message_type === 'VIDEO' || msg.type === 'video'" class="image-msg">
                <video :src="msg.content" controls style="max-width: 150px; max-height: 200px; border-radius: 8px; display: block;"></video>
              </div>

              <!-- 文字消息 -->
              <div v-else class="pao">{{ msg.content }}</div>
            </div>
          </div>
        </template>

        <div v-if="!messages.length" class="empty">暂无聊天记录，可以开始向患者发送消息</div>
      </div>
    </div>

    <div class="room-action" v-if="consultationInfo?.countdown > 0">
      <van-field
        v-model="inputText"
        type="text"
        class="input"
        :border="false"
        placeholder="咨询中..."
        autocomplete="off"
        @keyup.enter="sendText"
      >
        <template #button>
          <span v-if="inputText.trim()" class="send-text" @click="sendText">发送</span>
        </template>
      </van-field>
      <van-uploader :after-read="sendFile" accept="image/*,video/*" :preview-image="false">
        <cp-icon name="consult-img" />
      </van-uploader>
      <div class="prescription-btn" @click="showPrescriptionPopup = true">
        <van-icon name="description" size="24" color="#16c2a3" />
        <span>开药</span>
      </div>
    </div>
    <div class="room-action end-mask" v-else>
      <div class="end-text">问诊已结束</div>
    </div>

    <!-- 开药弹窗 -->
    <van-popup v-model:show="showPrescriptionPopup" position="bottom" round :style="{ height: '80%' }">
      <div class="prescription-popup">
        <div class="popup-header">
          <h3>开具处方</h3>
          <van-icon name="cross" @click="showPrescriptionPopup = false" />
        </div>

        <div class="selected-medicines" v-if="selectedMedicines.length">
          <div class="medicine-item" v-for="(item, index) in selectedMedicines" :key="item.id">
            <div class="info">
              <span class="name">{{ item.name }}</span>
              <span class="specs">{{ item.specs }}</span>
            </div>
            <div class="config">
              <van-field v-model="item.dosage" placeholder="用量(如:1片)" />
              <van-field v-model="item.usage_method" placeholder="用法(如:每日3次)" />
              <van-stepper v-model="item.quantity" min="1" theme="round" button-size="20" />
              <van-icon name="delete-o" @click="removeMedicine(index)" />
            </div>
          </div>
        </div>

        <div class="medicine-search">
          <van-search v-model="searchKeyword" placeholder="搜索药品" @search="onSearchMedicine" @clear="onSearchMedicine" />
          <div class="search-results">
            <van-list
              v-model:loading="loadingMedicines"
              :finished="finishedMedicines"
              finished-text="没有更多了"
              @load="onLoadMedicines"
            >
              <div class="search-item" v-for="item in searchResults" :key="item.id" @click="addMedicine(item)">
                <div class="name">{{ item.name }}</div>
                <div class="specs">{{ item.specs }}</div>
                <div class="price">¥{{ item.price }}</div>
              </div>
            </van-list>
          </div>
        </div>

        <div class="popup-footer">
          <van-button type="primary" round block :disabled="!selectedMedicines.length" @click="submitPrescription">
            确认并发送
          </van-button>
        </div>
      </div>
    </van-popup>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted, onUnmounted, nextTick, watch } from 'vue'
import { getconsultationinfo, getChatMessages, sendMessage, createPrescription } from './api/doctorport'
import { getMedicines } from '@/api/medicines'
import { uploadChatImage } from '@/api/room'
import { useRoute } from 'vue-router'
import { useUserStore } from '@/stores'
import { on, emit, off } from '@/utils/socket'
import { showToast, showLoadingToast, showImagePreview } from 'vant'
const route = useRoute()
const userStore = useUserStore()
const currentOrder = ref({
  order_no: route.query.order_no as string,
  session_id: route.query.session_id as string,
  user_id: route.query.user_id as string,
})

import { calculateAge } from '@/utils/calculateAge'

// 真实问诊信息
const consultationInfo = ref<any>(null)

// 聊天记录
const messages = ref<any[]>([])

const inputText = ref('')
const myAvatar = '/images/user.jpg'
const peerAvatar = '/images/user.jpg'

// 开药相关
const showPrescriptionPopup = ref(false)
const searchKeyword = ref('')
const searchResults = ref<any[]>([])
const selectedMedicines = ref<any[]>([])
const loadingMedicines = ref(false)
const finishedMedicines = ref(false)
const currentPage = ref(1)

const onLoadMedicines = async () => {
  if (!searchKeyword.value.trim()) {
    loadingMedicines.value = false
    finishedMedicines.value = true
    return
  }
  try {
    const res = (await getMedicines({
      name: searchKeyword.value,
      page: currentPage.value,
      pageSize: 10
    })) as any
    if (res.code === 200) {
      if (currentPage.value === 1) {
        searchResults.value = res.data.rows
      } else {
        searchResults.value = [...searchResults.value, ...res.data.rows]
      }

      if (searchResults.value.length >= res.data.total) {
        finishedMedicines.value = true
      }
      currentPage.value++
    }
  } catch (err) {
    console.error('Fetch medicines error:', err)
    finishedMedicines.value = true
  } finally {
    loadingMedicines.value = false
  }
}

const onSearchMedicine = () => {
  searchResults.value = []
  currentPage.value = 1
  finishedMedicines.value = false
  loadingMedicines.value = true
  onLoadMedicines()
}

// 监听弹窗打开，重置并加载
watch(showPrescriptionPopup, (val) => {
  if (val) {
    onSearchMedicine()
  }
})

const addMedicine = (item: any) => {
  if (selectedMedicines.value.find(m => m.id === item.id)) {
    showToast('该药品已在处方中')
    return
  }
  selectedMedicines.value.push({
    ...item,
    quantity: 1,
    dosage: '',
    usage_method: ''
  })
}

const removeMedicine = (index: number) => {
  selectedMedicines.value.splice(index, 1)
}

const submitPrescription = async () => {
  if (!selectedMedicines.value.length) return

  // 校验剂量用法
  for (const m of selectedMedicines.value) {
    if (!m.dosage || !m.usage_method) {
      showToast(`请填写 ${m.name} 的用法用量`)
      return
    }
  }

  const loading = showLoadingToast({ message: '开具中...', forbidClick: true })
  try {
    const res = (await createPrescription({
      order_no: currentOrder.value.order_no,
      patient_id: currentOrder.value.user_id,
      doctor_id: userStore.userInfo?.user_id as string,
      medicines: selectedMedicines.value.map(m => ({
        id: m.id,
        quantity: m.quantity,
        dosage: m.dosage,
        usage_method: m.usage_method
      }))
    })) as any

    if (res.code === 200) {
      const summary = selectedMedicines.value.map(m => m.name).join('、')
      const content = JSON.stringify({
        prescription_id: res.data.prescription_id,
        prescription_no: res.data.prescription_no,
        summary: `医生开具了处方：${summary}`
      })

      // 通过后台存储发送消息
      const msgRes = (await sendMessage({
        session_id: currentOrder.value.session_id,
        sender_type: 'DOCTOR',
        sender_id: userStore.userInfo?.user_id as string,
        content: content,
        message_type: 'prescription',
      })) as any

      if (msgRes.code === 200) {
        // 立即推送到本地列表，实现即时显示
        const isDuplicate = messages.value.some(m => (m.message_id || m.id) === (msgRes.data.message_id || msgRes.data.id))
        if (!isDuplicate) {
          messages.value.push(msgRes.data)
        }
      }

      showToast('处方开具成功')
      showPrescriptionPopup.value = false
      selectedMedicines.value = []
    }
  } catch (err) {
    console.error('Create prescription error:', err)
    showToast('开药失败')
  } finally {
    loading.close()
  }
}

const formatTime = (time: string) => {
  if (!time) return ''
  return time.replace('T', ' ').slice(11, 16)
}

// 自动滚动到底部
const scrollToBottom = () => {
  nextTick(() => {
    const el = document.querySelector('.chat-body')
    if (el) {
      el.scrollTop = el.scrollHeight
    }
  })
}

// 监听消息列表变化，自动滚动
watch(
  () => messages.value.length,
  () => {
    scrollToBottom()
  },
  { immediate: true },
)

// 获取附件
const getAttachments = () => {
  const att = consultationInfo.value?.attachments
  if (!att) return []
  if (Array.isArray(att)) return att
  try {
    return JSON.parse(att)
  } catch {
    return []
  }
}

// 预览问诊图片，支持初始位置
const onPreviewImage = (pictures: string[], index: number = 0) => {
  showImagePreview({
    images: pictures,
    startPosition: index
  })
}

const previewImage = (url: string) => {
  showImagePreview([url])
}

const parsePrescription = (content: string) => {
  try {
    return JSON.parse(content)
  } catch {
    return { prescription_no: '', summary: content }
  }
}

const sendFile = async (file: any) => {
  if (!file || !file.file) return

  const isVideo = file.file.type.startsWith('video/')
  const fileTypeStr = isVideo ? '视频' : '图片'
  const messageType = isVideo ? 'VIDEO' : 'IMAGE'

  const loading = showLoadingToast({
    message: `正在发送${fileTypeStr}...`,
    forbidClick: true,
  })

  try {
    // 1. 上传文件
    const uploadRes = (await uploadChatImage(file.file)) as any
    if (uploadRes.code === 200) {
      const filename = uploadRes.data.filename

      // 2. 后台存储并由后台进行广播
      const res = (await sendMessage({
        session_id: currentOrder.value.session_id,
        sender_type: 'DOCTOR',
        sender_id: userStore.userInfo?.user_id as string,
        content: filename,
        message_type: messageType,
      })) as any

      if (res.code === 200) {
        console.log(`${fileTypeStr}发送成功`)
        // 立即推送到本地列表，实现即时显示
        const isDuplicate = messages.value.some(m => (m.message_id || m.id) === (res.data.message_id || res.data.id))
        if (!isDuplicate) {
          messages.value.push(res.data)
        }
      }
    } else {
      showToast(uploadRes.message || `${fileTypeStr}上传失败`)
    }
  } catch (err) {
    console.error(`医生发送${fileTypeStr}失败:`, err)
    showToast('发送失败')
  } finally {
    loading.close()
  }
}

const sendText = async () => {
  if (!inputText.value.trim()) return

  const text = inputText.value
  inputText.value = ''

  try {
    const res = (await sendMessage({
      session_id: currentOrder.value.session_id,
      sender_type: 'DOCTOR',
      sender_id: userStore.userInfo?.user_id as string,
      content: text,
      message_type: 'TEXT',
    })) as any

    if (res.code === 200) {
      console.log('消息发送成功')
      // 立即推送到本地列表，实现即时显示
      const isDuplicate = messages.value.some(m => (m.message_id || m.id) === (res.data.message_id || res.data.id))
      if (!isDuplicate) {
        messages.value.push(res.data)
      }
    }
  } catch {
    console.error('发送消息失败')
  }
}

onMounted(async () => {
  // 1. 立即加入房间
  if (currentOrder.value.order_no) {
    const room = String(currentOrder.value.order_no).trim()
    emit('joinChat', room)
    console.log('[Socket] 医生端立即尝试加入房间:', room)
  }

  // 2. 获取基础信息与历史记录
  const res = (await getconsultationinfo(
    currentOrder.value.order_no,
    currentOrder.value.user_id,
  )) as any
  if (res.code === 200) {
    consultationInfo.value = res.data
  }

  const res2 = (await getChatMessages(currentOrder.value.session_id)) as any
  if (res2.code === 200) {
    // 获取历史消息数据
    let msgs = res2.data || []
    // 按照时间先后顺序对消息进行排序
    msgs.sort((a: any, b: any) => {
      const timeA = new Date(a.created_at || a.time).getTime()
      const timeB = new Date(b.created_at || b.time).getTime()
      return timeA - timeB
    })
    messages.value = msgs
  }

  // 3. Socket 监听
  on('receiveMessage', (msg: any) => {
    console.log('医生端收到新消息:', msg)
    // 避免重复推送（通过 message_id 或 id 校验）
    const id = msg.message_id || msg.id
    if (!id) {
      messages.value.push(msg)
      return
    }
    const isDuplicate = messages.value.some(m => (m.message_id || m.id) === id)
    if (!isDuplicate) {
      messages.value.push(msg)
    }
  })

  scrollToBottom()
})

onUnmounted(() => {
  off('receiveMessage')
})
</script>

<style scoped lang="less">
@import '@/styles/room.scss';

.message-detail-page {
  height: 100vh;
  display: flex;
  flex-direction: column;
  background-color: #f6f7f9;
  box-sizing: border-box;
  padding-top: 46px;

  :deep(.nav-bar) {
    margin-bottom: 0;
  }

  .chat-body {
    flex: 1;
    overflow-y: auto;
    padding: 0 10px 60px;
  }

  // 深度覆盖通用消息样式，使其更紧凑
  :deep(.msg) {
    padding: 15px 15px; // 减小垂直间距

    .content {
      max-width: 80%; // 适当增加最大宽度利用率

      .time {
        font-size: 11px;
        color: #bbb;
        margin-bottom: 2px;
      }

      .pao {
        padding: 8px 12px; // 显著减小气泡内边距
        font-size: 14px; // 略微缩小字号
        line-height: 1.4;
      }
    }

    &.msg-to {
      .pao {
        background-color: #16c2a3 !important;
        color: #fff !important;
      }
    }

    &.msg-from {
      .pao {
        background-color: #fff !important;
        color: #000 !important;
      }
    }

    > .van-image {
      width: 34px; // 略微缩小头像
      height: 34px;
    }

    &.msg-illness {
      margin: 10px 5px;
      padding: 12px;
      background-color: #fff;
      border-radius: 10px;
      box-shadow: 0 1px 4px rgba(0, 0, 0, 0.05);

      .patient {
        // padding-bottom: 8px;
        margin-bottom: 10px;
        > p {
          font-size: 18px !important; // 缩小标题
        }
      }

      .consultation-details {
        .label,
        .content {
          font-size: 13px;
          padding: 4px 0;
        }

        .image-preview {
          width: 100%;
          overflow: hidden;

          .image-list-container {
            display: flex;
            overflow-x: auto;
            gap: 8px;
            width: 100%;
            /* 隐藏滚动条但保持滚动功能 */
            &::-webkit-scrollbar {
              display: none;
            }
            scrollbar-width: none; /* Firefox */
          }

          .preview-image-item {
            width: calc((100% - 16px) / 3);
            height: 80px;
            flex-shrink: 0;
            border-radius: 4px;
            overflow: hidden;
          }

          .no-image {
            color: #999;
          }
        }
      }
    }
  }

  // .msg-list {
  //   min-height: calc(100vh - 120px);
  // }

  .empty {
    margin-top: 60px;
    text-align: center;
    font-size: 13px;
    color: #999;
  }

  .image-msg {
    margin-top: 5px;
    :deep(.van-image) {
      max-width: 150px;
      max-height: 200px;
      display: block;
    }
  }

  .prescription-card-doctor {
    background-color: #fff;
    border-radius: 8px;
    width: 220px;
    overflow: hidden;
    box-shadow: 0 2px 8px rgba(0, 0, 0, 0.05);
    text-align: left;
    .card-head {
      background-color: #eaf8f6;
      padding: 8px 12px;
      display: flex;
      justify-content: space-between;
      align-items: center;
      .title { color: #16c2a3; font-weight: bold; font-size: 14px; }
      .no { color: #999; font-size: 10px; }
    }
    .card-body {
      padding: 10px 12px;
      .summary { font-size: 13px; color: #333; margin: 0; line-height: 1.4; }
    }
  }

  .room-action {
    position: fixed;
    left: 0;
    bottom: 0;
    width: 100%;
    height: 44px;
    background-color: #fff;
    display: flex;
    align-items: center;
    padding: 0 16px;
    z-index: 100;
    box-sizing: border-box;
    border-top: 1px solid #eee;

    .input {
      background-color: #f6f7f9;
      border: none;
      border-radius: 25px;
      flex: 1;
      margin-right: 10px;
      padding: 4px 15px;
      :deep(.van-field__control) {
        padding: 0;
      }
    }
    .send-text {
      color: #16c2a3;
      font-weight: 700;
      padding-left: 10px;
    }
    .cp-icon {
      width: 24px;
      height: 24px;
    }
    .prescription-btn {
      display: flex;
      flex-direction: column;
      align-items: center;
      margin-left: 12px;
      cursor: pointer;
      span {
        font-size: 10px;
        color: #16c2a3;
        margin-top: 2px;
      }
    }
    &.end-mask {
      justify-content: center;
      background-color: #f0f0f0;
      .end-text {
        color: #999;
        font-size: 14px;
        font-weight: 500;
      }
    }
  }

  .prescription-popup {
    display: flex;
    flex-direction: column;
    height: 100%;
    .popup-header {
      display: flex;
      justify-content: space-between;
      align-items: center;
      padding: 15px;
      border-bottom: 1px solid #f5f5f5;
      h3 { margin: 0; font-size: 16px; }
    }
    .selected-medicines {
      flex: 1;
      overflow-y: auto;
      padding: 10px;
      .medicine-item {
        background: #f9f9f9;
        border-radius: 8px;
        padding: 10px;
        margin-bottom: 10px;
        .info {
          display: flex;
          justify-content: space-between;
          margin-bottom: 8px;
          .name { font-weight: bold; font-size: 14px; }
          .specs { font-size: 12px; color: #999; }
        }
        .config {
          display: flex;
          align-items: center;
          gap: 10px;
          :deep(.van-field) {
            padding: 4px 8px;
            background: #fff;
            border-radius: 4px;
            flex: 1;
          }
        }
      }
    }
    .medicine-search {
      padding: 10px;
      border-top: 1px solid #f5f5f5;
      display: flex;
      flex-direction: column;
      overflow: hidden;
      .search-results {
        flex: 1;
        overflow-y: auto;
        .search-item {
          padding: 10px;
          border-bottom: 1px solid #f5f5f5;
          display: flex;
          justify-content: space-between;
          align-items: center;
          .name { font-size: 14px; }
          .specs { font-size: 12px; color: #999; }
          .price { color: #eb5757; font-weight: bold; }
        }
      }
    }
    .popup-footer {
      padding: 15px;
      border-top: 1px solid #f5f5f5;
    }
  }
}
</style>
