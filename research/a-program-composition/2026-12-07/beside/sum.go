package main

import "os"

//go:noinline
func sumOfSquares(xs []uint32) uint32 {
	var s uint32
	for _, x := range xs {
		s += x * x
	}
	return s
}

func main() { os.Exit(int(sumOfSquares([]uint32{1, 2, 3, 4}))) }
