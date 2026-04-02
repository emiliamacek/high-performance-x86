#include <iostream>

extern "C" void diff(char* out, char* tab, int n);

void verify(bool condition, const char* test_name) {
	if (condition) {
		std::cout << "  [accepted] " << test_name << "\n";
	} else {
		std::cout << "  [rejected] " << test_name << "\n";
	}
}

int main() {
	std::cout << "========== simd byte diff debug ==========\n";
	std::cout << "--- testing diff() ---\n";

	const int size = 32;
	char tab[size + 1];
	char out_asm[size];
	char out_cpp[size];

	// populate with some dummy data
	for (int i = 0; i <= size; i++) {
		tab[i] = (char)(i * 2);
	}

	// run assembly version
	diff(out_asm, tab, size);

	// run pure c++ version for ground truth
	for (int i = 0; i < size; i++) {
		out_cpp[i] = tab[i + 1] - tab[i];
	}

	// verify
	bool all_match = true;
	for (int i = 0; i < size; i++) {
		if (out_asm[i] != out_cpp[i]) {
			all_match = false;
			break;
		}
	}

	verify(all_match, "assembly output matches pure c++ output");
	verify(out_asm[0] == 2, "verified first byte difference");
	verify(out_asm[15] == 2, "verified 16th byte (end of first xmm vector)");

	std::cout << "\n";
	return 0;
}
