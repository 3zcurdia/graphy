# graphy

Ruby gem: a small DSL for building Graphviz diagrams as code. Wraps the `ruby-graphviz` gem.

Requires Ruby >= 3.2 (tested on 3.2, 3.3, 3.4, 4.0).

## Commands

```bash
bundle install              # or bin/setup
bundle exec rake test       # default rake task is :test
bundle exec rake            # same thing
bundle exec rubocop         # lint, must stay clean (CI runs it)
bundle exec rake build      # build .gem into pkg/
```

Single test file:

```bash
bundle exec rake test TEST=test/graphy_test.rb
bundle exec ruby -Itest -Ilib test/graphy_test.rb
```

`bin/console` opens an IRB with the gem loaded (requires `bundle install` first).
`bundle exec ruby examples/example0N.rb` regenerates the example PNGs next to each script (example01–example03).

Release: bump `VERSION` in `lib/graphy/version.rb`, then `bundle exec rake release` (bundler/gem_tasks — tags, pushes, publishes to rubygems.org; the gemspec sets `rubygems_mfa_required`, so the RubyGems account needs MFA).

## Verified traps

- **Graphviz (`dot`) is a separate system dependency.** `bundle install` does not install it; `write(png: ...)` shells out to `dot` and raises `GraphViz not installed or dot not in PATH`. `brew install graphviz`. Building the graph is pure Ruby, so you can inspect output without `dot` via `Graphy.define('x').diagram.graph.to_s` (prints DOT source). Tests that render images skip themselves when `dot` is missing (`GraphyTestHelpers#dot_installed?`), so the suite is green either way.
- **`orientation: :horizonal` is ignored.** The old misspelling was fixed in 0.2.0; `:horizontal` is now the only accepted spelling and the misspelled one renders top-to-bottom (deliberately breaking). `README.md` and `examples/example01.rb` both use `:horizontal`, and `test/graphy_test.rb` executes the README examples, so a regression fails the suite.
- **`ruby-graphviz` emits chilled-string warnings on Ruby 3.4+.** The gem (last release 2016) mutates string literals, so `rake test` (which enables `-w`) prints hundreds of `literal string will be frozen in the future` warnings. `test/test_helper.rb` filters that exact upstream message by path; warnings from this project's own files still surface. If you see warnings from `lib/`, they are real.
- **`Binding#eval`, not `Kernel#eval`.** The README-as-tests runner uses `TOPLEVEL_BINDING.eval(code, file)`. It avoids `Security/Eval` without a cop-suppression comment.
- **RuboCop 1.93 wants `# rubocop:disable-next`, not `disable-next-line`.** The `-line` suffix is rejected as a malformed directive in this version.

## Architecture

```
Graphy.define(name, **options) { ... }   # lib/graphy.rb
  └─ Graphy::Dsl                        # lib/graphy/dsl.rb  — the public DSL surface
       ├─ Graphy::Diagram               # lib/graphy/diagram.rb — thin wrapper over ruby-graphviz GraphViz
       ├─ Graphy::Node                  # lib/graphy/node.rb  — shape: circle
       └─ Graphy::Entity < Node         # lib/graphy/entity.rb — shape: Mrecord (UML-ish)
```

- `Dsl#initialize` `instance_eval`s the block against the `Dsl`; `Node#build` `instance_eval`s nested blocks against the node (that is where `attrs`/`meths` are callable). Nothing passes a block to `Diagram.new`.
- Edge de-duplication is **per diagram**: `Diagram#edge_drawn?` / `Diagram#track_edge`, keyed by `Node#to_s` pairs. The former process-wide `Graphy::Registry` singleton was removed in 0.2.0, so several diagrams in one process (or one `bin/console` session) no longer steal each other's edges, and tests need no reset hooks.
- `Node#gnode` memoizes; `find_or_draw` reuses an existing Graphviz node with the same name via `graph.search_node`, so declaring the same name twice is safe (first shape wins).
- `Dsl#namespace` builds a nested `Dsl` with `parent: diagram.graph` (becomes a Graphviz subgraph) and then calls `Diagram#draw_graph` → `graph.add_graph`.
- `Diagram` holds the style defaults (`GRAPH_ATTRIBUTES`, `NODE_ATTRIBUTES`, `EDGE_ATTRIBUTES`, all frozen); `NODE_ATTRIBUTES` sets the graph-wide default node shape to `Mrecord`.
- Every Ruby file carries `# frozen_string_literal: true`.

## DSL behaviour worth knowing

- `entity 'Dog', 'Animal'` draws a blue edge parent → child (`Animal -> Dog`). `Entity#draw_dependency_edge` reverses direction relative to `Node#draw_dependency_edge` (the hook is named for the *node's* perspective; entities flip it).
- Plain `node`/`step`/`uses` draw self → dependency (`A -> B`).
- `entity 'Dog' { uses 'Friendly' }` resolves the string through `Entity.for`, so the target is drawn as an `Mrecord` entity. `node 'A' { uses 'B' }` resolves through `Node.for`, so the target is a plain circle.
- `attrs` *replaces* the attribute list; `meths` *appends*.
- `write` takes ruby-graphviz options, e.g. `write png: 'out.png'`.
- Invalid node input and a missing/blank diagram name raise `Graphy::Error`.

## Misc

- CI is GitHub Actions (`.github/workflows/ci.yml`): a Ruby 3.2/3.3/3.4/4.0/head test matrix plus a RuboCop job; `ruby-head` is allowed to fail. Dependabot updates bundler and actions monthly.
- `Gemfile.lock` is **committed** (platforms: `ruby`, `arm64-darwin-23`, `x86_64-linux`) so `ruby/setup-ruby`'s `bundler-cache` works and builds are reproducible. Development dependencies live in the `Gemfile`, never the gemspec.
- `graphy.gemspec` lists files with `Dir[...]` (no `git ls-files` dependency at build time) and ships no executables, so `bin/` holds dev-only scripts.
