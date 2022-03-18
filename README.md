# MulleGraphicsJS

#### 🌟 MulleGraphicsJS javascript support

Do HTML5 canvas like drawing on MulleGraphics with Javascript.


MulleJS builds on the MulleObjCStandardFoundation, so basic classes like
NSString and NSArray are available.


### You are here

![Overview](overview.dot.svg)



## Add

Use [mulle-sde](//github.com/mulle-sde) to add MulleGraphicsJS to your project:

``` console
mulle-sde dependency add --c --github MulleUI MulleGraphicsJS
```

## Install

### mulle-sde

Use [mulle-sde](//github.com/mulle-sde) to build and install MulleGraphicsJS
and all its dependencies:

```
mulle-sde install --prefix /usr/local \
   https://github.com/MulleUI/MulleGraphicsJS/archive/latest.tar.gz
```

### Manual Installation


Install the requirements:

Requirements                                      | Description
--------------------------------------------------|-----------------------
[some-requirement](//github.com/some/requirement) | Some requirement

Install into `/usr/local`:

``` sh
cmake -B build \
      -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_PREFIX_PATH=/usr/local \
      -DCMAKE_BUILD_TYPE=Release &&
cmake --build build --config Release &&
cmake --install build --config Release
```

### Steal

Read [STEAL.md](//github.com/mulle-c11/dox/STEAL.md) on how to steal the
source code and incorporate it in your own projects.
