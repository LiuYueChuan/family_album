package com.familyalbum.album.config;

import lombok.Data;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.context.annotation.Configuration;

@Data
@Configuration
@ConfigurationProperties(prefix = "baidu.ai")
public class BaiduAiConfig {
    
    // 语音识别 API Key
    private String speechApiKey;
    
    // 语音识别 Secret Key
    private String speechSecretKey;
    
    // 语音合成 API Key
    private String ttsApiKey;
    
    // 语音合成 Secret Key
    private String ttsSecretKey;
}
