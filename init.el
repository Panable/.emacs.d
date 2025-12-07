;;; init.el --- Personal Emacs Configuration -*- lexical-binding: t; -*-

;;; Commentary:
;; A clean, organized Emacs configuration.

;;; Code:

;; ============================================================================
;; STARTUP & PERFORMANCE
;; ============================================================================

;; Increase garbage collection threshold during startup
(setq gc-cons-threshold (* 50 1000 1000))

;; Reset after startup
(add-hook 'emacs-startup-hook
          (lambda ()
            (setq gc-cons-threshold (* 2 1000 1000))
            (message "Emacs loaded in %s with %d garbage collections."
                     (format "%.2f seconds"
                             (float-time
                              (time-subtract after-init-time before-init-time)))
                     gcs-done)))

;; ============================================================================
;; KEEP .emacs.d CLEAN
;; ============================================================================

;; Put auto-generated files in a separate directory
(setq user-emacs-directory "~/.emacs.d/")

;; Keep customization in a separate file
(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(when (file-exists-p custom-file)
  (load custom-file))

;; Store backup files in one place
(setq backup-directory-alist `(("." . ,(expand-file-name "backups" user-emacs-directory))))
(setq backup-by-copying t)
(setq delete-old-versions t
      kept-new-versions 6
      kept-old-versions 2
      version-control t)

;; Store auto-save files in temp directory
(setq auto-save-file-name-transforms
      `((".*" ,temporary-file-directory t)))

;; ============================================================================
;; PACKAGE MANAGEMENT
;; ============================================================================

(require 'package)
(setq package-archives '(("melpa" . "https://melpa.org/packages/")
                         ("gnu" . "https://elpa.gnu.org/packages/")
                         ("nongnu" . "https://elpa.nongnu.org/nongnu/")))
(package-initialize)

;; Refresh package contents if needed
(unless package-archive-contents
  (package-refresh-contents))

;; Helper macro for ensuring packages are installed
(defun ensure-package (package)
  "Install PACKAGE if not already installed."
  (unless (package-installed-p package)
    (package-install package)))

;; ============================================================================
;; BASIC SETTINGS
;; ============================================================================

;; User info
(setq user-full-name "Dhanveer Ramnauth"
      user-mail-address "dhanr1606@gmail.com")

;; UTF-8 everywhere
(set-language-environment "UTF-8")
(prefer-coding-system 'utf-8)

;; UI cleanup
(setq inhibit-startup-screen t)
(setq inhibit-startup-message t)
(setq initial-scratch-message nil)
(tool-bar-mode -1)
(scroll-bar-mode -1)
(menu-bar-mode -1)
(tooltip-mode -1)
(set-fringe-mode 10)

;; Disable bell entirely (no beep, no flash)
(setq ring-bell-function 'ignore)

;; Line numbers
(global-display-line-numbers-mode 1)
(setq display-line-numbers-type 'relative)

;; Highlight current line
(global-hl-line-mode 0)

;; Show matching parentheses
(show-paren-mode 1)
(setq show-paren-delay 0)

;; Electric pairs (auto-close brackets, quotes, etc.)
(electric-pair-mode 0)

;; Smooth scrolling
(setq scroll-margin 3
      scroll-conservatively 101
      scroll-preserve-screen-position t)

;; Use spaces instead of tabs
(setq-default indent-tabs-mode nil)
(setq-default tab-width 4)

;; Delete trailing whitespace on save
(add-hook 'before-save-hook 'delete-trailing-whitespace)

;; Auto-revert buffers when files change on disk
(global-auto-revert-mode 1)

;; Remember cursor position in files
(save-place-mode 1)

;; Remember recent files
(recentf-mode 1)
(setq recentf-max-menu-items 25)
(setq recentf-max-saved-items 50)

;; Better completion
(setq completion-ignore-case t)
(setq read-buffer-completion-ignore-case t)
(setq read-file-name-completion-ignore-case t)

;; y/n instead of yes/no
(fset 'yes-or-no-p 'y-or-n-p)

;; ============================================================================
;; APPEARANCE
;; ============================================================================

;; Font
(set-face-attribute 'default nil
                    :family "IosevkaTerm Nerd Font"
                    :height 210
                    :weight 'regular)

;; Load gruber-darker theme
(ensure-package 'gruber-darker-theme)
(load-theme 'gruber-darker t)

;; Transparency (background only, text stays opaque)
(set-frame-parameter nil 'alpha-background 90)
(add-to-list 'default-frame-alist '(alpha-background . 90))

(use-package doom-modeline
  :ensure t
  :init (doom-modeline-mode 1))
;; ============================================================================
;; PROGRAMMING LANGUAGES
;; ============================================================================

;; --- C/C++ ---
(add-hook 'c-mode-hook
          (lambda ()
            (setq c-basic-offset 4)
            (setq indent-tabs-mode nil)))
(add-hook 'c++-mode-hook
          (lambda ()
            (setq c-basic-offset 4)
            (setq indent-tabs-mode nil)))

;; --- Rust ---
(ensure-package 'rust-mode)
(add-hook 'rust-mode-hook
          (lambda ()
            (setq indent-tabs-mode nil)
            (setq rust-format-on-save t)))

;; --- Zig ---
(ensure-package 'zig-mode)
(add-hook 'zig-mode-hook
          (lambda ()
            (setq zig-format-on-save t)))

;; --- Elixir ---
(ensure-package 'elixir-mode)

;; ============================================================================
;; TERMINAL (EAT)
;; ============================================================================

(ensure-package 'eat)
;; Use eat as the default terminal
(add-hook 'eshell-load-hook #'eat-eshell-mode)
(add-hook 'eshell-load-hook #'eat-eshell-visual-command-mode)

;; ============================================================================
;; WHICH-KEY
;; ============================================================================

(ensure-package 'which-key)
(which-key-mode 1)
(setq which-key-idle-delay 0.3)  ; Show popup after 0.3 seconds

;; ============================================================================
;; COMPLETION (Vertico stack)
;; ============================================================================

;; Save minibuffer history
(savehist-mode 1)

;; Vertico - vertical completion UI
(ensure-package 'vertico)
(vertico-mode 1)
(setq vertico-cycle t)  ; Cycle through candidates

;; Orderless - flexible matching (type words in any order)
(ensure-package 'orderless)
(setq completion-styles '(orderless basic)
      completion-category-overrides '((file (styles basic partial-completion))))

;; Marginalia - rich annotations (docstrings, file info, etc.)
(ensure-package 'marginalia)
(marginalia-mode 1)

;; Consult - enhanced commands
(ensure-package 'consult)
(global-set-key (kbd "C-s") 'consult-line)           ; Search in buffer
(global-set-key (kbd "C-x b") 'consult-buffer)       ; Better buffer switching
(global-set-key (kbd "C-c f") 'consult-find)         ; Find file
(global-set-key (kbd "C-c g") 'consult-ripgrep)      ; Search in project (needs ripgrep)
(global-set-key (kbd "C-c r") 'consult-recent-file)  ; Recent files

;; ============================================================================
;; KEYBINDINGS
;; ============================================================================

;; Use Escape to quit prompts
(global-set-key (kbd "<escape>") 'keyboard-escape-quit)

;; Quick window switching
(global-set-key (kbd "M-o") 'other-window)

;; Quick access to config
(defun open-init-file ()
  "Open the init.el configuration file."
  (interactive)
  (find-file (expand-file-name "init.el" user-emacs-directory)))
(global-set-key (kbd "C-c i") 'open-init-file)

;; ============================================================================
;; END
;; ============================================================================

(provide 'init)
;;; init.el ends here
