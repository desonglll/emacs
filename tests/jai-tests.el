;;; jai-tests.el --- Focused Jai integration checks -*- lexical-binding: t; -*-

(require 'ert)
(require 'cl-lib)
(require 'js)

(defconst my-jai-test-js-defaults
  (mapcar (lambda (variable) (cons variable (default-value variable)))
          '(cpp-font-lock-keywords-source-directives
            js--opt-cpp-start js--macro-decl-re)))

(ert-deftest my-jai-editing-is-local-and-supports-jai-syntax ()
  (require 'jai-mode)
  (with-temp-buffer
    (jai-mode)
    (should (derived-mode-p 'prog-mode))
    (should (= js-indent-level 4))
    (should (local-variable-p 'post-self-insert-hook))
    (should (memq #'jai--indent-on-parentheses post-self-insert-hook))
    (insert "#import \"Basic\";\nmain :: () {\nvalue: int = 42; // comment\n}\n")
    (indent-region (point-min) (point-max))
    (should (string-search "\n    value: int = 42;" (buffer-string)))
    (font-lock-ensure)
    (goto-char (point-min))
    (search-forward "#import")
    (should (eq (get-text-property (1- (point)) 'face) 'font-lock-preprocessor-face))
    (search-forward "int")
    (should (eq (get-text-property (1- (point)) 'face) 'font-lock-type-face))
    (search-forward "comment")
    (should (nth 4 (syntax-ppss)))
    (erase-buffer)
    (insert "/* outer /* inner */ still a comment */\n")
    (goto-char (point-min))
    (search-forward "still")
    (should (nth 4 (syntax-ppss))))
  (dolist (entry my-jai-test-js-defaults)
    (should (equal (default-value (car entry)) (cdr entry))))
  (with-temp-buffer
    (js-mode)
    (should-not (memq #'jai--indent-on-parentheses post-self-insert-hook))
    (should-not (local-variable-p 'js--opt-cpp-start))))

(ert-deftest my-jai-file-routing-and-save-without-a-formatter ()
  (let* ((directory (make-temp-file "emacs-jai-" t))
         (file (expand-file-name "main.jai" directory))
         (source "main :: () {\n    value := 42;\n}\n")
         buffer)
    (unwind-protect
        (cl-letf (((symbol-function 'lsp-deferred) #'ignore))
          (with-temp-file (expand-file-name ".editorconfig" directory)
            (insert "root = true\n[*.jai]\nindent_style = space\nindent_size = 3\n"))
          (with-temp-file file (insert source))
          (setq buffer (find-file-noselect file))
          (with-current-buffer buffer
            (should (eq major-mode 'jai-mode))
            (should (= js-indent-level 3))
            (should display-line-numbers-mode)
            (should (equal (alist-get 'jai-mode my-lsp-language-clients) 'my-jai))
            (when (executable-find "jails")
              (should (equal lsp-enabled-clients '(jails)))
              (should (equal (lsp-buffer-language) "jai"))
              (should (gethash 'jails lsp-clients)))
            (set-buffer-modified-p t)
            (save-buffer)
            (should (equal (buffer-string) source))
            (should-not (bound-and-true-p format-all-mode))))
      (when (buffer-live-p buffer) (kill-buffer buffer))
      (delete-directory directory t))))

(ert-deftest my-jai-server-command-discovers-platform-compilers ()
  (let ((my-jai-install-directory nil))
    (dolist (entry '((darwin . "jai-macos") (gnu/linux . "jai-linux")
                     (windows-nt . "jai.exe")))
      (let* ((system-type (car entry))
             (compiler (concat "/opt/jai/bin/" (cdr entry))))
        (cl-letf (((symbol-function 'executable-find)
                   (lambda (name) (when (equal name (cdr entry)) compiler)))
                  ((symbol-function 'file-truename) #'identity))
          (should (equal (my-jai-server-command)
                         (list "jails" "-jai_path" "/opt/jai"
                               "-jai_exe_name" (cdr entry)))))))
    (cl-letf (((symbol-function 'executable-find) #'ignore))
      (should-error (my-jai-server-command) :type 'user-error)))
  (let* ((directory (make-temp-file "emacs-jai-compiler-" t))
         (my-jai-install-directory directory)
         (system-type 'darwin)
         (compiler (expand-file-name "bin/jai-macos" directory)))
    (unwind-protect
        (progn
          (make-directory (file-name-directory compiler))
          (with-temp-file compiler)
          (set-file-modes compiler #o755)
          (should (equal (my-jai-compiler) compiler)))
      (delete-directory directory t))))

(ert-deftest my-jai-marker-identifies-a-project-without-git ()
  (let* ((directory (file-name-as-directory
                     (file-truename (make-temp-file "emacs-jai-project-" t))))
         (nested (expand-file-name "src/nested/" directory)))
    (unwind-protect
        (progn
          (make-directory nested t)
          (with-temp-file (expand-file-name "jails.json" directory) (insert "{}"))
          (should (equal (project-root (project-current nil nested)) directory)))
      (delete-directory directory t))))

(defun my-jai-test-await (predicate)
  "Process server output for up to 30 seconds until PREDICATE succeeds."
  (let ((deadline (+ (float-time) 30)))
    (while (and (not (funcall predicate)) (< (float-time) deadline))
      (accept-process-output nil 0.1))
    (funcall predicate)))

(ert-deftest my-jai-live-server-completion-definition-and-diagnostics ()
  :tags '(:live)
  (skip-unless (and (executable-find "jails") (my-jai-compiler)))
  (require 'lsp-mode)
  (let* ((directory (file-name-as-directory
                     (file-truename (make-temp-file "emacs-jai-live-" t))))
         (default-directory directory)
         (file (expand-file-name "main.jai" directory))
         (lsp--session nil)
         (lsp-session-file (expand-file-name "lsp-session" directory))
         (lsp-auto-guess-root t)
         (lsp-enable-file-watchers nil)
         (lsp-restart 'ignore)
         (lsp-response-timeout 30)
         buffer)
    (unwind-protect
        (progn
          (with-temp-file "jails.json"
            (insert "{\"roots\":[\"main.jai\"],\"build_root\":\"main.jai\"}"))
          (with-temp-file file
            (insert "greeting :: () -> int { return 42; }\nmain :: () {\n    value := greeting();\n    broken: int = \"wrong\";\n}\n"))
          (cl-letf (((symbol-function 'lsp-deferred) #'ignore))
            (setq buffer (find-file-noselect file)))
          (save-window-excursion
            (switch-to-buffer buffer)
            (lsp)
            (should (my-jai-test-await
                     (lambda () (seq-some
                                 (lambda (workspace)
                                   (eq (lsp--workspace-status workspace) 'initialized))
                                 (lsp-workspaces)))))
            (should flycheck-mode)
            (should (eq flycheck-checker 'lsp))
            (goto-char (point-min))
            (search-forward "value := greet")
            (let* ((response (lsp-request "textDocument/completion"
                                          (lsp--text-document-position-params)))
                   (items (if (lsp-completion-list? response)
                              (lsp:completion-list-items response) response)))
              (should (seq-some
                       (lambda (item)
                         (string-prefix-p "greeting" (lsp:completion-item-label item)))
                       items)))
            (search-forward "ing")
            (let* ((response (lsp-request "textDocument/definition"
                                          (lsp--text-document-position-params)))
                   (location (if (lsp-location? response) response (elt response 0))))
              (should (equal (lsp:location-uri location) (lsp--path-to-uri file)))
              (should (= (lsp:position-line (lsp:range-start (lsp:location-range location))) 0)))
            (should (my-jai-test-await (lambda () (gethash file (lsp-diagnostics)))))
            (flycheck-buffer)
            (should (my-jai-test-await (lambda () flycheck-current-errors)))))
      (when (buffer-live-p buffer)
        (with-current-buffer buffer
          (dolist (workspace (lsp-workspaces)) (lsp-workspace-shutdown workspace))
          (set-buffer-modified-p nil))
        (kill-buffer buffer))
      (delete-directory directory t))))

;;; jai-tests.el ends here
