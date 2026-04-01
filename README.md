# hppod

`hppod` 是一个基于 CMake 的现代 C++ 项目模板，强调：

- 清晰的目录组织；
- 按 C++ 标准分层管理依赖；
- 将常用 Header-Only 三方库落地到仓库内，便于离线和跨平台构建。

## 项目结构

```text
hppod/
├── cmake/
│   └── Dependencies.cmake
├── docs/
├── examples/
├── include/
├── src/
├── third_party/
│   └── <lib_name>/
│       └── include/
├── CMakeLists.txt
└── README.md
```

## 构建

```bash
cmake -S . -B build -DPROJECT_CXX_STANDARD=17
cmake --build build -j
```

可选标准：`11` / `14` / `17` / `20`。

## 已接入依赖（示例）

当前在 `cmake/Dependencies.cmake` 中已注册 `asio`（non-Boost）：

- 目标名：`PROJECT_dep_asio`
- 路径：`third_party/asio/include`
- 最低标准：C++11
- 编译宏：`ASIO_STANDALONE`

## 如何新增第三方库（以 Asio 为例）

### 1) 准备目录和头文件

在仓库内创建目录：

```bash
mkdir -p third_party/asio/include
```

从 Asio 官方发行包中，将 `asio/include/` 下内容拷贝到：

`third_party/asio/include/`

> 建议同时记录版本、来源和许可证信息，方便后续升级与审计。

### 2) 在 CMake 中注册依赖

在 `cmake/Dependencies.cmake` 增加：

```cmake
project_register_dependency(
  PROJECT_dep_asio
  "${CMAKE_CURRENT_LIST_DIR}/../third_party/asio/include"
  11
)
target_compile_definitions(PROJECT_dep_asio INTERFACE ASIO_STANDALONE)
```

说明：

- `project_register_dependency(..., 11)` 表示该依赖最低支持 C++11；
- 会自动按 `CMAKE_CXX_STANDARD` 决定是否链接到 `PROJECT_deps`。

### 3) 在代码中使用并验证

示例包含：

```cpp
#include <asio.hpp>
```

然后执行构建验证：

```bash
cmake -S . -B build -DPROJECT_CXX_STANDARD=17
cmake --build build -j
```

### 4) 通用新增第三方库步骤（可复用）

1. 将头文件放入 `third_party/<lib_name>/include/`；
2. 在 `cmake/Dependencies.cmake` 使用 `project_register_dependency()` 注册；
3. 如需，给目标添加编译宏（`target_compile_definitions`）；
4. 在业务代码中 `#include` 并完成一次完整构建验证；
5. 在仓库文档记录版本、来源、许可证和升级策略。

## 相关文档

- 依赖管理规范：`docs/dependency-management.md`
- 交叉编译：`docs/cross-compilation.md`
- C++ 标准说明：`docs/cpp-standard.md`
