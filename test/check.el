;;; check.el --- Validate one package: compile, checkdoc, package-lint, load -*- lexical-binding: t; -*-

;; Usage: emacs --batch --load test/check.el -- NAME
;; Dependencies are installed into `.ci-elpa' (override with CHECK_ELPA_DIR).

;;; Code:

(require 'package)
(require 'cl-lib)
(require 'checkdoc)

(defconst check--packages
  ;; NAME -> (DEPS GLOBAL-MODES)
  '(("workspace-tabs"     ()               (workspace-tabs-mode))
    ("eat-tab-groups"     (eat consult)    (eat-tab-groups-mode))
    ("claude-code-extras" ()               ())
    ("mc-vscode"          (multiple-cursors) (mc-vscode-mode))
    ("other-frame-repeat" ()               ())))

(defvar check--failed nil)

(defun check--fail (fmt &rest args)
  "Report a failure with FMT and ARGS."
  (setq check--failed t)
  (message "FAIL: %s" (apply #'format fmt args)))

(let* ((name (car (last command-line-args-left)))
       (spec (cdr (assoc name check--packages)))
       (file (expand-file-name (concat name ".el")))
       (tmp (make-temp-file "check-elc" t)))
  (setq command-line-args-left nil)
  (unless spec (error "Unknown package: %s" name))
  (setq package-user-dir (expand-file-name
                          (or (getenv "CHECK_ELPA_DIR") ".ci-elpa")))
  (setq package-archives '(("gnu" . "https://elpa.gnu.org/packages/")
                           ("nongnu" . "https://elpa.nongnu.org/nongnu/")
                           ("melpa" . "https://melpa.org/packages/")))
  (package-initialize)
  (package-refresh-contents)
  (dolist (p (cons 'package-lint (car spec)))
    (unless (package-installed-p p) (package-install p)))
  (add-to-list 'load-path default-directory)

  (message "== byte-compile %s" name)
  (let ((byte-compile-error-on-warn t)
        (byte-compile-dest-file-function
         (lambda (f) (expand-file-name (concat (file-name-nondirectory f) "c") tmp))))
    (unless (byte-compile-file file)
      (check--fail "byte-compile")))

  (message "== checkdoc %s" name)
  (let ((advice (lambda (&rest args)
                  (check--fail "checkdoc: %S" args))))
    (advice-add 'display-warning :before advice)
    (checkdoc-file file)
    (advice-remove 'display-warning advice))
  (dolist (b '("*Style Warnings*"))
    (when (and (get-buffer b) (> (buffer-size (get-buffer b)) 0))
      (check--fail "checkdoc: %s" (with-current-buffer b (buffer-string)))))

  (message "== package-lint %s" name)
  (require 'package-lint)
  (with-current-buffer (find-file-noselect file)
    (dolist (r (package-lint-buffer))
      (pcase-let ((`(,line ,col ,type ,msg) r))
        (message "%s:%d:%d: %s: %s" name line col type msg)
        ;; Optional integrations (persp-mode, consult) can only be hooked
        ;; with `with-eval-after-load'; that warning is expected.
        (unless (and (eq type 'warning)
                     (string-match-p "with-eval-after-load" msg))
          (check--fail "package-lint")))))

  (message "== load %s" name)
  (condition-case err
      (progn
        (require (intern name))
        (dolist (m (cadr spec))
          (funcall m 1)
          (funcall m -1)
          (message "%s on/off ok" m))
        (when (equal name "eat-tab-groups")
          (require 'consult)
          (eat-tab-groups-mode 1)
          (unless (cl-find "Claude" consult-buffer-sources
                           :key (lambda (s) (and (listp s) (plist-get s :name)))
                           :test #'equal)
            (check--fail "consult source not added"))
          (eat-tab-groups-mode -1)
          (when (cl-find "Claude" consult-buffer-sources
                         :key (lambda (s) (and (listp s) (plist-get s :name)))
                         :test #'equal)
            (check--fail "consult source not removed"))))
    (error (check--fail "load: %S" err)))

  (delete-directory tmp t)
  (kill-emacs (if check--failed 1 0)))

;;; check.el ends here
