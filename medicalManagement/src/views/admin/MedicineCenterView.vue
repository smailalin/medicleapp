<template>
  <div class="page">
    <el-card shadow="never" class="page-header">
      <h2>药品信息与库存管理中心</h2>
      <p>覆盖药品档案、库存预警、上架审核及供应商同步的全流程管理。</p>
    </el-card>

    <el-row :gutter="16">
      <el-col :span="6">
        <el-card shadow="hover">
          <div class="metric-title">在售药品数</div>
          <div class="metric-value">1,268</div>
          <div class="metric-desc">已发布状态</div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card shadow="hover">
          <div class="metric-title">待审核药品</div>
          <div class="metric-value warning">38</div>
          <div class="metric-desc">待审核 -> 已发布</div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card shadow="hover">
          <div class="metric-title">低库存预警</div>
          <div class="metric-value warning">21</div>
          <div class="metric-desc">库存低于阈值</div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card shadow="hover">
          <div class="metric-title">供应商同步异常</div>
          <div class="metric-value">3</div>
          <div class="metric-desc">需人工复核</div>
        </el-card>
      </el-col>
    </el-row>

    <el-card shadow="never" class="table-card">
      <template #header>药品档案与库存（静态预留）</template>
      <el-table :data="medicines" stripe>
        <el-table-column prop="name" label="药品名称" width="180" />
        <el-table-column prop="spec" label="规格" width="140" />
        <el-table-column prop="usage" label="功效" />
        <el-table-column prop="stock" label="库存量" width="120" />
        <el-table-column prop="status" label="上架状态" width="120" />
        <el-table-column prop="supplier" label="供应商" width="180" />
      </el-table>
    </el-card>
  </div>
</template>

<script setup lang="ts">
const medicines = [
  {
    name: '阿莫西林胶囊',
    spec: '0.25g*24粒',
    usage: '抗菌消炎',
    stock: 320,
    status: '已发布',
    supplier: '华东医药供应链',
  },
  {
    name: '布洛芬缓释胶囊',
    spec: '0.3g*20粒',
    usage: '缓解发热疼痛',
    stock: 46,
    status: '低库存',
    supplier: '安康药业',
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

.table-card {
  margin-top: 2px;
}
</style>
