data "github_repository" "repo" {
  for_each   = toset(var.github_repos)
  name       = each.value
}
