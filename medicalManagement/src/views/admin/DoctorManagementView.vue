<template>
  <div class="page">
    <el-card shadow="never" class="page-header">
      <h2>医生管理</h2>
      <p>查看并管理所有已认证医生的信息及账号状态。</p>
    </el-card>

    <el-card shadow="never" class="table-card">
      <template #header>
        <div class="panel-header">
          <div class="panel-title">医生列表</div>
          <div class="panel-actions">
            <el-input
              v-model="query.username"
              placeholder="搜索姓名/账号"
              clearable
              style="width: 200px"
              @keyup.enter="fetchList"
            />
            <el-select v-model="query.status" placeholder="账号状态" clearable style="width: 140px" @change="fetchList">
              <el-option label="全部" value="" />
              <el-option label="启用" value="1" />
              <el-option label="禁用" value="0" />
            </el-select>
            <el-button type="primary" @click="fetchList">查询</el-button>
          </div>
        </div>
      </template>

      <el-table :data="list" stripe v-loading="loading">
        <el-table-column label="医生信息" min-width="200">
          <template #default="{ row }">
            <div class="doctor-info">
              <el-avatar :size="40" :src="row.avatar" />
              <div class="doctor-detail">
                <div class="name">{{ row.real_name || row.username }}</div>
                <div class="account">账号: {{ row.account }}</div>
              </div>
            </div>
          </template>
        </el-table-column>
        <el-table-column prop="hospital_name" label="所属医院" min-width="150" show-overflow-tooltip />
        <el-table-column prop="department" label="科室" width="120" />
        <el-table-column prop="title" label="职称" width="120" />
        <el-table-column prop="mobile" label="手机号" width="130" />
        <el-table-column label="状态" width="100">
          <template #default="{ row }">
            <el-tag :type="row.status == 1 ? 'success' : 'danger'">
              {{ row.status == 1 ? '启用' : '禁用' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="created_at" label="入驻时间" width="180">
          <template #default="{ row }">
            {{ formatDate(row.created_at) }}
          </template>
        </el-table-column>
        <el-table-column label="操作" width="120" fixed="right">
          <template #default="{ row }">
            <el-button
              link
              :type="row.status == 1 ? 'danger' : 'primary'"
              @click="handleToggleStatus(row)"
            >
              {{ row.status == 1 ? '禁用' : '启用' }}
            </el-button>
          </template>
        </el-table-column>
      </el-table>
    </el-card>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted } from 'vue';
import { ElMessage, ElMessageBox } from 'element-plus';
import { getAdminDoctorList, updateDoctorStatus } from '@/api/modules/doctorAuth';

const list = ref([]);
const loading = ref(false);
const query = ref({
  username: '',
  status: ''
});

const fetchList = async () => {
  loading.value = true;
  try {
    const res = await getAdminDoctorList(query.value);
    list.value = res as any;
  } catch (err) {
    console.error(err);
  } finally {
    loading.value = false;
  }
};

onMounted(fetchList);

const formatDate = (dateStr: string) => {
  if (!dateStr) return '';
  const date = new Date(dateStr);
  return date.toLocaleString();
};

const handleToggleStatus = (row: any) => {
  const actionText = row.status == 1 ? '禁用' : '启用';
  const nextStatus = row.status == 1 ? 0 : 1;
  
  ElMessageBox.confirm(`确定要${actionText}医生 ${row.real_name || row.username} 的账号吗？`, '提示', {
    confirmButtonText: '确定',
    cancelButtonText: '取消',
    type: 'warning'
  }).then(async () => {
    try {
      await updateDoctorStatus({ user_id: row.user_id, status: nextStatus });
      ElMessage.success('操作成功');
      fetchList();
    } catch (err) {
      console.error(err);
    }
  });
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
.doctor-info {
  display: flex;
  align-items: center;
  gap: 12px;
}
.doctor-detail {
  display: flex;
  flex-direction: column;
}
.doctor-detail .name {
  font-weight: bold;
  font-size: 14px;
}
.doctor-detail .account {
  font-size: 12px;
  color: #909399;
}
</style>
