# frozen_string_literal: true

require 'bundler/setup'
require 'graphy'

Graphy.define 'Life View' do
  entity 'Animal' do
    attrs :name, :other
  end

  entity 'Dog', 'Animal' do
    attrs :color
    uses 'Friendly'
  end

  entity 'Cat', 'Animal' do
    meths :scratch
  end

  write png: "#{$PROGRAM_NAME}.png"
end
