
#lang racket/base

(require racket/cmdline)

;; -------------------------------------------------------
;; Configuration
;; -------------------------------------------------------

(define-values (limit-mb filepath)
  (command-line
    #:program "memory-runner"
    #:args (limit-mb filepath)
    (values (string->number limit-mb) filepath)))

(unless (and (exact-integer? limit-mb)
             (positive? limit-mb))
  (error 'memory-runner
         "memory limit must be a positive integer"))

(define memory-limit (* limit-mb 1024 1024))

;; -------------------------------------------------------
;; Custodian
;; -------------------------------------------------------

(define worker-custodian (make-custodian))

(custodian-limit-memory
  worker-custodian
  memory-limit)

;; The worker writes its result here before terminating.
;; 'terminated means no result was reported.
(define result-box (box 'terminated))

;; -------------------------------------------------------
;; Worker
;; -------------------------------------------------------

(define worker
  (parameterize ([current-custodian worker-custodian])
    (thread
      (lambda ()
        (define succeeded?
          (with-handlers
            ([exn?
               (lambda (e)
                 ((error-display-handler)
                  (exn-message e)
                  e)
                 #f)])

            (parameterize
              ([current-namespace (make-base-namespace)])

              ;; Load the HtDP testing engine.
              (namespace-require
                'test-engine/racket-tests)

              ;; Execute the target Racket file.
              (dynamic-require
                (string->path filepath)
                #f)

              ;; Run check-expect tests.
              (eval '(test)))

            #t))

        ;; Report completion before the worker exits.
        (set-box! result-box succeeded?)))))

;; -------------------------------------------------------
;; Wait for completion
;; -------------------------------------------------------

(sync (thread-dead-evt worker))

(define outcome (unbox result-box))

;; Release resources managed by the worker custodian.
(custodian-shutdown-all worker-custodian)

;; -------------------------------------------------------
;; Exit status
;; -------------------------------------------------------

(cond
  [(eq? outcome 'terminated)
   (eprintf "RACKET_REPL_MEMORY_LIMIT_EXCEEDED\n")
   (exit 125)]

  [(not outcome)
   (exit 1)]

  [else
    (exit 0)])
