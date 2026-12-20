#lang racket/base
;; A small library module: one struct, two functions with contracts.
(require racket/contract racket/math)
(provide (struct-out circle)
         (contract-out [area (-> circle? real?)]
                       [scale (-> circle? positive? circle?)]))

(struct circle (radius) #:transparent)

(define (area c) (* pi (sqr (circle-radius c))))
(define (scale c k) (circle (* k (circle-radius c))))
