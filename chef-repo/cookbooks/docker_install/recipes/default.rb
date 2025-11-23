#
# Cookbook:: docker_install
# Recipe:: default
#

# Install Docker CE (official)
docker_installation_package 'default' do
  action :create
end

# Ensure Docker service running
docker_service 'default' do
  action [:create, :start]
end
#
# Cookbook:: docker_install
# Recipe:: default
#
# Copyright:: 2025, The Authors, All Rights Reserved.
