#include "softposit.h"
#include <stdio.h>
#include <stdint.h>

void printBinaryQuire32(quire32_t * s);
void printHex64(uint64_t s);
void print_fun(quire_2_t q);

int main() {
    // 1. Take your 8-bit posit 
    uint8_t my_8bit_positA = 0x01;
    uint8_t my_8bit_positB = 0x01;
    // uint8_t my_8bit_positC = 0x4C;
    // uint8_t my_8bit_positD = 0x4C;
    // uint8_t my_8bit_positE = 0x4D;
    // uint8_t my_8bit_positF = 0x4E;
    // uint8_t my_8bit_positG = 0x48;
    // uint8_t my_8bit_positH = 0x46;
    
    // 2. Shift it left by 24 bits to align it to the MSB of a 32-bit container
    uint32_t rawA = (uint32_t)my_8bit_positA << 24;
    uint32_t rawB = (uint32_t)my_8bit_positB << 24;
    // uint32_t rawC = (uint32_t)my_8bit_positC << 24;
    // uint32_t rawD = (uint32_t)my_8bit_positD << 24;
    // uint32_t rawE = (uint32_t)my_8bit_positE << 24;
    // uint32_t rawF = (uint32_t)my_8bit_positF << 24;
    // uint32_t rawG = (uint32_t)my_8bit_positG << 24;
    // uint32_t rawH = (uint32_t)my_8bit_positH << 24;
    
    // 3. Cast it to the dynamic ES=2 type
    posit_2_t pA = castPX2(rawA);
    posit_2_t pB = castPX2(rawB);
    // posit_2_t pC = castPX2(rawC);
    // posit_2_t pD = castPX2(rawD);
    // posit_2_t pE = castPX2(rawE);
    // posit_2_t pF = castPX2(rawF);
    // posit_2_t pG = castPX2(rawG);
    // posit_2_t pH = castPX2(rawH);

    quire_2_t q;
    q = qX2Clr();
    q = qX2_fdp_add(q, pA, pB);
    print_fun(q);
    // q = qX2_fdp_add(q, pC, pC);
    // print_fun(q);
    // q = qX2_fdp_add(q, pD, pE);
    // print_fun(q);
    // q = qX2_fdp_add(q, pF, pG);
    // print_fun(q);
    // q = qX2_fdp_add(q, pF, pH);
    // print_fun(q);


    // 4. Convert and print
    double resultA = convertPX2ToDouble(pA);
    double resultB = convertPX2ToDouble(pB);
 
    return 0;
}

void print_fun(quire_2_t q){
    posit_2_t pResult;
    pResult = qX2_to_pX2(q,8);


    uint8_t p8 = pResult.v >> 24;

     printf("Posit(8,2) = ");
    for (int i = 7; i >= 0; i--) {
        printf("%d", (p8 >> i) & 1);
    }

    printf("\n");

    return;
}



























    // printf("A = %f\n", resultA);
    // printf("B = %f\n", resultB);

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
    // pResult = qX2_to_pX2(q,8);
    
    // //printf("uint32 format: %u\n", pResult.v);
    // uint8_t p8 = pResult.v >> 24;
    // // printf("uint8 format: %u\n", p8);

    // printf("Posit(8,2) = ");
    // for (int i = 7; i >= 0; i--) {
    //     printf("%d", (p8 >> i) & 1);
    // }

    // printf("\n");
    // printf("In decimal %f\n", convertPX2ToDouble(pResult));   