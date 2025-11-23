class student_docker::web {

  # Ensure Docker installation is done
  require Class['student_docker::install']

  # Ensure DB container is running before web container
  require Class['student_docker::db']

  # -------------------------------------------------------------
  # 1. Ensure the DB config file exists on the HOST
  #    This file will be mounted into the container
  # -------------------------------------------------------------
  file { '/var/www/html/getAppParameters.php':
    ensure  => file,
    content => template('student_docker/getAppParameters.php.erb'),
    owner   => 'root',
    group   => 'root',
    mode    => '0644',
  }


  # -------------------------------------------------------------
  # 2. Pull web application image
  # -------------------------------------------------------------
  exec { 'pull-web':
    command => 'docker pull sreedocker123/mompopcafeapp:v1',
    unless  => 'docker images | grep -w "sreedocker123/mompopcafeapp"',
    path    => ['/bin', '/usr/bin'],
  }


  # -------------------------------------------------------------
  # 3. Stop/remove old container if exists
  # -------------------------------------------------------------
  exec { 'stop-web':
    command => 'docker rm -f mompopcafe || true',
    onlyif  => 'docker ps -a --format "{{.Names}}" | grep -w mompopcafe',
    path    => ['/bin', '/usr/bin'],
  }


  # -------------------------------------------------------------
  # 4. Run new web container with volume mount
  # -------------------------------------------------------------
  exec { 'run-web':
    command => 'docker run -d --name mompopcafe \
                --network cafeapp_network \
                -p 8080:80 \
                -v /var/www/html/getAppParameters.php:/var/www/html/getAppParameters.php \
                sreedocker123/mompopcafeapp:v1',
    unless  => 'docker ps -a --format "{{.Names}}" | grep -w mompopcafe',
    require => [
      File['/var/www/html/getAppParameters.php'],
      Exec['pull-web'],
      Class['student_docker::db'],
    ],
    path => ['/bin', '/usr/bin'],
  }

}
