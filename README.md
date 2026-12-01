# Graphy

[![CI](https://github.com/3zcurdia/graphy/actions/workflows/ci.yml/badge.svg)](https://github.com/3zcurdia/graphy/actions/workflows/ci.yml)
[![Gem Version](https://badge.fury.io/rb/graphy.svg)](https://badge.fury.io/rb/graphy)

DSL to create graph diagrams as code

## Requirements

- Ruby >= 3.2 (the suite runs on 3.2, 3.3, 3.4 and 4.0)
- [Graphviz](https://graphviz.org) with `dot` in your `PATH` — only needed to
  render files with `write`. Building a diagram and inspecting its DOT source
  requires nothing else.

## Installation

Add this line to your application's Gemfile:

```ruby
gem 'graphy'
```

And then execute:

    $ bundle install

Or install it yourself as:

    $ gem install graphy

## Usage

### Module

```ruby
Graphy.define 'Life View' do
  entity 'Friendly'
  namespace "Animal Kingdom" do
    entity 'Animal' do
      attrs :name
    end

    entity 'Dog', 'Animal' do
      attrs :color
      uses 'Friendly'
    end

    entity 'Cat', 'Animal' do
      meths :scratch
    end
  end

  write(png: 'hello.png')
end
```

![example02.png](https://github.com/3zcurdia/graphy/blob/main/examples/example02.rb.png)

Inside an `entity` block, `attrs` **replaces** the attribute list shown in the
record label, while `meths` **appends** `name()` method entries. An `entity`
declared with a parent (`entity 'Dog', 'Animal'`) draws the inheritance arrow
from parent to child; `uses` draws the arrow from the entity towards its
dependency.

### State machine

Pass `orientation: :horizontal` to lay the graph out left to right
(`rankdir=LR`); the default is top to bottom.

```ruby
Graphy.define 'State machine', orientation: :horizontal do
  node 'A'
  node 'B', shape: 'diamond'
  node 'C'
  node 'D', shape: 'egg'

  step 'A', to: 'B'
  step 'B', to: 'C'
  step 'C', to: 'A'
  step 'C', to: 'D'
  step 'D', to: 'C'

  write(png: 'steps.png')
end
```
![example01.png](https://github.com/3zcurdia/graphy/blob/main/examples/example01.rb.png)

## Development

After checking out the repo, run `bin/setup` to install dependencies. Then run
`rake test` to run the suite and `bundle exec rubocop` to lint. You can also
run `bin/console` for an interactive prompt that will allow you to
experiment.

Rendering tests skip themselves when Graphviz is not installed. Install it
(`brew install graphviz` on macOS, or your platform's package manager) to run
the whole suite.

To install this gem onto your local machine, run `bundle exec rake install`. To release a new version, update the version number in `version.rb`, and then run `bundle exec rake release`, which will create a git tag for the version, push git commits and tags, and push the `.gem` file to [rubygems.org](https://rubygems.org).

## Contributing

Bug reports and pull requests are welcome on GitHub at https://github.com/3zcurdia/graphy. This project is intended to be a safe, welcoming space for collaboration, and contributors are expected to adhere to the [code of conduct](https://github.com/3zcurdia/graphy/blob/main/CODE_OF_CONDUCT.md).


## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).

## Code of Conduct

Everyone interacting in the graphy project's codebases, issue trackers, chat rooms and mailing lists is expected to follow the [code of conduct](https://github.com/3zcurdia/graphy/blob/main/CODE_OF_CONDUCT.md).
