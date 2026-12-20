#lang racket/base
(require racket/pretty)
(define ns (make-base-namespace))
(define stx
  (parameterize ([current-namespace ns] [read-accept-reader #t])
    (expand (with-input-from-file "add.rkt"
              (lambda () (port-count-lines! (current-input-port)) (read-syntax "add.rkt"))))))
;; find the `add` identifier in (define-values (add) ...)
(define (find s)
  (syntax-case s ()
    [(dv (id) rhs) (and (identifier? #'dv) (eq? (syntax-e #'dv) 'define-values)) #'id]
    [(a . b) (or (find #'a) (find #'b))]
    [_ #f]))
(define id (find stx))
(printf "identifier: ~s\n" id)
(pretty-write (syntax-debug-info id))
(printf "identifier-binding: ~s\n" (identifier-binding id))
(define plus (syntax-case stx () [_ (let loop ([s stx]) (syntax-case s () [(a . b) (or (loop #'a) (loop #'b))] [x (and (identifier? #'x) (eq? (syntax-e #'x) '+)) #'x] [_ #f]))]))
(printf "+ binding: ~s\n" (identifier-binding plus))
(define cm (parameterize ([current-namespace ns]) (compile stx)))
(printf "module-compiled-imports: ~s\n" (module-compiled-imports cm))
(printf "module-compiled-exports: ~s\n" (call-with-values (lambda () (module-compiled-exports cm)) list))
(printf "module-compiled-submodules: ~s\n" (module-compiled-submodules cm #f))
