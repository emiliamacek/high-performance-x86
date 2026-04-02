#pragma once

#include <iostream>
void copy_array(unsigned int* dest, unsigned int* src, unsigned int n);
void zero_array(unsigned int* arr, unsigned int n);

class BigInt {
	unsigned int size;
	unsigned int* data;

 public:
	explicit BigInt(unsigned int size);
	BigInt(const BigInt& x);

	BigInt& operator=(const BigInt& x);

	~BigInt();

	unsigned int getSize() const { return size; }
	unsigned int getData(unsigned int index) const;

	int add(unsigned int n);
	int multiply(unsigned int n);
	int divide_with_remainder(unsigned int n);

	BigInt& operator=(const char* number);

	friend std::ostream& operator<<(std::ostream& str, const BigInt& x);
	friend BigInt operator+(const BigInt& a, const BigInt& b);
	friend BigInt operator-(const BigInt& a, const BigInt& b);
};
