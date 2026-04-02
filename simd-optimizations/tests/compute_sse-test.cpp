#include <cstdlib>
#include <iostream>

extern "C" void compute_sse(float* result, float* a, float* b, float x, int n);

// <------------------------------------->
// c++ reference implementation
// <------------------------------------->
void cpp_compute_sse(float* result, float* a, float* b, float x, int n) {
	for (int i = 0; i < n; i++) {
		if (a[i] == b[i]) {
			result[i] = x + b[i] * x * x;
		} else if (a[i] > b[i]) {
			result[i] = b[i] / (a[i] - b[i]) * x + b[i] * x * x;
		} else {
			result[i] = a[i] / (b[i] - a[i]) * x + b[i] * x * x;
		}
	}
}

void verify(bool condition, const char* test_name) {
	if (condition) {
		std::cout << "  [accepted] " << test_name << "\n";
	} else {
		std::cout << "  [rejected] " << test_name << "\n";
	}
}

int main() {
	std::cout << "========== branchless sse debug ==========\n";
	std::cout << "--- testing compute_sse() ---\n";

	const int n = 20;
	float a[n] = {0, 1, 3, 3, -2, -2, -3, -4, 100000, 1};
	float b[n] = {0, 1, 2, 2, -1, -1, -3, -4, 100000, 1};

	srand(2021);
	for (int i = 10; i < n; i++) {
		a[i] = rand() % 2000 - 1000;
		b[i] = rand() % 4000 - 1000;
	}

	float result_asm[n];
	float result_cpp[n];
	float x = 4;

	// run assembly version
	compute_sse(result_asm, a, b, x, n);

	// run cpp version for ground truth
	cpp_compute_sse(result_cpp, a, b, x, n);

	// verify results match
	bool all_match = true;
	for (int i = 0; i < n; i++) {
		// use a small epsilon for floating point comparison
		if (std::abs(result_asm[i] - result_cpp[i]) > 0.001f) {
			all_match = false;
		}
	}

	verify(all_match, "assembly output matches pure c++ output");

	// verify against your hardcoded expected values from the original lab
	verify(result_asm[0] == 4.00000f, "edge case: a == b (0)");
	verify(result_asm[4] == -24.00000f, "edge case: negative inputs");
	verify(result_asm[8] == 1600004.00000f, "edge case: large numbers");

	std::cout << "\n";
	return 0;
}
