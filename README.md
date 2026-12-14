[README.md](https://github.com/user-attachments/files/36338414/README.md)
# 人格生存手册

一款面向在校大学生的 HarmonyOS 原生应用。以 MBTI 十六型人格为趣味切入点，把「人格卡片」「困惑社区」「日常打卡」整合在一个应用里：查看人格类型的设定与成长建议，在社区用自定义昵称和头像表达困惑、分享日常，通过每日打卡记录心情、完成小任务并拍照留念。

> 本项目为课程设计作品。人格卡片为趣味设定，社区预置帖子与互动数据为模拟内容；用户自己发布的帖子、评论、点赞、收藏和打卡记录仅保存在当前设备中。

---

## 一、项目背景与目标

大学生在人际交往、学业压力和自我认知上常有困惑，MBTI 在校园里广为流传，却也容易被当成固定标签。本项目希望用轻松、正向的方式，把人格类型转化为「善意提醒」而不是「评判标准」，同时提供一个低压力的自我表达与互助空间。

- 以人格卡片帮助同学趣味化地认识自己与他人，强调 MBTI 只是参考工具；
- 提供可表达困惑、分享日常、彼此回应、支持自定义账号形象的校园社区；
- 通过轻量、可持续的日常打卡，帮助同学记录情绪、积累正向行动。

## 二、功能

**功能优先级**

- **P0（核心）**：16 型人格卡片浏览与翻转、社区帖子浏览、每日打卡记录
- **P1（重要）**：发帖、评论与回复、点赞收藏、拍照与相册选图、账号昵称与头像编辑、深浅色模式切换
- **P2（增强）**：近 7 天心情趋势图、每日任务自定义、人格分组筛选与内容分类筛选、社区成员 GitHub 主页跳转

**已实现功能**

| 模块 | 实现效果 |
| --- | --- |
| 手册 | 完整收录 16 型人格卡片（类型、称号、关键词、人格解读、头像插画），支持翻转查看「另一面」；按紫 / 绿 / 蓝 / 黄四色分组筛选；展示关于 MBTI 的理性说明，避免标签化。 |
| 社区 | 帖子列表与「全部 / 困惑 / 日常」分类筛选；预置 6 条示例帖子及多条模拟回复，每条显示发布者昵称与头像；可点赞、收藏、评论与回复，互动结果本地保存。 |
| 发布 | 支持以「困惑」「日常」两种形式发帖，可选择题材分类、填写正文并附带一张照片；使用本人账号昵称与头像，提供输入校验与提交反馈。 |
| 打卡 | 展示近 7 天日期与心情趋势图；每天按人格类型生成一条成长小任务，支持自定义修改；记录心情、完成状态与文字笔记，支持拍照或相册选图与往日详情查看。 |
| 我的 | 外观模式在「跟随系统 / 浅色 / 深色」间切换并持久化；可编辑昵称、更换或恢复默认头像；展示应用说明与成员分工，点击成员可跳转 GitHub 主页、长按复制邮箱。 |

**已知问题**

- 社区为本地演示场景，预置帖子与互动为模拟内容，不含后端服务，不支持跨用户同步；
- 部分模拟器不提供真实摄像头，拍照打卡建议在真机验证，也可改用相册选图；
- 用户数据保存在应用沙箱内，卸载应用或清除数据会丢失打卡与帖子；
- MBTI 内容仅作趣味参考，不作为心理诊断或评价他人的依据。

## 三、技术选型

| 类别 | 技术 / 工具及版本 | 用途 | 选择理由 |
| --- | --- | --- | --- |
| 操作系统 | HarmonyOS（Stage 模型） | 应用运行环境 | 课程实训目标为鸿蒙原生应用开发 |
| 开发语言 | ArkTS | 业务逻辑与界面开发 | HarmonyOS 官方主推语言，类型安全 |
| UI 框架 | ArkUI 声明式 UI | 页面与组件构建 | 组件化声明式开发，状态驱动更新 |
| 开发工具 | DevEco Studio（建议 6.0+） | 编码、构建、调试 | 鸿蒙官方 IDE，集成 SDK 与模拟器 |
| 构建工具 | hvigor（modelVersion 6.26.8） | 工程构建与打包 | 鸿蒙默认构建工具，与 DevEco Studio 配套 |
| 编译配置 | targetSdk 6.0.0(20)、compatibleSdk 5.0.0(12) | SDK 版本约束 | 兼顾新特性与兼容范围 |
| 本地存储 | @kit.ArkData preferences | 笔记、打卡、账号资料、外观偏好持久化 | 轻量键值存储，适合单设备小数据 |
| 相机与相册 | @kit.CameraKit、@kit.MediaLibraryKit | 打卡拍照、图片选择 | 系统原生能力，权限受控 |
| 文件系统 | @kit.CoreFileKit | 照片文件读写 | 管理应用沙箱内图片资源 |
| 第三方依赖 | 无 | — | 工程未引入外部 SDK / npm 依赖，减少维护与合规成本 |

**整体架构**：采用「页面—组件—数据—模型—主题」的分层结构。`pages/Index.ets` 作为唯一页面承载五个标签与全局状态；`components/` 放置可复用 UI 组件；`data/` 负责静态内容、社区账号与本地存储；`model/` 定义数据结构与工具函数；`theme/` 管理配色与深浅色模式。

关键模块：`pages/Index.ets`（多模块共享状态调度中心）、`data/NotebookStorage.ets`（串行写队列 + 失败回滚）、`data/CheckInCameraSession.ets`（相机会话与资源释放）、`components/AccountAvatar.ets`（圆形账号头像）、`components/MoodChart.ets`（Canvas 心情趋势图）、`theme/Appearance.ets`（深浅色即时切换）。

```
PersonalityHandbook/
├── AppScope/                    # 应用级配置与资源（app.json5、图标、应用名）
├── entry/src/main/
│   ├── module.json5             # 模块配置、Ability、相机权限声明
│   └── ets/
│       ├── entryability/EntryAbility.ets  # 应用入口
│       ├── pages/Index.ets                # 主页面，五个标签与全局状态
│       ├── components/                    # CheckInCamera / CheckInTab / CoverRipples /
│       │                                  # FormControls / MoodChart / PostComposer /
│       │                                  # AccountAvatar（圆形账号头像）
│       ├── data/                          # Content / PersonaPortraits / NotebookStorage /
│       │                                  # CheckInPhotos / CheckInCameraSession /
│       │                                  # CommunityAccounts（社区示例账号）
│       ├── model/                         # Handbook（数据接口、日期与任务工具）/
│       │                                  # Account（账号资料接口）
│       └── theme/                         # Appearance（深浅色）/ Palette（调色板）
├── hvigor/ 与 hvigorfile.ts      # 构建配置与脚本
└── oh-package.json5 / build-profile.json5  # 包信息与 SDK 配置
```

## 四、环境要求与运行

1. DevEco Studio 6.0+，需能识别 `modelVersion 6.26.8` 的 hvigor 工程；
2. HarmonyOS SDK API 12 及以上（compatibleSdk 5.0.0(12)、targetSdk 6.0.0(20)）；
3. HarmonyOS 真机（开启开发者模式与 USB 调试，建议真机完整体验相机功能）或 DevEco Studio 自带模拟器；
4. Node.js（DevEco Studio 安装时通常已自带）；首次打开需联网同步 SDK。

**安装与运行**

1. 将源码解压到本地，得到工程根目录 `PersonalityHandbook/`（含 `build-profile.json5`）；
2. DevEco Studio → File → Open 打开该目录，等待工程同步，按提示安装缺失 SDK；
3. 连接真机或启动模拟器，在 File → Project Structure → Signing Configs 勾选自动签名并登录华为开发者账号；
4. 选择运行设备，点击 Run（▶）构建安装，首次启动允许相机权限，即可进入「手册」首页体验五个模块。

命令行构建（可选）：

```bash
hvigorw assembleHap --mode module -p product=default -p buildMode=debug
```

构建产物位于 `entry/build/default/outputs/`。

**常见问题**：SDK 版本不匹配则安装 API 20（或至少 API 12）；真机无法运行则重新生成自动签名并确认设备信任调试证书；相机打不开先确认权限，模拟器无摄像头可改用相册选图；卸载或清除数据会重置打卡与帖子记录。

## 五、测试情况

已在 DevEco Studio 完成工程同步与构建验证，建议在真机 / 模拟器按以下清单测试：

1. 应用安装启动、五个标签页切换；
2. 人格卡片翻转、四色分组筛选；
3. 发帖、评论、回复、点赞、收藏是否保存成功；
4. 打卡记录、心情图表、每日任务自定义是否生效；
5. 相机拍照、相册选图与图片展示；
6. 账号昵称修改、头像更换与恢复默认；
7. 社区帖子与回复的昵称头像显示、成员 GitHub 跳转；
8. 浅色 / 深色 / 跟随系统模式切换是否即时生效；
9. 退出重进后本地数据是否保留。

## 六、开发团队

| 姓名 | 分工 | GitHub |
| --- | --- | --- |
| 宋杨柳 | 组长，版本评审与迭代建议、报告撰写、展示与答辩（25%） | [@syl632](https://github.com/syl632) |
| 康紫薇 | 应用开发，功能开发、工程集成与成品交付（25%） | [@vc-star](https://github.com/vc-star) |
| 苗诗卉 | 产品与视觉设计，功能、交互与视觉设计（25%） | [@Chrissiehhh](https://github.com/Chrissiehhh) |
| 佟思璇 | 内容与测试，文案整理、样例搜集与真机测试（25%） | [@Snowball219](https://github.com/Snowball219) |

> 各成员 GitHub 主页也可在应用「我的 — 开发团队」页点击跳转。

## 更新日志（Changelog）

当前版本：**v1.0.0**（正式版，对应源码包 0.1.2）

### v1.0.0（正式版，源码包 0.1.2）

- 新增账号资料模型（`model/Account.ets`）与社区示例账号数据（`data/CommunityAccounts.ets`）；
- 新增圆形账号头像组件 `components/AccountAvatar.ets`，支持默认资源图与本地图片；
- 新增 7 张社区头像素材（book / coffee / dog / flowers / shore / tea / trail）；
- 社区帖子与回复统一展示昵称 + 头像，帖子列表信息层级更清晰；
- 完善「我的」页资料编辑、GitHub 主页跳转与本地存储一致性。

### v0.1.1

- 新增人格头像插画（16 张 PNG）与 `data/PersonaPortraits.ets`；
- 新增打卡标签组件 `CheckInTab.ets`、表单控件 `FormControls.ets`、发帖组件 `PostComposer.ets`；
- 手册支持人格头像与四色分组筛选，社区支持发帖表单与更多互动。

### v0.1.0

- 初始版本：搭建 HarmonyOS 工程与手册 / 社区 / 打卡基础框架；
- 实现人格卡片浏览、帖子列表与本地打卡记录；
- 完成基础组件（翻卡波纹、心情图表、相机拍照）与 preferences 本地存储。
