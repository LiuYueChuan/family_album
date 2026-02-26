package com.familyalbum.album.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.familyalbum.album.entity.Photo;
import org.apache.ibatis.annotations.Mapper;

@Mapper
public interface PhotoMapper extends BaseMapper<Photo> {
}
