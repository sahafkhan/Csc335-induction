#lang racket

;; ----------------------------
;; Multiplication by repeated addition
;; ----------------------------
(define my-mult
  (lambda (a b)
    (cond
      ((= b 0) 0)
      (else (+ a (my-mult a (- b 1)))))))

(define mult-steps
  (lambda (a b)
    (cond
      ((= b 0)
       (list (format "my-mult(~a, 0) = 0" a)))
      (else
       (cons
        (format "my-mult(~a, ~a) = ~a + my-mult(~a, ~a)"
                a b a a (- b 1))
        (mult-steps a (- b 1)))))))

;; ----------------------------
;; Quotient by repeated subtraction
;; ----------------------------
(define my-quotient
  (lambda (n d)
    (cond
      ((< n d) 0)
      (else (+ 1 (my-quotient (- n d) d))))))

(define quotient-steps
  (lambda (n d)
    (cond
      ((< n d)
       (list (format "~a < ~a, stop. Quotient contribution = 0" n d)))
      (else
       (cons
        (format "~a - ~a = ~a, add 1 to quotient"
                n d (- n d))
        (quotient-steps (- n d) d))))))

;; ----------------------------
;; Pascal Triangle
;; ----------------------------
(define add-pairs
  (lambda (row)
    (cond
      ((or (null? row) (null? (cdr row))) '())
      (else
       (cons (+ (car row) (cadr row))
             (add-pairs (cdr row)))))))

(define next-row
  (lambda (row)
    (append (list 1)
            (add-pairs row)
            (list 1))))

(define pascal
  (lambda (n)
    (cond
      ((= n 0) (list (list 1)))
      (else
       (let ((previous (pascal (- n 1))))
         (append previous
                 (list (next-row (last previous)))))))))

(define row-sum
  (lambda (row)
    (cond
      ((null? row) 0)
      (else (+ (car row) (row-sum (cdr row)))))))

(define show-rows
  (lambda (rows)
    (cond
      ((null? rows) 'done)
      (else
       (display (car rows))
       (display " | sum = ")
       (display (row-sum (car rows)))
       (newline)
       (show-rows (cdr rows))))))

;; ----------------------------
;; Power Set / Subsets
;; ----------------------------

;; append helper

(define my-append
  (lambda (lst1 lst2)
    (cond
      ((null? lst1) lst2)
      (else
       (cons (car lst1)
             (my-append (cdr lst1) lst2))))))

;; add element to every subset

(define add-to-all
  (lambda (x subsets)
    (cond
      ((null? subsets) '())
      (else
       (cons
        (cons x (car subsets))
        (add-to-all x (cdr subsets)))))))

;; recursive power set

(define power-set
  (lambda (lst)
    (cond
      ((null? lst)
       (list '()))

      (else
       (let* ((rest-subsets
               (power-set (cdr lst)))

              (with-first
               (add-to-all
                (car lst)
                rest-subsets)))

         (my-append
          rest-subsets
          with-first))))))

;; count subsets

(define count-subsets
  (lambda (lst)
    (length (power-set lst))))

;; recursive explanation steps

(define subset-steps
  (lambda (lst)
    (cond

      ((null? lst)
       (list
        "Reached empty set {}"
        "Power set of empty set is: { {} }"))

      (else

       (cons

        (format
         "Take element ~a -> split into WITHOUT ~a and WITH ~a"
         (car lst)
         (car lst)
         (car lst))

        (subset-steps (cdr lst)))))))

;; ----------------------------
;; Command line arguments
;; ----------------------------
(define args (current-command-line-arguments))
(define mode (vector-ref args 0))

(cond

  ;; multiplication mode
  ((string=? mode "mult")
   (define a (string->number (vector-ref args 1)))
   (define b (string->number (vector-ref args 2)))

   (display (my-mult a b))
   (newline)

   (for-each
    (lambda (step)
      (display step)
      (newline))
    (mult-steps a b)))

  ;; quotient mode
  ((string=? mode "quotient")
   (define n (string->number (vector-ref args 1)))
   (define d (string->number (vector-ref args 2)))

   (display (my-quotient n d))
   (newline)

   (for-each
    (lambda (step)
      (display step)
      (newline))
    (quotient-steps n d)))

  ;; pascal triangle mode
  ((string=? mode "pascal")
   (define n (string->number (vector-ref args 1)))

   (show-rows (pascal n)))

  ;; power set mode
  ((string=? mode "powerset")

   (define n
     (string->number
      (vector-ref args 1)))

   ;; create list (1 2 3 ... n)

   (define build-list-helper
     (lambda (k n)
       (cond
         ((> k n) '())
         (else
          (cons k
                (build-list-helper (+ k 1) n))))))

   (define original-set
     (build-list-helper 1 n))

   (define result
     (power-set original-set))

   ;; print original set

   (display original-set)
   (newline)

   ;; print power set

   (display result)
   (newline)

   ;; print number of subsets

   (display (count-subsets original-set))
   (newline)

   ;; print recursive steps

   (for-each
    (lambda (step)
      (display step)
      (newline))
    (subset-steps original-set))))
