#include <iostream>
#include <iomanip>
#include <cstdint>

extern "C" {
    #include "softposit.h"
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
} // extern "C"

int main() {
    uint8_t my_8bit_positA = 0x0B;
    uint8_t my_8bit_positB = 0x7E;

    uint32_t rawA =(uint32_t)my_8bit_positA << 24;
    uint32_t rawB =(uint32_t)my_8bit_positB << 24;

    posit_2_t pA = castPX2(rawA);
    posit_2_t pB = castPX2(rawB);

    double resultA = convertPX2ToDouble(pA);
    double resultB = convertPX2ToDouble(pB);

    std::cout << "A = "<< resultA<< std::endl;
    std::cout << "B = "<< resultB<< std::endl;

    mul_debug_t dbg;
    posit_mul_debug(pA, pB, &dbg);

    std::cout << "\nDEBUG VALUES"<< std::endl;
    std::cout << "signZ   = "<< dbg.signZ<< std::endl;
    std::cout << "kA      = "<< std::dec<< dbg.kA<< std::endl;
    std::cout << "expA    = "<< dbg.expA<< std::endl;
    std::cout << "cpp frac64Z = "<< std::hex<< std::setw(16)<< std::setfill('0')<< dbg.frac64Z<< std::endl;

    return 0;
}