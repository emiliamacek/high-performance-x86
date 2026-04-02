cxx = g++
asm = nasm

cxxflags = -m32 -Wall
asmflags = -f elf32

src_dir = src
obj_dir = .obj
test_dir = tests

bins = minmax-test compute_sse-test multiply-test

all: setup $(bins)

setup:
	mkdir -p $(obj_dir)

minmax-test: $(test_dir)/minmax-test.cpp $(obj_dir)/minmax.o
	$(cxx) $(cxxflags) $^ -o $@

$(obj_dir)/minmax.o: $(src_dir)/minmax.asm
	$(asm) $(asmflags) $< -o $@

compute_sse-test: $(test_dir)/compute_sse-test.cpp $(obj_dir)/compute_sse.o
	$(cxx) $(cxxflags) $^ -o $@

$(obj_dir)/compute_sse.o: $(src_dir)/compute_sse.asm
	$(asm) $(asmflags) $< -o $@

multiply-test: $(test_dir)/multiply-test.cpp $(obj_dir)/multiply.o
	$(cxx) $(cxxflags) $^ -o $@

$(obj_dir)/multiply.o: $(src_dir)/multiply.asm
	$(asm) $(asmflags) $< -o $@

clean:
	rm -rf $(obj_dir) $(bins)

.phony: all setup clean
