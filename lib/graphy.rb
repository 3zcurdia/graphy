# frozen_string_literal: true

require 'graphviz'
require_relative 'graphy/node'
require_relative 'graphy/entity'
require_relative 'graphy/diagram'
require_relative 'graphy/dsl'
require_relative 'graphy/version'

# A small DSL for declaring graph diagrams as code and rendering them with
# Graphviz, built on top of the ruby-graphviz gem.
#
#   Graphy.define('Life View') do
#     entity 'Animal'
#     entity 'Dog', 'Animal'
#     write png: 'life.png'
#   end
module Graphy
  class Error < StandardError; end

  def self.define(name, **, &)
    Dsl.new(name, **, &)
  end
end
