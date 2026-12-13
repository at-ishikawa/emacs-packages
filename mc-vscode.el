;;; mc-vscode.el --- VS Code-style multiple-cursors keys -*- lexical-binding: t; -*-

;; Copyright (C) 2026 Atsuhiro Ishikawa

;; Author: Atsuhiro Ishikawa
;; URL: https://github.com/at-ishikawa/emacs-packages
;; Version: 0.1.0
;; Package-Requires: ((emacs "29.1") (multiple-cursors "1.4"))
;; Keywords: convenience

;; This file is not part of GNU Emacs.

;;; Commentary:

;; Key bindings for `multiple-cursors' that follow VS Code on Linux.
;; C-> stands in for VS Code's C-d, which Emacs keeps as `delete-char'.
;;
;;   (mc-vscode-mode 1)

;;; Code:

(require 'multiple-cursors)

(defvar mc--default-cmds-to-run-once)

;; `mc--select-thing-at-point' is an internal multiple-cursors function and
;; may change without notice.
(declare-function mc--select-thing-at-point "ext:multiple-cursors-core")

;;;###autoload
(defun mc-vscode-select-word-or-mark-next ()
  "Select the word at point, or add the next match if a region is active.
Like the select-next-occurrence command in VS Code."
  (interactive)
  (if (region-active-p)
      (mc/mark-next-like-this 1)
    (mc--select-thing-at-point 'word)))

;;;###autoload
(defun mc-vscode-mark-all ()
  "Like VS Code's C-S-l: cursors on every match of the selection or word."
  (interactive)
  (unless (region-active-p)
    (mc--select-thing-at-point 'word))
  (mc/mark-all-like-this))

;; Run these once; run for every cursor, each cursor adds its own cursor.
(dolist (cmd '(mc-vscode-select-word-or-mark-next mc-vscode-mark-all
               mc/mark-next-lines mc/mark-previous-lines))
  (add-to-list 'mc--default-cmds-to-run-once cmd))
(define-key mc/keymap (kbd "<escape>") #'mc/keyboard-quit)

(defvar mc-vscode-mode-map
  (let ((map (make-sparse-keymap)))
    (define-key map (kbd "C->") #'mc-vscode-select-word-or-mark-next)
    (define-key map (kbd "C-S-l") #'mc-vscode-mark-all)
    (define-key map (kbd "M-S-<up>") #'mc/mark-previous-lines)
    (define-key map (kbd "M-S-<down>") #'mc/mark-next-lines)
    (define-key map (kbd "C-S-<up>") #'mc/mark-previous-lines)
    (define-key map (kbd "C-S-<down>") #'mc/mark-next-lines)
    (define-key map (kbd "M-I") #'mc/edit-ends-of-lines)
    (define-key map (kbd "M-<mouse-1>") #'mc/add-cursor-on-click)
    ;; Otherwise the press starts the secondary selection and swallows M-<mouse-1>.
    (define-key map (kbd "M-<down-mouse-1>") #'ignore)
    map)
  "Keymap for `mc-vscode-mode'.")

;;;###autoload
(define-minor-mode mc-vscode-mode
  "Global minor mode with VS Code-style multiple-cursors keys."
  :global t
  :group 'convenience
  :keymap mc-vscode-mode-map)

(provide 'mc-vscode)
;;; mc-vscode.el ends here
