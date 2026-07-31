SRC := src/main.c src/patterns.c
BIN := GameOfLife
CFLAGS := -std=c11 -Wall -Wextra -O2

UNAME_S := $(shell uname -s)

ifeq ($(UNAME_S),Darwin)
	RAYLIB_DIR := raylib-6.0_macos
	CFLAGS += -I$(RAYLIB_DIR)/include
	LDFLAGS := $(RAYLIB_DIR)/lib/libraylib.a \
		-framework Cocoa -framework CoreVideo -framework CoreAudio \
		-framework IOKit -framework OpenGL
else
	RAYLIB_DIR := raylib-6.0_linux
	CFLAGS += -I$(RAYLIB_DIR)/include
	LDFLAGS := $(RAYLIB_DIR)/lib/libraylib.a -lGL -lm -lpthread -ldl -lrt -lX11
endif

.PHONY: all run clean

all: $(BIN)

$(BIN): $(SRC) src/grid.h src/patterns.h
	$(CC) $(CFLAGS) $(SRC) -o $(BIN) $(LDFLAGS)

run: $(BIN)
	./$(BIN)

clean:
	rm -f $(BIN)
