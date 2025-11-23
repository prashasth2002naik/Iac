package %w(apache2 mysql-server php libapache2-mod-php php-mysql) do
  action :install
end

service 'apache2' do
  action [:enable, :start]
end
#
# Cookbook:: lamp_stack
# Recipe:: default
#
# Copyright:: 2025, The Authors, All Rights Reserved.
