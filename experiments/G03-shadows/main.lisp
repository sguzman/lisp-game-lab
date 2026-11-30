(defpackage #:lab.shadows
  (:use #:cl)
  (:export #:run))
(in-package #:lab.shadows)

(defun draw-architecture (boxes shader)
  (dolist (entry boxes)
    (destructuring-bind (position dimensions color) entry
      (lab.showcase.adapter:shadow-cube shader position dimensions color))))

(defun render-scene (frame boxes state)
  (let* ((time (lab.showcase.core:frame-time frame))
         (sun (lab.shadows.scene:light-position time))
         (camera (list (* 27d0 (cos (+ 0.7d0 (* time 0.06d0))))
                       13d0
                       (* 27d0 (sin (+ 0.7d0 (* time 0.06d0)))))))
    ;; First pass: render the same architecture from the moving light.
    (lab.showcase.adapter:shadow-begin)
    (unwind-protect
         (progn
           (lab.showcase.adapter:camera sun '(0 1 0) 75)
           (unwind-protect
                (progn
                  (lab.showcase.adapter:shadow-shader-begin (first state))
                  (unwind-protect (draw-architecture boxes (first state))
                    (lab.showcase.adapter:end-shader)))
             (lab.showcase.adapter:end-3d)))
      (lab.showcase.adapter:shadow-end))
    ;; Second pass: camera-facing geometry samples the color-encoded depth map.
    (lab.showcase.adapter:begin-frame 11 14 25)
    (unwind-protect
         (progn
           (lab.showcase.adapter:camera camera '(0 3 0) 55)
           (unwind-protect
                (progn
                  (lab.showcase.adapter:shadow-light (second state) sun 0.002)
                  (lab.showcase.adapter:shadow-bind (second state))
                  (lab.showcase.adapter:shadow-shader-begin (second state))
                  (unwind-protect (draw-architecture boxes (second state))
                    (lab.showcase.adapter:end-shader)))
             (lab.showcase.adapter:end-3d))
           (lab.showcase.adapter:draw-text "03 / LIGHT AND SHADOW CATHEDRAL"
                                           22 20 22 235 240 255))
      (lab.showcase.adapter:end-frame))))

(defun run (bridge &rest options)
  (apply #'lab.showcase:run bridge :demo :g03
         :title "G03 | Light and Shadow Cathedral"
         :output #p"build/showcase/g03/"
         :scene-data (lab.shadows.scene:geometry)
         :setup (lambda ()
                  (lab.showcase.adapter:shadow-create 1024)
                  (let ((depth nil))
                    (handler-case
                        (progn
                          (setf depth
                                (lab.showcase.adapter:shadow-load-shader
                                 #p"assets/showcase/g03/depth.vert"
                                 #p"assets/showcase/g03/depth.frag"))
                          (lab.showcase.adapter:shadow-validate depth nil)
                          (let ((receiver (lab.showcase.adapter:shadow-load-shader
                                           #p"assets/showcase/g03/shadow.vert"
                                           #p"assets/showcase/g03/shadow.frag")))
                            (handler-case
                                (progn
                                  (lab.showcase.adapter:shadow-validate receiver t)
                                  (list depth receiver))
                              (error (condition)
                                (lab.showcase.adapter:unload-shader receiver)
                                (error condition)))))
                      (error (condition)
                        (when depth (lab.showcase.adapter:unload-shader depth))
                        (lab.showcase.adapter:shadow-destroy)
                        (error condition)))))
         :teardown (lambda (state)
                     (dolist (shader state)
                       (lab.showcase.adapter:unload-shader shader))
                     (lab.showcase.adapter:shadow-destroy))
         :renderer #'render-scene
         options))
