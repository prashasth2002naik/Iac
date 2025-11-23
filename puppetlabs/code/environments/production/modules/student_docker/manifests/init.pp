class student_docker {

  include student_docker::install
  include student_docker::db
  include student_docker::web

}
