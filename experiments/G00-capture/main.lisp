(defpackage #:lab.showcase
  (:use #:cl)
  (:export #:run))
(in-package #:lab.showcase)

(defun render-fixture (frame layout)
  (lab.showcase.adapter:begin-frame 14 16 29)
  (unwind-protect
       (progn
         (lab.showcase.adapter:camera
          (lab.showcase.core:camera-position frame) '(0 1 0) 45)
         (unwind-protect
              (progn
                (lab.showcase.adapter:cube '(0 -0.2 0) '(15 0.4 11)
                                           '(34 40 62))
                (loop for (x height) in layout
                      for i from 0
                      do (lab.showcase.adapter:cube
                          (list x (/ height 2) 0) (list 1.2 height 1.2)
                          (if (evenp i) '(240 58 141) '(32 206 222))))
                (lab.showcase.adapter:cube
                 (list (* 4 (sin (lab.showcase.core:frame-time frame))) 0.4 3)
                 '(0.8 0.8 0.8) '(251 204 94)))
           (lab.showcase.adapter:end-3d))
         (lab.showcase.adapter:draw-text "G00 / CAPTURE CALIBRATION"
                                         22 20 20 235 240 255))
    (lab.showcase.adapter:end-frame)))

(defun file-bytes (path)
  (with-open-file (stream path :element-type '(unsigned-byte 8))
    (let ((bytes (make-array (file-length stream)
                             :element-type '(unsigned-byte 8))))
      (assert (= (length bytes) (read-sequence bytes stream)))
      bytes)))

(defun run (bridge &key (frames 600) (width 960) (height 540)
                       (seed 42) (fps 60) (output #p"build/showcase/g00/")
                       (demo :g00) (title "G00 | Capture calibration")
                       (setup (lambda () nil)) (teardown (lambda (state) (declare (ignore state))))
                       (scene-data nil)
                       (renderer (lambda (frame layout state)
                                   (declare (ignore state))
                                   (render-fixture frame layout))))
  (check-type frames (integer 1 36000))
  (check-type width (integer 1 4096))
  (check-type height (integer 1 4096))
  (check-type seed (unsigned-byte 32))
  (check-type fps (integer 0 240))
  (let* ((output (uiop:ensure-directory-pathname (merge-pathnames output)))
         (indices (lab.showcase.core:capture-frames frames))
         (paths (mapcar (lambda (i)
                          (merge-pathnames (format nil "frame-~6,'0D.png" i)
                                           output))
                        indices))
         (manifest (merge-pathnames "manifest.sexp" output))
         (layout (or scene-data (lab.showcase.core:fixture-layout seed)))
         (completed 0)
         (start (get-internal-real-time)))
    (ensure-directories-exist manifest)
    (dolist (path (cons manifest paths))
      (when (probe-file path) (delete-file path)))
    (lab.raylib:with-graphics-float-environment
      (lab.showcase.adapter:load-bridge bridge)
      (lab.showcase.adapter:open-window width height title fps)
      (unwind-protect
           (let ((state (funcall setup)))
             (unwind-protect
                  (loop for frame below frames
                        until (not (zerop (lab.showcase.adapter:should-close)))
                        do (funcall renderer frame layout state)
                           (let ((index (position frame indices)))
                             (when index
                               (lab.showcase.adapter:capture (nth index paths))))
                           (incf completed))
               (funcall teardown state)))
        (lab.showcase.adapter:close-window)))
    (unless (= completed frames)
      (error "Capture interrupted: ~D of ~D frames." completed frames))
    (when (> (length paths) 1)
      (assert (not (equalp (file-bytes (first paths))
                           (file-bytes (car (last paths)))))))
    (let ((elapsed (/ (- (get-internal-real-time) start)
                      (float internal-time-units-per-second 1d0))))
      (with-open-file (stream manifest :direction :output :if-exists :error)
        (write (list :demo demo :backend :raylib :renderer-log "render.log"
                     :width width :height height :seed seed
                     :simulation-hz 60 :frame-cap fps :frames completed
                     :captures indices :elapsed-seconds elapsed
                     :pixel-check :decoded-nonuniform
                     :status :complete)
               :stream stream :pretty t)
        (terpri stream))
      (format t "~&~A: ~D frames, ~D validated PNGs, ~,3F seconds.~%"
              demo completed (length paths) elapsed))))
