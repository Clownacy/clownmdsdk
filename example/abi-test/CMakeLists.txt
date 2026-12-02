cmake_minimum_required(VERSION 3.0...4.0)

project(abi-test LANGUAGES CXX)

add_executable(abi-test GENERIC "main.cpp")

set_target_properties(abi-test PROPERTIES CXX_STANDARD 23)
