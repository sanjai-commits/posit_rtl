#include <iostream>
#include <cstdint>

extern "C" {
    #include "softposit.h"
}

int main()
{
    uint8_t my_8bit_positA = 0xBF;
    uint8_t my_8bit_positB = 0xB8;

    uint32_t rawA = (uint32_t)my_8bit_positA << 24;
    uint32_t rawB = (uint32_t)my_8bit_positB << 24;

    posit_2_t pA = castPX2(rawA);
    posit_2_t pB = castPX2(rawB);

    quire_2_t q;
    q = qX2Clr();
    q = qX2_fdp_add(q, pA, pB);

    posit_2_t pResult = qX2_to_pX2(q, 8);

    double resultA = convertPX2ToDouble(pA);
    double resultB = convertPX2ToDouble(pB);

    std::cout << "A = " << resultA << std::endl;
    std::cout << "B = " << resultB << std::endl;

    double result = convertPX2ToDouble(pResult);

    std::cout << "\nDEBUG VALUES" << std::endl;
    std::cout << "MulAdd q_out = " << result << std::endl;

    return 0;
}