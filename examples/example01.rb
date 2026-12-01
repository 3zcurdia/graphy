# frozen_string_literal: true

require 'bundler/setup'
require 'graphy'

Graphy.define 'State machine', orientation: :horizontal do
  node 'A'
  node 'B', shape: 'diamond'
  node 'C'
  node 'D', shape: 'egg'

  step 'A', to: 'B'
  step 'B', to: 'C'
  step 'C', to: 'A'
  step 'C', to: 'D'
  step 'D', to: 'C'

  write png: "#{$PROGRAM_NAME}.png"
end
