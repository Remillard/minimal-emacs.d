;;; pre-early-init.el --- DESCRIPTION -*- no-byte-compile: t; lexical-binding: t; -*-

;; -----------------------------------------------------------------------------
;; Debug
;; -----------------------------------------------------------------------------
;; During development of the init files, this should aid in debugging the results
(setq debug-on-error t)

;; -----------------------------------------------------------------------------
;; Emacs file clutter
;; -----------------------------------------------------------------------------
;; Reducing clutter in ~/.emacs.d by redirecting files to ~/emacs.d/var/ as a
;; great deal of functionality keys off of the user-emacs-directory variable.
;; Reassigning this will put most non-repository saving things in /var. However
;; I need to remember where the directory originally is so I don't have to
;; hardcode things for my shortcut to the init files and I have my site-lisp for
;; permanent modules, so creating variables for my own use for those before
;; reassignment.
;; 
;; IMPORTANT: This part should be in the pre-early-init.el file. 
(setq user-emacs-orig-dir user-emacs-directory)
(setq user-site-lisp-dir (expand-file-name "site-lisp/" user-emacs-orig-dir))
(setq minimal-emacs-var-dir (expand-file-name "var/" minimal-emacs-user-directory))
(setq package-user-dir (expand-file-name "elpa" minimal-emacs-var-dir))
(setq user-emacs-directory minimal-emacs-var-dir)

;; Point the native-comp cache at var/eln-cache now. Emacs only redirects it
;; after early-init finishes, so files loaded during early-init (cus-edit,
;; wid-edit, pp, ...) were looked up in the old location, never found, and
;; recompiled into var/eln-cache on every startup.
(when (fboundp 'startup-redirect-eln-cache)
  (startup-redirect-eln-cache
   (convert-standard-filename
    (expand-file-name "eln-cache/" minimal-emacs-var-dir))))

;; By default, minimal-emacs-package-initialize-and-refresh is set to t, which
;; makes minimal-emacs.d call the built-in package manager. Since Elpaca will
;; replace the package manager, there is no need to call it.
(setq minimal-emacs-package-initialize-and-refresh nil)

;; -----------------------------------------------------------------------------
;; Emacs startup time
;; -----------------------------------------------------------------------------
(defun display-startup-time ()
  "Display the startup time and number of garbage collections."
  (message "Emacs init loaded in %.2f seconds (Full emacs-startup: %.2fs) with %d garbage collections."
           (float-time (time-subtract after-init-time before-init-time))
           (time-to-seconds (time-since before-init-time))
           gcs-done))
(add-hook 'emacs-startup-hook #'display-startup-time 100)

;; -----------------------------------------------------------------------------
;; Speed up Windows File IO
;; -----------------------------------------------------------------------------
(when (eq system-type 'windows-nt)
  (setq w32-get-true-file-attributes nil      ; Decrease file IO workload
        w32-pipe-buffer-size (* 128 1024)))   ; Read more at a time

;;
;; Mac option only for no titlebar.
;;
;;(add-to-list 'default-frame-alist '(undecorated . t))
