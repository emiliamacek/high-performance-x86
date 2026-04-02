cxx = g++
asm = nasm

cxxflags = -m64 -Wall
asmflags = -f elf64

src_dir = src
obj_dir = .obj
test_dir = tests

bins = diff-test compute_gradient-test

all: setup $(bins)

setup:
	mkdir -p $(obj_dir)

diff-test: $(test_dir)/diff-test.cpp $(obj_dir)/diff.o
	$(cxx) $(cxxflags) $^ -o $@

$(obj_dir)/diff.o: $(src_dir)/diff.asm
	$(asm) $(asmflags) $< -o $@

compute_gradient-test: $(test_dir)/compute_gradient-test.cpp $(obj_dir)/compute_gradient.o
	$(cxx) $(cxxflags) $^ -o $@

$(obj_dir)/compute_gradient.o: $(src_dir)/compute_gradient.asm
	$(asm) $(asmflags) $< -o $@

clean:
	rm -rf $(obj_dir) $(bins)

.phony: all setup clean
