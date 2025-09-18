# 情绪小智
一款由 AI 驱动的动画聊天 Android/iOS 客户端。目前支持小智平台。

![img](./assets/screenshot-1.jpg)
![img](./assets/screenshot-2.jpg)
![img](./assets/screenshot-3.jpg)
![img](./assets/screenshot-4.jpg)

## 功能
语音聊天，同时驱动表情变化。

### 使用方法
|   图一    |  图二 |
| ----------- | ----------- |
| ![img](./assets/guide-1.jpg)      | ![img](./assets/guide-2.jpg)       |

1. 点击主界面右上角设置，添加小智服务配置，见图一，默认是官方配置输入名称点击保存即可；
2. 点击主界面右下角创建会话，，见图二，在最下方点击“获取激活码”，把激活码记录下来；
3. 打开[小智官网](https://www.xiaozhi.me/console) 注册，创建智能体，然后在智能体卡片右下角点击“管理设备”，添加设备，把上面的激活码输入到验证码框，确定。
4. 继续第二部，点击创建动画打开会话全屏聊天；
5. 长按动画界面显示对话日志窗口。

## 源码编译

``` bash
git clone https://github.com/koofio/emotionzhi.git

cd emotionzhi
flutter pub get

flutter run
```


## 技术概述

### 语音聊天流程

``` mermaid
sequenceDiagram
    participant C as 客户端
    participant S as 服务器
    
    C->>S: 建立 webSocket 连接
    S->>C: 连接成功
    C->>C: 启动 PCM 编码录音
    C->>C: 将 PCM 编码转换为 Opus 编码
    C->>S: 发送 Opus 音频数据给服务器的语音模型识别
    S->>C: 服务器返回文字识别结果（json 格式）
    S->>C: 服务器返回 LLM 响应语音流（Opus 格式）
    C->>C: 本地 Opus 转 PCM 编码
    C->>C: 调用 PCM 播放器播放

```

### 动画支持
通过聊天内容关键词和 emotion 表情匹配，实现一个面部表情动画。表情动作为预定义。

### 技术栈
1. [Flutter](https://flutter.dev/)
2. Opus
3. Freezed
4. Bloc/Cubit

## 支持平台
1. [小智官方](https://xiaozhi.me/console/)
2. [开源小智后端服务](https://2662r3426b.vicp.fun)

## 后续
// TODO

## 感谢
感谢以下下开源项目，参考借鉴了很多。
1. [xiaozhi-android-client](https://github.com/TOM88812/xiaozhi-android-client)
2. [xiaozhi-esp32-server](https://github.com/xinnan-tech/xiaozhi-esp32-server) 