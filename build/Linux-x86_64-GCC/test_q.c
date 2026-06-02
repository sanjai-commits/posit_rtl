#include "softposit.h"
#include <stdio.h>
#include <stdint.h>

typedef struct {
    uint64_t frac64Z;
    int32_t  expA;
    int16_t  kA;
    bool     signZ;
} mul_debug_t;

void posit_mul_debug(
    posit_2_t pA,
    posit_2_t pB,
    mul_debug_t *dbg
);

int main() {
    uint8_t my_8bit_positA = 0x00;
    uint8_t my_8bit_positB = 0x77;

    uint32_t rawA = (uint32_t)my_8bit_positA << 24;

    uint32_t rawB = (uint32_t)my_8bit_positB << 24;

    posit_2_t pA = castPX2(rawA);
    posit_2_t pB = castPX2(rawB);

    double resultA = convertPX2ToDouble(pA);

    double resultB = convertPX2ToDouble(pB);

    printf("A = %f\n", resultA);
    printf("B = %f\n", resultB);

    mul_debug_t dbg;
    posit_mul_debug(pA, pB, &dbg);

    printf("\nDEBUG VALUES\n");
    printf("signZ   = %d\n", dbg.signZ);
    printf("kA      = %d\n", dbg.kA);
    printf("expA    = %d\n", dbg.expA);
    printf("frac64Z = %016llx\n", (unsigned long long)dbg.frac64Z);
    return 0;
}