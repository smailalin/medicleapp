<template>
  <div class="page">
    <el-card shadow="never" class="page-header">
      <h2>医生认证审核</h2>
      <p>处理用户申请成为医生的请求，核对资质证书并进行审批。</p>
    </el-card>

    <el-card shadow="never" class="table-card">
      <template #header>
        <div class="panel-header">
          <div class="panel-title">申请列表</div>
          <div class="panel-actions">
            <el-select v-model="statusFilter" placeholder="审核状态" clearable style="width: 140px" @change="fetchList">
              <el-option label="全部" :value="undefined" />
              <el-option label="待审核" :value="0" />
              <el-option label="已通过" :value="1" />
              <el-option label="已拒绝" :value="2" />
            </el-select>
            <el-button type="primary" @click="fetchList">刷新</el-button>
          </div>
        </div>
      </template>

      <el-table :data="list" stripe v-loading="loading">
        <el-table-column prop="real_name" label="姓名" width="120" />
        <el-table-column prop="hospital_name" label="医院" min-width="150" />
        <el-table-column prop="department" label="科室" width="120" />
        <el-table-column prop="title" label="职称" width="120" />
        <el-table-column label="资质证书" width="100">
          <template #default="{ row }">
            <el-image 
              style="width: 50px; height: 50px" 
              :src="row.certificate_image_url" 
              :preview-src-list="[row.certificate_image_url]"
              fit="cover"
              preview-teleported
            />
          </template>
        </el-table-column>
        <el-table-column label="状态" width="100">
          <template #default="{ row }">
            <el-tag :type="statusTagType(row.status)">{{ statusText(row.status) }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="created_at" label="申请时间" width="180">
          <template #default="{ row }">
            {{ formatDate(row.created_at) }}
          </template>
        </el-table-column>
        <el-table-column label="操作" width="150" fixed="right">
          <template #default="{ row }">
            <template v-if="row.status === 0">
              <el-button link type="primary" @click="handleReview(row, 1)">通过</el-button>
              <el-button link type="danger" @click="handleReject(row)">拒绝</el-button>
            </template>
            <el-text v-else type="info">已处理</el-text>
          </template>
        </el-table-column>
      </el-table>
    </el-card>

    <!-- 拒绝原因对话框 -->
    <el-dialog v-model="rejectDialogVisible" title="拒绝申请" width="400px">
      <el-form :model="rejectForm">
        <el-form-item label="拒绝原因" required>
          <el-input v-model="rejectForm.reason" type="textarea" placeholder="请输入拒绝原因" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="rejectDialogVisible = false">取消</el-button>
        <el-button type="primary" @click="confirmReject" :loading="submitting">确定</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted } from 'vue';
import { ElMessage, ElMessageBox } from 'element-plus';
import { getAdminAuthList, reviewAuth } from '@/api/modules/doctorAuth';

const list = ref([]);
const loading = ref(false);
const submitting = ref(false);
const statusFilter = ref<number | undefined>(0); // 默认看待审核

const rejectDialogVisible = ref(false);
const rejectForm = ref({
  id: 0,
  reason: ''
});

const fetchList = async () => {
  loading.value = true;
  try {
    const res = await getAdminAuthList({ status: statusFilter.value });
    list.value = res as any;
  } catch (err) {
    console.error(err);
  } finally {
    loading.value = false;
  }
};

onMounted(fetchList);

const statusText = (status: number) => {
  const map: Record<number, string> = { 0: '待审核', 1: '已通过', 2: '已拒绝' };
  return map[status] || '未知';
};

const statusTagType = (status: number) => {
  const map: Record<number, string> = { 0: 'warning', 1: 'success', 2: 'danger' };
  return map[status] || 'info';
};

const formatDate = (dateStr: string) => {
  if (!dateStr) return '';
  const date = new Date(dateStr);
  return date.toLocaleString();
};

const handleReview = (row: any, status: number) => {
  ElMessageBox.confirm(`确定要通过 ${row.real_name} 的医生认证申请吗？`, '提示', {
    confirmButtonText: '确定',
    cancelButtonText: '取消',
    type: 'warning'
  }).then(async () => {
    try {
      await reviewAuth({ id: row.id, status });
      ElMessage.success('操作成功');
      fetchList();
    } catch (err) {
      console.error(err);
    }
  });
};

const handleReject = (row: any) => {
  rejectForm.value.id = row.id;
  rejectForm.value.reason = '';
  rejectDialogVisible.value = true;
};

const confirmReject = async () => {
  if (!rejectForm.value.reason) {
    ElMessage.warning('请输入拒绝原因');
    return;
  }
  submitting.value = true;
  try {
    await reviewAuth({ id: rejectForm.value.id, status: 2, admin_reason: rejectForm.value.reason });
    ElMessage.success('操作成功');
    rejectDialogVisible.value = false;
    fetchList();
  } catch (err) {
    console.error(err);
  } finally {
    submitting.value = false;
  }
};
</script>

<style scoped>
.page {
  padding: 20px;
}
.page-header {
  margin-bottom: 20px;
}
.table-card {
  margin-top: 20px;
}
.panel-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}
.panel-title {
  font-size: 16px;
  font-weight: bold;
}
.panel-actions {
  display: flex;
  gap: 10px;
}
</style>
