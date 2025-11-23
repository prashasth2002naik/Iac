#
# Cookbook:: db_layer
# Recipe:: default
#

# -----------------------------------------------------
# 1. Ensure Docker service is running
# -----------------------------------------------------
service 'docker' do
  action [:enable, :start]
end

# -----------------------------------------------------
# 2. Create application network
# -----------------------------------------------------
docker_network 'cafeapp_network' do
  driver 'bridge'
  action :create
end

# -----------------------------------------------------
# 3. Create config directory
# -----------------------------------------------------
directory '/etc/cafeapp' do
  recursive true
  action :create
end

# -----------------------------------------------------
# 4. Place the SQL init file (create-db.sql)
# -----------------------------------------------------
remote_file '/etc/cafeapp/create-db.sql' do
  source 'file:///etc/cafeapp/create-db.sql' # Chef local copy
  mode '0644'
  action :create
end

# -----------------------------------------------------
# 5. DELETE MySQL data directory ONLY ON FIRST RUN  
#    (forces initdb, loads tables on new node)
# -----------------------------------------------------
directory '/var/lib/mysql' do
  recursive true
  action :delete
  not_if { ::File.exist?('/var/lib/mysql/.initialized_via_chef') }
end

# -----------------------------------------------------
# 6. Recreate MySQL data dir with safe permissions
# -----------------------------------------------------
directory '/var/lib/mysql' do
  owner 'mysql'
  group 'mysql'
  mode '0777'
  action :create
end

# -----------------------------------------------------
# 7. Mark directory so Chef doesn't wipe again
# -----------------------------------------------------
file '/var/lib/mysql/.initialized_via_chef' do
  content "initialized\n"
  action :create
end

# -----------------------------------------------------
# 8. Start the MySQL container
# -----------------------------------------------------
docker_container 'mysql_db' do
  repo 'mysql'
  tag 'latest'

  env [
    "MYSQL_ROOT_PASSWORD=Msois@123",
    "MYSQL_DATABASE=mom_pop_db"
  ]

  network_mode 'cafeapp_network'
  network_aliases ['mysql_db']     # critical for PHP app

  port '3309:3306'

  volumes_binds [
    "/etc/cafeapp/create-db.sql:/docker-entrypoint-initdb.d/create-db.sql",
    "/var/lib/mysql:/var/lib/mysql"
  ]

  restart_policy 'always'
  action :run
end
