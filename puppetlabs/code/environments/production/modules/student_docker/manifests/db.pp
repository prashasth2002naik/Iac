class student_docker::db {

  # Ensure Docker is installed
  require student_docker::install

  exec { 'create-network':
    command => 'docker network create cafeapp_network',
    unless  => 'docker network ls --format "{{.Name}}" | grep -w cafeapp_network',
    path    => ['/bin', '/usr/bin'],
    require => Service['docker'],
  }

  file { '/etc/cafeapp':
    ensure => directory,
  }

  file { '/etc/cafeapp/create-db.sql':
    ensure => file,
    source => 'puppet:///modules/student_docker/create-db.sql',
    require => File['/etc/cafeapp'],
  }

  exec { 'pull-mysql':
    command => 'docker pull mysql:latest',
    unless  => 'docker images | grep -w mysql',
    require => Service['docker'],
    path    => ['/bin', '/usr/bin'],
  }

  exec { 'run-mysql':
    command => 'docker run -d --name mysql_cafeapp --network cafeapp_network \
                -e MYSQL_ROOT_PASSWORD=Msois@123 -e MYSQL_DATABASE=mom_pop_db \
                -p 3309:3306 \
                -v /etc/cafeapp/create-db.sql:/docker-entrypoint-initdb.d/create-db.sql \
                mysql:latest',
    unless  => 'docker ps -a --format "{{.Names}}" | grep -w mysql_cafeapp',
    require => [
      Exec['create-network'],
      Exec['pull-mysql'],
      File['/etc/cafeapp/create-db.sql'],
    ],
    path => ['/bin', '/usr/bin'],
  }

}
