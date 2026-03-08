<template>
  <div class="consult-page">
    <cp-nav-bar htitle="历史问诊" />

    <div class="consult-list">
      <div v-for="item in consultList" :key="item.id" class="consult-card">
        <div class="consult-card-header">
          <div class="consult-title">
            {{ item.service_name || '在线问诊' }}
          </div>
          <div class="consult-status" :class="getStatusClass(item.order_status)">
            {{ getStatusText(item.order_status) }}
          </div>
        </div>

        <div class="consult-card-body">
          <div class="consult-row">
            <span class="label">患者</span>
            <span class="value">
              {{ item.real_name || '未知' }}
              <span v-if="item.gender"> · {{ item.gender === 'female' ? '女' : '男' }} </span>
            </span>
          </div>
          <div class="consult-row" v-if="item.illness">
            <span class="label">病情</span>
            <span class="value illness">
              {{ item.illness }}
            </span>
          </div>
          <div class="consult-row">
            <span class="label">问诊时间</span>
            <span class="value">
              {{ item.created_at }}
            </span>
          </div>
        </div>

        <div class="consult-card-footer">
          <div class="price">¥{{ item.price }}</div>
          <div class="actions">
            <van-button size="small" class="btn-secondary" round> 查看详情 </van-button>
          </div>
        </div>
      </div>

      <div v-if="!consultList.length && loaded" class="empty">暂无问诊记录</div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { getorderhistory } from '@/api/order'

const consultList = ref<any[]>([])
const loaded = ref(false)

const getStatusText = (status?: string | null) => {
  const s = String(status || '')
  if (s === 'pending_payment') return '待付款'
  if (s === 'paid') return '已完成'
  if (s === 'canceled') return '已取消'
  return '未知状态'
}

const getStatusClass = (status?: string | null) => {
  const s = String(status || '')
  if (s === 'pending_payment') return 'status-pending'
  if (s === 'paid') return 'status-finished'
  if (s === 'canceled') return 'status-cancel'
  return 'status-unknown'
}

onMounted(async () => {
  const res = await getorderhistory()
  // 后端目前返回 { code, message, data: { rows: [...] } }
  consultList.value = (res.data && (res.data as any).rows) || []
  loaded.value = true
})
</script>

<style scoped lang="less">
.consult-page {
  min-height: 100vh;
  background-color: var(--cp-bg);
  box-sizing: border-box;
}

.consult-list {
  padding: 10px 12px 16px;
}

.consult-card {
  background-color: #fff;
  border-radius: 12px;
  padding: 12px 12px 10px;
  margin-bottom: 10px;
}

.consult-card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 8px;

  .consult-title {
    font-size: 14px;
    color: #333;
    font-weight: 500;
  }

  .consult-status {
    font-size: 13px;
  }

  .status-pending {
    color: #ff7b16;
  }

  .status-finished {
    color: #16c2a3;
  }

  .status-cancel {
    color: #999;
  }

  .status-unknown {
    color: #999;
  }
}

.consult-card-body {
  border-top: 1px solid #f5f5f5;
  border-bottom: 1px solid #f5f5f5;
  padding: 10px 0;
}

.consult-row {
  display: flex;
  font-size: 13px;
  margin-bottom: 6px;

  .label {
    width: 60px;
    color: #999;
  }

  .value {
    flex: 1;
    color: #333;
  }

  .illness {
    display: -webkit-box;
    -webkit-line-clamp: 2;
    -webkit-box-orient: vertical;
    overflow: hidden;
  }
}

.consult-card-footer {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding-top: 8px;

  .price {
    font-size: 15px;
    color: #eb5757;
    font-weight: 600;
  }

  .actions {
    display: flex;
    gap: 8px;
  }
}

.btn-secondary {
  border-color: #ccc;
  color: #333;
}

.empty {
  text-align: center;
  padding: 40px 0;
  font-size: 14px;
  color: #999;
}
</style>
