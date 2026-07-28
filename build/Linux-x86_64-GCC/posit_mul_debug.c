#include <stdio.h>
#include <stdint.h>
#include <stdbool.h>

#include "platform.h"
// #include "internals.h"

typedef struct {
    uint64_t frac64Z;
    int32_t  expA;
    int16_t  kA;
    bool     signZ;
} mul_debug_t;

void posit_mul_debug(
    posit32_t pA,
    posit32_t pB,
    mul_debug_t *dbg
){
    union ui32_p32 uA, uB;
    uint_fast32_t uiA, uiB;
    uint_fast32_t fracA, tmp;

    bool signA, signB;
    bool regSA, regSB;
    bool rcarry;

    int_fast32_t expA;
    int_fast16_t kA = 0;
    uint_fast64_t frac64Z;
    //------------------------------------------------------
    // Get raw posit bits
    //------------------------------------------------------

    uA.p = pA;
    uiA = uA.ui;

    uB.p = pB;
    uiB = uB.ui;

    //------------------------------------------------------
    // NaR handling
    //------------------------------------------------------

    if (isNaRP32UI(uiA) || isNaRP32UI(uiB)) {

        dbg->signZ  = false;
        dbg->frac64Z = 0;
        dbg->expA    = 0;
        dbg->kA      = 0;

        return;
    }

    //------------------------------------------------------
    // Zero handling
    //------------------------------------------------------

    if (uiA == 0 || uiB == 0) {

        dbg->signZ  = false;
        dbg->frac64Z = 0;
        dbg->expA    = 0;
        dbg->kA      = 0;

        return;
    }

    //------------------------------------------------------
    // Sign
    //------------------------------------------------------
    signA = signP32UI(uiA);
    signB = signP32UI(uiB);

    dbg->signZ = signA ^ signB;
    //------------------------------------------------------
    // Remove sign
    //------------------------------------------------------

    if(signA)
        uiA = (-uiA & 0xFFFFFFFF);
    if(signB)
        uiB = (-uiB & 0xFFFFFFFF);

    //------------------------------------------------------
    // Regime sign
    //------------------------------------------------------
    regSA = signregP32UI(uiA);
    regSB = signregP32UI(uiB);
    //------------------------------------------------------
    // Decode Operand A
    //------------------------------------------------------

    tmp = (uiA << 2) & 0xFFFFFFFF;

    if (regSA){

        while (tmp >> 31){
            kA++;
            tmp = (tmp << 1) & 0xFFFFFFFF;
        }

    }
    else{

        kA = -1;

        while (!(tmp >> 31)){
            kA--;
            tmp = (tmp << 1) & 0xFFFFFFFF;
        }

        tmp &= 0x7FFFFFFF;
    }

    expA = tmp >> 29;

    fracA =
        ((tmp << 2) | 0x80000000)
        & 0xFFFFFFFF;

    //------------------------------------------------------
    // Decode Operand B
    //------------------------------------------------------

    tmp = (uiB << 2) & 0xFFFFFFFF;

    if (regSB){

        while (tmp >> 31){
            kA++;
            tmp = (tmp << 1) & 0xFFFFFFFF;
        }

    }
    else{

        kA--;

        while (!(tmp >> 31)){
            kA--;
            tmp = (tmp << 1) & 0xFFFFFFFF;
        }

        tmp &= 0x7FFFFFFF;
    }

    //------------------------------------------------------
    // Add exponents
    //------------------------------------------------------

    expA += tmp >> 29;

    //------------------------------------------------------
    // Fraction multiply
    //------------------------------------------------------

    frac64Z =
        (uint_fast64_t) fracA *
        (((tmp << 2) | 0x80000000)
        & 0xFFFFFFFF);

    //------------------------------------------------------
    // Exponent overflow handling
    //------------------------------------------------------

    if (expA > 3){

        kA++;

        expA &= 0x3;
    }

    //------------------------------------------------------
    // Normalization
    //------------------------------------------------------

    rcarry = frac64Z >> 63;

    if (rcarry){

        expA++;

        if (expA > 3){

            kA++;

            expA &= 0x3;
        }

    }
    else{

        frac64Z <<= 1;
    }

    //------------------------------------------------------
    // Store outputs
    //------------------------------------------------------

    dbg->frac64Z = frac64Z;

    dbg->expA = expA;

    dbg->kA = kA;
}