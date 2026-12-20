#lang racket
;; Uses shapes.rkt; Check Syntax draws an arrow from every use to its binding,
;; across this file and into the required modules.
(require "shapes.rkt")

(define (swap-pair p) (cons (cdr p) (car p)))

(define-syntax-rule (twice e) (begin e e))

(define circles (map circle '(1 2 3)))

(define total
  (for/sum ([c (in-list circles)])
    (area (scale c 2))))

(module+ test
  (require rackunit)
  (check-equal? (swap-pair (cons 1 2)) (cons 2 1)))

(twice (displayln total))
