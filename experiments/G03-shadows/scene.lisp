(defpackage #:lab.shadows.scene
  (:use #:cl)
  (:export #:geometry #:light-position))
(in-package #:lab.shadows.scene)

(defun geometry ()
  "Return box descriptors (position dimensions RGB), shared by both render passes."
  (let ((boxes nil))
    (flet ((box (x y z w h d color)
             (push (list (list x y z) (list w h d) color) boxes)))
      (box 0 -0.3 0 24 0.6 32 '(100 103 112))
      (loop for z from -12 to 12 by 4 do
        (loop for x in '(-7 -3.5 3.5 7) do
          (box x 0.3 z 1.5 0.6 1.5 '(155 150 140))
          (box x 3.3 z 0.85 6 0.85 '(190 181 163))
          (box x 6.5 z 1.4 0.5 1.4 '(155 150 140)))
        (box 0 7 z 15 0.65 0.8 '(166 159 149)))
      (loop for x from -10 to 10 by 2 do
        (box x 2 -15 0.7 4 0.8 '(178 169 153)))
      (box 0 4.5 -15 22 1 1 '(178 169 153))
      (box 0 0.4 -10 4 0.8 3 '(125 119 110))
      (box 0 1.2 -10 2.5 0.8 1.5 '(200 188 165)))
    (nreverse boxes)))

(defun light-position (time)
  "Deterministic moving directional-light camera, aimed at the origin."
  (let ((angle (+ 0.45d0 (* 0.22d0 time))))
    (list (* 24d0 (cos angle)) 19d0 (* 24d0 (sin angle)))))
