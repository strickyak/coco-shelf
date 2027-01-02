# This is Makefile for the coco-shelf.
#
#        https://github.com/strickyak/coco-shelf
#
# The coco-shelf helps you build packages associated with Nitros9
# in a standard and (mostly) repeatable way on modern Linux machines.

# You can edit version numbers in here, to upgrade to newer packages:
include conf.mk

# Keeping go.work up-to-date really makes golang happy.
# Deduplicate by module path so vendored copies (e.g. websocket-main) don't collide.
CREATE_GO_WORK = set -x; \
    rm -f go.work && \
    go work init $$( find ./[a-z]*[a-z0-9]/ -name go.mod | grep -v /go/ | grep -v /pkg/ | sort | awk '{ f=$$0; m=""; while ((getline line < f) > 0) { if (line ~ /^module[ \t]+/) { sub(/^module[ \t]+/, "", line); sub(/[ \t\r].*/, "", line); m=line; break } } close(f); if (m != "" && !seen[m]++) { sub(/\/go\.mod$$/, "", f); print f } }' ) && \
    cat -n go.work && \
    mkdir -p bin && \
    true
    #??# cp -fv scripts/go-easy.sh bin/go && \
    #??# chmod +x bin/go
    #??#

PICO_ENV = PICO_EXAMPLES_PATH=/dev/null PICO_SDK_PATH=$S/pico-sdk

N9GOT = nitros9.got nitros9-languages.got nitros9-apps.got nitros9-games.got
N9PREREQS = $(N9GOT) nitros9-languages.done toolshed.done lwtools.done

all: all-fetches frobio.done FoenixMgr.done whippets.done copico-bonobo.done cmoc_os9.done

go.work: _FORCE_
	$(CREATE_GO_WORK)

########
##
##    run-*   targets

run-lemma: frobio.done
	make -C build-frobio run-lemma

f256-flash: run-f256jr-flash
	: "f256-flash" is the old target name.  "run-f256-flash" is the new target name.
run-f256-flash: FoenixMgr.done $(N9PREREQS)
	NITROS9DIR=$(SHELF)/nitros9 make -C nitros9/recipes/wildbits/feu flash
run-f256jr-flash: FoenixMgr.done $(N9PREREQS)
	NITROS9DIR=$(SHELF)/nitros9 make -C nitros9/recipes/wildbits/feu flash PLATFORM=jr2
run-f256k-flash: FoenixMgr.done $(N9PREREQS)
	NITROS9DIR=$(SHELF)/nitros9 make -C nitros9/recipes/wildbits/feu flash PLATFORM=k2

############################################################################

all-eou.got: eou-h6309.got eou-m6809.got eou-101-h6309.got eou-101-m6809.got
	date > $@

eou-h6309.got: inputs/eou-h6309.zip
	B=$(basename $@); rm -rf $$B
	B=$(basename $@); mkdir -p $$B
	B=$(basename $@); cd $$B && unzip ../$<
	date > $@
eou-m6809.got: inputs/eou-m6809.zip
	B=$(basename $@); rm -rf $$B
	B=$(basename $@); mkdir -p $$B
	B=$(basename $@); cd $$B && unzip ../$<
	date > $@
eou-101-h6309.got: inputs/eou-101-h6309.zip
	B=$(basename $@); rm -rf $$B
	B=$(basename $@); mkdir -p $$B
	B=$(basename $@); cd $$B && unzip ../$<
	date > $@
eou-101-m6809.got: inputs/eou-101-m6809.zip
	B=$(basename $@); rm -rf $$B
	B=$(basename $@); mkdir -p $$B
	B=$(basename $@); cd $$B && unzip ../$<
	date > $@

lwtools.got: inputs/$(COCO_LWTOOLS_TARBALL)
	set -x; test -d lwtools || { tar -xzf inputs/$(COCO_LWTOOLS_TARBALL) && mv -v $(COCO_LWTOOLS_VERSION) lwtools ; }
	date > $@
