;;; claude-code-extras.el --- Small additions for claude-code.el -*- lexical-binding: t; -*-

;; Copyright (C) 2026 Atsuhiro Ishikawa

;; Author: Atsuhiro Ishikawa
;; URL: https://github.com/at-ishikawa/emacs-packages
;; Version: 0.1.0
;; Package-Requires: ((emacs "29.1"))
;; Keywords: convenience

;; This file is not part of GNU Emacs.

;;; Commentary:

;; Helpers for `claude-code' hooks.
;;
;;   (add-hook 'claude-code-process-environment-functions
;;             #'claude-code-extras-keep-transcripts-env)

;;; Code:

;;;###autoload
(defun claude-code-extras-keep-transcripts-env (_buffer-name _dir)
  "Return environment entries that keep Claude transcript saving on.
For `claude-code-process-environment-functions'."
  ;; Frames opened by an emacsclient spawned from a Claude session carry its
  ;; CLAUDE_CODE_CHILD_SESSION marker, which turns off transcript saving.
  ;; A bare "VAR" entry unsets it; FORCE_SESSION_PERSISTENCE covers any other source.
  '("CLAUDE_CODE_CHILD_SESSION"
    "CLAUDE_CODE_FORCE_SESSION_PERSISTENCE=1"))

(provide 'claude-code-extras)
;;; claude-code-extras.el ends here
