# 昨日门票：强制登录版数据库与同步架构

## 1. 产品前提

- 不提供游客模式。
- 用户必须先注册或登录，才能进入票据录入、查看与编辑流程。
- 账号是所有票据、图片、估值记录、偏好设置的唯一归属主体。

## 2. 架构总览

- 认证：Supabase Auth
- 云端主库：Supabase Postgres
- 图片存储：Supabase Storage
- 本地缓存：Isar
- 状态管理：Riverpod

设计原则：

- 云端是真实主数据源。
- 本地 Isar 负责缓存、离线查看、编辑草稿、同步加速。
- 图片与结构化票据分开存储，避免主表过重。
- 多票种共享一张主表，票种差异通过扩展字段表达。

## 3. 认证方案

- 首版建议：邮箱验证码登录
- 第二阶段可扩展：手机号验证码登录、Apple 登录、Google 登录

登录流程：

1. 启动 App
2. 检查 Supabase Session
3. 无 Session 时进入登录页
4. 登录成功后拉取用户 Profile
5. 同步票据元数据与图片索引
6. 写入本地 Isar 缓存
7. 进入主界面

## 4. 云端表结构

### 4.1 `profiles`

用途：用户基础资料与产品偏好入口

字段建议：

- `id uuid primary key`，与 `auth.users.id` 一致
- `nickname text not null`
- `avatar_url text`
- `bio text`
- `default_skin text`
- `created_at timestamptz not null default now()`
- `updated_at timestamptz not null default now()`

### 4.2 `ticket_memories`

用途：所有票据的统一主表

字段建议：

- `id uuid primary key`
- `user_id uuid not null`
- `ticket_type text not null`
- `title text not null`
- `subtitle text`
- `venue_name text`
- `city text`
- `event_date timestamptz`
- `seat_info text`
- `serial_number text`
- `route_from text`
- `route_to text`
- `extra_info text`
- `note text`
- `theme_skin text`
- `estimated_value numeric(12, 2)`
- `estimated_value_currency text`
- `has_value boolean not null default false`
- `created_at timestamptz not null default now()`
- `updated_at timestamptz not null default now()`
- `deleted_at timestamptz`

说明：

- `ticket_type` 值建议统一为：
  - `concert`
  - `train`
  - `flight`
  - `movie`
  - `scenic`
  - `exhibition`
- `estimated_value` 是当前展示值，便于快速查询与排序。
- 价值历史变化放在单独表中。

### 4.3 `ticket_assets`

用途：票据图片资源表

字段建议：

- `id uuid primary key`
- `ticket_id uuid not null`
- `user_id uuid not null`
- `asset_type text not null`
- `storage_path text not null`
- `public_url text`
- `width int`
- `height int`
- `created_at timestamptz not null default now()`

`asset_type` 建议：

- `original`
- `cropped`
- `processed`
- `cover`

### 4.4 `ticket_value_records`

用途：票据价值的可选历史记录

字段建议：

- `id uuid primary key`
- `ticket_id uuid not null`
- `user_id uuid not null`
- `amount numeric(12, 2) not null`
- `currency text not null default 'CNY'`
- `source text`
- `note text`
- `recorded_at timestamptz not null default now()`

### 4.5 `user_preferences`

用途：用户偏好与客户端行为配置

字段建议：

- `user_id uuid primary key`
- `default_ticket_view text`
- `prefer_motion boolean not null default true`
- `prefer_haptics boolean not null default true`
- `created_at timestamptz not null default now()`
- `updated_at timestamptz not null default now()`

## 5. 本地 Isar 结构

本地不承担最终事实存储，但承担以下职责：

- 缓存最近票据列表
- 缓存票据详情
- 保存未上传图片路径或临时压缩结果
- 保存待同步任务
- 提升首页和详情页打开速度

本地集合建议：

- `LocalProfileCache`
- `LocalTicketMemory`
- `LocalTicketAsset`
- `LocalSyncTask`

`LocalSyncTask` 字段建议：

- `id`
- `entityType`
- `entityId`
- `actionType`
- `payloadJson`
- `retryCount`
- `createdAt`

## 6. 图片存储策略

- 原图上传到 `ticket-originals/{user_id}/{ticket_id}/original.jpg`
- 裁切图上传到 `ticket-processed/{user_id}/{ticket_id}/cropped.jpg`
- 未来电子票导出图上传到 `ticket-covers/{user_id}/{ticket_id}/cover.jpg`

原则：

- 原图永远保留
- 处理图与封面图允许重建
- 详情页优先读取处理图，无则回退原图

## 7. 多票种统一模型

通用主字段：

- `ticket_type`
- `title`
- `venue_name`
- `event_date`
- `seat_info`
- `serial_number`
- `note`
- `estimated_value`

票种差异字段：

- 演唱会票：`extra_info` 保存艺人或场次
- 火车票：`route_from`、`route_to`、`extra_info` 保存车次
- 飞机票：`route_from`、`route_to`、`extra_info` 保存航班号
- 电影票：`extra_info` 保存影片名或影厅
- 景区票：`extra_info` 保存票种或景区分区

## 8. 同步策略

- 登录成功后先拉取用户 Profile
- 再拉取票据主表分页数据
- 再按需拉取图片资源索引
- 首屏只同步必要元数据
- 图片采用懒加载

同步优先级：

1. `profiles`
2. `ticket_memories`
3. `ticket_assets`
4. `ticket_value_records`

## 9. 安全策略

- 所有票据表开启 RLS
- 规则统一要求 `auth.uid() = user_id`
- Storage bucket 同样按 `user_id` 控制路径权限

## 10. 当前实施顺序

第一阶段：

- 完成 Flutter 端多票种数据模型
- 完成多票种电子票 UI
- 完成可选价值字段
- 先用本地缓存跑通交互

第二阶段：

- 接入 Supabase Auth
- 接入 Profile 表
- 接入票据主表与资源表

第三阶段：

- 接入 OCR 与票据类型自动识别
- 接入图片裁切与透视矫正
- 接入价值记录历史系统
