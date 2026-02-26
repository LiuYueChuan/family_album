# 家庭相册微服务项目

## 项目结构

```
family_album/
├── backend/                          # 后端项目
│   ├── pom.xml                       # 父 POM
│   ├── gateway-service/              # 网关服务 (8080)
│   │   └── src/main/
│   │       ├── java/com/familyalbum/gateway/
│   │       │   └── GatewayServiceApplication.java
│   │       └── resources/
│   │           └── application.yml
│   └── album-service/                # 相册服务 (8081)
│       └── src/main/
│           ├── java/com/familyalbum/album/
│           │   ├── AlbumServiceApplication.java
│           │   ├── common/
│           │   │   └── Result.java
│           │   ├── config/
│           │   │   ├── MyMetaObjectHandler.java
│           │   │   ├── MybatisPlusConfig.java
│           │   │   └── OssConfig.java
│           │   ├── controller/
│           │   │   ├── PhotoController.java
│           │   │   └── VoiceMessageController.java
│           │   ├── entity/
│           │   │   ├── Photo.java
│           │   │   └── VoiceMessage.java
│           │   ├── mapper/
│           │   │   ├── PhotoMapper.java
│           │   │   └── VoiceMessageMapper.java
│           │   └── service/
│           │       ├── PhotoService.java
│           │       └── VoiceMessageService.java
│           └── resources/
│               ├── application.yml
│               └── db/
│                   └── schema.sql
├── elder_tv/                         # Android TV 老人端 (Flutter)
│   └── lib/
│       ├── main.dart
│       ├── photo_viewer.dart
│       └── voice_messages.dart
└── README.md
```

## 环境要求

- JDK 17+
- Maven 3.8+
- MySQL 8.0+
- Nacos 2.2+ (可选，当前为硬编码地址)

## 快速启动

### 1. 配置数据库

```bash
# MySQL 已创建数据库和用户
# 数据库: family_album
# 用户: album / album123

# 导入表结构
mysql -u album -palbum123 family_album < backend/album-service/src/main/resources/db/schema.sql
```

### 2. 启动服务

```bash
cd backend

# 编译
mvn clean install -DskipTests

# 启动相册服务 (8081)
cd album-service
cd target
java -jar album-service-1.0.0.jar

# 启动网关服务 (8080)
cd ../gateway-service/target
java -jar gateway-service-1.0.0.jar
```

### 3. 配置阿里云 OSS

修改 `album-service/src/main/resources/application.yml`：

```yaml
aliyun:
  oss:
    endpoint: oss-cn-hangzhou.aliyuncs.com
    access-key-id: 你的AccessKeyID
    access-key-secret: 你的AccessKeySecret
    bucket-name: 你的Bucket名
```

## API 接口

### 照片接口

| 接口 | 方法 | 说明 |
|------|------|------|
| GET /album/photos | GET | 获取照片列表 |
| POST /album/photos/upload | POST | 上传照片 |
| DELETE /album/photos/{id} | DELETE | 删除照片 |

### 语音留言接口

| 接口 | 方法 | 说明 |
|------|------|------|
| GET /album/voice-messages | GET | 获取留言列表 |
| POST /album/voice-messages/{id}/mark-played | POST | 标记已播放 |

## Android TV 端

### 依赖

```yaml
dependencies:
  flutter:
    sdk: flutter
  http: ^1.1.0
  speech_to_text: ^6.6.0
```

### 运行

```bash
cd elder_tv
flutter pub get
flutter run
```

## 注意事项

1. **当前为开发版本**，Gateway 直接代理到 localhost:8081，未使用 Nacos
2. **OSS 配置需要替换**为真实的阿里云密钥
3. **TV 端 API 地址**需要改为实际服务器 IP

## 后续优化

- [ ] 集成 Nacos 服务注册发现
- [ ] 添加用户认证
- [ ] 实现真实音频播放
- [ ] React Native 子女端开发
