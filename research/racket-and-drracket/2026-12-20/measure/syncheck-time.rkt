#lang racket/base
;; Times what DrRacket's Check Syntax does to a file, headless: read, expand, then the
;; whole Check Syntax pass (drracket/check-syntax's show-content, which expands again and
;; walks the fully expanded program). Counts what it would draw: binding arrows, tooltips,
;; unused requires. Run: racket syncheck-time.rkt FILE ...
(require drracket/check-syntax racket/list racket/format)

(define (ms thunk)
  (collect-garbage)
  (define t0 (current-inexact-milliseconds))
  (define v (thunk))
  (values v (- (current-inexact-milliseconds) t0)))

(define (lines f) (length (call-with-input-file f (lambda (in) (for/list ([l (in-lines in)]) l)))))

(define (count-of kind anns)
  (for/sum ([a anns]) (if (eq? (vector-ref a 0) kind) 1 0)))

(for ([f (current-command-line-arguments)])
  (define p (simplify-path (path->complete-path f)))
  (define-values (dir _n _d) (split-path p))
  (parameterize ([current-namespace (make-base-namespace)]
                 [current-load-relative-directory dir]
                 [read-accept-reader #t]
                 [read-accept-lang #t])
    (define-values (stx t-read)
      (ms (lambda () (call-with-input-file p (lambda (in) (port-count-lines! in) (read-syntax p in))))))
    (define-values (expanded t-expand) (ms (lambda () (expand stx))))
    (define-values (anns t-sync) (ms (lambda () (show-content p))))
    (define (count kind) (count-of kind anns))
    (printf "~a\t~a lines\tread ~a ms\texpand ~a ms\tcheck-syntax ~a ms\tarrows ~a\ttooltips ~a\tunused-require ~a\tannotations ~a\n"
            f (lines p) (~r t-read #:precision 0) (~r t-expand #:precision 0) (~r t-sync #:precision 0)
            (count 'syncheck:add-arrow/name-dup/pxpy) (count 'syncheck:add-mouse-over-status)
            (count 'syncheck:add-unused-require) (length anns))))
