(function_declaration body: (block "{" (_)* @function.inside "}")) @function.around
(function_signature) @function.around
(test_declaration body: (block "{" (_)* @function.inside "}")) @function.around

(struct_declaration body: (field_declaration_list "{" (_)* @class.inside "}")) @class.around
(enum_declaration body: (enum_variant_list "{" (_)* @class.inside "}")) @class.around
(trait_declaration body: (declaration_list "{" (_)* @class.inside "}")) @class.around
(implement_declaration body: (declaration_list "{" (_)* @class.inside "}")) @class.around
(extern_block body: (declaration_list "{" (_)* @class.inside "}")) @class.around

(comment)+ @comment.around
