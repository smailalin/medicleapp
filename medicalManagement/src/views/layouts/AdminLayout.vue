<script setup lang="ts">
import {
  DataAnalysis,
  FirstAidKit,
  Histogram,
  Service,
  Setting,
  UserFilled,
} from '@element-plus/icons-vue'
import { useRoute, useRouter } from 'vue-router'

const router = useRouter()
const route = useRoute()

const handleSelect = (path: string) => {
  if (path !== route.path) {
    router.push(path)
  }
}
</script>

<template>
  <el-container class="admin-layout">
    <el-aside width="240px" class="admin-sidebar">
      <div class="brand">
        <div class="brand-title">Medical-Health</div>
        <div class="brand-subtitle">后台管理系统</div>
      </div>

      <el-menu
        class="sidebar-menu"
        :default-active="route.path"
        background-color="#0f1e35"
        text-color="#d8e5ff"
        active-text-color="#ffffff"
        @select="handleSelect"
      >
        <el-menu-item index="/admin/dashboard">
          <el-icon><DataAnalysis /></el-icon>
          <span>运营看板</span>
        </el-menu-item>

        <el-sub-menu index="customer-service">
          <template #title>
            <el-icon><Service /></el-icon>
            <span>客户服务</span>
          </template>
          <el-menu-item index="/admin/service/tickets">智能客服工单</el-menu-item>
        </el-sub-menu>

        <el-sub-menu index="medicine-resource">
          <template #title>
            <el-icon><FirstAidKit /></el-icon>
            <span>医药资源</span>
          </template>
          <el-menu-item index="/admin/medicine/center">药品信息与库存管理</el-menu-item>
        </el-sub-menu>

        <el-sub-menu index="system-settings">
          <template #title>
            <el-icon><Setting /></el-icon>
            <span>系统设置</span>
          </template>
          <el-menu-item index="/admin/system/roles">角色权限</el-menu-item>
        </el-sub-menu>

        <el-menu-item disabled>
          <el-icon><Histogram /></el-icon>
          <span>更多功能预留</span>
        </el-menu-item>
      </el-menu>
    </el-aside>

    <el-container>
      <el-header class="admin-header">
        <div class="header-title">Medical-Health App 管理后台</div>
        <div class="header-user">
          <el-icon><UserFilled /></el-icon>
          <span>管理员</span>
        </div>
      </el-header>
      <el-main class="admin-main">
        <router-view />
      </el-main>
    </el-container>
  </el-container>
</template>

<style scoped>
.admin-layout {
  min-height: 100vh;
}

.admin-sidebar {
  background: #0f1e35;
  color: #fff;
}

.brand {
  padding: 20px 18px;
  border-bottom: 1px solid rgba(216, 229, 255, 0.2);
}

.brand-title {
  font-size: 20px;
  font-weight: 700;
  color: #fff;
}

.brand-subtitle {
  margin-top: 6px;
  font-size: 13px;
  color: #9cb8ea;
}

.sidebar-menu {
  border-right: none;
}

.admin-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  background: #fff;
  border-bottom: 1px solid #e4e7ed;
}

.header-title {
  font-size: 18px;
  font-weight: 600;
  color: #1f2d3d;
}

.header-user {
  display: flex;
  align-items: center;
  gap: 6px;
  color: #4e5969;
}

.admin-main {
  background: #f5f7fa;
  padding: 20px;
}
</style>
