#lang racket/base
(define ns (make-base-namespace))
(define stx (parameterize ([read-accept-reader #t]) (with-input-from-file "add.rkt" (lambda () (port-count-lines! (current-input-port)) (read-syntax "add.rkt")))))
(void (parameterize ([current-namespace ns]) (compile stx)))
