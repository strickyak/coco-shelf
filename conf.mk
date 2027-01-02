# This is conf.mk for the coco-shelf.
#
# You can edit version numbers to upgrade packages.

S:=$(shell pwd)
OLD_PATH:=$(shell echo $$PATH)
export SHELF:=$S
# Putting this 1st seems to make PATH work.
export SHELL:=/bin/bash
# Add coco-shelf/bin at front of PATH.
export PATH:=$S/bin:$(OLD_PATH)

PIZGA_MIRROR_URL:=http://pizga.net/inputs

# You have some options, how to clone repositories from github.
# If you append "ANON=1" to the end of your "make" line,
# we will clone the gits anonymously.
# If you don't do that, you will need to have your ssh key for github
# in your ssh-agent.

ifdef ANON

# To fetch anonymously without any ssh key in your ssh-agent:
REPO_PREFIX=https://github.com/
REPO_SUFFIX=

else

# To fetch with your github login, using the key in your ssh-agent:
REPO_PREFIX=git@github.com:
REPO_SUFFIX=.git

endif

# Configure the origins of the gits.
COCO_FOENIXMGR_REPO:=$(REPO_PREFIX)pweingar/FoenixMgr$(REPO_SUFFIX)
COCO_TOOLSHED_REPO:=$(REPO_PREFIX)nitros9project/toolshed$(REPO_SUFFIX)
COCO_NITROS9_REPO:=$(REPO_PREFIX)nitros9project/nitros9$(REPO_SUFFIX)
COCO_NITROS9_LANGUAGES_REPO:=$(REPO_PREFIX)nitros9project/nitros9-languages$(REPO_SUFFIX)
COCO_NITROS9_APPS_REPO:=$(REPO_PREFIX)nitros9project/nitros9-apps$(REPO_SUFFIX)
COCO_NITROS9_GAMES_REPO:=$(REPO_PREFIX)nitros9project/nitros9-games$(REPO_SUFFIX)
COCO_FROBIO_REPO:=$(REPO_PREFIX)strickyak/frobio$(REPO_SUFFIX)
COCO_GOMAR_REPO:=$(REPO_PREFIX)strickyak/gomar$(REPO_SUFFIX)
COCO_WHIPPETS_REPO:=$(REPO_PREFIX)strickyak/whippets$(REPO_SUFFIX)
COCO_NEKOT_REPO:=$(REPO_PREFIX)strickyak/nekotos$(REPO_SUFFIX)
COCO_BONOBO_REPO:=$(REPO_PREFIX)strickyak/copico-bonobo$(REPO_SUFFIX)
COCO_CENTIPEDE_REPO:=$(REPO_PREFIX)strickyak/copico-centipede$(REPO_SUFFIX)
COCO_GODOCLIENT_REPO:=$(REPO_PREFIX)strickyak/godo-client$(REPO_SUFFIX)
COCO_TFR9_REPO:=$(REPO_PREFIX)strickyak/tfr9$(REPO_SUFFIX)
COCO_TURBOS_REPO:=$(REPO_PREFIX)boisy/turbos$(REPO_SUFFIX)
COCO_CMOC_OS9_REPO:=$(REPO_PREFIX)nitros9project/cmoc_os9$(REPO_SUFFIX)
COCO_BORGES_SAVER_REPO:=$(REPO_PREFIX)strickyak/borges-saver$(REPO_SUFFIX)
COCO_COLLATZ_REPO:=$(REPO_PREFIX)strickyak/collatz$(REPO_SUFFIX)
COCO_GCC6809PIC_REPO:=$(REPO_PREFIX)strickyak/gcc6809pic$(REPO_SUFFIX)
COCO_HATVAN_REPO:=$(REPO_PREFIX)strickyak/hatvan-os$(REPO_SUFFIX)
COCO_MINIGOLF_REPO:=$(REPO_PREFIX)strickyak/minigolf$(REPO_SUFFIX)
COCO_6809_C_BENCHMARKS_REPO:=$(REPO_PREFIX)strickyak/6809-c-benchmarks$(REPO_SUFFIX)
COCO_6809_C_BENCHMARKS_BRANCH:=work-minigolf
COCO_USIM_REPO:=https://github.com/markrvmurray/usim.git
COCO_USIM_COMMIT:=f3861db69b88aec841787abe1ebc4b9a3b1a6b09
# FUZIX pinned to pre-compiler-switch commit compatible with gcc6809 (plus patches/fuzix-multicomp09-256k.patch).
COCO_FUZIX_REPO:=https://codeberg.org/EtchedPixels/FUZIX.git
COCO_FUZIX_COMMIT:=6fb7b22ab

