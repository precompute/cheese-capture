;;; cheese-capture --- Capture photos from webcam via mpv -*- lexical-binding: t; -*-

;; Copyright (C) 2026 precompute

;; Author: precompute <git@precompute.net>
;; URL: https://github.com/precompute/cheese
;; Created: February 28, 2026
;; Modified: August 21, 2026
;; Version: 1.0.2

;; This program is free software: you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see <https://www.gnu.org/licenses/>.

;;; Commentary:

;; Transient that helps you capture images to a directory from a webcam using mpv.

;;; Code:
(require 'transient)
;;;; Variables
;;;;; Customizable
(defcustom cc-mpv-args "--profile=low-latency --untimed --screenshot-format=webp"
  "The args `cheese-capture' sends to mpv."
  :type 'string :group 'cheese-capture)

(defcustom cc-screenshot-dir "/tmp"
  "Screenshot directory for `cheese-capture'."
  :type 'string :group 'cheese-capture)

(defcustom cc-screenshot-template "%tY-%tm-%td %tH:%tM:%tS %n"
  "Screenshot template for `cheese-capture'."
  :type 'string :group 'cheese-capture)

(defcustom cc-device "/dev/video0"
  "Video device for `cheese-capture'."
  :type 'string :group 'cheese-capture)

(defcustom cc-device-prefix "av://v4l2:"
  "Video device prefix for `cheese-capture'."
  :type 'string :group 'cheese-capture)

(defcustom cc-device-wildcard "/dev/video*"
  "Video device wildcard that `cheese-capture' uses for completion."
  :type 'string :group 'cheese-capture)

;;;; Functions
;;;;; Helper Functions
(defun cc--show-window (options)
  "Show mpv window, called with OPTIONS."
  (apply #'call-process (nconc (list "mpv" nil nil nil) options)))

;;;;; Transient
;;;;;; Helper Functions
(defun cc--transient-read-device (prompt initial-input history)
  "Select a device.  PROMPT, INITIAL-INPUT and HISTORY from the transient."
  (completing-read prompt (file-expand-wildcards cc-device-wildcard) nil nil initial-input history))

;;;###autoload(autoload 'cc--jump-to-dired "cheese-capture" nil t)
(transient-define-suffix cc--jump-to-dired (args)
  "Read ARGS and jump to a new Dired buffer."
  (interactive (list (transient-args transient-current-command)))
  (let ((directory (transient-arg-value "directory=" args)))
    (dired-other-window directory)))

;;;###autoload(autoload 'cc--transient-execute "cheese-capture" nil t)
(transient-define-suffix cc--transient-execute (args)
  "Execute `cc--show-window' with ARGS."
  (interactive (list (transient-args transient-current-command)))
  (let ((options (transient-arg-value "options=" args))
        (directory (transient-arg-value "directory=" args))
        (device (transient-arg-value "device=" args))
        (template (transient-arg-value "template=" args)))
    (cc--show-window (nconc (split-string options)
                            (list (format "--screenshot-dir=%s" directory)
                                  (format "--screenshot-template=%s" template)
                                  (format "%s%s" cc-device-prefix device))))))

;;;;;; Primary Transient
(transient-define-prefix cc ()
  "Transient for cheese capture."
  :value `(,(concat "device=" cc-device)
           ,(concat "directory=" cc-screenshot-dir)
           ,(concat "options=" cc-mpv-args)
           ,(concat "template=" cc-screenshot-template))
  ["Args"
   [("d" "Directory" "directory=" :always-read t :reader transient-read-directory)
    ("o" "Options" "options=" :always-read t)
    ("t" "Template" "template=" :always-read t)]
   [("v" "Device" "device=" :always-read t :reader cc--transient-read-device)
    ("C-d" "Dired" cc--jump-to-dired :transient transient--export)
    ("C-m" "Man Page" (lambda () (interactive) (woman "mpv")))]]
  ["Execute"
   [("z" "Execute" cc--transient-execute :transient transient--do-call)]])

(provide 'cheese-capture)
;;; cheese-capture.el ends here

;; Local Variables:
;; read-symbol-shorthands: (("cc" . "cheese-capture"))
;; End:
