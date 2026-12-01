# frozen_string_literal: true

module Graphy
  # The public DSL surface. The block is instance_eval'd against the Dsl.
  class Dsl
    attr_reader :diagram

    def initialize(name, **, &block)
      raise Error, 'Diagram name is required' if name.nil? || name.to_s.strip.empty?

      @diagram = Diagram.new(name, **)
      instance_eval(&block) if block
    end

    def namespace(name, &)
      diagram.draw_graph(Dsl.new(name, parent: diagram.graph, &).diagram)
    end

    def component(name, &)
      node(name, shape: 'component', &)
    end

    def note(name, &)
      node(name, shape: 'note', &)
    end

    def node(name, shape: nil, &)
      options = { diagram: diagram }
      options[:shape] = shape if shape
      Node.for(name, **options).build(&)
    end

    def entity(name, parent = nil, &)
      entity = Entity.new(name: name, diagram: diagram)
      entity.build(&)
      entity.add_dependency(parent, color: 'blue') if parent
    end

    def step(from, to:, **)
      Node.for(from, diagram: diagram).add_dependency(to, **)
    end

    def write(**)
      diagram.write(**)
    end
  end
end
