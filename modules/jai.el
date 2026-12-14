;;; jai.el --- Jai editing and Jails integration -*- lexical-binding: t; -*-

(require 'cl-lib)
(require 'seq)

(defgroup my-jai nil
  "Jai editing and language server support."
  :group 'languages)

(defcustom my-jai-install-directory nil
  "Jai installation root containing bin/ and modules/.
When nil, discover the compiler on `exec-path'."
  :type '(choice (const :tag "Discover from PATH" nil) directory)
  :group 'my-jai)

(defun my-jai-compiler ()
  "Return the Jai compiler path, respecting `my-jai-install-directory'."
  (let ((names (list (pcase system-type
                       ('darwin "jai-macos")
                       ('windows-nt "jai.exe")
                       (_ "jai-linux"))
                     "jai")))
    (if my-jai-install-directory
        (seq-find #'file-executable-p
                  (mapcar (lambda (name)
                            (expand-file-name (concat "bin/" name)
                                              my-jai-install-directory))
                          names))
      (seq-some #'executable-find names))))

(defun my-jai-server-command ()
  "Build the Jails command with the detected compiler installation."
  (if-let* ((compiler (my-jai-compiler))
            (true-compiler (file-truename compiler))
            (root (file-name-directory
                   (directory-file-name (file-name-directory true-compiler)))))
      (list "jails" "-jai_path" (directory-file-name root)
            "-jai_exe_name" (file-name-nondirectory true-compiler))
    (user-error "Jai compiler not found; set my-jai-install-directory in local.el")))

(defun my-jai-project (directory)
  "Recognize a Jai project containing jails.json above DIRECTORY."
  (when-let* ((root (locate-dominating-file directory "jails.json")))
    (cons 'transient root)))

(with-eval-after-load 'project
  (add-hook 'project-find-functions #'my-jai-project 90))

;; jai-mode reuses JS indentation, but changes three JS/C++ regex globals.
;; Restore their original values after loading and apply the changes only to
;; Jai buffers, so opening a .jai file cannot change JS/C++ editing behavior.
(with-eval-after-load 'js
  (let* ((variables '(cpp-font-lock-keywords-source-directives
                      js--opt-cpp-start js--macro-decl-re))
         (values (mapcar #'symbol-value variables)))
    (with-eval-after-load 'jai-mode
      (cl-mapc #'set variables values))))

(defun my-jai-local-insert-hook ()
  "Keep jai-mode's closing-delimiter indentation hook buffer-local."
  (add-hook 'post-self-insert-hook #'jai--indent-on-parentheses nil t))

(with-eval-after-load 'jai-mode
  (advice-add 'jai--add-self-insert-hooks :override #'my-jai-local-insert-hook))

(defun my-jai-editing-setup ()
  "Use four-space indentation and local directive rules in Jai buffers."
  (setq-local js-indent-level 4
              editorconfig-indent-size-vars '(js-indent-level))
  (dolist (variable '(cpp-font-lock-keywords-source-directives
                       js--opt-cpp-start js--macro-decl-re))
    (set (make-local-variable variable) "\\_<\\_>")))

(add-hook 'jai-mode-hook #'my-jai-editing-setup)

(with-eval-after-load 'lsp-mode
  (add-to-list 'lsp-language-id-configuration '(jai-mode . "jai"))
  (lsp-register-client
   (make-lsp-client
    :new-connection (lsp-stdio-connection #'my-jai-server-command)
    :major-modes '(jai-mode)
    :server-id 'jails)))

(provide 'my-jai)
;;; jai.el ends here
