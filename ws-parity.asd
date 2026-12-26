(defsystem "ws-parity"
  :version "0.1.2"
  :description "Interop canary: ws-protocol accept vs Python websockets / Node ws"
  :author "Nikolai Matiushev"
  :license "MIT"
  :depends-on ((:version "ws-protocol" "0.6.0")
               (:version "ws-backend-websocket-driver" "0.8.0")
               "websocket-driver"
               "websocket-driver-server"
               "clack"
               "clack-handler-hunchentoot"
               "hunchentoot"
               (:version "parity-harness" "0.1.0")
               (:version "http-backend-async" "0.9.0")
               "http-backend-async/h2"
               "uiop"
               "alexandria"
               (:version "rove" "0.15.1"))
  :properties (:cl-repo
               (:ci (:with ("ws-protocol" "dissect" "http-backend-async"
                             "event-backend-libuv" "cl-stack-ssl"
                             "fast-websocket" "http2"
                             "compression-protocol" "compression-backend-chipz"))))
  :serial t
  :pathname "src"
  :components ((:file "package")
               (:file "peers")
               (:file "lisp-server")
               (:file "harness")
               (:file "report"))
  :in-order-to ((test-op (test-op "ws-parity/tests"))))

(defsystem "ws-parity/tests"
  :depends-on ("ws-parity" (:version "rove" "0.15.1") (:version "rove-fixtures" "0.1.2"))
  :pathname "tests"
  :serial t
  :components ((:file "package")
               (:file "lisp-client")
               (:file "foreign-client")
               (:file "h2-client"))
  :perform (test-op (o c)
             (unless (symbol-call :rove :run c)
               (error "ws-parity tests failed"))))
