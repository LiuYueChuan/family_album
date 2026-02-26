package com.familyalbum.album.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("voice_message")
public class VoiceMessage {
    
    @TableId(type = IdType.AUTO)
    private Long id;
    
    private String audioUrl;
    
    private String from;
    
    private Integer duration;
    
    private Boolean isPlayed;
    
    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime createTime;
    
    @TableLogic
    @TableField(fill = FieldFill.INSERT)
    private Integer deleted;
}
