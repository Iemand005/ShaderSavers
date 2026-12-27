#ifdef SHADERSAVER_PINGPONG
#include "PingPongShaderSaver.hpp"
using Saver = PingPongShaderSaver;
#else
#include "ShaderSaver.hpp"
using Saver = ShaderSaver;
#endif

#ifdef _WIN32
#include <windows.h>
#include <stdlib.h> // __argc, __argv
using PreviewHandle = HWND;
#else
using PreviewHandle = unsigned long; // X11 Window ID
#endif

#include <cctype>
#include <cstdint>
#include <cstdlib>
#include <string>

static PreviewHandle ParseHandle(const char* str)
{
    const auto value = std::strtoull(str, nullptr, 0);
#ifdef _WIN32
    return reinterpret_cast<HWND>(static_cast<std::uintptr_t>(value));
#else
    return static_cast<PreviewHandle>(value);
#endif
}

static int RunSaver(int argc, char* argv[])
{
    ScreenSaverMode mode = ScreenSaverMode::Window;
    PreviewHandle previewHandle{};

    for (int i = 1; i < argc; ++i)
    {
        std::string arg = argv[i];
        for (char& c : arg)
            c = static_cast<char>(std::tolower(static_cast<unsigned char>(c)));

        if (arg == "/s")
            mode = ScreenSaverMode::Fullscreen;
        else if (arg == "/c" || arg.rfind("/c:", 0) == 0)
            mode = ScreenSaverMode::Config;
        else if (arg == "/p")
            mode = ScreenSaverMode::Preview;
        else if (mode == ScreenSaverMode::Preview)
            previewHandle = ParseHandle(argv[i]);
    }

    Saver game(mode == ScreenSaverMode::Fullscreen);
    game.Run(mode, previewHandle);

    return 0;
}

#ifdef _WIN32
int WINAPI WinMain(HINSTANCE, HINSTANCE, LPSTR, int)
{
    return RunSaver(__argc, __argv);
}
#else
int main(int argc, char* argv[])
{
    return RunSaver(argc, argv);
}
#endif