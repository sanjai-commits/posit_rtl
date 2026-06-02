#include <iostream>
#include <cstdint>

extern "C" {
#include "softposit.h"
}

int main()
{
    // // Example posit value
    uint8_t my_8bit_posit = 0x12;

//     // Align 8-bit posit to MSB of 32-bit container
    uint32_t raw_bits_aligned = (uint32_t)my_8bit_posit << 24;

//     // Cast to dynamic ES=2 posit
    posit_2_t p_dynamic = castPX2(raw_bits_aligned);

//     // Convert to double
    double result = convertPX2ToDouble(p_dynamic);

    std::cout << "cpp.. Double value = " << result << std::endl;

    return 0;
}

