<template>
  <div class="consult-prescribe-page">
    <cp-nav-bar htitle="在线开药"></cp-nav-bar>
    <!-- 顶部搜索 -->
    <div class="search-bar">
      <van-search v-model="searchValue" placeholder="搜索药品" show-action shape="round">
        <template #action>
          <div @click="onSearch">搜索</div>
        </template>
      </van-search>
    </div>

    <!-- 药品列表 -->
    <div class="medicine-list">
      <van-list
        v-model:loading="loading"
        :finished="finished"
        finished-text="没有更多了"
        @load="onLoad"
      >
        <div
          v-for="item in medicineStore.medicineList"
          :key="item.id"
          class="medicine-item van-hairline--bottom"
        >
          <lazy-component>
            <img v-lazy="item.image_url" width="80" height="80" class="medicine-img" />
          </lazy-component>
          <div class="medicine-info">
            <div class="name-row">
              <span class="name">{{ item.name }}</span>
            </div>
            <div class="specs-row">
              <van-tag v-if="item.is_prescription" type="primary" plain class="tag">处方药</van-tag>
              <span class="specs">{{ item.specs }}</span>
            </div>
            <div class="price-row">
              <span class="price">¥ {{ item.price }}</span>
              <div class="stepper-box">
                <template v-if="item.quantity > 0">
                  <van-stepper
                    v-model="item.quantity"
                    theme="round"
                    button-size="22"
                    disable-input
                    min="0"
                    :before-change="beforeQuantityChange"
                    @change="(val) => medicineStore.updateQuantity(item.id, val)"
                  />
                </template>
                <template v-else>
                  <van-icon name="add" class="add-btn" @click="medicineStore.addMedicine(item)" />
                </template>
              </div>
            </div>
          </div>
        </div>
      </van-list>
    </div>

    <!-- 底部操作栏 -->
    <div class="bottom-bar">
      <div class="cart-box">
        <van-badge :content="medicineStore.selectedCount || ''" :show-zero="false">
          <div class="cart-icon" @click="showBottom = true">
            <van-icon
              name="shopping-cart-o"
              size="24"
              :color="medicineStore.selectedCount > 0 ? '#10C2A0' : '#ccc'"
            />
          </div>
        </van-badge>
        <div class="total-price">
          <span class="symbol">¥</span>
          <span class="amount">{{ medicineStore.totalPrice }}</span>
        </div>
      </div>
      <van-button
        type="primary"
        round
        class="submit-btn"
        :disabled="medicineStore.selectedCount === 0"
        @click="goPrescribeRoom"
      >
        申请开方
      </van-button>
    </div>
    <van-popup v-model:show="showBottom" round position="bottom">
      <div class="cart-popup">
        <div class="cart-header van-hairline--bottom">
          <span class="title">已选药品</span>
          <div class="clear" @click="medicineStore.clearCart">
            <van-icon name="delete-o" />
            <span>清空</span>
          </div>
        </div>
        <div class="cart-list">
          <div
            v-for="item in selectedMedicine"
            :key="item.id"
            class="cart-item van-hairline--bottom"
          >
            <div class="name-box">
              <div class="name">{{ item.name }}</div>
              <div class="specs">{{ item.specs }}</div>
            </div>
            <div class="price">¥ {{ item.price }}</div>
            <div class="stepper-box">
              <van-stepper
                v-model="item.quantity"
                theme="round"
                button-size="22"
                disable-input
                min="0"
                :before-change="beforeQuantityChange"
                @change="(val) => medicineStore.updateQuantity(item.id, val)"
              />
            </div>
          </div>
        </div>
        <div class="cart-footer">
          <div class="total-price">
            <span class="symbol">¥</span>
            <span class="amount">{{ medicineStore.totalPrice }}</span>
          </div>
          <van-button
            type="primary"
            round
            class="submit-btn"
            :disabled="medicineStore.selectedCount === 0"
            @click="goPrescribeRoom"
          >
            申请开方
          </van-button>
        </div>
      </div>
    </van-popup>
  </div>
</template>

<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import { useMedicineStore } from '@/stores'
import { showConfirmDialog } from 'vant'
import { useRouter } from 'vue-router'
const medicineStore = useMedicineStore()

const searchValue = ref('')
const loading = ref(false)
const finished = ref(false)
const showBottom = ref(false)
const router = useRouter()

// 选中的药品数组
const selectedMedicine = computed(() => Object.values(medicineStore.cart))

// 监听搜索词，当清空搜索框时自动重置列表
watch(searchValue, (newValue) => {
  if (!newValue) {
    onSearch()
  }
})

// 拦截数量变动，当减为0时弹出确认框
const beforeQuantityChange = (value: number) => {
  if (value === 0) {
    return new Promise<boolean>((resolve) => {
      showConfirmDialog({
        title: '提示',
        message: '是否确认移除该药品？',
      })
        .then(() => resolve(true))
        .catch(() => resolve(false))
    })
  }
  return true
}

