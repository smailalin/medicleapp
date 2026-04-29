<template>
  <cp-nav-bar htitle="地址管理"></cp-nav-bar>

  <div class="list" v-if="addressList.length !== 0">
    <div
      class="item"
      v-for="item in addressList"
      :key="item.id"
      :class="{ selected: active === item.id }"
      @click="selectAddress(item.id)"
    >
      <div class="info">
        <div class="user-info">
          <span class="name">{{ item.receiver_name }}</span>
          <span class="phone">{{ item.phone }}</span>
        </div>
        <div class="address-detail">
          {{ item.province }}{{ item.city }}{{ item.district }}{{ item.street_address }}
        </div>
      </div>

      <div class="action-bar">
        <div class="default-tag" v-if="item.is_default">默认地址</div>
        <!-- 占位，保持布局一致 -->
        <div v-else></div>

        <div class="actions">
          <span class="edit-btn" @click="editAddress(item.id)">
            <van-icon name="edit" /> 编辑
          </span>
          <span class="del-btn" @click="deleteUserAddress(item.id)">
            <van-icon name="delete" /> 删除
          </span>
        </div>
      </div>
    </div>
  </div>

  <div class="no-address" v-if="addressList.length == 0">暂无收货地址</div>

  <div class="add-address-btn" @click="addAddress">
    <div class="add">添加收货地址</div>
  </div>
  <cpAddadressToast
    :is-show="isShow"
    :is-edit="isEdit"
    :address-data="currentAddress"
    @update:isShow="isShow = $event"
  ></cpAddadressToast>
</template>

<script setup lang="ts">
import { ref, onMounted, computed } from 'vue'
import { useAddressStore } from '@/stores/moduls/address'
import { showConfirmDialog } from 'vant'
import cpAddadressToast from './components/cp-addadressToast.vue'
const addressStore = useAddressStore()

const isShow = ref(false)
const isEdit = ref(false)
const currentAddress = ref({}) // 当前选中的地址对象
const active = ref<string | undefined>(undefined)

const addressList = computed(() => addressStore.addressList)

const addAddress = () => {
  console.log('添加地址')
  isShow.value = true
  isEdit.value = false
  currentAddress.value = {} // 重置
}

const editAddress = (id: string) => {
  console.log(id)
  const item = addressList.value.find((item) => item.id === id)
  if (item) {
    currentAddress.value = { ...item } // 浅拷贝，避免引用修改
    isShow.value = true
    isEdit.value = true
  }
}

const deleteUserAddress = (id: string) => {
  showConfirmDialog({
    title: '是否删除该地址',
  })
    .then(() => {
      addressStore.deleteUserAddressItem(id)
    })
    .catch(() => {
      // on cancel
    })
}

const selectAddress = (id: string) => {
  active.value = id
  const item = addressList.value.find((addr) => addr.id === id)
  if (item) {
    addressStore.setCurrentAddress(item)
  }
}

onMounted(() => {
  addressStore.getUserAddressList()
  if (addressStore.currentAddress && addressStore.currentAddress.id) {
    active.value = addressStore.currentAddress.id
  }
})
</script>

<style scoped lang="less">
.list {
  padding: 15px;
  .item {
    background-color: #ffffff;
    border-radius: 12px;
    margin-bottom: 15px;
    padding: 20px;
    box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);
    border: 1px solid transparent;

    .info {
      margin-bottom: 15px;

      .user-info {
        margin-bottom: 10px;
        .name {
          font-size: 17px;
          font-weight: 600;
          color: #333;
          margin-right: 12px;
        }
        .phone {
          font-size: 15px;
          color: #666;
        }
      }

      .address-detail {
        font-size: 14px;
        color: #333;
        line-height: 1.5;
      }
    }

    .action-bar {
      border-top: 1px solid #f5f5f5;
      padding-top: 12px;
      display: flex;
      justify-content: space-between;
      align-items: center;

      .default-tag {
        font-size: 12px;
        color: #16c2a3;
        background: rgba(22, 194, 163, 0.1);
        padding: 2px 8px;
        border-radius: 4px;
      }

      .actions {
        display: flex;
        gap: 20px;
        font-size: 14px;
        color: #666;

        .edit-btn,
        .del-btn {
          display: flex;
          align-items: center;
          gap: 4px;
          cursor: pointer;

          &:active {
            opacity: 0.7;
          }
        }
      }
    }
  }
}

.selected {
  border-color: #16c2a3 !important;
  background-color: #f0fcf9 !important;
  box-shadow: 0 4px 16px rgba(22, 194, 163, 0.15) !important;
}

.no-address {
  text-align: center;
  margin: 40px 0;
  font-size: 14px;
  color: #999;
}

.add-address-btn {
  position: fixed;
  bottom: 20px;
  left: 15px;
  right: 15px;

  .add {
    height: 44px;
    background-color: #16c2a3;
    color: #fff;
    border-radius: 22px;
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 16px;
    font-weight: 500;
    box-shadow: 0 4px 12px rgba(22, 194, 163, 0.3);

    &:active {
      opacity: 0.9;
    }
  }
}
</style>
