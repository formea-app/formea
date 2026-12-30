cmake_minimum_required(VERSION 3.22.1)
project(formea_native C)

add_library(irondash_engine_context_native SHARED engine_context.c)
target_compile_options(irondash_engine_context_native PRIVATE -Wall -Wextra -Werror)
target_link_options(irondash_engine_context_native PRIVATE -Wl,-z,max-page-size=16384)
target_link_libraries(irondash_engine_context_native android)
