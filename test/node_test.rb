# frozen_string_literal: true

require 'test_helper'

class NodeTest < Minitest::Test
  def setup
    @dsl = Graphy.define('Nodes')
  end

  # --- Node.for ----------------------------------------------------------

  def test_for_passes_through_an_existing_node
    node = Graphy::Node.new(name: 'A', diagram: @dsl.diagram)

    assert_same node, Graphy::Node.for(node)
  end

  def test_for_passes_through_an_existing_entity
    entity = Graphy::Entity.new(name: 'E', diagram: @dsl.diagram)

    assert_same entity, Graphy::Node.for(entity)
  end

  def test_for_builds_a_node_from_a_string
    node = Graphy::Node.for('A', diagram: @dsl.diagram)

    assert_instance_of Graphy::Node, node
    assert_equal 'A', node.name
    assert_equal 'circle', node.shape
    assert_same @dsl.diagram, node.diagram
  end

  def test_for_rejects_other_types_with_a_graphy_error
    error = assert_raises(Graphy::Error) { Graphy::Node.for(42) }

    assert_match(/Invalid node/, error.message)
    assert_match(/42/, error.message)
    assert_match(/Integer/, error.message)
  end

  # --- construction ------------------------------------------------------

  def test_shape_defaults_to_circle
    assert_equal 'circle', Graphy::Node.new(name: 'A').shape
  end

  def test_name_is_stringified
    assert_equal '12', Graphy::Node.new(name: 12).name
  end

  def test_build_returns_the_graphviz_node
    gnode = @dsl.node 'A'

    assert_instance_of GraphViz::Node, gnode
    assert_equal 'A', gnode.id
  end

  def test_build_evaluates_the_block_against_the_node
    # The block runs against the Node (instance_eval), so capture what it
    # sees and assert from outside the block.
    seen_name = seen_shape = nil
    @dsl.node 'A' do
      seen_name = name
      seen_shape = shape
    end

    assert_equal 'A', seen_name
    assert_equal 'circle', seen_shape
  end

  def test_to_s_identifies_the_class_and_name
    node = Graphy::Node.new(name: 'A')

    assert_equal 'Graphy::Node<A>', node.to_s
    assert_equal 'Graphy::Entity<E>', Graphy::Entity.new(name: 'E').to_s
  end

  # --- drawing -----------------------------------------------------------

  def test_add_dependency_draws_the_edge
    @dsl.node 'A'
    @dsl.node 'B'
    @dsl.step 'A', to: 'B'

    assert_includes @dsl.diagram.graph.to_s, 'A -> B;'
  end

  def test_uses_is_an_alias_of_add_dependency
    assert Graphy::Node.method_defined?(:uses)
    assert_equal :add_dependency,
                 Graphy::Node.instance_method(:uses).original_name
  end

  def test_uses_draws_the_same_edge_as_add_dependency
    node = Graphy::Node.for('A', diagram: @dsl.diagram)
    node.uses('B')

    assert_includes @dsl.diagram.graph.to_s, 'A -> B;'
  end

  def test_duplicate_dependencies_are_drawn_only_once
    @dsl.node 'A'
    @dsl.node 'B'
    3.times { @dsl.step 'A', to: 'B' }

    assert_equal 1, @dsl.diagram.graph.to_s.scan('A -> B;').size
    assert_equal 1, @dsl.diagram.edges.size
  end

  def test_reversing_an_edge_does_not_reuse_the_forward_one
    @dsl.node 'A'
    @dsl.node 'B'
    @dsl.step 'A', to: 'B'
    @dsl.step 'B', to: 'A'

    assert_equal 2, @dsl.diagram.edges.size
    assert_includes @dsl.diagram.graph.to_s, 'A -> B;'
    assert_includes @dsl.diagram.graph.to_s, 'B -> A;'
  end

  def test_declaring_the_same_node_twice_keeps_the_first_shape
    @dsl.node 'A', shape: 'box'
    @dsl.node 'A', shape: 'egg'
    dot = @dsl.diagram.graph.to_s

    assert_equal 1, dot.scan('A [label').size
    assert_includes dot, 'shape = "box"'
    refute_includes dot, 'shape = "egg"'
  end

  def test_the_drawn_graphviz_node_is_reused_for_the_same_name
    first = @dsl.node 'A'
    second = @dsl.node 'A'

    assert_same first, second
    assert_same first, @dsl.diagram.get_node('A')
  end

  def test_label_contains_the_node_name
    @dsl.node 'A'

    assert_includes @dsl.diagram.graph.to_s, 'A [label = "A\n"'
  end

  def test_custom_shape_is_rendered
    @dsl.node 'Square', shape: 'box'

    assert_includes @dsl.diagram.graph.to_s, 'shape = "box"'
  end
end