const goPrescribeRoom = () => {
  showBottom.value = false
  router.push({
    path: '/user/patient',
    query: {
      isPrescribe: true,
    },
  })
}

const onLoad = async () => {
  await medicineStore.getMedicineList(false, searchValue.value)
  loading.value = false
  if (medicineStore.medicineList.length >= medicineStore.total) {
    finished.value = true
  }
}

const onSearch = async () => {
  finished.value = false
  loading.value = true
  await medicineStore.getMedicineList(true, searchValue.value)
  loading.value = false
  if (medicineStore.medicineList.length >= medicineStore.total) {
    finished.value = true
  }
}
</script>

<style scoped lang="less">
.consult-prescribe-page {
  padding-bottom: 80px;
  background-color: #fff;
  min-height: 100vh;
}

.search-bar {
  position: sticky;
  top: 0;
  z-index: 10;
  background-color: #fff;
}

.medicine-list {
  padding: 0 15px;
}

.medicine-item {
  display: flex;
  padding: 15px 0;

  .medicine-img {
    flex-shrink: 0;
    background-color: #f2f2f2;
  }

  .medicine-info {
    flex: 1;
    margin-left: 12px;
    display: flex;
    flex-direction: column;
    justify-content: space-between;

    .name-row {
      .name {
        font-size: 16px;
        font-weight: 500;
        color: #333;
      }
    }

    .specs-row {
      margin-top: 4px;
      display: flex;
      align-items: center;

      .tag {
        background: #10c2a0;
        border-color: #10c2a0;
        color: #fff;
        padding: 0 4px;
        margin-right: 8px;
        border-radius: 2px;
        font-size: 10px;
      }

      .specs {
        font-size: 13px;
        color: #999;
      }
    }

    .price-row {
      margin-top: 8px;
      display: flex;
      justify-content: space-between;
      align-items: center;

      .price {
        font-size: 16px;
        font-weight: bold;
        color: #eb5757;
      }

      .add-btn {
        font-size: 24px;
        color: #10c2a0;
      }
    }
  }
}

.bottom-bar {
  position: fixed;
  bottom: 0;
  left: 0;
  right: 0;
  height: 60px;
  background-color: #fff;
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 0 15px;
  box-shadow: 0 -2px 10px rgba(0, 0, 0, 0.05);

  .cart-box {
    display: flex;
    align-items: center;

    .cart-icon {
      width: 44px;
      height: 44px;
      background: #f8f8f8;
      border-radius: 50%;
      display: flex;
      justify-content: center;
      align-items: center;
      position: relative;
    }

    .total-price {
      margin-left: 12px;
      font-weight: bold;

      .symbol {
        font-size: 14px;
        color: #333;
      }

      .amount {
        font-size: 20px;
        color: #333;
        margin-left: 2px;
      }
    }
  }

  .submit-btn {
    width: 120px;
    height: 40px;
    background: #10c2a0;
    border: none;
    font-size: 16px;
  }
}

.cart-popup {
  padding: 0 15px 20px;
  background-color: #fff;
  min-height: 200px;
  max-height: 70vh;
  display: flex;
  flex-direction: column;

  .cart-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    padding: 15px 0;
    margin-bottom: 5px;

    .title {
      font-size: 16px;
      font-weight: 500;
      color: #333;
    }

    .clear {
      display: flex;
      align-items: center;
      font-size: 14px;
      color: #999;
      cursor: pointer;

      .van-icon {
        margin-right: 4px;
        font-size: 16px;
      }
    }
  }

  .cart-list {
    overflow-y: auto;
    flex: 1;
  }

  .cart-item {
    display: flex;
    align-items: center;
    padding: 15px 0;

    .name-box {
      flex: 1;
      margin-right: 10px;

      .name {
        font-size: 15px;
        color: #333;
        font-weight: 500;
      }

      .specs {
        font-size: 12px;
        color: #999;
        margin-top: 2px;
      }
    }

    .price {
      font-size: 16px;
      color: #eb5757;
      font-weight: bold;
      margin-right: 20px;
      min-width: 60px;
      text-align: right;
    }
  }

  .cart-footer {
    display: flex;
    justify-content: space-between;
    align-items: center;
    padding: 10px 0;
    margin-top: 10px;

    .total-price {
      font-weight: bold;

      .symbol {
        font-size: 14px;
        color: #333;
      }

      .amount {
        font-size: 24px;
        color: #333;
        margin-left: 2px;
      }
    }

    .submit-btn {
      width: 120px;
      height: 40px;
      background: #10c2a0;
      border: none;
      font-size: 16px;
    }
  }
}

:deep(.van-search__content) {
  background-color: #f7f8fa;
}

:deep(.van-tag--primary.van-tag--plain) {
  background-color: #10c2a0;
  color: #fff;
}

:deep(.van-stepper--round .van-stepper__plus) {
  background-color: #10c2a0;
}

:deep(.van-stepper--round .van-stepper__minus) {
  color: #10c2a0;
  border-color: #10c2a0;
}
</style>
