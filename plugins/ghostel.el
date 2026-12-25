;;; ghostel.el --- Ghostty-powered terminal configuration -*- lexical-binding: t; -*-

(defun my-ghostel-buffer-setup ()
  "Keep terminal output free of editor decorations and completion popups."
  (display-line-numbers-mode -1)
  (setq-local global-hl-line-mode nil
              show-trailing-whitespace nil
              company-idle-delay nil)
  (hl-line-mode -1))

(my-use-package! ghostel
  :commands (ghostel ghostel-new ghostel-create ghostel-list-buffers)
  :bind ("C-c t g" . ghostel)
  :hook (ghostel-mode . my-ghostel-buffer-setup)
  :custom
  (ghostel-module-directory (expand-file-name "ghostel/" my-state-directory))
  (ghostel-module-auto-install 'download)
  (ghostel-kill-buffer-on-exit nil)
  :config
  (keymap-set ghostel-mode-map "s-c" #'ghostel-readonly-copy)
  (keymap-set ghostel-mode-map "s-v" #'ghostel-yank)
  (keymap-set ghostel-semi-char-mode-map "M-w" #'ghostel-readonly-copy)
  (keymap-set ghostel-mode-map "C-c t t" #'my-terminal-toggle)
  (keymap-set ghostel-mode-map "C-c t s" #'my-terminal-select)
  (keymap-set ghostel-mode-map "C-c t r" #'my-terminal-rename))

(my-use-package! ghostel-project
  :commands (ghostel-project ghostel-project-list-buffers))

(provide 'my-plugins-ghostel)
;;; ghostel.el ends here
