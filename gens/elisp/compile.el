(let ((target (make-temp-file "elisp-" nil ".elc"))
      (sources (process-lines "git" "ls-files" "--cached" "--others" "--exclude-standard" "*.el")))
  (add-hook 'kill-emacs-hook (lambda () (delete-file target)))
  (advice-add 'message :after
              (lambda (text &rest _)
                (when (and text (string-prefix-p "Warning: Optimization failure" text))
                  (kill-emacs 1))))
  (setq byte-compile-dest-file-function (lambda (_) target)
        byte-compile-error-on-warn t
        load-prefer-newer t
        load-path (append (delete-dups
                           (mapcar (lambda (file) (expand-file-name (or (file-name-directory file) ".")))
                                   sources))
                          load-path
                          (file-expand-wildcards
                           (expand-file-name (format ".eask/%s/elpa/*" emacs-version))))))
