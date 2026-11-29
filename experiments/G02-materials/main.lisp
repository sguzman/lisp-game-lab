(defpackage #:lab.materials (:use #:cl) (:export #:run))
(in-package #:lab.materials)

(defparameter +materials+
 '((:name "POLISHED GOLD" :metallic 1.0 :roughness 0.09 :color (0.92 0.55 0.16))
   (:name "BRUSHED SILVER" :metallic 0.95 :roughness 0.34 :color (0.67 0.76 0.88))
   (:name "LAPIS CERAMIC" :metallic 0.08 :roughness 0.16 :color (0.12 0.28 0.92))
   (:name "MATTE PORCELAIN" :metallic 0.02 :roughness 0.88 :color (0.88 0.84 0.72))
   (:name "OXIDIZED COPPER" :metallic 0.82 :roughness 0.46 :color (0.10 0.66 0.53))
   (:name "BLACK TITANIUM" :metallic 0.9 :roughness 0.21 :color (0.12 0.15 0.22))))

(defun box (x y z w h d color)
 (lab.showcase.adapter:cube (list x y z) (list w h d) color))

(defun render-scene (frame materials shader)
 (let* ((time (lab.showcase.core:frame-time frame))
        (angle (+ 0.5d0 (* 0.16d0 time)))
        (camera (list (* 16d0 (cos angle)) 9d0 (* 16d0 (sin angle)))))
  (lab.showcase.adapter:begin-frame 9 12 23)
  (unwind-protect
   (progn
    (lab.showcase.adapter:camera camera '(0 1.3 0) 42)
    (unwind-protect
     (progn
      (box 0 -0.28 0 24 0.5 12 '(31 38 58))
      (loop for x from -10 to 10 by 2 do (box x -0.015 0 0.018 0.02 11 '(48 61 86)))
      (loop for z from -5 to 5 by 2 do (box 0 -0.014 z 21 0.02 0.018 '(48 61 86)))
      (loop for material in materials for index from 0
            for x = (* (- index 2.5) 3.25)
            do (declare (ignore material))
               (box x 0.05 0 2.35 0.62 2.35 '(43 53 78))
               (box x 0.38 0 2.15 0.12 2.15 '(87 101 139)))
      (lab.showcase.adapter:begin-shader shader time)
      (unwind-protect
       (loop for material in materials for index from 0
             for x = (* (- index 2.5) 3.25)
             for color = (getf material :color)
             for bob = (* 0.12d0 (sin (+ (* time 1.3d0) index)))
             do (lab.showcase.adapter:material shader
                 (getf material :metallic) (getf material :roughness)
                 (first color) (second color) (third color)
                 (first camera) (second camera) (third camera))
                (lab.showcase.adapter:sphere x (+ 1.55 bob) 0 1.02 40 64))
       (lab.showcase.adapter:end-shader)))
     (lab.showcase.adapter:end-3d))
    (lab.showcase.adapter:draw-text "02 / MATERIAL ATELIER" 22 20 24 235 240 255)
    (lab.showcase.adapter:draw-text "METALLIC   ROUGHNESS   SPECULAR RESPONSE" 22 49 13 130 153 195)
    (loop for material in materials for index from 0
          do (lab.showcase.adapter:draw-text (getf material :name)
               (+ 150 (* index 133)) 502 10 190 205 231)))
   (lab.showcase.adapter:end-frame))))

(defun run (bridge &rest options)
 (apply #'lab.showcase:run bridge :demo :g02 :title "G02 | Material Atelier"
        :output #p"build/showcase/g02/" :scene-data +materials+
        :setup (lambda () (lab.showcase.adapter:load-shader
                            #p"assets/showcase/g02/material.vert"
                            #p"assets/showcase/g02/material.frag"))
        :teardown #'lab.showcase.adapter:unload-shader
        :renderer #'render-scene options))
