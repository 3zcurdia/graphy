# frozen_string_literal: true

require 'test_helper'

class DslTest < Minitest::Test
  def dot
    @dsl.diagram.graph.to_s
  end

  def setup
    @dsl = Graphy.define('Dsl')
  end

  # --- entry point -------------------------------------------------------

  def test_define_returns_a_dsl
    assert_instance_of Graphy::Dsl, Graphy.define('X')
  end

  def test_define_yields_the_dsl_to_the_block
    yielded = nil
    Graphy.define('X') { yielded = self }

    assert_instance_of Graphy::Dsl, yielded
  end

  def test_define_accepts_options
    dsl = Graphy.define('X', orientation: :horizontal) { node 'A' }

    assert_includes dsl.diagram.graph.to_s, 'rankdir = "LR"'
  end

  def test_define_requires_a_name
    error = assert_raises(Graphy::Error) { Graphy.define(nil) }

    assert_match(/name is required/, error.message)
  end

  def test_define_rejects_a_blank_name
    assert_raises(Graphy::Error) { Graphy.define('   ') }
  end

  def test_the_dsl_exposes_a_read_only_diagram
    dsl = Graphy.define('X')

    assert_respond_to dsl, :diagram
    refute_respond_to dsl, :diagram=
  end

  # --- nodes -------------------------------------------------------------

  def test_node_draws_a_circle_by_default
    @dsl.node 'A'

    assert_includes dot, 'A [label = "A\n", shape = "circle"]'
  end

  def test_component_uses_the_component_shape
    @dsl.component 'C1'

    assert_includes dot, 'C1 [label = "C1\n", shape = "component"]'
  end

  def test_note_uses_the_note_shape
    @dsl.note 'Memo'

    assert_includes dot, 'Memo [label = "Memo\n", shape = "note"]'
  end

  def test_node_accepts_a_custom_shape
    @dsl.node 'Square', shape: 'box'

    assert_includes dot, 'Square [label = "Square\n", shape = "box"]'
  end

  def test_node_block_is_evaluated_against_the_node
    @dsl.node 'A' do
      uses 'B'
    end

    assert_includes dot, 'A -> B;'
  end

  # --- entities ----------------------------------------------------------

  def test_entity_without_a_parent_draws_no_edge
    @dsl.entity 'Solo'

    assert_includes dot, 'Solo [label'
    refute_includes dot, '->'
  end

  def test_entity_with_a_parent_draws_the_inheritance_edge
    @dsl.entity 'Animal'
    @dsl.entity 'Dog', 'Animal'

    assert_includes dot, 'Animal -> Dog [color = "blue"]'
  end

  # --- steps -------------------------------------------------------------

  def test_step_draws_an_edge_between_two_names
    @dsl.node 'A'
    @dsl.node 'B'
    @dsl.step 'A', to: 'B', style: 'dashed'

    assert_includes dot, 'A -> B [style = "dashed"]'
  end

  def test_step_requires_a_destination
    assert_raises(ArgumentError) { @dsl.step 'A' }
  end

  # --- namespaces --------------------------------------------------------

  def test_namespace_creates_a_subgraph
    @dsl.namespace 'Inner' do
      entity 'X'
    end

    assert_includes dot, 'subgraph Inner {'
    assert_includes dot, 'X [label = "{ X  }", shape = "Mrecord"]'
  end

  def test_namespace_edges_stay_inside_the_subgraph
    @dsl.namespace 'Inner' do
      entity 'A'
      entity 'B', 'A'
    end

    inner = dot[/subgraph Inner \{.*?\n\}/m]
    refute_nil inner, 'expected a subgraph block'
    assert_includes inner, 'A -> B [color = "blue"]'
  end
end
