# frozen_string_literal: true

require_relative '../test_helper'
require 'yaml'

class CiMatrixTest < ActiveSupport::TestCase
  ROOT = File.expand_path('../..', __dir__)

  # Rails 8 and the locked nokogiri need Ruby >= 3.2
  EXPECTED_SKIPS = [
    ["3.1", "./Gemfile"],
    ["3.1", "./gemfiles/activerecord_8_0.gemfile"]
  ].freeze

  should "skip only the Ruby and Gemfile pairs that Ruby 3.1 cannot install" do
    jobs = YAML.load_file(File.join(ROOT, '.github/workflows/ruby-test-matrix.yml')).fetch('jobs')
    matrix = jobs.fetch('tests').fetch('strategy').fetch('matrix')
    skips = matrix.fetch('exclude').map { |pair| pair.values_at('ruby', 'gemfile') }

    assert_equal ["3.1", "3.2", "3.3", "3.4"], matrix.fetch('ruby')
    assert_equal EXPECTED_SKIPS, skips
    assert_equal ['tests'], jobs.fetch('build_success').fetch('needs')
  end
end
