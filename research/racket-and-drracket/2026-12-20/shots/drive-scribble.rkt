#lang racket/base
;; Drives DrRacket 9.3 on the Racket authors' own code - a checkout of racket/scribble - and shoots each feature:
;; Check Syntax's arrows in a library module and in a Scribble document, a require's arrows to every name it brings,
;; the rename dialog (cancelled: nothing is changed or saved), and the module browser on scribble/manual.
;;   PLTUSERHOME=$(mktemp -d) GDK_BACKEND=x11 racket drive-scribble.rkt SCRIBBLE-CHECKOUT OUT-DIR
(require racket/gui/base racket/class racket/file "drive-lib.rkt")

(define args (current-command-line-arguments))
(define scribble (simplify-path (path->complete-path (vector-ref args 0))))
(shots-dir (simplify-path (path->complete-path (vector-ref args 1))))
(make-directory* (shots-dir))

(define (open fr rel)
  (define p (build-path scribble rel))
  (define-values (_dir name _d) (split-path p))
  (on-gui (lambda () (send fr open-in-new-tab p)))
  (wait-until (path->string name) (lambda () (equal? (send fr get-label) (path->string name))))
  (format "~a - DrRacket" name))

(define (check-syntax fr)
  (define defs (on-gui (lambda () (send fr get-definitions-text))))
  ;; a new tab shows its language's buttons only once the #lang line is read: wait for the button
  (let loop ([n 0])
    (unless (with-handlers ([exn:fail? (lambda (e) (if (> n 300) (raise e) #f))])
              (push fr "Check Syntax")
              #t)
      (sleep 0.1)
      (loop (add1 n))))
  (wait-until "check syntax" (lambda () ((cs-method 'arrows-visible?) defs)) #:secs 180)
  ;; on a large module the results are still being installed after the first arrows exist; a tack made
  ;; before they are all in is dropped
  (sleep 8)
  defs)

;; Tacks the arrows of the name at pos, scrolled so that line is near the top.
(define (tack-at defs pos)
  (on-gui (lambda ()
            (send defs scroll-to-position (min (send defs last-position) (+ pos 1500)))
            (send defs scroll-to-position (max 0 (- pos 200)))
            (send defs set-position pos)
            ((cs-method 'tack) defs))))

;; Which occurrence of str is the first one after position from.
(define (index-of-after defs str from)
  (define all (regexp-match-positions* (regexp-quote str) (on-gui (lambda () (send defs get-text)))))
  (for/first ([p all] [i (in-naturals)] #:when (> (car p) from)) i))

(define (untack defs) (on-gui (lambda () ((cs-method 'tack) defs))))

(define (drive)
  (define fr (frame))
  (on-gui (lambda () (send fr resize 1400 900) (send fr reflow-container)))
  ;; 1. a library module of Scribble: the arrows of one local binding - p of extract-id's loop, whose uses are
  ;; on the same screen (an arrow to a use out of view is not drawn)
  (define proc (open fr "scribble-lib/scribble/private/manual-proc.rkt"))
  (define defs (check-syntax fr))
  (define at (+ 10 (pos-of defs "(define (extract-id")))
  ;; 2. a require: arrows from it to every name it brings into this module (taken first: the first tack after
  ;; Check Syntax on this module was dropped in two runs, this one never)
  (define req (+ 1 (pos-of defs "\"manual-utils.rkt\"")))
  (tack-at defs req)
  (shot "12-scribble-arrows-of-a-require" proc #:delay 2)
  (untack defs)
  (tack-at defs (+ 12 (pos-of defs "(let loop ([p p])" (index-of-after defs "(let loop ([p p])" at))))
  (shot "11-scribble-arrows-of-a-definition" proc #:delay 2)
  (untack defs)
  ;; 3. rename by binding: the dialog, shot and cancelled
  ;; on a parameter of extract-id, bound once and used in its body
  (define param (+ 2 (pos-of defs "stx-id" (index-of-after defs "stx-id" at))))
  (on-gui (lambda () (send defs set-position param)))
  (queue-callback (lambda () ((cs-method 'rename) defs)))
  (with-handlers ([exn:fail? (lambda (e) (printf "rename: ~a\n" (exn-message e)))])
    (define dlg (wait-until "the rename dialog" (lambda () (window-titled #rx"^Rename")) #:secs 45))
    (shot "13-scribble-rename" (on-gui (lambda () (send dlg get-label))) #:delay 2)
    (on-gui (lambda () (send dlg show #f))))
  (sleep 1)
  (unless (on-gui (lambda () (not (send defs is-modified?))))
    (error 'drive "manual-proc.rkt was modified: nothing may change"))
  ;; 4. a Scribble document: its names are bindings too, arrows from the require that brings them
  (define doc (open fr "scribble-doc/scribblings/scribble/bnf.scrbl"))
  (define ddefs (check-syntax fr))
  (tack-at ddefs (+ 1 (pos-of ddefs "scribble/bnf")))
  (shot "14-scribble-document-arrows" doc #:delay 2)
  (untack ddefs)
  ;; 5. the module browser on manual-proc.rkt, back in its tab: the module's require graph. (On scribble/manual
  ;; the run reached its 500 s bound before any shot, 2026-12-20.) While the browser computes, the GUI thread may be busy: each step is
  ;; bounded, and the shot is taken whatever it shows.
  (on-gui (lambda () (send fr change-to-tab (cadr (send fr get-tabs)))))
  (choose fr "View" "Show Module Browser")
  (define refreshed
    (sync/timeout 120
                  (thread (lambda ()
                            ;; Refresh refuses until the browser has read the installed packages
                            ;; ("get-pkgs: not yet computed")
                            (let loop ([n 0])
                              (sleep 1)
                              (unless (with-handlers ([exn:fail? (lambda (e) (if (> n 60) (raise e) #f))])
                                        (push fr "Refresh")
                                        #t)
                                (loop (add1 n))))))))
  (printf "module browser refreshed: ~a\n" (and refreshed #t))
  (shot "15-scribble-module-browser" proc #:delay 45)
  (unless (on-gui (lambda () (for/and ([t (send fr get-tabs)])
                               (not (send (send t get-defs) is-modified?)))))
    (error 'drive "a file was modified: nothing may change"))
  (exit 0))

(start-drracket! drive)
