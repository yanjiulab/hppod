# C++ 标准切换

模板支持 `11/14/17/20` 四档标准，通过 `PROJECT_CXX_STANDARD` 切换：

```bash
cmake -S . -B build-cxx11 -DPROJECT_CXX_STANDARD=11
cmake -S . -B build-cxx14 -DPROJECT_CXX_STANDARD=14
cmake -S . -B build-cxx17 -DPROJECT_CXX_STANDARD=17
cmake -S . -B build-cxx20 -DPROJECT_CXX_STANDARD=20
```

依赖加载规则位于 `cmake/Dependencies.cmake`：
- C++11/14：仅加载 `PROJECT_dep_base`
- C++17：额外加载 `PROJECT_dep_cxx17`
- C++20：额外加载 `PROJECT_dep_cxx17` 与 `PROJECT_dep_cxx20`
