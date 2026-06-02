#include <stdio.h>
#include <stdint.h>
#include <stdbool.h>

#include "platform.h"
#include "internals.h"

void posit_mul_debug32(
    posit32_t pA,
    posit32_t pB,
    mul_debug_t *dbg
)
{
    union ui32_p32 uA, uB;
	union ui512_q32 uZ, uZ1, uZ2;
	uint_fast32_t uiA, uiB;
	uint_fast32_t fracA, tmp;
	bool signA, signB, signZ2, regSA, regSB, rcarry;
	int_fast32_t expA;
	int_fast16_t kA=0, shiftRight=0;
	uint_fast64_t frac64Z;
	//For add
	bool rcarryb, b1, b2, rcarryZ=0;

    // uZ1.q = q;

    uA.p = pA;
	uiA = uA.ui;
	uB.p = pB;
	uiB = uB.ui;

    // uZ2.q = q32Clr(uZ2.q); //set it to zero
	// //NaR
	// if (isNaRQ32(q) || isNaRP32UI(uA.ui) || isNaRP32UI(uB.ui)){
	// 	//set to all zeros
	// 	uZ2.ui[0]=0x8000000000000000ULL;
	// 	return uZ2.q;
	// }
	// else if (uiA==0 || uiB==0)
	// 	return q;

    //CHECK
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

    //max pos (sign plus and minus)
	signA = signP32UI( uiA );
	signB = signP32UI( uiB );
    dbg->signZ = signA ^ signB;
    
    if(signA) uiA = (-uiA & 0xFFFFFFFF);
	if(signB) uiB = (-uiB & 0xFFFFFFFF);

	regSA = signregP32UI(uiA);
	regSB = signregP32UI(uiB);

	tmp = (uiA<<2) & 0xFFFFFFFF;
	if (regSA){
		while (tmp>>31){
			kA++;
			tmp= (tmp<<1) & 0xFFFFFFFF;
		}
	}
	else{
		kA=-1;
		while (!(tmp>>31)){
			kA--;
			tmp= (tmp<<1) & 0xFFFFFFFF;
		}
		tmp&=0x7FFFFFFF;
	}
	expA = tmp>>29; //to get 2 bits
	fracA = ((tmp<<2) | 0x80000000) & 0xFFFFFFFF;


	tmp = (uiB<<2) & 0xFFFFFFFF;
	if (regSB){
		while (tmp>>31){
			kA++;
			tmp= (tmp<<1) & 0xFFFFFFFF;
		}
	}
	else{
		kA--;
		while (!(tmp>>31)){
			kA--;
			tmp= (tmp<<1) & 0xFFFFFFFF;
		}
		tmp&=0x7FFFFFFF;
	}
	expA += tmp>>29;
	frac64Z = (uint_fast64_t) fracA * (((tmp<<2) | 0x80000000) & 0xFFFFFFFF);

	if (expA>3){
		kA++;
		expA&=0x3; // -=4
	}
	//Will align frac64Z such that hidden bit is the first bit on the left.
	rcarry = frac64Z>>63;//1st bit of frac64Z
	if (rcarry){
		expA++;
		if (expA>3){
			kA ++;
			expA&=0x3;
		}
	}
	else
		frac64Z<<=1;

    dbg->frac64Z = frac64Z;
    dbg->expA = expA;
    dbg->kA = kA;
}

void posit_mul_debug(
    posit_2_t pA,
    posit_2_t pB,
    mul_debug_t *dbg
)
{   
    union ui512_q32 uQZ;
    union ui32_p32 uA, uB;
    memcpy(uQZ.ui, q.v, 8*sizeof(uint64_t));
    uA.ui = pA.v;
	uB.ui = pB.v;
    //uQZ.q = later for quire value
    posit_mul_debug32(uA.p, uB.p, dbg);
    // memcpy(q.v, uQZ.ui, 8*sizeof(uint64_t));
	// return q;
}
