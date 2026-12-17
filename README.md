# zed-narra

[Zed](https://zed.dev) extension for [Narra](https://github.com/lxsmnsyc/narra) (`.nra`), providing Tree-sitter queries (`languages/narra/`) via [tree-sitter-narra](https://github.com/mzwing/tree-sitter-narra) and language server support via `narrac lsp`.

## Usage

`narrac` must be on `PATH`, or configured under `lsp.narrac.binary` (along with `initialization_options` and `settings`) in Zed's `settings.json`.

To install locally as a dev extension (requires Rust via `rustup`), run `zed: install dev extension` in Zed and select this directory.

## Development

```sh
devenv shell                                              # enter the dev shell
cargo test --locked                                       # run unit tests
cargo build --release --target wasm32-wasip2 --locked     # build the extension wasm
lint                                                      # format, lint, and check queries
```

## Credits

- [Narra](https://github.com/lxsmnsyc/narra)
- [tree-sitter-narra](https://github.com/mzwing/tree-sitter-narra)

## License

[MIT](LICENSE)
