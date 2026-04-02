#include "BigInt.hpp"

std::ostream& operator<<(std::ostream& str, const BigInt& x) {
	str << "[ ";
	for (unsigned int i = 0; i < x.getSize(); i++) {
		str << "0x" << std::hex << std::uppercase << x.getData(i) << std::dec;
		if (i < x.getSize() - 1)
			str << ", ";
	}
	str << " ]";
	return str;
}

BigInt::BigInt(unsigned int size) : size(size), data(new unsigned int[size]) {
	zero_array(data, size);
}

BigInt::BigInt(const BigInt& x) : size(x.size), data(new unsigned int[x.size]) {
	copy_array(data, x.data, x.size);
}

BigInt& BigInt::operator=(const BigInt& x) {
	if (this != &x) {
		if (size != x.size) {
			unsigned int* tmp = new unsigned int[x.size];
			delete[] data;
			size = x.size;
			data = tmp;
		}
		copy_array(data, x.data, x.size);
	}
	return *this;
}

BigInt::~BigInt() {
	delete[] data;
}

unsigned int BigInt::getData(unsigned int index) const {
	return (index < size) ? data[index] : 0;
}
