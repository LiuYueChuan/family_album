package com.familyalbum.album.service;

import com.alibaba.fastjson.JSON;
import com.alibaba.fastjson.JSONObject;
import com.familyalbum.album.config.BaiduAiConfig;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.http.client.methods.CloseableHttpResponse;
import org.apache.http.client.methods.HttpPost;
import org.apache.http.entity.StringEntity;
import org.apache.http.impl.client.CloseableHttpClient;
import org.apache.http.impl.client.HttpClients;
import org.apache.http.util.EntityUtils;
import org.springframework.stereotype.Service;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.Base64;

@Slf4j
@Service
@RequiredArgsConstructor
public class BaiduAiService {
    
    private final BaiduAiConfig baiduAiConfig;
    
    private static final String TOKEN_URL = "https://aip.baidubce.com/oauth/2.0/token";
    private static final String ASR_URL = "https://vop.baidu.com/server_api";
    private static final String TTS_URL = "https://tsn.baidu.com/text2audio";
    
    /**
     * 获取百度AI访问令牌
     */
    public String getAccessToken(String apiKey, String secretKey) throws IOException {
        String url = TOKEN_URL + "?grant_type=client_credentials" +
                "&client_id=" + apiKey +
                "&client_secret=" + secretKey;
        
        CloseableHttpClient client = HttpClients.createDefault();
        HttpPost post = new HttpPost(url);
        
        try (CloseableHttpResponse response = client.execute(post)) {
            String result = EntityUtils.toString(response.getEntity());
            JSONObject json = JSON.parseObject(result);
            return json.getString("access_token");
        }
    }
    
    /**
     * 语音识别（将语音转为文字）
     * @param audioData 语音数据（PCM或WAV格式）
     * @param format 格式：pcm/wav/amr
     * @param rate 采样率：16000/8000
     */
    public String speechToText(byte[] audioData, String format, int rate) {
        try {
            String token = getAccessToken(
                baiduAiConfig.getSpeechApiKey(),
                baiduAiConfig.getSpeechSecretKey()
            );
            
            String url = ASR_URL + "?cuid=" + System.currentTimeMillis() +
                    "&token=" + token;
            
            JSONObject params = new JSONObject();
            params.put("format", format);
            params.put("rate", rate);
            params.put("channel", 1);
            params.put("token", token);
            params.put("cuid", "family-album");
            params.put("len", audioData.length);
            params.put("speech", Base64.getEncoder().encodeToString(audioData));
            
            CloseableHttpClient client = HttpClients.createDefault();
            HttpPost post = new HttpPost(url);
            post.setHeader("Content-Type", "application/json");
            post.setEntity(new StringEntity(params.toJSONString(), StandardCharsets.UTF_8));
            
            try (CloseableHttpResponse response = client.execute(post)) {
                String result = EntityUtils.toString(response.getEntity());
                JSONObject json = JSON.parseObject(result);
                
                if (json.getIntValue("err_no") == 0) {
                    return json.getJSONArray("result").getString(0);
                } else {
                    log.error("语音识别失败: {}", json.getString("err_msg"));
                    return null;
                }
            }
        } catch (Exception e) {
            log.error("语音识别异常", e);
            return null;
        }
    }
    
    /**
     * 语音合成（将文字转为语音）
     * @param text 要合成的文字
     * @return 语音数据（MP3格式）
     */
    public byte[] textToSpeech(String text) {
        try {
            String token = getAccessToken(
                baiduAiConfig.getTtsApiKey(),
                baiduAiConfig.getTtsSecretKey()
            );
            
            String url = TTS_URL + "?tok=" + token +
                    "&tex=" + URLEncoder.encode(text, StandardCharsets.UTF_8) +
                    "&per=0" +  // 发音人：0=女声，1=男声，3=度逍遥，4=度丫丫
                    "&spd=5" +  // 语速：0-15
                    "&pit=5" +  // 音调：0-15
                    "&vol=15" + // 音量：0-15
                    "&aue=3" +  // 格式：3=mp3
                    "&cuid=" + System.currentTimeMillis();
            
            CloseableHttpClient client = HttpClients.createDefault();
            HttpPost post = new HttpPost(url);
            
            try (CloseableHttpResponse response = client.execute(post)) {
                byte[] audioData = EntityUtils.toByteArray(response.getEntity());
                
                // 检查是否是错误信息（JSON格式）
                if (audioData.length > 0 && audioData[0] == '{') {
                    String error = new String(audioData, StandardCharsets.UTF_8);
                    log.error("语音合成失败: {}", error);
                    return null;
                }
                
                return audioData;
            }
        } catch (Exception e) {
            log.error("语音合成异常", e);
            return null;
        }
    }
}
