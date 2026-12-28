# tree-sitter-logos

Tree-sitter grammar and editor highlighting support for authored Logos
`.logos` files.

The grammar reads Logos as logos-zero does: a protos structure whose meaning
comes from position. It names the structural forms and leaves the meaning to
position, so the sweet form, the canonical form, every root, and the `Type`
root the skills write all parse.

- `headed`: a symbol, optional angle constraints, a separator (`.`, `!` or
  `:`), and a body; `a.b.c` chains to the right
- `rooted`: a separator `:` with no head before it, and a body, as an import
  from a crate opens, `:flow_logos:message:Type`
- `applied`: a symbol with angle constraints and no separator, `Vector<Lock>`
- `braced`, `bracketed`, `angled`: `{ }`, `[ ]`, `< >`
- `string` in guillemets and `meaning` in balanced parentheses, both opaque
- `symbol`, and a `comment` from `;` to the end of the line

## Local Checks

```sh
nix build
nix flake check
```

The flake builds `tree-sitter-logos.wasm` through a Nix-native WASI toolchain.
It does not use tree-sitter's downloaded upstream wasi-sdk. The check path
regenerates the parser, runs tree-sitter corpus/highlight tests, parses every
fixture and self-description of the pinned logos-zero and `test/fixtures`,
byte-compiles the Emacs mode, and checks that
the WASM artifact is a WebAssembly module.

```sh
nix build .#default
ls -l result/tree-sitter-logos.wasm
```

## Editor Support

- `queries/highlights.scm`, `queries/locals.scm`, and `queries/folds.scm` are
  the canonical tree-sitter query files.
- `editors/emacs/logos-ts-mode.el` provides an Emacs 29+ tree-sitter major
  mode: the root, import paths, capabilities, declaration heads, intrinsics
  and constants each take their own face.
- `editors/vscodium/` contains a VSCodium language-registration extension and
  `tree-sitter-vscode` settings for semantic-token highlighting.
