<template>
  <van-dialog
    :show="show"
    :title="isEdit ? '编辑收货地址' : '新增收货地址'"
    show-cancel-button
    @confirm="onConfirm"
    @cancel="onCancel"
  >
    <van-form ref="formRef">
      <van-cell-group inset>
        <van-field
          v-model="addressForm.receiver_name"
          name="收货人"
          label="收货人"
          placeholder="请输入收货人姓名"
          :rules="[{ required: true, message: '请填写收货人姓名' }]"
        />
        <van-field
          v-model="addressForm.phone"
          type="tel"
          name="手机号"
          label="手机号"
          placeholder="请输入手机号"
          :rules="[
            { required: true, message: '请填写手机号' },
            { pattern: /^1[3-9]\d{9}$/, message: '手机号格式错误' },
          ]"
        />
        <van-field
          v-model="regionText"
          is-link
          readonly
          name="area"
          label="地区"
          placeholder="点击选择省市区"
          @click="showArea = true"
          :rules="[{ required: true, message: '请选择所在地区' }]"
        />
        <van-popup v-model:show="showArea" position="bottom">
          <van-area :area-list="areaList" @confirm="onAreaConfirm" @cancel="showArea = false" />
        </van-popup>

        <van-field
          v-model="addressForm.street_address"
          rows="2"
          autosize
          label="详细地址"
          type="textarea"
          maxlength="50"
          placeholder="街道门牌、楼层房间号等信息"
          show-word-limit
          :rules="[{ required: true, message: '请填写详细地址' }]"
        />

        <van-field name="is_default" label="设为默认">
          <template #input>
            <van-switch v-model="isDefaultBool" size="20" />
          </template>
        </van-field>
      </van-cell-group>
    </van-form>
  </van-dialog>
</template>

<script setup lang="ts">
import { ref, reactive, computed, watch } from 'vue'
import { useAddressStore } from '@/stores'
import type { FormInstance } from 'vant'
import { areaList } from '@vant/area-data' // 需要安装 @vant/area-data
const addressStore = useAddressStore()
const formRef = ref<FormInstance>()
const showArea = ref(false)

const props = withDefaults(
  defineProps<{
    isShow: boolean
    isEdit?: boolean
    addressData?: any
  }>(),
  {
    isEdit: false,
    addressData: () => ({}),
  },
)

const emit = defineEmits<{
  (e: 'update:isShow', value: boolean): void
  (e: 'submit', value: any): void
}>()

const show = computed(() => props.isShow)
const isEdit = computed(() => props.isEdit)

const addressForm = reactive({
  id: '',
  receiver_name: '',
  phone: '',
  province: '',
  city: '',
  district: '',
  street_address: '',
  is_default: 0,
})

// 开关绑定布尔值，提交时转为 number
const isDefaultBool = computed({
  get: () => addressForm.is_default === 1,
  set: (val) => {
    addressForm.is_default = val ? 1 : 0
  },
})

// 地区显示文本
const regionText = computed(() => {
  if (addressForm.province && addressForm.city && addressForm.district) {
    return `${addressForm.province}/${addressForm.city}/${addressForm.district}`
  }
  return ''
})

const onAreaConfirm = ({ selectedOptions }: any) => {
  showArea.value = false
  addressForm.province = selectedOptions[0]?.text || ''
  addressForm.city = selectedOptions[1]?.text || ''
  addressForm.district = selectedOptions[2]?.text || ''
}

// 数据回显
// 数据回显：组件展示时再做判断
watch(
  () => props.isShow,
  (newVal) => {
    if (newVal) {
      if (props.isEdit && props.addressData) {
        // 编辑模式：回填
        const data = props.addressData
        addressForm.id = data.id || ''
        addressForm.receiver_name = data.receiver_name || ''
        addressForm.phone = data.phone || ''
        addressForm.province = data.province || ''
        addressForm.city = data.city || ''
        addressForm.district = data.district || ''
        addressForm.street_address = data.street_address || ''
        addressForm.is_default = data.is_default || 0
      } else {
        // 新增模式：重置
        addressForm.id = ''
        addressForm.receiver_name = ''
        addressForm.phone = ''
        addressForm.province = ''
        addressForm.city = ''
        addressForm.district = ''
        addressForm.street_address = ''
        addressForm.is_default = 0
      }
    }
  },
  { immediate: true },
)

async function onConfirm() {
  try {
    await formRef.value?.validate()
    if (isEdit.value) {
      addressStore.updateUserAddressItem(addressForm)
      emit('update:isShow', false)
    } else {
      // 调用新增接口
      addressStore.addUserAddress(addressForm)
      // 关闭弹窗
      emit('update:isShow', false)
    }
  } catch (error) {
    console.error('验证失败', error)
  }
}

function onCancel() {
  emit('update:isShow', false)
}
</script>
