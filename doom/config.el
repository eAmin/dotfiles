;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

(setq doom-theme 'doom-tokyo-night
      display-line-numbers-type t
      org-directory "~/org/")

(after! lsp-mode
  (load! "web-lsp"))

;; Pass the actual filename so Oxfmt finds nested configs and the correct parser.
(set-formatter! 'oxfmt
  '("apheleia-npx" "oxfmt" "--stdin-filepath" filepath)
  :modes '(js-mode js-ts-mode js2-mode rjsx-mode typescript-mode
           typescript-ts-mode tsx-ts-mode css-mode css-ts-mode scss-mode less-css-mode
           js-json-mode json-mode jsonc-mode json-ts-mode yaml-mode yaml-ts-mode))

(after! apheleia
  ;; Doom uses web-mode for both HTML and templates with other file types.
  (add-to-list 'apheleia-mode-alist '("\\.html?\\'" . oxfmt)))

(map! :leader
      :desc "Find references" "c R" #'lsp-find-references)
