# frozen_string_literal: true

require 'test_helper'

class DiagramTest < Minitest::Test
  def dot_for(**options, &block)
    Graphy.define('Diagram', **options, &block).diagram.graph.to_s
  end

  # --- graph defaults ----------------------------------------------------

  def test_graph_attributes_are_applied
    dot = dot_for

    assert_includes dot, 'ranksep = "0.5"'
    assert_includes dot, 'nodesep = "0.4"'
    assert_includes dot, 'concentrate = "true"'
    assert_includes dot, 'fontname = "Arial BoldMT"'
  end

  def test_node_attributes_default_to_mrecord
    dot = dot_for

    assert_includes dot, 'node[ shape  =  "Mrecord"'
  end

  def test_edge_attributes_are_applied
    dot = dot_for

    assert_includes dot, 'arrowsize  =  "0.9"'
    assert_includes dot, 'labelangle  =  "32"'
  end

  def test_the_label_contains_the_diagram_name
    dot = dot_for

    assert_includes dot, 'label = "Diagram\n\n"'
  end

  # --- orientation (regression for audit A01) -----------------------------

  def test_horizontal_orientation_renders_left_to_right
    dot = dot_for(orientation: :horizontal)

    assert_includes dot, 'rankdir = "LR"'
  end

  def test_default_orientation_renders_top_to_bottom
    dot = dot_for

    assert_includes dot, 'rankdir = "TB"'
  end

  def test_the_misspelled_orientation_no_longer_has_any_effect
    dot = dot_for(orientation: :horizonal)

    assert_includes dot, 'rankdir = "TB"'
  end

  # --- node helpers ------------------------------------------------------

  def test_get_node_returns_nil_for_an_unknown_node
    assert_nil dot_for.then { Graphy.define('D') { node 'A' } }.diagram.get_node('nope')
  end

  def test_node_exists_reflects_the_drawn_nodes
    dsl = Graphy.define('D') { node 'A' }

    assert dsl.diagram.node_exists?('A')
    refute dsl.diagram.node_exists?('B')
  end

  # --- edges are scoped to the diagram (regression for audit A03) ---------

  def test_edges_are_not_shared_between_diagrams
    first = Graphy.define('First') { step 'A', to: 'B' }
    second = Graphy.define('Second') { step 'A', to: 'B' }

    assert_includes first.diagram.graph.to_s, 'A -> B'
    assert_includes second.diagram.graph.to_s, 'A -> B'
  end

  def test_each_diagram_tracks_its_own_edges
    first = Graphy.define('First') { step 'A', to: 'B' }
    second = Graphy.define('Second') { step 'C', to: 'D' }

    assert_equal 1, first.diagram.edges.size
    assert_equal 1, second.diagram.edges.size
    refute_includes first.diagram.graph.to_s, 'C -> D'
    refute_includes second.diagram.graph.to_s, 'A -> B'
  end

  def test_repeated_diagrams_do_not_accumulate_state
    3.times { Graphy.define('Loop') { step 'A', to: 'B' } }

    dsl = Graphy.define('Fresh') { step 'A', to: 'B' }
    assert_equal 1, dsl.diagram.edges.size
    assert_equal 1, dsl.diagram.graph.to_s.scan('A -> B;').size
  end

  # --- writing -----------------------------------------------------------

  def test_write_forwards_options_to_the_diagram
    dsl = Graphy.define('W') {}
    captured = nil
    dsl.diagram.define_singleton_method(:write) { |**opts| captured = opts }

    dsl.write(png: 'out.png', dpi: 96)

    assert_equal({ png: 'out.png', dpi: 96 }, captured)
  end

  include GraphyTestHelpers

  def test_write_renders_a_png_when_graphviz_is_available
    skip 'Graphviz dot is not installed' unless dot_installed?

    require 'tmpdir'
    Dir.mktmpdir do |dir|
      file = File.join(dir, 'out.png')
      dsl = Graphy.define('Write test', orientation: :horizontal) do
        step 'A', to: 'B'
      end

      dsl.write(png: file)

      assert File.exist?(file), "expected #{file} to be written"
      assert_operator File.size(file), :>, 0
    end
  end
end
