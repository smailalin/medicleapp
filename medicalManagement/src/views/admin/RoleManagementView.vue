<template>
  <div class="page">
    <el-card shadow="never" class="page-header">
      <h2>多角色人员权限系统</h2>
      <p>基于 RBAC 管理医生、药师、用户与运营角色，保障敏感数据访问安全。</p>
    </el-card>

    <el-row :gutter="16">
      <el-col :span="8">
        <el-card shadow="hover">
          <div class="metric-title">已配置角色</div>
          <div class="metric-value">8</div>
          <div class="metric-desc">含 DOCTOR / PHARMACIST / OPS</div>
        </el-card>
      </el-col>
      <el-col :span="8">
        <el-card shadow="hover">
          <div class="metric-title">本月权限变更</div>
          <div class="metric-value">52</div>
          <div class="metric-desc">菜单与按钮权限变更记录</div>
        </el-card>
      </el-col>
      <el-col :span="8">
        <el-card shadow="hover">
          <div class="metric-title">冻结账户</div>
          <div class="metric-value warning">6</div>
          <div class="metric-desc">异常账户全局管护</div>
        </el-card>
      </el-col>
    </el-row>

    <el-row :gutter="16" class="table-row">
      <el-col :span="14">
        <el-card shadow="never">
          <template #header>角色权限矩阵（静态预留）</template>
          <el-table :data="roleMatrix" stripe>
            <el-table-column prop="role" label="角色" width="160" />
            <el-table-column prop="menus" label="菜单访问范围" />
            <el-table-column prop="actions" label="按钮操作权限" />
          </el-table>
        </el-card>
      </el-col>
      <el-col :span="10">
        <el-card shadow="never">
          <template #header>敏感操作审计日志（静态预留）</template>
          <el-table :data="auditLogs" stripe>
            <el-table-column prop="time" label="时间" width="160" />
            <el-table-column prop="operator" label="操作人" width="120" />
            <el-table-column prop="action" label="行为" />
          </el-table>
        </el-card>
      </el-col>
    </el-row>
  </div>
</template>

<script setup lang="ts">
const roleMatrix = [
  {
    role: 'DOCTOR',
    menus: '工单处理 / 问诊订单',
    actions: '处理工单、查看病历摘要',
  },
  {
    role: 'PHARMACIST',
    menus: '药品管理 / 库存预警',
    actions: '审核上架、更新库存阈值',
  },
  {
    role: 'OPS',
    menus: '运营看板 / 角色权限',
    actions: '导出报表、配置菜单权限',
  },
]

const auditLogs = [
  {
    time: '2026-03-01 09:45',
    operator: 'ops_admin',
    action: '修改药品价格权限',
  },
  {
    time: '2026-03-01 10:30',
    operator: 'sys_admin',
    action: '冻结异常账户 U3092',
  },
]
</script>

<style scoped>
.page {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.page-header h2 {
  margin: 0;
}

.page-header p {
  margin: 8px 0 0;
  color: #6b7280;
}

.metric-title {
  font-size: 14px;
  color: #6b7280;
}

.metric-value {
  margin-top: 10px;
  font-size: 28px;
  font-weight: 700;
  color: #111827;
}

.metric-desc {
  margin-top: 8px;
  font-size: 12px;
  color: #94a3b8;
}

.warning {
  color: #dc2626;
}

.table-row {
  margin: 0;
}
</style>
