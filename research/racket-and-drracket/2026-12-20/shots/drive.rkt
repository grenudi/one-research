#lang racket/base
;; Drives DrRacket 9.3 from inside its own process and shoots each feature as a PNG.
;; Run with a fresh profile so the author's preferences stay untouched:
;;   PLTUSERHOME=$(mktemp -d) GDK_BACKEND=x11 racket drive.rkt DEMO-DIR OUT-DIR
;; Each shot is `import -window LABEL` (ImageMagick) of the X11 window through XWayland.
(require racket/gui/base racket/class racket/system racket/file racket/list
         racket/promise framework framework/test)

(define args (current-command-line-arguments))
(define demo (simplify-path (path->complete-path (vector-ref args 0))))
(define out (simplify-path (path->complete-path (vector-ref args 1))))
(make-directory* out)

(define (on-gui thunk)
  (define ch (make-channel))
  ;; an error on the GUI thread comes back to the caller, rather than leaving it waiting
  (queue-callback (lambda () (channel-put ch (with-handlers ([exn:fail? values]) (thunk)))))
  (define v (channel-get ch))
  (if (exn:fail? v) (raise v) v))

(define (wait-until what pred #:secs [secs 60])
  (let loop ([n 0])
    (cond [(on-gui pred) => values]
          [(> n (* secs 10)) (error 'drive "timed out waiting for ~a" what)]
          [else (sleep 0.1) (loop (add1 n))])))

(define (shot name label #:delay [delay 1.0])
  (sleep delay)
  (define f (build-path out (format "~a.png" name)))
  (unless (system* (find-executable-path "import") "-window" label (path->string f))
    (error 'drive "import failed for ~a" label))
  (printf "shot ~a (~a)\n" name label))

(define (frame) (wait-until "a DrRacket frame"
                            (lambda () (for/first ([w (get-top-level-windows)]
                                                   ;; a DrRacket frame's label is the file's name; the window manager's title
                                                   ;; adds " - DrRacket"
                                                   #:when (object-method-arity-includes? w 'get-definitions-text 0))
                                         w))))

;; Pushes a button of a window by its label, without needing the keyboard focus
;; (framework/test's test:button-push wants the window focused).
(define (push win label)
  (on-gui
   (lambda ()
     (define (label-of b)
       (define l (send b get-label))
       (cond [(string? l) l]
             [(list? l) (for/first ([x l] #:when (string? x)) x)]
             [else #f]))
     (define b
       (let walk ([w win])
         (cond [(and (is-a? w button%) (equal? (label-of w) label)) w]
               ;; DrRacket's toolbar buttons are mrlib's switchable-button%, a canvas
               [(and (object-method-arity-includes? w 'get-button-label 0)
                     (equal? (send w get-button-label) label)) w]
               [(is-a? w area-container<%>) (for/or ([c (send w get-children)]) (walk c))]
               [else #f])))
     (unless b (error 'push "no button ~s" label))
     (if (is-a? b button%)
         (send b command (new control-event% [event-type 'button]))
         (send b command)))))

;; Chooses a menu item of a frame by the labels of its menu and item (mnemonic & ignored).
(define (choose win menu-label item-label)
  (on-gui
   (lambda ()
     (define (plain s) (regexp-replace* #rx"&" s ""))
     (define m (for/first ([m (send (send win get-menu-bar) get-items)]
                           #:when (equal? (plain (send m get-label)) menu-label))
                 m))
     (unless m (error 'choose "no menu ~s" menu-label))
     (send m on-demand)
     (define i (for/first ([i (send m get-items)]
                           #:when (and (is-a? i labelled-menu-item<%>)
                                       (equal? (plain (send i get-label)) item-label)))
                 i))
     (unless i (error 'choose "no item ~s in ~s: ~s" item-label menu-label
                      (for/list ([i (send m get-items)] #:when (is-a? i labelled-menu-item<%>))
                        (send i get-label))))
     (send i command (new control-event% [event-type 'menu])))))

;; Check Syntax's own methods on the definitions text are local member names
;; (drracket/private/syncheck/local-member-names). Requiring that module before DrRacket
;; starts breaks DrRacket's load order, so their keys are taken by eval once it is up, in
;; the namespace DrRacket was loaded into.
(define cs-ns (current-namespace))
(define cs-methods
  (delay
    (parameterize ([current-namespace cs-ns])
      (namespace-require 'racket/base)
      (eval '(require racket/class drracket/private/syncheck/local-member-names))
      (hash 'arrows-visible? (eval '(lambda (t) (send t syncheck:arrows-visible?)))
            'tack (eval '(lambda (t) (send t syncheck:tack/untack-arrows t)))))))
(define (cs-method name) (hash-ref (force cs-methods) name))

(define (pos-of defs str [nth 0])
  (define all (regexp-match-positions* (regexp-quote str) (send defs get-text)))
  (car (list-ref all nth)))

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

(void (thread (lambda ()
                (with-handlers ([(lambda (e) #t) (lambda (e) (eprintf "drive failed: ~a\n" (if (exn? e) (exn-message e) e)) (exit 1))])
                  (drive)))))
;; DrRacket opens its command line's arguments as files, and reads them after this module's
;; body has returned: clear them for good, not inside a parameterize
(current-command-line-arguments (vector))
(dynamic-require 'drracket #f)
