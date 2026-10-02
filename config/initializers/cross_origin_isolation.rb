# Cross-origin isolation for WASM threads/SharedArrayBuffer (plan KTD-4, R15).
# `credentialless` (not `require-corp`) so the Vite dev server's cross-port
# assets load without per-resource CORP headers. Supported in Chrome 96+ and
# Firefox 119+; Safari is demo-grade for this app.
isolation = {
  "Cross-Origin-Opener-Policy" => "same-origin",
  "Cross-Origin-Embedder-Policy" => "credentialless"
}

Rails.application.config.action_dispatch.default_headers.merge!(isolation)

# What public/ serves does not pass through default_headers, and in production
# that is the whole Vite bundle. An isolated page may only start a worker whose
# script names the embedder policy itself: without it the browser refuses the
# render workers, and every sound is rendered on the page's own thread instead.
Rails.application.config.public_file_server.headers =
  Rails.application.config.public_file_server.headers.to_h.merge(isolation.transform_keys(&:downcase))
