#
# Makefile — Flying Grimaces After Dark module (PowerPC build)
#
# Builds a PowerPC code resource of type 'ADgm' that After Dark 3.0 on
# the iMac G3 will run natively (no 68k emulation needed). The pipeline:
#
#   flying_grimaces.c   --gcc-->  flying_grimaces.o
#   flying_grimaces.o   --ld-->   flying_grimaces.xcoff
#   flying_grimaces.xcoff --MakePEF--> flying_grimaces.pef
#   flying_grimaces.pef + .r --Rez--> flying_grimaces.bin   (MacBinary)
#
# The final .bin contains both data and resource forks, which the iMac's
# Stuffit Expander (or just dropping it on the System Folder) will decode
# into a real After Dark module file.
#

# ---- Configuration -----------------------------------------------------

# Path to your Retro68 toolchain — override on the command line if needed:
#   make RETRO68=/some/other/path
RETRO68 ?= $(HOME)/Retro68/Retro68-build/toolchain

CC      = $(RETRO68)/bin/powerpc-apple-macos-gcc
MAKEPEF = $(RETRO68)/bin/MakePEF
REZ     = $(RETRO68)/bin/Rez
RINCLUDES = $(RETRO68)/powerpc-apple-macos/RIncludes

SPRITE_DIR = sprites
TARGET = flying_grimaces.bin

SOURCES = flying_grimaces.c
HEADERS = grimace_sprites.h
RSRC    = flying_grimaces.r

# Optimize for size, target the G3's 750 PowerPC, include Mac headers
CFLAGS = -Os \
         -Wall \
         -Wno-unused-parameter \
         -I$(RETRO68)/powerpc-apple-macos/include \
         -I.

# ---- Targets -----------------------------------------------------------

.PHONY: all sprites clean install help

all: $(TARGET)

help:
	@echo "Flying Grimaces — After Dark module build (PowerPC)"
	@echo ""
	@echo "Targets:"
	@echo "  make sprites  — regenerate grimace_sprites.h from PNGs in $(SPRITE_DIR)/"
	@echo "  make          — build $(TARGET)"
	@echo "  make install  — copy $(TARGET) to the G3 (edit G3_HOST/G3_PATH)"
	@echo "  make clean    — remove build artifacts"
	@echo ""
	@echo "Override: make RETRO68=/path/to/toolchain"

sprites: $(HEADERS)

$(HEADERS): $(SPRITE_DIR)/grimace_lg_1.png \
            $(SPRITE_DIR)/grimace_lg_2.png \
            $(SPRITE_DIR)/grimace_lg_3.png \
            $(SPRITE_DIR)/grimace_lg_4.png \
            $(SPRITE_DIR)/grimace_sm_1.png \
            $(SPRITE_DIR)/grimace_sm_2.png \
            $(SPRITE_DIR)/grimace_sm_3.png \
            $(SPRITE_DIR)/grimace_sm_4.png \
            $(SPRITE_DIR)/hamburglar_1.png \
            $(SPRITE_DIR)/hamburglar_2.png
	python3 png_to_header.py $(SPRITE_DIR)

# 1. Compile to object file
flying_grimaces.o: flying_grimaces.c $(HEADERS)
	$(CC) $(CFLAGS) -c flying_grimaces.c -o flying_grimaces.o

# 2. Link as a shared object → XCOFF
flying_grimaces.xcoff: flying_grimaces.o
	$(CC) -shared flying_grimaces.o -o flying_grimaces.xcoff

# 3. Convert XCOFF → PEF
flying_grimaces.pef: flying_grimaces.xcoff
	$(MAKEPEF) flying_grimaces.xcoff -o flying_grimaces.pef

# 4. Bundle PEF + resources via Rez into a MacBinary file with both forks
$(TARGET): flying_grimaces.pef $(RSRC)
	$(REZ) -I$(RINCLUDES) \
	       $(RSRC) \
	       -t "ADgm" -c "ADrk" \
	       -o $(TARGET) \
	       --copy flying_grimaces.pef
	@echo ""
	@echo "Built $(TARGET)"
	@echo "Transfer to G3, decode with Stuffit Expander if needed,"
	@echo "and drop in System Folder:After Dark Files:"

# Optional: copy to the G3 over scp/AFP — edit G3_HOST/G3_PATH
G3_HOST ?= imac-g3.local
G3_PATH ?= "Macintosh HD/System Folder/After Dark Files/"

install: $(TARGET)
	scp $(TARGET) $(G3_HOST):$(G3_PATH)

clean:
	rm -f flying_grimaces.o flying_grimaces.xcoff flying_grimaces.pef $(TARGET)
	rm -f grimace_sprites.h
