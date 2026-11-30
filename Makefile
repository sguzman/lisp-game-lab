SHELL := /bin/sh
SBCL ?= sbcl
EMACS ?= emacs
CC ?= cc
BUILD := build
UNAME := $(shell uname -s)
ifeq ($(OS),Windows_NT)
SHIM := $(BUILD)/lab-raylib.dll
SHARED := -shared -Wl,--export-all-symbols
EXE := .exe
else ifeq ($(UNAME),Darwin)
SHIM := $(BUILD)/liblab-raylib.dylib
SHARED := -dynamiclib
else
SHIM := $(BUILD)/liblab-raylib.so
SHARED := -shared
endif

.PHONY: check test style format native abi run smoke render render-smoke live live-smoke assets assets-smoke console console-smoke objects objects-smoke rooms rooms-smoke audio audio-smoke bench-build bench-headless bench-graphics release clean

check: style test abi

test:
	$(SBCL) --noinform --non-interactive --load scripts/test.lisp

style:
	$(EMACS) --batch -Q --script scripts/style.el

format:
	LAB_FORMAT=1 $(EMACS) --batch -Q --script scripts/style.el

native: $(SHIM)

$(SHIM): native/raylib-bridge.c
	mkdir -p $(BUILD)
	$(CC) $(CPPFLAGS) $(CFLAGS) -std=c11 -Wall -Wextra -Werror -fPIC $(SHARED) -o $@ $< $$(pkg-config --cflags --libs raylib) $(LDFLAGS)

abi: native
	LAB_RAYLIB_BRIDGE="$(abspath $(SHIM))" $(SBCL) --noinform --non-interactive --load scripts/abi.lisp

run: native
	LAB_RAYLIB_BRIDGE="$(abspath $(SHIM))" $(SBCL) --noinform --non-interactive --load scripts/run.lisp

smoke: native
	LAB_RAYLIB_BRIDGE="$(abspath $(SHIM))" LAB_SMOKE=1 $(SBCL) --noinform --non-interactive --load scripts/run.lisp

render: native
	LAB_RAYLIB_BRIDGE="$(abspath $(SHIM))" $(SBCL) --noinform --non-interactive --load scripts/render.lisp

render-smoke: native
	LAB_RAYLIB_BRIDGE="$(abspath $(SHIM))" LAB_SMOKE=1 $(SBCL) --noinform --non-interactive --load scripts/render.lisp

live: native
	LAB_RAYLIB_BRIDGE="$(abspath $(SHIM))" $(SBCL) --noinform --non-interactive --load scripts/live.lisp

live-smoke: native
	LAB_RAYLIB_BRIDGE="$(abspath $(SHIM))" LAB_SMOKE=1 $(SBCL) --noinform --non-interactive --load scripts/live.lisp

assets: native
	LAB_RAYLIB_BRIDGE="$(abspath $(SHIM))" $(SBCL) --noinform --non-interactive --load scripts/assets.lisp

assets-smoke: native
	LAB_RAYLIB_BRIDGE="$(abspath $(SHIM))" LAB_SMOKE=1 $(SBCL) --noinform --non-interactive --load scripts/assets.lisp

console: native
	LAB_RAYLIB_BRIDGE="$(abspath $(SHIM))" $(SBCL) --noinform --non-interactive --load scripts/console.lisp

console-smoke: native
	LAB_RAYLIB_BRIDGE="$(abspath $(SHIM))" LAB_SMOKE=1 $(SBCL) --noinform --non-interactive --load scripts/console.lisp

objects: native
	LAB_RAYLIB_BRIDGE="$(abspath $(SHIM))" $(SBCL) --noinform --non-interactive --load scripts/objects.lisp

objects-smoke: native
	LAB_RAYLIB_BRIDGE="$(abspath $(SHIM))" LAB_SMOKE=1 $(SBCL) --noinform --non-interactive --load scripts/objects.lisp

rooms: native
	LAB_RAYLIB_BRIDGE="$(abspath $(SHIM))" $(SBCL) --noinform --non-interactive --load scripts/rooms.lisp

rooms-smoke: native
	LAB_RAYLIB_BRIDGE="$(abspath $(SHIM))" LAB_SMOKE=1 $(SBCL) --noinform --non-interactive --load scripts/rooms.lisp

audio: native
	LAB_RAYLIB_BRIDGE="$(abspath $(SHIM))" $(SBCL) --noinform --non-interactive --load scripts/audio.lisp

audio-smoke: native
	LAB_RAYLIB_BRIDGE="$(abspath $(SHIM))" LAB_SMOKE=1 $(SBCL) --noinform --non-interactive --load scripts/audio.lisp

