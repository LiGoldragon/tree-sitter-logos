;;; logos-ts-mode.el --- Tree-sitter mode for Logos -*- lexical-binding: t; -*-

;; Package-Requires: ((emacs "29.1"))

;;; Commentary:

;; Tree-sitter-backed major mode for authored Logos files.

;;; Code:

(require 'treesit)

(defgroup logos-ts nil
  "Tree-sitter support for Logos files."
  :group 'languages)

(defface logos-ts-declaration-face
  '((t :inherit font-lock-type-face :weight bold :foreground "#4EC9B0"))
  "Face for the head of a Logos declaration, variant, or kind."
  :group 'logos-ts)

(defcustom logos-ts-language-source
  '(logos "https://github.com/LiGoldragon/tree-sitter-logos")
  "Tree-sitter grammar source for Logos."
  :type '(repeat sexp)
  :group 'logos-ts)

(defvar logos-ts-mode--font-lock-settings
  (treesit-font-lock-rules
   :language 'logos
   :feature 'comment
   '((comment) @font-lock-comment-face)

   :language 'logos
   :feature 'literal
   '((string) @font-lock-string-face
     (meaning) @font-lock-doc-face)

   :language 'logos
   :feature 'root
   '(((source_file (symbol) @font-lock-keyword-face)
      (:match "^\\(Library\\|Signal\\|Sema\\|Type\\)$" @font-lock-keyword-face)))

   :language 'logos
   :feature 'import
   '((headed head: (symbol) @font-lock-constant-face
             separator: (separator ":")))

   :language 'logos
   :feature 'declaration
   '(((headed head: (symbol) @font-lock-function-name-face)
      (:match "^[a-z_]" @font-lock-function-name-face))
     ((symbol) @font-lock-builtin-face
      (:match "^\\(String\\|Integer\\|Decimal\\|Boolean\\|Meaning\\|Vector\\|Option\\|Result\\|Self\\)$" @font-lock-builtin-face))
     ((symbol) @font-lock-constant-face
      (:match "^[A-Z][A-Z0-9_]+$" @font-lock-constant-face))
     (headed head: (symbol) @logos-ts-declaration-face))

   :language 'logos
   :feature 'reference
   '(((symbol) @font-lock-type-face
      (:match "^[A-Z]" @font-lock-type-face)))))

(defun logos-ts-mode-install-language-source ()
  "Register `logos' in `treesit-language-source-alist'."
  (interactive)
  (add-to-list 'treesit-language-source-alist logos-ts-language-source))

;;;###autoload
(define-derived-mode logos-ts-mode prog-mode "Logos"
  "Major mode for Logos files."
  (unless (treesit-ready-p 'logos)
    (logos-ts-mode-install-language-source))
  (when (treesit-ready-p 'logos)
    (treesit-parser-create 'logos)
    (setq-local treesit-font-lock-settings logos-ts-mode--font-lock-settings)
    (setq-local treesit-font-lock-feature-list
                '((comment root)
                  (literal import declaration)
                  (reference)))
    (treesit-major-mode-setup)))

;;;###autoload
(add-to-list 'auto-mode-alist '("\\.logos\\'" . logos-ts-mode))

(provide 'logos-ts-mode)

;;; logos-ts-mode.el ends here
