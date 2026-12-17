((comment) @injection.content
  (#set! injection.language "comment"))

(
  (tagged_template
    tag: [
      (identifier) @_tag
      (member_expression property: (property_identifier) @_tag)
    ]
    (#any-of? @_tag "re" "regex")
    template: (template_string
      (string_content) @injection.content))
  (#set! injection.language "regex")
)

(tagged_template
  tag: [
    (identifier) @injection.language
    (member_expression property: (property_identifier) @injection.language)
  ]
  (#any-of? @injection.language "css" "html" "json" "sql")
  template: (template_string
    (string_content) @injection.content))
