(defun add (a b) (+ a b))
(defun add-fix (a b) (declare (fixnum a b) (optimize speed (safety 0))) (the fixnum (+ a b)))
