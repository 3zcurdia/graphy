# frozen_string_literal: true

require 'test_helper'

class EntityTest < Minitest::Test
  def setup
    @dsl = Graphy.define('Entities')
  end

  def dot
    @dsl.diagram.graph.to_s
  end

  # --- construction ------------------------------------------------------

  def test_entities_default_to_the_mrecord_shape
    @dsl.entity 'Animal'

    assert_includes dot, 'Animal [label = "{ Animal  }", shape = "Mrecord"]'
  end

  def test_to_s_uses_the_entity_class_name
    assert_equal 'Graphy::Entity<Dog>', Graphy::Entity.new(name: 'Dog').to_s
  end

  # --- record label ------------------------------------------------------

  def test_attrs_renders_the_attribute_list
    @dsl.entity 'Animal' do
      attrs :name, :age
    end

    assert_includes dot, '{ Animal | name\nage }'
  end

  def test_meths_renders_method_entries_with_parentheses
    @dsl.entity 'Cat' do
      meths :scratch, :purr
    end

    assert_includes dot, '{ Cat | scratch()\npurr() }'
  end

  def test_meths_appends_when_called_more_than_once
    @dsl.entity 'Cat' do
      meths :purr
      meths :meow
    end

    assert_includes dot, '{ Cat | purr()\nmeow() }'
  end

  # Documented asymmetry: attrs replaces, meths appends (audit A11).
  def test_attrs_replaces_earlier_meths_entries
    @dsl.entity 'Cat' do
      meths :scratch
      attrs :whiskers
    end

    assert_includes dot, '{ Cat | whiskers }'
    refute_includes dot, 'scratch()'
  end

  def test_entity_without_attributes_renders_an_empty_record_section
    @dsl.entity 'Animal'

    assert_includes dot, '{ Animal  }'
  end

  # --- edges -------------------------------------------------------------

  def test_parent_child_edge_is_drawn_from_parent_to_child
    @dsl.entity 'Animal'
    @dsl.entity 'Dog', 'Animal'

    assert_includes dot, 'Animal -> Dog [color = "blue"]'
  end

  def test_uses_inside_an_entity_draws_dependency_then_entity
    @dsl.entity 'Dog' do
      uses 'Friendly'
    end

    assert_includes dot, 'Friendly -> Dog'
  end

  def test_uses_inside_an_entity_creates_an_mrecord_node
    @dsl.entity 'Dog' do
      uses 'Friendly'
    end

    assert_includes dot, 'Friendly [label = "{ Friendly  }", shape = "Mrecord"]'
  end

  def test_uses_inside_a_plain_node_creates_a_circle_node
    @dsl.node 'A' do
      uses 'B'
    end

    assert_includes dot, 'B [label = "B\n", shape = "circle"]'
    assert_includes dot, 'A -> B'
  end

  def test_sibling_entities_get_their_own_edges
    @dsl.entity 'Animal'
    @dsl.entity 'Dog', 'Animal'
    @dsl.entity 'Cat', 'Animal'

    assert_includes dot, 'Animal -> Dog [color = "blue"]'
    assert_includes dot, 'Animal -> Cat [color = "blue"]'
  end
end
