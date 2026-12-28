cmake_minimum_required(VERSION 3.18)
project(patricia LANGUAGES CXX)

add_library(patricia SHARED rok_engine.cpp rok_tablebase.cpp)
target_include_directories(patricia PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_compile_features(patricia PRIVATE cxx_std_20)
target_compile_options(patricia PRIVATE -O3 -ffast-math -DNDEBUG -w)
target_link_options(patricia PRIVATE "-Wl,-z,max-page-size=16384")
