cmake_minimum_required(VERSION 3.15)
project(ShaderSaver LANGUAGES C CXX)

set(CMAKE_C_STANDARD 11)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Keep these normal (non-cache) variables so sibling projects retain their
# backend choices. Web builds use SDL3; native builds use GLFW by default.
set(FE_EXCLUDE_GLFW OFF)
set(FE_EXCLUDE_VULKAN ON)
set(FE_EXCLUDE_OPENXR ON)
set(FE_EXCLUDE_KISSFFT ON)
set(FE_EXCLUDE_IMGUI ON)

option(SHADERSAVER_BUILD_SDL "Build the optional SDL backend variant" OFF)
option(SHADERSAVER_BUILD_PINGPONG "Build the optional ping-pong variant" OFF)

set(ENGINE_DIR "${CMAKE_CURRENT_SOURCE_DIR}/../FenixEngine")

if(NOT TARGET Engine)
    if(NOT EXISTS "${ENGINE_DIR}/CMakeLists.txt")
        message(FATAL_ERROR "FenixEngine not found at ${ENGINE_DIR}")
    endif()
    add_subdirectory("${ENGINE_DIR}" FenixEngine)
endif()

# Only compile the window and GL resources this app needs.
if(EMSCRIPTEN)
    set(SHADERSAVER_WINDOW_SOURCE ${ENGINE_DIR}/src/window/SDLWindow.cpp)
else()
    set(SHADERSAVER_WINDOW_SOURCE ${ENGINE_DIR}/src/window/GLFW3Window.cpp)
endif()

add_library(ShaderSaverGL OBJECT
    ${SHADERSAVER_WINDOW_SOURCE}
    # ${ENGINE_DIR}/src/Graphics/OpenGLRenderDevice.cpp
    # ${ENGINE_DIR}/src/Graphics/OpenGLGPUBuffers.cpp
    # ${ENGINE_DIR}/src/Graphics/OpenGLGPUTexture.cpp
    ${ENGINE_DIR}/src/ImageLoader.cpp
)

if(NOT EMSCRIPTEN)
    target_sources(ShaderSaverGL PRIVATE ${ENGINE_DIR}/src/glad/glad.c)
endif()

if(SHADERSAVER_BUILD_SDL AND NOT EMSCRIPTEN)
    target_sources(ShaderSaverGL PRIVATE ${ENGINE_DIR}/src/window/SDLWindow.cpp)
endif()

target_include_directories(ShaderSaverGL PUBLIC
    ${ENGINE_DIR}/src
    ${ENGINE_DIR}/include
    ${ENGINE_DIR}/external/glm
)

if(EMSCRIPTEN)
    target_link_libraries(ShaderSaverGL PUBLIC SDL3::SDL3)
else()
    target_compile_definitions(ShaderSaverGL PUBLIC GLFW_INCLUDE_NONE)
    target_link_libraries(ShaderSaverGL PUBLIC glfw)
endif()

if(SHADERSAVER_BUILD_SDL AND NOT EMSCRIPTEN)
    target_link_libraries(ShaderSaverGL PUBLIC SDL3::SDL3)
endif()

if(WIN32)
    target_link_libraries(ShaderSaverGL PUBLIC opengl32 gdi32 user32 shell32)
elseif(APPLE)
    target_link_libraries(ShaderSaverGL PUBLIC "-framework OpenGL")
elseif(NOT EMSCRIPTEN)
    find_package(OpenGL REQUIRED)
    find_package(X11 REQUIRED)
    target_link_libraries(ShaderSaverGL PUBLIC OpenGL::GL X11::X11)
endif()

target_precompile_headers(ShaderSaverGL PRIVATE
    "$<$<COMPILE_LANGUAGE:CXX>:${ENGINE_DIR}/src/pch.hpp>"
)

file(GLOB SHADER_FILES ${CMAKE_CURRENT_SOURCE_DIR}/FragmentShader*.glsl)

function(add_saver_executable target source)
    add_executable(${target} WIN32 ${source})
    target_link_libraries(${target} PRIVATE ShaderSaverGL)
    set_property(TARGET ${target} PROPERTY VS_DEBUGGER_WORKING_DIRECTORY ${CMAKE_CURRENT_SOURCE_DIR})
    if(NOT EMSCRIPTEN)
        add_custom_command(TARGET ${target} POST_BUILD
            COMMAND ${CMAKE_COMMAND} -E copy_if_different ${SHADER_FILES} $<TARGET_FILE_DIR:${target}>
        )
    endif()
    if(MSVC)
        target_link_options(${target} PRIVATE $<$<CONFIG:Debug>:/DEBUG>)
    endif()
    if(EMSCRIPTEN)
        set_target_properties(${target} PROPERTIES SUFFIX ".html")
        target_link_options(${target} PRIVATE
            "-sUSE_WEBGL2=1"
            "-sFULL_ES3=1"
            "-sALLOW_MEMORY_GROWTH=1"
            "-sMIN_WEBGL_VERSION=2"
            "-sMAX_WEBGL_VERSION=2"
            "-sFORCE_FILESYSTEM=1"
            "-sEXPORTED_RUNTIME_METHODS=ccall"
            "--preload-file=${CMAKE_CURRENT_SOURCE_DIR}/FragmentShaderES.glsl@/FragmentShaderES.glsl"
        )
        set_property(TARGET ${target} APPEND PROPERTY LINK_DEPENDS
            "${CMAKE_CURRENT_SOURCE_DIR}/FragmentShaderES.glsl"
        )
    endif()
