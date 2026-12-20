#lang racket/base
(require racket/linklet ffi/unsafe/vm racket/pretty)
;; a linklet written by hand, compiled by schemify+Chez, instantiated
(define l (compile-linklet '(linklet () (add) (define-values (add) (lambda (a b) (+ a b)))) 'hand))
(printf "linklet? ~a  directory? ~a\n" (linklet? l) (linklet-directory? l))
(define inst (instantiate-linklet l '()))
(printf "add 2 3 via linklet instance: ~a\n" ((instance-variable-value inst 'add) 2 3))
(printf "exports: ~s\n" (linklet-export-variables l))
;; reach Chez directly
(printf "Chez says: ~a\n" (vm-eval '(let ([f (lambda (a b) (fx+ a b))]) (f 2 3))))
(printf "vm-primitive inspect/object: ~a\n" (vm-primitive 'inspect/object))
(printf "Chez expand/optimize of (lambda (a b) (+ a b)):\n")
(pretty-write (vm-eval '(expand/optimize '(lambda (a b) (+ a b)))))
(pretty-write (vm-eval '(parameterize ([optimize-level 3]) (expand/optimize '(lambda (a b) (+ a b))))))
