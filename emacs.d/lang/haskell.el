;; -*- lexical-binding: t -*-
(use-package haskell-mode
  :hook
  (haskell-mode . interactive-haskell-mode)
  (haskell-mode . haskell-indentation-mode))

(defun alecs/haskell-in-module-header-p (pos)
  (save-excursion
    (goto-char pos)
    (when (re-search-backward "^module\\_>" nil t)
      (let ((found nil))
        (while (and (not found)
                    (re-search-forward "\\_<where\\_>" pos t))
          (setq found (not (save-excursion (nth 4 (syntax-ppss))))))
        (not found)))))

(defun alecs/haskell-module-where ()
  (when (and (eq last-command-event ?e)
             (looking-back "^[ \t]+where" (line-beginning-position))
             (looking-at-p "[ \t]*$")
             (alecs/haskell-in-module-header-p (line-beginning-position)))
    (indent-line-to 0)
    (end-of-line)))

(defun alecs/haskell-import ()
  (when (and (eq last-command-event ?\s)
             (looking-back "^[ \t]+import " (line-beginning-position))
             (not (save-excursion (nth 8 (syntax-ppss))))
             (save-excursion
               (forward-line 0)
               (and (re-search-backward "^[^ \t\n(),-]" nil t)
                    (looking-at-p "import\\_>"))))
    (indent-line-to 0)
    (end-of-line)))

(defun alecs/haskell-import-list-column ()
  (cond
   ((looking-back "^\\(?:  \\)?(\\([-!#$%&*+./<=>?@\\^|~:]*\\)"
                  (line-beginning-position))
    (if (string-match-p "\\`\\(?:---*\\)?\\'" (match-string 1)) 2 0))
   ((and (eq last-command-event ?=)
         (looking-back "^  (.*" (line-beginning-position))
         (let ((state (save-excursion (syntax-ppss))))
           (and (zerop (car state)) (not (nth 8 state)))))
    0)))

(defun alecs/haskell-import-list ()
  (when-let* ((column (alecs/haskell-import-list-column))
              ((save-excursion
                 (and (zerop (forward-line -1))
                      (looking-at-p "import\\_>[^(\n]*$")))))
    (save-excursion (indent-line-to column))))

(defun alecs/haskell-comment-pair ()
  (when (and (eq last-command-event ?-)
             (or (and (looking-back "{-" (line-beginning-position))
                      (eq (char-after) ?}))
                 (and (looking-back "(--" (line-beginning-position))
                      (eq (char-after) ?\)))))
    (delete-char 1)))

(defun alecs/haskell-close-paren ()
  (when-let* (((eq last-command-event ?\)))
              ((looking-back "^[ \t]*)" (line-beginning-position)))
              (open (save-excursion (nth 1 (syntax-ppss (1- (point))))))
              (column (save-excursion
                        (goto-char open)
                        (and (= (current-column) (current-indentation))
                             (current-column)))))
    (save-excursion (indent-line-to column))))

(defun alecs/haskell-setup-indentation ()
  (haskell-indentation-mode t)
  (setq-local electric-indent-functions nil)
  (add-hook 'post-self-insert-hook
            #'alecs/haskell-module-where nil t)
  (add-hook 'post-self-insert-hook
            #'alecs/haskell-import nil t)
  (add-hook 'post-self-insert-hook
            #'alecs/haskell-import-list nil t)
  (add-hook 'post-self-insert-hook
            #'alecs/haskell-comment-pair nil t)
  (add-hook 'post-self-insert-hook
            #'alecs/haskell-close-paren nil t))

(defun alecs/haskell-load-on-save ()
  (when-let* (((not (eq this-command 'haskell-process-load-file)))
              (session (haskell-session-maybe))
              (process (haskell-session-process session))
              ((process-live-p (haskell-process-process process))))
    (haskell-process-load-file)))

(defun alecs/haskell-setup-load-on-save ()
  (add-hook 'after-save-hook #'alecs/haskell-load-on-save nil t))

(use-package haskell-ts-mode
  :mode "\\.hs\\'"
  :hook
  (haskell-ts-mode . interactive-haskell-mode)
  (haskell-ts-mode . alecs/haskell-setup-indentation)
  (haskell-ts-mode . alecs/haskell-setup-load-on-save))

(use-package consult-hoogle
  :general
  (alecs/leader
    :keymaps '(haskell-mode-map haskell-ts-mode-map)
    "hh" #'consult-hoogle))
