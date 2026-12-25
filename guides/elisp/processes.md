---
paths: "**/*.el"
---

# Emacs Lisp: processes, timers and waiting

Read the [opening page](README.md) first: its rules hold here too.

## Processes

- Start a long program with `make-process`. Collect output that you need whole in a `:buffer` and read it in the sentinel; frame lines only where you use them while the program runs, as below. The default connection is a terminal, which drops a line of 1,024 characters or more sent to the program, without an error on macOS.
- Call `process-send-eof` right after the start of a program that gets no input: one that reads its input waits for ever.
- A chunk is not a line: keep the rest on the process with `process-put`, and parse whole messages.
- In a sentinel read `process-status` and `process-exit-status`, not the event's text: `exit` alone also means failed.
- Where `default-directory` may be remote, call `process-file` for a short program and give `make-process` `:file-handler t`, and pass file names through `file-local-name`; otherwise the program runs on the local machine.

```elisp
(defun parcel-lines-feed (rest chunk)
  "Return (LINES . REST) after CHUNK arrived behind the unfinished line REST."
  (declare (side-effect-free t))
  (let ((parts (split-string (concat rest chunk) "\n")))
    (cons (butlast parts) (car (last parts)))))

(defun parcel-start-sync (command on-line on-end)
  "Start COMMAND, call ON-LINE with each line and ON-END with nil or the failure.
Neither may send to the program, wait or signal."
  (make-process
   :name "parcel-sync"
   :command command
   :connection-type 'pipe
   :coding 'utf-8-unix
   :noquery t
   :filter
   (lambda (process chunk)
     (pcase-let ((`(,lines . ,rest)
                  (parcel-lines-feed (process-get process 'parcel-rest) chunk)))
       (process-put process 'parcel-rest rest)
       (mapc on-line lines)))
   :sentinel
   (lambda (process _event)
     (pcase (list (process-status process) (process-exit-status process))
       ('(exit 0) (funcall on-end nil))
       (`(,(and status (or 'exit 'signal)) ,code)
        (funcall on-end (list status code)))))))
```

It drops a last line without a newline: a program that may end so needs the rest handed over in the sentinel. It sets no limit for the rest: signal beyond a constant where the program is not yours.

Its stderr joins the output unless you give `:stderr`. Give it `(make-pipe-process :name … :buffer … :sentinel #'ignore)`: into a plain buffer Emacs writes "Process … finished" as the last line. The program can end before the last of it is read: take the rest in the sentinel with `(while (accept-process-output errors 0 nil t))`, which does not wait. The pipe itself ends later still when a child of the program holds it.

A callback that sends or waits runs the filter inside itself, and lines arrive out of order: put them into a queue that one loop empties.

## Callbacks and timers

- Let no timer, filter or sentinel wait or compute for long: `C-g` does nothing there.
- Capture `default-directory` and options in lexical variables: a `let` around the start is gone when the callback runs.
- Test `(buffer-live-p buffer)` first, and drop the answer of a request that a newer one has replaced.
- Catch at the edge of a callback what it can signal: no caller is there. A repeating timer goes on failing, and a filter that signals ends a batch run without a report.
- Keep a mode's timer or process in a `defvar-local` and end it in the mode's cleanup. A process without a `:buffer` outlives the buffer. `delete-process` calls the sentinel with `signal`: `(set-process-sentinel process #'ignore)` first where a stop is no failure.
- Check again after `accept-process-output`, `sit-for` or a prompt what you read before: timers and filters ran meanwhile.
- Bind `inhibit-quit` only around a step that must not be cut, such as a commit and the note that it happened.

## A core that waits

Keep attempts and pauses in the core, in a struct whose function returns the next step; the shell calls `run-at-time` with its pause.

```elisp
(defun parcel-send-failed (send reason)
  "Return the step after SEND failed for REASON, `busy' or `unknown-number'."
  (declare (side-effect-free t))
  (pcase-exhaustive (cons reason (parcel-send-pauses-left send))
    (`(busy ,pause . ,pauses-left) (parcel-send--create pause pauses-left))
    ('(busy) (parcel-gave-up--create))
    (`(unknown-number . ,_) (parcel-gave-up--create))))
```

## Tests

- Test framing and pauses as functions on chunks and values, without sleeping, with a cut at every place.
- Give every wait for a process a deadline, `with-timeout`, and read to the end with `(while (accept-process-output process))`: a loop over `process-live-p` can miss the last output.
