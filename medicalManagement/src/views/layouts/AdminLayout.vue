<script setup lang="ts">
import {
  DataAnalysis,
  FirstAidKit,
  Histogram,
  Service,
  Setting,
  UserFilled,
  Avatar,
  Document,
  SwitchButton,
} from '@element-plus/icons-vue'
import { useRoute, useRouter } from 'vue-router'
import { useUserStore } from '@/stores/user'
import { ElMessageBox, ElMessage } from 'element-plus'

const router = useRouter()
const route = useRoute()
const userStore = useUserStore()

const handleSelect = (path: string) => {
  if (path !== route.path) {
    router.push(path)
  }
}

const handleLogout = async () => {
  try {
    await ElMessageBox.confirm('确定退出登录吗？', '提示', {
      confirmButtonText: '确定',
      cancelButtonText: '取消',
      type: 'warning',
    })
    userStore.logout()
    ElMessage.success('已退出登录')
    router.push('/login')
  } catch {
    // 取消退出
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

        <el-sub-menu index="user-management">
          <template #title>
            <el-icon><Avatar /></el-icon>
            <span>人员管理</span>
          </template>
          <el-menu-item index="/admin/doctor/review">医生认证审核</el-menu-item>
          <el-menu-item index="/admin/doctor/list">医生管理</el-menu-item>
        </el-sub-menu>

        <el-sub-menu index="content-management">
          <template #title>
            <el-icon><Document /></el-icon>
            <span>内容管理</span>
          </template>
          <el-menu-item index="/admin/article/management">文章管理</el-menu-item>
        </el-sub-menu>

        <el-sub-menu index="medicine-resource">
          <template #title>
            <el-icon><FirstAidKit /></el-icon>
            <span>医药资源</span>
          </template>
          <el-menu-item index="/admin/medicine/center">药品信息与库存管理</el-menu-item>
          <el-menu-item index="/admin/medicine/stock-flow">药品出库与入库</el-menu-item>
          <el-menu-item index="/admin/medicine/shipping">药品发货</el-menu-item>
        </el-sub-menu>

        <el-sub-menu index="order-management">
          <template #title>
            <el-icon><Histogram /></el-icon>
            <span>订单管理</span>
          </template>
          <el-menu-item index="/admin/order/cancel-review">订单取消审核</el-menu-item>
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

    <el-container class="admin-content">
      <el-header class="admin-header">
        <div class="header-title">Medical-Health App 管理后台</div>
        <div class="header-user">
          <el-icon><UserFilled /></el-icon>
          <span>{{ userStore.userInfo?.username || '管理员' }}</span>
          <el-button
            type="danger"
            :icon="SwitchButton"
            circle
            size="small"
            @click="handleLogout"
            style="margin-left: 12px"
            title="退出登录"
          />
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
  background: #f5f7fa;
}

.admin-sidebar {
  position: fixed;
  top: 0;
  left: 0;
  bottom: 0;
  width: 240px !important;
  background: #0f1e35;
  color: #fff;
  overflow-y: auto;
  z-index: 1000;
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
  min-height: calc(100vh - 84px);
}

.admin-content {
  margin-left: 240px;
  width: calc(100% - 240px);
  min-height: 100vh;
  height: 100vh;
  display: flex;
  flex-direction: column;
}

.admin-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  background: #fff;
  border-bottom: 1px solid #e4e7ed;
  flex-shrink: 0;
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
  flex: 1;
  overflow-y: auto;
  background: #f5f7fa;
  padding: 20px;
}

@media (max-width: 992px) {
  .admin-layout {
    flex-direction: column;
  }

  .admin-sidebar {
    position: static;
    width: 100% !important;
    height: auto;
  }

  .sidebar-menu {
    min-height: 0;
  }

  .admin-content {
    margin-left: 0;
    width: 100%;
    min-height: auto;
    height: auto;
  }

  .admin-main {
    overflow: visible;
  }
}
</style>