# Fujinet Github Section
# fujinet-apps  fujinet-config  fujinet-firmware  fujinet-hardware  fujinet-lib  fujinet-pc  fujinet-platformio  spectranet
FUJINET_APPS_REPO:=$(REPO_PREFIX)FujiNetWIFI/fujinet-apps$(REPO_SUFFIX)
FUJINET_CONFIG_REPO:=$(REPO_PREFIX)FujiNetWIFI/fujinet-config$(REPO_SUFFIX)
FUJINET_FIRMWARE_REPO:=$(REPO_PREFIX)FujiNetWIFI/fujinet-firmware$(REPO_SUFFIX)
FUJINET_HARDWARE_REPO:=$(REPO_PREFIX)FujiNetWIFI/fujinet-hardware$(REPO_SUFFIX)
FUJINET_LIB_REPO:=$(REPO_PREFIX)FujiNetWIFI/fujinet-lib$(REPO_SUFFIX)
FUJINET_PC_REPO:=$(REPO_PREFIX)FujiNetWIFI/fujinet-pc$(REPO_SUFFIX)
FUJINET_PLATFORMIO_REPO:=$(REPO_PREFIX)FujiNetWIFI/fujinet-platformio$(REPO_SUFFIX)
FUJINET_SPECTRANET_REPO:=$(REPO_PREFIX)FujiNetWIFI/spectranet$(REPO_SUFFIX)
FUJINET_ATARI800_REPO:=$(REPO_PREFIX)atari800/atari800$(REPO_SUFFIX)

# Configure the versions of the tarballs.
COCO_LWTOOLS_VERSION:=lwtools-4.26
COCO_CMOC_VERSION:=cmoc-0.1.103
COCO_GCCRETRO_VERSION:=gcc-4.6.4
COCO_PICOSDK_VERSION:=pico-sdk-2.3.1
COCO_PICOTOOL_VERSION:=picotool-2.3.1
COCO_VBCC_VERSION:=vbcc6809_20260125
COCO_LLVM_MC6809_VERSION:=SNAPSHOT-20261213

# Add the extensions found on the tarballs.
COCO_LWTOOLS_TARBALL=$(COCO_LWTOOLS_VERSION).tar.gz
COCO_CMOC_TARBALL=$(COCO_CMOC_VERSION).tar.gz
COCO_GCCRETRO_TARBALL=$(COCO_GCCRETRO_VERSION).tar.bz2
COCO_PICOTOOL_TARBALL=$(COCO_PICOTOOL_VERSION).tar.gz
COCO_VBCC_ZIP=$(COCO_VBCC_VERSION).zip
COCO_LLVM_MC6809_TARBALL=mc6809-toolchain-$(COCO_LLVM_MC6809_VERSION)-linux-x86_64.tar.xz
COCO_LLVM_MC6809_SHA256:=383745feef3366018f89cffaf9055dabc59365c694e53fc26c2ce7664ae01b10

##################################################################################

# URLS for the tarballs.

# Official GitHub repo / release tarball for Pico SDK and picotool:
COCO_PICOSDK_REPO:=https://github.com/raspberrypi/pico-sdk.git
COCO_PICOTOOL_URL:='https://github.com/raspberrypi/picotool/releases/download/$(patsubst picotool-%,%,$(COCO_PICOTOOL_VERSION))/$(COCO_PICOTOOL_TARBALL)'
# Always use MIRROR for gccretro (ftp.gnu.org was way too slow):
COCO_GCCRETRO_URL:='$(PIZGA_MIRROR_URL)/$(COCO_GCCRETRO_TARBALL)'
COCO_VBCC_URL:='https://pizga.net/inputs/$(COCO_VBCC_ZIP)'
COCO_LLVM_MC6809_URL:='https://github.com/markrvmurray/llvm-mc6809/releases/download/$(COCO_LLVM_MC6809_VERSION)/$(COCO_LLVM_MC6809_TARBALL)'

ifdef MIRROR

# MIRROR version:
COCO_CMOC_URL:='$(PIZGA_MIRROR_URL)/$(COCO_CMOC_TARBALL)'
COCO_LWTOOLS_URL:='$(PIZGA_MIRROR_URL)/$(COCO_LWTOOLS_TARBALL)'

EOU_H6309_URL:='$(PIZGA_MIRROR_URL)/eou-h6309.zip'
EOU_M6809_URL:='$(PIZGA_MIRROR_URL)/eou-m6809.zip'
EOU_101_H6309_URL:='$(PIZGA_MIRROR_URL)/eou-101-h6309.zip'
EOU_101_M6809_URL:='$(PIZGA_MIRROR_URL)/eou-101-m6809.zip'

else

# Non-MIRROR version:

# CMOC: Permalink # http://sarrazip.com/dev/cmoc.html
# CMOC: OBTW # http://gvlsywt.cluster051.hosting.ovh.net/dev/cmoc.html (since Google doesn't know it)
COCO_CMOC_URL:="http://gvlsywt.cluster051.hosting.ovh.net/dev/$(COCO_CMOC_TARBALL)"

COCO_LWTOOLS_URL:="http://www.lwtools.ca/releases/lwtools/$(COCO_LWTOOLS_TARBALL)"

EOU_H6309_URL:='http://www.lcurtisboyle.com/nitros9/EOU_Version%201_0_0_(6309_ONLY)_12-02-2022.zip'
EOU_M6809_URL:='http://www.lcurtisboyle.com/nitros9/EOU_Version%201_0_0_(6809_ONLY)_12-02-2022.zip'
EOU_101_H6309_URL:='http://www.lcurtisboyle.com/nitros9/EOU_Version1_0_1_(6309_ONLY)_04-07-2024.zip'
EOU_101_M6809_URL:='http://www.lcurtisboyle.com/nitros9/EOU_Version1_0_1_(6809_ONLY)_04-07-2024.zip'

endif
