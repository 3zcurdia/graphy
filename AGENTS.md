# graphy

Ruby gem: a small DSL for building Graphviz diagrams as code. Wraps the `ruby-graphviz` gem.

## Commands

```bash
bundle install              # or bin/setup
bundle exec rake test       # default rake task is :test
bundle exec rake            # same thing
bundle exec rake build      # build .gem into pkg/
```

Single test file:

```bash
bundle exec rake test TEST=test/graphy_test.rb
bundle exec ruby -Itest -Ilib test/graphy_test.rb
```

`bin/console` opens an IRB with the gem loaded (requires `bundle install` first).
`bundle exec ruby examples/example0N.rb` regenerates the example PNGs next to each script.

Release: bump `VERSION` in `lib/graphy/version.rb`, then `bundle exec rake release` (bundler/gem_tasks — tags, pushes, publishes to rubygems.org).

## Verified traps

- **`bundle exec rake test` fails out of the box.** `test/graphy_test.rb:9` is a scaffold placeholder (`assert false`). A red suite is the default state — check the failure list before assuming you broke something. There is only one test file and it asserts nothing useful.
- **Graphviz (`dot`) is a separate system dependency.** `bundle install` does not install it; `write(png: ...)` shells out to `dot` and raises `GraphViz not installed or dot not in PATH`. `brew install graphviz`. Building the graph is pure Ruby, so you can inspect output without `dot` via `Graphy.define('x').diagram.graph.to_s` (prints DOT source).
- **The orientation option is misspelled: `orientation: :horizonal`** (single `l`) — see `lib/graphy/diagram.rb`. `:horizontal` is silently ignored and renders top-to-bottom. The README uses the *correct* spelling, so the README example does not actually render horizontally. Do not "fix" the typo in the lib without also updating `README.md` and `examples/`.
- **The README example raises `NoMethodError`.** `attributes :name` does not exist; the method is `attrs` (`meths` for methods). `Entity` defines `attrs`/`meths` only.
- **`Graphy::Registry` is a process-wide `Singleton`.** Edge de-duplication is global across every diagram built in the same process, keyed by `"<class><name>-><class><name>"`. A second diagram reusing the same node names silently loses its edges, and re-declaring an edge with different options is a no-op. This bites in tests and in a long `bin/console` session.
- **`spec.files` uses `git ls-files`** — new files are not packaged into the gem until they are `git add`ed.

## Architecture

```
Graphy.define(name, options) { ... }   # lib/graphy.rb
  └─ Graphy::Dsl                        # lib/graphy/dsl.rb  — the public DSL surface
       ├─ Graphy::Diagram               # lib/graphy/diagram.rb — thin wrapper over ruby-graphviz GraphViz
       ├─ Graphy::Node                  # lib/graphy/node.rb  — shape: circle
       └─ Graphy::Entity < Node         # lib/graphy/entity.rb — shape: Mrecord (UML-ish)
```

- `Dsl#initialize` `instance_eval`s the block against the `Dsl`; `Node#build` `instance_eval`s nested blocks against the node (that is where `attrs`/`meths` are callable). `Diagram.new` receives the block but ignores it.
- `Node#gnode` memoizes; `find_or_draw` reuses an existing Graphviz node with the same name via `graph.search_node`, so declaring the same name twice is safe (first shape wins).
- `Dsl#namespace` builds a nested `Dsl` with `parent: diagram.graph` (becomes a Graphviz subgraph) and then calls `Diagram#draw_graph` → `graph.add_graph`.
- `Diagram` holds the style defaults (`GRAPH_ATTRIBUTES`, `NODE_ATTRIBUTES`, `EDGE_ATTRIBUTES`); `NODE_ATTRIBUTES` sets the graph-wide default node shape to `Mrecord`.

## DSL behaviour worth knowing

- `entity 'Dog', 'Animal'` draws a blue edge parent → child (`Animal -> Dog`). `Entity#draw_edge` reverses direction relative to `Node#draw_edge`.
- Plain `node`/`step`/`uses` draw self → dependency (`A -> B`).
- `entity 'Dog' { uses 'Friendly' }` resolves the string through `Entity.for`, so the target is drawn as an `Mrecord` entity. `node 'A' { uses 'B' }` resolves through `Node.for`, so the target is a plain circle.
- `attrs` *replaces* the attribute list; `meths` *appends*.
- `write` takes ruby-graphviz options, e.g. `write png: 'out.png'`.

## Misc

- `examples/example00.rb` uses the raw `graphviz/dsl` API, not the Graphy API — it is not a Graphy usage example.
- CI is Travis (`.travis.yml`, Ruby 2.7.1); there are no GitHub Actions workflows.
- `Gemfile.lock` is gitignored; `graphy.gemspec` sets `spec.bindir = 'exe'` while the scripts live in `bin/`, so no executables are published.
