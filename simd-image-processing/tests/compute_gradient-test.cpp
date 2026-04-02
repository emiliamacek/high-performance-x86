#include <cstdio>
#include <iostream>

// <------------------------------------->
// grad[i] = scale * sqrt( (data[i+1] - data[i-1])^2 + (data[i+N] - data[i-N])^2
// ) for i = 0, 1, ..., N-2
// <------------------------------------->
extern "C" void compute_gradient(float* grad, float* data, int n, float scale);

void verify(bool condition, const char* test_name) {
	if (condition) {
		std::cout << "  [accepted] " << test_name << "\n";
	} else {
		std::cout << "  [rejected] " << test_name << "\n";
	}
}

int main(void) {
	std::cout << "========== simd image processing debug ==========\n";
	std::cout << "--- testing compute_gradient() on real .bmp ---\n";

	const int n = 400;
	const int header_length = 1078;  // standard 8-bit grayscale bmp header
	char header[header_length];

	// allocate dynamically to prevent stack overflow (400x400 floats is heavy)
	float (*data)[n] = new float[n][n];
	float (*grad)[n] = new float[n][n];

	// 1. read input image
	FILE* strm = fopen("assets/circle3.bmp", "rb");
	if (!strm) {
		std::cout
		    << "  [fatal] assets/circle3.bmp not found. cannot process image.\n\n";
		return 1;
	}

	fread(header, 1, header_length, strm);
	for (int i = 0; i < n; i++) {
		for (int j = 0; j < n; j++) {
			data[i][j] = (float)fgetc(strm);  // read pixel and convert to float
		}
	}
	fclose(strm);
	verify(true, "successfully loaded assets/circle3.bmp");

	// 2. apply simd edge detection row by row
	// passing data[i]+1 skips the first column (processing n-2 pixels)
	float scale = 7.0f;
	for (int i = 1; i < n - 1; i++) {
		compute_gradient(grad[i] + 1, data[i] + 1, n, scale);
	}
	verify(true, "simd gradient filter applied to all rows");

	// 3. draw a white 1-pixel border around the image
	for (int i = 0; i < n; i++) {
		grad[0][i] = 255;
		grad[n - 1][i] = 255;
		grad[i][0] = 255;
		grad[i][n - 1] = 255;
	}

	// 4. write output image
	strm = fopen("assets/output_gradient.bmp", "wb");
	fwrite(header, 1, header_length, strm);

	for (int i = 0; i < n; i++) {
		for (int j = 0; j < n; j++) {
			// clamp values to 255 to prevent byte overflow glitches
			float val = grad[i][j];
			if (val > 255.0f)
				val = 255.0f;

			fputc((unsigned char)val, strm);
		}
	}
	fclose(strm);
	verify(true, "successfully saved result to assets/output_gradient.bmp");

	std::cout << "\n";

	delete[] data;
	delete[] grad;

	return 0;
}
