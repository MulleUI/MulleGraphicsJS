# MulleGraphicsJS

Part of [MulleUI](https://github.com/MulleUI) — UIKit-shaped modular GUI libraries for mulle-objc.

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

* [Coder Guide](asset/howto/coder/mulle-graphics-js)
* [Debugger Guide](asset/howto/debugger/mulle-graphics-js)
* [Verifier Guide](asset/howto/verifier/mulle-graphics-js)




### You are here

![Overview](overview.dot.svg)





## Add

Use [mulle-sde](https://mulle-sde.github.io/) to add MulleGraphicsJS to your project:

``` sh
mulle-sde add github:MulleUI/MulleGraphicsJS
```

To only add the sources of MulleGraphicsJS with dependency
sources use [clib](https://github.com/clibs/clib):


``` sh
clib install --out src/MulleUI MulleUI/MulleGraphicsJS
```

Add `-isystem src/MulleUI` to your `CFLAGS` and compile all the sources that were downloaded with your project.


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



