package 'apache2'
package 'git'

service 'apache2' do
  action [:enable, :start]
end

directory '/var/www/html' do
  recursive true
  action :delete
end

git '/var/www/html' do
  repository 'https://github.com/sreepathysois/cafe-static-website.git'
  revision 'main'
  action :sync
end

service 'apache2' do
  action :restart
end
#
# Cookbook:: cafestatic_setup
# Recipe:: default
#
# Copyright:: 2025, The Authors, All Rights Reserved.
