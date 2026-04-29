<template>
  <cp-nav-bar :htitle="isChange ? '选择患者' : '家庭档案'"></cp-nav-bar>

  <div class="patient-change" v-if="isChange">
    <h3>请选择患者信息</h3>
    <p>以便医生给出更准确的治疗，信息仅医生可见</p>
  </div>
  <div class="hint">最多可添加6人</div>

  <div class="list" v-if="userFamilyFilesList.length !== 0">
    <div
      class="item"
      v-for="user in userFamilyFilesList"
      :key="user.id"
      :class="{ selected: active == user.id }"
      @click="select(user.id)"
    >
      <div class="head">
        <div class="name">{{ user.real_name || '未知姓名' }}</div>
        <p class="idCard">{{ user.id_card || '未知身份证' }}</p>
      </div>
      <div class="foot">
        <div class="gender">{{ user.gender == '1' ? '男' : '女' }}</div>
        <div class="age">{{ calculateAge(user.birthday) || '未知年龄' }}岁</div>
      </div>
      <img @click="editUser(user)" src="@/icons/user/edit.svg" alt="" class="edit" />
      <div @click="deleteUser(user)" class="delete">删除</div>
    </div>
  </div>
  <div class="nouser" v-if="userFamilyFilesList.length == 0">还没有用户，请先添加用用户</div>
  <div class="adduser">
    <div class="add" @click="addUser">
      <cp-icon name="user-add"></cp-icon>
      <div>添加患者</div>
    </div>
  </div>
  <!-- 底部按钮 -->
  <div class="patient-next" @click="next" v-if="isChange || isPrescribe">
    <van-button type="primary" round block>下一步</van-button>
  </div>
  <!-- 使用弹窗 -->
  <cpAddprofileToast
    :isShow="show"
    :isEdit="isEdit"
    :userData="currentUser"
    @update:isShow="show = $event"
  ></cpAddprofileToast>
</template>

<script setup lang="ts">
// 选择 / 新增 / 编辑患者的弹窗组件
import cpAddprofileToast from './components/cp-addprofileToast.vue'

// 工具与类型
import { ref, onMounted, computed } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { showConfirmDialog, showToast } from 'vant'
import { maskIdCard } from '@/utils/markidcard'
import { calculateAge } from '@/utils/calculateAge'
import type { userFamilyFiles } from '@/types/user'

// Store
import { useUserStore } from '@/stores'
import { useDoctorStore } from '@/stores'

// ================================
// 基础状态 & 计算属性
// ================================

const route = useRoute()
const router = useRouter()

const userStore = useUserStore()
const doctorStore = useDoctorStore()

// 当前选中的患者 id（用于列表高亮）
const active = ref<string | undefined>(undefined)
// 控制新增 / 编辑弹窗
const show = ref(false)
const isEdit = ref(false)
const currentUser = ref<any>(null)

// 家庭档案列表，额外对身份证号做脱敏处理
const userFamilyFilesList = computed(() => {
  return userStore.userFamilyFiles.map((item) => {
    return {
      ...item,
      id_card: maskIdCard(item.id_card),
    }
  }) as userFamilyFiles[]
})

// 是否处于“选择患者”模式 / “处方开药”模式
const isChange = computed(() => route.query.isChange)
const isPrescribe = computed(() => route.query.isPrescribe)

// ================================
// 生命周期：初始化默认选中患者
// ================================

onMounted(async () => {
  // 先拉取家庭档案列表
  await userStore.getFamilyFiles()

  // 仅在“选择患者”或“处方开药”场景下，才需要默认选中
  if ((isChange.value || isPrescribe.value) && userStore.userFamilyFiles.length) {
    const currentId = doctorStore.currentUserinfo?.id

    // 有上次选择的患者则优先选中，没有则使用第一个
    const targetId =
      currentId && userStore.userFamilyFiles.find((item) => item.id === currentId)?.id
        ? currentId
        : userStore.userFamilyFiles[0].id

    if (targetId) {
      active.value = targetId
      const user = userStore.userFamilyFiles.find((item) => item.id === targetId)
      if (user) {
        // 同步到 doctorStore，供后续问诊/支付使用
        doctorStore.setcurrentUserinfo(user)
      }
    }
  }
})

// ================================
// 列表项：新增 / 编辑 / 删除
// ================================

// 点击“添加患者”
function addUser() {
  show.value = true
  isEdit.value = false
  currentUser.value = null
}

// 点击“编辑”按钮
function editUser(user: any) {
  show.value = true
  isEdit.value = true
  currentUser.value = user
}

// 删除某个患者
function deleteUser(user: any) {
  showConfirmDialog({
    title: '是否删除该患者信息',
  })
    .then(() => {
      userStore.delFamilyFiles(user.id)
    })
    .catch(() => {
      // 用户取消，无需处理
    })
}

