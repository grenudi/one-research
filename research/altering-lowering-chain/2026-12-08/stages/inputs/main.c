#include <stdint.h>
#include <stddef.h>
uint32_t sum_of_squares(const uint32_t *p, size_t n);
int main(void) { static volatile uint32_t v[4] = {1, 2, 3, 4}; return (int)sum_of_squares((const uint32_t *)v, 4); }
