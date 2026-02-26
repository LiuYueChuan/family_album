package com.familyalbum.album.service;

import com.aliyun.oss.OSS;
import com.aliyun.oss.model.PutObjectRequest;
import com.familyalbum.album.entity.Photo;
import com.familyalbum.album.mapper.PhotoMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class PhotoService {
    
    private final PhotoMapper photoMapper;
    private final OSS ossClient;
    
    @Value("${aliyun.oss.bucket-name}")
    private String bucketName;
    
    @Value("${aliyun.oss.endpoint}")
    private String endpoint;
    
    public List<Photo> listPhotos() {
        return photoMapper.selectList(null);
    }
    
    public Photo uploadPhoto(MultipartFile file, String uploader, String description) throws IOException {
        // 生成唯一文件名
        String originalFilename = file.getOriginalFilename();
        String extension = originalFilename != null ? 
            originalFilename.substring(originalFilename.lastIndexOf(".")) : ".jpg";
        String fileName = "photos/" + LocalDateTime.now().format(DateTimeFormatter.ofPattern("yyyy/MM/dd")) 
            + "/" + UUID.randomUUID().toString() + extension;
        
        // 上传到 OSS
        PutObjectRequest putObjectRequest = new PutObjectRequest(bucketName, fileName, file.getInputStream());
        ossClient.putObject(putObjectRequest);
        
        // 生成访问 URL
        String url = "https://" + bucketName + "." + endpoint + "/" + fileName;
        
        // 保存到数据库
        Photo photo = new Photo();
        photo.setUrl(url);
        photo.setThumbnailUrl(url + "?x-oss-process=image/resize,w_300");
        photo.setUploader(uploader);
        photo.setDescription(description);
        photo.setFileSize(file.getSize());
        photo.setMimeType(file.getContentType());
        
        photoMapper.insert(photo);
        
        return photo;
    }
    
    public void deletePhoto(Long id) {
        Photo photo = photoMapper.selectById(id);
        if (photo != null) {
            // 从 OSS 删除
            String url = photo.getUrl();
            String fileName = url.substring(url.indexOf(bucketName) + bucketName.length() + 1);
            ossClient.deleteObject(bucketName, fileName);
            
            // 从数据库删除
            photoMapper.deleteById(id);
        }
    }
}