cmoc.got: inputs/$(COCO_CMOC_TARBALL)
	set -x; test -d cmoc || { tar -xzf inputs/$(COCO_CMOC_TARBALL) && mv -v $(COCO_CMOC_VERSION) cmoc ; }
	date > $@
gccretro.got: inputs/$(COCO_GCCRETRO_TARBALL) lwtools.done inputs/gcc-config-guess
	set -x; test -d gccretro || { tar -xjf inputs/$(COCO_GCCRETRO_TARBALL) && mv -v $(COCO_GCCRETRO_VERSION) gccretro && \
	      (cd gccretro && patch -p1 < ../lwtools/extra/gcc6809lw-4.6.4-9.patch) && \
	      (cd gccretro && patch -p1 < ../patches/hasty-gccretro-1.patch) ; \
	}
	mkdir -p bin
	cp -fv inputs/gcc-config-guess "gccretro/config.guess"
	cp -fv inputs/gcc-config-guess "gccretro/libjava/libltdl/config.guess"
	cp -fv inputs/gcc-config-guess "gccretro/libjava/classpath/config.guess"
	cp -fv lwtools/extra/as bin/m6809-unknown-as
	cp -fv lwtools/extra/ld bin/m6809-unknown-ld
	cp -fv lwtools/extra/ar bin/m6809-unknown-ar
	set -x; ln -sfv /bin/true bin/m6809-unknown-ranlib
	set -x; ln -sfv /bin/true bin/makeinfo
	date > $@

pico-sdk.got:
	set -x; test -d pico-sdk || { \
	  git clone --depth 1 --branch $(patsubst pico-sdk-%,%,$(COCO_PICOSDK_VERSION)) $(COCO_PICOSDK_REPO) pico-sdk && \
	  git -C pico-sdk submodule update --init --depth 1 lib/tinyusb lib/mbedtls ; \
	}
	date > "$@"

picotool.got: inputs/$(COCO_PICOTOOL_TARBALL)
	set -x; test -d picotool || { tar -xzf inputs/$(COCO_PICOTOOL_TARBALL) && mv -v $(COCO_PICOTOOL_VERSION) picotool ; }
	date > "$@"

