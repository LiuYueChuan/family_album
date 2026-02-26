package com.familyalbum.album.controller;

import com.familyalbum.album.common.Result;
import com.familyalbum.album.entity.Photo;
import com.familyalbum.album.service.PhotoService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.List;

@RestController
@RequestMapping("/album")
@RequiredArgsConstructor
@CrossOrigin(origins = "*")
public class PhotoController {
    
    private final PhotoService photoService;
    
    @GetMapping("/photos")
    public Result<List<Photo>> listPhotos() {
        return Result.success(photoService.listPhotos());
    }
    
    @PostMapping("/photos/upload")
    public Result<Photo> uploadPhoto(
            @RequestParam("file") MultipartFile file,
            @RequestParam("uploader") String uploader,
            @RequestParam(value = "description", required = false) String description) {
        try {
            Photo photo = photoService.uploadPhoto(file, uploader, description);
            return Result.success(photo);
        } catch (IOException e) {
            return Result.error("上传失败: " + e.getMessage());
        }
    }
    
    @DeleteMapping("/photos/{id}")
    public Result<Void> deletePhoto(@PathVariable Long id) {
        photoService.deletePhoto(id);
        return Result.success();
    }
}
