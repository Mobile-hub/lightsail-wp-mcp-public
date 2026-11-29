output "records" {
  value = { for h in local.hosts : h => compact([local.ipv4, local.aaaa]) }
}

output "other_records" {
  value = { for k, r in local.extra : k => r.values }
}

# Everything the site needs, whether this stack publishes it or not. With
# manage_records = false this is the hand-off to whoever owns the zone. Names are fully
# qualified; TXT values come without their quotes, as in `records`.
output "dns_records" {
  value = concat(
    flatten([for h in sort(tolist(local.hosts)) : concat(
      [{ name = h, type = "A", ttl = var.ttl, values = [local.ipv4] }],
      local.aaaa == "" ? [] : [{ name = h, type = "AAAA", ttl = var.ttl, values = [local.aaaa] }],
    )]),
    [for k in sort(keys(local.extra)) : {
      name   = local.extra[k].name
      type   = local.extra[k].type
      ttl    = coalesce(local.extra[k].ttl, var.ttl)
      values = local.extra[k].values
    }],
  )
}
