#
# Cookbook:: web_layer
# Recipe:: default
#

# -----------------------------------------------
# 1. Ensure Docker service is running
# -----------------------------------------------

service 'docker' do
  action [:enable, :start]
end

# -----------------------------------------------
# 2. Create Docker network
# -----------------------------------------------

docker_network 'cafeapp_network' do
  driver 'bridge'
  action :create
end

# -----------------------------------------------
# 3. Create directory for config files
# -----------------------------------------------

directory '/etc/cafeapp' do
  recursive true
  action :create
end

# -----------------------------------------------
# 4. Render getAppParameters.php
#    (Safe version — avoids NIL crash)
# -----------------------------------------------

template '/etc/cafeapp/getAppParameters.php' do
  source 'getAppParameters.php.erb'
  variables(
    time_zone: (node['web_layer']&.[]('time_zone') || 'UTC'),
    db_host:   (node['web_layer']&.[]('db_host')   || 'mysql_db'),
    db_name:   (node['web_layer']&.[]('db_name')   || 'mom_pop_db'),
    db_user:   (node['web_layer']&.[]('db_user')   || 'root'),
    db_pass:   (node['web_layer']&.[]('db_pass')   || 'Msois@123')
  )
  action :create
end

template '/etc/cafeapp/orderHistory.php' do
  source 'orderHistory.php.erb'
  action :create
end

template '/etc/cafeapp/menu.php' do
  source 'menu.php.erb'
  action :create
end

# -----------------------------------------------
# 5. Pull the Docker web application image
# -----------------------------------------------

docker_image 'sreedocker123/mompopcafeapp' do
  tag 'v1'
  action :pull
end

# -----------------------------------------------
# 6. Stop/remove old container (if exists)
# -----------------------------------------------

docker_container 'cafeweb' do
  action :stop
  only_if "docker ps -a --format '{{.Names}}' | grep -w cafeweb"
end

docker_container 'cafeweb' do
  action :remove
  force true
  only_if "docker ps -a --format '{{.Names}}' | grep -w cafeweb"
end

# -----------------------------------------------
# 7. Start NEW container
# -----------------------------------------------

docker_container 'cafeweb' do
  repo 'sreedocker123/mompopcafeapp'
  tag 'v1'

  network_mode 'cafeapp_network'
  network_aliases ['mysql_db']

  port '5080:80'

  volumes_binds [
    "/etc/cafeapp/getAppParameters.php:/var/www/html/mompopcafe/getAppParameters.php",
    "/etc/cafeapp/menu.php:/var/www/html/menu.php",
    "/etc/cafeapp/orderHistory.php:/var/www/html/orderHistory.php"
  ]

  restart_policy 'always'
  action :run
end
