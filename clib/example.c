#include "k.h"

K1(cfunc) {
    R kb(1);
}

K1(kexport) {
    K keys = ktn(KS, 1);
    K functions = ktn(0, 1);
    kS(keys)[0] = ss("cfunc");
    kK(functions)[0] = dl((void*)cfunc, 1);
    R xD(keys, functions);
}
