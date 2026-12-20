#lang racket/base
(provide add add-fx)
(require racket/fixnum)
(define (add a b) (+ a b))
(define (add-fx a b) (fx+ a b))
