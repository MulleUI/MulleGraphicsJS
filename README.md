# MulleGraphicsJS

#### Part of [MulleUI](https://github.com/MulleUI) — UIKit-shaped modular GUI libraries for mulle-objc.


# MulleGraphicsJS

#### 🌟 MulleGraphicsJS javascript support

Do HTML5 canvas like drawing on MulleGraphics with Javascript.

MulleJS builds on the MulleObjCStandardFoundation, so basic classes like
NSString and NSArray are available.




| Release Version                                       | Release Notes  | AI Documentation
|-------------------------------------------------------|----------------|---------------
| ![Mulle kybernetiK tag](https://img.shields.io/github/tag/MulleUI/MulleGraphicsJS.svg) [![Build Status](https://github.com/MulleUI/MulleGraphicsJS/workflows/CI/badge.svg)](//github.com/MulleUI/MulleGraphicsJS/actions) | [RELEASENOTES](RELEASENOTES.md) | [DeepWiki for MulleGraphicsJS](https://deepwiki.com/MulleUI/MulleGraphicsJS)




## Documentation & Guides

* [API Summary](asset/dox/api/toc)
* [Coder Guide](asset/howto/coder/mulle-graphics-js)
* [Debugger Guide](asset/howto/debugger/mulle-graphics-js)
* [Verifier Guide](asset/howto/verifier/mulle-graphics-js)




### You are here

![Overview](overview.dot.svg)





## Add





### Add MulleGraphicsJS as a cmake subproject

In your code include its header:

``` c
#include <MulleGraphicsJS/MulleGraphicsJS.h>
```

Add MulleGraphicsJS and its dependencies to your `CMakeLists.txt` with
[FetchContent](https://cmake.org/cmake/help/latest/module/FetchContent.html):

``` cmake
include( FetchContent)

include_directories( SYSTEM "${CMAKE_BINARY_DIR}/include")

set( STDTHREADS_TAG "master" CACHE STRING "branch or tag to fetch stdthreads from")

FetchContent_Declare( STDTHREADS
   GIT_REPOSITORY 
   GIT_TAG        "${STDTHREADS_TAG}")
FetchContent_MakeAvailable( STDTHREADS)

set( PTHREAD_TAG "master" CACHE STRING "branch or tag to fetch pthread from")

FetchContent_Declare( PTHREAD
   GIT_REPOSITORY 
   GIT_TAG        "${PTHREAD_TAG}")
FetchContent_MakeAvailable( PTHREAD)

set( MULLE__CORE_TAG "master" CACHE STRING "branch or tag to fetch mulle-core from")

FetchContent_Declare( MULLE__CORE
   GIT_REPOSITORY https://github.com/mulle-core/mulle-core.git
   GIT_TAG        "${MULLE__CORE_TAG}")
FetchContent_MakeAvailable( MULLE__CORE)

set( ZLIB_TAG "master" CACHE STRING "branch or tag to fetch zlib from")

FetchContent_Declare( ZLIB
   GIT_REPOSITORY https://github.com/madler/zlib.git
   GIT_TAG        "${ZLIB_TAG}")
FetchContent_MakeAvailable( ZLIB)

set( MULLE__GFX_TAG "master" CACHE STRING "branch or tag to fetch mulle-gfx from")

FetchContent_Declare( MULLE__GFX
   GIT_REPOSITORY https://github.com/mulle-gfx/mulle-gfx.git
   GIT_TAG        "${MULLE__GFX_TAG}")
FetchContent_MakeAvailable( MULLE__GFX)

set( MULLE__CORE__ALL__LOAD_TAG "master" CACHE STRING "branch or tag to fetch mulle-core-all-load from")

FetchContent_Declare( MULLE__CORE__ALL__LOAD
   GIT_REPOSITORY https://github.com/mulle-core/mulle-core-all-load.git
   GIT_TAG        "${MULLE__CORE__ALL__LOAD_TAG}")
FetchContent_MakeAvailable( MULLE__CORE__ALL__LOAD)

set( MULLE__OBJC__RUNTIME_TAG "master" CACHE STRING "branch or tag to fetch mulle-objc-runtime from")

FetchContent_Declare( MULLE__OBJC__RUNTIME
   GIT_REPOSITORY https://github.com/mulle-objc/mulle-objc-runtime.git
   GIT_TAG        "${MULLE__OBJC__RUNTIME_TAG}")
FetchContent_MakeAvailable( MULLE__OBJC__RUNTIME)

set( MULLE__OBJC__DEBUG_TAG "master" CACHE STRING "branch or tag to fetch mulle-objc-debug from")

FetchContent_Declare( MULLE__OBJC__DEBUG
   GIT_REPOSITORY https://github.com/mulle-objc/mulle-objc-debug.git
   GIT_TAG        "${MULLE__OBJC__DEBUG_TAG}")
FetchContent_MakeAvailable( MULLE__OBJC__DEBUG)

set( MULLE__OBJC__CC_TAG "master" CACHE STRING "branch or tag to fetch mulle-objc-cc from")

FetchContent_Declare( MULLE__OBJC__CC
   GIT_REPOSITORY https://github.com/mulle-cc/mulle-objc-cc.git
   GIT_TAG        "${MULLE__OBJC__CC_TAG}")
FetchContent_MakeAvailable( MULLE__OBJC__CC)

set( MULLEOBJC_TAG "master" CACHE STRING "branch or tag to fetch MulleObjC from")

FetchContent_Declare( MULLEOBJC
   GIT_REPOSITORY https://github.com/mulle-objc/MulleObjC.git
   GIT_TAG        "${MULLEOBJC_TAG}")
FetchContent_MakeAvailable( MULLEOBJC)

set( MULLEUIBASE_TAG "master" CACHE STRING "branch or tag to fetch MulleUIBase from")

FetchContent_Declare( MULLEUIBASE
   GIT_REPOSITORY https://github.com/MulleUI/MulleUIBase.git
   GIT_TAG        "${MULLEUIBASE_TAG}")
FetchContent_MakeAvailable( MULLEUIBASE)

set( M_TAG "master" CACHE STRING "branch or tag to fetch m from")

FetchContent_Declare( M
   GIT_REPOSITORY m
   GIT_TAG        "${M_TAG}")
FetchContent_MakeAvailable( M)

set( MULLECG_TAG "master" CACHE STRING "branch or tag to fetch MulleCG from")

FetchContent_Declare( MULLECG
   GIT_REPOSITORY https://github.com/MulleUI/MulleCG.git
   GIT_TAG        "${MULLECG_TAG}")
FetchContent_MakeAvailable( MULLECG)

set( MULLECA_TAG "master" CACHE STRING "branch or tag to fetch MulleCA from")

FetchContent_Declare( MULLECA
   GIT_REPOSITORY https://github.com/MulleUI/MulleCA.git
   GIT_TAG        "${MULLECA_TAG}")
FetchContent_MakeAvailable( MULLECA)

set( MULLEGRAPHICS_TAG "master" CACHE STRING "branch or tag to fetch MulleGraphics from")

FetchContent_Declare( MULLEGRAPHICS
   GIT_REPOSITORY https://github.com/MulleUI/MulleGraphics.git
   GIT_TAG        "${MULLEGRAPHICS_TAG}")
FetchContent_MakeAvailable( MULLEGRAPHICS)

set( CRAFTINFO_MULLE__QUICKJS__CRAFTINFO_TAG "master" CACHE STRING "branch or tag to fetch craftinfo/mulle-quickjs-craftinfo from")

FetchContent_Declare( CRAFTINFO_MULLE__QUICKJS__CRAFTINFO
   GIT_REPOSITORY 
   GIT_TAG        "${CRAFTINFO_MULLE__QUICKJS__CRAFTINFO_TAG}")
FetchContent_MakeAvailable( CRAFTINFO_MULLE__QUICKJS__CRAFTINFO)

set( MATH_TAG "master" CACHE STRING "branch or tag to fetch math from")

FetchContent_Declare( MATH
   GIT_REPOSITORY 
   GIT_TAG        "${MATH_TAG}")
FetchContent_MakeAvailable( MATH)

set( MULLEFOUNDATIONBASE_TAG "master" CACHE STRING "branch or tag to fetch MulleFoundationBase from")

FetchContent_Declare( MULLEFOUNDATIONBASE
   GIT_REPOSITORY https://github.com/MulleFoundation/MulleFoundationBase.git
   GIT_TAG        "${MULLEFOUNDATIONBASE_TAG}")
FetchContent_MakeAvailable( MULLEFOUNDATIONBASE)

set( MULLE__QUICKJS_TAG "objective-c" CACHE STRING "branch or tag to fetch mulle-quickjs from")

FetchContent_Declare( MULLE__QUICKJS
   GIT_REPOSITORY https://github.com/MulleWeb/mulle-quickjs.git
   GIT_TAG        "${MULLE__QUICKJS_TAG}")
FetchContent_MakeAvailable( MULLE__QUICKJS)

set( MULLEJS_TAG "master" CACHE STRING "branch or tag to fetch MulleJS from")

FetchContent_Declare( MULLEJS
   GIT_REPOSITORY https://github.com/MulleUI/MulleJS.git
   GIT_TAG        "${MULLEJS_TAG}")
FetchContent_MakeAvailable( MULLEJS)

set( MULLE__OBJC__TOOLS_TAG "master" CACHE STRING "branch or tag to fetch mulle-objc-tools from")

FetchContent_Declare( MULLE__OBJC__TOOLS
   GIT_REPOSITORY https://github.com/mulle-objc/mulle-objc-tools.git
   GIT_TAG        "${MULLE__OBJC__TOOLS_TAG}")
FetchContent_MakeAvailable( MULLE__OBJC__TOOLS)

set( MULLEGRAPHICSJS_TAG "master" CACHE STRING "branch or tag to fetch MulleGraphicsJS from")

FetchContent_Declare( MULLEGRAPHICSJS
   GIT_REPOSITORY https://github.com/MulleUI/MulleGraphicsJS.git
   GIT_TAG        "${MULLEGRAPHICSJS_TAG}")
FetchContent_MakeAvailable( MULLEGRAPHICSJS)

target_link_libraries( ${PROJECT_NAME} PUBLIC MulleGraphicsJS)
```

Or add to your mulle-sde project with:

``` sh
mulle-sde add github:MulleUI/MulleGraphicsJS
```

## Install

Use [mulle-sde](https://mulle-sde.github.io/) to build and install MulleGraphicsJS and all dependencies:

``` sh
mulle-sde install --prefix /usr/local \
   https://github.com/MulleUI/MulleGraphicsJS/archive/latest.tar.gz
```

### Manual Installation

Install the requirements:

| Requirements                                 | Description
|----------------------------------------------|-----------------------
| [MulleGraphics](https://github.com/MulleUI/MulleGraphics)             | Part of [MulleUI](https://github.com/MulleUI) — UIKit-shaped modular GUI libraries for mulle-objc.
| [MulleJS](https://github.com/MulleUI/MulleJS)             | 🔰 MulleJS is a JavaScript interpreter for Objective-C
| [mulle-objc-tools](https://github.com/mulle-objc/mulle-objc-tools)             | 📒 Lists mulle-objc runtime information contained in executables.

Download the latest [tar](https://github.com/MulleUI/MulleGraphicsJS/archive/refs/tags/latest.tar.gz) or [zip](https://github.com/MulleUI/MulleGraphicsJS/archive/refs/tags/latest.zip) archive and unpack it.

Install **MulleGraphicsJS** into `/usr/local` with [cmake](https://cmake.org):

``` sh
PREFIX_DIR="/usr/local"
cmake -B build                               \
      -DMULLE_SDK_PATH="${PREFIX_DIR}"       \
      -DCMAKE_INSTALL_PREFIX="${PREFIX_DIR}" \
      -DCMAKE_PREFIX_PATH="${PREFIX_DIR}"    \
      -DCMAKE_BUILD_TYPE=Release &&
cmake --build build --config Release &&
cmake --install build --config Release
```


## Author

[Nat!](https://mulle-kybernetik.com/weblog) for Mulle kybernetiK  



