;; -*- lexical-binding: t -*-
(set-language-environment "UTF-8") ; Force UTF-8

(setq pop-up-frames nil)
(setq ns-pop-up-frames nil)

;; Line numbers, only where text is edited
(dolist (hook '(prog-mode-hook text-mode-hook conf-mode-hook
                bibtex-mode-hook))
  (add-hook hook #'display-line-numbers-mode))
(setq-default display-line-numbers-width 3)
(set-fringe-mode '(0 . nil))

;; Tabs -> spaces
(setq-default tab-width 2)
(setq-default indent-tabs-mode nil)
(setq-default indent-line-function 'insert-tab)

(electric-pair-mode t) ; Auto parens

;; Auto-revert
(global-auto-revert-mode t)

;; Scrolling
(pixel-scroll-precision-mode)
(setq scroll-step 1)
(setq scroll-conservatively 10000)
(setq auto-window-vscroll nil)

;; Stay responsive in files with very long lines
(global-so-long-mode t)

;; I press this too often
(global-unset-key (kbd "C-x C-c"))
(global-unset-key (kbd "C-h C-w"))
(global-unset-key (kbd "C-h C-a"))

(defalias 'λ 'lambda)

(require 'package)
(setq package-check-signature nil)
(add-to-list 'package-archives
             '("melpa" . "https://melpa.org/packages/") t)

(require 'use-package)
(require 'use-package-ensure)
(setq use-package-always-ensure t)
(setq use-package-always-defer t)

(package-initialize)

(use-package exec-path-from-shell
  :custom
  (exec-path-from-shell-arguments '("-l"))
  :init
  (exec-path-from-shell-initialize))

;; Collect garbage when idle
(use-package gcmh
  :custom
  (gcmh-idle-delay 'auto)
  (gcmh-high-cons-threshold (* 256 1024 1024))
  :init
  (gcmh-mode t))

(defun alecs/load-config-file (file)
  "Load a configuration `FILE` from the user's Emacs directory."
  (load (expand-file-name file user-emacs-directory)))

(dolist (file '("evil" "windows" "looks" "completion" "git" "lsp"
                "org" "misc" "terminal"))
  (alecs/load-config-file file))