endfunction()

if(EMSCRIPTEN)
    add_saver_executable(ShaderSaver mainSDL.cpp)
else()
    add_saver_executable(ShaderSaver main.cpp)
endif()

if(EMSCRIPTEN)
    set(SHADERSAVER_SVELTE_ASSETS_DIR
        "${CMAKE_CURRENT_SOURCE_DIR}/../FenixWeb/svelte/shadersavers-web/public")
    add_custom_command(TARGET ShaderSaver POST_BUILD
        COMMAND ${CMAKE_COMMAND} -E make_directory "${SHADERSAVER_SVELTE_ASSETS_DIR}"
        COMMAND ${CMAKE_COMMAND} -E copy_if_different
            "$<TARGET_FILE_DIR:ShaderSaver>/ShaderSaver.js"
            "${SHADERSAVER_SVELTE_ASSETS_DIR}/ShaderSaver.js"
        COMMAND ${CMAKE_COMMAND} -E copy_if_different
            "$<TARGET_FILE_DIR:ShaderSaver>/ShaderSaver.wasm"
            "${SHADERSAVER_SVELTE_ASSETS_DIR}/ShaderSaver.wasm"
        COMMAND ${CMAKE_COMMAND} -E copy_if_different
            "$<TARGET_FILE_DIR:ShaderSaver>/ShaderSaver.data"
            "${SHADERSAVER_SVELTE_ASSETS_DIR}/ShaderSaver.data"
        COMMAND ${CMAKE_COMMAND} -E copy_if_different
            "${CMAKE_CURRENT_SOURCE_DIR}/FragmentShaderES.glsl"
            "${SHADERSAVER_SVELTE_ASSETS_DIR}/FragmentShaderES.glsl"
        COMMENT "Staging ShaderSaver runtime assets for the Svelte app"
    )
endif()

if(EMSCRIPTEN AND CMAKE_BUILD_TYPE STREQUAL "Release")
    set(SHADERSAVER_PAGES_DIR "${CMAKE_CURRENT_SOURCE_DIR}/../FenixWeb/docs/ShaderSaver")
    add_custom_command(TARGET ShaderSaver POST_BUILD
        COMMAND ${CMAKE_COMMAND} -E make_directory "${SHADERSAVER_PAGES_DIR}"
        COMMAND ${CMAKE_COMMAND} -E copy_if_different
            "$<TARGET_FILE_DIR:ShaderSaver>/ShaderSaver.html"
            "${SHADERSAVER_PAGES_DIR}/index.html"
        COMMAND ${CMAKE_COMMAND} -E copy_if_different
            "$<TARGET_FILE_DIR:ShaderSaver>/ShaderSaver.js"
            "${SHADERSAVER_PAGES_DIR}/ShaderSaver.js"
        COMMAND ${CMAKE_COMMAND} -E copy_if_different
            "$<TARGET_FILE_DIR:ShaderSaver>/ShaderSaver.wasm"
            "${SHADERSAVER_PAGES_DIR}/ShaderSaver.wasm"
        COMMAND ${CMAKE_COMMAND} -E copy_if_different
            "$<TARGET_FILE_DIR:ShaderSaver>/ShaderSaver.data"
            "${SHADERSAVER_PAGES_DIR}/ShaderSaver.data"
        COMMAND ${CMAKE_COMMAND} -E copy_if_different
            "${CMAKE_CURRENT_SOURCE_DIR}/FragmentShaderES.glsl"
            "${SHADERSAVER_PAGES_DIR}/FragmentShaderES.glsl"
        COMMENT "Publishing ShaderSaver build artifacts to ${SHADERSAVER_PAGES_DIR} (Release only)"
    )
endif()

if(SHADERSAVER_BUILD_SDL AND NOT EMSCRIPTEN)
    add_saver_executable(ShaderSaverSDL mainSDL.cpp)
endif()

if(SHADERSAVER_BUILD_PINGPONG)
    add_saver_executable(ShaderSaverPingPong main.cpp)
    target_compile_definitions(ShaderSaverPingPong PRIVATE SHADERSAVER_PINGPONG)
endif()
