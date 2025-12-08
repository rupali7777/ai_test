cmake_minimum_required(VERSION 3.22.1)
project(llama_bridge)

# C++17 for modern features
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Optimization flags
set(CMAKE_CXX_FLAGS_RELEASE "${CMAKE_CXX_FLAGS_RELEASE} -O3 -DNDEBUG -ffast-math")
set(CMAKE_C_FLAGS_RELEASE "${CMAKE_C_FLAGS_RELEASE} -O3 -DNDEBUG -ffast-math")

# ARM64 optimizations (Android 16 KB page support)
if(ANDROID_ABI STREQUAL "arm64-v8a")
  set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -march=armv8-a+dotprod")
  set(CMAKE_C_FLAGS "${CMAKE_C_FLAGS} -march=armv8-a+dotprod")
endif()

# Note: llama.cpp will be added as a git submodule or downloaded separately
# For now, we create the bridge interface that will link to llama.cpp when available

# JNI Bridge
add_library(llama_bridge SHARED
  llama_bridge.cpp
)

# Link Android libraries
target_link_libraries(llama_bridge
  log
  android
)

# When llama.cpp is available, uncomment:
# set(LLAMA_STATIC ON)
# set(LLAMA_NATIVE OFF)
# set(GGML_OPENMP OFF)
# add_subdirectory(${CMAKE_SOURCE_DIR}/../llama.cpp llama.cpp)
# target_link_libraries(llama_bridge llama ggml)
# target_include_directories(llama_bridge PRIVATE
#   ${CMAKE_SOURCE_DIR}/../llama.cpp/include
#   ${CMAKE_SOURCE_DIR}/../llama.cpp/ggml/include
# )
