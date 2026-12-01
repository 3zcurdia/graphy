# frozen_string_literal: true

require 'graphviz'
require_relative 'graphy/node'
require_relative 'graphy/entity'
require_relative 'graphy/diagram'
require_relative 'graphy/dsl'
require_relative 'graphy/version'

module Graphy
  class Error < StandardError; end

  def self.define(name, **options, &block)
    Dsl.new(name, **options, &block)
  end
end
