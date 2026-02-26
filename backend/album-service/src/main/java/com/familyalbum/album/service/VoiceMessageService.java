package com.familyalbum.album.service;

import com.familyalbum.album.entity.VoiceMessage;
import com.familyalbum.album.mapper.VoiceMessageMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@RequiredArgsConstructor
public class VoiceMessageService {
    
    private final VoiceMessageMapper voiceMessageMapper;
    
    public List<VoiceMessage> listMessages() {
        return voiceMessageMapper.selectList(null);
    }
    
    public void markAsPlayed(Long id) {
        voiceMessageMapper.markAsPlayed(id);
    }
}
