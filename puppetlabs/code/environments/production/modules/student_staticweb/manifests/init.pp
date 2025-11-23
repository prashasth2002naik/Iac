class student_staticweb {

  file { '/var/www/html':
    ensure  => directory,
    source  => 'puppet:///modules/student_staticweb/',
    recurse => true,
    purge   => true,
    force   => true,
    owner   => 'www-data',
    group   => 'www-data',
    mode    => '0644',
    notify  => Service['apache2'],  # Reference Apache service from LAMP module
  }

}
