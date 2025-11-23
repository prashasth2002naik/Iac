#node 'node1' {
#  include apache
#}

#node 'node2' {
#  include apache
#}
#######################
#node 'node1' {
#  include student_lamp
#  include student_staticweb
#}
#node 'node2' {
#  include student_lamp
#  include student_staticweb
#}
#######################
node 'node1' {
  include student_lamp
  include student_dynamicweb
}
node 'node2' {
  include student_lamp
  include student_dynamicweb
}
########################
#node 'node1' {
#  include student_docker
#}
#node 'node2' {
#  include student_docker
#}
