# ShaderSavers

Desktop builds use GLFW. Emscripten builds use SDL3's browser window backend and
WebGL 2, producing a `ShaderSaver.html` page and its companion assets.
Release builds also publish those assets to `FenixWeb/docs/ShaderSaver`, with
the generated HTML copied as `index.html`.

With the Emscripten SDK active, configure and build the web target from the
repository root:

```powershell
emcmake cmake -S ShaderSavers -B build\shadersaver-web -G Ninja
cmake --build build\shadersaver-web --target ShaderSaver
```

Serve the generated HTML and companion files over HTTP to run it in a browser.
