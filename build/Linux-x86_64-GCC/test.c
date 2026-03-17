#include <stdio.h>
#include "softposit.h"

int main(){

    posit16_t a = convertDoubleToP16(1.5);
    posit16_t b = convertDoubleToP16(2.6);

    posit16_t c = p16_add(a,b);

    printf("Result = %f\n", convertP16ToDouble(c));

    return 0;
}
