# frozen_string_literal: true

module Graphy
  # UML-ish record node. Entities draw the inheritance arrow reversed:
  # parent -> child.
  class Entity < Node
    def initialize(**params)
      super(**params.merge(shape: 'Mrecord'))
      @attributes = []
    end

    # Replaces the attribute list shown in the record label.
    def attrs(*values)
      @attributes = values
    end

    # Appends method entries ("name()") to the record label.
    def meths(*values)
      @attributes.concat(values.map { |value| "#{value}()" })
    end

    protected

    # Inheritance edge: parent -> child (reversed from Node#draw_dependency_edge).
    def draw_dependency_edge(dependency, **options)
      diagram.draw_edge(dependency.gnode, gnode, options)
    end

    def label
      "{ #{name} #{attributes_label} }"
    end

    private

    def attributes_label
      return '' if @attributes.empty?

      "| #{@attributes.join("\n")}"
    end
  end
end
