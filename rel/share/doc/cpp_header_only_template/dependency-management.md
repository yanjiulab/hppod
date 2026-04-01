# 依赖增删规则（Header-Only）

## 目录规范

统一放在：

`third_party/<lib_name>/include/...`

可选附带：
- `third_party/<lib_name>/LICENSE`
- `third_party/<lib_name>/VERSION.md`（记录来源、版本、许可证、适配标准）

## 新增依赖

1. 将头文件放入 `third_party/<lib_name>/include/`
2. 在 `cmake/Dependencies.cmake` 使用 `project_add_header_only_dependency()` 注册
3. 按 C++ 标准将 target 加入 `PROJECT_deps`
4. 在业务代码中 `#include` 对应头文件并验证构建

## 删除依赖

1. 从 `cmake/Dependencies.cmake` 移除 target 和链接关系
2. 删除 `third_party/<lib_name>/` 目录
3. 清理业务代码中的 include 与调用

## 准入清单

- 是否纯 Header-Only
- 是否长期维护
- 是否跨平台
- 是否与目标 C++ 标准兼容
