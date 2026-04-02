#include "BigInt.hpp"
#include <iostream>

// <------------------------------------->
// test helper
// <------------------------------------->
void verify(bool condition, const char* test_name) {
	if (condition) {
		std::cout << "  [accepted] " << test_name << "\n";
	} else {
		std::cout << "  [rejected] " << test_name << "\n";
	}
}

// <------------------------------------->
// bigint ops
// <------------------------------------->
void test_constructor() {
	std::cout << "\n--- testing constructor ---\n";
	BigInt b1(3);

	bool ok = true;
	for (unsigned int i = 0; i < 3; i++) {
		if (b1.getData(i) != 0)
			ok = false;
	}
	verify(ok, "memory allocated and zeroed");
	std::cout << "\n";
}

void test_add() {
	std::cout << "--- testing add() ---\n";
	BigInt b(3);

	int c1 = b.add(10);
	verify(c1 == 0 && b.getData(0) == 10, "add small number without carry");

	// adding max uint (0xFFFFFFFF) to 10 should overflow the first chunk
	// 10 + 4294967295 = 9 + carry 1
	int c2 = b.add(0xFFFFFFFF);
	verify(
	    c2 == 0 && b.getData(0) == 9 && b.getData(1) == 1,
	    "add max uint (forces carry propagation)");

	int c3 = b.add(1);
	verify(
	    c3 == 0 && b.getData(0) == 10 && b.getData(1) == 1, "add 1 after carry");
	std::cout << "\n";
}

void test_multiply() {
	std::cout << "--- testing multiply() ---\n";
	BigInt b(3);
	b.add(5);

	int c1 = b.multiply(2);
	verify(c1 == 0 && b.getData(0) == 10, "multiply 5 * 2 = 10");

	int c2 = b.multiply(0);
	verify(c2 == 0 && b.getData(0) == 0, "multiply by 0 = 0");

	b.add(1);
	int c3 = b.multiply(100);
	verify(c3 == 0 && b.getData(0) == 100, "multiply 1 * 100 = 100");
	std::cout << "\n";
}

void test_divide_with_remainder() {
	std::cout << "--- testing divide_with_remainder() ---\n";
	BigInt b(3);
	b.add(25);

	int remainder = b.divide_with_remainder(4);
	verify(remainder == 1, "25 % 4 == 1 (remainder)");
	verify(b.getData(0) == 6, "25 / 4 == 6 (quotient)");
	std::cout << "\n";
}

// <------------------------------------->
// main
// <------------------------------------->
int main() {
	try {
		test_constructor();
		test_add();
		test_multiply();
		test_divide_with_remainder();
	} catch (const std::exception& e) {
		std::cerr << "[fatal] test failed: " << e.what() << std::endl;
		return 1;
	}
	return 0;
}
