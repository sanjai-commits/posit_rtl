#include <stdio.h>
#include <stdint.h>
#include <stdbool.h>

// #include "platform.h"
#include "internals.h"

typedef struct {
    int kA;
    int_fast32_t  expA;
	int_fast32_t regime;
	uint_fast64_t frac64A;
    // uint_fast32_t fracA;
} quire_debug_t;

void quire_encoder_debug(
	quire_2_t qA,
	int x,
	quire_debug_t *dbg
){

	union ui512_qX2 uZ;
	union ui32_pX2 uA;
	uint_fast32_t fracA = 0, shift=0, regime;
	uint_fast64_t frac64A;
	bool sign, regSA=0, bitNPlusOne=0, bitsMore=0;
	int_fast32_t regA, expA = 0;
	int i;

	if (isQX2Zero(qA)){
		uA.ui=0;
		// return uA.p;
	}
	//handle NaR
	else if (isNaRQX2(qA)){
		uA.ui=0x80000000;
		// return uA.p;
	}

	uZ.q = qA;

	sign = uZ.ui[0]>>63;

	if(sign){
		for (i=7; i>=0; i--){
			if (uZ.ui[i]>0){
				uZ.ui[i] = - uZ.ui[i];
				i--;
				while(i>=0){
					uZ.ui[i] = ~uZ.ui[i];
					i--;
				}
				break;
			}
		}
	}
	//minpos and maxpos

	int noLZ =0;

	for (i=0; i<8; i++){
		if (uZ.ui[i]==0){
			noLZ+=64;
		}
		else{
			uint_fast64_t tmp = uZ.ui[i];
			int noLZtmp = 0;

			while (!(tmp>>63)){
				noLZtmp++;
				tmp= (tmp<<1);
			}

			noLZ+=noLZtmp;
			frac64A = tmp;
			if (i!=7 && noLZtmp!=0){
				frac64A+= ( uZ.ui[i+1]>>(64-noLZtmp) );
				if( uZ.ui[i+1] & (((uint64_t)0x1<<(64-noLZtmp))-1) )
					bitsMore=1;
				i++;
			}
			i++;
			while(i<8){
				if (uZ.ui[i]>0){
					bitsMore = 1;;
					break;
				}
				i++;
			}
			break;
		}
	}
	//default dot is between bit 271 and 272, extreme left bit is bit 0. Last right bit is bit 511.
	//Equations derived from quire32_mult  last_pos = 271 - (kA<<2) - expA and first_pos = last_pos - frac_len
	int kA=(271-noLZ) >> 2;
	expA = 271 - noLZ - (kA<<2) ;


	if(kA<0){
		//regA = (-kA & 0xFFFF);
		regA = -kA;
		regSA = 0;
		regime = 0x40000000>>regA;
	}
	else{
		regA = kA+1;
		regSA=1;
		regime = 0x7FFFFFFF - (0x7FFFFFFF>>regA);
	}

	/*
	if(regA>(x-2)){
		//max or min pos. exp and frac does not matter.
		uA.ui=(regSA) ? (0x7FFFFFFF & ((int32_t)0x80000000>>(x-1)) ): (0x1 << (32-x));
	}
	else{

		//remove hidden bit
		frac64A&=0x7FFFFFFFFFFFFFFF;

		shift = regA+35; //2 es bit, 1 sign bit and 1 r terminating bit , 31+4

		fracA = ((uint32_t) (frac64A>>shift));

		//regime length is smaller than length of posit
		if (regA<x){
			if (regA<=(x-4)){

				bitNPlusOne = (frac64A>>(shift+31-x)) & 0x1;
				if ((frac64A<<(33-shift+x)) !=0) bitsMore=1;
			}
			else {
				if (regA==(x-2)){
					bitNPlusOne = expA&0x2;
					bitsMore = (expA&0x1);
					expA = 0;
				}
				else if (regA==(x-3)){
					bitNPlusOne = expA&0x1;
					//expA>>=1; //taken care of by the pack algo
					expA &=0x2;
				}
				if (frac64A>0){
					fracA=0;
					bitsMore =1;
				}
			}
		}
		else{
			regime=(regSA) ? (regime & ((int32_t)0x80000000>>(x-1)) ): (regime << (32-x));
			expA=0;
			fracA=0;
		}

		expA <<= (28-regA);
		uA.ui = packToP32UI(regime, expA, fracA) & ((int32_t)0x80000000>>(x-1));

		if (bitNPlusOne)
			uA.ui += (((uA.ui>>(32-x)) &0x1) | (uint32_t)bitsMore )<< (32-x);
	}

	if (sign) uA.ui = -uA.ui & 0xFFFFFFFF;*/

	// return uA.p;

	dbg->frac64A = frac64A;

    dbg->expA = expA;

    dbg->kA = kA;

	dbg->regime = regime;

}



