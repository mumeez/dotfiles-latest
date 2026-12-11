;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; ── Identity ──────────────────────────────────────────────────────────────
;; Ensure native modules (e.g. jinx) compile against a recent deployment target on macOS.
(when (featurep :system 'macos)
  (setenv "MACOSX_DEPLOYMENT_TARGET" "15.0"))

(setq user-full-name "Mumeez"
      user-mail-address "mumeez85@proton.me")

;; ── Fonts ─────────────────────────────────────────────────────────────────
;; JetBrainsMono Nerd Font for code + patched icon glyphs; proportional sans-serif
;; and serif fonts for Org prose (`mixed-pitch'), with Linux fallbacks.
(setq doom-font (font-spec :family "JetBrainsMono Nerd Font" :size 16 :weight 'regular)
      doom-variable-pitch-font (font-spec :family (if (featurep :system 'macos) "Helvetica Neue" "Noto Sans") :size 16)
      doom-big-font (font-spec :family "JetBrainsMono Nerd Font" :size 18)
      doom-symbol-font (font-spec :family "Symbols Nerd Font Mono" :size 16)
      doom-serif-font (font-spec :family (if (featurep :system 'macos) "Charter" "Liberation Serif") :size 16))

;; ── Theme ──────────────────────────────────────────────────────────────────
(setq doom-theme 'doom-dracula)

;; ── UI / Behavior ─────────────────────────────────────────────────────────
(setq display-line-numbers-type t       ;; absolute line numbers
      confirm-kill-emacs nil            ;; just quit, no questions
      mouse-wheel-scroll-amount '(1 ((shift) . 1))
      mouse-wheel-progressive-speed nil)
(setq-default line-spacing 0.15)        ;; airy vertical breathing room

;; ── Org Mode ──────────────────────────────────────────────────────────────
(setq org-directory "~/org/"
      org-agenda-files '("~/org/" "~/org/roam/tasks/")
      org-default-notes-file (expand-file-name "notes.org" org-directory)
      org-id-link-to-org-use-id t)

;; Org-roam: knowledge management (notes live in ~/org/roam/)
(setq org-roam-directory (file-truename "~/org/roam/")
      org-roam-completion-everywhere t
      org-roam-graph-link-hidden-types nil
      org-roam-graph-viewer (if (featurep :system 'macos) "open" "xdg-open"))

;; Org-download: drag-and-drop images
(after! org
  (setq org-download-method 'directory
        org-download-image-dir (expand-file-name "images" org-directory))
  (add-to-list 'org-file-apps '("\\.pdf\\'" . default)))

;; Org mode visual settings
(setq org-hide-emphasis-markers t
      org-hide-leading-stars t
      org-pretty-entities t
      org-return-follows-link t
      org-src-fontify-natively t
      org-src-tab-acts-natively t
      org-startup-indented t
      org-startup-folded 'content
      org-image-actual-width '(600))

;; Org-mode toggles: press `TAB` on headers to fold/unfold
;; `S-TAB` for global folding

;; Org-roam-ui: interactive force-directed graph (SPC n r u)
;; Keybindings live outside `after!' so they work immediately before the
;; package is loaded (both commands are autoloaded).
(map! :leader
      :desc "Org-roam UI graph" "n r u" #'org-roam-ui-open
      :desc "Org-roam static graph" "n r g" #'org-roam-graph)

(after! org-roam-ui
  (setq org-roam-ui-sync-theme t
        org-roam-ui-follow t
        org-roam-ui-update-on-save t))

;; Org capture templates (SPC X to capture)
;; Set inside `after! org' so Doom's defaults do not overwrite them.
(after! org
  (setq org-capture-templates
        '(("t" "Todo" entry (file+headline "~/org/todo.org" "Tasks")
           "* TODO %?\n%i\n%a")
          ("n" "Note" entry (file+olp "~/org/notes.org" "Notes")
           "* %?\n%i\n%U")
          ("j" "Journal" entry (file+datetree "~/org/journal.org")
           "* %?\n%i\n%U"))))

;; ── macOS specific ────────────────────────────────────────────────────────
(when (featurep :system 'macos)
  ;; Borderless rounded window for clean AeroSpace + SketchyBar tiling.
  ;; To restore macOS traffic lights, replace this with:
  ;; (add-to-list 'default-frame-alist '(ns-transparent-titlebar . t))
  (add-to-list 'default-frame-alist '(undecorated-round . t))
  ;; Use `open' command for external links (browser, etc.)
  (setq browse-url-browser-function 'browse-url-default-macosx-browser
        ns-pop-up-frames nil
        mac-option-modifier 'none
        mac-command-modifier 'meta))

;; ── Editor tweaks ─────────────────────────────────────────────────────────
(setq evil-split-window-below t
      evil-vsplit-window-right t)

;; ── Modeline ──────────────────────────────────────────────────────────────
(setq doom-modeline-height 32
      doom-modeline-bar-width 4
      doom-modeline-major-mode-icon t
      doom-modeline-buffer-file-name-style 'truncate-with-project
      doom-modeline-minor-modes nil
      doom-modeline-enable-word-count nil
      doom-modeline-lsp t)

;; ── Dashboard ─────────────────────────────────────────────────────────────
;; Doom's dashboard uses the ASCII banner function as the canvas: on graphical
;; frames, the image in `fancy-splash-image' replaces that ASCII text. Keep the
;; function non-nil or the image is never drawn.
(setq +dashboard-ascii-banner-fn #'+dashboard-draw-ascii-banner-fn
      +dashboard-banner-vertical-padding '(2 . 2))

;; Splash banners from github.com/Schievel1/doom-emacs-splash (CC BY-SA 4.0).
;; They live in ~/.config/doom/splash/. Run `M-x +splash-next' to cycle.
(defvar +splash-alternatives
  '("splash/doomEmacsDoomOne.svg"
    "splash/doomEmacsTokyoNight.svg"
    "splash/doomWithShadow.svg")
  "Splash banners to cycle through, relative to `doom-user-dir'.")

(defvar +splash-index 0)

(defun +splash-set (file)
  "Use FILE (relative to `doom-user-dir') as the dashboard banner."
  (setq fancy-splash-image (expand-file-name file doom-user-dir))
  (when (fboundp '+doom-dashboard-reload)
    (+doom-dashboard-reload))
  (message "Splash: %s" (file-name-nondirectory file)))

(defun +splash-next ()
  "Cycle to the next dashboard splash banner."
  (interactive)
  (setq +splash-index
        (mod (1+ +splash-index) (length +splash-alternatives)))
  (+splash-set (nth +splash-index +splash-alternatives)))

;; Start on the Doom One banner. Uncomment the next line to randomize per launch.
;; (setq +splash-index (random (length +splash-alternatives)))
(+splash-set (nth +splash-index +splash-alternatives))

;; ── Daily verse ───────────────────────────────────────────────────────────
;; `bible-gateway' fetches the KJV verse of the day and caches it locally, so
;; only the first Emacs launch of each day makes a network request. The
;; dashboard widget reads the cache immediately and refreshes itself once the
;; background fetch finishes; startup is never blocked on the network.
(use-package! bible-gateway
  :demand t
  :config
  (setq bible-gateway-bible-version "KJV"
        bible-gateway-text-width 56
        bible-gateway-request-timeout 3))

(defvar +verse-of-the-day nil
  "Today's formatted KJV verse, or nil while it is being fetched.")

(defvar +verse--fetching nil)
(defvar +verse--timer nil)

(defface +dashboard-verse-text
  '((t :inherit default :slant italic))
  "Face for the daily verse text on the dashboard."
  :group '+dashboard)

(defface +dashboard-verse-ref
  '((t :inherit +dashboard-menu-desc :weight semi-bold))
  "Face for the daily verse reference on the dashboard."
  :group '+dashboard)

(defun +verse--cache ()
  "Return the BibleGateway cache plist, if the package is loaded."
  (when (fboundp 'bible-gateway--read-cache)
    (funcall 'bible-gateway--read-cache)))

(defun +verse--cache-today-p ()
  "Return non-nil if the cached verse is today's KJV verse."
  (when-let* ((cache (+verse--cache)))
    (and (string= (plist-get cache :date) (format-time-string "%Y-%m-%d"))
         (string= (plist-get cache :version) "KJV"))))

(defun +verse--split (verse)
  "Split VERSE into (TEXT . REFERENCE), dropping the package's alignment."
  (let* ((lines (split-string verse "\n" t))
         (last (car (last lines)))
         (ref (if (cdr lines) (string-trim last) ""))
         (text (if (cdr lines)
                   (string-join (butlast lines) " ")
                 (string-trim last))))
    (with-temp-buffer
      (insert text)
      (let ((fill-column bible-gateway-text-width))
        (fill-region (point-min) (point-max)))
      (cons (string-trim (buffer-string)) ref))))

(defun +verse--fetch ()
  "Fetch today's KJV verse, then refresh the dashboard if it is open."
  (unless +verse--fetching
    (setq +verse--fetching t)
    (unwind-protect
        (condition-case err
            (progn
              (setq +verse-of-the-day (bible-gateway-get-verse))
              (when (and (fboundp '+doom-dashboard-reload)
                         (get-buffer +dashboard-name))
                (+doom-dashboard-reload)))
          (error (message "Daily verse unavailable: %s" err)))
      (setq +verse--fetching nil))))

(defun +verse-refresh ()
  "Refresh today's KJV verse and redraw the dashboard.
If the cache is already fresh this is instant; clear it with
`M-x bible-gateway-clear-cache' to force a network request."
  (interactive)
  (+verse--fetch))

(defun +dashboard-widget-verse ()
  "Draw the daily KJV verse on the dashboard."
  (when (and +verse-of-the-day
             (not (string-empty-p +verse-of-the-day)))
    (let* ((parts (+verse--split +verse-of-the-day))
           (text-lines (split-string (car parts) "\n" t)))
      (insert "\n")
      (+dashboard-insert
       (propertize "VERSE OF THE DAY · KJV" 'face '+dashboard-menu-desc))
      (apply #'+dashboard-insert
             (mapcar (lambda (line)
                       (propertize line 'face '+dashboard-verse-text))
                     text-lines))
      (let ((ref (cdr parts)))
        (unless (string-empty-p ref)
          (+dashboard-insert
           (propertize ref 'face '+dashboard-verse-ref))))
      (insert "\n"))))

(defun +verse--init ()
  "Show today's cached verse, or fetch it shortly after startup."
  (if (+verse--cache-today-p)
      (setq +verse-of-the-day
            (plist-get (+verse--cache) :data))
    (run-at-time 2 nil #'+verse--fetch)))

(defun +verse--check ()
  "Fetch a new verse when the cached one is from a previous day."
  (unless (+verse--cache-today-p)
    (+verse--fetch)))

(setq +dashboard-functions
      '(+dashboard-widget-banner
        +dashboard-widget-shortmenu
        +dashboard-widget-verse
        +dashboard-widget-footer
        +dashboard-widget-loaded))

(+verse--init)
(when (timerp +verse--timer)
  (cancel-timer +verse--timer))
(setq +verse--timer (run-at-time (* 6 60 60) (* 6 60 60) #'+verse--check))

;; ── Performance ───────────────────────────────────────────────────────────
;; Tune Doom's built-in `gcmh' (rather than hardcoding `gc-cons-threshold')
;; so GC stays out of your way while typing and collects during idle time.
(setq gcmh-high-cons-threshold (* 64 1024 1024)  ; 64 MB
      read-process-output-max (* 4 1024 1024))   ; 4 MB

;; Native compilation is enabled in this build (Emacs 31.1, emacs-app cask).

;; ── Custom Package Configurations ──────────────────────────────────────────

;; Spacious padding: generous breathing room around windows and modeline
(use-package! spacious-padding
  :hook (after-init . spacious-padding-mode)
  :config
  (setq spacious-padding-widths
        '(:internal-border-width 14
          :header-line-width 4
          :mode-line-width 6
          :tab-width 4
          :right-divider-width 20
          :scroll-bar-width 8
          :fringe-width 8)))

;; Vertico posframe: centered floating fuzzy finder (Telescope / Raycast style)
(use-package! vertico-posframe
  :after vertico
  :config
  (setq vertico-posframe-parameters
        '((left-fringe . 10)
          (right-fringe . 10)))
  (vertico-posframe-mode 1))

;; Jinx: Just-in-time, high-performance spell checking.
;; Deferred to `doom-first-file-hook' so startup stays fast.
(use-package! jinx
  :hook (doom-first-file . global-jinx-mode)
  :config
  (setq jinx-languages "en_US")
  ;; Classic Emacs binding + Neovim's `z=' muscle memory in Evil normal mode
  (map! :n "z=" #'jinx-correct
        "M-$" #'jinx-correct
        "C-M-$" #'jinx-languages))

;; Yazi: Integration with the yazi terminal file manager.
;; Doom starts the Emacs server automatically on graphical launches, so
;; yazi's emacsclient calls work as long as `emacsclient' matches this build.
(use-package! yazi
  :bind
  ("C-x y" . yazi))

;; ── Performance improvements ─────────────────────────────────────────────

;; Disable bidirectional text scanning — big win for large files
(setq-default bidi-display-reordering 'left-to-right
              bidi-paragraph-direction 'left-to-right)
(setq bidi-inhibit-bpa t)

;; Defer fontification while typing — smoother scroll/input
(setq redisplay-skip-fontification-on-input t)

;; Select help window automatically — no more C-x o every time
(setq help-window-select t)

;; ── LSP (Eglot) Configuration ────────────────────────────────────────────
(after! eglot
  ;; Eglot auto-detects servers via `eglot-server-programs', and Doom's
  ;; `:lang lua +lsp' already registers `lua-language-server' for both
  ;; lua-mode and lua-ts-mode, so no manual entries are needed here.
  ;; Servers installed: bash-language-server, lua-language-server, pyright,
  ;; yaml-language-server, vscode-json-language-server.
  (setq eglot-sync-connect nil
        eglot-connect-timeout 30))

;; ── Org mode visual enhancements ──────────────────────────────────────────

;; Org-modern: cleaner, more modern org-mode rendering
(after! org
  (global-org-modern-mode 1))

;; Org-modern-indent: clean block indentation guides with `org-indent-mode'
(use-package! org-modern-indent
  :hook (org-indent-mode . org-modern-indent-mode))

;; Org-appear: auto-show emphasis markers when cursor enters text
(add-hook 'org-mode-hook #'org-appear-mode)
(setq org-appear-autoemphasis t
      org-appear-autolinks t)

;; Org-fragtog: automatically toggle LaTeX previews at point
(add-hook 'org-mode-hook #'org-fragtog-mode)

;; Mixed-pitch: proportional prose + monospaced code/tables in Org buffers
(setq mixed-pitch-set-height t)
(add-hook 'org-mode-hook #'mixed-pitch-mode)

;; Scaled Org headings for clear document hierarchy
(custom-set-faces!
  '(org-document-title :height 1.4 :weight bold)
  '(org-level-1 :height 1.25 :weight bold)
  '(org-level-2 :height 1.15 :weight semi-bold)
  '(org-level-3 :height 1.08 :weight semi-bold)
  '(org-level-4 :height 1.04 :weight medium))

;; Org structure templates: type <sh TAB to get #+BEGIN_SRC sh ... #+END_SRC
(after! org
  (add-to-list 'org-structure-template-alist '("sh" . "src shell"))
  (add-to-list 'org-structure-template-alist '("py" . "src python"))
  (add-to-list 'org-structure-template-alist '("lua" . "src lua"))
  (add-to-list 'org-structure-template-alist '("el" . "src emacs-lisp"))
  (add-to-list 'org-structure-template-alist '("js" . "src javascript"))
  (add-to-list 'org-structure-template-alist '("json" . "src json")))

;; ── Projects (Projectile) ────────────────────────────────────────────────
(setq projectile-project-search-path '("~/Projects"))

;; ── Custom Keybinds ──────────────────────────────────────────────────────
;; Note: Doom already provides extensive keybinds. These are just extras.

(map! :leader
      ;; Quick access to your org directory
      :desc "Find file in ~/org/" "f o" (cmd! (find-file "~/org/")))
;; Org capture is already on `SPC X' (Doom default); `SPC x' toggles the
;; scratch buffer, so don't rebound it.
