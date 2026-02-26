import axios from 'axios';

// API 基础地址（需要替换为实际服务器地址）
const API_BASE_URL = 'http://localhost:8080';

const api = axios.create({
  baseURL: API_BASE_URL,
  timeout: 30000,
  headers: {
    'Content-Type': 'application/json',
  },
});

// 获取照片列表
export const getPhotos = async () => {
  try {
    const response = await api.get('/album/photos');
    return response.data.data || [];
  } catch (error) {
    throw new Error(error.response?.data?.message || '获取照片失败');
  }
};

// 上传照片
export const uploadPhoto = async (imageUri, uploader, description) => {
  const formData = new FormData();
  
  // 获取文件名和类型
  const filename = imageUri.split('/').pop();
  const match = /\.([^.]+)$/.exec(filename);
  const type = match ? `image/${match[1]}` : 'image/jpeg';
  
  formData.append('file', {
    uri: imageUri,
    name: filename,
    type,
  });
  formData.append('uploader', uploader);
  formData.append('description', description || '');
  
  try {
    const response = await api.post('/album/photos/upload', formData, {
      headers: {
        'Content-Type': 'multipart/form-data',
      },
    });
    return response.data;
  } catch (error) {
    throw new Error(error.response?.data?.message || '上传失败');
  }
};

// 删除照片
export const deletePhoto = async (id) => {
  try {
    const response = await api.delete(`/album/photos/${id}`);
    return response.data;
  } catch (error) {
    throw new Error(error.response?.data?.message || '删除失败');
  }
};

// 获取语音留言列表
export const getVoiceMessages = async () => {
  try {
    const response = await api.get('/album/voice-messages');
    return response.data.data || [];
  } catch (error) {
    throw new Error(error.response?.data?.message || '获取留言失败');
  }
};

export default api;
