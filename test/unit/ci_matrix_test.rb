# frozen_string_literal: true

require_relative '../test_helper'
require 'json'
require 'yaml'

class CiMatrixTest < ActiveSupport::TestCase
  ROOT = File.expand_path('../..', __dir__)
  SHARED_WORKFLOW = 'Invoca/ruby-test-matrix-workflow/.github/workflows/ruby-test-matrix.yml@32984e861e0f3e3c4a717140c369ae8dea4bbe01'

  should "run the shared test matrix at the pinned commit, with no local copy" do
    assert_equal SHARED_WORKFLOW, tests_job['uses']
    assert_not File.exist?(File.join(ROOT, '.github/workflows/ruby-test-matrix.yml'))
  end

  # Rails 8 and the locked nokogiri need Ruby >= 3.2
  should "test Ruby 3.2, 3.3 and 3.4 only" do
    assert_equal [3.2, 3.3, 3.4], JSON.parse(tests_job.fetch('with').fetch('ruby-versions'))
  end

  private

  def tests_job
    YAML.load_file(File.join(ROOT, '.github/workflows/pipeline.yml')).fetch('jobs').fetch('tests')
  end
end