vbcc6809.got: inputs/$(COCO_VBCC_ZIP)
	set -x; test -d vbcc6809 || unzip -q inputs/$(COCO_VBCC_ZIP)
	set -x; test -d vbcc || { cp -R vbcc6809/vbcc6809_linux/vbcc vbcc && chmod +x vbcc/bin/* ; }
	date > "$@"

############################################################################

tfr9.done: tfr9.got lwtools.done toolshed.done cmoc.done gccretro.done $(N9PREREQS) \
  all-eou.got \
  build-nitros9-L1.coco2.6809.t80.done \
  build-nitros9-L2.coco3.6809.t80.done \
  build-nitros9-flat65280.done \
  build-nitros9-deep65280.done \
  hatvan-os.done \
  FUZIX.done \
  fujinet-firmware.done \
  pico-sdk.got picotool.done
	make -C tfr9/v5 all
	date > "$@"

hatvan-os.done: hatvan-os.got minigolf.got lwtools.done toolshed.done
	make -C hatvan-os MINIGOLF_DIR="$(SHELF)/minigolf" all
	date > "$@"

gcc6809pic.done: gcc6809pic.got gccretro.done lwtools.done toolshed.done nitros9.got frobio.got
	make -C gcc6809pic SHELF="$(SHELF)" all
	cp -fv gcc6809pic/gcc6809pic bin/gcc6809pic
	date > "$@"

vbcc.done: vbcc6809.got 6809-c-benchmarks.got scripts/build-vbcc.py
	python3 scripts/build-vbcc.py \
	  --vbcc-src=vbcc6809 --vbcc-out=vbcc \
	  --benchmarks=6809-c-benchmarks --work=build-vbcc
	date > "$@"

wcc.done: nitros9-languages.got
	make -C nitros9-languages/wildbits/wdk host
	mkdir -p bin
	cp -fv \
	  nitros9-languages/wildbits/wdk/wcc/CPP/wcpp \
	  nitros9-languages/wildbits/wdk/wcc/CC09/wcc68 \
	  nitros9-languages/wildbits/wdk/wcc/COpt/wco68 \
	  nitros9-languages/wildbits/wdk/wcc/driver/wcc \
	  nitros9-languages/wildbits/wdk/was/build/unix/was \
	  nitros9-languages/wildbits/wdk/wlink/wlink \
	  nitros9-languages/wildbits/wdk/modjoin/modjoin \
	  bin/
	date > "$@"

usim.done: usim.got 6809-c-benchmarks.got lwtools.done
	mkdir -p bin
	rev=$$(git -C usim rev-parse HEAD) && \
	  "$${CXX:-c++}" -std=c++20 -O2 -g -Wall -Wextra -Werror -Iusim \
	    -DUSIM_REVISION="\"$$rev\"" \
	    6809-c-benchmarks/adapters/usim-bench.cpp \
	    usim/usim.cpp usim/memory.cpp usim/mc6809.cpp usim/mc6809in.cpp \
	    -o bin/usim
	python3 6809-c-benchmarks/tools/check-usim-neg.py --lwasm "$(SHELF)/bin/lwasm.orig" --usim "$(SHELF)/bin/usim"
	date > "$@"

gcc6809-elf.done: 6809-c-benchmarks.got
	mkdir -p inputs 6809-c-benchmarks/build
	test -e 6809-c-benchmarks/build/downloads || ln -s "$(SHELF)/inputs" 6809-c-benchmarks/build/downloads
	GCC6809_SOURCE_DIR="$(SHELF)/build-gcc6809-elf-src" \
	GCC6809_PREFIX="$(SHELF)/gcc6809-elf" \
	JOBS=$$(nproc) \
	  sh 6809-c-benchmarks/tools/build-gcc6809.sh
	date > "$@"

llvm-mc6809.done: inputs/$(COCO_LLVM_MC6809_TARBALL)
	set -x; echo "$(COCO_LLVM_MC6809_SHA256)  inputs/$(COCO_LLVM_MC6809_TARBALL)" | sha256sum -c -
	rm -rf llvm-mc6809
	mkdir -p llvm-mc6809
	tar -xf inputs/$(COCO_LLVM_MC6809_TARBALL) -C llvm-mc6809 --strip-components=1
	llvm-mc6809/bin/mc6809-clang --version
	date > "$@"

FUZIX.done: FUZIX.got gccretro.done lwtools.done
	make -C FUZIX TARGET=multicomp09 YACC="$$(command -v byacc || command -v yacc)" all
	mkdir -p FUZIX/Images/multicomp09
	( cd FUZIX/Standalone/filesystem-src && TARGET=multicomp09 ./build-filesystem -X "$(SHELF)/FUZIX/Images/multicomp09/filesys.img" 256 65535 )
	dd if=FUZIX/Standalone/filesystem-src/parttab.40M of=FUZIX/Images/multicomp09/disk.img bs=512 count=1
	dd if=/dev/zero of=FUZIX/Images/multicomp09/disk.img bs=512 seek=1 count=2047 conv=notrunc
	dd if=FUZIX/Images/multicomp09/filesys.img of=FUZIX/Images/multicomp09/disk.img bs=512 seek=2048 conv=notrunc
	dd if=/dev/zero of=FUZIX/Images/multicomp09/disk.img bs=512 seek=67584 count=10576 conv=notrunc
	date > "$@"

fujinet-firmware.done: fujinet-firmware.got
	( cd fujinet-firmware && \
	  python3 create-platformio-ini.py -n fujinet-coco-devkitc-centipede -o platformio-generated.ini -l platformio.local.ini && \
	  pio run -c platformio-generated.ini -e fujinet-coco-devkitc-centipede && \
	  pio run -c platformio-generated.ini -e fujinet-coco-devkitc-centipede -t buildfs )
	date > "$@"

turbos.done: turbos.got tfr9.got lwtools.done
	make -C turbos/ports/turbo9sim TURBOSDIR=$S/turbos
	date > "$@"

copico-bonobo.done: copico-bonobo.got picotool.done pico-sdk.got nekotos.done
	make -C copico-bonobo/v2.4/tether all install
	: DISABLE : rm -rf copico-bonobo/v2.4/firmware/build-c/*
	mkdir -p copico-bonobo/v2.4/firmware/build-c/ lib
	make -C copico-bonobo/v2.4/firmware
	: #cd copico-bonobo/v2.4/firmware/build-c/ && \
	: #    $(PICO_ENV) cmake ../c/
	: #$(PICO_ENV) make -j4 -C copico-bonobo/v2.4/firmware/build-c/
	: we dont really have a better place to copy it to, yet :
	cp -fv copico-bonobo/v2.4/firmware/build-c/bonobo.uf2 lib/
	date > "$@"

nekotos.done: nekotos.got gccretro.done frobio.done
	make -C nekotos
	date > "$@"

picotool.done: picotool.got pico-sdk.got
	rm -rf build-picotool
	mkdir -p build-picotool bin
	cd build-picotool && \
        $(PICO_ENV) cmake ../picotool \
           -D'PICO_SDK_PATH'="$S/pico-sdk" \
           -DCMAKE_INSTALL_PREFIX=$S/lib -DPICOTOOL_FLAT_INSTALL=1
	cd build-picotool && \
        $(PICO_ENV) cmake --build .
	cd build-picotool && \
        $(PICO_ENV) cmake --install .
	cp -fv build-picotool/picotool bin/
	date > "$@"

whippets.done: whippets.got frobio.done gomar.got
	make -C whippets
	date > "$@"
ifdef KEEP
	: keeping /tmp/for-hasty-* files.
else
	rm -rf /tmp/for-hasty-*
	make -C whippets clean
endif

frobio.done: frobio.got cmoc.done \
  build-nitros9-L1.coco2.6809.t80.done \
  build-nitros9-L2.coco3.6809.t80.done \
  build-nitros9-L2.coco3.6309.t80.done \
  gccretro.done all-eou.got nekotos.got
	ln -sfv m6809-unknown-$(COCO_GCCRETRO_VERSION) bin/gcc6809
	mkdir -p build-frobio
	cd build-frobio && ../frobio/frob3/configure --nitros9="$(SHELF)/nitros9"
	make -C build-frobio
	date > frobio.done

FoenixMgr.done: FoenixMgr.got
	echo 'set -x; python3 "$$@"' > bin/python && chmod +x bin/python
	set -x; for x in FoenixMgr/tools/sh/*; do y=$$(basename $$x); ( sh gen-sh-prelude.sh ; cat $$x ) >bin/$$y; chmod +x bin/$$y; done
	date > FoenixMgr.done

toolshed.done: toolshed.got lwtools.done
	cp -v scripts/md5.sh bin/md5
	chmod +x bin/md5
	make -C toolshed -C build/unix DESTDIR="$$SHELF" all
	make -C toolshed -C build/unix DESTDIR="$$SHELF" install
	( cd bin && for x in `find ../usr/bin/ ../usr/local/bin/ -type f -print` ; do ln -sfv "$$x" .; done )
	make -C toolshed -C cocoroms DESTDIR="$$SHELF"
	make -C toolshed -C hdbdos DESTDIR="$$SHELF"
	date > toolshed.done

nitros9-languages.done: $(N9GOT) toolshed.done lwtools.done
	NITROS9DIR=$(SHELF)/nitros9 make -C nitros9-languages/c3 install PREFIX="$(SHELF)"
	date > $@

# Build a nitros9 recipe out-of-tree in build-nitros9-<variant>/ so all .obj/.lib/.mods/.sys,
# .map/.list, bootfile, kerneltrack, buildinfo, and .dsk outputs stay isolated per variant.
# Usage: $(call BUILD_NITROS9_RECIPE,<build-dir>,<recipe-subpath>,<make-vars>[,<extra-mak>])
define BUILD_NITROS9_RECIPE
	mkdir -p $(1)
	test ! -f $(SHELF)/nitros9/recipes/$(2)/defsfile || ln -sf $(SHELF)/nitros9/recipes/$(2)/defsfile $(1)/defsfile
	test ! -f $(SHELF)/nitros9/recipes/$(2)/recipe.mak || ln -sf $(SHELF)/nitros9/recipes/$(2)/recipe.mak $(1)/recipe.mak
	printf '%s\n' $(foreach v,$(3),'$(v)') 'include $(SHELF)/nitros9/recipes/$(2)/makefile' $(if $(4),'include $(SHELF)/$(4)') > $(1)/Makefile
	NITROS9DIR=$(SHELF)/nitros9 GIT_DIR=$(SHELF)/nitros9/.git \
	  make -C $(1) -I $(SHELF)/nitros9/recipes/$(2)
endef

build-nitros9-L1.coco2.6809.t80.done: $(N9PREREQS)
	$(call BUILD_NITROS9_RECIPE,build-nitros9-L1.coco2.6809.t80,coco/floppy,TRACKS=80)
	date > $@

build-nitros9-L2.coco3.6809.t80.done: $(N9PREREQS) patches/nitros9-coco3-extra.mak
	$(call BUILD_NITROS9_RECIPE,build-nitros9-L2.coco3.6809.t80,coco3/floppy,CPU=6809 TRACKS=80,patches/nitros9-coco3-extra.mak)
	date > $@

build-nitros9-L2.coco3.6309.t80.done: $(N9PREREQS) patches/nitros9-coco3-extra.mak
	$(call BUILD_NITROS9_RECIPE,build-nitros9-L2.coco3.6309.t80,coco3/floppy,CPU=6309 TRACKS=80,patches/nitros9-coco3-extra.mak)
	date > $@

build-nitros9-flat65280.done: $(N9PREREQS)
	$(call BUILD_NITROS9_RECIPE,build-nitros9-flat65280,flat65280,)
	date > $@

build-nitros9-deep65280.done: $(N9PREREQS)
	$(call BUILD_NITROS9_RECIPE,build-nitros9-deep65280,deep65280,)
	date > $@

lwtools.done: lwtools.got
	make -C lwtools PREFIX="$(SHELF)" all
	make -C lwtools PREFIX="$(SHELF)" install
	set -x; test -z "$$(find bin -name lwasm  -size +10k)" || ( \
        mv -fv bin/lwasm bin/lwasm.orig && \
        cp -fv scripts/lwasm-with-listing.sh bin/lwasm && \
        chmod +x bin/lwasm \
      )
	date > lwtools.done

cmoc.done: cmoc.got lwtools.done
	cd cmoc && ./configure --prefix="$(SHELF)"
	make -C cmoc PREFIX="$(SHELF)" all
	make -C cmoc PREFIX="$(SHELF)" install
	date > cmoc.done

cmoc_os9.done: cmoc_os9.got cmoc.done lwtools.done
	make -C cmoc_os9 libs
	date > cmoc_os9.done

gccretro.done: gccretro.got lwtools.done
	echo PATH -- $$PATH -- PATH
	which makeinfo
	mkdir -p build-gccretro
	SHELF=`pwd`; cd build-gccretro && PATH="$(PATH)" ../gccretro/configure \
        --prefix="$$SHELF" \
        --enable-languages=c \
        --target=m6809-unknown \
        --disable-libada \
        --program-prefix=m6809-unknown- \
        --enable-obsolete \
        --disable-threads \
        --disable-nls \
        --disable-libssp \
        --with-as="$$SHELF/bin/m6809-unknown-as" \
        --with-ld="$$SHELF/bin/m6809-unknown-ld" \
        --with-ar="$$SHELF/bin/m6809-unknown-ar" \
        ##
	make -j2 -C build-gccretro MAKEINFO=true all-gcc
	cd build-gccretro && echo "// This is a kludge, not the real limits.h" > gcc/include-fixed/limits.h
	make -j2 -C build-gccretro MAKEINFO=true all-target-libgcc
	make -C build-gccretro MAKEINFO=true install-gcc
	make -C build-gccretro MAKEINFO=true install-target-libgcc
	:
	rm -f bin/gcc6809
	ln -sfv m6809-unknown-$(COCO_GCCRETRO_VERSION) bin/gcc6809
	:
	date > gccretro.done

############################################################################

all-fetches: all-inputs all-gits

all-gits: \
  FoenixMgr.got \
  toolshed.got \
  nitros9.got \
  nitros9-languages.got \
  nitros9-apps.got \
  nitros9-games.got \
  gomar.got \
  whippets.got \
  frobio.got \
  nekotos.got \
  copico-bonobo.got \
  copico-centipede.got \
  borges-saver.got \
  collatz.got \
  gcc6809pic.got \
  hatvan-os.got \
  minigolf.got \
  6809-c-benchmarks.got \
  usim.got \
  FUZIX.got \
  fujinet-apps.got  fujinet-config.got  fujinet-firmware.got  fujinet-hardware.got  \
  fujinet-lib.got  fujinet-pc.got  fujinet-platformio.got  spectranet.got   \
  atari800.got \
  cmoc_os9.got \
  ##

FoenixMgr.got:
	B=$(basename $@); set -x; test -d $$B || git clone $(COCO_FOENIXMGR_REPO) $$B
	date > $@
toolshed.got:
	B=$(basename $@); set -x; test -d $$B || git clone $(COCO_TOOLSHED_REPO) $$B
	date > $@
nitros9.got:
	B=$(basename $@); set -x; test -d $$B || git clone $(COCO_NITROS9_REPO) $$B
	date > $@
nitros9-languages.got:
	B=$(basename $@); set -x; test -d $$B || git clone $(COCO_NITROS9_LANGUAGES_REPO) $$B
	date > $@
nitros9-apps.got:
	B=$(basename $@); set -x; test -d $$B || git clone $(COCO_NITROS9_APPS_REPO) $$B
	date > $@
nitros9-games.got:
	B=$(basename $@); set -x; test -d $$B || git clone $(COCO_NITROS9_GAMES_REPO) $$B
	date > $@
gomar.got:
	B=$(basename $@); set -x; test -d $$B || git clone $(COCO_GOMAR_REPO) $$B
	$(CREATE_GO_WORK)
	date > $@
frobio.got:
	B=$(basename $@); set -x; test -d $$B || git clone $(COCO_FROBIO_REPO) $$B
	$(CREATE_GO_WORK)
	date > $@
whippets.got:
	B=$(basename $@); set -x; test -d $$B || git clone $(COCO_WHIPPETS_REPO) $$B
	$(CREATE_GO_WORK)
	date > $@
nekotos.got:
	B=$(basename $@); set -x; test -d $$B || git clone $(COCO_NEKOT_REPO) $$B
	$(CREATE_GO_WORK)
	date > $@
copico-bonobo.got:
	B=$(basename $@); set -x; test -d $$B || git clone $(COCO_BONOBO_REPO) $$B
	$(CREATE_GO_WORK)
	date > $@
copico-centipede.got:
	B=$(basename $@); set -x; test -d $$B || git clone $(COCO_CENTIPEDE_REPO) $$B
	$(CREATE_GO_WORK)
	date > $@
tfr9.got:
	B=$(basename $@); set -x; test -d $$B || git clone $(COCO_TFR9_REPO) $$B
	$(CREATE_GO_WORK)
	date > $@
turbos.got:
	B=$(basename $@); set -x; test -d $$B || git clone $(COCO_TURBOS_REPO) $$B
	date > $@
godo-client.got:
	B=$(basename $@); set -x; test -d $$B || git clone $(COCO_GODOCLIENT_REPO) $$B
	$(CREATE_GO_WORK)
	date > $@
borges-saver.got:
	B=$(basename $@); set -x; test -d $$B || git clone $(COCO_BORGES_SAVER_REPO) $$B
	$(CREATE_GO_WORK)
	date > $@
collatz.got:
	B=$(basename $@); set -x; test -d $$B || git clone $(COCO_COLLATZ_REPO) $$B
	date > $@
gcc6809pic.got:
	B=$(basename $@); set -x; test -d $$B || git clone $(COCO_GCC6809PIC_REPO) $$B
	date > $@
hatvan-os.got:
	B=$(basename $@); set -x; test -d $$B || git clone $(COCO_HATVAN_REPO) $$B
	$(CREATE_GO_WORK)
	date > $@
minigolf.got:
	B=$(basename $@); set -x; test -d $$B || git clone $(COCO_MINIGOLF_REPO) $$B
	$(CREATE_GO_WORK)
	date > $@
6809-c-benchmarks.got:
	B=$(basename $@); set -x; test -d $$B || git clone -b $(COCO_6809_C_BENCHMARKS_BRANCH) $(COCO_6809_C_BENCHMARKS_REPO) $$B
	date > $@
usim.got:
	set -x; test -d usim || { \
	  mkdir -p usim && \
	  git -C usim init && \
	  git -C usim remote add origin $(COCO_USIM_REPO) && \
	  git -C usim fetch --depth 1 origin $(COCO_USIM_COMMIT) && \
	  git -C usim checkout --detach FETCH_HEAD ; \
	}
	date > $@
FUZIX.got: patches/fuzix-multicomp09-256k.patch
	set -x; test -d FUZIX || { \
	  git clone $(COCO_FUZIX_REPO) FUZIX && \
	  git -C FUZIX checkout -b work-multicomp09-256k $(COCO_FUZIX_COMMIT) && \
	  git -C FUZIX apply ../patches/fuzix-multicomp09-256k.patch ; \
	}
	date > $@

fujinet-apps.got:
	B=$(basename $@); set -x; test -d $$B || git clone $(FUJINET_APPS_REPO) $$B
	date > $@
fujinet-config.got:
	B=$(basename $@); set -x; test -d $$B || git clone $(FUJINET_CONFIG_REPO) $$B
	date > $@
fujinet-firmware.got:
	B=$(basename $@); set -x; test -d $$B || git clone $(FUJINET_FIRMWARE_REPO) $$B
	date > $@
fujinet-hardware.got:
	B=$(basename $@); set -x; test -d $$B || git clone $(FUJINET_HARDWARE_REPO) $$B
	date > $@
fujinet-lib.got:
	B=$(basename $@); set -x; test -d $$B || git clone $(FUJINET_LIB_REPO) $$B
	date > $@
fujinet-pc.got:
	B=$(basename $@); set -x; test -d $$B || git clone $(FUJINET_PC_REPO) $$B
	date > $@
fujinet-platformio.got:
	B=$(basename $@); set -x; test -d $$B || git clone $(FUJINET_PLATFORMIO_REPO) $$B
	date > $@
spectranet.got:
	B=$(basename $@); set -x; test -d $$B || git clone $(FUJINET_SPECTRANET_REPO) $$B
	date > $@
atari800.got:
	B=$(basename $@); set -x; test -d $$B || git clone $(FUJINET_ATARI800_REPO) $$B
	date > $@
cmoc_os9.got:
	B=$(basename $@); set -x; test -d $$B || git clone $(COCO_CMOC_OS9_REPO) $$B
	date > $@


############################################################################

all-inputs:  \
  inputs/gcc-config-guess \
  inputs/$(COCO_LWTOOLS_TARBALL) \
  inputs/$(COCO_CMOC_TARBALL) \
  inputs/$(COCO_GCCRETRO_TARBALL) \
  inputs/eou-h6309.zip \
  inputs/eou-m6809.zip \
  inputs/eou-101-h6309.zip \
  inputs/eou-101-m6809.zip \
  inputs/$(COCO_PICOTOOL_TARBALL) \
  inputs/$(COCO_VBCC_ZIP) \
  inputs/$(COCO_LLVM_MC6809_TARBALL) \
  ##

inputs/gcc-config-guess:
	mkdir -p inputs
	# set -x; test -s $@ || curl 'http://git.savannah.gnu.org/gitweb/?p=config.git;a=blob_plain;f=config.guess;hb=HEAD' > $@
	set -x; test -s $@ || curl 'http://pizga.net/inputs/gcc-config-guess' > $@
	expr 33333 '<' $$( wc -c < $@ ) || ( mv $@ $@.BAD ; exit 13 )
inputs/$(COCO_LWTOOLS_TARBALL):
	mkdir -p inputs
	set -x; test -s $@ || curl $(COCO_LWTOOLS_URL) > $@
	expr 33333 '<' $$( wc -c < $@ ) || ( mv $@ $@.BAD ; exit 13 )
inputs/$(COCO_CMOC_TARBALL):
	mkdir -p inputs
	set -x; test -s $@ || curl $(COCO_CMOC_URL) > $@
	expr 33333 '<' $$( wc -c < $@ ) || ( mv $@ $@.BAD ; exit 13 )
inputs/$(COCO_GCCRETRO_TARBALL):
	mkdir -p inputs
	set -x; test -s $@ || curl $(COCO_GCCRETRO_URL) > $@
	expr 33333 '<' $$( wc -c < $@ ) || ( mv $@ $@.BAD ; exit 13 )

inputs/$(COCO_PICOTOOL_TARBALL):
	mkdir -p inputs
	set -x; test -s $@ || curl -L $(COCO_PICOTOOL_URL) > $@
	expr 33333 '<' $$( wc -c < $@ ) || ( mv $@ $@.BAD ; exit 13 )
inputs/$(COCO_VBCC_ZIP):
	mkdir -p inputs
	set -x; test -s $@ || curl -fL $(COCO_VBCC_URL) > $@
	expr 33333 '<' $$( wc -c < $@ ) || ( mv $@ $@.BAD ; exit 13 )
inputs/$(COCO_LLVM_MC6809_TARBALL):
	mkdir -p inputs
	set -x; test -s $@ || curl -fL --retry 3 $(COCO_LLVM_MC6809_URL) > $@
	echo "$(COCO_LLVM_MC6809_SHA256)  $@" | sha256sum -c - || ( mv $@ $@.BAD ; exit 13 )

inputs/eou-h6309.zip:
	mkdir -p inputs
	set -x; test -s $@ || curl $(EOU_H6309_URL) > $@
	expr 33333 '<' $$( wc -c < $@ ) || ( mv $@ $@.BAD ; exit 13 )
inputs/eou-m6809.zip:
	mkdir -p inputs
	set -x; test -s $@ || curl $(EOU_M6809_URL) > $@
	expr 33333 '<' $$( wc -c < $@ ) || ( mv $@ $@.BAD ; exit 13 )
inputs/eou-101-h6309.zip:
	mkdir -p inputs
	set -x; test -s $@ || curl $(EOU_101_H6309_URL) > $@
	expr 33333 '<' $$( wc -c < $@ ) || ( mv $@ $@.BAD ; exit 13 )
inputs/eou-101-m6809.zip:
	mkdir -p inputs
	set -x; test -s $@ || curl $(EOU_101_M6809_URL) > $@
	expr 33333 '<' $$( wc -c < $@ ) || ( mv $@ $@.BAD ; exit 13 )

############################################################################

clean-shelf:
	rm -rf build-* done-* *.got *.done go.work
	rm -rf bin share lib libexec usr include .cache
	rm -rf cmoc frobio gccretro lwtools m6809-unknown toolshed FoenixMgr
	rm -rf nitros9 nitros9-languages nitros9-apps nitros9-games
	rm -rf eou-*h6309 eou-*m6809 gomar whippets
	rm -rf nekotos copico-bonobo pico-sdk picotool
	rm -rf tfr9 turbos cmoc_os9
	rm -rf .config copico-centipede fujinet-* spectranet collatz borges-saver atari800 gcc6809-elf gcc6809pic 6809-c-benchmarks usim vbcc vbcc6809 llvm-mc6809
	##

_FORCE_:
