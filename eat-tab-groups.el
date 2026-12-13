;;; eat-tab-groups.el --- Group eat buffers into Claude sessions and shells -*- lexical-binding: t; -*-

;; Copyright (C) 2026 Atsuhiro Ishikawa

;; Author: Atsuhiro Ishikawa
;; URL: https://github.com/at-ishikawa/emacs-packages
;; Version: 0.1.0
;; Package-Requires: ((emacs "29.1") (eat "0.9"))
;; Keywords: convenience

;; This file is not part of GNU Emacs.

;;; Commentary:

;; Claude sessions and plain shells are both eat buffers.  This package
;; groups them separately in a per-window tab-line and in `consult-buffer'
;; narrowing (c for Claude, t for shells).
;;
;;   (eat-tab-groups-mode 1)
;;   (add-hook 'claude-code-start-hook #'eat-tab-groups-mark-claude-session)

;;; Code:

(require 'seq)
(require 'subr-x)
(require 'tab-line)

(defvar consult-buffer-sources)
(defvar eat-tab-groups-mode)
(declare-function consult--buffer-state "ext:consult")

(defgroup eat-tab-groups nil
  "Group eat buffers into Claude sessions and shells."
  :group 'convenience)

(defcustom eat-tab-groups-buffer-list-function #'buffer-list
  "Function returning the buffers to group."
  :type 'function)

(defvar-local eat-tab-groups-claude-session nil
  "Non-nil in a Claude session buffer.
Keeps the group after the process exits.")

;;;###autoload
(defun eat-tab-groups-mark-claude-session (&rest _)
  "Mark the current buffer as a Claude session."
  (setq eat-tab-groups-claude-session t))

(defun eat-tab-groups-claude-buffer-p (buf)
  "Non-nil if BUF is an eat terminal running claude (survives renaming)."
  (or (buffer-local-value 'eat-tab-groups-claude-session buf)
      (when-let* ((proc (get-buffer-process buf)))
        (equal (car (last (process-command proc))) "claude"))))

(defun eat-tab-groups--group (claude)
  "Eat buffers that are (CLAUDE non-nil) or are not Claude sessions, by name."
  (sort (seq-filter (lambda (b)
                      (and (eq (buffer-local-value 'major-mode b) 'eat-mode)
                           (eq (and (eat-tab-groups-claude-buffer-p b) t)
                               claude)))
                    (funcall eat-tab-groups-buffer-list-function))
        (lambda (a b) (string< (buffer-name a) (buffer-name b)))))

(defun eat-tab-groups-claude-buffers ()
  "Return the Claude session buffers."
  (eat-tab-groups--group t))

(defun eat-tab-groups-shell-buffers ()
  "Return the plain shell buffers."
  (eat-tab-groups--group nil))

(defun eat-tab-groups-tabs ()
  "Return the buffers in the same group as the current buffer."
  (if (eat-tab-groups-claude-buffer-p (current-buffer))
      (eat-tab-groups-claude-buffers)
    (eat-tab-groups-shell-buffers)))

(defun eat-tab-groups--setup-tab-line ()
  "Show grouped tabs in the current eat buffer."
  ;; Grouping is decided at redisplay: the process may not exist yet when this runs.
  (setq-local tab-line-tabs-function #'eat-tab-groups-tabs)
  (tab-line-mode 1))

(defun eat-tab-groups--consult-sources ()
  "Return hidden `consult-buffer' sources for each group."
  (mapcar (lambda (src)
            (let ((f (nth 2 src)))
              (list :name (nth 0 src) :narrow (nth 1 src) :hidden t
                    :category 'buffer :state #'consult--buffer-state
                    :items (lambda () (mapcar #'buffer-name (funcall f))))))
          `(("Claude" ?c ,#'eat-tab-groups-claude-buffers)
            ("Shell"  ?t ,#'eat-tab-groups-shell-buffers))))

(defun eat-tab-groups--add-consult-sources ()
  "Add the group sources to `consult-buffer-sources'."
  (when eat-tab-groups-mode
    (dolist (src (eat-tab-groups--consult-sources))
      (unless (seq-find (lambda (s) (and (listp s)
                                         (equal (plist-get s :name)
                                                (plist-get src :name))))
                        consult-buffer-sources)
        (add-to-list 'consult-buffer-sources src 'append)))))

;;;###autoload
(define-minor-mode eat-tab-groups-mode
  "Group eat buffers into Claude sessions and shells."
  :global t
  :group 'convenience
  (if eat-tab-groups-mode
      (progn
        (add-hook 'eat-mode-hook #'eat-tab-groups--setup-tab-line)
        (with-eval-after-load 'consult
          (eat-tab-groups--add-consult-sources)))
    (remove-hook 'eat-mode-hook #'eat-tab-groups--setup-tab-line)
    (when (boundp 'consult-buffer-sources)
      (setq consult-buffer-sources
            (seq-remove (lambda (s)
                          (and (listp s)
                               (member (plist-get s :name) '("Claude" "Shell"))
                               (plist-get s :hidden)))
                        consult-buffer-sources)))))

(provide 'eat-tab-groups)
;;; eat-tab-groups.el ends here
