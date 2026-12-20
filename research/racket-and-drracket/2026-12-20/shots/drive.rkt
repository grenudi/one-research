#lang racket/base
;; Drives DrRacket 9.3 from inside its own process and shoots each feature of the demo as a PNG.
;; Run with a fresh profile so the author's preferences stay untouched:
;;   PLTUSERHOME=$(mktemp -d) GDK_BACKEND=x11 racket drive.rkt DEMO-DIR OUT-DIR
(require racket/gui/base racket/class racket/file "drive-lib.rkt")

(define args (current-command-line-arguments))
(define demo (simplify-path (path->complete-path (vector-ref args 0))))
(shots-dir (simplify-path (path->complete-path (vector-ref args 1))))
(make-directory* (shots-dir))

(define (drive)
  (define fr (frame))
  (printf "frame up: ~a\n" (on-gui (lambda () (send fr get-label))))
  ;; wide enough that the toolbar shows every button with its label
  (on-gui (lambda () (send fr resize 1180 820) (send fr reflow-container)))
  ;; 1. a file opened by path: DrRacket has no file tree, a file comes by Open or a require
  (on-gui (lambda () (send fr change-to-file (build-path demo "main.rkt"))))
  (define label "main.rkt - DrRacket")
  (wait-until "main.rkt" (lambda () (equal? (send fr get-label) "main.rkt")))
  (define defs (on-gui (lambda () (send fr get-definitions-text))))
  (shot "01-main-opened" label #:delay 3)
  ;; 2. Check Syntax: colours, then arrows tacked from the binding of `circles`
  (push fr "Check Syntax")
  (wait-until "check syntax" (lambda () ((cs-method (quote arrows-visible?)) defs)) #:secs 120)
  (sleep 2)
  (on-gui (lambda () (send defs set-position (+ 8 (pos-of defs "(define circles")))
                     ((cs-method (quote tack)) defs)))
  (shot "02-check-syntax-arrows-local" label)
  (on-gui (lambda () ((cs-method (quote tack)) defs)))
  ;; arrows into a required module: `area` and `scale` point at the require line
  (on-gui (lambda () (send defs set-position (+ 1 (pos-of defs "area (scale")))
                     ((cs-method (quote tack)) defs)))
  (shot "03-check-syntax-arrow-to-require" label)
  (on-gui (lambda () ((cs-method (quote tack)) defs)))
  ;; 3. the insertion point on a library name: the blue box (docs) in the upper right
  (on-gui (lambda () (send defs set-position (+ 2 (pos-of defs "(map circle")))
                     ;; the blue box starts folded into the corner; this is its key's function
                     (send defs toggle-syncheck-docs)))
  (shot "04-blue-box" label #:delay 4)
  (on-gui (lambda () (send defs toggle-syncheck-docs)))
  ;; 4. Run: the REPL is the definitions' module, reset on every Run
  (on-gui (lambda () (send fr execute-callback)))
  (sleep 4)
  (define ints (on-gui (lambda () (send fr get-interactions-text))))
  (on-gui (lambda () (send ints insert "(swap-pair (cons 'a 'b))" (send ints last-position))
                     (send ints do-submission)))
  (sleep 2)
  (on-gui (lambda () (send ints insert "(area (car circles))" (send ints last-position))
                     (send ints do-submission)))
  (shot "05-run-repl" label #:delay 2)
  ;; 5. the module browser: the require graph of this module, in the frame
  (choose fr "View" "Show Module Browser")
  (shot "06-module-browser-pane" label #:delay 2)
  (on-gui (lambda () (send fr reflow-container)))
  (with-handlers ([exn:fail? (lambda (e) (printf "module browser refresh: ~a\n" (exn-message e)))])
    (push fr "Refresh"))
  (shot "07-module-browser-graph" label #:delay 8)
  (choose fr "View" "Hide Module Browser")
  ;; 6. the macro stepper on the same module
  (with-handlers ([exn:fail? (lambda (e) (printf "macro stepper: ~a\n" (exn-message e)))])
    (push fr "Macro Stepper")
    (define ms (wait-until "macro stepper"
                           (lambda () (for/first ([w (get-top-level-windows)]
                                                  #:when (regexp-match? #rx"Macro stepper" (send w get-label)))
                                        w))
                           #:secs 60))
    (shot "08-macro-stepper" (on-gui (lambda () (send ms get-label))) #:delay 4))
  ;; 7. a teaching language and its algebraic stepper
  (on-gui (lambda () (send fr open-in-new-tab (build-path demo "bsl-step.rkt"))))
  (define bl "bsl-step.rkt - DrRacket")
  (wait-until "bsl-step.rkt" (lambda () (equal? (send fr get-label) "bsl-step.rkt")))
  (shot "09-teaching-language" bl #:delay 3)
  (with-handlers ([exn:fail? (lambda (e) (printf "stepper: ~a\n" (exn-message e)))])
    (push fr "Step")
    (define st (wait-until "stepper"
                           (lambda () (for/first ([w (get-top-level-windows)]
                                                  #:when (regexp-match? #rx"Stepper" (send w get-label)))
                                        w))
                           #:secs 60))
    (shot "10-stepper" (on-gui (lambda () (send st get-label))) #:delay 4))
  (printf "windows: ~a\n" (on-gui (lambda () (map (lambda (w) (send w get-label)) (get-top-level-windows)))))
  (exit 0))

(start-drracket! drive)
