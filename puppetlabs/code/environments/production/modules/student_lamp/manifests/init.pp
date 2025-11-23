class student_lamp {

  package { 'apache2':
    ensure => installed,
  }

  service { 'apache2':
    ensure => running,
    enable => true,
    require => Package['apache2'],
  }

  package { 'mysql-server':
    ensure => installed,
  }

  service { 'mysql':
    ensure => running,
    enable => true,
    require => Package['mysql-server'],
  }

  package { [
      'php',
      'libapache2-mod-php',
      'php-mysql',
    ]:
    ensure => installed,
    require => Package['apache2'],
  }

  exec { 'enable-php':
    command => '/usr/sbin/a2enmod php*',
    unless  => '/usr/sbin/apache2ctl -M | grep php',
    require => Package['libapache2-mod-php'],
    notify  => Service['apache2'],
  }

}
