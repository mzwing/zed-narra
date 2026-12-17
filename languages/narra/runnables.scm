(
  (test_declaration
    "test" @run
    name: (string
      (string_content)? @narra_test_name))
  (#set! tag narra-test)
)

(
  (function_declaration
    "export"
    "function"
    name: (identifier) @run @_name
    (#eq? @_name "run"))
  (#set! tag narra-run)
)
