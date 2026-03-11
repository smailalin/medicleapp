<!-- 科室选择页面：左侧主科室，右侧子科室 -->
<template>
  <div class="consult-dep-page">
    <!-- 通用导航栏 -->
    <cp-nav-bar title="选择科室" />
    <div class="wrapper">
      <!-- 左侧主科室列表 -->
      <van-sidebar v-model="active">
        <van-sidebar-item
          :title="item.name"
          v-for="item in departmentList"
          :key="item.id"
          @click="changecategory(item.id, item.name)"
        />
      </van-sidebar>
      <!-- 右侧子科室列表 -->
      <div class="sub-dep">
        <div v-for="sub in subDepartmentList" :key="sub.id" @click="changeSubDepartment(sub.name)">
          {{ sub.name }}
        </div>
      </div>
    </div>
    <div class="bottom-action">
      <van-button type="primary" block round @click="goNext">下一步</van-button>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, computed, watch, onMounted } from 'vue'
import { showNotify, showLoadingToast, closeToast } from 'vant'
import { useDepartmentStore } from '@/stores'
import { useRouter } from 'vue-router'
const router = useRouter()
// 科室相关的 Pinia 仓库
const departmentStore = useDepartmentStore()
// 左侧主科室当前选中的索引
const active = ref(0)
// 定义当前选中的科室和子科室用于保存用户选择
const selectedDepartment = ref('')
const selectedSubDepartment = ref('')
// 主科室列表（从仓库中计算获取）
const departmentList = computed(() => departmentStore.departmentList)
// 当前选中主科室下的子科室列表
const subDepartmentList = ref()
// 根据传入的主科室 id 筛选对应的子科室
function changecategory(id: string, name: string) {
  // 保存当前选中的主科室名称
  selectedDepartment.value = name
  // 每次点击根据 id 去比对子科室的 id
  subDepartmentList.value = departmentStore.subDepartmentList.filter((item) => {
    return item.department_id == id
  })
}
// 保存用户点击的子科室
function changeSubDepartment(name: string) {
  selectedSubDepartment.value = name
  console.log(selectedDepartment.value, selectedSubDepartment.value)
}
// 用户点击下一步逻辑
const goNext = () => {
  // 检查用户是否选择了科室和子科室
  if (!selectedDepartment.value || !selectedSubDepartment.value) {
    showNotify({ type: 'warning', message: '请选择科室和子科室' })
    return
  }

  // 1，保存用于选择的科室和子科室
  departmentStore.setSelectDepartment(selectedDepartment.value, selectedSubDepartment.value)
  // 2，跳转到病情描述页面
  router.push('/consult/illness')
}
// 加载科室数据
const loadDepartmentData = async () => {
  showLoadingToast({ message: '加载中...', forbidClick: true, duration: 0 })
  try {
    await Promise.all([
      departmentStore.getDepartmentList(),
      departmentStore.getsubDepartmentList()
    ])
    closeToast()
  } catch (error) {
    console.error('加载科室数据失败:', error)
    closeToast()
    showNotify({ type: 'danger', message: '加载科室数据失败' })
  }
}

// 组件挂载时加载数据
onMounted(() => {
  loadDepartmentData()
})

// 组件挂载后默认将选中科室设置为列表中的第一个科室名称
watch(
  departmentList,
  (newList) => {
    if (newList && newList.length > 0 && !selectedDepartment.value) {
      const first = newList[0]
      changecategory(first.id, first.name)
    }
  },
  { immediate: true },
)
</script>

<style scoped lang="less">
.consult-dep-page {
  background: linear-gradient(to bottom, #f8f9fa 0%, #ffffff 100%);
  height: 100vh;
  box-sizing: border-box;
  overflow: hidden;
  display: flex;
  flex-direction: column;

  .wrapper {
    flex: 1;
    overflow: hidden;
    display: flex;
    padding: 15px;
    gap: 15px;

    // 左侧主科室列表
    .van-sidebar {
      width: 120px;
      background: transparent;
      border-radius: 12px;
      overflow: hidden;

      :deep(.van-sidebar-item) {
        padding: 16px 12px;
        color: #333;
        font-size: 15px;
        font-weight: 500;
        background: #ffffff;
        margin-bottom: 8px;
        border-radius: 10px;
        transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
        border: 2px solid transparent;
        box-shadow: 0 2px 8px rgba(0, 0, 0, 0.04);

        &:hover {
          transform: translateX(4px);
          box-shadow: 0 4px 12px rgba(22, 194, 163, 0.15);
        }

        // 选中状态
        &--select {
          background: linear-gradient(135deg, #16c2a3 0%, #14b396 100%) !important;
          color: #ffffff !important;
          font-weight: 600;
          border-color: #16c2a3;
          box-shadow: 0 4px 16px rgba(22, 194, 163, 0.3);
          transform: none;

          &::before {
            display: none;
          }
        }
      }
    }

    // 右侧子科室列表容器
    .sub-dep {
      flex: 1;
      height: 100%;
      overflow-y: auto;
      padding: 8px;
      background: #ffffff;
      border-radius: 12px;
      box-shadow: 0 2px 12px rgba(0, 0, 0, 0.06);

      // 自定义滚动条
      &::-webkit-scrollbar {
        width: 6px;
      }

      &::-webkit-scrollbar-track {
        background: #f1f1f1;
        border-radius: 10px;
      }

      &::-webkit-scrollbar-thumb {
        background: #c1c1c1;
        border-radius: 10px;

        &:hover {
          background: #16c2a3;
        }
      }

      // 子科室单项
      > div {
        display: block;
        padding: 16px 20px;
        margin-bottom: 8px;
        color: #333;
        font-size: 15px;
        font-weight: 500;
        background: #f8f9fa;
        border-radius: 10px;
        transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
        border-left: 3px solid transparent;
        position: relative;
        overflow: hidden;

        // 悬停效果的背景动画
        &::before {
          content: '';
          position: absolute;
          top: 0;
          left: 0;
          width: 0;
          height: 100%;
          background: linear-gradient(
            90deg,
            rgba(22, 194, 163, 0.1) 0%,
            rgba(22, 194, 163, 0.05) 100%
          );
          transition: width 0.3s cubic-bezier(0.4, 0, 0.2, 1);
          z-index: 0;
        }

        &:hover {
          background: #ffffff;
          color: #16c2a3;
          border-left-color: #16c2a3;
          transform: translateX(4px);
          box-shadow: 0 2px 12px rgba(22, 194, 163, 0.15);

          &::before {
            width: 100%;
          }
        }

        &:active {
          transform: translateX(2px) scale(0.98);
        }

        // 确保文字在动画层之上
        & > * {
          position: relative;
          z-index: 1;
        }
      }

      // 空状态提示
      &:empty::after {
        content: '请选择科室';
        display: block;
        text-align: center;
        color: #999;
        padding: 40px;
        font-size: 14px;
      }
    }
  }

  .bottom-action {
    padding: 10px 15px 20px;
    background: #ffffff;
    box-shadow: 0 -2px 10px rgba(0, 0, 0, 0.04);

    :deep(.van-button) {
      background: linear-gradient(135deg, #16c2a3 0%, #14b396 100%);
      border: none;
    }
  }
}
</style>
