require_relative 'lib/cuts/version'

Gem::Specification.new do |s|
  s.name        = 'cuts'
  s.version     = Cut::VERSION
  s.summary     = 'Cut-based AOP for Ruby'
  s.description = 'Cuts are transparent subclasses, the basis of cut-based AOP ' \
                  '(Aspect Oriented Programming), and the idea from which Ruby ' \
                  'got Module#prepend. This is a pure-Ruby implementation, ' \
                  'built on prepend.'

  s.authors  = ['Trans', 'Peter Vanbroekhoven']
  s.email    = ['transfire@gmail.com']
  s.homepage = 'https://github.com/rubyworks/cuts'
  s.license  = 'BSD-2-Clause'

  s.metadata = {
    'source_code_uri'   => 'https://github.com/rubyworks/cuts',
    'bug_tracker_uri'   => 'https://github.com/rubyworks/cuts/issues',
    'changelog_uri'     => 'https://github.com/rubyworks/cuts/blob/master/HISTORY.rdoc',
    'documentation_uri' => 'https://rubydoc.info/gems/cuts'
  }

  s.required_ruby_version = '>= 3.1'

  s.files         = Dir['lib/**/*.rb', 'demo/**/*', 'README.rdoc', 'HISTORY.rdoc', 'NOTICE.rdoc', 'RCR.textile']
  s.require_paths = ['lib']

  s.add_development_dependency 'rake', '>= 13'
  s.add_development_dependency 'rubytest', '>= 0.11.1'
  s.add_development_dependency 'spectrum', '>= 0.2'
  s.add_development_dependency 'qed', '>= 3.0'
  s.add_development_dependency 'ae', '>= 1.9'
end
