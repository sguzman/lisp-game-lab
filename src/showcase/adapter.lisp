(defpackage #:lab.showcase.adapter
  (:use #:cl)
  (:export #:load-bridge #:open-window #:close-window #:should-close
           #:begin-frame #:camera #:cube #:end-3d #:draw-text
           #:end-frame #:capture #:load-shader #:unload-shader
           #:begin-shader #:end-shader #:shader-time #:material #:sphere
           #:shadow-create #:shadow-destroy #:shadow-begin #:shadow-end
           #:shadow-load-shader #:shadow-bind #:shadow-shader-begin
           #:shadow-light #:shadow-validate #:shadow-cube))
(in-package #:lab.showcase.adapter)

(sb-alien:define-alien-routine ("showcase_abi" abi) sb-alien:int)
(sb-alien:define-alien-routine ("showcase_open" %open) sb-alien:int
  (width sb-alien:int) (height sb-alien:int) (title sb-alien:c-string)
  (fps sb-alien:int))
(sb-alien:define-alien-routine ("showcase_close" close-window) sb-alien:void)
(sb-alien:define-alien-routine ("showcase_should_close" should-close) sb-alien:int)
(sb-alien:define-alien-routine ("showcase_begin" begin-frame) sb-alien:void
  (r sb-alien:int) (g sb-alien:int) (b sb-alien:int))
(sb-alien:define-alien-routine ("showcase_camera" %camera) sb-alien:void
  (x sb-alien:float) (y sb-alien:float) (z sb-alien:float)
  (tx sb-alien:float) (ty sb-alien:float) (tz sb-alien:float)
  (fov sb-alien:float))
(sb-alien:define-alien-routine ("showcase_cube" %cube) sb-alien:void
  (x sb-alien:float) (y sb-alien:float) (z sb-alien:float)
  (w sb-alien:float) (h sb-alien:float) (d sb-alien:float)
  (r sb-alien:int) (g sb-alien:int) (b sb-alien:int))
(sb-alien:define-alien-routine ("showcase_end_3d" end-3d) sb-alien:void)
(sb-alien:define-alien-routine ("showcase_text" draw-text) sb-alien:void
  (label sb-alien:c-string) (x sb-alien:int) (y sb-alien:int)
  (size sb-alien:int) (r sb-alien:int) (g sb-alien:int) (b sb-alien:int))
(sb-alien:define-alien-routine ("showcase_end" end-frame) sb-alien:void)
(sb-alien:define-alien-routine ("showcase_capture" %capture) sb-alien:int
  (path sb-alien:c-string))

(defun load-bridge (path)
  (sb-alien:load-shared-object (truename path))
  (assert (= 4 (abi))))

(defun open-window (width height title fps)
  (unless (= 1 (%open width height title fps))
    (error "Showcase window or render target failed to initialize.")))

(defun camera (position target fov)
  (apply #'%camera (mapcar (lambda (n) (coerce n 'single-float))
                            (append position target (list fov)))))

(defun cube (position dimensions color)
  (apply #'%cube
         (append (mapcar (lambda (n) (coerce n 'single-float))
                         (append position dimensions))
                 color)))

(defun capture (path)
  (unless (= 1 (%capture (namestring path)))
    (error "Capture failed decode, size or pixel sanity checks: ~A" path)))

(sb-alien:define-alien-routine ("showcase_load_shader" %load-shader)
    sb-alien:system-area-pointer
  (vertex sb-alien:c-string) (fragment sb-alien:c-string))
(sb-alien:define-alien-routine ("showcase_unload_shader" unload-shader) sb-alien:void
  (handle sb-alien:system-area-pointer))
(sb-alien:define-alien-routine ("showcase_shader_begin" %begin-shader) sb-alien:void
  (handle sb-alien:system-area-pointer) (time sb-alien:float))
(sb-alien:define-alien-routine ("showcase_shader_end" end-shader) sb-alien:void)

(defun load-shader (vertex fragment)
  (let ((handle (%load-shader (namestring (truename vertex))
                              (namestring (truename fragment)))))
    (when (zerop (sb-sys:sap-int handle))
      (error "Showcase shader failed to load or required uniform missing."))
    handle))

(defun begin-shader (handle time)
  (%begin-shader handle (coerce time 'single-float)))

(sb-alien:define-alien-routine ("showcase_material" %material) sb-alien:void
 (handle sb-alien:system-area-pointer) (metallic sb-alien:float) (roughness sb-alien:float)
 (r sb-alien:float) (g sb-alien:float) (b sb-alien:float)
 (cx sb-alien:float) (cy sb-alien:float) (cz sb-alien:float))

(sb-alien:define-alien-routine ("showcase_shader_time" %shader-time) sb-alien:void
 (handle sb-alien:system-area-pointer) (time sb-alien:float))
(sb-alien:define-alien-routine ("showcase_sphere" %sphere) sb-alien:void
 (handle sb-alien:system-area-pointer)
 (x sb-alien:float) (y sb-alien:float) (z sb-alien:float) (radius sb-alien:float))

(defun shader-time (handle time)
  (%shader-time handle (coerce time 'single-float)))
(defun material (handle &rest values)
  (apply #'%material handle (mapcar (lambda (n) (coerce n 'single-float)) values)))
(defun sphere (handle &rest values)
  (apply #'%sphere handle (mapcar (lambda (n) (coerce n 'single-float)) values)))

;; G03 shadow render-target lifecycle. Begin/end must be paired on the window thread.
(sb-alien:define-alien-routine ("showcase_shadow_create" %shadow-create) sb-alien:int
  (size sb-alien:int))
(sb-alien:define-alien-routine ("showcase_shadow_destroy" shadow-destroy) sb-alien:void)
(sb-alien:define-alien-routine ("showcase_shadow_begin" %shadow-begin) sb-alien:int)
(sb-alien:define-alien-routine ("showcase_shadow_end" shadow-end) sb-alien:void)

(defun shadow-create (size)
  (unless (= 1 (%shadow-create size))
    (error "Shadow render target initialization failed (size ~A)." size)))

(defun shadow-begin ()
  (unless (= 1 (%shadow-begin))
    (error "Shadow render target not initialized.")))

(sb-alien:define-alien-routine ("showcase_shadow_load_shader" %shadow-load-shader)
    sb-alien:system-area-pointer
  (vertex sb-alien:c-string) (fragment sb-alien:c-string))
(sb-alien:define-alien-routine ("showcase_shadow_bind" %shadow-bind) sb-alien:int
  (handle sb-alien:system-area-pointer))

(defun shadow-load-shader (vertex fragment)
  (let ((handle (%shadow-load-shader (namestring (truename vertex))
                                      (namestring (truename fragment)))))
    (when (zerop (sb-sys:sap-int handle))
      (error "G03 shader failed to load: ~A ~A" vertex fragment))
    handle))

(defun shadow-bind (handle)
  (unless (= 1 (%shadow-bind handle))
    (error "G03 shadow sampler binding failed.")))

(sb-alien:define-alien-routine ("showcase_shadow_shader_begin" shadow-shader-begin)
    sb-alien:void (handle sb-alien:system-area-pointer))

(sb-alien:define-alien-routine ("showcase_shadow_light" %shadow-light) sb-alien:int
  (handle sb-alien:system-area-pointer)
  (x sb-alien:float) (y sb-alien:float) (z sb-alien:float)
  (bias sb-alien:float))

(defun shadow-light (handle position bias)
  (destructuring-bind (x y z) position
    (unless (= 1 (%shadow-light handle
                               (coerce x 'single-float)
                               (coerce y 'single-float)
                               (coerce z 'single-float)
                               (coerce bias 'single-float)))
      (error "G03 light-space uniforms unavailable."))))

(sb-alien:define-alien-routine ("showcase_shadow_validate" %shadow-validate)
    sb-alien:int (handle sb-alien:system-area-pointer) (receiver sb-alien:int))

(defun shadow-validate (handle receiver)
  (unless (= 1 (%shadow-validate handle (if receiver 1 0)))
    (error "G03 ~A shader lacks required active uniforms."
           (if receiver "receiver" "depth"))))

(sb-alien:define-alien-routine ("showcase_shadow_cube" %shadow-cube) sb-alien:void
  (handle sb-alien:system-area-pointer)
  (x sb-alien:float) (y sb-alien:float) (z sb-alien:float)
  (w sb-alien:float) (h sb-alien:float) (d sb-alien:float)
  (r sb-alien:int) (g sb-alien:int) (b sb-alien:int))

(defun shadow-cube (handle position dimensions color)
  (apply #'%shadow-cube handle
         (append (mapcar (lambda (n) (coerce n 'single-float))
                         (append position dimensions))
                 color)))
