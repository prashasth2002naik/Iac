#
# Cookbook:: dynamic_web_deploy
# Recipe:: default
#

# ---------------------------
# 1. Install LAMP Stack
# ---------------------------

package %w(apache2 php php-mysql git mysql-server unzip) do
  action :install
end

service 'apache2' do
  action [:enable, :start]
end

service 'mysql' do
  action [:enable, :start]
end


# ---------------------------
# 2. Set MySQL root password
# ---------------------------

execute 'set-mysql-root-password' do
  command "mysqladmin -u root password 'Msois@123' || true"
  only_if "mysql -u root -e 'show databases;' 2>&1 | grep -q 'Access denied'"
end


# ---------------------------
# 3. Create Database mom_pop_db
# ---------------------------

db_name = "mom_pop_db"

execute 'create-database' do
  command <<-EOH
    mysql -u root -pMsois@123 -e "CREATE DATABASE IF NOT EXISTS #{db_name};"
  EOH
end


# ---------------------------
# 4. Clean /var/www/html
# ---------------------------

directory '/var/www/html' do
  recursive true
  action :delete
end

directory '/var/www/html' do
  recursive true
  action :create
end


# ---------------------------
# 5. Clone website from Git repo
# ---------------------------

git '/tmp/mompops-app' do
  repository 'https://github.com/sreepathysois/Cafe_Dynamic_Website.git'
  revision 'main'
  action :sync
end


# ---------------------------
# 6. Deploy dynamic website (flatten structure for root hosting)
# ---------------------------

# Copy all site contents directly into /var/www/html/
execute 'copy-site-files' do
  command 'cp -r /tmp/mompops-app/mompopcafe/* /var/www/html/'
end

# Ensure images directory exists (case-sensitive)
directory '/var/www/html/images' do
  recursive true
  action :create
end

# Copy images
execute 'copy-images' do
  command 'cp -r /tmp/mompops-app/mompopcafe/images/* /var/www/html/images/'
  only_if { ::Dir.exist?('/tmp/mompops-app/mompopcafe/images') }
end


# ---------------------------
# 7. Update getAppParameters.php with DB details
# ---------------------------

ruby_block "update_db_params" do
  block do
    file_path = '/var/www/html/getAppParameters.php'
    text = ::File.read(file_path)

    text.gsub!(/\$db_name\s*=.*/,      "$db_name = 'mom_pop_db';")
    text.gsub!(/\$db_user\s*=.*/,      "$db_user = 'root';")
    text.gsub!(/\$db_password\s*=.*/,  "$db_password = 'Msois@123';")
    text.gsub!(/\$db_url\s*=.*/,       "$db_url = 'localhost';")

    ::File.write(file_path, text)
  end
  only_if { ::File.exist?('/var/www/html/getAppParameters.php') }
end


# ---------------------------
# 8. Import SQL database
# ---------------------------

execute 'import-sql' do
  command "mysql -u root -pMsois@123 #{db_name} < /tmp/mompops-app/mompopdb/create-db.sql"
  only_if { ::File.exist?('/tmp/mompops-app/mompopdb/create-db.sql') }
end


# ---------------------------
# 9. Fix Permissions
# ---------------------------

execute 'fix-permissions' do
  command 'chown -R www-data:www-data /var/www/html && chmod -R 755 /var/www/html'
end


# ---------------------------
# 10. Restart Apache
# ---------------------------

service 'apache2' do
  action :restart
end