// ================================
// 选择患者 & 下一步
// ================================

// 点击列表选择患者
function select(id?: string) {
  if (!id) return

  // 本页高亮
  active.value = id

  // 在“选择患者/处方开药”模式下，同时把当前患者同步到 doctorStore
  if (isChange.value || isPrescribe.value) {
    const user = userStore.userFamilyFiles.find((item) => item.id === id)
    if (!user) {
      showToast('未找到该患者信息')
      return
    }
    doctorStore.setcurrentUserinfo(user)
  }
}

// 底部“下一步”按钮
function next() {
  // 非选择场景（仅查看家庭档案）不处理
  if (!isChange.value && !isPrescribe.value) return

  // 没有任何档案
  if (!userFamilyFilesList.value.length) {
    showToast('请先添加患者信息')
    return
  }

  // 没点过列表时，默认选中第一个
  if (!active.value) {
    const firstId = userFamilyFilesList.value[0].id
    select(firstId)
  }

  // 仍然没有同步到 doctorStore，说明选中失败
  if (!doctorStore.currentUserinfo || !doctorStore.currentUserinfo.id) {
    showToast('请选择患者')
    return
  }

  // 根据不同入口跳转到对应页面
  if (isPrescribe.value) {
    router.replace({ name: 'prescriberoom' })
  } else if (isChange.value) {
    router.push({ name: 'pay' })
  }
}
</script>

<style scoped lang="less">
.patient-change {
  padding: 15px;
  > h3 {
    font-weight: 600;
    margin-bottom: 5px;
    font-size: 18px;
    color: #333;
  }
  > p {
    color: var(--cp-text3);
    font-size: 14px;
  }
}
.hint {
  margin: 15px;
  font-size: 13px;
  color: #999;
}
.list {
  padding: 0 15px;
  .item {
    position: relative;
    background-color: #ffffff;
    border-radius: 12px;
    margin-bottom: 15px;
    padding: 20px;
    box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);
    transition: all 0.3s;
    border: 1px solid transparent;
    display: flex;
    flex-direction: column;
    justify-content: center;

    .head {
      display: flex;
      align-items: center;
      margin-bottom: 12px;

      .name {
        font-size: 17px;
        font-weight: 600;
        color: #333;
        margin-right: 12px;
        max-width: 140px;
        overflow: hidden;
        text-overflow: ellipsis;
        white-space: nowrap;
      }
      .idCard {
        font-size: 14px;
        color: #999;
        font-family: monospace; // Make ID card look more technical
      }
    }

    .foot {
      display: flex;
      align-items: center;
      color: #666;
      font-size: 14px;
      gap: 20px;

      .gender {
        color: #666;
      }
    }

    // Edit icon styling
    .edit {
      position: absolute;
      width: 20px;
      height: 20px;
      right: 20px;
      top: 20px;
      cursor: pointer;
      opacity: 0.7;
      transition: opacity 0.2s;
      &:hover {
        opacity: 1;
      }
    }

    // Delete tag styling
    .delete {
      position: absolute;
      right: 20px;
      bottom: 20px;
      color: #ff4d4f;
      background-color: rgba(255, 77, 79, 0.1);
      padding: 4px 12px;
      font-size: 12px;
      border-radius: 12px;
      cursor: pointer;
      transition: background-color 0.2s;

      &:active {
        background-color: rgba(255, 77, 79, 0.2);
      }
    }
  }
}

.nouser {
  text-align: center;
  margin: 40px 0;
  font-size: 14px;
  color: #999;
}

.adduser {
  margin: 20px 15px;
  background-color: #ffffff;
  border-radius: 12px;
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);
  text-align: center;
  overflow: hidden;
  cursor: pointer;

  .add {
    padding: 20px;
    color: #16c2a3;
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    gap: 8px;
    font-size: 16px;
    font-weight: 500;

    // Icon size adjustment if needed, assuming cp-icon inherits or has size
    :deep(.cp-icon) {
      font-size: 24px;
    }
  }

  &:active {
    background-color: #f9f9f9;
  }
}

.selected {
  border-color: #16c2a3 !important;
  background-color: #f0fcf9 !important;
  box-shadow: 0 4px 16px rgba(22, 194, 163, 0.15) !important;

  .head .name {
    color: #16c2a3;
  }
}

.patient-next {
  padding: 15px;
  background-color: #fff;
  position: fixed;
  left: 0;
  bottom: 0;
  width: 100%;
  height: 80px;
  box-sizing: border-box;
  box-shadow: 0 -2px 10px rgba(0, 0, 0, 0.05); // Add shadow to bottom bar
}
</style>
