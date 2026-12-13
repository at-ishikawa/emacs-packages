;;; other-frame-repeat.el --- Repeat map for other-frame -*- lexical-binding: t; -*-

;; Copyright (C) 2026 Atsuhiro Ishikawa

;; Author: Atsuhiro Ishikawa
;; URL: https://github.com/at-ishikawa/emacs-packages
;; Version: 0.1.0
;; Package-Requires: ((emacs "29.1"))
;; Keywords: convenience

;; This file is not part of GNU Emacs.

;;; Commentary:

;; After `other-frame', keep pressing o to cycle frames (O goes back).
;; Needs `repeat-mode'.

;;; Code:

;;;###autoload
(defun other-frame-repeat-back ()
  "Select the previous frame."
  (interactive)
  (other-frame -1))

;; Emacs ships no repeat map for other-frame; this matches other-window's.
;;;###autoload
(defvar-keymap other-frame-repeat-map
  :repeat t
  "o" #'other-frame
  "O" #'other-frame-repeat-back)

(provide 'other-frame-repeat)
;;; other-frame-repeat.el ends here
