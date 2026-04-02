#include <time.h>
#include <iostream>

extern "C" void minmax(int n, int* tab, int& max, int& min);

void verify(bool condition, const char* test_name) {
	if (condition) {
		std::cout << "  [accepted] " << test_name << "\n";
	} else {
		std::cout << "  [rejected] " << test_name << "\n";
	}
}

int main() {
	std::cout << "========== sse reduction debug ==========\n";
	std::cout << "--- testing minmax() ---\n";

	const int size = 10000;
	const int loops = 100000;  // bumped up for benchmark

	// dynamically allocate to avoid stack overflow on large arrays
	int* tab = new int[size]();

	tab[0] = 1;
	tab[1] = 3;
	tab[2] = 3;
	tab[3] = -65;
	tab[4] = 3;
	tab[5] = 123;
	tab[6] = 4;
	tab[7] = 32;
	tab[8] = 342;
	tab[9] = 22;
	tab[10] = 11;
	tab[11] = 32;
	tab[12] = 44;
	tab[13] = 12;
	tab[14] = 324;
	tab[15] = 43;

	tab[size - 1] = -1000;  // expected min
	tab[8] = 342;           // expected max

	int min_val = 0, max_val = 0;

	clock_t start = clock();
	for (int i = 0; i < loops; i++) {
		minmax(size, tab, max_val, min_val);
	}
	clock_t stop = clock();

	// verification
	verify(min_val == -1000, "found correct minimum (-1000)");
	verify(max_val == 342, "found correct maximum (342)");

	// benchmark
	double time_taken = (stop - start) * 1.0 / CLOCKS_PER_SEC;
	std::cout << "  [benchmark] completed " << loops << " iterations in "
	          << time_taken << "s (" << (stop - start) << " cycles)\n\n";

	delete[] tab;
	return 0;
}
