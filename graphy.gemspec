# frozen_string_literal: true

require_relative 'lib/graphy/version'

Gem::Specification.new do |spec|
  spec.name          = 'graphy'
  spec.version       = Graphy::VERSION
  spec.authors       = ['Luis Ezcurdia Razo']
  spec.email         = ['ing.ezcurdia@gmail.com']

  spec.summary       = 'Create diagrams as code.'
  spec.description   = 'A small DSL on top of ruby-graphviz to declare graph ' \
                       'diagrams as code and render them with Graphviz.'
  spec.homepage      = 'https://github.com/3zcurdia/graphy'
  spec.license       = 'MIT'
  spec.required_ruby_version = '>= 3.2.0'

  spec.metadata['homepage_uri'] = spec.homepage
  spec.metadata['source_code_uri'] = 'https://github.com/3zcurdia/graphy'
  spec.metadata['changelog_uri'] = 'https://github.com/3zcurdia/graphy/blob/main/CHANGELOG.md'
  spec.metadata['bug_tracker_uri'] = 'https://github.com/3zcurdia/graphy/issues'
  spec.metadata['rubygems_mfa_required'] = 'true'
  # Uncomment and set only if you push to a private gem server:
  # spec.metadata['allowed_push_host'] = 'https://example.com'

  # Explicit file list instead of `git ls-files`: the gem packages the same
  # way whether it is built from a checkout or from an export/tarball.
  spec.files = Dir[
    'lib/**/*.rb',
    'CHANGELOG.md',
    'CODE_OF_CONDUCT.md',
    'LICENSE.txt',
    'README.md'
  ]
  spec.require_paths = ['lib']

  spec.add_dependency 'ruby-graphviz', '~> 1.2.0'
end
