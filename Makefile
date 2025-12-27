HLDIR := /home/bmd/dev/hashlink
BINDIR := $(HLDIR)/build/bin
HL2LLVM := $(BINDIR)/hl2llvm
RUNTIME := $(BINDIR)/libaot_runtime.a
OPTIMIZE := -O2

# hdll files (shared objects with different extension)
HDLLS := $(BINDIR)/fmt.hdll \
         $(BINDIR)/ssl.hdll \
         $(BINDIR)/uv.hdll \
         $(BINDIR)/sdl.hdll \
         $(BINDIR)/openal.hdll \
         $(BINDIR)/ui.hdll

# System libraries
LIBS := -L$(BINDIR) -lhl -lm -lSDL2 -lopenal -luv

CFLAGS := $(OPTIMIZE) -g

all: tenjutsu

# Rebuild hl2llvm if needed
$(HL2LLVM): FORCE
	@$(MAKE) -C $(HLDIR)/build hl2llvm

FORCE:

# Batched compilation - creates tenjutsu.o.d/ directory with batch .o files
tenjutsu.o.d/manifest.txt: bin/client.hl $(HL2LLVM)
	$(HL2LLVM) --batch --rss $(OPTIMIZE) $< -o tenjutsu.o -v

# Link all batch .o files together
tenjutsu: tenjutsu.o.d/manifest.txt $(RUNTIME) $(HDLLS)
	clang $(CFLAGS) tenjutsu.o.d/*.o $(RUNTIME) $(HDLLS) $(LIBS) -o $@

clean:
	rm -rf tenjutsu tenjutsu.o.d

run: tenjutsu
	LD_LIBRARY_PATH=$(BINDIR):$$LD_LIBRARY_PATH ./tenjutsu

.PHONY: all clean run FORCE