bench-build:
	sh scripts/bench-build.sh

bench-headless:
	$(SBCL) --noinform --non-interactive --load scripts/benchmarks.lisp

bench-graphics: native
	LAB_RAYLIB_BRIDGE="$(abspath $(SHIM))" LAB_BENCH_GRAPHICS=1 $(SBCL) --noinform --non-interactive --load scripts/benchmarks.lisp

release: native
	mkdir -p $(BUILD)/release/assets
	cp $(SHIM) $(BUILD)/release/
	cp assets/04-assets/high.wav $(BUILD)/release/assets/effect.wav
	cp assets/08-audio/ambience.wav $(BUILD)/release/assets/ambience.wav
	cp LICENSE $(BUILD)/release/LICENSE
	$(SBCL) --noinform --non-interactive --load scripts/release.lisp

clean:
	rm -rf $(BUILD)

# Separate showcase ABI; the original experiments keep their native bridge.
SHOWCASE_SHIM := $(subst lab-raylib,showcase-raylib,$(SHIM))

.PHONY: showcase showcase-smoke showcase-test
$(SHOWCASE_SHIM): native/showcase-bridge.c
	mkdir -p $(BUILD)
	$(CC) $(CPPFLAGS) $(CFLAGS) -std=c11 -Wall -Wextra -Werror -fPIC $(SHARED) -o $@ $< $$(pkg-config --cflags --libs raylib) $(LDFLAGS)

showcase-test:
	$(SBCL) --noinform --non-interactive --load scripts/showcase-test.lisp

showcase: $(SHOWCASE_SHIM)
	LAB_SHOWCASE_BRIDGE="$(abspath $(SHOWCASE_SHIM))" $(SBCL) --noinform --non-interactive --load scripts/showcase.lisp

showcase-smoke: $(SHOWCASE_SHIM)
	LAB_SHOWCASE_BRIDGE="$(abspath $(SHOWCASE_SHIM))" LAB_FRAMES=60 LAB_WIDTH=640 LAB_HEIGHT=360 LAB_UNCAPPED=1 $(SBCL) --noinform --non-interactive --load scripts/showcase.lisp

.PHONY: monoliths monoliths-smoke
monoliths: $(SHOWCASE_SHIM)
	LAB_DEMO=g01 LAB_SHOWCASE_BRIDGE="$(abspath $(SHOWCASE_SHIM))" $(SBCL) --noinform --non-interactive --load scripts/showcase.lisp

monoliths-smoke: $(SHOWCASE_SHIM)
	LAB_DEMO=g01 LAB_SHOWCASE_BRIDGE="$(abspath $(SHOWCASE_SHIM))" LAB_FRAMES=240 LAB_WIDTH=960 LAB_HEIGHT=540 LAB_UNCAPPED=1 $(SBCL) --noinform --non-interactive --load scripts/showcase.lisp

.PHONY: materials materials-smoke
materials: $(SHOWCASE_SHIM)
	LAB_DEMO=g02 LAB_SHOWCASE_BRIDGE="$(abspath $(SHOWCASE_SHIM))" $(SBCL) --noinform --non-interactive --load scripts/showcase.lisp
materials-smoke: $(SHOWCASE_SHIM)
	LAB_DEMO=g02 LAB_SHOWCASE_BRIDGE="$(abspath $(SHOWCASE_SHIM))" LAB_FRAMES=240 LAB_WIDTH=960 LAB_HEIGHT=540 LAB_UNCAPPED=1 $(SBCL) --noinform --non-interactive --load scripts/showcase.lisp

.PHONY: materials-test
materials-test:
	$(SBCL) --noinform --non-interactive --eval '(require :asdf)' --eval '(asdf:load-asd (truename "lisp-game-lab.asd"))' --eval '(asdf:load-system "lisp-game-lab/materials")'

.PHONY: shadows shadows-smoke
shadows: $(SHOWCASE_SHIM)
	LAB_DEMO=g03 LAB_SHOWCASE_BRIDGE="$(abspath $(SHOWCASE_SHIM))" $(SBCL) --noinform --non-interactive --load scripts/showcase.lisp
shadows-smoke: $(SHOWCASE_SHIM)
	LAB_DEMO=g03 LAB_SHOWCASE_BRIDGE="$(abspath $(SHOWCASE_SHIM))" LAB_FRAMES=240 LAB_WIDTH=960 LAB_HEIGHT=540 LAB_UNCAPPED=1 $(SBCL) --noinform --non-interactive --load scripts/showcase.lisp

.PHONY: shadows-test
shadows-test:
	$(SBCL) --noinform --non-interactive --load scripts/shadows-test.lisp
