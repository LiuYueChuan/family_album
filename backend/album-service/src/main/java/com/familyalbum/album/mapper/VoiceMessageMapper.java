package com.familyalbum.album.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.familyalbum.album.entity.VoiceMessage;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Update;

@Mapper
public interface VoiceMessageMapper extends BaseMapper<VoiceMessage> {
    
    @Update("UPDATE voice_message SET is_played = 1 WHERE id = #{id}")
    int markAsPlayed(Long id);
}
