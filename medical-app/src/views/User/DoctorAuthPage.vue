<template>
  <div class="doctor-auth-page">
    <cp-nav-bar htitle="医生认证" />

    <div v-if="loading" class="loading-container">
      <van-loading type="spinner" />
    </div>

    <div v-else-if="authInfo && authInfo.status === 0" class="status-container">
      <van-empty image="search" description="您的申请正在审核中，请耐心等待" />
      <van-cell-group inset>
        <van-cell title="真实姓名" :value="authInfo.real_name" />
        <van-cell title="医院名称" :value="authInfo.hospital_name" />
        <van-cell title="科室" :value="authInfo.department" />
        <van-cell title="职称" :value="authInfo.title" />
      </van-cell-group>
    </div>

    <div v-else-if="authInfo && authInfo.status === 1" class="status-container">
      <van-empty :image="doctorAvatar" description="认证成功！您已成为医生" />
      <van-button type="primary" block @click="$router.push('/user')">返回个人中心</van-button>
    </div>

    <div v-else class="form-container">
      <div v-if="authInfo && authInfo.status === 2" class="reject-reason">
        <van-notice-bar wrapable :scrollable="false" text="您的申请已被拒绝。原因：" />
        <div class="reason-text">{{ authInfo.admin_reason }}</div>
      </div>

      <van-form @submit="onSubmit">
        <van-cell-group inset>
          <van-field
            v-model="formData.real_name"
            name="real_name"
            label="真实姓名"
            placeholder="请输入您的真实姓名"
            :rules="[{ required: true, message: '请输入真实姓名' }]"
          />
          <van-field
            v-model="formData.hospital_name"
            name="hospital_name"
            label="医院名称"
            placeholder="请输入您所在的医院"
            :rules="[{ required: true, message: '请输入医院名称' }]"
          />
          <van-field
            v-model="formData.department"
            name="department"
            label="科室"
            placeholder="请输入您所在的科室"
            :rules="[{ required: true, message: '请输入科室' }]"
          />
          <van-field
            v-model="formData.title"
            name="title"
            label="职称"
            placeholder="请输入您的职称 (如：主任医师)"
            :rules="[{ required: true, message: '请输入职称' }]"
          />
          <van-field name="certificate" label="资格证书">
            <template #input>
              <van-uploader
                v-model="fileList"
                :max-count="1"
                :after-read="afterRead"
                :before-delete="onDelete"
              />
            </template>
          </van-field>
        </van-cell-group>
        <div style="margin: 16px;">
          <van-button round block type="primary" native-type="submit" :loading="submitting">
            提交申请
          </van-button>
        </div>
      </van-form>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted } from 'vue';
import { showToast, showNotify } from 'vant';
import { submitDoctorAuth, getDoctorAuthStatus } from '@/api/user/doctor-auth';
import doctorAvatar from '@/assets/avatar-doctor.svg';

const loading = ref(true);
const submitting = ref(false);
const authInfo = ref<any>(null);
const fileList = ref<any[]>([]);

const formData = ref({
  real_name: '',
  hospital_name: '',
  department: '',
  title: '',
});

onMounted(async () => {
  try {
    const res = await getDoctorAuthStatus();
    if (res && res.data) {
      authInfo.value = res.data;
      // 如果是被拒绝的状态，可以重新填写
      if (authInfo.value.status === 2) {
        formData.value.real_name = authInfo.value.real_name;
        formData.value.hospital_name = authInfo.value.hospital_name;
        formData.value.department = authInfo.value.department;
        formData.value.title = authInfo.value.title;
      }
    }
  } catch (err) {
    console.error(err);
  } finally {
    loading.value = false;
  }
});

const afterRead = () => {
  // van-uploader handles the file list automatically
};

const onDelete = () => {
  fileList.value = [];
  return true;
};

const onSubmit = async () => {
  if (fileList.value.length === 0) {
    showNotify({ type: 'warning', message: '请上传资格证书图片' });
    return;
  }

  submitting.value = true;
  const data = new FormData();
  data.append('real_name', formData.value.real_name);
  data.append('hospital_name', formData.value.hospital_name);
  data.append('department', formData.value.department);
  data.append('title', formData.value.title);
  data.append('certificate', fileList.value[0].file);

  try {
    const res = await submitDoctorAuth(data);
    if (res && res.code === 200) {
      showToast('提交成功');
      // 重新获取状态
      const statusRes = await getDoctorAuthStatus();
      if (statusRes && statusRes.data) {
        authInfo.value = statusRes.data;
      }
    } else {
      showNotify({ type: 'danger', message: res?.message || '提交失败' });
    }
  } catch (err: any) {
    console.error(err);
    const msg = err.response?.data?.message || '提交失败，请稍后重试';
    showNotify({ type: 'danger', message: msg });
  } finally {
    submitting.value = false;
  }
};
</script>

<style scoped lang="less">
.doctor-auth-page {
  min-height: 100vh;
  background-color: #f7f8fa;
}

.loading-container {
  display: flex;
  justify-content: center;
  align-items: center;
  height: 200px;
}

.status-container {
  padding-top: 20px;
}

.form-container {
  padding-top: 10px;
}

.reject-reason {
  margin: 10px 16px;
  background-color: #fff;
  border-radius: 8px;
  overflow: hidden;
  .reason-text {
    padding: 10px 16px;
    color: #ee0a24;
    font-size: 14px;
  }
}
</style>
