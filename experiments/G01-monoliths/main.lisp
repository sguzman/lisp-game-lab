(defpackage #:lab.monoliths
  (:use #:cl)
  (:export #:run))
(in-package #:lab.monoliths)

(defparameter +cyan+ '(41 220 238))
(defparameter +pink+ '(239 42 137))
(defparameter +gold+ '(251 177 91))
(defparameter +stone+ '(65 75 108))
(defparameter +dark+ '(31 40 65))

(defun box (x y z w h d color)
  (lab.showcase.adapter:cube (list x y z) (list w h d) color))

(defun tower (x z height color)
  (box x (/ height 2) z 2.2 height 2.2 +stone+)
  (box x (+ height 0.12) z 2.5 0.24 2.5 color)
  (box x 0.18 z 2.65 0.36 2.65 +dark+)
  (dolist (dx '(-0.88 0.88))
    (box (+ x dx) (/ height 2) (+ z 1.12) 0.09 height 0.08 color)
    (box (+ x dx) (/ height 2) (- z 1.12) 0.09 height 0.08 color))
  (loop for level from 1 below height by 1.35
        do (box x level z 2.28 0.055 2.28 +dark+)))

(defun scene (frame layout shader)
  (let* ((time (lab.showcase.core:frame-time frame))
         (angle (+ 0.95d0 (* 0.27d0 time)))
         (camera (list (* 25d0 (cos angle))
                       (+ 9d0 (* 1.8d0 (sin (* 0.7d0 time))))
                       (* 25d0 (sin angle)))))
    (lab.showcase.adapter:begin-frame 12 14 27)
    (unwind-protect
         (progn
           (lab.showcase.adapter:camera camera '(0 2.4 0) 43)
           (unwind-protect
                (progn
                  (lab.showcase.adapter:begin-shader shader time)
                  (unwind-protect
                       (progn
                         (box 0 -0.38 0 48 0.5 48 '(37 45 68))
                         (box 0 -0.1 0 12 0.1 23 '(48 57 83))
                         (loop for i from -20 to 20 by 2
                               do (box i -0.105 0 0.035 0.03 44 '(71 85 121))
                                  (box 0 -0.10 i 44 0.03 0.035 '(71 85 121)))
                         (dolist (side '(-1 1))
                           (box (* side 3.3) 0.03 0 0.09 0.07 24 +cyan+)
                           (box (* side 7.5) 0.03 0 0.06 0.07 25 +pink+)
                           (loop for entry in layout
                                 for h = (second entry)
                                 for i from -3
                                 for z = (* i 3.3)
                                 do (tower (* side 5.4) z
                                           (+ 1.7 (* h 2.1))
                                           (if (= side -1) +pink+ +cyan+))))
                         (box 0 0.38 0 4.1 0.76 4.1 +dark+)
                         (box 0 0.86 0 3.8 0.12 3.8 +gold+)
                         (box 0 3.0 0 1.8 4.2 1.8 '(84 94 140))
                         (box 0 5.19 0 2.2 0.18 2.2 +gold+)
                         (box 0 2.8 0 1.84 0.16 1.84 +pink+)
                         (dolist (z '(-11 11))
                           (box -3.4 3 z 0.6 6 0.7 +stone+)
                           (box 3.4 3 z 0.6 6 0.7 +stone+)
                           (box 0 6 z 7.4 0.5 0.8 +stone+)
                           (box 0 5.7 z 6.2 0.08 0.82 +cyan+))
                         (loop for i from 0 below 8
                               for z = (- (mod (+ (* i 3) (* time 4)) 24) 12)
                               do (box -3.05 0.18 z 0.14 0.11 1.2 +gold+)
                                  (box 3.05 0.18 (- z) 0.14 0.11 1.2 +pink+)))
                    (lab.showcase.adapter:end-shader)))
             (lab.showcase.adapter:end-3d))
           (lab.showcase.adapter:draw-text "01 / NEON MONOLITHS"
                                           22 20 24 235 240 255)
           (lab.showcase.adapter:draw-text "LISP GAME LAB"
                                           22 49 12 130 153 195))
      (lab.showcase.adapter:end-frame))))

(defun run (bridge &rest options)
  (apply #'lab.showcase:run bridge
         :demo :g01 :title "G01 | Neon Monoliths"
         :output #p"build/showcase/g01/"
         :setup (lambda ()
                  (lab.showcase.adapter:load-shader
                   #p"assets/showcase/g01/lighting.vert"
                   #p"assets/showcase/g01/lighting.frag"))
         :teardown #'lab.showcase.adapter:unload-shader
         :renderer #'scene options))
