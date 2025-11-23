class student_docker::install {

  package { 'docker.io':
    ensure => installed,
  }

  service { 'docker':
    ensure => running,
    enable => true,
    require => Package['docker.io'],
  }

}
