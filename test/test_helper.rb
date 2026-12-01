# frozen_string_literal: true

require 'minitest/autorun'
require_relative '../lib/graphy'

# Shared helpers for the test suite.
module GraphyTestHelpers
  # True when the Graphviz binary is on PATH. Tests that render images skip
  # without it, so the suite stays green on machines without Graphviz.
  def dot_installed?
    system('dot', '-V', out: File::NULL, err: File::NULL)
  end

  # ruby-graphviz 1.2.5 (last release 2016) mutates string literals, so Ruby
  # 3.4 emits a chilled-string warning on every graph build and `rake test`
  # (which enables -w) prints hundreds of them. Every file in this project
  # carries # frozen_string_literal: true, so the exact upstream message is
  # filtered here to keep the output readable - warnings raised by this gem's
  # own code still surface. See CHANGELOG "Known issues" (ruby-graphviz has
  # not been exercised on modern Ruby).
  UPSTREAM_FROZEN_STRING_WARNING =
    /ruby-graphviz[\w.:-]*.*literal string will be frozen in the future/

  def self.silence_upstream_warnings!
    return if @upstream_warnings_silenced

    @upstream_warnings_silenced = true
    Warning.singleton_class.prepend(
      Module.new do
        define_method(:warn) do |message, *args, **kwargs|
          next if message.match?(GraphyTestHelpers::UPSTREAM_FROZEN_STRING_WARNING)

          super(message, *args, **kwargs)
        end
      end
    )
  end
end

GraphyTestHelpers.silence_upstream_warnings!
