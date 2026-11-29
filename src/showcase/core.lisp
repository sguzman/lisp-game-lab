(defpackage #:lab.showcase.core
  (:use #:cl)
  (:export #:next-seed #:frame-time #:capture-frames #:camera-position
           #:fixture-layout #:positive-setting #:run-tests))
(in-package #:lab.showcase.core)

(defun next-seed (state)
  "Explicit 32-bit LCG; independent of implementation random-state."
  (ldb (byte 32 0) (+ (* 1664525 state) 1013904223)))

(defun frame-time (frame)
  (/ frame 60d0))

(defun capture-frames (frames)
  (check-type frames (integer 1 36000))
  (remove-duplicates (list 0 (floor frames 2) (1- frames))))

(defun camera-position (frame)
  (let ((angle (* 0.6d0 (frame-time frame))))
    (list (* 12d0 (cos angle)) 6d0 (* 12d0 (sin angle)))))

(defun fixture-layout (seed)
  (loop repeat 7
        for state = (next-seed seed) then (next-seed state)
        for index from -3
        collect (list (* 1.8d0 index)
                      (+ 1d0 (/ (mod state 200) 100d0)))))

(defun positive-setting (name default maximum)
  (let* ((raw (uiop:getenv name))
         (value (if raw (parse-integer raw) default)))
    (unless (<= 1 value maximum)
      (error "~A must be in 1..~D." name maximum))
    value))

(defun run-tests ()
  (assert (= 1015568748 (next-seed 1)))
  (assert (= 1586005467 (next-seed 1015568748)))
  (assert (= 1d0 (frame-time 60)))
  (assert (equal '(0) (capture-frames 1)))
  (assert (equal '(0 1) (capture-frames 2)))
  (assert (equal '(0 30 59) (capture-frames 60)))
  (assert (equal (fixture-layout 42) (fixture-layout 42)))
  (assert (not (equal (fixture-layout 42) (fixture-layout 43))))
  (assert (= 7 (length (fixture-layout 42))))
  (dolist (item (fixture-layout 42))
    (assert (<= 1d0 (second item) 3d0)))
  (assert (not (equal (camera-position 0) (camera-position 60))))
  (format t "~&Showcase headless tests passed.~%"))
