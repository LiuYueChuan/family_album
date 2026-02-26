import React, { useState, useEffect } from 'react';
import {
  View,
  Text,
  StyleSheet,
  TouchableOpacity,
  ScrollView,
  Alert,
} from 'react-native';
import Icon from 'react-native-vector-icons/MaterialCommunityIcons';
import { sendRemoteCommand, getDeviceStatus } from '../services/api';

export default function RemoteControlScreen() {
  const [deviceStatus, setDeviceStatus] = useState(null);
  const [loading, setLoading] = useState(false);
  
  const deviceId = 'tv_living_room'; // TV设备ID

  useEffect(() => {
    checkDeviceStatus();
    const interval = setInterval(checkDeviceStatus, 5000);
    return () => clearInterval(interval);
  }, []);

  const checkDeviceStatus = async () => {
    try {
      const status = await getDeviceStatus(deviceId);
      setDeviceStatus(status);
    } catch (error) {
      console.log('获取设备状态失败:', error);
    }
  };

  const sendCommand = async (action) => {
    setLoading(true);
    try {
      await sendRemoteCommand(deviceId, action);
      Alert.alert('成功', '指令已发送');
    } catch (error) {
      Alert.alert('失败', '发送指令失败');
    } finally {
      setLoading(false);
    }
  };

  const controlButtons = [
    { icon: 'home', label: '返回首页', action: 'home', color: '#FF6B6B' },
    { icon: 'chevron-left', label: '上一张', action: 'prev', color: '#4ECDC4' },
    { icon: 'chevron-right', label: '下一张', action: 'next', color: '#4ECDC4' },
    { icon: 'pause', label: '暂停', action: 'pause', color: '#FFE66D' },
    { icon: 'play', label: '播放', action: 'play', color: '#95E1D3' },
    { icon: 'volume-plus', label: '音量+', action: 'volume_up', color: '#F38181' },
    { icon: 'volume-minus', label: '音量-', action: 'volume_down', color: '#F38181' },
  ];

  return (
    <ScrollView style={styles.container}>
      {/* 设备状态 */}
      <View style={styles.statusCard}>
        <Icon 
          name="television" 
          size={48} 
          color={deviceStatus?.online ? '#4ECDC4' : '#FF6B6B'} 
        />
        <Text style={styles.statusTitle}>客厅电视</Text>
        <Text style={[
          styles.statusText,
          { color: deviceStatus?.online ? '#4ECDC4' : '#FF6B6B' }
        ]}>
          {deviceStatus?.online ? '在线' : '离线'}
        </Text>
      </View>

      {/* 控制按钮 */}
      <View style={styles.controlContainer}>
        <Text style={styles.sectionTitle}>远程控制</Text>
        <View style={styles.buttonGrid}>
          {controlButtons.map((btn, index) => (
            <TouchableOpacity
              key={index}
              style={[styles.controlButton, { backgroundColor: btn.color }]}
              onPress={() => sendCommand(btn.action)}
              disabled={loading || !deviceStatus?.online}
            >
              <Icon name={btn.icon} size={32} color="#fff" />
              <Text style={styles.buttonLabel}>{btn.label}</Text>
            </TouchableOpacity>
          ))}
        </View>
      </View>

      {/* 使用说明 */}
        <View style={styles.tipsCard}>
        <Text style={styles.tipsTitle}>使用说明</Text>
        <Text style={styles.tipsText}>
          1. 确保老人端的TV应用已打开{'\n'}
          2. 点击上方按钮即可远程控制{'\n'}
          3. 老人无需任何操作，自动响应
        </Text>
      </View>
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#f5f5f5',
  },
  statusCard: {
    backgroundColor: '#fff',
    margin: 15,
    padding: 30,
    borderRadius: 20,
    alignItems: 'center',
    elevation: 3,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.1,
    shadowRadius: 3,
  },
  statusTitle: {
    fontSize: 24,
    fontWeight: 'bold',
    marginTop: 15,
    color: '#333',
  },
  statusText: {
    fontSize: 16,
    marginTop: 5,
  },
  controlContainer: {
    backgroundColor: '#fff',
    margin: 15,
    marginTop: 0,
    padding: 20,
    borderRadius: 20,
    elevation: 3,
  },
  sectionTitle: {
    fontSize: 20,
    fontWeight: 'bold',
    marginBottom: 20,
    color: '#333',
  },
  buttonGrid: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    justifyContent: 'space-between',
  },
  controlButton: {
    width: '30%',
    aspectRatio: 1,
    borderRadius: 15,
    justifyContent: 'center',
    alignItems: 'center',
    marginBottom: 15,
    elevation: 3,
  },
  buttonLabel: {
    color: '#fff',
    fontSize: 12,
    marginTop: 5,
    fontWeight: '600',
  },
  tipsCard: {
    backgroundColor: '#fff',
    margin: 15,
    marginTop: 0,
    padding: 20,
    borderRadius: 20,
    marginBottom: 30,
  },
  tipsTitle: {
    fontSize: 18,
    fontWeight: 'bold',
    marginBottom: 10,
    color: '#333',
  },
  tipsText: {
    fontSize: 14,
    color: '#666',
    lineHeight: 22,
  },
});
