class student_dynamicweb (
  String $db_host = 'localhost',
  String $db_user = 'root',
  String $db_pass = 'Msois@123',
  String $db_name = 'mom_pop_db',
) {

  # ---------------------------------------------------------
  # CLEAN & DEPLOY WEBSITE IN ONE STEP (NO DUPLICATE RESOURCE)
  # ---------------------------------------------------------
  file { '/var/www/html':
    ensure  => directory,
    recurse => true,
    purge   => true,
    force   => true,
    source  => 'puppet:///modules/student_dynamicweb/mompopcafe',
  }

  # ---------------------------------------------------------
  # Overwrite getAppParameters.php
  # ---------------------------------------------------------
  file { '/var/www/html/getAppParameters.php':
    ensure  => file,
    content => template('student_dynamicweb/getAppParameters.php.erb'),
    require => File['/var/www/html'],
  }

  # ---------------------------------------------------------
  # COPY SQL FILE
  # ---------------------------------------------------------
  file { '/tmp/create-db.sql':
    ensure => file,
    source => 'puppet:///modules/student_dynamicweb/create-db.sql',
    owner  => 'root',
    mode   => '0644',
  }

  # ---------------------------------------------------------
  # CREATE DATABASE
  # ---------------------------------------------------------
  exec { 'create-db':
    command => "/usr/bin/mysql -u ${db_user} -p${db_pass} -e \"CREATE DATABASE IF NOT EXISTS ${db_name};\"",
    unless  => "/usr/bin/mysql -u ${db_user} -p${db_pass} -e \"SHOW DATABASES LIKE '${db_name}';\" | grep ${db_name}",
    path    => ['/usr/bin','/bin'],
    require => File['/tmp/create-db.sql'],
  }

  # ---------------------------------------------------------
  # IMPORT SQL (ONLY ON FIRST RUN)
  # ---------------------------------------------------------
  exec { 'import-sql':
    command     => "mysql -u ${db_user} -p${db_pass} ${db_name} < /tmp/create-db.sql",
    refreshonly => true,
    subscribe   => Exec['create-db'],
    path        => ['/usr/bin','/bin'],
  }

  # ---------------------------------------------------------
  # FIX PERMISSIONS
  # ---------------------------------------------------------
  exec { 'fix-apache-permissions':
    command => "chmod -R 755 /var/www/html",
    path    => ['/usr/bin','/bin'],
    require => File['/var/www/html'],
  }

}
