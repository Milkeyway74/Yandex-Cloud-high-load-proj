output "load_balancer_ip" {
  value = one(flatten([
    for l in yandex_lb_network_load_balancer.lb.listener : [
      for e in l.external_address_spec : e.address
    ]
  ]))
}