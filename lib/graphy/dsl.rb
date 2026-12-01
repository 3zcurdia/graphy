# frozen_string_literal: true

module Graphy
  # The public DSL surface. The block is instance_eval'd against the Dsl.
  class Dsl
    attr_reader :diagram

    def initialize(name, **options, &block)
      raise Error, 'Diagram name is required' if name.nil? || name.to_s.strip.empty?

      @diagram = Diagram.new(name, **options)
      instance_eval(&block) if block
    end

    def namespace(name, &block)
      diagram.draw_graph(Dsl.new(name, parent: diagram.graph, &block).diagram)
    end

    def component(name, &block)
      node(name, shape: 'component', &block)
    end

    def note(name, &block)
      node(name, shape: 'note', &block)
    end

    def node(name, shape: nil, &block)
      options = { diagram: diagram }
      options[:shape] = shape if shape
      Node.for(name, **options).build(&block)
    end

    def entity(name, parent = nil, &block)
      entity = Entity.new(name: name, diagram: diagram)
      entity.build(&block)
      entity.add_dependency(parent, color: 'blue') if parent
    end

    def step(from, to:, **options)
      Node.for(from, diagram: diagram).add_dependency(to, **options)
    end

    def write(**options)
      diagram.write(**options)
    end
  end
end
