-- 家庭相册数据库初始化脚本

-- 创建数据库
CREATE DATABASE IF NOT EXISTS family_album CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE family_album;

-- 照片表
CREATE TABLE IF NOT EXISTS photo (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '照片ID',
    url VARCHAR(500) NOT NULL COMMENT '图片URL（OSS地址）',
    thumbnail_url VARCHAR(500) COMMENT '缩略图URL',
    uploader VARCHAR(50) NOT NULL COMMENT '上传者姓名',
    description VARCHAR(500) COMMENT '照片描述',
    file_size BIGINT COMMENT '文件大小（字节）',
    mime_type VARCHAR(50) COMMENT '文件类型',
    upload_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '上传时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '是否删除：0-否，1-是'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='照片表';

-- 语音留言表
CREATE TABLE IF NOT EXISTS voice_message (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '留言ID',
    audio_url VARCHAR(500) NOT NULL COMMENT '音频URL（OSS地址）',
    `from` VARCHAR(50) NOT NULL COMMENT '留言者姓名',
    duration INT DEFAULT 0 COMMENT '时长（秒）',
    is_played TINYINT DEFAULT 0 COMMENT '是否已播放：0-否，1-是',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    deleted TINYINT DEFAULT 0 COMMENT '是否删除：0-否，1-是'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='语音留言表';

-- 插入测试数据（使用占位图片）
INSERT INTO photo (url, thumbnail_url, uploader, description) VALUES
('https://picsum.photos/1920/1080?random=1', 'https://picsum.photos/300/200?random=1', '儿子', '春节全家福'),
('https://picsum.photos/1920/1080?random=2', 'https://picsum.photos/300/200?random=2', '女儿', '生日聚会'),
('https://picsum.photos/1920/1080?random=3', 'https://picsum.photos/300/200?random=3', '孙子', '周末公园游玩'),
('https://picsum.photos/1920/1080?random=4', 'https://picsum.photos/300/200?random=4', '儿子', '中秋团圆'),
('https://picsum.photos/1920/1080?random=5', 'https://picsum.photos/300/200?random=5', '女儿', '旅游照片'),
('https://picsum.photos/1920/1080?random=6', 'https://picsum.photos/300/200?random=6', '孙子', '学校活动');

-- 插入测试语音留言
INSERT INTO voice_message (audio_url, `from`, duration, is_played) VALUES
('https://example.com/audio1.mp3', '儿子', 15, 0),
('https://example.com/audio2.mp3', '女儿', 32, 1),
('https://example.com/audio3.mp3', '孙子', 8, 1),
('https://example.com/audio4.mp3', '儿子', 20, 0);
