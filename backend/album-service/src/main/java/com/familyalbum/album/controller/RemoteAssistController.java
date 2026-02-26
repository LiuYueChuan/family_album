package com.familyalbum.album.controller;

import com.familyalbum.album.common.Result;
import com.familyalbum.album.service.RemoteAssistService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/album/remote")
@RequiredArgsConstructor
@CrossOrigin(origins = "*")
public class RemoteAssistController {
    
    private final RemoteAssistService remoteAssistService;
    
    /**
     * 发送远程控制指令
     */
    @PostMapping("/control")
    public Result<Void> sendControlCommand(@RequestBody Map<String, String> command) {
        String deviceId = command.get("deviceId");
        String action = command.get("action");
        
        remoteAssistService.sendCommand(deviceId, action);
        return Result.success();
    }
    
    /**
     * 获取设备状态
     */
    @GetMapping("/status/{deviceId}")
    public Result<Map<String, Object>> getDeviceStatus(@PathVariable String deviceId) {
        return Result.success(remoteAssistService.getDeviceStatus(deviceId));
    }
    
    /**
     * 注册设备
     */
    @PostMapping("/register")
    public Result<Void> registerDevice(@RequestBody Map<String, String> device) {
        String deviceId = device.get("deviceId");
        String deviceType = device.get("deviceType");
        
        remoteAssistService.registerDevice(deviceId, deviceType);
        return Result.success();
    }
}
