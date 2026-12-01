# frozen_string_literal: true

require 'test_helper'

class GraphyTest < Minitest::Test
  include GraphyTestHelpers

  README = File.expand_path('../README.md', __dir__)

  def test_that_it_has_a_version_number
    refute_nil ::Graphy::VERSION
  end

  def test_version_follows_semver
    assert_match(/\A\d+\.\d+\.\d+\z/, Graphy::VERSION)
  end

  def test_graphy_exposes_an_error_class
    assert_operator Graphy::Error, :<, StandardError
  end

  # --- README as living documentation -------------------------------------
  #
  # Every README example that calls Graphy.define is executed here. This is
  # what catches documentation that has drifted from the real API (the module
  # example used to call a non-existent `attributes` method).

  def readme_examples
    File.read(README)
        .scan(/```ruby\n(.*?)```/m)
        .flatten
        .select { |block| block.include?('Graphy.define') }
        .map { |block| block.lines.grep_v(/\bwrite\b/).join }
  end

  def test_the_readme_documents_runnable_examples
    examples = readme_examples

    assert_operator examples.size, :>=, 2,
                    'expected the README to document at least two runnable examples'
  end

  def test_readme_examples_execute_against_the_real_dsl
    readme_examples.each_with_index do |code, index|
      # Binding#eval runs the code blocks from this repository's own README
      # so that documentation drift fails the build. The source is a tracked
      # file in this project, never untrusted input.
      dsl = TOPLEVEL_BINDING.eval(code, "README.md example #{index + 1}")

      assert_kind_of Graphy::Dsl, dsl,
                     "README example #{index + 1} did not return a Dsl:\n#{code}"
      refute_empty dsl.diagram.graph.to_s
    end
  end

  def test_the_readme_horizontal_option_renders_left_to_right
    example = readme_examples.find { |code| code.include?('orientation: :horizontal') }

    refute_nil example, 'expected a README example using orientation: :horizontal'
    dsl = TOPLEVEL_BINDING.eval(example, 'README.md horizontal example')

    assert_includes dsl.diagram.graph.to_s, 'rankdir = "LR"',
                    'the README documents orientation: :horizontal but it does not render left-to-right'
  end

  # --- end to end ---------------------------------------------------------

  def test_a_full_diagram_builds_without_errors
    dsl = Graphy.define('Life View') do
      entity 'Friendly'
      namespace 'Animal Kingdom' do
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
    end
    dot = dsl.diagram.graph.to_s

    assert_includes dot, 'subgraph "Animal Kingdom" {'
    assert_includes dot, 'Animal -> Dog [color = "blue"]'
    assert_includes dot, 'Animal -> Cat [color = "blue"]'
    assert_includes dot, '{ Dog | color }'
    assert_includes dot, '{ Cat | scratch() }'
    assert_includes dot, '{ Animal | name }'
  end

  def test_a_state_machine_builds_without_errors
    dsl = Graphy.define('State machine', orientation: :horizontal) do
      node 'A'
      node 'B', shape: 'diamond'
      node 'C'

      step 'A', to: 'B'
      step 'B', to: 'C'
      step 'C', to: 'A'
    end
    dot = dsl.diagram.graph.to_s

    assert_includes dot, 'rankdir = "LR"'
    assert_includes dot, 'A -> B;'
    assert_includes dot, 'B -> C;'
    assert_includes dot, 'C -> A;'
    assert_includes dot, 'shape = "diamond"'
  end

  # --- writing ------------------------------------------------------------

  def test_write_renders_png_when_graphviz_is_available
    skip 'Graphviz dot is not installed' unless dot_installed?

    require 'tmpdir'
    Dir.mktmpdir do |dir|
      file = File.join(dir, 'out.png')

      Graphy.define('Write test', orientation: :horizontal) do
        step 'A', to: 'B'
        write png: file
      end

      assert File.exist?(file), "expected #{file} to be written"
      assert_operator File.size(file), :>, 0
    end
  end
end
