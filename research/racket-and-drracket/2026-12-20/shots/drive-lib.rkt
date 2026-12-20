#lang racket/base
;; What the drivers share (drive.rkt on the demo, drive-scribble.rkt on Scribble's own code): they run inside
;; DrRacket's process (DrRacket started by dynamic-require in the same namespace), call its buttons' and menus'
;; commands directly - framework/test's test:button-push wants the keyboard focus, which the author's desktop holds -
;; and shoot a window with `import -window TITLE` (ImageMagick) through XWayland.
(require racket/gui/base racket/class racket/system racket/promise)
(provide shots-dir on-gui wait-until shot frame push choose cs-method pos-of window-titled start-drracket!)

;; where shot writes its PNGs
(define shots-dir (make-parameter (current-directory)))

;; Runs thunk on DrRacket's GUI thread and returns its value; an error there comes back here.
(define (on-gui thunk)
  (define ch (make-channel))
  (queue-callback (lambda () (channel-put ch (with-handlers ([exn:fail? values]) (thunk)))))
  (define v (channel-get ch))
  (if (exn:fail? v) (raise v) v))

(define (wait-until what pred #:secs [secs 60])
  (let loop ([n 0])
    (cond [(on-gui pred) => values]
          [(> n (* secs 10)) (error 'drive "timed out waiting for ~a" what)]
          [else (sleep 0.1) (loop (add1 n))])))

(define (shot name title #:delay [delay 1.0])
  (sleep delay)
  (define f (build-path (shots-dir) (format "~a.png" name)))
  (unless (system* (find-executable-path "import") "-window" title (path->string f))
    (error 'drive "import failed for ~a" title))
  (printf "shot ~a (~a)\n" name title))

;; The first top-level window whose label matches rx.
(define (window-titled rx)
  (for/first ([w (get-top-level-windows)] #:when (regexp-match? rx (send w get-label))) w))

;; A DrRacket frame: its label is the file's name (the window manager's title adds " - DrRacket").
(define (frame)
  (wait-until "a DrRacket frame"
              (lambda () (for/first ([w (get-top-level-windows)]
                                     #:when (object-method-arity-includes? w 'get-definitions-text 0))
                           w))))

;; Pushes a button of a window by its label. DrRacket's toolbar buttons are mrlib's switchable-button%, a canvas.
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
;; (drracket/private/syncheck/local-member-names). Requiring that module before DrRacket starts breaks DrRacket's
;; load order, so their keys are taken by eval once it is up, in the namespace DrRacket was loaded into.
(define cs-ns (current-namespace))
(define cs-methods
  (delay
    (parameterize ([current-namespace cs-ns])
      (namespace-require 'racket/base)
      (eval '(require racket/class drracket/private/syncheck/local-member-names))
      (hash 'arrows-visible? (eval '(lambda (t) (send t syncheck:arrows-visible?)))
            'tack (eval '(lambda (t) (send t syncheck:tack/untack-arrows t)))
            'rename (eval '(lambda (t) (send t syncheck:rename-identifier t)))))))
(define (cs-method name) (hash-ref (force cs-methods) name))

;; The position of the nth occurrence of str in an editor's text.
(define (pos-of defs str [nth 0])
  (define all (regexp-match-positions* (regexp-quote str) (send defs get-text)))
  (car (list-ref all nth)))

;; Starts DrRacket in this process, with drive run in a thread beside it; exits 1 if drive fails. DrRacket opens
;; its command line's arguments as files and reads them after this returns: they are cleared for good.
(define (start-drracket! drive)
  (void (thread (lambda ()
                  (with-handlers ([(lambda (e) #t)
                                   (lambda (e) (eprintf "drive failed: ~a\n" (if (exn? e) (exn-message e) e)) (exit 1))])
                    (drive)))))
  (current-command-line-arguments (vector))
  (dynamic-require 'drracket #f))
