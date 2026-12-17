(attribute) @annotation
((comment) @annotation (#match? @annotation "^///"))

(function_declaration
  "export"? @context
  "async"? @context
  "function" @context
  "*"? @context
  name: (_) @name
  body: (block . "{" @open "}" @close .)) @item

(function_signature
  "export"? @context
  "async"? @context
  "function" @context
  "*"? @context
  name: (_) @name) @item

(struct_declaration
  "export"? @context
  "opaque"? @context
  "struct" @context
  name: (_) @name
  body: (field_declaration_list . "{" @open "}" @close .)) @item

(enum_declaration
  "export"? @context
  "enum" @context
  name: (_) @name
  body: (enum_variant_list . "{" @open "}" @close .)) @item

(trait_declaration
  "export"? @context
  "trait" @context
  name: (_) @name
  body: (declaration_list . "{" @open "}" @close .)) @item

(implement_declaration
  "implement" @context
  trait: (_) @name
  "for" @name
  type: (_) @name
  body: (declaration_list . "{" @open "}" @close .)) @item

(extern_block
  "extern" @context
  body: (declaration_list . "{" @open "}" @close .)
  "from" @context
  library: (string) @name) @item

(type_alias_declaration
  "export"? @context
  "type" @context
  name: (_) @name) @item

(distinct_type_declaration
  "export"? @context
  "opaque"? @context
  "distinct" @context
  "type" @context
  name: (_) @name) @item

(test_declaration
  "test" @context
  name: (string) @name
  body: (block . "{" @open "}" @close .)) @item

(source_file
  (variable_declaration
    "export"? @context
    kind: _ @context
    pattern: (_) @name) @item)

(field_declaration_list
  (field_declaration name: (_) @name) @item)

(enum_variant name: (_) @name) @item
