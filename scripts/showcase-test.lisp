(require :asdf)
(asdf:load-asd (truename "lisp-game-lab.asd"))
(asdf:load-system "lisp-game-lab/showcase-core")
(lab.showcase.core:run-tests)

;; Compile and load every registered scene before opening a display.
(asdf:load-system "lisp-game-lab/monoliths")
(format t "~&Showcase scene compilation passed.~%")
