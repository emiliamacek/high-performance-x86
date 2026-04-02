CXX = g++
ASM = nasm
CXXFLAGS = -m64 -Wall -Iinclude
ASMFLAGS = -f elf64

SRC_DIR = src
OBJ_DIR = .obj
TEST_DIR = tests
INC_DIR = include

LIB_OBJS = $(OBJ_DIR)/BigInt.o $(OBJ_DIR)/BigInt_64.o

TEST_BINS = BigInt-test

all: setup $(TEST_BINS)

setup:
	mkdir -p $(OBJ_DIR)

# Fixed: Changed target name from 'test_main' to '$(TEST_BINS)'
$(TEST_BINS): $(TEST_DIR)/BigInt-test.cpp $(LIB_OBJS)
	$(CXX) $(CXXFLAGS) $^ -o $@

$(OBJ_DIR)/BigInt.o: $(SRC_DIR)/BigInt.cpp $(INC_DIR)/BigInt.hpp
	$(CXX) $(CXXFLAGS) -c $< -o $@

# Fixed: Changed BigIntx64.asm to BigInt_64.asm
$(OBJ_DIR)/BigInt_64.o: $(SRC_DIR)/BigInt_64.asm
	$(ASM) $(ASMFLAGS) $< -o $@

clean:
	rm -rf $(OBJ_DIR) $(TEST_BINS)

.PHONY: all setup clean
