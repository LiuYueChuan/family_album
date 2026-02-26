package com.familyalbum.album.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("photo")
public class Photo {
    
    @TableId(type = IdType.AUTO)
    private Long id;
    
    private String url;
    
    private String thumbnailUrl;
    
    private String uploader;
    
    private String description;
    
    private Long fileSize;
    
    private String mimeType;
    
    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime uploadTime;
    
    @TableField(fill = FieldFill.INSERT_UPDATE)
    private LocalDateTime updateTime;
    
    @TableLogic
    @TableField(fill = FieldFill.INSERT)
    private Integer deleted;
}
