#lang scribble/manual
@; A small Scribble document: prose, a definition of a library's function, and
@; cross-references resolved by binding (for-label), not by name.
@(require (for-label racket/base "../demo/shapes.rkt"))
@title{Circles}

@defmodule[(file "../demo/shapes.rkt")]

The library gives one struct and two functions.
A use of @racket[map] here links to @racketmodname[racket/base]'s @racket[map], because
the name is resolved through its binding.

@defstruct*[circle ([radius real?])]{A circle by its radius.}

@defproc[(area [c circle?]) real?]{The area of @racket[c].}
@defproc[(scale [c circle?] [k positive?]) circle?]{@racket[c] made @racket[k] times larger.}
