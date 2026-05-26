#include "softposit.h"
#include <stdio.h>
#include <stdint.h>

int main() {
    // 1. Take your 8-bit posit 
    uint8_t my_8bit_positA = 0x77;
    uint8_t my_8bit_positB = 0x12;
    
    
    // 2. Shift it left by 24 bits to align it to the MSB of a 32-bit container
    uint32_t rawA = (uint32_t)my_8bit_positA << 24;
    uint32_t rawB = (uint32_t)my_8bit_positB << 24;
    
    // 3. Cast it to the dynamic ES=2 type
    posit_2_t pA = castPX2(rawA);
    posit_2_t pB = castPX2(rawB);
    posit_2_t pZ = pX2_mul(pA, pB, 8);
    
    // 4. Convert and print
    double resultA = convertPX2ToDouble(pA);
    double resultB = convertPX2ToDouble(pB);
    double resultZ = convertPX2ToDouble(pZ);

    printf("A = %f\n", resultA);
    printf("B = %f\n", resultB);
    printf("A * B = %f\n", resultZ);

    return 0;
}
