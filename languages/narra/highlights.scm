(identifier) @variable
["(" ")" "[" "]" "{" "}" "#["] @punctuation.bracket
["," "." ";" ":"] @punctuation.delimiter
["=" "+=" "-=" "*=" "/=" "%=" "&=" "|=" "^=" "<<=" ">>=" "++" "--" "=>" "..." "?" "||" "&&" "==" "!=" "<" "<=" ">" ">=" "|" "^" "&" "<<" ">>" "+" "-" "*" "/" "%" "!" "~"] @operator
(ternary_expression ":" @operator)
["function" "export" "import" "from" "as" "const" "let" "if" "else" "while" "for" "of" "return" "break" "continue" "struct" "enum" "match" "mutable" "uses" "test" "is" "trait" "implement" "implements" "derives" "yield" "async" "await" "type" "opaque" "distinct" "extern" "unsafe" "typeof" "effect" "escaping" "requires" "ensures"] @keyword
((identifier) @constructor (#match? @constructor "^[A-Z]"))
((identifier) @constant (#match? @constant "^[A-Z][A-Z0-9_]+$"))
(type_identifier) @type
[(type_parameter name: (identifier) @type) (effect_parameter name: (identifier) @type)]
((type_identifier) @type.builtin (#any-of? @type.builtin "int" "bool" "char" "string" "void" "never" "f32" "f64" "i8" "i16" "i32" "i64" "u8" "u16" "u32" "u64" "usize" "isize"))
[(field_identifier) (property_identifier)] @property
[(function_declaration name: (_) @function) (function_signature name: (_) @function)]
(call_expression function: [(identifier) @function (member_expression property: (_) @function)])
(tagged_template tag: [(identifier) @function (member_expression property: (_) @function)])
(enum_variant name: (identifier) @variant)
[(parameter name: (identifier) @variable.parameter) (arrow_parameter name: (identifier) @variable.parameter)]
(label) @label
(attribute "@" @attribute name: (_) @attribute)
[(string) (template_string) (char)] @string
(escape_sequence) @string.escape
(template_substitution "${" @punctuation.special "}" @punctuation.special)
[(integer) (float)] @number
[(true) (false)] @boolean
((identifier) @constant.builtin (#eq? @constant.builtin "None"))
(comment) @comment
((comment) @comment.doc (#match? @comment.doc "^///"))
