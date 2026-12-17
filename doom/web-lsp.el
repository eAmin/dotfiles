;;; $DOOMDIR/web-lsp.el -*- lexical-binding: t; -*-

(defun amin/doom-web-tool (name)
  "Find NAME in the closest node_modules/.bin, then on PATH."
  (let ((relative (concat "node_modules/.bin/" name)))
    (or (when-let* ((root (locate-dominating-file
                          (or buffer-file-name default-directory)
                          (lambda (dir)
                            (file-executable-p (expand-file-name relative dir))))))
          (expand-file-name relative root))
        (executable-find name t))))

(defun amin/doom-typescript-server ()
  "Return an LSP command for npm TypeScript 7+, preferring the project version."
  (let* ((package "node_modules/typescript/")
         (root (locate-dominating-file (or buffer-file-name default-directory)
                                      (concat package "package.json")))
         (tsc (if root
                  (expand-file-name (concat package "bin/tsc") root)
                (when-let* ((global-tsc (executable-find "tsc" t)))
                  (file-truename global-tsc)))))
    (when (and tsc (file-executable-p tsc))
      (condition-case nil
          (with-temp-buffer
            (insert-file-contents (expand-file-name "../package.json"
                                                    (file-name-directory tsc)))
            (let* ((data (json-parse-buffer :object-type 'alist))
                   (version (alist-get 'version data)))
              (when (and (equal (alist-get 'name data) "typescript")
                         (stringp version)
                         (>= (string-to-number version) 7))
                (list (file-local-name tsc) "--lsp" "--stdio"))))
        ((file-error json-parse-error) nil)))))

;; Oxlint supplies lint diagnostics and fixes alongside TypeScript diagnostics.
(add-to-list 'lsp-disabled-clients 'eslint)
(lsp-register-client
 (make-lsp-client
  :new-connection
  (lsp-stdio-connection
   (lambda () (list (amin/doom-web-tool "oxlint") "--lsp"))
   (lambda () (amin/doom-web-tool "oxlint")))
  :activation-fn (lsp-activate-on "javascript" "javascriptreact"
                                  "typescript" "typescriptreact")
  :add-on? t
  :server-id 'oxlint))

(after! lsp-javascript
  ;; Doom's pinned client defaults to the old @typescript/native-preview binary.
  (let ((client (gethash 'tsgo lsp-clients)))
    (setf (lsp--client-new-connection client)
          (lsp-stdio-connection #'amin/doom-typescript-server
                                #'amin/doom-typescript-server)
          (lsp--client-priority client) 1
          (lsp--client-download-server-fn client) nil)))

(defun amin/doom-tailwind-project-p ()
  "Return the directory containing the project's installed Tailwind CSS."
  (locate-dominating-file (or buffer-file-name default-directory)
                          "node_modules/tailwindcss/package.json"))

(after! lsp-tailwindcss
  (let ((client (gethash 'tailwindcss lsp-clients)))
    (setf (lsp--client-new-connection client)
          (lsp-stdio-connection
           (lambda () (list (amin/doom-web-tool "tailwindcss-language-server") "--stdio"))
           (lambda () (amin/doom-web-tool "tailwindcss-language-server")))
          (lsp--client-download-server-fn client) nil
          ;; Let the server discover v3 configs and v4 CSS entrypoints.
          (lsp--client-activation-fn client)
          (lambda (&rest _)
            (and (derived-mode-p 'js-mode 'js-ts-mode 'tsx-ts-mode
                                 'typescript-mode 'typescript-ts-mode
                                 'css-mode 'css-ts-mode 'html-mode
                                 'html-ts-mode 'mhtml-ts-mode 'web-mode)
                 (amin/doom-tailwind-project-p))))))

(after! lsp-css
  ;; Tailwind's CSS server understands @apply, @theme and other directives.
  (setf (lsp--client-new-connection (gethash 'css-ls lsp-clients))
        (lsp-stdio-connection
         (lambda ()
           (or (when-let* (((amin/doom-tailwind-project-p))
                           (server (amin/doom-web-tool "css-language-server")))
                 (list server "--stdio"))
               (lsp-css--server-command))))))
