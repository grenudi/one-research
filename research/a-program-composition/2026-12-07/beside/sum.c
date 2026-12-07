#include <stdint.h>
#include <stddef.h>
__attribute__((noinline)) uint32_t sum_of_squares(const uint32_t *xs, size_t n) {
    uint32_t s = 0;
    for (size_t i = 0; i < n; i++) s += xs[i] * xs[i];
    return s;
}
int main(void) { volatile uint32_t v[4] = {1, 2, 3, 4}; return sum_of_squares((const uint32_t *)v, 4); }
