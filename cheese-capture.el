;;; cheese-capture --- Capture photos from webcam via mpv -*- lexical-binding: t; -*-

;; Copyright (C) 2026 precompute

;; Author: precompute <git@precompute.net>
;; URL: https://github.com/precompute/cheese
;; Created: February 28, 2026
;; Modified: February 28, 2026
;; Version: 0.0.1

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
;;;; Variables
;; ;;;;; Customizable
;; (defcustom cheese-capture-program "mpv"
;;   "Program for showing a live webcam feed, and capturing images from it."
;;   :type 'string :group 'cheese-capture)

;; (defcustom cheese-capture-args)

;;;; Functions
;;;;; Helper Functions
(defun cc--show-window (options)
  "Show mpv window, called with OPTIONS."
  (let ((z (nconc (list "mpv" nil nil nil)
                  (split-string options))))
    (apply #'call-process z)))

;;;;; Transient
;;;;;; Helper Functions
(defun cc--transient-read-device (prompt initial-input history)
  "Select a device.  PROMPT, INITIAL-INPUT and HISTORY from the transient."
  (completing-read prompt (file-expand-wildcards "/dev/video*") nil nil initial-input history))

(transient-define-suffix cc--jump-to-dired (args)
  "Read ARGS and jump to a new Dired buffer."
  (interactive (list (transient-args transient-current-command)))
  (let ((directory (transient-arg-value "directory=" args)))
    (dired-other-window directory)))

(transient-define-suffix cc--transient-execute (args)
  "Execute `cc--show-window' with ARGS."
  (interactive (list (transient-args transient-current-command)))
  (cc--show-window (format "%s --screenshot-dir=%s av://v4l2:%s"
                          (transient-arg-value "options=" args)
                          (transient-arg-value "directory=" args)
                          (transient-arg-value "device=" args))))

;;;;;; Primary Transient
(transient-define-prefix cc ()
  "Transient for cheese capture."
  :value '("device=/dev/video0"
           "directory=/tmp"
           "options=--profile=low-latency --untimed --screenshot-format=webp --screenshot-template=\"%tY-%tm-%td %tH:%tM:%tS %n\"")
  ["Args"
   [("f" "Directory" "directory=" :always-read t :reader transient-read-directory)
    ("o" "Options" "options=" :always-read t)]
   [("v" "Device" "device=" :always-read t :reader cc--transient-read-device)
    ("d" "Dired" cc--jump-to-dired :transient transient--export)]]
  ["Execute"
   [("z" "Execute" cc--transient-execute :transient transient--do-call)]])

(provide 'cheese-capture)
;;; cheese-capture.el ends here

;; Local Variables:
;; read-symbol-shorthands: (("cc" . "cheese-capture"))
;; End:
