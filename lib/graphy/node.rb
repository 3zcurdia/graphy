# frozen_string_literal: true

module Graphy
  # A node in the diagram. `.for` resolves Strings into Node instances and
  # passes through existing Node/Entity objects.
  class Node
    attr_reader :name, :shape, :diagram

    def self.for(node, **params)
      case node
      when Entity, Node then node
      when String then new(**params.merge(name: node))
      else raise Error, "Invalid node: #{node.inspect} (#{node.class})"
      end
    end

    def initialize(**params)
      @name = params[:name].to_s
      @diagram = params[:diagram]
      @shape = params.fetch(:shape, 'circle')
    end

    # Draws the edge self -> dependency, once per diagram.
    def add_dependency(dependency, **options)
      dependency = self.class.for(dependency, diagram: diagram)
      return if diagram.edge_drawn?(self, dependency)

      diagram.track_edge(self, dependency)
      draw_dependency_edge(dependency, **options)
    end
    alias uses add_dependency

    def build(&block)
      instance_eval(&block) if block
      gnode
    end

    def gnode
      @gnode ||= find_or_draw
    end

    def to_s
      "#{self.class}<#{name}>"
    end

    protected

    # Draws self -> dependency. Entity overrides this to draw the inheritance
    # arrow the other way around (parent -> child).
    def draw_dependency_edge(dependency, **options)
      diagram.draw_edge(gnode, dependency.gnode, options)
    end

    private

    def node_params
      { label: label, shape: shape }
    end

    def label
      "#{name}\n"
    end

    def find_or_draw
      return diagram.get_node(name) if diagram.node_exists?(name)

      diagram.draw_node(name, node_params)
    end
  end
end
