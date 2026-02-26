package com.familyalbum.album.controller;

import com.familyalbum.album.common.Result;
import com.familyalbum.album.entity.VoiceMessage;
import com.familyalbum.album.service.VoiceMessageService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/album")
@RequiredArgsConstructor
@CrossOrigin(origins = "*")
public class VoiceMessageController {
    
    private final VoiceMessageService voiceMessageService;
    
    @GetMapping("/voice-messages")
    public Result<List<VoiceMessage>> listMessages() {
        return Result.success(voiceMessageService.listMessages());
    }
    
    @PostMapping("/voice-messages/{id}/mark-played")
    public Result<Void> markAsPlayed(@PathVariable Long id) {
        voiceMessageService.markAsPlayed(id);
        return Result.success();
    }
}
