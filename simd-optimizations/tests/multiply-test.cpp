#include <time.h>
#include <cmath>
#include <iostream>

extern "C" void multiply(float* a, float* b, float* c);

void verify(bool condition, const char* test_name) {
	if (condition) {
		std::cout << "  [accepted] " << test_name << "\n";
	} else {
		std::cout << "  [rejected] " << test_name << "\n";
	}
}

int main() {
	std::cout << "========== sse matrix multiplication debug ==========\n";
	std::cout << "--- testing multiply() (256x256) ---\n";

	const int dim = 256;
	const int size = dim * dim;

	// dynamically allocate to avoid stack overflow
	float* a = new float[size];
	float* b = new float[size];
	float* c = new float[size];

	// test: a * identity matrix
	for (int i = 0; i < dim; i++) {
		for (int j = 0; j < dim; j++) {
			a[i * dim + j] = (float)(i + j);          // fill 'a' with some pattern
			b[i * dim + j] = (i == j) ? 1.0f : 0.0f;  // 'b' is the identity matrix
			c[i * dim + j] = 0.0f;                    // 'c' is blank
		}
	}

	// run assembly version
	multiply(a, b, c);

	// verification: c should perfectly equal a
	bool is_correct = true;
	for (int i = 0; i < size; i++) {
		if (std::abs(c[i] - a[i]) > 0.001f) {
			is_correct = false;
			break;
		}
	}

	verify(is_correct, "a * identity matrix == a (all 65,536 elements match)");

	// benchmark
	// matrix multiplication is o(n^3), so 100 loops is actually 1.6 billion
	// multiplications!
	const int loops = 100;

	clock_t start = clock();
	for (int i = 0; i < loops; i++) {
		multiply(a, b, c);
	}
	clock_t stop = clock();

	double time_taken = (stop - start) * 1.0 / CLOCKS_PER_SEC;
	std::cout << "  [benchmark] completed " << loops
	          << " matrix multiplications in " << time_taken << "s\n\n";

	delete[] a;
	delete[] b;
	delete[] c;

	return 0;
}
