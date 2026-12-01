# frozen_string_literal: true

module Graphy
  # Thin wrapper around a GraphViz graph.
  class Diagram
    attr_reader :graph, :edges

    GRAPH_ATTRIBUTES = {
      ranksep: 0.5,
      nodesep: 0.4,
      pad: '0.4,0.4',
      margin: '0,0',
      concentrate: true,
      labelloc: :t,
      fontsize: 14,
      fontname: 'Arial BoldMT',
      splines: 'spline'
    }.freeze

    NODE_ATTRIBUTES = {
      shape: 'Mrecord',
      fontsize: 12,
      fontname: 'ArialMT',
      margin: '0.07,0.05',
      penwidth: 1.0
    }.freeze

    EDGE_ATTRIBUTES = {
      fontname: 'ArialMT',
      fontsize: 10,
      arrowsize: 0.9,
      penwidth: 1.0,
      labelangle: 32,
      labeldistance: 1.8
    }.freeze

    def initialize(name, **options)
      graph_opts = { parent: options[:parent], type: options[:parent]&.type }.compact
      @graph = GraphViz.new(name, **graph_opts)
      @edges = {}

      apply_default_attributes!
      @graph[:rankdir] = options[:orientation] == :horizontal ? :LR : :TB
      @graph[:label] = "#{name}\\n\\n"
    end

    def get_node(name)
      graph.search_node(name)
    end

    def node_exists?(name)
      !!get_node(name)
    end

    def draw_node(name, options = {})
      graph.add_nodes(name, options)
    end

    # NOTE: `options` stays positional here on purpose - it is forwarded
    # verbatim into ruby-graphviz's positional-hash API.
    def draw_edge(from, to, options)
      graph.add_edges(from, to, options)
    end

    def draw_graph(diagram)
      graph.add_graph(diagram.graph)
    end

    def write(**options)
      graph.output(options)
    end

    # Per-diagram edge bookkeeping (replaces the former process-wide
    # Graphy::Registry singleton). Keys are `Node#to_s` pairs, matching the
    # old registry's semantics but scoped to this diagram.
    def edge_drawn?(source, target)
      edges.key?(edge_key(source, target))
    end

    def track_edge(source, target)
      edges[edge_key(source, target)] = true
    end

    private

    def apply_default_attributes!
      GRAPH_ATTRIBUTES.each { |attribute, value| @graph[attribute] = value }
      NODE_ATTRIBUTES.each { |attribute, value| @graph.node[attribute] = value }
      EDGE_ATTRIBUTES.each { |attribute, value| @graph.edge[attribute] = value }
    end

    def edge_key(source, target)
      "#{source}->#{target}"
    end
  end
end
