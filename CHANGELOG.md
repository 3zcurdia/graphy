# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.2.0] - Unreleased

### Breaking changes

- `orientation: :horizontal` is now the only accepted spelling of the horizontal
  layout option. The misspelled `:horizonal` is gone and has no effect.
- Edge de-duplication is now scoped to each diagram instead of a process-wide
  singleton. `Graphy::Registry` was removed; building several diagrams in one
  process no longer loses edges between them.
- Public DSL entry points use keyword arguments
  (`Graphy.define(name, **options)`). Passing an explicit options Hash
  positionally is no longer supported.
- `Node`, `Entity` and `Dsl` expose readers instead of accessors: `name`,
  `shape` and `diagram` can no longer be reassigned after creation.
- `Graphy.define` requires a non-blank name, and invalid node input raises
  `Graphy::Error` instead of a bare `RuntimeError`.

### Fixed

- `orientation: :horizontal` from the README now renders left-to-right
  (`rankdir=LR`). It was silently ignored because of an internal misspelling.
- The README module example called a non-existent `attributes` API; the
  documented method is `attrs`.

### Added

- Full Minitest suite covering the DSL, `Node`, `Entity`, `Diagram`,
  integration with both README examples, and regression tests for the
  orientation and cross-diagram edge bugs.
- GitHub Actions CI (Ruby 3.3 / 3.4 / 4.0 / head plus a RuboCop job),
  replacing the defunct Travis CI configuration.
- RuboCop as a development dependency with a project configuration.
- `CHANGELOG.md`, plus `changelog_uri`, `bug_tracker_uri` and
  `rubygems_mfa_required` gem metadata.

### Changed

- Minimum supported Ruby is 3.3 (`required_ruby_version >= 3.3.0`). Ruby 3.2
  reached end of life in March 2026, and `parallel` 2.x — a RuboCop
  dependency — already requires Ruby >= 3.3.
- Gem file list is explicit (`Dir[...]`) instead of `git ls-files`, and the
  dead `bindir`/`executables` entries were removed.
- Development dependencies live in the Gemfile only: `rake ~> 13.0`,
  `minitest ~> 5.27`, `rubocop ~> 1.75`. `Gemfile.lock` is committed so CI
  builds are reproducible.
- Internal requires use `require_relative`, and every file carries
  `# frozen_string_literal: true`.

### Known issues

- `ruby-graphviz` 1.2.5 (last released 2016) mutates string literals, so
  Ruby 3.4+ prints `literal string will be frozen in the future` warnings
  when it builds a graph. `rake test` runs with warnings enabled, so
  `test/test_helper.rb` filters that exact upstream message by gem path;
  warnings from this project's own files are unaffected. If Ruby ever makes
  frozen string literals the default, this dependency will need a patch or a
  replacement — tracked as the main remaining risk for future Ruby releases.
