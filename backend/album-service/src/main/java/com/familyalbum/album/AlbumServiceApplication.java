package com.familyalbum.album;

import org.mybatis.spring.annotation.MapperScan;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
@MapperScan("com.familyalbum.album.mapper")
public class AlbumServiceApplication {
    public static void main(String[] args) {
        SpringApplication.run(AlbumServiceApplication.class, args);
    }
}
