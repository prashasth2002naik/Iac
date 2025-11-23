package 'apache2' do
  action :install
end

service 'apache2' do
  action [:enable, :start]
end

#file '/var/www/html/index.html' do
#  content '<h1>Hello from Apache installed by Chef!</h1>'
#end
