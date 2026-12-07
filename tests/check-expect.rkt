;; The first three lines of this file were inserted by DrRacket. They record metadata
;; about the language level of this file in a form that our tools can easily process.
#reader(lib "htdp-intermediate-lambda-reader.ss" "lang")((modname |check-expect|) (read-case-sensitive #t) (teachpacks ()) (htdp-settings #(#t constructor repeating-decimal #f #t none #f () #f)))

(define (square x)
  (* x x))

(+ 1 3)
(check-expect (square 2) 4)
(check-expect (square 3) 9)
(check-expect (square 4) 16)
(check-expect (square 5) 25)
(check-expect (square 6) 2) ;; test fail  

;; In NORMAL mode, use keybinding <space>rr to run the code
