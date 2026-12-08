(in-package #:ws-parity)

;;; Peer plumbing lives in parity-harness; this file names ws's peers.

(defparameter *harness* (ph:make-harness "ws-parity")
  "WS_PARITY_* overrides, peers in peers/.")

(defparameter *peer-root* (ph:harness-root *harness*)
  "Directory containing node/ and python/ peer programs.")

(defun peers-enabled-p ()
  (ph:peers-enabled-p *harness*))

(defun node-available-p ()
  (ph:node-available-p *harness* "node/server.mjs"))

(defun python-available-p ()
  (ph:python-available-p *harness* "python/server.py"))

(defun peer-available-p (kind)
  (ecase kind
    (:node (node-available-p))
    (:python (python-available-p))
    (:lisp t)))

(defun %free-port ()
  (ph:free-port))

(defun peer-workdir (kind)
  "CWD so Node ESM can resolve `ws` from peers/node/node_modules."
  (when (eq kind :node)
    (uiop:native-namestring (ph:peer-file *harness* "node/"))))

(defun driver-cert (name)
  (asdf:system-relative-pathname
   "ws-backend-websocket-driver" (format nil "tests/certs/~A" name)))

(defun peer-command (kind port &key ssl)
  (let ((args (list* (princ-to-string port)
                     (when ssl
                       (list (uiop:native-namestring (driver-cert "server.crt"))
                             (uiop:native-namestring (driver-cert "server.key")))))))
    (ecase kind
      (:node (apply #'ph:node-command *harness* "server.mjs" args))
      (:python (apply #'ph:python-command *harness* "server.py" args)))))

(defun client-command (kind url payload close-code &key binary)
  (let ((args (list url payload (princ-to-string close-code)
                    (if binary "binary" "text"))))
    (ecase kind
      (:node (apply #'ph:node-command *harness* "client.mjs" args))
      (:python (apply #'ph:python-command *harness* "client.py" args)))))

(defun start-peer-server (kind &key (port (%free-port)) (timeout 30) ssl)
  "→ (values peer port url log-path)."
  (let ((peer (ph:start-peer (peer-command kind port :ssl ssl)
                             :port port :timeout timeout
                             :directory (peer-workdir kind))))
    (values peer port
            (format nil "~A://127.0.0.1:~a/echo" (if ssl "wss" "ws") port)
            (ph:peer-log peer))))

(defun stop-peer-server (peer)
  (ph:stop-peer peer))

(defun parse-close-code (text)
  (when text
    (let ((pos (search "CLOSE " text)))
      (when pos
        (parse-integer (subseq text (+ pos 6)) :junk-allowed t)))))
