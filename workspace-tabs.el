;;; workspace-tabs.el --- Doom workspaces in the tab bar -*- lexical-binding: t; -*-

;; Copyright (C) 2026 Atsuhiro Ishikawa

;; Author: Atsuhiro Ishikawa
;; URL: https://github.com/at-ishikawa/emacs-packages
;; Version: 0.1.0
;; Package-Requires: ((emacs "29.1"))
;; Keywords: convenience

;; This file is not part of GNU Emacs.

;;; Commentary:

;; Show Doom Emacs workspaces in the tab bar and restore the saved
;; session at startup.  Outside Doom every command is a harmless no-op.
;;
;;   (workspace-tabs-mode 1)
;;   (workspace-tabs-enable-session-restore)
;;   (add-hook 'eat-mode-hook #'workspace-tabs-adopt-buffer)

;;; Code:

(defvar persp-renamed-functions)
(defvar persp-mode)
(defvar workspace-tabs-mode)
(declare-function +workspace--tabline "ext:doom-workspaces")
(declare-function +workspace-buffer-list "ext:doom-workspaces")
(declare-function doom-set-buffer-real "ext:doom-buffers")
(declare-function doom-load-session "ext:doom-sessions")
(declare-function persp-add-buffer "ext:persp-mode")
(declare-function get-current-persp "ext:persp-mode")

(defvar workspace-tabs--saved-tab-bar-format nil
  "`tab-bar-format' before `workspace-tabs-mode' changed it.")

(defvar workspace-tabs--saved-tab-bar-mode nil
  "Non-nil if `tab-bar-mode' was already on before `workspace-tabs-mode'.")

;;;###autoload
(defun workspace-tabs-format ()
  "Return the Doom workspace tabline, or nil outside Doom."
  (when (fboundp '+workspace--tabline)
    (+workspace--tabline)))

(defun workspace-tabs--force-update (&rest _)
  "Redisplay all tab bars."
  ;; A rename changes no window, so redisplay would keep the old name.
  (force-mode-line-update t))

(defun workspace-tabs--enable ()
  "Apply the tab bar settings once `persp-mode' is loaded."
  (when workspace-tabs-mode
    (setq workspace-tabs--saved-tab-bar-format tab-bar-format
          workspace-tabs--saved-tab-bar-mode tab-bar-mode)
    (setq tab-bar-format '(workspace-tabs-format))
    (add-hook 'persp-renamed-functions #'workspace-tabs--force-update)
    (tab-bar-mode 1)))

;;;###autoload
(define-minor-mode workspace-tabs-mode
  "Show Doom workspaces in the tab bar.
The tab bar then lists workspaces, not tabs."
  :global t
  :group 'convenience
  (if workspace-tabs-mode
      ;; The tabline needs persp-mode, so wait for it.
      (with-eval-after-load 'persp-mode
        (workspace-tabs--enable))
    (when workspace-tabs--saved-tab-bar-format
      (setq tab-bar-format workspace-tabs--saved-tab-bar-format
            workspace-tabs--saved-tab-bar-format nil))
    (remove-hook 'persp-renamed-functions #'workspace-tabs--force-update)
    (unless workspace-tabs--saved-tab-bar-mode
      (tab-bar-mode -1))))

;;;###autoload
(defun workspace-tabs-adopt-buffer (&rest _)
  "Make the current buffer visible in the current workspace.
Doom hides non-file buffers and keeps them out of workspaces.
Meant for hooks such as `eat-mode-hook'."
  (when (fboundp 'doom-set-buffer-real)
    (doom-set-buffer-real (current-buffer) t))
  (when (and (bound-and-true-p persp-mode)
             (fboundp 'persp-add-buffer)
             (fboundp 'get-current-persp))
    (persp-add-buffer (current-buffer) (get-current-persp) nil nil)))

;;;###autoload
(defun workspace-tabs-buffer-list ()
  "Return the buffers of this workspace, or all buffers without `persp-mode'."
  (if (and (bound-and-true-p persp-mode)
           (fboundp '+workspace-buffer-list))
      (+workspace-buffer-list)
    (buffer-list)))

(defun workspace-tabs--restore-session ()
  "Load the saved Doom session once, then unhook."
  (remove-hook 'server-after-make-frame-hook #'workspace-tabs--restore-session)
  (remove-hook 'window-setup-hook #'workspace-tabs--restore-session)
  (when (fboundp 'doom-load-session)
    (doom-load-session)))

;;;###autoload
(defun workspace-tabs-enable-session-restore ()
  "Restore the saved Doom workspaces once at startup.
Doom saves workspaces on exit but never loads them back."
  ;; A daemon has no frame to restore window layouts into until the first one opens.
  (add-hook (if (daemonp) 'server-after-make-frame-hook 'window-setup-hook)
            #'workspace-tabs--restore-session 'append))

(provide 'workspace-tabs)
;;; workspace-tabs.el ends here
