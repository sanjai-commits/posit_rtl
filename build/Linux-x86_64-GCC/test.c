#include "softposit.h"
#include <stdio.h>
#include <stdint.h>

typedef struct {
    int kA;
    int_fast32_t expA;
    int_fast32_t regime;
} quire_debug_t;

void quire_encoder_debug(
    quire_2_t qA,
    int x,
    quire_debug_t *dbg
);

int main() {
    uint8_t my_8bit_positA = 0x0B;
    uint8_t my_8bit_positB = 0x7E;
    // uint8_t my_8bit_positC = 0x4C;
    // uint8_t my_8bit_positD = 0x4C;
    
    // 2. Shift it left by 24 bits to align it to the MSB of a 32-bit container
    uint32_t rawA = (uint32_t)my_8bit_positA << 24;
    uint32_t rawB = (uint32_t)my_8bit_positB << 24;
    // uint32_t rawC = (uint32_t)my_8bit_positC << 24;
    // uint32_t rawD = (uint32_t)my_8bit_positD << 24;
    
    // 3. Cast it to the dynamic ES=2 type
    posit_2_t pA = castPX2(rawA);
    posit_2_t pB = castPX2(rawB);
    // posit_2_t pC = castPX2(rawC);
    // posit_2_t pD = castPX2(rawD);

    quire_2_t q_old;
    quire_2_t q;
    q_old = qX2Clr();
    // q     = qX2Clr();
    q_old = qX2_fdp_add(q_old, pA, pB);
    // q     = qX2_fdp_add(q_old, pC, pD);

    quire_debug_t dbg;    
    quire_encoder_debug(q_old, 8, &dbg);

    // printf("A = %f\n", convertPX2ToDouble(pA));
    // printf("B = %f\n", convertPX2ToDouble(pB));

    printf("The intermediate results:\n");
    printf("kA   = %d\n", dbg.kA);
    printf("expA = %ld\n", (long)dbg.expA);
    printf("Regime hex = 0x%lx\n", dbg.regime);
    printf("Regime = ");
        for (int i = 31; i >= 0; i--) {
            printf("%ld", (dbg.regime >> i) & 1);
        }
    printf("\n");
    return 0;
}















// void printBinaryQuire32(quire32_t * s);
// void printHex64(uint64_t s);






    // Print exact quire accumulator
    // printBinaryQuire32(&q);
    // printf("QUIRE HEX:\n");

    // PRINTING IN HEX FORMAT
    // for(int i=0; i<8; i++) {
    //     printf("%016llx\n",
    //         (unsigned long long)q.v[i]);
    // }

    //POSIT REPRESENTATION
    // posit_2_t pResult;
    // pResult = qX2_to_pX2(q,8);x
    // printf("%f\n", convertPX2ToDouble(pResult));    
