package com.familyalbum.album.service;

import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

@Slf4j
@Service
public class RemoteAssistService {
    
    // 设备在线状态
    private final Map<String, DeviceInfo> devices = new ConcurrentHashMap<>();
    
    // 待执行指令队列
    private final Map<String, String> pendingCommands = new ConcurrentHashMap<>();
    
    /**
     * 注册设备
     */
    public void registerDevice(String deviceId, String deviceType) {
        DeviceInfo info = new DeviceInfo();
        info.setDeviceId(deviceId);
        info.setDeviceType(deviceType);
        info.setOnline(true);
        info.setLastHeartbeat(System.currentTimeMillis());
        
        devices.put(deviceId, info);
        log.info("设备注册成功: {}, 类型: {}", deviceId, deviceType);
    }
    
    /**
     * 发送控制指令
     */
    public void sendCommand(String deviceId, String action) {
        // 支持的指令：next(下一张), prev(上一张), pause(暂停), play(播放), 
        // volume_up(音量+), volume_down(音量-), home(返回首页)
        pendingCommands.put(deviceId, action);
        log.info("发送指令到设备 {}: {}", deviceId, action);
    }
    
    /**
     * TV端轮询获取指令
     */
    public String getPendingCommand(String deviceId) {
        return pendingCommands.remove(deviceId);
    }
    
    /**
     * TV端心跳上报
     */
    public void heartbeat(String deviceId) {
        DeviceInfo info = devices.get(deviceId);
        if (info != null) {
            info.setLastHeartbeat(System.currentTimeMillis());
            info.setOnline(true);
        }
    }
    
    /**
     * 获取设备状态
     */
    public Map<String, Object> getDeviceStatus(String deviceId) {
        DeviceInfo info = devices.get(deviceId);
        if (info == null) {
            return Map.of("online", false);
        }
        
        // 检查心跳超时（5分钟）
        long timeout = 5 * 60 * 1000;
        boolean online = System.currentTimeMillis() - info.getLastHeartbeat() < timeout;
        info.setOnline(online);
        
        return Map.of(
            "deviceId", info.getDeviceId(),
            "deviceType", info.getDeviceType(),
            "online", online,
            "lastHeartbeat", info.getLastHeartbeat()
        );
    }
    
    /**
     * 设备信息内部类
     */
    public static class DeviceInfo {
        private String deviceId;
        private String deviceType;
        private boolean online;
        private long lastHeartbeat;
        
        // Getters and Setters
        public String getDeviceId() { return deviceId; }
        public void setDeviceId(String deviceId) { this.deviceId = deviceId; }
        public String getDeviceType() { return deviceType; }
        public void setDeviceType(String deviceType) { this.deviceType = deviceType; }
        public boolean isOnline() { return online; }
        public void setOnline(boolean online) { this.online = online; }
        public long getLastHeartbeat() { return lastHeartbeat; }
        public void setLastHeartbeat(long lastHeartbeat) { this.lastHeartbeat = lastHeartbeat; }
    }
}
