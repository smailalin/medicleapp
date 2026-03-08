<template>
  <van-dialog
    :show="show"
    :title="isEdit ? '编辑用户信息' : '新增用户信息'"
    show-cancel-button
    @confirm="onConfirm"
    @cancel="onCancel"
  >
    <van-form ref="formRef">
      <van-cell-group inset>
        <van-field
          v-model="userFrom.real_name"
          name="姓名"
          label="姓名"
          placeholder="请输入姓名"
          :rules="patientFormRules.name"
        />
        <van-field
          v-model="userFrom.id_card"
          type="text"
          name="身份证"
          label="身份证"
          placeholder="请输入身份证"
          :rules="isEdit ? [] : patientFormRules.userId"
          :disabled="isEdit"
        />
        <van-field
          v-model="genderText"
          name="性别"
          label="性别"
          placeholder="请选择性别"
          readonly
          @click="showGender = true"
          :rules="patientFormRules.gender"
        />
        <!-- 添加出生年月日选择器，点击后才展开 -->
        <van-field
          v-model="userFrom.birthday"
          label="出生日期"
          placeholder="请选择出生日期"
          readonly
          @click="showDatePicker = true"
          :rules="patientFormRules.birthDate"
        />
      </van-cell-group>
    </van-form>
  </van-dialog>

  <!-- 性别弹窗选择器 -->
  <van-popup v-model:show="showGender" position="bottom" round>
    <van-picker
      :columns="genderColumns"
      :title="isEdit ? '修改性别' : '选择性别'"
      @confirm="onGenderConfirm"
      @cancel="showGender = false"
    />
  </van-popup>

  <!-- 独立的时间选择器弹窗 -->
  <van-popup v-model:show="showDatePicker" position="bottom" round>
    <van-date-picker
      v-model="currentDate"
      type="date"
      :title="isEdit ? '修改出生日期' : '选择出生日期'"
      :min-date="minDate"
      :max-date="maxDate"
      @confirm="onDateConfirm"
      @cancel="showDatePicker = false"
    />
  </van-popup>
</template>

<script setup lang="ts">
import { ref, reactive, computed, watch } from 'vue'
import { useUserStore } from '@/stores'
import { patientFormRules } from '@/utils/rules'
import type { FormInstance } from 'vant'
import { showFailToast } from 'vant'
const userStore = useUserStore()
const formRef = ref<FormInstance>()
const showDatePicker = ref(false) // 控制日期选择器弹窗
const showGender = ref(false) // 控制性别选择器弹窗
// 接收父组件的参数
// 控制弹窗显示
const props = withDefaults(
  defineProps<{
    isShow: boolean
    isEdit?: boolean
    userData?: any
  }>(),
  {
    isEdit: false,
    userData: () => ({}),
  },
)
const emit = defineEmits<{
  (e: 'update:isShow', value: boolean): void
}>()
const show = computed(() => props.isShow)
const isEdit = computed(() => props.isEdit)

const userFrom = reactive({
  real_name: '',
  id_card: '',
  gender: '',
  birthday: '', // 存储格式化后的日期字符串
})

// 性别选项配置
const genderColumns = [
  { text: '男', value: '1' },
  { text: '女', value: '2' },
]

// 性别显示文本（用于输入框显示）
const genderText = computed(() => {
  const gender = genderColumns.find((item) => item.value === userFrom.gender)
  return gender ? gender.text : ''
})

// 性别选择确认回调
function onGenderConfirm({ selectedOptions }: any) {
  userFrom.gender = selectedOptions[0].value
  showGender.value = false
}

// 监听userData变化，实现数据回显
watch(
  () => props.userData,
  (newVal) => {
    if (props.isEdit && newVal) {
      userFrom.real_name = newVal.real_name || ''
      userFrom.id_card = newVal.id_card || ''
      userFrom.gender = newVal.gender || ''
      // 后端已经返回格式化好的日期字符串 (YYYY-MM-DD)
      userFrom.birthday = newVal.birthday || ''
      // 如果有出生日期，更新日期选择器的值
      if (newVal.birthday) {
        const [year, month, day] = newVal.birthday.split('-')
        currentDate.value = [year, month, day]
      }
    } else {
      // 新增时清空表单
      userFrom.real_name = ''
      userFrom.id_card = ''
      userFrom.gender = ''
      userFrom.birthday = ''
    }
  },
  { immediate: true },
)

// 设置日期选择范围
const minDate = new Date(1900, 0, 1)
const maxDate = new Date()
// 日期选择确认回调
function onDateConfirm({ selectedValues }: { selectedValues: string[] }) {
  console.log('选择的日期:', selectedValues)
  // 将选择的日期保存到 userFrom 中，格式为 YYYY-MM-DD
  userFrom.birthday = `${selectedValues[0]}-${selectedValues[1]}-${selectedValues[2]}`
  showDatePicker.value = false // 关闭日期选择器弹窗
}

// 日期选择器的当前值
const currentDate = ref(['2000', '01', '01'])
async function onConfirm() {
  // 表单验证
  if (!userFrom.real_name) return showFailToast('请输入姓名')
  if (!userFrom.id_card) return showFailToast('请输入身份证')
  if (!userFrom.gender) return showFailToast('请输入性别')
  if (!userFrom.birthday) return showFailToast('请选择出生日期')
  try {
    // 先进行表单验证
    await formRef.value?.validate()

    // 验证通过后根据 isEdit 判断是新增还是编辑
    if (isEdit.value) {
      // 编辑模式：调用更新接口
      const updateData = {
        id: props.userData.id, // 需要传递用户ID
        ...userFrom,
      }
      const res = await userStore.upFamilyFiles(updateData)
      console.log(res)
    } else {
      // 新增模式：调用新增接口
      await userStore.addFamilyFiles(userFrom)
    }

    // 清空表单
    userFrom.real_name = ''
    userFrom.id_card = ''
    userFrom.gender = ''
    userFrom.birthday = ''
    // 成功后关闭弹窗
    emit('update:isShow', false)
  } catch (error) {
    // 验证失败会自动显示错误信息，不需要手动 showFailToast
    console.error('表单验证失败:', error)
  }
}
function onCancel() {
  // 取消按钮点击时的逻辑
  console.log('取消按钮被点击')
  emit('update:isShow', false)
}
</script>
<style></style>
